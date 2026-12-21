Official release for version v3.2.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.1.0 → v3.2.0)**

✨ Added:
- **Google Play Store App Bundle (.aab):** Integrated Android App Bundle build workflow with `--dart-define=FLAVOR=play` for zero-permission Google Play Policy compliance
- **Streamlined Release File Names & Titles:** Updated release titles ("Rental ERP v3.2.0") and download filenames (`Rental_ERP_v3.2.0_<arch>_<device>.apk`) across GitHub Actions, GitLab CI/CD pipelines, and download mirrors
- **Refreshed Store & Web Showcase Screenshots:** Updated 9 high-resolution Play-Store compliant screenshots (`01_dashboard.png` through `09_settings.png`), `featureGraphic.png`, and web showcase preview assets
- **Automated Smoke Test Suite:** Added `integration_test/app_smoke_test.dart` for automated UI flow verification on physical devices and emulators

🔧 Modified:
- **Play Store Build Compliance (`FLAVOR=play`):** Automatically hides update check options in Settings and removes package installer permissions when compiled for Google Play
- **Simplified Language Across Showcase:** Replaced technical jargon on the showcase website with clear, everyday terms for easy reading by shop owners and daily users
- **Order & Rental Form Polish:** Enhanced line item entry, order mode selection, and deposit/discount fields across customer and supplier forms
- **Payment & Refund Ledger Enhancements:** Improved Refund and Vendor Refund tags, bulk payment settlement, and clear payment method breakdowns
- **Version Bump (v3.2.0 / Build 28):** Updated app version to `3.2.0+28` across `pubspec.yaml`, `lib/main.dart` (`kAppVersion`), `README.md`, `docs/index.html`, and Fastlane changelog `28.txt`

🗑️ Removed:
- **Legacy Screenshot Assets:** Removed outdated screenshot filenames (`05_parties.png` through `12_settings_regional.png`) replaced by the consolidated 9-screen store media
