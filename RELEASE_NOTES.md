Official release for version v3.4.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.3.0 → v3.4.0)**

✨ Added:
- **Excel & PDF Reports Center:** New unified multi-sheet `.xlsx` and print-safe `.pdf` export engine (`ExportService`, `XlsxWriter`, `ExportSheet`) with a central **Excel & PDF Reports** entry in the navigation drawer and scoped top-right export buttons on A/R, A/P, Parties, Inventory, Credit/Debit Notes, Cash & Tax screens (using smart default periods & snapshot badges)
- **Region-Aware Statutory Tax Filing & Place of Supply (DB v57):** Added optional `stateCode` on Business Info and Parties for automatic India GSTR-1/3B (`CGST`/`SGST`/`IGST`, B2B Table 4 split by tax rate, B2CL Table 5 `> ₹1,00,000`, B2CS Table 7, CDNR/CDNUR, HSN/SAC, Document Summary incl. cancelled counts), plus UK MTD (Boxes 1–9), AU BAS (G1–1B), CA CRA (101–109), US Sales Tax, and EU VAT/GST formats
- **Encrypted Local & Google Drive Auto-Backup (`RMENC2`):** Added AES-256-GCM encrypted backup containers (600,000-iteration PBKDF2 in background isolate, backward-compatible with `RMENC1`), custom local backup folder picker (Android SAF), opt-in Google Drive backup (`drive.file` scope, cross-device newer-backup warning), scheduled auto-backups (`WorkManager`), configurable retention, password visibility toggle, and compact single-row Settings entry
- **Unified Sequential Vouchers (DB v58):** Added `expenses.voucherNo` with automatic per-FY sequential vouchers across the entire app — **`CPAY-`** / **`CREF-`** (Customer Payments & Refunds), **`SPAY-`** / **`SREF-`** (Supplier Payments & Refunds), and **`EXP-`** / **`REV-`** / **`TRF-`** (Expenses, Revenue & Transfers) — displayed as copyable voucher tags and exported in Cash & E&R reports
- **About Dialog & Play Compliance:** Tappable `Settings → About → Rental ERP` dialog with website, bug report, changelog, source repo, privacy policy, and open-source licenses; updated `PRIVACY.md` and in-app disclosures for opt-in Google Drive backup & Limited Use compliance

🔧 Modified:
- **Plain-Language UI & Reports Polish:** Renamed bottom tabs `Rentals → Orders` and `History → Invoices` across all 6 locales (`en`, `es`, `fr`, `pt`, `de`, `id`), expanded `Del:` / `Rec:` to `Delivered:` / `Received:`, unified A/R & A/P report columns onto `Type / Status` (fixing overpaid `Refund Due` detection), added `Due Date` next to `Date`, moved `Acct #` & `Party` first on Cash reports, merged SLM & WDV valuation reports, and aligned `DemoBusinessSeeder` with chronological vouchers and Supplier terminology
- **Accounting & Integrity Hardening:** Atomic bulk settlement (`settleBulkAtomically`), A/P `returnVendorRental` penalty tax symmetry, `updateCreditDebitNote` line-item scaling, `getARAging`/`getAPAging` grouping by `partyId`, auto-refresh after restore, `arOpenInvoices` bad-debt footnote, PDF `\u202F`/`\u00A0` glyph normalization, and `MainActivity` filename sanitization
- **Version Bump (v3.4.0 / Build 30 / DB v58):** Synced across `pubspec.yaml`, `lib/main.dart`, `README.md`, `docs/index.html`, and Fastlane changelog `30.txt`

🗑️ Removed:
- **Redundant Export Reports & Columns:** Removed `returnedOrders`, `apSettledBills`, `apActiveHireIns`, and combined `cnDnRegister` reports (separate `CN` and `DN` registers kept); removed `Tax`, `Taxable`, and `Tax ID` columns from A/R & A/P summary reports (moved exclusively into `taxFiling`); removed Wi-Fi-only restriction on auto-backup; removed top-right calendar filter shortcut on Expense & Revenue (kept in Advanced Filter)
- **Single-Payment Card Clutter:** Removed redundant `Batch:` prefix and duplicate `Reverse Batch` menu option from single-row payment history cards
