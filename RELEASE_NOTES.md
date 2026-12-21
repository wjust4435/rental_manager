Official release for version v3.2.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.1.0 → v3.2.0)**

✨ Added:
- **Play Store App Bundle (.aab):** Integrated optimized Android App Bundle build workflow with `--dart-define=FLAVOR=play` for zero-permission Play Store policy compliance
- **Refreshed Store & Web Showcase Assets:** Generated updated 1200x2100 high-resolution Fastlane store screenshots (`01_dashboard.png` through `09_settings.png`), 1024x500 `featureGraphic.png`, and 1200x540 `promo_hero_banner.png`
- **Version Changelog v3.2.0 (Build 28):** Created Fastlane build 28 release changelog (`28.txt`) for Play Store and F-Droid deployment pipelines

🔧 Modified:
- **Version Bump (v3.2.0 / Build 28):** Updated app version across `pubspec.yaml`, `lib/main.dart` (`kAppVersion`), `README.md`, `docs/index.html`, and showcase generator tests
- **Interactive Web Showcase Sync:** Aligned web preview screens in `docs/index.html` with updated Fastlane screenshot structure and updated versioned download links across GitHub Pages & GitLab Pages
- **Database & Model Integrity:** Pinned Drift SQLite schema to `v55` with verified zero-migration stability and CPA ledger reconciliation

🗑️ Removed:
- **Obsolete Fastlane Image Assets:** Cleaned up legacy screenshot references replaced by consolidated 9-screen store media
