Official release for version v3.5.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.4.0 → v3.5.0)**

✨ Added:
- **Adaptive Tablet & Windows Desktop x64 App:** Responsive breakpoints across Phone Portrait, Phone Landscape, Tablet Portrait, Tablet Landscape, and Windows Desktop (`AdaptiveLayout`, `AdaptiveMasterDetail`, collapsible sidebar, icon rail, centered `Ctrl+K` Command Palette, Inno Setup `Setup.exe` CI workflow, and new `Inter` / `IBM Plex Sans` font options)
- **Billable Services & SAC Codes (DB v62):** Added `itemType` (`goods` / `service`) and `rentalTaxCode` on Inventory with `All | Goods | Services` filter chips, flat `qty × rate` billing across A/R & A/P (cards, PDFs, exports, and GL), goods-first grouping, neutral `Service` / `Billed` status, and checkbox UX in Partial Return / Receive dialogs (no qty/lost/penalty inputs for services)
- **Opt-In ERP Accounting & Assets (DB v60–v61):** Double-entry **Trial Balance** & **Balance Sheet** tabs inside `FinancialReportsScreen` (with `asOfDate` cutoff, OpEx/Bad Debt at `6100`/`6200`, and PDF/XLSX export), **Multi-Account Cash/Bank** sub-accounts managed in Business Info (with live sub-account balance chips and merged Method + account tags), **Serialized Assets** (`asset_units`), **Under-Repair** tracking with 1-tap repair recall, **Reverse Charge (RCM)** & **Tax-Exempt** certificate flags (printed on PDFs), and **Yearly (FY)** dashboard chart
- **Rule 55 Delivery Challan, GRN & Remittance Advice PDFs:** Added A4 & 57mm thermal Dispatch/Receipt notes (skipping non-stock services) and enhanced Payment Receipt / Remittance Advice PDFs (`PO #`, `SO / Ref #`, `Applied` last, payment `notes`, sub-account, Amount in Words)
- **Supplier SO / Ref # & Payment Notes (DB v61):** Added `vendorOrderRef` on Orders & Purchase Orders and `notes` on A/R & A/P payment logs, mirrored across ledgers, search, exports, PDFs, and Demo Business data

🔧 Modified:
- **Zero-Clutter Shell & Forms:** Added `ShellChromeScope` + `AppUI.shellTopBar` to eliminate duplicate inner `AppBar` titles & `Export` buttons on Phone Landscape, Tablet, and Windows; merged Business Info Logo & Account Docs into one compact single-row card with a corner pencil badge; converted Currency picker to 1 row (preset dropdown + custom symbol); made Region/Tax, Opening Balances, and Bank/UPI collapsible; added `Default Rate` + `Unit` on 1 row for Service items; added hybrid GSTIN → State auto-detection; and moved Repair to last in `_stockHealthBar`
- **Security, Migration & CPA Integrity Fixes:** Moved Desktop Google OAuth client secret & tokens plus backup encryption password strictly into `flutter_secure_storage` (with `MissingPluginException`-only test fallback); enforced actual decoded byte limits on `.zip` restore; hardened `XlsxWriter` formula neutralization & `ExportService` filename sanitization; fixed `orders.vendorOrderRef` (`from60To61` + `healSchema`) and `items.unit` (`from55To56`) migrations; fixed `ReportsDao` `itemType` summary, A/P penalty tax preview, `computeDashboardAnalytics` COGS, `effectivePOFinancials` Day-0 services, `getTaxLiability` RCM separation, `ErpLedgerService` `asOfDate` cutoff & P&L parity, `getOverdueRentalCount` excluding direct sales, `handlePOReceipt` double-submit guard, and `localeResolutionCallback` falling back unmatched locales to English
- **Version Bump (v3.5.0 / Build 31 / DB v62):** Synced across `pubspec.yaml`, `lib/main.dart`, `README.md`, `docs/index.html`, `windows/installer/rental_erp.iss`, and Fastlane changelog `31.txt`

🗑️ Removed:
- **Bank Reconciliation (`Cleared` / `Pending Recon`):** Removed across UI, DAOs, facade, seeder, and tests (offline manual app; legacy nullable `isCleared` columns kept for backup compatibility)
- **Audit Log UI & Standalone General Ledger & Audit Screen:** Removed from UI (`audit_logs` table remains silently for backward-compatible backups); Trial Balance & Balance Sheet live as opt-in tabs in `FinancialReportsScreen`
- **Business Info Paperclip & Settings Auto-ID Rows:** Removed redundant top-right attachment icon in Business Info and hid Customer/Supplier Auto-ID prefix rows in Settings (auto-numbering continues behind the scenes)
