Official release for version v3.6.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v3.5.0 → v3.6.0)**

✨ Added:
- **Unified Cash, Bank & UPI Accounts (DB v63):** Manage Cash, Bank, and UPI sub-accounts with per-account `openingBalanceDate`, exclusive PDF toggles (max 1 Bank + max 1 UPI printed on invoices), 1-row in-place custom currency input, and smart last-used account defaults across payments and transfers
- **GSTR-2/2B & GSTR-9 Tax Filing Exports:** Added Inward Supplies (ITC) GSTR-2/2B and GSTR-9 Annual Summary sheets inside `taxFiling` `.xlsx` exports, with gross B2C credit-note separation so `4A/4B - 4I = 4N` foots cleanly
- **Upgraded Advanced Search & Filters:** Expanded filter and search controls across Inventory, A/R & A/P Orders/POs, Parties, and Payment History
- **Windows x64 Release Link on GitLab:** Added the `Rental_ERP_vX.Y.Z_Windows_x64_Setup.exe` asset link to GitLab Releases alongside the 3 split-ABI Android APKs
- **CPA Audit Regression Suite:** Added `test/cpa_audit_reconciliation_test.dart` covering double-entry balancing, FK integrity, stock/serial guards, tax thresholds, PDFs, and DB `v63` account rules

🔧 Modified:
- **CPA, Accounting & Statutory Tax Fixes:** Removed `3000 Owner's Equity` residual plug in favor of explicit `9999 Unreconciled Suspense / Variance`; fixed standard-rate VAT/GST thresholds (`AU 10%`, `SG 9%`, `JP 10%`, `CH 8.1%`, `TH 7%`, `TW 5%`); aligned P&L, Dashboard KPIs, and exports (`COGS`, `Hire-In`, `Round-Off`, `CN/DN`, `Bad Debt`, reimbursements); capped `writeOffBadDebt` against open balance; added optional `cashAccountId` to `recoverBadDebt`; fixed CN/DN PDFs to use `sourceTaxType` and neutral `GST`/`IGST` when state codes are missing; and aligned `pdf_service.dart` refund voucher `Gross Refund Settled` wording & non-cash checks
- **Database, Stock & Security Hardening:** Enforced `PRAGMA foreign_keys = ON`; fixed `addAssetUnit`, `updateAssetUnitStatus`, and `deleteAssetUnit` capacity/counter invariants; validated PO line `qty <= 0` and negative/non-finite `unitCost` before header insert; prevented cancelled-only orders from consuming sequential `INV` numbers; persisted rental-line deductions when `totalReturnQty <= 0` and synced settlement status; filtered `partyType = 'Supplier'` in `getSupplierPurchaseOrderRows`; hardened `DesktopGoogleOAuth` with constant-time `state` comparison, PKCE S256, and `invalid_grant` cleanup; and enforced `flutter_secure_storage` / `RMENC2` / atomic backup locks
- **UI & Cross-Form-Factor Parity:** Added `rowKeyEquals` to all 8 `AdaptiveMasterDetail` callers; deduplicated core-tab scoped exports across Mobile, Tablet, and Desktop (`_coreTabExportConfig`); enabled Command Palette on `tabletLandscape` and embedded `Backup & Restore` in desktop shell; added disabled visual state to `AppUI.pillToggle` when locking account `subtype` on edit; reflowed `_CashAccountsSheet` into a 2-row layout with `48×48` tap targets for `< 360 dp` screens; aligned E&R balance chips and payment method tags with `PaymentHistoryScreen`; clamped `showDatePicker` dates; added `mounted` guards before deletes; and refreshed `DemoBusinessSeeder` for DB `v63` with strictly fictional entities
- **Version Bump (v3.6.0 / Build 32 / DB v63):** Synced across `pubspec.yaml`, `lib/main.dart`, `README.md`, `docs/index.html`, `windows/installer/rental_erp.iss`, and Fastlane changelog `32.txt`

🗑️ Removed:
- **Pre-v3.0.0 (`< v55`) Legacy Schema Migrations:** Retired legacy `< v55` migration code, pre-`v55` `healSchema()` blocks, and `v53`/`v54` Drift snapshots (`BackupService` now blocks pre-`v55` restores with guidance to upgrade through `v3.5.0` first)
- **Redundant E&R Balance Header Rows:** Removed duplicated Cash/Bank aggregate balances in Expense & Revenue in favor of chips strictly reflecting created accounts (plus conditional `Unassigned`)
