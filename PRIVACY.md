# Privacy Policy & Terms

Last updated: 2026-12-05

Rental Manager is an **offline-first** application designed for complete local control over your business records.

## Offline-First & Data Collection

- **No Internet Required for Daily Work:** Inventory, orders, customers, suppliers, invoices, ledgers, and reports run 100% locally on your device in a private SQLite database.
- **No Cloud Sync, Ads, or Telemetry:** The app never uploads your business records, customer data, or usage analytics to any server.
- **Manual Update Checks Only:** Network access (`INTERNET` permission) is used **only** when you manually tap **Settings → Check for Updates**. That action sends a read-only HTTPS GET request to public GitHub and GitLab release APIs to check the latest version number and release links. No business or personal app data is transmitted (though GitHub/GitLab servers receive standard connection metadata such as your IP address and app version `User-Agent`).

## Data Stored Locally

- Inventory items, categories, depreciation settings, and maintenance logs
- Customer and supplier details
- Rental orders, purchase orders, invoices, and payment history records
- Business profile details (logo, tax setup, bank/payment details) used in PDF output
- App preferences and local attachments

## Backups & User Control

- You can manually export and restore encrypted-free local `.zip` backup bundles containing your database and verified media attachments.
- Backup files contain sensitive business records—you are responsible for where exported backup files are stored or shared.
- You can edit, cancel, or reverse entries directly inside the app at any time.

## Terms & Disclaimer

- **License:** Released under the GNU General Public License v3.0 or later (`GPL-3.0-or-later`). Provided **"AS IS"** without warranty of any kind.
- **Tax & Accounting Compliance:** Built-in region defaults, tax slabs, and financial reports are calculation tools only. You are solely responsible for verifying tax rates, registration numbers, and statutory compliance in your jurisdiction with a qualified accountant/CPA.
- **Data Responsibility:** Because all records are stored locally with no remote cloud copy, please keep regular local backups before uninstalling or switching devices.

## Contact

- GitHub: https://github.com/wjust4435/rental_manager
- GitLab: https://gitlab.com/wjust4435/rental_manager
