Official release for version v2.9.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.8.12 → v2.9.0)**

✨ Added:
- **Per-Party Payment Terms & Due Dates (DB v50):** Configure default `Payment Terms` (`Off`, `Due on Receipt`, `NET 7/15/30/45/60`, or `Custom` days) on customers/suppliers, auto-stamp `dueDate` on Final Invoices & received Vendor Bills, edit terms in Order/PO dialogs, and print `Payment Terms` & `Due Date` on A4/57mm PDFs
- **5-Bucket Due-Date Aging Report:** Upgraded A/R & A/P Aging Summary to `Current (Not Due)`, `1-30`, `31-60`, `61-90`, and `90+` days anchored to due dates, with `Due:` indicators on cards and due-date filtering for Pending Payment notifications
- **Symmetric Payment Tolerance (`±` Round-Off, DB v51):** Added dedicated `roundOff` tracking across invoices, POs, payment logs, and P&L (`Payment Round-Off (Net)`), supporting both underpayment and overpayment tolerance auto-clear without altering discounts or tax
- **Overpayment Refund-Due Guardrails:** Single and Bulk FIFO settlements exceeding tolerance now keep the order/bill open as `Refund Due` with live warning banners
- **Duration-Aware Order Totals Card:** Live rental totals now compute daily vs. monthly charges across the Expected Return period (or clean daily/monthly open-ended breakdown) using unified `AppUI.buildOrderTotalsCard` theme tokens

🔧 Modified:
- **App & Schema Version:** Updated app version to `2.9.0` (build `22`) and SQLite schema to `v51`
- **Settings & Share Polish:** Renamed `Underpayment Tolerance` to `Payment Tolerance (Round-Off)`, `Overdue Threshold` to `Open Rental Alert`, connected `Round Cash` to nearest-whole rounding when tolerance ≥ 0.50, and updated `Tell a Friend` link to `https://rental-manager-ab0a02.gitlab.io/`
- **High-DPI In-App PDF Preview:** Unified all 5 PDF preview flows into `AppUI.openPdfDocument` (`360` DPI for 57mm thermal, `260` DPI for A4) for crisp in-app rendering
- **Android Backup & Git Hygiene:** Disabled Android cloud/USB auto-backup (`allowBackup="false"`, `fullBackupContent="false"`), hardened `android/.gitignore`, and synchronized `RELEASE_NOTES.md` + unified APK filenames across GitHub & GitLab CI

🗑️ Removed:
- Tracked machine-local Gradle/IDE files (`android/app/local.properties`, `android/app/.gradle/config.properties`, `android/build/reports/problems/problems-report.html`) from repository history
- Redundant `"Which APK should I download?"` markdown table and auto-generated commit dump from GitHub Releases
