# Rental Manager
**Professional offline-first rental management system for Android**

Comprehensive Flutter application for rental businesses to manage inventory, customers, orders, invoices, payments, and financial reporting—all from a local SQLite database with zero internet dependency.

## License
GNU General Public License v3.0 or later (GPL-3.0-or-later). See [LICENSE](LICENSE).

---
## Current Version

- **App Version:** `2.8.7`
- **Database Schema:** `v41`
- **Platform:** Android (Flutter)

---

## Core Philosophy
- **100% Offline** – Offline-first architecture, complete data privacy
- **Multi-Business Support** – Manage multiple rental accounts
- **Professional Invoicing** – A4 and 57mm thermal PDF formats

---

## Key Features

### 📊 Dashboard
Real-time metrics (total items, active rental items & invoice counts, returned items, customers), **Receivables (A/R)** & **Payables (A/P)** summary cards, customizable Quick Actions (up to 6 shortcuts including `New Rental` and `New PO`), order-grouped overdue rental alerts, and Top 5 customers by revenue.

### 🏢 Multi-Business Management
Account switcher, separate databases per business, verified business logo, tax configuration (GST/VAT/Sales Tax), UPI QR code generation, fiscal year setup.

### 📦 Inventory
Item tracking with categories, supplier linking, item-wise default tax rates, HSN/tax codes, daily/monthly billing units, availability checks, depreciation tracking, maintenance logs, search & filter.

### 👥 Parties (Customers & Suppliers)
Unified Customers & Suppliers directory, auto-generated Customer IDs (`C0001`, etc.) & Supplier IDs (`S0001`, etc.) with customizable prefixes/sequences, blacklist flags, lifetime statistics, risk alerts (bad debt warnings), direct phone dialing.

### 🛒 Rental Orders
Multi-item orders, walk-in or saved customers, daily or monthly calendar-anniversary proration, item-wise tax slabs, full/partial returns, damaged/lost tracking, penalty fees, order cancellation, automatic inventory restoration.

### 💰 Payments & Ledgers
**Outstanding Tab:** Unified A/R & A/P ledger with filters (All/Amount Due/Refund Due), smart invoice/PO search, payment & refund recording, discounts, bad debt write-offs.  
**History Tab:** Complete transaction log for both customers and vendors, payment method tracking, timestamp display, search & filter.

### 📋 POs & Bills
Supplier Purchase Orders & Vendor Bills, pending PO vs received Vendor Bill workflow, full and 3-field partial receiving (`Accepted`, `Damaged/Rej`, `Deduct`), vendor payment logs, inventory integration, PO cancellation, attachments.

### 📈 Financial Reports
- **P&L Statement:** Gross revenue, EBITDA, depreciation (SLM/WDV), bad debt, net profit
- **A/R & A/P Aging Summary:** Receivables and Payables by aging buckets (Current, 1-30, 31-60, 61-90, 90+ days)
- **Tax Liability:** Fiscal year output tax vs PO Input Tax Credit (ITC), slab-wise breakdown
- **Inventory Valuation:** Acquisition cost, book value, accumulated depreciation

### 💸 Expense & Revenue Tracking
Operating expenses & non-operational income with categories, payment methods, vendor association, affects P&L calculations.

### 📉 Losses & Bad Debt
Write-off tracking, recovery workflow, dedicated losses screen, customer lifetime stats integration.

### 📄 Document Center & Professional Invoicing
Unified **Document Center** (`Sales Docs (A/R)` & `Purchase Docs (A/P)`) for Proformas, Final Invoices, Purchase Orders, and Vendor Bills with 1-tap PDF preview, share, and attachments.  
**PDF Features:** A4/57mm thermal formats, tax modes (Exclusive/Inclusive), item-wise tax slabs (CGST/SGST/GST/VAT), business branding & optional logo, UPI QR codes, itemized breakdowns, preview/share/print.

### 🔔 Smart Notifications
Overdue rental alerts, pending payment reminders, daily summary digest (fires once per day max), custom notification icon matching app branding, individual toggles.

### ⚙️ Settings
**Appearance:** Light/Dark/System theme, 3 app icon variants (`icon2` default), UI density (`Compact` default / `Comfortable`), font size, font style (`IBM Plex Sans Condensed` / `Roboto`).  
**Business:** Currency symbol, overdue threshold, Customer Auto-ID & Supplier Auto-ID prefixes/sequences, PDF signature toggles, Logo on 57mm Thermal toggle, invoice editing permissions.  
**Dashboard:** Top customers toggle, payment timestamp toggle.  
**Regional:** Date format, time format (12h/24h), language (English).  
**About:** Manual Check for Updates (GitHub & GitLab releases).

### 💾 Backup & Restore & Media Integrity
Self-contained `.zip` backup/restore (SQLite database + business logo + SHA-256 verified attachments + integrity manifest), legacy `.db` restore support, and attachment integrity diagnostics.

---

## Technology Stack

| Component         | Technology                     |
|-------------------|--------------------------------|
| Framework         | Flutter (Dart)                 |
| Database          | SQLite  `sqflite`              |
| PDF Generation    | `pdf`, `printing`              |
| File Operations   | `file_picker`, `path_provider` |
| Backup & Integrity| `archive`, `crypto`, `image`   |
| Sharing           | `share_plus`                   |
| Notifications     | `flutter_local_notifications`  |
| Charts            | `fl_chart`                     |
| Preferences       | `shared_preferences`           |
| Device Actions    | `url_launcher`                 |

---

## Offline & Privacy

- **Offline-First:** All business data is stored locally in SQLite on device (`INTERNET` permission is used only when manually tapping *Check for Updates*)
- **No Telemetry:** No external analytics or background data uploads
- **User Control:** Manual backup/restore only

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
```