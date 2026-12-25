Official release for version v3.3.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.2.0 → v3.3.0)**

✨ Added:
- **Redesigned Dashboard with Trend Chart:** New interactive multi-series Net Profit & trend chart (`Week | Month | Quarter` toggle) with tap-to-pin tooltips, hairline 2×2 KPI grid (`Receivables (A/R)`, `Payables (A/P)`, `Active Rentals`, `Stock & Returns`), horizontal scrollable quick action pills, and a matching loading skeleton
- **Expense & Revenue Main & Sub-Categories with Icons (DB v56):** Hierarchical `expense_categories` table and optional `expenses.subcategory` column seeded with 8 Expense + 6 Revenue default categories, 37 curated Material outline icons, `40×40` rounded icon badges, full **Manage Categories** sheet, and inline `+ Create` with icon picker
- **Financial Reports Bar Charts:** Added tap-to-pin `fl_chart` bar chart headers to both **P&L** (`Income`, `Expenses`, `Net Profit`) and **Aging** (`Current`, `1-30d`, `31-60d`, `61-90d`, `90d+`, A/R ↔ A/P mirrored)
- **Universal Advanced Filter Sheet:** Unified all 13 search screens onto a single `Icons.tune` filter & sort sheet with `This FY` respecting your saved Business Info financial year start month
- **R8 Release Optimization:** Enabled R8 minification, resource shrinking, and `proguard-rules.pro` for release builds (fixes Google Play DEX optimization warning)

🔧 Modified:
- **Ledger, Inventory & Bad Debt Card Polish:** Aligned A/R & A/P Ledger cards with compact bottom-right `Settle` / `Pay` / `Refund` buttons, moved Inventory's 3-dot menu flush to the top-right corner, renamed `ret` to `Return` on Dashboard, and removed the redundant `Recovered:` tag on Losses & Bad Debt cards
- **CN/DN PDF & Global Tax Fixes:** Fixed India GST `CGST`/`SGST`/`IGST` split lookup (`tax['type']`), applied region-aware tax registration labels (`GSTIN`, `VAT No.`, `TRN`, `ABN`, `Sales Tax ID / EIN`), and changed non-India table headers to `Item / Tax Code`
- **Security & Filter Bug Fixes:** Sanitized PDF export/share filenames in `AppUI.openPdfDocument`, fixed `VendorOrdersScreen` `Overdue Only` to check `expectedDeliveryDate`, fixed `CreditDebitNotesScreen` search to match allocated targets, and updated `DemoBusinessSeeder` with full v56 category/what-if scenarios
- **Sleek Period Filter Pill:** Updated `AppUI.periodFilterPill` to neutral styling shared across Financial Reports and Expense & Revenue
- **Version Bump (v3.3.0 / Build 29 / DB v56):** Synced across `pubspec.yaml`, `lib/main.dart`, `README.md`, `docs/index.html`, and Fastlane changelog `29.txt`

🗑️ Removed:
- **Legacy Inline Search Dropdowns:** Removed redundant inline filter/sort popup menus from `_SearchBar` and the custom filter sheet from `ExpenseRevenueLedgerScreen`
