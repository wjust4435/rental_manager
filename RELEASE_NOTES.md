Official release for version v3.0.0. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.11.0 → v3.0.0)**

✨ Added:
- **Credit Notes (A/R), Debit Notes (A/P) & Deduction Claims (SQLite v55):** Full itemized lifecycle (Pending Claim → Partial/Full Approval → Issued → Bulk Settle Allocation → Refund → Void) with CPA-compliant A4 & 57mm thermal PDFs, attachments, and strict A/R ↔ A/P parity
- **Cash & Bank Opening Balances, Transfers & Reimbursements (SQLite v54):** Dedicated Cash & Bank balance ledger with inter-account transfers, opening dates, bad-debt recovery tracking, and atomic reversals
- **CN/DN Bulk Settle & Audit-Safe Batch Vouchers:** Apply open Credit/Debit Notes alongside cash or at ₹0.00 cash in Bulk Settle; every settlement carries a unique sequential `PAY`/`VPAY` voucher ID, exact invoice → CN/DN → net cash `BREAKOUT`, and full sibling batch retention during search
- **Universal Global Currency Formatting:** Single rule handling symbol currencies (`-₹200.00`, `-$200.00`) and ISO 3-letter codes (`-SEK 200.00`, `-DKK 200.00`) with negative-zero suppression (`₹0.00`) across UI, P&L, and PDFs
- **Expense & Revenue Filters + Normalized Categories:** Filter sheet by type (`All`, `Expenses`, `Revenues`, `Transfers`), account (`Cash`/`Bank`), category, vendor, and date preset (`This Month`, `Last Month`, `This FY`, `Custom`), with whitespace/case-normalized category rename/merge and vendor suggestions
- **Shimmer Skeleton Loading & Unified Mode Badges:** Added `AppUI.skeletonCard`/`skeletonListView` placeholders, centralized `AppUI.orderModeTag` (`RENTAL`, `SALE`, `BUY`, `HIRE-IN`, `CN`, `DN`, `CLAIM`, `CANCELLED`), dedicated `VendorOrdersManagerScreen`, and a 3rd **Credit Notes / Debit Notes** tab in Document Center

🔧 Modified:
- **Exact CN/DN Traceability & Search:** Order, PO, History, Outstanding, and CN/DN Manager cards display exact copyable note numbers and target invoices/POs; search works for both invoices/POs and allocated CN/DN numbers across all screens
- **Cleaner High-Density Cards:** Renamed `PURCHASE` tag to `BUY` (symmetrical with `SALE`), removed redundant overdue/CN/split/payment pills, aligned tax labels (`(12% tax)`), shortened collapsed card summaries (`Total:` / `Est:` + `Paid:` / `Adv:` first), fixed `Record Refund` on cancelled invoices, and improved Dashboard wording & search bar accessibility
- **Expanded Demo Business Seeder & Web Preview:** Added CN/DN split bulk settle and ₹0-cash scenarios on both A/R and A/P, fixed seeded negative audit signs and sequential batch IDs, refreshed Fastlane screenshots, and updated the interactive web demo in `docs/index.html`
- **App & Schema Versions:** Updated app version to `3.0.0` (build `26`) and database schema to `v55`

🗑️ Removed:
- **Duplicate Tag & Clutter Styling:** Removed redundant `Method: Split (...)` tags, `DELIVERY OVERDUE` / `RETURN OVERDUE` header pills, duplicate CN/DN status/amount lines, loud teal styling on CN/DN and round-off adjustments, and the blank `Batch:` tag edge case
