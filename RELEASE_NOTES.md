Official release for version v2.10.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.9.0 → v2.10.0)**

✨ Added:
- **Customer Direct Sales with Delivery Workflow (A/R, DB v52):** Create Sales Orders (`ORD-...`) via the unified `Order Mode Picker` with optional Delivery Dates, reserving stock (`Out`) until marked **Deliver** (Full or Partial) to issue the Final Sales Invoice (`INV-...`), deduct owned stock, and accrue revenue & output tax
- **Rent from Supplier / Hire-In Orders (A/P, DB v52):** Rent equipment from vendors with daily or monthly billing units, Day-0 zero-charge protection with advance credit tracking, dynamic multi-day accrual, overdue return alerts, and `Return` finalization into Vendor Rental Bills
- **Dual Inventory Pricing (`defaultSalePrice`):** Store both `Rental Rate` and `Default Sale Price` side-by-side in Add/Edit Inventory dialogs for automatic prefill on Rental vs. Sale orders
- **Pending Sales Visibility:** Added `Pending Delivery` filter in Active Orders, `SALE PENDING` badges in Inventory's `Out / Reserved` bottom sheet, and Sales Order PDFs in Document Center (`PROFORMAS` tab)

🔧 Modified:
- **App & Schema Version:** Updated app version to `2.10.0` (build `23`) and SQLite schema to `v52`
- **Compact Inventory Cards:** Replaced multi-pill clutter with a single category tag, tabular stock line (`Free • Out • Total • Lost`), and inline pricing/tax summary
- **Order & PO Keyboard Layout:** Extracted shared `AppUI.buildOrderEditorBody` with unified scrolling and pinned totals/save footer to eliminate small-screen keyboard overflow
- **A/R ↔ A/P Class & Architecture Naming:** Standardized screen and card class names (`ActiveCustomerRentalsTab`, `CustomerHistoryTab`, `NewCustomerOrderScreen`, `NewVendorOrderScreen`, `UniversalCustomerOrderCard`, `UniversalVendorOrderCard`) across code and docs

🗑️ Removed:
- Cluttered multi-pill stat badges on Inventory cards and immediate auto-finalization on Direct Sales creation
