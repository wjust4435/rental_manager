Official release for version v3.7.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.6.0 → v3.7.0)**

✨ Added:
- **Unified Account & Method Selector:** Replaced separate Method/Account/Sub-Account dropdowns across Payments, Bulk Settle, New Orders/POs, Expense & Revenue, and Bad Debt Recovery with a single smart selector where Bank accounts support linked UPI, NEFT/RTGS, Cheque, and Card/Online methods directly
- **Ledger & Payment History Sorting:** Added `Date (Newest)`, `Date (Oldest)`, `Highest Due`/`Amount`, and `Lowest Due` sorting on both A/R and A/P Payment Ledger and Payment History screens
- **Live-Refreshing Wide-Screen Popups:** Tapping rows on Tablet/Windows full-width tables now opens a clean single-border centered `Details` dialog that automatically refreshes when items are edited, flagged, attached, returned, or settled
- **CPA Audit E2E Coverage:** Expanded `test/cpa_audit_reconciliation_test.dart` and `integration_test/full_erp_e2e_test.dart` covering full A/R ↔ A/P workflows, unallocated CN/DN GL balancing, and A/P settlement discounts

🔧 Modified:
- **Full-Width Tables on Tablet & Windows:** Removed the docked right-side inspector pane from all 8 `AdaptiveMasterDetail` screens in favor of full-width compact tables with tap-to-inspect popups; added `shrinkWrap` support and applied it to `PartyProfileScreen` (A/R ↔ A/P) alongside `AdaptivePageFrame` and responsive 3/4-across KPI cards
- **Payment Voucher & Rule 55 Challan PDFs:** Grouped non-cash CN/DN offsets with target invoice/PO rows so `Applied` foots cleanly to `NET CASH` (matching in-app `BREAKOUT`); inherited target `PO #` / `SO / Ref #`; added `Declared Val*` purchase-price fallback on rental Delivery Challans; and defaulted thermal logo printing to ON
- **General Ledger & Data Integrity:** Fixed `ErpLedgerService` to route unallocated issued A/R CNs to `2100 Customer Credit / Advances`, net unallocated A/P DNs against `2000 Open Supplier Payables`, and subtract immutable A/P `settlementDiscount`; added case-insensitive `dbIsCreditNoteMethod`/`dbIsDebitNoteMethod` helpers across DAOs, PDFs, and UI
- **A/R ↔ A/P Ledger & UI Parity:** Fixed truncated party names on Payment Ledger cards (moved doc IDs to line 2), stacked secondary `PO:`/`SO:` refs in wide ledgers, harmonized `Total Refunds` / `POs` / `Settle` labels and cancelled `Total Billed` handling, kept `Refund Due` cash-flow colors consistent, removed `• N item(s)` from CN/DN card headers, fixed `-₹0.00` in CN/DN popups and `1 days` → `1 day`, hid bold `Due:` dates on settled docs, auto-derived Indian GSTIN state codes in Party inspector & demo seeder, renamed Losses `Write-Off` column to `Net Loss`, added `showDocument`/`docTotal` on settlement screens, and aligned `AppBar` `centerTitle` across standalone wide-screen routes
- **Service Item & Safe-Area Guards:** Hidden stock/repair stats and blocked `logMaintenance` on service items; showed flat rate without `/day` or `/mo` on order lines; scoped main top-bar `Export` across all drawer modules (removing duplicate `shellTopBar` export icons and duplicate `SANDBOX` pill); wrapped `ExportSheet` chips cleanly with `SafeArea`; and fixed bottom taskbar clipping on `ExportSheet`, Restore Backup sheet, and all 4 financial bottom sheets
- **Demo Business Refreshed:** Simplified demo accounts to 3 fictional accounts (2 Bank Current Accounts with linked UPI IDs + 1 Petty Cash) with GSTIN-matched state codes
- **Version Bump (v3.7.0 / Build 33 / DB v63):** Synced across `pubspec.yaml`, `lib/main.dart`, `README.md`, `docs/index.html`, `windows/installer/rental_erp.iss`, and Fastlane changelog `33.txt`

🗑️ Removed:
- **Docked Right-Side Inspector Split Pane (Tablet Landscape & Windows):** Replaced with full-width tables and tap-to-inspect centered popup dialogs matching Tablet Portrait
- **Duplicate `shellTopBar` Export Buttons & Inner Popup Borders:** Consolidated wide-screen exports into the top-right `Export` button and removed double-boxed borders and duplicated `kv()`/`kvRow()` helpers via shared `AppUI.inspectorRow()`
