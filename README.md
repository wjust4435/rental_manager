# Rental ERP *(formerly Rental Manager)*
**Professional offline-first rental ERP & rental management app for Android**

Comprehensive Flutter application for rental businesses to manage inventory, customers, suppliers, orders, invoices, payments, credit/debit notes, and financial reporting—all from a local SQLite database with zero internet dependency.

## License
GNU General Public License v3.0 or later (GPL-3.0-or-later). See [LICENSE](LICENSE).

---
## Current Version

- **App Version:** `3.5.0`
- **Database Schema:** `v62`
- **Languages:** English, Español, Français, Português, Deutsch, Bahasa Indonesia *(auto-follows device language; falls back to English)*
- **Platform:** Android (Phone & Tablet) & Windows Desktop x64 (Flutter)
- **Showcase & Interactive App Demo:** [rental-manager-ab0a02.gitlab.io](https://rental-manager-ab0a02.gitlab.io/) *(Mirror: [GitHub Pages](https://wjust4435.github.io/rental_manager/))*

---

## Core Philosophy
- **100% Offline** – Offline-first architecture, complete data privacy
- **Multi-Business Support** – Manage multiple rental accounts plus an isolated **Demo Business** sandbox
- **Professional Invoicing** – A4 and 57mm thermal PDF formats

---

## Showcase & Screens

<p align="center">
  <a href="https://rental-manager-ab0a02.gitlab.io/#screenshots">
    <img src="docs/assets/promo/promo_01_dashboard.png" width="23.5%" alt="Run your shop 100% offline — Dashboard" />
    <img src="docs/assets/promo/promo_02_inventory.png" width="23.5%" alt="Every item & stock at a glance — Inventory" />
    <img src="docs/assets/promo/promo_03_rentals.png" width="23.5%" alt="Daily & monthly rentals in 1 tap — Active Rentals" />
    <img src="docs/assets/promo/promo_04_ledgers.png" width="23.5%" alt="Never miss a due in A/R & A/P — Payment Ledgers" />
    <br />
    <img src="docs/assets/promo/promo_05_history.png" width="23.5%" alt="Bulk batches & full audit log — Ledger History" />
    <img src="docs/assets/promo/promo_06_docs.png" width="23.5%" alt="A4 GST PDFs & 57mm thermal — Document Center" />
    <img src="docs/assets/promo/promo_07_reports.png" width="23.5%" alt="True profit, aging & tax liability — Financial Reports" />
    <img src="docs/assets/promo/promo_08_multibiz.png" width="23.5%" alt="Multi-business & .zip backups — Navigation Drawer" />
    <br />
    <img src="docs/assets/promo/promo_hero_banner.png" width="96%" alt="Rental Manager — Manage any equipment or shop rental business 100% offline" />
  </a>
</p>

<p align="center">
  <strong><a href="https://rental-manager-ab0a02.gitlab.io/">Try the Interactive App Preview (All 18 Screens) &rarr;</a></strong>
</p>

---

## Key Features

### 📊 Dashboard
Real-time metrics (total items, active rental items & invoice counts, returned items, customers), **Receivables (A/R)** & **Payables (A/P)** summary cards, customizable Quick Actions (up to 6 shortcuts including `New Rental` / `New Order` and `New PO`), order-grouped overdue rental & pending-delivery alerts, overdue PO delivery alerts, and Top 5 customers by revenue.

### 🏢 Multi-Business Management
Account switcher, separate databases per business, verified business logo, per-business **Country / Region**, **Currency Symbol**, tax configuration (GST/VAT/Sales Tax/Consumption Tax), global **Bank Account Details** (IFSC / Routing / Sort Code / BSB / IBAN / SWIFT), conditional **UPI QR** (India) or **Payment Link QR** (Global), fiscal year setup.

### 📦 Inventory
Compact high-density item cards with searchable normalized category tags (whitespace/case duplicate prevention & long-press category rename/merge), clickable `Out` stock summary (`Out / Reserved` bottom sheet showing active renters and `SALE PENDING` orders), dual **Rental Rate** & **Default Sale Price** fields, supplier linking, item-wise default tax rates, HSN/tax codes, daily/monthly billing units, depreciation tracking, maintenance logs, search & filter.

### 👥 Parties (Customers & Suppliers)
Unified Customers & Suppliers directory, auto-generated Customer IDs (`C0001`, etc.) & Supplier IDs (`S0001`, etc.) with customizable prefixes/sequences, per-party default **Payment Terms** (`Off`, `Due on Receipt`, `NET 7/15/30/45/60`, `Custom`), per-party bank account & UPI/payment link details, KYC/document attachments, blacklist flags (preserving audit history without destructive deletion), lifetime statistics, risk alerts (bad debt warnings), direct phone dialing.

### 🛒 Customer Orders (Rentals & Direct Sales — A/R)
Unified **Order Mode Picker** for **Rental Orders** and **Direct Sales**:
- **Rental Orders:** Multi-item orders, auto-generated locked Order/Proforma/Invoice numbers with inline Customer PO/Ref #, expected return dates, live duration-aware order totals breakdown, walk-in or saved customers, daily or monthly calendar-anniversary proration, item-wise tax slabs, 3-field full/partial returns (`Accepted`, `Damaged/Rej`, `Deduct`), lost tracking, penalty fees, settlement discounts, attachments, order cancellation, automatic inventory restoration.
- **Direct Sales (Pending Delivery → Deliver):** Sales Orders (`ORD-...`) reserve inventory (`Out`) without deducting owned stock or accruing revenue/tax until delivered, with optional Delivery Date tracking, Full/Partial Delivery (`INV-...`), and full/post-delivery cancellation support.

### 💰 Payments & Ledgers
**Outstanding Tab:** Unified A/R & A/P ledger with filters (All/Amount Due/Refund Due), smart invoice/PO search, unified single & **Bulk Settle (FIFO)** lump-sum payment/refund recording with custom date/time, symmetric **Payment Tolerance (Round-Off)** auto-clear (`±` tracked separately from discounts/tax), excess overpayment `Refund Due` tracking, flat/% settlement discounts, `⋮` action menu (`Generate PDF`, `Docs`, `Call`, `Profile`, `Attach Proof`), bad debt write-offs.  
**History Tab:** Complete immutable transaction log for both customers and vendors with grouped **Bulk Payment** batch cards (collapsible/expanded via **Tap-to-Expand Card Breakdown**), entry/batch reversal support, tap-to-copy batch/reference/invoice/PO tags (`PAY`/`VPAY`), inline Customer PO/Ref # & Bill #, settlement discount & round-off breakdowns, payment proof attachments (view & add), payment method tracking, timestamp display, search & filter.

### 📋 POs, Vendor Rentals & Bills (A/P)
Unified **Order Mode Picker** for **Purchase Orders (Buy)** and **Rent from Supplier (Hire-In)**:
- **Purchase Orders & Vendor Bills:** Auto-generated locked PO numbers, pending PO vs received Vendor Bill workflow, expected delivery & overdue tracking, full and 3-field partial receiving (`Accepted`, `Damaged/Rej`, `Deduct` with automatic Input Tax Credit reversal on rejected goods), vendor payment logs, inventory integration, PO cancellation, attachments.
- **Vendor Rentals (Hire-In):** Hire equipment from suppliers with daily/monthly billing units, Day-0 zero-charge protection with advance credit tracking, live multi-day accrual, expected return alerts, and `Return` finalization into Vendor Rental Bills.

### 📈 Financial Reports
- **P&L Statement:** Gross revenue (accrued on delivery/return), penalties, discounts, payment round-off (net), bad debt, expenses, net profit
- **A/R & A/P Aging Summary:** Due-date-aware Receivables and Payables by 5 aging buckets (`Current (Not Due)`, `1-30`, `31-60`, `61-90`, `90+` days)
- **Tax Liability:** Fiscal year output tax (excluding undelivered sales) vs received Vendor Bill Input Tax Credit (ITC), slab-wise breakdown
- **Asset Valuation & ROI:** Fleet capital cost, book value, accumulated depreciation (SLM/WDV), and equipment ROI %

### 💸 Expense & Revenue Tracking
Operating expenses & non-operational income with categories, payment methods, vendor association, receipt attachments, affects P&L calculations.

### 📉 Losses & Bad Debt
Write-off tracking, recovery workflow with payment proof attachments and accurate partial-recovery balance tracking, dedicated losses screen, customer lifetime stats integration.

### 📄 Document Center & Professional Invoicing
Unified **Document Center** (`Sales Docs (A/R)` & `Purchase Docs (A/P)`) for Proformas / Sales Orders, Final Invoices, Purchase Orders, and Vendor Bills with 1-tap high-DPI PDF preview, share, and attachments.  
**PDF Features:** A4/57mm thermal formats, tax modes (Exclusive/Inclusive), item-wise tax slabs (CGST/SGST/GST/VAT), payment terms & due dates, business branding & optional logo, UPI/Payment QR codes, itemized breakdowns & settlement discounts/round-off, preview/share/print.

### 🔔 Smart Notifications
Open rental alerts, due-date-aware pending payment reminders, daily summary digest (fires once per day max), custom notification icon matching app branding, individual toggles.

### ⚙️ Settings
**Appearance:** Light/Dark/System theme, UI density (`Compact` default / `Comfortable`), **Tap-to-Expand Card Breakdown** (enabled by default for collapsible order, PO, and bulk payment history cards), font size, font style (`IBM Plex Sans Condensed` / `Roboto`).  
**Business:** Shortcut to per-business Region, Currency & Bank details, open rental alert threshold, symmetric payment tolerance (`±` round-off), Customer Auto-ID & Supplier Auto-ID prefixes/sequences, PDF signature toggles, Logo on 57mm Thermal toggle, invoice editing permissions.  
**Dashboard:** Top customers toggle, payment timestamp toggle.  
**Regional:** App Language (`System Default`, `English`, `Español`, `Français`, `Português`, `Deutsch`, `Bahasa Indonesia`), number grouping format (Match Business Region / Indian / International / European), date format, time format (12h/24h).  
**About:** In-app SHA-256 verified APK updater with Markdown release notes (GitHub/GitLab builds; store-managed on Google Play & F-Droid builds), Privacy & Terms.

### 💾 Backup & Restore, Encryption & Cloud Backup
- **Local Backups:** Manual or scheduled (Daily / Weekly / Monthly) rolling `.zip` snapshots saved to the internal folder or a custom visible Android folder (SAF), containing the SQLite database, business logo, and SHA-256 verified attachments.
- **Optional AES-256-GCM Encryption:** Protect local and cloud backups with a password (`RMENC2`, 600,000 PBKDF2-HMAC-SHA256 iterations, `.zip.enc`) computed in a background isolate.
- **Optional Google Drive Backup:** Opt-in upload/restore inside a visible **`Rental Manager Backups/`** folder using the minimal `drive.file` scope (hidden on F-Droid builds), with cross-device overwrite warnings and automatic retention pruning.
- **Safe Restore:** Verifies SQLite integrity before swapping, creates a pre-restore safety snapshot, rolls back automatically on failure, and refreshes the workspace immediately. Legacy `.db` restore is also supported.

---

## Technology Stack

| Component         | Technology                     |
|-------------------|--------------------------------|
| Framework         | Flutter (Dart)                 |
| Database          | SQLite (`drift`, `sqlite3`)    |
| PDF & Excel       | `pdf`, `printing`, custom OOXML `.xlsx` writer |
| File Operations   | `file_picker`, `path_provider` |
| Backup & Integrity| `archive`, `crypto`, `cryptography`, `image` |
| Cloud & Scheduling| `google_sign_in`, `http`, `workmanager` *(Drive opt-in; hidden on F-Droid)* |
| Sharing           | `share_plus`                   |
| Notifications     | `flutter_local_notifications`  |
| Charts            | `fl_chart`                     |
| Preferences       | `shared_preferences`           |
| Device Actions    | `url_launcher`                 |
| Release Notes     | `flutter_markdown_plus`        |

---

## Offline & Privacy

- **Offline-First:** All business data is stored locally in SQLite on your device. No internet connection is required for daily operations.
- **Limited Network Use:** `INTERNET` permission is used only for:
  - **Optional Google Drive Backup** (strictly opt-in via the minimal `drive.file` scope, saving only inside `Rental Manager Backups/` in your own Google Drive; hidden on F-Droid builds)
  - **Manual Update Checks** on GitHub/GitLab builds (read-only HTTPS requests to public release APIs; omitted on Google Play and F-Droid builds)
- **No Developer Servers, Ads, or Telemetry:** Zero developer cloud backend, ads, or analytics — see [PRIVACY.md](PRIVACY.md) for the full Privacy Policy (including Google API Limited Use disclosure) & Terms & Conditions.

---

## Getting Started

```bash
# Clone repository
git clone https://gitlab.com/wjust4435/rental_manager.git
cd rental_manager

# Install dependencies
flutter clean
flutter pub get

# Run app
flutter run
```

### Release Build

```bash
flutter build apk --release --split-per-abi
# Output: build/app/outputs/flutter-apk/

# F-Droid / Store-managed build (disables manual GitHub/GitLab update checker)
flutter build apk --release --dart-define=FLAVOR=fdroid
```