#!/usr/bin/env python3
"""Static Flutter accessibility (a11y) audit for lib/ widgets."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
LIB_DIR = ROOT / "lib"


def find_matching_paren(text: str, open_idx: int) -> int:
    depth = 0
    in_single = False
    in_double = False
    escaped = False
    for idx in range(open_idx, len(text)):
        ch = text[idx]
        if escaped:
            escaped = False
            continue
        if ch == "\\" and (in_single or in_double):
            escaped = True
            continue
        if ch == "'" and not in_double:
            in_single = not in_single
            continue
        if ch == '"' and not in_single:
            in_double = not in_double
            continue
        if in_single or in_double:
            continue
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return idx
    return -1


def audit_file(path: Path) -> tuple[list[str], dict[str, int]]:
    content = path.read_text(encoding="utf-8", errors="ignore")
    rel = path.relative_to(ROOT)
    findings: list[str] = []
    counts = {
        "icon_buttons": 0,
        "icon_buttons_no_tooltip": 0,
        "images": 0,
        "images_no_semantic_label": 0,
        "semantics_widgets": len(re.findall(r"\bSemantics\(", content)),
    }

    for m in re.finditer(r"\bIconButton\s*\(", content):
        counts["icon_buttons"] += 1
        end = find_matching_paren(content, m.end() - 1)
        block = content[m.start(): end + 1] if end != -1 else content[m.start(): m.start() + 300]
        if "tooltip:" not in block:
            counts["icon_buttons_no_tooltip"] += 1
            lineno = content[: m.start()].count("\n") + 1
            findings.append(f"[A11Y] IconButton missing tooltip at {rel}:{lineno}")

    for m in re.finditer(r"\bImage\.(?:asset|network|memory)\s*\(", content):
        counts["images"] += 1
        end = find_matching_paren(content, m.end() - 1)
        block = content[m.start(): end + 1] if end != -1 else content[m.start(): m.start() + 300]
        if "semanticLabel:" not in block and "excludeFromSemantics:" not in block:
            counts["images_no_semantic_label"] += 1
            lineno = content[: m.start()].count("\n") + 1
            findings.append(f"[A11Y] Image missing semanticLabel/excludeFromSemantics at {rel}:{lineno}")

    return findings, counts


def main() -> int:
    parser = argparse.ArgumentParser(description="Invoicify static accessibility audit")
    parser.add_argument("--strict", action="store_true", help="Exit non-zero if any findings exist")
    args = parser.parse_args()

    all_findings: list[str] = []
    totals = {
        "icon_buttons": 0,
        "icon_buttons_no_tooltip": 0,
        "images": 0,
        "images_no_semantic_label": 0,
        "semantics_widgets": 0,
    }

    for path in sorted(LIB_DIR.rglob("*.dart")):
        findings, counts = audit_file(path)
        all_findings.extend(findings)
        for k, v in counts.items():
            totals[k] += v

    for item in all_findings:
        print(item)

    print(
        "\nAccessibility Audit Summary:\n"
        f"  - IconButtons audited: {totals['icon_buttons']} "
        f"(missing tooltip: {totals['icon_buttons_no_tooltip']})\n"
        f"  - Images audited: {totals['images']} "
        f"(missing semanticLabel/excludeFromSemantics: {totals['images_no_semantic_label']})\n"
        f"  - Explicit Semantics() wrappers found: {totals['semantics_widgets']}"
    )

    if args.strict and all_findings:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())

