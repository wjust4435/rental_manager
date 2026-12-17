Official release for version v2.11.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.10.1 → v2.11.0)**

✨ Added:
- **Typed Drift Database & Modular Architecture (SQLite v53):** Migrated persistence from `sqflite` to `drift` + `sqlite3` with typed DAOs (`ItemsDao`, `PartiesDao`, `OrdersDao`, `PurchaseOrdersDao`, `FinanceDao`, `ReportsDao`), dedicated `PdfService` and `BackupService`, schema migration tests (`SchemaVerifier`), and bundled SQLite source support for F-Droid builds
- **Grouped Bulk Payment History Cards:** A/R and A/P batch settlements (`PAY` / `VPAY`) now group into single summary cards in Ledger History with itemized invoice/PO breakouts, fixed batch date/time recording, and full **Tap-to-Expand Card Breakdown** setting integration (collapsible when enabled, fully expanded when disabled)
- **A/R 3-Field Return Parity:** Rental returns now support `Accepted`, `Damaged/Rej`, and `Deduct` fields mirroring A/P PO receiving, storing `deduction` on rentals (v53) and displaying `(Rej: N)` badges and deducted line totals on cards
- **Searchable Normalized Inventory Categories:** Category selection now suppresses whitespace/case duplicates, allows creating normalized categories on the fly, and supports long-press category rename/merge across items
- **In-App SHA-256 APK Updater & F-Droid Separation:** Standard builds (`github` / GitLab) download, verify SHA-256 checksums, and launch the Android package installer in-app with Markdown release notes (`flutter_markdown_plus`), while F-Droid builds (`FLAVOR=fdroid`) omit `REQUEST_INSTALL_PACKAGES` and defer updates to F-Droid

🔧 Modified:
- **Streamlined A/R & A/P Ledgers:** Moved Outstanding `Attach Proof` into the `⋮` menu alongside `Generate PDF`, `Docs`, `Call`, and `Profile`; removed redundant total-applied footer line on bulk cards; placed Customer PO / Ref # inline after `•` next to the Invoice / Order number in Ledger History and Outstanding cards; added tap-to-copy doc/PO/bill/batch/ref tags
- **Showcase & Interactive Web Preview:** Added Play Store-style 4×2 feature cards and hero showcase banner to `README.md`, updated all 12 Fastlane screenshots, and expanded the interactive web simulator in `docs/index.html` to cover 18 current app screens
- **App & Schema Versions:** Updated app version to `2.11.0` (build `25`) and database schema to `v53`

🗑️ Removed:
- **Legacy `sqflite` Runtime Dependency & Duplicate Tag Clutter:** Replaced raw `sqflite` calls with Drift DAOs, removed standalone `Cust PO` tag chips in Ledger History, and removed inline attachment icon buttons on Outstanding ledger cards in favor of the unified `⋮` menu
