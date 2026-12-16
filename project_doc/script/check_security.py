#!/usr/bin/env python3
"""Static security & repository hygiene scanner for Invoicify."""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent

SKIP_DIRS = {
    ".git",
    ".dart_tool",
    "build",
    ".gradle",
    "Pods",
    "node_modules",
    ".idea",
}

TEXT_EXTENSIONS = {
    ".dart",
    ".yaml",
    ".yml",
    ".json",
    ".properties",
    ".gradle",
    ".kts",
    ".xml",
    ".plist",
    ".sh",
    ".py",
    ".md",
    ".html",
    ".txt",
}

SECRET_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("GitHub Classic PAT", re.compile(r"ghp_[A-Za-z0-9]{20,}")),
    ("GitHub Fine-Grained PAT", re.compile(r"github_pat_[A-Za-z0-9_]{20,}")),
    ("AWS Access Key ID", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("Private Key Block", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("Stripe Live Secret Key", re.compile(r"sk_live_[0-9a-zA-Z]{16,}")),
    ("Supabase Service Role Key Marker", re.compile(r"service_role[\"']?\s*[:=]\s*[\"'][A-Za-z0-9._-]{20,}")),
]

FORBIDDEN_TRACKED_FILES = (
    re.compile(r"(^|/)key\.properties$"),
    re.compile(r"\.jks$"),
    re.compile(r"\.keystore$"),
    re.compile(r"(^|/)\.env(\..+)?$"),
    re.compile(r"(^|/)google-services\.json$"),
    re.compile(r"(^|/)GoogleService-Info\.plist$"),
)


def git_tracked_files() -> list[Path]:
    try:
        out = subprocess.check_output(["git", "ls-files"], cwd=ROOT, text=True)
        return [ROOT / line for line in out.splitlines() if line.strip()]
    except Exception:
        return []


def git_staged_files() -> list[Path]:
    try:
        out = subprocess.check_output(
            ["git", "diff", "--cached", "--name-only", "--diff-filter=ACM"],
            cwd=ROOT,
            text=True,
        )
        return [ROOT / line for line in out.splitlines() if line.strip()]
    except Exception:
        return []


def iter_repo_files(staged_only: bool = False) -> list[Path]:
    if staged_only:
        return [p for p in git_staged_files() if p.is_file()]

    files: list[Path] = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for name in filenames:
            p = Path(dirpath) / name
            if p.suffix.lower() in TEXT_EXTENSIONS or name in {".gitignore", "Podfile"}:
                files.append(p)
    return files


def scan_secrets(files: list[Path]) -> list[str]:
    findings: list[str] = []
    self_path = Path(__file__).resolve()
    for path in files:
        if path.resolve() == self_path:
            continue
        try:
            content = path.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        rel = path.relative_to(ROOT)
        for lineno, line in enumerate(content.splitlines(), start=1):
            for label, pattern in SECRET_PATTERNS:
                if pattern.search(line):
                    findings.append(f"[CRITICAL] {label} detected in {rel}:{lineno}")
    return findings


def check_tracked_sensitive_files() -> list[str]:
    findings: list[str] = []
    for path in git_tracked_files():
        rel = path.relative_to(ROOT).as_posix()
        for pat in FORBIDDEN_TRACKED_FILES:
            if pat.search(rel):
                findings.append(f"[CRITICAL] Sensitive credential/keystore tracked in git: {rel}")
    return findings


def check_git_remote_credentials() -> list[str]:
    warnings: list[str] = []
    try:
        out = subprocess.check_output(["git", "remote", "-v"], cwd=ROOT, text=True)
        for line in out.splitlines():
            if re.search(r"https?://[^/\s:@]+:[^/\s@]+@", line) or "ghp_" in line or "github_pat_" in line:
                remote_name = line.split()[0] if line.split() else "unknown"
                warnings.append(
                    f"[HIGH] Git remote '{remote_name}' embeds an inline token/credential in .git/config. "
                    "Rotate token and switch to SSH or macOS osxkeychain credential helper."
                )
                break
    except Exception:
        pass
    return warnings


def check_dart_hygiene() -> list[str]:
    advisories: list[str] = []
    lib_dir = ROOT / "lib"
    if not lib_dir.exists():
        return advisories

    for path in sorted(lib_dir.rglob("*.dart")):
        rel = path.relative_to(ROOT)
        lines = path.read_text(encoding="utf-8", errors="ignore").splitlines()
        for lineno, line in enumerate(lines, start=1):
            stripped = line.strip()
            if stripped.startswith("//"):
                continue
            if "http://" in stripped and "localhost" not in stripped and "127.0.0.1" not in stripped:
                if "startsWith('http://')" not in stripped and 'startsWith("http://")' not in stripped:
                    advisories.append(f"[WARN] Cleartext http:// URL in {rel}:{lineno}")
            if "supabaseAnonKey" in stripped and "sb_publishable_" in stripped:
                advisories.append(
                    f"[INFO] Client publishable/anon key committed in {rel}:{lineno} "
                    "(acceptable only with strict Supabase RLS; prefer --dart-define for environment isolation)."
                )
    return advisories


def main() -> int:
    parser = argparse.ArgumentParser(description="Invoicify static security & hygiene scanner")
    parser.add_argument("--staged", action="store_true", help="Scan only git-staged files for secrets")
    parser.add_argument("--strict-remotes", action="store_true", help="Fail if git remote embeds credentials")
    args = parser.parse_args()

    files = iter_repo_files(staged_only=args.staged)
    critical = scan_secrets(files) + check_tracked_sensitive_files()
    remote_issues = check_git_remote_credentials()
    advisories = [] if args.staged else check_dart_hygiene()

    for item in critical:
        print(item)
    for item in remote_issues:
        print(item)
    for item in advisories:
        print(item)

    if critical or (args.strict_remotes and remote_issues):
        print(f"\nFAIL: {len(critical)} critical security finding(s).")
        return 1

    print(
        f"\nPASS: Security scan passed ({len(files)} files scanned, "
        f"{len(remote_issues)} remote warning(s), {len(advisories)} advisory note(s))."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())

