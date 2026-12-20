Official release for version v3.1.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.0.0 → v3.1.0)**

✨ Added:
- **Multi-Language Support (6 Latin-Script Locales):** Full app localization for **English**, **Español**, **Français**, **Português**, **Deutsch**, and **Bahasa Indonesia** via Flutter `gen-l10n` (`l10n.yaml` + Android 13+ `locales_config.xml`), with **0 KB extra font size** and **System Default** matching your Android device language automatically
- **Google Play Store Flavor Separation (`FLAVOR=play`):** Play Store builds cleanly omit `REQUEST_INSTALL_PACKAGES` and hide the in-app updater while guiding users to update via Google Play
- **CPA Regression Test Suite:** Added automated test verifying A/R & A/P Aging, Tax Liability reversals, and P&L net profit reconciliation with issued taxable and non-tax Credit/Debit Notes

🔧 Modified:
- **Rebrand to Rental ERP (formerly Rental Manager):** Updated user-visible display labels, docs, PDF footer, and Fastlane store listings (`Rental ERP: Rental Manager`) while keeping Android `applicationId` (`com.wjust4435.rental_manager`) and signing key strictly unchanged for seamless in-place upgrades
- **CPA Accounting Fixes (Credit/Debit Notes):**
  - Fixed **P&L Income Statement UI** (`_buildPLTab`) to display non-zero `Credit Notes (A/R)` / `Debit Notes (A/P)` lines and match `DatabaseHelper.getProfitAndLoss()`'s `net` exactly
  - Fixed **A/R & A/P Aging Summary** (`getARAging()` / `getAPAging()`) to deduct allocated `note_allocations` CN/DN offsets and exclude fully cleared balances
  - Fixed **Tax Liability Report** (`getTaxLiability()`) to reverse Output Tax (A/R Credit Notes) and Input Tax Credit (A/P Debit Notes) for `affectsTax = 1` notes by `issueDate` (never mutating past filed periods)
- **Terminology Unification (`Vendor` → `Supplier`):** Standardized user-visible labels across `app_en.arb`, `lib/main.dart`, and widget tests to **Supplier**
- **UI & Build Polish:** Aligned `Non-Tax` tag flush beneath the status pill on CN/DN cards, wrapped popup menu items in `Flexible` with ellipsis to prevent overflow across longer languages/`font_scale 1.3`, applied `kTabularStyle` on Aging Summary totals, refreshed Fastlane `featureGraphic.png`, upgraded Gradle wrapper to `8.14.9` with pinned `distributionSha256Sum`, migrated `kotlinOptions` to `compilerOptions`, and bumped AGP to `8.13.2`
- **App & Store Versions:** Updated app version to `3.1.0` (build `27`), database schema remains `v55`

🗑️ Removed:
- **Alternate App Icons (`icon1` & `icon3`):** Removed 36 alternate icon resource files, `<activity-alias>` entries, `MainActivity.kt` icon channel, and the Settings App Icon picker to keep a single clean default icon (`icon2`)
