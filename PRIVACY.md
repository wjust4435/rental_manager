# Privacy Policy & Terms & Conditions

Last updated: 2026-12-26

Rental ERP *(formerly Rental Manager)* is an **offline-first** application designed for local control over your business records, with **optional** user-initiated Google Drive backup.

## Privacy Policy

### Offline-First & No Developer Servers
- **No Internet Required for Daily Work:** Inventory, orders, customers, suppliers, invoices, ledgers, Credit/Debit Notes, and reports run 100% locally on your device in a private SQLite database.
- **No Developer Cloud, Ads, or Telemetry:** The app has no developer-operated backend servers, displays no ads, and collects no usage analytics or crash telemetry.

### Optional Google Services & Google Drive Backup
*(Available on standard and Google Play builds; hidden on F-Droid builds.)*

- **Strictly Opt-In:** Google Sign-In and Google Drive backup are **disabled until you explicitly connect a Google account** under **Settings → Backup & Restore**.
- **Scope Requested (`drive.file` only):** The app requests only the minimum OAuth scope `https://www.googleapis.com/auth/drive.file`. This allows the app to create, view, download, and prune **only** backup files it created inside a visible **`Rental Manager Backups/`** folder in *your own* Google Drive. The app **cannot** access, read, modify, or delete any other files in your Drive.
- **Data Accessed & Stored in Your Drive:**
  - **Connected Google Account Email:** Stored locally on your device solely to display which account is connected.
  - **Backup Snapshot Files (`.zip` or encrypted `.zip.enc`):** Uploaded directly from your device to your own Google Drive folder over HTTPS—never routed through any developer server.
  - **Compact File Metadata (`appProperties`):** Stores only a random install `deviceId`, device display name, creation timestamp, encryption flag, and aggregate record counts (e.g., counts of orders, POs, and payments) so the app can warn before overwriting a newer backup from another device. No customer names, phone numbers, tax IDs, or financial amounts are placed in metadata.
- **Background Auto-Backup:** If you enable **Auto-Backup** with **Google Drive** or **Local Folder + Google Drive**, scheduled backups run automatically in the background using Android WorkManager according to your chosen schedule.
- **Google API Services Limited Use Disclosure:** Rental ERP's use and transfer of information received from Google APIs adheres to the [Google API Services User Data Policy](https://developers.google.com/terms/api-services-user-data-policy), including the Limited Use requirements. Google user data is used solely to provide user-facing backup and restore functionality and is never sold, shared with third parties, or used for advertising, profiling, or AI training.
- **Revoking Access & Deleting Cloud Data:** You can disconnect at any time under **Settings → Backup & Restore → Disconnect**, delete backup files directly from the **`Rental Manager Backups/`** folder in Google Drive, or revoke OAuth permissions at [myaccount.google.com/permissions](https://myaccount.google.com/permissions).

### Manual Update Checks
- On direct-distribution builds (GitHub/GitLab), tapping **Settings → Check for Updates** sends a read-only HTTPS GET request to public GitHub and GitLab release APIs to check for newer versions and download the SHA-256 verified APK. No business or personal app data is transmitted (servers receive only standard HTTP metadata such as your IP address and `User-Agent`).
- Google Play and F-Droid builds omit the in-app updater and package installer.

### Data Stored Locally
- Inventory items, categories, depreciation settings, and maintenance logs
- Customer and supplier profiles, tax IDs, and payment terms
- Rental orders, direct sales, purchase orders, vendor bills, invoices, Credit/Debit Notes, and payment history records
- Business profile details (logo, tax setup, bank/payment details) used in PDF and report exports
- App preferences, local backup files (in the default app folder or a folder you select via Android Storage Access Framework), and verified media attachments

### Backups, Encryption & User Control
- You can create manual or scheduled local `.zip` backups (SQLite database, logo, and SHA-256 verified attachments) and export Excel (`.xlsx`) and PDF reports.
- **Optional Password Encryption:** Enabling **Backup Password** encrypts new backups on-device using AES-256-GCM with PBKDF2-HMAC-SHA256 (`RMENC2`, 600,000 iterations) as `.zip.enc` files *before* saving locally or uploading to Google Drive.
- **Local Data Control:** You can edit, cancel, reverse, or delete entries directly inside the app at any time. Uninstalling the app removes its local database and preferences; exported files and Google Drive backups remain under your control until you delete them.

## Terms & Conditions

- **License:** Released under the GNU General Public License v3.0 or later (`GPL-3.0-or-later`). The software is provided **"AS IS"**, without warranty of any kind, express or implied, including merchantability, fitness for a particular purpose, or uninterrupted availability.
- **Snapshots, Not Live Multi-Device Sync:** Backup & Restore saves whole-database snapshots for recovery or sequential device handoff—it is **not** real-time multi-device sync. Editing simultaneously on two devices and restoring an older snapshot can overwrite newer records.
- **Forgotten Encryption Passwords:** Because encryption is performed locally with no developer backdoor or password-recovery server, **forgotten backup passwords cannot be recovered**. You are solely responsible for safeguarding your encryption password and backup files.
- **Third-Party Services:** Optional Google Drive backup relies on Google Services and is governed by [Google's Terms of Service](https://policies.google.com/terms) and [Privacy Policy](https://policies.google.com/privacy). The app author is not responsible for Google Drive outages, quota limits, account lockouts, or third-party service changes.
- **Tax, Accounting & Legal Compliance:** Built-in region presets, tax slabs, rounding rules, financial reports, and PDF/Excel exports are calculation and bookkeeping aids only. You are solely responsible for verifying tax rates, HSN/tax codes, registration numbers, invoices, and statutory filings with a qualified accountant/CPA in your jurisdiction.
- **Limitation of Liability:** To the maximum extent permitted by applicable law, the author and contributors are not liable for any data loss, financial loss, tax penalty, or indirect damages arising from use of the app, loss of device/backups, or misconfigured tax/accounting settings.

## Contact

- GitHub: https://github.com/wjust4435/rental_manager
- GitLab: https://gitlab.com/wjust4435/rental_manager
