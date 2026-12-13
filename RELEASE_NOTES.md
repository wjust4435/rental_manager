Official release for version v2.10.1. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.10.0 → v2.10.1)**

✨ Added:
- **Tap-to-Expand Card Breakdown:** Order and PO cards now collapse financial details into a crisp single-line summary (`Breakdown ▾`) and expand smoothly on tap (`Tap to hide ▴`), keeping lists scannable across A/R and A/P tabs
- **Settings Toggle (`Tap-to-Expand Card Breakdown`):** Enabled by default under `Appearance` in Settings so users can switch between collapsible summaries and always-expanded breakdowns anytime
- **Direct Call Menu Action:** Added `Call` to the `⋮` overflow menu on customer and vendor cards (`AppUI.callParty`), automatically prompting a picker dialog when multiple phone numbers exist
- **Complete Demo Business Scenarios:** Updated the built-in Demo Business seeder with `defaultSalePrice`, Pending & Delivered Direct Sales, Active & Returned Vendor Hire-Ins, Day-0 Rentals, Customer Ref #, Party Bank/UPI metadata, and Bad Debt recovery entries

🔧 Modified:
- **Cleaner Order & PO Cards (A/R ↔ A/P Mirror):** Standardized dot (`•`) metadata separators, merged date/duration onto one compact line (showing `• N days` on History rentals and returned Hire-In bills), kept `SALE` / `RENT` and `PURCHASE` / `HIRE-IN` type tags, and preserved normal italic `ref ORD-...` formatting
- **App Version:** Updated app version to `2.10.1` (build `24`) while preserving SQLite schema `v52`

🗑️ Removed:
- Inline phone numbers from order card headers and redundant `PENDING DELIVERY`, `AWAITING RECEIPT`, and `ACTIVE HIRE-IN` status pills
