# Indian GST Invoicing & NPCI UPI Linking Reference

## Official & Authoritative Sources
- CBIC GST Portal (Central Board of Indirect Taxes and Customs): https://www.cbic.gov.in/
- CGST Rules, 2017 — Rule 46 (Tax Invoice & HSN/SAC) & Rule 49 (Bill of Supply): https://cbic-gst.gov.in/
- CBIC Circular No. 146/02/2021-GST (Dynamic QR Code on B2C Tax Invoices): https://cbic-gst.gov.in/
- NPCI UPI Linking Specification (`upi://pay`): https://www.npci.org.in/what-we-do/upi/product-overview

## Domain Rules Implemented in Invoicify

### 1. GST Supply Type & Tax Split ([gst_calculator.dart](../../lib/core/utils/gst_calculator.dart))
- **Intra-State Supply:** Supplier state equals Place of Supply / Buyer billing state (or buyer state is `None` / `N/A` / empty) → **CGST = Rate / 2**, **SGST = Rate / 2**, **IGST = 0**.
- **Inter-State Supply:** Supplier state differs from Place of Supply / Buyer billing state → **IGST = Rate**, **CGST = 0**, **SGST = 0**.
- **Non-GST / Bill of Supply:** `isGst == false` forces effective tax rate to `0.0%` and defaults document title to `BILL OF SUPPLY`.
- **Standard GST Slabs:** `0%`, `5%`, `12%`, `18%`, `28%`.
- **GSTIN / PAN Regex ([validators.dart](../../lib/core/utils/validators.dart)):**
  - GSTIN: `^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$`
  - PAN: `^[A-Z]{5}[0-9]{4}[A-Z]{1}$`

### 2. NPCI UPI Payment URI (`upi://pay`)
Generated in [PdfInvoiceGenerator](../../lib/features/invoices/utils/pdf_invoice_generator.dart#L676):
```text
upi://pay?pa={upiId}&pn={encodedBusinessName}&am={balanceDue.toStringAsFixed(2)}&cu=INR
```
- `pa`: Payee VPA (required)
- `pn`: URL-encoded Payee Name
- `am`: Exact payable amount formatted to 2 decimal places
- `cu`: `INR`
