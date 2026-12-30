import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rental ERP'**
  String get appTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @tabDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get tabDashboard;

  /// No description provided for @tabInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get tabInventory;

  /// No description provided for @tabRentals.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabRentals;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get tabHistory;

  /// No description provided for @drawerManagement.
  ///
  /// In en, this message translates to:
  /// **'MANAGEMENT'**
  String get drawerManagement;

  /// No description provided for @drawerBusinessInfo.
  ///
  /// In en, this message translates to:
  /// **'Business Info'**
  String get drawerBusinessInfo;

  /// No description provided for @drawerParties.
  ///
  /// In en, this message translates to:
  /// **'Parties'**
  String get drawerParties;

  /// No description provided for @drawerTransactions.
  ///
  /// In en, this message translates to:
  /// **'TRANSACTIONS'**
  String get drawerTransactions;

  /// No description provided for @drawerPosAndBills.
  ///
  /// In en, this message translates to:
  /// **'POs & Bills'**
  String get drawerPosAndBills;

  /// No description provided for @drawerLedgers.
  ///
  /// In en, this message translates to:
  /// **'Ledgers (A/R ↔ A/P)'**
  String get drawerLedgers;

  /// No description provided for @drawerCreditDebitNotes.
  ///
  /// In en, this message translates to:
  /// **'Credit & Debit Notes'**
  String get drawerCreditDebitNotes;

  /// No description provided for @drawerDocumentCenter.
  ///
  /// In en, this message translates to:
  /// **'Document Center'**
  String get drawerDocumentCenter;

  /// No description provided for @drawerAccounting.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNTING'**
  String get drawerAccounting;

  /// No description provided for @drawerFinancialReports.
  ///
  /// In en, this message translates to:
  /// **'Financial Reports'**
  String get drawerFinancialReports;

  /// No description provided for @drawerExpenseRevenue.
  ///
  /// In en, this message translates to:
  /// **'Expense & Revenue'**
  String get drawerExpenseRevenue;

  /// No description provided for @drawerLossesBadDebt.
  ///
  /// In en, this message translates to:
  /// **'Losses & Bad Debt'**
  String get drawerLossesBadDebt;

  /// No description provided for @drawerDataSystem.
  ///
  /// In en, this message translates to:
  /// **'DATA & SYSTEM'**
  String get drawerDataSystem;

  /// No description provided for @drawerExportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export Backup (.zip)'**
  String get drawerExportBackup;

  /// No description provided for @drawerImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import Backup (.zip/.db)'**
  String get drawerImportBackup;

  /// No description provided for @drawerVerifyAttachments.
  ///
  /// In en, this message translates to:
  /// **'Verify Attachments'**
  String get drawerVerifyAttachments;

  /// No description provided for @dashTotalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get dashTotalItems;

  /// No description provided for @dashActiveRentalItems.
  ///
  /// In en, this message translates to:
  /// **'Active Rental Items'**
  String get dashActiveRentalItems;

  /// No description provided for @dashCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get dashCustomers;

  /// No description provided for @dashReturnedItems.
  ///
  /// In en, this message translates to:
  /// **'Returned Items'**
  String get dashReturnedItems;

  /// No description provided for @dashReceivablesAr.
  ///
  /// In en, this message translates to:
  /// **'Receivables (A/R)'**
  String get dashReceivablesAr;

  /// No description provided for @dashPayablesAp.
  ///
  /// In en, this message translates to:
  /// **'Payables (A/P)'**
  String get dashPayablesAp;

  /// No description provided for @dashQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get dashQuickActions;

  /// No description provided for @dashEditQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Edit Quick Actions'**
  String get dashEditQuickActions;

  /// No description provided for @dashCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get dashCustomize;

  /// No description provided for @dashQuickSetup.
  ///
  /// In en, this message translates to:
  /// **'Quick Setup'**
  String get dashQuickSetup;

  /// No description provided for @dashSetupStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Set Business Info, Region & Tax'**
  String get dashSetupStep1;

  /// No description provided for @dashSetupStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Add Inventory Materials'**
  String get dashSetupStep2;

  /// No description provided for @dashSetupStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Add a Customer & First Rental'**
  String get dashSetupStep3;

  /// No description provided for @dashOverdueOrders.
  ///
  /// In en, this message translates to:
  /// **'Overdue Customer Orders'**
  String get dashOverdueOrders;

  /// No description provided for @dashOverduePos.
  ///
  /// In en, this message translates to:
  /// **'Overdue POs / Returns'**
  String get dashOverduePos;

  /// No description provided for @dashDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dashDismiss;

  /// No description provided for @dashRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get dashRetry;

  /// No description provided for @qaNewRental.
  ///
  /// In en, this message translates to:
  /// **'New Rental'**
  String get qaNewRental;

  /// No description provided for @qaNewPo.
  ///
  /// In en, this message translates to:
  /// **'New PO'**
  String get qaNewPo;

  /// No description provided for @qaLedgers.
  ///
  /// In en, this message translates to:
  /// **'Ledgers'**
  String get qaLedgers;

  /// No description provided for @qaBizInfo.
  ///
  /// In en, this message translates to:
  /// **'Biz Info'**
  String get qaBizInfo;

  /// No description provided for @qaProforma.
  ///
  /// In en, this message translates to:
  /// **'Proforma'**
  String get qaProforma;

  /// No description provided for @qaInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get qaInvoice;

  /// No description provided for @qaParties.
  ///
  /// In en, this message translates to:
  /// **'Parties'**
  String get qaParties;

  /// No description provided for @qaInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get qaInventory;

  /// No description provided for @qaReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get qaReports;

  /// No description provided for @businessInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Info'**
  String get businessInfoTitle;

  /// No description provided for @partiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Parties'**
  String get partiesTitle;

  /// No description provided for @tabCustomers.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMERS'**
  String get tabCustomers;

  /// No description provided for @tabSuppliers.
  ///
  /// In en, this message translates to:
  /// **'SUPPLIERS'**
  String get tabSuppliers;

  /// No description provided for @posAndBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'POs & Bills'**
  String get posAndBillsTitle;

  /// No description provided for @tabPurchaseOrder.
  ///
  /// In en, this message translates to:
  /// **'PURCHASE ORDER'**
  String get tabPurchaseOrder;

  /// No description provided for @tabVendorBill.
  ///
  /// In en, this message translates to:
  /// **'SUPPLIER BILL'**
  String get tabVendorBill;

  /// No description provided for @ledgerCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer Ledger'**
  String get ledgerCustomer;

  /// No description provided for @ledgerVendor.
  ///
  /// In en, this message translates to:
  /// **'Supplier Ledger'**
  String get ledgerVendor;

  /// No description provided for @tabOutstanding.
  ///
  /// In en, this message translates to:
  /// **'OUTSTANDING'**
  String get tabOutstanding;

  /// No description provided for @tabLedgerHistory.
  ///
  /// In en, this message translates to:
  /// **'HISTORY'**
  String get tabLedgerHistory;

  /// No description provided for @ledgerTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get ledgerTotalDue;

  /// No description provided for @ledgerTotalRefunds.
  ///
  /// In en, this message translates to:
  /// **'Total Refunds'**
  String get ledgerTotalRefunds;

  /// No description provided for @ledgerTotalOverpaid.
  ///
  /// In en, this message translates to:
  /// **'Total Overpaid'**
  String get ledgerTotalOverpaid;

  /// No description provided for @ledgerAllSettled.
  ///
  /// In en, this message translates to:
  /// **'All ledgers are settled!'**
  String get ledgerAllSettled;

  /// No description provided for @docsSales.
  ///
  /// In en, this message translates to:
  /// **'Sales Docs'**
  String get docsSales;

  /// No description provided for @docsPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase Docs'**
  String get docsPurchase;

  /// No description provided for @tabProformas.
  ///
  /// In en, this message translates to:
  /// **'PROFORMAS'**
  String get tabProformas;

  /// No description provided for @tabInvoices.
  ///
  /// In en, this message translates to:
  /// **'INVOICES'**
  String get tabInvoices;

  /// No description provided for @tabCreditNotes.
  ///
  /// In en, this message translates to:
  /// **'CREDIT NOTES'**
  String get tabCreditNotes;

  /// No description provided for @tabPos.
  ///
  /// In en, this message translates to:
  /// **'POs'**
  String get tabPos;

  /// No description provided for @tabVendorBills.
  ///
  /// In en, this message translates to:
  /// **'SUPPLIER BILLS'**
  String get tabVendorBills;

  /// No description provided for @tabDebitNotes.
  ///
  /// In en, this message translates to:
  /// **'DEBIT NOTES'**
  String get tabDebitNotes;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Reports'**
  String get reportsTitle;

  /// No description provided for @tabProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'PROFIT & LOSS'**
  String get tabProfitLoss;

  /// No description provided for @tabAgingSummary.
  ///
  /// In en, this message translates to:
  /// **'AGING SUMMARY'**
  String get tabAgingSummary;

  /// No description provided for @tabTaxLiability.
  ///
  /// In en, this message translates to:
  /// **'TAX LIABILITY'**
  String get tabTaxLiability;

  /// No description provided for @tabAssetRoi.
  ///
  /// In en, this message translates to:
  /// **'ASSET ROI'**
  String get tabAssetRoi;

  /// No description provided for @plIncomeStatement.
  ///
  /// In en, this message translates to:
  /// **'Income Statement'**
  String get plIncomeStatement;

  /// No description provided for @plRentalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Rental Revenue'**
  String get plRentalRevenue;

  /// No description provided for @plDirectSalesRevenue.
  ///
  /// In en, this message translates to:
  /// **'Direct Sales Revenue'**
  String get plDirectSalesRevenue;

  /// No description provided for @plDamagesPenalties.
  ///
  /// In en, this message translates to:
  /// **'Damages & Penalties'**
  String get plDamagesPenalties;

  /// No description provided for @plOtherRevenue.
  ///
  /// In en, this message translates to:
  /// **'Other Revenue'**
  String get plOtherRevenue;

  /// No description provided for @plPaymentRoundOff.
  ///
  /// In en, this message translates to:
  /// **'Payment Round-Off (Net)'**
  String get plPaymentRoundOff;

  /// No description provided for @plDeductionsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Deductions & Expenses'**
  String get plDeductionsExpenses;

  /// No description provided for @plDiscountsGiven.
  ///
  /// In en, this message translates to:
  /// **'Discounts Given'**
  String get plDiscountsGiven;

  /// No description provided for @plBadDebtWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Bad Debt Written Off'**
  String get plBadDebtWrittenOff;

  /// No description provided for @plVendorEquipmentHire.
  ///
  /// In en, this message translates to:
  /// **'Supplier Equipment Hire'**
  String get plVendorEquipmentHire;

  /// No description provided for @plOperationalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Operational Expenses'**
  String get plOperationalExpenses;

  /// No description provided for @plNetProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'NET PROFIT / LOSS'**
  String get plNetProfitLoss;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get sectionAppearance;

  /// No description provided for @sectionBusiness.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS'**
  String get sectionBusiness;

  /// No description provided for @sectionDashboard.
  ///
  /// In en, this message translates to:
  /// **'DASHBOARD'**
  String get sectionDashboard;

  /// No description provided for @sectionNotifications.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get sectionNotifications;

  /// No description provided for @sectionScheduledDigests.
  ///
  /// In en, this message translates to:
  /// **'SCHEDULED DIGESTS'**
  String get sectionScheduledDigests;

  /// No description provided for @sectionRegional.
  ///
  /// In en, this message translates to:
  /// **'REGIONAL'**
  String get sectionRegional;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get sectionAbout;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @uiDensityLabel.
  ///
  /// In en, this message translates to:
  /// **'UI Density'**
  String get uiDensityLabel;

  /// No description provided for @fontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSizeLabel;

  /// No description provided for @fontStyleLabel.
  ///
  /// In en, this message translates to:
  /// **'Font Style'**
  String get fontStyleLabel;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystemDefault;

  /// No description provided for @languageFollowsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Follows your Android device language'**
  String get languageFollowsAndroid;

  /// No description provided for @numberFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Number Format'**
  String get numberFormatLabel;

  /// No description provided for @dateFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormatLabel;

  /// No description provided for @timeFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get timeFormatLabel;

  /// No description provided for @privacyTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Terms'**
  String get privacyTermsLabel;

  /// No description provided for @tellAFriendLabel.
  ///
  /// In en, this message translates to:
  /// **'Tell a Friend'**
  String get tellAFriendLabel;

  /// No description provided for @tellAFriendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share the app with others'**
  String get tellAFriendSubtitle;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @settRegionCurrencyBank.
  ///
  /// In en, this message translates to:
  /// **'Region, Currency & Bank'**
  String get settRegionCurrencyBank;

  /// No description provided for @settOpenRentalAlert.
  ///
  /// In en, this message translates to:
  /// **'Open Rental Alert'**
  String get settOpenRentalAlert;

  /// No description provided for @settPaymentTolerance.
  ///
  /// In en, this message translates to:
  /// **'Payment Tolerance (Round-Off)'**
  String get settPaymentTolerance;

  /// No description provided for @settCustomerAutoId.
  ///
  /// In en, this message translates to:
  /// **'Customer Auto-ID'**
  String get settCustomerAutoId;

  /// No description provided for @settSupplierAutoId.
  ///
  /// In en, this message translates to:
  /// **'Supplier Auto-ID'**
  String get settSupplierAutoId;

  /// No description provided for @settProformaSignatures.
  ///
  /// In en, this message translates to:
  /// **'Proforma Signatures'**
  String get settProformaSignatures;

  /// No description provided for @settInvoiceSignatures.
  ///
  /// In en, this message translates to:
  /// **'Invoice Signatures'**
  String get settInvoiceSignatures;

  /// No description provided for @settLogoOnThermal.
  ///
  /// In en, this message translates to:
  /// **'Logo on 57mm Thermal'**
  String get settLogoOnThermal;

  /// No description provided for @settAllowInvoiceEditing.
  ///
  /// In en, this message translates to:
  /// **'Allow Invoice Editing'**
  String get settAllowInvoiceEditing;

  /// No description provided for @settTopCustomersByRevenue.
  ///
  /// In en, this message translates to:
  /// **'Top Customers by Revenue'**
  String get settTopCustomersByRevenue;

  /// No description provided for @settPaymentHistoryTimeStamp.
  ///
  /// In en, this message translates to:
  /// **'Payment History Time Stamp'**
  String get settPaymentHistoryTimeStamp;

  /// No description provided for @settOverdueAlert.
  ///
  /// In en, this message translates to:
  /// **'Overdue Alert'**
  String get settOverdueAlert;

  /// No description provided for @settPendingPaymentReminder.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment Reminder'**
  String get settPendingPaymentReminder;

  /// No description provided for @settDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily Summary'**
  String get settDailySummary;

  /// No description provided for @settCheckForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get settCheckForUpdates;

  /// No description provided for @settTapToExpand.
  ///
  /// In en, this message translates to:
  /// **'Tap-to-Expand Card Breakdown'**
  String get settTapToExpand;

  /// No description provided for @biBusinessLogo.
  ///
  /// In en, this message translates to:
  /// **'Business Logo'**
  String get biBusinessLogo;

  /// No description provided for @biUploadLogo.
  ///
  /// In en, this message translates to:
  /// **'Upload Logo'**
  String get biUploadLogo;

  /// No description provided for @biChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get biChange;

  /// No description provided for @biRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get biRemove;

  /// No description provided for @biAccountDocs.
  ///
  /// In en, this message translates to:
  /// **'Account Documents & Certificates'**
  String get biAccountDocs;

  /// No description provided for @biAttachDoc.
  ///
  /// In en, this message translates to:
  /// **'Attach Document'**
  String get biAttachDoc;

  /// No description provided for @biBusinessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name *'**
  String get biBusinessName;

  /// No description provided for @biPrimaryPhone.
  ///
  /// In en, this message translates to:
  /// **'Primary Phone'**
  String get biPrimaryPhone;

  /// No description provided for @biAlternatePhone.
  ///
  /// In en, this message translates to:
  /// **'Alternate Phone'**
  String get biAlternatePhone;

  /// No description provided for @biEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get biEmailAddress;

  /// No description provided for @biAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get biAddress;

  /// No description provided for @biRegionCurrencyHeader.
  ///
  /// In en, this message translates to:
  /// **'Region & Currency (Per Business)'**
  String get biRegionCurrencyHeader;

  /// No description provided for @biCountryRegion.
  ///
  /// In en, this message translates to:
  /// **'Country / Region'**
  String get biCountryRegion;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search customers...'**
  String get searchCustomers;

  /// No description provided for @searchSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Search suppliers...'**
  String get searchSuppliers;

  /// No description provided for @searchActivePos.
  ///
  /// In en, this message translates to:
  /// **'Search active POs, hire-ins, suppliers...'**
  String get searchActivePos;

  /// No description provided for @searchVendorBills.
  ///
  /// In en, this message translates to:
  /// **'Search supplier bills...'**
  String get searchVendorBills;

  /// No description provided for @menuNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New Order'**
  String get menuNewOrder;

  /// No description provided for @menuNewPo.
  ///
  /// In en, this message translates to:
  /// **'New PO'**
  String get menuNewPo;

  /// No description provided for @menuStatementHistory.
  ///
  /// In en, this message translates to:
  /// **'Statement / History'**
  String get menuStatementHistory;

  /// No description provided for @menuCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get menuCall;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuEdit;

  /// No description provided for @menuDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get menuDocuments;

  /// No description provided for @menuFlagBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Flag / Blacklist'**
  String get menuFlagBlacklist;

  /// No description provided for @menuRemoveFlag.
  ///
  /// In en, this message translates to:
  /// **'Remove Flag'**
  String get menuRemoveFlag;

  /// No description provided for @menuSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get menuSharePdf;

  /// No description provided for @menuAttachProof.
  ///
  /// In en, this message translates to:
  /// **'Attach Proof'**
  String get menuAttachProof;

  /// No description provided for @menuOpenPaymentLedger.
  ///
  /// In en, this message translates to:
  /// **'Open in Payment Ledger'**
  String get menuOpenPaymentLedger;

  /// No description provided for @menuCustomerProfile.
  ///
  /// In en, this message translates to:
  /// **'Customer Profile'**
  String get menuCustomerProfile;

  /// No description provided for @menuSupplierProfile.
  ///
  /// In en, this message translates to:
  /// **'Supplier Profile'**
  String get menuSupplierProfile;

  /// No description provided for @filterEntries.
  ///
  /// In en, this message translates to:
  /// **'Filter Entries'**
  String get filterEntries;

  /// No description provided for @filterReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filterReset;

  /// No description provided for @filterEntryType.
  ///
  /// In en, this message translates to:
  /// **'Entry Type'**
  String get filterEntryType;

  /// No description provided for @filterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get filterAccount;

  /// No description provided for @filterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get filterDateRange;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get filterExpenses;

  /// No description provided for @filterRevenues.
  ///
  /// In en, this message translates to:
  /// **'Revenues'**
  String get filterRevenues;

  /// No description provided for @filterTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get filterTransfers;

  /// No description provided for @filterCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get filterCash;

  /// No description provided for @filterBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get filterBank;

  /// No description provided for @filterAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get filterAllTime;

  /// No description provided for @filterThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get filterThisMonth;

  /// No description provided for @filterLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get filterLastMonth;

  /// No description provided for @filterThisFy.
  ///
  /// In en, this message translates to:
  /// **'This FY'**
  String get filterThisFy;

  /// No description provided for @filterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get filterCustom;

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterVendorSource.
  ///
  /// In en, this message translates to:
  /// **'Supplier / Source'**
  String get filterVendorSource;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get filterApply;

  /// No description provided for @menuViewLedger.
  ///
  /// In en, this message translates to:
  /// **'View Ledger'**
  String get menuViewLedger;

  /// No description provided for @menuAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get menuAttachments;

  /// No description provided for @menuEditPo.
  ///
  /// In en, this message translates to:
  /// **'Edit PO'**
  String get menuEditPo;

  /// No description provided for @menuEditHireIn.
  ///
  /// In en, this message translates to:
  /// **'Edit Hire-In'**
  String get menuEditHireIn;

  /// No description provided for @menuPoPdf.
  ///
  /// In en, this message translates to:
  /// **'PO PDF'**
  String get menuPoPdf;

  /// No description provided for @menuVendorBillPdf.
  ///
  /// In en, this message translates to:
  /// **'Supplier Bill PDF'**
  String get menuVendorBillPdf;

  /// No description provided for @menuHireInPdf.
  ///
  /// In en, this message translates to:
  /// **'Hire-In PDF'**
  String get menuHireInPdf;

  /// No description provided for @menuRentalBillPdf.
  ///
  /// In en, this message translates to:
  /// **'Rental Bill PDF'**
  String get menuRentalBillPdf;

  /// No description provided for @menuProformaPdf.
  ///
  /// In en, this message translates to:
  /// **'Proforma PDF'**
  String get menuProformaPdf;

  /// No description provided for @menuSalesOrderPdf.
  ///
  /// In en, this message translates to:
  /// **'Sales Order PDF'**
  String get menuSalesOrderPdf;

  /// No description provided for @menuInvoicePdf.
  ///
  /// In en, this message translates to:
  /// **'Invoice PDF'**
  String get menuInvoicePdf;

  /// No description provided for @menuCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Order'**
  String get menuCancelOrder;

  /// No description provided for @menuCancelInvoice.
  ///
  /// In en, this message translates to:
  /// **'Cancel Invoice'**
  String get menuCancelInvoice;

  /// No description provided for @menuCancelSale.
  ///
  /// In en, this message translates to:
  /// **'Cancel Sale'**
  String get menuCancelSale;

  /// No description provided for @menuCancelSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel Sales Order'**
  String get menuCancelSalesOrder;

  /// No description provided for @menuCancelPo.
  ///
  /// In en, this message translates to:
  /// **'Cancel PO'**
  String get menuCancelPo;

  /// No description provided for @menuCancelHireIn.
  ///
  /// In en, this message translates to:
  /// **'Cancel Hire-In'**
  String get menuCancelHireIn;

  /// No description provided for @finBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Breakdown'**
  String get finBreakdown;

  /// No description provided for @finBreakdownUpper.
  ///
  /// In en, this message translates to:
  /// **'BREAKDOWN'**
  String get finBreakdownUpper;

  /// No description provided for @finTapToHide.
  ///
  /// In en, this message translates to:
  /// **'Tap to hide'**
  String get finTapToHide;

  /// No description provided for @finNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get finNote;

  /// No description provided for @finTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get finTotal;

  /// No description provided for @finPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get finPaid;

  /// No description provided for @finOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'Order Total:'**
  String get finOrderTotal;

  /// No description provided for @finEstimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated Total:'**
  String get finEstimatedTotal;

  /// No description provided for @finEstimatedHire.
  ///
  /// In en, this message translates to:
  /// **'Estimated Hire:'**
  String get finEstimatedHire;

  /// No description provided for @finIncludesTax.
  ///
  /// In en, this message translates to:
  /// **'Includes Tax:'**
  String get finIncludesTax;

  /// No description provided for @finIncludesEstTax.
  ///
  /// In en, this message translates to:
  /// **'Includes Est. Tax:'**
  String get finIncludesEstTax;

  /// No description provided for @finItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Items Subtotal:'**
  String get finItemsSubtotal;

  /// No description provided for @finHireSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Hire Subtotal:'**
  String get finHireSubtotal;

  /// No description provided for @finTotalBilled.
  ///
  /// In en, this message translates to:
  /// **'Total Billed:'**
  String get finTotalBilled;

  /// No description provided for @finPenalty.
  ///
  /// In en, this message translates to:
  /// **'Penalty:'**
  String get finPenalty;

  /// No description provided for @finTotalTax.
  ///
  /// In en, this message translates to:
  /// **'Total Tax:'**
  String get finTotalTax;

  /// No description provided for @finDeductionDiscount.
  ///
  /// In en, this message translates to:
  /// **'Deduction / Discount:'**
  String get finDeductionDiscount;

  /// No description provided for @finShortAdj.
  ///
  /// In en, this message translates to:
  /// **'Short Adj.:'**
  String get finShortAdj;

  /// No description provided for @finOverAdj.
  ///
  /// In en, this message translates to:
  /// **'Over Adj.:'**
  String get finOverAdj;

  /// No description provided for @finWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Written Off:'**
  String get finWrittenOff;

  /// No description provided for @finAdvanceSecurity.
  ///
  /// In en, this message translates to:
  /// **'Advance/Security:'**
  String get finAdvanceSecurity;

  /// No description provided for @finAdvSecurity.
  ///
  /// In en, this message translates to:
  /// **'Adv/Security:'**
  String get finAdvSecurity;

  /// No description provided for @finAdvancePaid.
  ///
  /// In en, this message translates to:
  /// **'Advance / Paid:'**
  String get finAdvancePaid;

  /// No description provided for @finPaidAtSale.
  ///
  /// In en, this message translates to:
  /// **'Paid at Sale:'**
  String get finPaidAtSale;

  /// No description provided for @finPayments.
  ///
  /// In en, this message translates to:
  /// **'Payment(s):'**
  String get finPayments;

  /// No description provided for @finRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refund(s):'**
  String get finRefunds;

  /// No description provided for @finRefundsRcvd.
  ///
  /// In en, this message translates to:
  /// **'Refund(s) Rcvd:'**
  String get finRefundsRcvd;

  /// No description provided for @finRefundIssued.
  ///
  /// In en, this message translates to:
  /// **'Refund Issued:'**
  String get finRefundIssued;

  /// No description provided for @finCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current Balance:'**
  String get finCurrentBalance;

  /// No description provided for @finFinalBalance.
  ///
  /// In en, this message translates to:
  /// **'Final Balance:'**
  String get finFinalBalance;

  /// No description provided for @finBalanceCleared.
  ///
  /// In en, this message translates to:
  /// **'Settled: Balance Cleared'**
  String get finBalanceCleared;

  /// No description provided for @finRefundPending.
  ///
  /// In en, this message translates to:
  /// **'Refund Pending:'**
  String get finRefundPending;

  /// No description provided for @finVoidedCancelled.
  ///
  /// In en, this message translates to:
  /// **'VOIDED / CANCELLED'**
  String get finVoidedCancelled;

  /// No description provided for @tagSale.
  ///
  /// In en, this message translates to:
  /// **'SALE'**
  String get tagSale;

  /// No description provided for @tagRental.
  ///
  /// In en, this message translates to:
  /// **'RENTAL'**
  String get tagRental;

  /// No description provided for @tagBuy.
  ///
  /// In en, this message translates to:
  /// **'BUY'**
  String get tagBuy;

  /// No description provided for @tagHireIn.
  ///
  /// In en, this message translates to:
  /// **'HIRE-IN'**
  String get tagHireIn;

  /// No description provided for @tagCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get tagCancelled;

  /// No description provided for @tagBadDebt.
  ///
  /// In en, this message translates to:
  /// **'BAD DEBT'**
  String get tagBadDebt;

  /// No description provided for @tagPaid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get tagPaid;

  /// No description provided for @tagRefundDue.
  ///
  /// In en, this message translates to:
  /// **'REFUND DUE'**
  String get tagRefundDue;

  /// No description provided for @tagReceivable.
  ///
  /// In en, this message translates to:
  /// **'RECEIVABLE'**
  String get tagReceivable;

  /// No description provided for @tagPayable.
  ///
  /// In en, this message translates to:
  /// **'PAYABLE'**
  String get tagPayable;

  /// No description provided for @actionDeliver.
  ///
  /// In en, this message translates to:
  /// **'Deliver'**
  String get actionDeliver;

  /// No description provided for @actionReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get actionReturn;

  /// No description provided for @labelSaleDate.
  ///
  /// In en, this message translates to:
  /// **'Sale Date:'**
  String get labelSaleDate;

  /// No description provided for @labelOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order Date:'**
  String get labelOrderDate;

  /// No description provided for @labelCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout:'**
  String get labelCheckout;

  /// No description provided for @labelDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery:'**
  String get labelDelivery;

  /// No description provided for @labelDue.
  ///
  /// In en, this message translates to:
  /// **'Due:'**
  String get labelDue;

  /// No description provided for @searchItems.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get searchItems;

  /// No description provided for @invEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items found.\\nTap + to add materials.'**
  String get invEmpty;

  /// No description provided for @invFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get invFree;

  /// No description provided for @invOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get invOut;

  /// No description provided for @invTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invTotal;

  /// No description provided for @invLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get invLost;

  /// No description provided for @invRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get invRentLabel;

  /// No description provided for @invSaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get invSaleLabel;

  /// No description provided for @invTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get invTaxLabel;

  /// No description provided for @invMonthlyBilling.
  ///
  /// In en, this message translates to:
  /// **'Monthly billing'**
  String get invMonthlyBilling;

  /// No description provided for @invActiveRenters.
  ///
  /// In en, this message translates to:
  /// **'Active Renters'**
  String get invActiveRenters;

  /// No description provided for @invEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit Details'**
  String get invEditDetails;

  /// No description provided for @invLogRepair.
  ///
  /// In en, this message translates to:
  /// **'Log Repair'**
  String get invLogRepair;

  /// No description provided for @invRepairHistory.
  ///
  /// In en, this message translates to:
  /// **'Repair History'**
  String get invRepairHistory;

  /// No description provided for @invAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get invAddItem;

  /// No description provided for @activeOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Orders & Rentals'**
  String get activeOrdersTitle;

  /// No description provided for @searchActiveOrders.
  ///
  /// In en, this message translates to:
  /// **'Search active rentals & sales orders...'**
  String get searchActiveOrders;

  /// No description provided for @activeOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active rentals or pending deliveries.'**
  String get activeOrdersEmpty;

  /// No description provided for @searchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history...'**
  String get searchHistory;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No complete history yet.'**
  String get historyEmpty;

  /// No description provided for @drawerSandboxMode.
  ///
  /// In en, this message translates to:
  /// **'Sandbox Mode  •  Switch A/C'**
  String get drawerSandboxMode;

  /// No description provided for @drawerAdminMode.
  ///
  /// In en, this message translates to:
  /// **'Admin  •  Switch A/C'**
  String get drawerAdminMode;

  /// No description provided for @mediaCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Media Integrity Check'**
  String get mediaCheckTitle;

  /// No description provided for @mediaCheckTotalLinks.
  ///
  /// In en, this message translates to:
  /// **'Total DB Links:'**
  String get mediaCheckTotalLinks;

  /// No description provided for @mediaCheckVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified (SHA-256 OK):'**
  String get mediaCheckVerified;

  /// No description provided for @mediaCheckMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Files:'**
  String get mediaCheckMissing;

  /// No description provided for @mediaCheckCorrupted.
  ///
  /// In en, this message translates to:
  /// **'Corrupted / Mismatched:'**
  String get mediaCheckCorrupted;

  /// No description provided for @mediaCheckRecovered.
  ///
  /// In en, this message translates to:
  /// **'Orphans Auto-Recovered:'**
  String get mediaCheckRecovered;

  /// No description provided for @acctSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Business A/C'**
  String get acctSwitchTitle;

  /// No description provided for @acctSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an account to load its ledgers. Press and hold another account to delete it.'**
  String get acctSwitchHint;

  /// No description provided for @acctActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get acctActive;

  /// No description provided for @acctDemoSubtitleActive.
  ///
  /// In en, this message translates to:
  /// **'Active (isolated sandbox)'**
  String get acctDemoSubtitleActive;

  /// No description provided for @acctDemoSubtitleIdle.
  ///
  /// In en, this message translates to:
  /// **'Explore all app features with sample data'**
  String get acctDemoSubtitleIdle;

  /// No description provided for @acctAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add New Business'**
  String get acctAddNew;

  /// No description provided for @acctResetDemo.
  ///
  /// In en, this message translates to:
  /// **'Reset Demo Data'**
  String get acctResetDemo;

  /// No description provided for @biIntroCaption.
  ///
  /// In en, this message translates to:
  /// **'This info appears on your invoices, quotes, and ledgers.'**
  String get biIntroCaption;

  /// No description provided for @biLogoCaption.
  ///
  /// In en, this message translates to:
  /// **'Shown in drawer header, Proforma & Final Invoice PDFs.'**
  String get biLogoCaption;

  /// No description provided for @biDocsCaption.
  ///
  /// In en, this message translates to:
  /// **'Registration certificates, tax filings, bank letters, or QR files (SHA-256 verified).'**
  String get biDocsCaption;

  /// No description provided for @biRegionCaption.
  ///
  /// In en, this message translates to:
  /// **'Sets bank code labels, tax presets, and payment options for this account.'**
  String get biRegionCaption;

  /// No description provided for @biCurrencySymbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency Symbol:'**
  String get biCurrencySymbolLabel;

  /// No description provided for @biCustomCurrencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom Currency Symbol (max 4 chars)'**
  String get biCustomCurrencyLabel;

  /// No description provided for @biFiscalTaxSetup.
  ///
  /// In en, this message translates to:
  /// **'Fiscal & Tax Setup'**
  String get biFiscalTaxSetup;

  /// No description provided for @biFyStartMonth.
  ///
  /// In en, this message translates to:
  /// **'Financial Year Start Month'**
  String get biFyStartMonth;

  /// No description provided for @biFyCaption.
  ///
  /// In en, this message translates to:
  /// **'Proformas and Invoices will use this to generate numbers (e.g., INV-2025-1).'**
  String get biFyCaption;

  /// No description provided for @biTaxProfile.
  ///
  /// In en, this message translates to:
  /// **'Tax Profile'**
  String get biTaxProfile;

  /// No description provided for @biTaxType.
  ///
  /// In en, this message translates to:
  /// **'Tax Type'**
  String get biTaxType;

  /// No description provided for @biTaxMode.
  ///
  /// In en, this message translates to:
  /// **'Tax Mode'**
  String get biTaxMode;

  /// No description provided for @biTaxExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get biTaxExclusive;

  /// No description provided for @biTaxInclusive.
  ///
  /// In en, this message translates to:
  /// **'Inclusive'**
  String get biTaxInclusive;

  /// No description provided for @biNoTaxApplied.
  ///
  /// In en, this message translates to:
  /// **'No tax will be applied in final invoice totals.'**
  String get biNoTaxApplied;

  /// No description provided for @biOpeningBalances.
  ///
  /// In en, this message translates to:
  /// **'Opening Balances (Cash & Bank)'**
  String get biOpeningBalances;

  /// No description provided for @biOpeningBalancesCaption.
  ///
  /// In en, this message translates to:
  /// **'Optional starting balances for this business. Cash & Bank totals count payments, expenses, revenues, and transfers on or after the selected date.'**
  String get biOpeningBalancesCaption;

  /// No description provided for @biOpeningCash.
  ///
  /// In en, this message translates to:
  /// **'Opening Cash'**
  String get biOpeningCash;

  /// No description provided for @biOpeningBank.
  ///
  /// In en, this message translates to:
  /// **'Opening Bank'**
  String get biOpeningBank;

  /// No description provided for @biAsOfDateAllHistory.
  ///
  /// In en, this message translates to:
  /// **'As-of Date: All history (tap to set)'**
  String get biAsOfDateAllHistory;

  /// No description provided for @biAsOfDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'As-of Date:'**
  String get biAsOfDatePrefix;

  /// No description provided for @biBankPaymentDetails.
  ///
  /// In en, this message translates to:
  /// **'Bank Account & Payment Details (Invoices)'**
  String get biBankPaymentDetails;

  /// No description provided for @biSaveBusinessInfo.
  ///
  /// In en, this message translates to:
  /// **'Save Business Info'**
  String get biSaveBusinessInfo;

  /// No description provided for @biSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Business info saved'**
  String get biSavedToast;

  /// No description provided for @cndnDebitNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Debit Notes (A/P)'**
  String get cndnDebitNotesTitle;

  /// No description provided for @cndnCreditNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit Notes (A/R)'**
  String get cndnCreditNotesTitle;

  /// No description provided for @cndnNewVendorDebit.
  ///
  /// In en, this message translates to:
  /// **'New Supplier Debit'**
  String get cndnNewVendorDebit;

  /// No description provided for @cndnNewCustomerCredit.
  ///
  /// In en, this message translates to:
  /// **'New Customer Credit'**
  String get cndnNewCustomerCredit;

  /// No description provided for @cndnDebitNote.
  ///
  /// In en, this message translates to:
  /// **'Debit Note'**
  String get cndnDebitNote;

  /// No description provided for @cndnCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit Note'**
  String get cndnCreditNote;

  /// No description provided for @cndnDeductionClaim.
  ///
  /// In en, this message translates to:
  /// **'Deduction Claim'**
  String get cndnDeductionClaim;

  /// No description provided for @cndnTabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get cndnTabPending;

  /// No description provided for @cndnTabIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get cndnTabIssued;

  /// No description provided for @cndnTabVoidRej.
  ///
  /// In en, this message translates to:
  /// **'Void/Rej'**
  String get cndnTabVoidRej;

  /// No description provided for @taxReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Tax Liability Report (Output − Input)'**
  String get taxReportTitle;

  /// No description provided for @taxOutputBase.
  ///
  /// In en, this message translates to:
  /// **'Taxable Output Base (Rentals)'**
  String get taxOutputBase;

  /// No description provided for @taxOutputCollected.
  ///
  /// In en, this message translates to:
  /// **'Output Tax Collected'**
  String get taxOutputCollected;

  /// No description provided for @taxInputBase.
  ///
  /// In en, this message translates to:
  /// **'Taxable Input Base (POs)'**
  String get taxInputBase;

  /// No description provided for @taxInputCredit.
  ///
  /// In en, this message translates to:
  /// **'Input Tax Credit (POs)'**
  String get taxInputCredit;

  /// No description provided for @taxNetPayable.
  ///
  /// In en, this message translates to:
  /// **'NET TAX PAYABLE'**
  String get taxNetPayable;

  /// No description provided for @taxNetCredit.
  ///
  /// In en, this message translates to:
  /// **'NET INPUT TAX CREDIT'**
  String get taxNetCredit;

  /// No description provided for @taxOutputBySlab.
  ///
  /// In en, this message translates to:
  /// **'Output Tax by Rate Slab'**
  String get taxOutputBySlab;

  /// No description provided for @taxInputBySlab.
  ///
  /// In en, this message translates to:
  /// **'Input Tax Credit by Rate Slab'**
  String get taxInputBySlab;

  /// No description provided for @acctCannotDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot Delete Account'**
  String get acctCannotDeleteTitle;

  /// No description provided for @acctCannotDeleteActive.
  ///
  /// In en, this message translates to:
  /// **'Switch to another business account before deleting \"{name}\".'**
  String acctCannotDeleteActive(Object name);

  /// No description provided for @acctCannotDeleteLast.
  ///
  /// In en, this message translates to:
  /// **'At least one personal business account must remain.'**
  String get acctCannotDeleteLast;

  /// No description provided for @acctDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Business Account'**
  String get acctDeleteConfirmTitle;

  /// No description provided for @acctDeleteConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete \"{name}\" and all of its local inventory, orders, invoices, ledgers, and attachments? This cannot be undone.'**
  String acctDeleteConfirmMsg(Object name);

  /// No description provided for @acctDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{name}\"'**
  String acctDeletedToast(Object name);

  /// No description provided for @acctDemoName.
  ///
  /// In en, this message translates to:
  /// **'DEMO BUSINESS'**
  String get acctDemoName;

  /// No description provided for @acctSandboxTag.
  ///
  /// In en, this message translates to:
  /// **'SANDBOX'**
  String get acctSandboxTag;

  /// No description provided for @acctResetDemoConfirmMsg.
  ///
  /// In en, this message translates to:
  /// **'Restore DEMO BUSINESS back to its fresh sample dataset with up-to-date dates? Your personal business accounts will not be affected.'**
  String get acctResetDemoConfirmMsg;

  /// No description provided for @acctNewBusinessPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'New Business Name'**
  String get acctNewBusinessPromptTitle;

  /// No description provided for @acctBusinessNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Name *'**
  String get acctBusinessNameLabel;

  /// No description provided for @acctBusinessNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. South Branch'**
  String get acctBusinessNameHint;

  /// No description provided for @acctCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get acctCreateButton;

  /// No description provided for @acctReservedNameToast.
  ///
  /// In en, this message translates to:
  /// **'That name is reserved for the Demo sandbox. Please choose another name.'**
  String get acctReservedNameToast;

  /// No description provided for @acctExistsToast.
  ///
  /// In en, this message translates to:
  /// **'A business account with that name already exists.'**
  String get acctExistsToast;

  /// No description provided for @invAddItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Material / Inventory'**
  String get invAddItemTitle;

  /// No description provided for @invEditItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Material'**
  String get invEditItemTitle;

  /// No description provided for @invNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Material / Item Name *'**
  String get invNameLabel;

  /// No description provided for @invTotalStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Stock *'**
  String get invTotalStockLabel;

  /// No description provided for @invLostDamagedLabel.
  ///
  /// In en, this message translates to:
  /// **'Lost / Damaged'**
  String get invLostDamagedLabel;

  /// No description provided for @invCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get invCategoryLabel;

  /// No description provided for @invBillingCycleLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing Cycle'**
  String get invBillingCycleLabel;

  /// No description provided for @invRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rental Rate ({currency})'**
  String invRateLabel(Object currency);

  /// No description provided for @invSaleRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Sale Rate ({currency})'**
  String invSaleRateLabel(Object currency);

  /// No description provided for @invTaxPercentLabel.
  ///
  /// In en, this message translates to:
  /// **'Item Tax %'**
  String get invTaxPercentLabel;

  /// No description provided for @invHsnTaxCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'HSN / Tax Code'**
  String get invHsnTaxCodeLabel;

  /// No description provided for @invNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get invNotesLabel;

  /// No description provided for @invCapitalAssetTitle.
  ///
  /// In en, this message translates to:
  /// **'Capital Asset Accounting (Optional)'**
  String get invCapitalAssetTitle;

  /// No description provided for @invCapitalAssetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unit purchase price, expected life & depreciation date'**
  String get invCapitalAssetSubtitle;

  /// No description provided for @invUnitPurchasePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit Purchase Price ({currency})'**
  String invUnitPurchasePriceLabel(Object currency);

  /// No description provided for @invLifeMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Life (Months)'**
  String get invLifeMonthsLabel;

  /// No description provided for @invPurchaseDatePrefix.
  ///
  /// In en, this message translates to:
  /// **'Purchase Date:'**
  String get invPurchaseDatePrefix;

  /// No description provided for @invPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per Day'**
  String get invPerDay;

  /// No description provided for @invPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Per Month'**
  String get invPerMonth;

  /// No description provided for @invNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get invNameRequired;

  /// No description provided for @invValidQtyRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter valid quantity'**
  String get invValidQtyRequired;

  /// No description provided for @invInvalidVal.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invInvalidVal;

  /// No description provided for @invLogMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Equipment Maintenance'**
  String get invLogMaintenanceTitle;

  /// No description provided for @invRepairCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Repair Cost ({currency})'**
  String invRepairCostLabel(Object currency);

  /// No description provided for @invMaintenanceNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Maintenance Notes'**
  String get invMaintenanceNotesLabel;

  /// No description provided for @invRepairHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair History — {name}'**
  String invRepairHistoryTitle(Object name);

  /// No description provided for @invNoRepairLogs.
  ///
  /// In en, this message translates to:
  /// **'No repair logs found for this item.'**
  String get invNoRepairLogs;

  /// No description provided for @invHoldersSummary.
  ///
  /// In en, this message translates to:
  /// **'Out: {rented}  •  Free: {avail}  •  Total: {total}'**
  String invHoldersSummary(Object avail, Object rented, Object total);

  /// No description provided for @invNoHolders.
  ///
  /// In en, this message translates to:
  /// **'No active rental holders for this item.'**
  String get invNoHolders;

  /// No description provided for @invRenameCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename Category'**
  String get invRenameCategoryTitle;

  /// No description provided for @invCategoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get invCategoryNameLabel;

  /// No description provided for @invRenameButton.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get invRenameButton;

  /// No description provided for @rentalsFilterAllActive.
  ///
  /// In en, this message translates to:
  /// **'All Active'**
  String get rentalsFilterAllActive;

  /// No description provided for @rentalsFilterRentalsOnly.
  ///
  /// In en, this message translates to:
  /// **'Rentals Only'**
  String get rentalsFilterRentalsOnly;

  /// No description provided for @rentalsFilterPendingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Pending Delivery'**
  String get rentalsFilterPendingDelivery;

  /// No description provided for @rentalsScopedBanner.
  ///
  /// In en, this message translates to:
  /// **'Showing Active Order for {label}'**
  String rentalsScopedBanner(Object label);

  /// No description provided for @rentalsScopedEmpty.
  ///
  /// In en, this message translates to:
  /// **'This order has been completed or closed.'**
  String get rentalsScopedEmpty;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyFilterRentalsOnly.
  ///
  /// In en, this message translates to:
  /// **'Rentals Only'**
  String get historyFilterRentalsOnly;

  /// No description provided for @historyFilterSalesOnly.
  ///
  /// In en, this message translates to:
  /// **'Direct Sales Only'**
  String get historyFilterSalesOnly;

  /// No description provided for @historyFilterSettledClosed.
  ///
  /// In en, this message translates to:
  /// **'Settled / Closed'**
  String get historyFilterSettledClosed;

  /// No description provided for @historyFilterOutstandingOpen.
  ///
  /// In en, this message translates to:
  /// **'Outstanding / Open'**
  String get historyFilterOutstandingOpen;

  /// No description provided for @historyFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get historyFilterCancelled;

  /// No description provided for @historyCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {label}'**
  String historyCancelTitle(Object label);

  /// No description provided for @historyCancelDirectSaleMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this direct sale? Sold stock will be restored to inventory and it will be marked as CANCELLED.'**
  String get historyCancelDirectSaleMsg;

  /// No description provided for @historyCancelInvoiceMsg.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this invoice? It will be permanently marked as CANCELLED.'**
  String get historyCancelInvoiceMsg;

  /// No description provided for @historyCancelSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'{label} successfully cancelled.'**
  String historyCancelSuccessToast(Object label);

  /// No description provided for @partiesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get partiesFilterAll;

  /// No description provided for @partiesFilterWithBalance.
  ///
  /// In en, this message translates to:
  /// **'With Balance'**
  String get partiesFilterWithBalance;

  /// No description provided for @partiesFilterBlacklisted.
  ///
  /// In en, this message translates to:
  /// **'Blacklisted'**
  String get partiesFilterBlacklisted;

  /// No description provided for @partiesAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get partiesAddCustomer;

  /// No description provided for @partiesAddSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add Supplier'**
  String get partiesAddSupplier;

  /// No description provided for @partiesEditCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit Customer'**
  String get partiesEditCustomer;

  /// No description provided for @partiesEditSupplier.
  ///
  /// In en, this message translates to:
  /// **'Edit Supplier'**
  String get partiesEditSupplier;

  /// No description provided for @partiesNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business / Party Name *'**
  String get partiesNameLabel;

  /// No description provided for @partiesPrimaryPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Phone *'**
  String get partiesPrimaryPhoneLabel;

  /// No description provided for @partiesAltPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Alternate Phone'**
  String get partiesAltPhoneLabel;

  /// No description provided for @partiesEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get partiesEmailLabel;

  /// No description provided for @partiesBillingAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Billing Address'**
  String get partiesBillingAddressLabel;

  /// No description provided for @partiesTaxRegNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax Reg / GSTIN No.'**
  String get partiesTaxRegNoLabel;

  /// No description provided for @partiesPaymentTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Terms'**
  String get partiesPaymentTermsLabel;

  /// No description provided for @partiesCreditLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit Limit ({currency})'**
  String partiesCreditLimitLabel(Object currency);

  /// No description provided for @partiesBlacklistFlagLabel.
  ///
  /// In en, this message translates to:
  /// **'Blacklist / High Risk Flag'**
  String get partiesBlacklistFlagLabel;

  /// No description provided for @partiesCopyNoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Tap to copy {partyType} No.'**
  String partiesCopyNoTooltip(Object partyType);

  /// No description provided for @partiesSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String partiesSince(Object date);

  /// No description provided for @partiesPayableTag.
  ///
  /// In en, this message translates to:
  /// **'Payable {amount}'**
  String partiesPayableTag(Object amount);

  /// No description provided for @partiesOwesTag.
  ///
  /// In en, this message translates to:
  /// **'Owes {amount}'**
  String partiesOwesTag(Object amount);

  /// No description provided for @partiesNoCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet.'**
  String get partiesNoCustomers;

  /// No description provided for @partiesNoSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet.'**
  String get partiesNoSuppliers;

  /// No description provided for @partiesFlagTitle.
  ///
  /// In en, this message translates to:
  /// **'Blacklist'**
  String get partiesFlagTitle;

  /// No description provided for @partiesRemoveFlagTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove Flag'**
  String get partiesRemoveFlagTitle;

  /// No description provided for @partiesFlagMsg.
  ///
  /// In en, this message translates to:
  /// **'Flag {name} as blacklisted / high risk?'**
  String partiesFlagMsg(Object name);

  /// No description provided for @partiesRemoveFlagMsg.
  ///
  /// In en, this message translates to:
  /// **'Remove blacklist flag for {name}?'**
  String partiesRemoveFlagMsg(Object name);

  /// No description provided for @partiesFlagButton.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get partiesFlagButton;

  /// No description provided for @partiesRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get partiesRemoveButton;

  /// No description provided for @profileLifetimeBilled.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Billed'**
  String get profileLifetimeBilled;

  /// No description provided for @profileLifetimePaid.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Paid'**
  String get profileLifetimePaid;

  /// No description provided for @profileOwedBalance.
  ///
  /// In en, this message translates to:
  /// **'Owed Balance'**
  String get profileOwedBalance;

  /// No description provided for @profileRefundBalance.
  ///
  /// In en, this message translates to:
  /// **'Refund Balance'**
  String get profileRefundBalance;

  /// No description provided for @profileTabOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get profileTabOrders;

  /// No description provided for @profileTabLedger.
  ///
  /// In en, this message translates to:
  /// **'Payments / Ledger'**
  String get profileTabLedger;

  /// No description provided for @profileTabItemsOut.
  ///
  /// In en, this message translates to:
  /// **'Items Out'**
  String get profileTabItemsOut;

  /// No description provided for @profileBankSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank Account & Payment Info'**
  String get profileBankSectionTitle;

  /// No description provided for @profileBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get profileBankName;

  /// No description provided for @profileAccountName.
  ///
  /// In en, this message translates to:
  /// **'Account Name'**
  String get profileAccountName;

  /// No description provided for @profileAccountNo.
  ///
  /// In en, this message translates to:
  /// **'Account No.'**
  String get profileAccountNo;

  /// No description provided for @profileBankCode.
  ///
  /// In en, this message translates to:
  /// **'Bank Code / IFSC'**
  String get profileBankCode;

  /// No description provided for @orderSectionCustomerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get orderSectionCustomerDetails;

  /// No description provided for @orderSectionSupplierDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier Details'**
  String get orderSectionSupplierDetails;

  /// No description provided for @orderSectionSelectItemsSell.
  ///
  /// In en, this message translates to:
  /// **'Select Items to Sell'**
  String get orderSectionSelectItemsSell;

  /// No description provided for @orderSectionSelectEquipment.
  ///
  /// In en, this message translates to:
  /// **'Select Equipment'**
  String get orderSectionSelectEquipment;

  /// No description provided for @orderSectionSelectMaterials.
  ///
  /// In en, this message translates to:
  /// **'Select Materials'**
  String get orderSectionSelectMaterials;

  /// No description provided for @orderSectionOrderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderSectionOrderDetails;

  /// No description provided for @orderTitleCreateRental.
  ///
  /// In en, this message translates to:
  /// **'Create Rental Order'**
  String get orderTitleCreateRental;

  /// No description provided for @orderTitleCreateSales.
  ///
  /// In en, this message translates to:
  /// **'Create Sales Order'**
  String get orderTitleCreateSales;

  /// No description provided for @orderTitleCreatePurchase.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase Order'**
  String get orderTitleCreatePurchase;

  /// No description provided for @orderTitleCreateHireIn.
  ///
  /// In en, this message translates to:
  /// **'Create Hire-In Order'**
  String get orderTitleCreateHireIn;

  /// No description provided for @orderLabelCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get orderLabelCustomer;

  /// No description provided for @orderLabelSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get orderLabelSupplier;

  /// No description provided for @orderLabelOrderDate.
  ///
  /// In en, this message translates to:
  /// **'Order Date'**
  String get orderLabelOrderDate;

  /// No description provided for @orderLabelCheckoutDate.
  ///
  /// In en, this message translates to:
  /// **'Checkout Date'**
  String get orderLabelCheckoutDate;

  /// No description provided for @orderLabelAdvancePaid.
  ///
  /// In en, this message translates to:
  /// **'Advance / Paid ({currency})'**
  String orderLabelAdvancePaid(Object currency);

  /// No description provided for @orderLabelAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance ({currency})'**
  String orderLabelAdvance(Object currency);

  /// No description provided for @orderLabelMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get orderLabelMethod;

  /// No description provided for @orderLabelOrderNoAuto.
  ///
  /// In en, this message translates to:
  /// **'Order No. (Auto)'**
  String get orderLabelOrderNoAuto;

  /// No description provided for @orderLabelPoNoAuto.
  ///
  /// In en, this message translates to:
  /// **'PO No. (Auto)'**
  String get orderLabelPoNoAuto;

  /// No description provided for @orderLabelCustPoRef.
  ///
  /// In en, this message translates to:
  /// **'Cust. PO / Ref'**
  String get orderLabelCustPoRef;

  /// No description provided for @orderLabelSupplierPoRef.
  ///
  /// In en, this message translates to:
  /// **'Supplier PO / Ref'**
  String get orderLabelSupplierPoRef;

  /// No description provided for @orderLabelDeliveryDateOpt.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date (Opt.)'**
  String get orderLabelDeliveryDateOpt;

  /// No description provided for @orderLabelReturnDateOpt.
  ///
  /// In en, this message translates to:
  /// **'Return Date (Opt.)'**
  String get orderLabelReturnDateOpt;

  /// No description provided for @orderLabelExpectedDeliveryOpt.
  ///
  /// In en, this message translates to:
  /// **'Expected Delivery (Opt.)'**
  String get orderLabelExpectedDeliveryOpt;

  /// No description provided for @orderLabelNotes.
  ///
  /// In en, this message translates to:
  /// **'Order Notes'**
  String get orderLabelNotes;

  /// No description provided for @orderLabelAttachDocPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach Doc / Photo'**
  String get orderLabelAttachDocPhoto;

  /// No description provided for @orderLabelPrice.
  ///
  /// In en, this message translates to:
  /// **'Price ({currency})'**
  String orderLabelPrice(Object currency);

  /// No description provided for @orderLabelRate.
  ///
  /// In en, this message translates to:
  /// **'Rate ({currency})'**
  String orderLabelRate(Object currency);

  /// No description provided for @orderLabelUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit Cost ({currency})'**
  String orderLabelUnitCost(Object currency);

  /// No description provided for @orderTaxableBase.
  ///
  /// In en, this message translates to:
  /// **'Taxable Base:'**
  String get orderTaxableBase;

  /// No description provided for @orderItemsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Items Subtotal:'**
  String get orderItemsSubtotal;

  /// No description provided for @orderEstBase.
  ///
  /// In en, this message translates to:
  /// **'Est. Base ({period}):'**
  String orderEstBase(Object period);

  /// No description provided for @orderEstSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Est. Subtotal ({period}):'**
  String orderEstSubtotal(Object period);

  /// No description provided for @orderMonthlySubtotal.
  ///
  /// In en, this message translates to:
  /// **'Monthly Subtotal:'**
  String get orderMonthlySubtotal;

  /// No description provided for @orderDailySubtotal.
  ///
  /// In en, this message translates to:
  /// **'Daily Subtotal:'**
  String get orderDailySubtotal;

  /// No description provided for @orderGrandTotal.
  ///
  /// In en, this message translates to:
  /// **'GRAND TOTAL'**
  String get orderGrandTotal;

  /// No description provided for @orderEstOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'EST. ORDER TOTAL'**
  String get orderEstOrderTotal;

  /// No description provided for @orderOpenEndedEstimate.
  ///
  /// In en, this message translates to:
  /// **'OPEN-ENDED ESTIMATE'**
  String get orderOpenEndedEstimate;

  /// No description provided for @orderEstMonthlyRate.
  ///
  /// In en, this message translates to:
  /// **'EST. MONTHLY RATE'**
  String get orderEstMonthlyRate;

  /// No description provided for @orderEstDailyRate.
  ///
  /// In en, this message translates to:
  /// **'EST. DAILY RATE'**
  String get orderEstDailyRate;

  /// No description provided for @orderSaveSales.
  ///
  /// In en, this message translates to:
  /// **'Save Sales Order'**
  String get orderSaveSales;

  /// No description provided for @orderSaveRental.
  ///
  /// In en, this message translates to:
  /// **'Save Rental Order'**
  String get orderSaveRental;

  /// No description provided for @orderSavePurchase.
  ///
  /// In en, this message translates to:
  /// **'Save Purchase Order'**
  String get orderSavePurchase;

  /// No description provided for @orderSaveHireIn.
  ///
  /// In en, this message translates to:
  /// **'Save Hire-In Order'**
  String get orderSaveHireIn;

  /// No description provided for @orderSelectCustomerToast.
  ///
  /// In en, this message translates to:
  /// **'Please select a customer.'**
  String get orderSelectCustomerToast;

  /// No description provided for @orderSelectSupplierToast.
  ///
  /// In en, this message translates to:
  /// **'Please select a supplier.'**
  String get orderSelectSupplierToast;

  /// No description provided for @orderAddOneItemToast.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item.'**
  String get orderAddOneItemToast;

  /// No description provided for @orderAddOneValidLineToast.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one valid item line.'**
  String get orderAddOneValidLineToast;

  /// No description provided for @poEmptyScoped.
  ///
  /// In en, this message translates to:
  /// **'Purchase order is received or no longer pending.'**
  String get poEmptyScoped;

  /// No description provided for @poEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'No active purchase orders or hire-ins pending.\\nTap + to create a new order.'**
  String get poEmptyActive;

  /// No description provided for @poEmptyBills.
  ///
  /// In en, this message translates to:
  /// **'No supplier bills recorded yet.\\nReceive POs or return supplier rentals to generate bills.'**
  String get poEmptyBills;

  /// No description provided for @poTooltipNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New Supplier Order'**
  String get poTooltipNewOrder;

  /// No description provided for @poFilterAllPos.
  ///
  /// In en, this message translates to:
  /// **'All POs'**
  String get poFilterAllPos;

  /// No description provided for @poFilterPurchaseOrders.
  ///
  /// In en, this message translates to:
  /// **'Purchase Orders'**
  String get poFilterPurchaseOrders;

  /// No description provided for @poFilterVendorRentals.
  ///
  /// In en, this message translates to:
  /// **'Supplier Rentals'**
  String get poFilterVendorRentals;

  /// No description provided for @poFilterAwaitingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Receipt'**
  String get poFilterAwaitingReceipt;

  /// No description provided for @poFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get poFilterCancelled;

  /// No description provided for @poFilterAllBills.
  ///
  /// In en, this message translates to:
  /// **'All Bills'**
  String get poFilterAllBills;

  /// No description provided for @poFilterPurchaseBills.
  ///
  /// In en, this message translates to:
  /// **'Purchase Bills'**
  String get poFilterPurchaseBills;

  /// No description provided for @poFilterRentalBills.
  ///
  /// In en, this message translates to:
  /// **'Rental Bills'**
  String get poFilterRentalBills;

  /// No description provided for @poFilterSettledPaid.
  ///
  /// In en, this message translates to:
  /// **'Settled / Paid'**
  String get poFilterSettledPaid;

  /// No description provided for @poFilterUnsettledDue.
  ///
  /// In en, this message translates to:
  /// **'Unsettled / Due'**
  String get poFilterUnsettledDue;

  /// No description provided for @bulkPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk Pay — Select Supplier'**
  String get bulkPayTitle;

  /// No description provided for @bulkSettleTitle.
  ///
  /// In en, this message translates to:
  /// **'Bulk Settle — Select Customer'**
  String get bulkSettleTitle;

  /// No description provided for @bulkNoOpenVendorPayables.
  ///
  /// In en, this message translates to:
  /// **'No open supplier payables to bulk settle.'**
  String get bulkNoOpenVendorPayables;

  /// No description provided for @bulkNoOpenCustomerReceivables.
  ///
  /// In en, this message translates to:
  /// **'No open customer receivables to bulk settle.'**
  String get bulkNoOpenCustomerReceivables;

  /// No description provided for @settleRecordPaymentDiscount.
  ///
  /// In en, this message translates to:
  /// **'Record Payment / Discount'**
  String get settleRecordPaymentDiscount;

  /// No description provided for @settleRecordSupplierPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Supplier Payment'**
  String get settleRecordSupplierPayment;

  /// No description provided for @settleRecordRefund.
  ///
  /// In en, this message translates to:
  /// **'Record Refund'**
  String get settleRecordRefund;

  /// No description provided for @settleDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get settleDateLabel;

  /// No description provided for @settleAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount ({currency})'**
  String settleAmountLabel(Object currency);

  /// No description provided for @settleModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get settleModeLabel;

  /// No description provided for @settleAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settleAccountLabel;

  /// No description provided for @settleRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Ref / Cheque #'**
  String get settleRefLabel;

  /// No description provided for @settleDiscountWriteOff.
  ///
  /// In en, this message translates to:
  /// **'Discount / Write-Off'**
  String get settleDiscountWriteOff;

  /// No description provided for @settleNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get settleNotesLabel;

  /// No description provided for @settleFullSelected.
  ///
  /// In en, this message translates to:
  /// **'Full Selected'**
  String get settleFullSelected;

  /// No description provided for @settleHalfSelected.
  ///
  /// In en, this message translates to:
  /// **'50%'**
  String get settleHalfSelected;

  /// No description provided for @settleRoundCash.
  ///
  /// In en, this message translates to:
  /// **'Round Cash'**
  String get settleRoundCash;

  /// No description provided for @settleWriteOffBadDebt.
  ///
  /// In en, this message translates to:
  /// **'Write off Bad Debt'**
  String get settleWriteOffBadDebt;

  /// No description provided for @cndnFilterAllStatuses.
  ///
  /// In en, this message translates to:
  /// **'All Statuses'**
  String get cndnFilterAllStatuses;

  /// No description provided for @cndnFilterOpenDebitOnly.
  ///
  /// In en, this message translates to:
  /// **'Open Debit Only'**
  String get cndnFilterOpenDebitOnly;

  /// No description provided for @cndnFilterOpenCreditOnly.
  ///
  /// In en, this message translates to:
  /// **'Open Credit Only'**
  String get cndnFilterOpenCreditOnly;

  /// No description provided for @cndnFilterFullyAppliedOnly.
  ///
  /// In en, this message translates to:
  /// **'Fully Applied Only'**
  String get cndnFilterFullyAppliedOnly;

  /// No description provided for @cndnSortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Date: Newest First'**
  String get cndnSortNewestFirst;

  /// No description provided for @cndnSortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Date: Oldest First'**
  String get cndnSortOldestFirst;

  /// No description provided for @cndnSortHighToLow.
  ///
  /// In en, this message translates to:
  /// **'Amount: High to Low'**
  String get cndnSortHighToLow;

  /// No description provided for @cndnSortLowToHigh.
  ///
  /// In en, this message translates to:
  /// **'Amount: Low to High'**
  String get cndnSortLowToHigh;

  /// No description provided for @cndnSortPartyName.
  ///
  /// In en, this message translates to:
  /// **'Party Name'**
  String get cndnSortPartyName;

  /// No description provided for @cndnEmptyDebit.
  ///
  /// In en, this message translates to:
  /// **'No debit notes in this tab.'**
  String get cndnEmptyDebit;

  /// No description provided for @cndnEmptyCredit.
  ///
  /// In en, this message translates to:
  /// **'No credit notes in this tab.'**
  String get cndnEmptyCredit;

  /// No description provided for @cndnLabelVendor.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get cndnLabelVendor;

  /// No description provided for @cndnLabelCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get cndnLabelCustomer;

  /// No description provided for @cndnLabelDebitNoteDate.
  ///
  /// In en, this message translates to:
  /// **'Debit Note Date'**
  String get cndnLabelDebitNoteDate;

  /// No description provided for @cndnLabelCreditNoteDate.
  ///
  /// In en, this message translates to:
  /// **'Credit Note Date'**
  String get cndnLabelCreditNoteDate;

  /// No description provided for @cndnLabelDebitNoteNoAuto.
  ///
  /// In en, this message translates to:
  /// **'Debit Note No. (Auto)'**
  String get cndnLabelDebitNoteNoAuto;

  /// No description provided for @cndnLabelCreditNoteNoAuto.
  ///
  /// In en, this message translates to:
  /// **'Credit Note No. (Auto)'**
  String get cndnLabelCreditNoteNoAuto;

  /// No description provided for @cndnLabelSupplierCnRef.
  ///
  /// In en, this message translates to:
  /// **'Supplier CN / Ref'**
  String get cndnLabelSupplierCnRef;

  /// No description provided for @cndnLabelCustomerDnRef.
  ///
  /// In en, this message translates to:
  /// **'Customer DN / Ref'**
  String get cndnLabelCustomerDnRef;

  /// No description provided for @cndnLabelSourceBill.
  ///
  /// In en, this message translates to:
  /// **'Source Supplier Bill *'**
  String get cndnLabelSourceBill;

  /// No description provided for @cndnLabelSourceInvoice.
  ///
  /// In en, this message translates to:
  /// **'Source Invoice *'**
  String get cndnLabelSourceInvoice;

  /// No description provided for @cndnLabelAttachDnProof.
  ///
  /// In en, this message translates to:
  /// **'Attach DN / Proof'**
  String get cndnLabelAttachDnProof;

  /// No description provided for @cndnLabelAttachCustomerDnProof.
  ///
  /// In en, this message translates to:
  /// **'Attach Customer DN / Proof'**
  String get cndnLabelAttachCustomerDnProof;

  /// No description provided for @cndnLabelItemDesc.
  ///
  /// In en, this message translates to:
  /// **'Item / Description'**
  String get cndnLabelItemDesc;

  /// No description provided for @cndnLabelQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get cndnLabelQty;

  /// No description provided for @cndnLabelCost.
  ///
  /// In en, this message translates to:
  /// **'Cost ({currency})'**
  String cndnLabelCost(Object currency);

  /// No description provided for @cndnLabelRate.
  ///
  /// In en, this message translates to:
  /// **'Rate ({currency})'**
  String cndnLabelRate(Object currency);

  /// No description provided for @cndnLabelTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax %'**
  String get cndnLabelTaxRate;

  /// No description provided for @cndnLabelSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal:'**
  String get cndnLabelSubtotal;

  /// No description provided for @cndnLabelTaxIncl.
  ///
  /// In en, this message translates to:
  /// **'Tax (incl.):'**
  String get cndnLabelTaxIncl;

  /// No description provided for @cndnLabelTaxAdj.
  ///
  /// In en, this message translates to:
  /// **'Tax Adjustment:'**
  String get cndnLabelTaxAdj;

  /// No description provided for @cndnLabelNonTax.
  ///
  /// In en, this message translates to:
  /// **'Non-Tax:'**
  String get cndnLabelNonTax;

  /// No description provided for @cndnLabelClaimTotal.
  ///
  /// In en, this message translates to:
  /// **'Claim Total:'**
  String get cndnLabelClaimTotal;

  /// No description provided for @cndnLabelDebitNoteTotal.
  ///
  /// In en, this message translates to:
  /// **'Debit Note Total:'**
  String get cndnLabelDebitNoteTotal;

  /// No description provided for @cndnLabelCreditNoteTotal.
  ///
  /// In en, this message translates to:
  /// **'Credit Note Total:'**
  String get cndnLabelCreditNoteTotal;

  /// No description provided for @cndnSaveClaim.
  ///
  /// In en, this message translates to:
  /// **'Save Deduction Claim'**
  String get cndnSaveClaim;

  /// No description provided for @cndnIssueDebitNote.
  ///
  /// In en, this message translates to:
  /// **'Issue Debit Note (Open)'**
  String get cndnIssueDebitNote;

  /// No description provided for @cndnIssueCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Issue Credit Note (Open)'**
  String get cndnIssueCreditNote;

  /// No description provided for @cndnClaimSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Deduction claim saved (pending review).'**
  String get cndnClaimSavedToast;

  /// No description provided for @cndnDebitIssuedToast.
  ///
  /// In en, this message translates to:
  /// **'Debit Note issued (open). Apply it in Bulk Settle.'**
  String get cndnDebitIssuedToast;

  /// No description provided for @cndnCreditIssuedToast.
  ///
  /// In en, this message translates to:
  /// **'Credit Note issued (open). Apply it in Bulk Settle.'**
  String get cndnCreditIssuedToast;

  /// No description provided for @cndnSelectSourceBillToast.
  ///
  /// In en, this message translates to:
  /// **'Select a source Supplier Bill first.'**
  String get cndnSelectSourceBillToast;

  /// No description provided for @cndnSelectSourceInvoiceToast.
  ///
  /// In en, this message translates to:
  /// **'Select a source Invoice first.'**
  String get cndnSelectSourceInvoiceToast;

  /// No description provided for @cndnAddOneItemToast.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line item with amount > 0.'**
  String get cndnAddOneItemToast;

  /// No description provided for @cndnApproveDnTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve Claim → Issue DN'**
  String get cndnApproveDnTitle;

  /// No description provided for @cndnApproveCnTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve Claim → Issue CN'**
  String get cndnApproveCnTitle;

  /// No description provided for @cndnRecordSupplierRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Supplier Refund'**
  String get cndnRecordSupplierRefundTitle;

  /// No description provided for @cndnRefundCreditTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund Available Credit'**
  String get cndnRefundCreditTitle;

  /// No description provided for @cndnClaimedLabel.
  ///
  /// In en, this message translates to:
  /// **'Claimed: {amount} (approve less for partial approval).'**
  String cndnClaimedLabel(Object amount);

  /// No description provided for @cndnApprovedAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Approved Amount ({currency}) *'**
  String cndnApprovedAmountLabel(Object currency);

  /// No description provided for @cndnApprovalNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Approval Note (Opt.)'**
  String get cndnApprovalNoteLabel;

  /// No description provided for @docFilterAllOrders.
  ///
  /// In en, this message translates to:
  /// **'All Orders'**
  String get docFilterAllOrders;

  /// No description provided for @docFilterInvoicesOnly.
  ///
  /// In en, this message translates to:
  /// **'Invoices Only'**
  String get docFilterInvoicesOnly;

  /// No description provided for @docFilterProformasSales.
  ///
  /// In en, this message translates to:
  /// **'Proformas / Sales Orders'**
  String get docFilterProformasSales;

  /// No description provided for @docFilterVoidedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Voided / Cancelled'**
  String get docFilterVoidedCancelled;

  /// No description provided for @docFilterAllInvoices.
  ///
  /// In en, this message translates to:
  /// **'All Invoices'**
  String get docFilterAllInvoices;

  /// No description provided for @docFilterSettledPaid.
  ///
  /// In en, this message translates to:
  /// **'Settled / Paid'**
  String get docFilterSettledPaid;

  /// No description provided for @docFilterUnsettledDue.
  ///
  /// In en, this message translates to:
  /// **'Unsettled / Due'**
  String get docFilterUnsettledDue;

  /// No description provided for @docFilterAllPos.
  ///
  /// In en, this message translates to:
  /// **'All POs'**
  String get docFilterAllPos;

  /// No description provided for @docFilterPendingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Pending Receipt'**
  String get docFilterPendingReceipt;

  /// No description provided for @docFilterAllBills.
  ///
  /// In en, this message translates to:
  /// **'All Bills'**
  String get docFilterAllBills;

  /// No description provided for @docEmptyProformas.
  ///
  /// In en, this message translates to:
  /// **'No proforma or sales order documents found.'**
  String get docEmptyProformas;

  /// No description provided for @docEmptyInvoices.
  ///
  /// In en, this message translates to:
  /// **'No final invoices found.\\nReturn rented items or deliver sales orders first.'**
  String get docEmptyInvoices;

  /// No description provided for @docEmptyPos.
  ///
  /// In en, this message translates to:
  /// **'No purchase order documents found.'**
  String get docEmptyPos;

  /// No description provided for @docEmptyBills.
  ///
  /// In en, this message translates to:
  /// **'No supplier bills found.'**
  String get docEmptyBills;

  /// No description provided for @expFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Entries'**
  String get expFilterTitle;

  /// No description provided for @expFilterType.
  ///
  /// In en, this message translates to:
  /// **'Entry Type'**
  String get expFilterType;

  /// No description provided for @expFilterAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get expFilterAccount;

  /// No description provided for @expFilterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get expFilterDateRange;

  /// No description provided for @expFilterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expFilterCategory;

  /// No description provided for @expFilterVendor.
  ///
  /// In en, this message translates to:
  /// **'Supplier / Source'**
  String get expFilterVendor;

  /// No description provided for @expFilterLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Ledger Entry'**
  String get expFilterLogTitle;

  /// No description provided for @expFilterEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Ledger Entry'**
  String get expFilterEditTitle;

  /// No description provided for @expTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expTypeExpense;

  /// No description provided for @expTypeRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get expTypeRevenue;

  /// No description provided for @expTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get expTypeTransfer;

  /// No description provided for @expLabelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency}) *'**
  String expLabelAmount(Object currency);

  /// No description provided for @expTransferDirection.
  ///
  /// In en, this message translates to:
  /// **'Transfer Direction'**
  String get expTransferDirection;

  /// No description provided for @expCashToBank.
  ///
  /// In en, this message translates to:
  /// **'Cash → Bank'**
  String get expCashToBank;

  /// No description provided for @expBankToCash.
  ///
  /// In en, this message translates to:
  /// **'Bank → Cash'**
  String get expBankToCash;

  /// No description provided for @expTransferCaption.
  ///
  /// In en, this message translates to:
  /// **'Moves money between Cash & Bank without affecting Profit & Loss.'**
  String get expTransferCaption;

  /// No description provided for @expSelectCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Select or Create {type} Category'**
  String expSelectCategoryTitle(Object type);

  /// No description provided for @expSelectVendorTitle.
  ///
  /// In en, this message translates to:
  /// **'Select or Add Supplier / Source'**
  String get expSelectVendorTitle;

  /// No description provided for @expAttachProof.
  ///
  /// In en, this message translates to:
  /// **'Attach Receipt / PDF'**
  String get expAttachProof;

  /// No description provided for @badDebtTitle.
  ///
  /// In en, this message translates to:
  /// **'Losses & Bad Debt'**
  String get badDebtTitle;

  /// No description provided for @badDebtTabWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Written Off'**
  String get badDebtTabWrittenOff;

  /// No description provided for @badDebtTabRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get badDebtTabRecovered;

  /// No description provided for @badDebtStatWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Written Off'**
  String get badDebtStatWrittenOff;

  /// No description provided for @badDebtStatRecovered.
  ///
  /// In en, this message translates to:
  /// **'Recovered'**
  String get badDebtStatRecovered;

  /// No description provided for @badDebtStatNetLoss.
  ///
  /// In en, this message translates to:
  /// **'Net Loss'**
  String get badDebtStatNetLoss;

  /// No description provided for @badDebtStatRemainingLoss.
  ///
  /// In en, this message translates to:
  /// **'Remaining Loss'**
  String get badDebtStatRemainingLoss;

  /// No description provided for @badDebtActionRecover.
  ///
  /// In en, this message translates to:
  /// **'Recover Funds'**
  String get badDebtActionRecover;

  /// No description provided for @badDebtOriginalBill.
  ///
  /// In en, this message translates to:
  /// **'Original Bill:'**
  String get badDebtOriginalBill;

  /// No description provided for @badDebtPaidBefore.
  ///
  /// In en, this message translates to:
  /// **'Paid Before Write-Off:'**
  String get badDebtPaidBefore;

  /// No description provided for @badDebtTotalWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Total Written Off:'**
  String get badDebtTotalWrittenOff;

  /// No description provided for @badDebtRecoveredToDate.
  ///
  /// In en, this message translates to:
  /// **'Recovered to Date:'**
  String get badDebtRecoveredToDate;

  /// No description provided for @badDebtDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover Bad Debt'**
  String get badDebtDialogTitle;

  /// No description provided for @badDebtDialogCaption.
  ///
  /// In en, this message translates to:
  /// **'Customer is making a payment on a previously written-off invoice.'**
  String get badDebtDialogCaption;

  /// No description provided for @badDebtRemainingWrittenOff.
  ///
  /// In en, this message translates to:
  /// **'Remaining written off: {amount}'**
  String badDebtRemainingWrittenOff(Object amount);

  /// No description provided for @badDebtAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount Recovered ({currency})'**
  String badDebtAmountLabel(Object currency);

  /// No description provided for @badDebtAttachProof.
  ///
  /// In en, this message translates to:
  /// **'Attach Payment Proof'**
  String get badDebtAttachProof;

  /// No description provided for @badDebtSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Bad debt recovery recorded successfully.'**
  String get badDebtSuccessToast;

  /// No description provided for @badDebtReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse Recovery'**
  String get badDebtReverseTitle;

  /// No description provided for @badDebtReverseMsg.
  ///
  /// In en, this message translates to:
  /// **'Reverse this bad debt recovery ({amount}) and restore it back to Written Off balance?'**
  String badDebtReverseMsg(Object amount);

  /// No description provided for @badDebtReverseButton.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get badDebtReverseButton;

  /// No description provided for @pdfSelectPaperFormat.
  ///
  /// In en, this message translates to:
  /// **'Select Paper Format'**
  String get pdfSelectPaperFormat;

  /// No description provided for @pdfA4Sheet.
  ///
  /// In en, this message translates to:
  /// **'A4 Sheet'**
  String get pdfA4Sheet;

  /// No description provided for @pdfFullPage.
  ///
  /// In en, this message translates to:
  /// **'Full Page'**
  String get pdfFullPage;

  /// No description provided for @pdf57mmThermal.
  ///
  /// In en, this message translates to:
  /// **'57mm Thermal'**
  String get pdf57mmThermal;

  /// No description provided for @pdfPocketReceipt.
  ///
  /// In en, this message translates to:
  /// **'Pocket Receipt'**
  String get pdfPocketReceipt;

  /// No description provided for @phoneNoNumbersSaved.
  ///
  /// In en, this message translates to:
  /// **'No phone numbers saved.'**
  String get phoneNoNumbersSaved;

  /// No description provided for @phonePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get phonePrimary;

  /// No description provided for @phoneAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate'**
  String get phoneAlternate;

  /// No description provided for @formRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get formRequired;

  /// No description provided for @copyCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'{label} copied: {value}'**
  String copyCopiedToast(Object label, Object value);

  /// No description provided for @copyCopiedClipboardToast.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard: {value}'**
  String copyCopiedClipboardToast(Object value);

  /// No description provided for @optAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get optAll;

  /// No description provided for @optAllActive.
  ///
  /// In en, this message translates to:
  /// **'All Active'**
  String get optAllActive;

  /// No description provided for @optRentalsOnly.
  ///
  /// In en, this message translates to:
  /// **'Rentals Only'**
  String get optRentalsOnly;

  /// No description provided for @optPendingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Pending Delivery'**
  String get optPendingDelivery;

  /// No description provided for @optDirectSalesOnly.
  ///
  /// In en, this message translates to:
  /// **'Direct Sales Only'**
  String get optDirectSalesOnly;

  /// No description provided for @optSettledClosed.
  ///
  /// In en, this message translates to:
  /// **'Settled / Closed'**
  String get optSettledClosed;

  /// No description provided for @optOutstandingOpen.
  ///
  /// In en, this message translates to:
  /// **'Outstanding / Open'**
  String get optOutstandingOpen;

  /// No description provided for @optCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get optCancelled;

  /// No description provided for @optAmountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount Due'**
  String get optAmountDue;

  /// No description provided for @optRefundDue.
  ///
  /// In en, this message translates to:
  /// **'Refund Due'**
  String get optRefundDue;

  /// No description provided for @optPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get optPayment;

  /// No description provided for @optRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get optRefund;

  /// No description provided for @optRental.
  ///
  /// In en, this message translates to:
  /// **'Rental'**
  String get optRental;

  /// No description provided for @optSale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get optSale;

  /// No description provided for @optDateNewest.
  ///
  /// In en, this message translates to:
  /// **'Date (Newest)'**
  String get optDateNewest;

  /// No description provided for @optDateOldest.
  ///
  /// In en, this message translates to:
  /// **'Date (Oldest)'**
  String get optDateOldest;

  /// No description provided for @optHighestBalance.
  ///
  /// In en, this message translates to:
  /// **'Highest Balance'**
  String get optHighestBalance;

  /// No description provided for @searchTooltipClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchTooltipClear;

  /// No description provided for @searchTooltipFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get searchTooltipFilter;

  /// No description provided for @searchTooltipSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get searchTooltipSort;

  /// No description provided for @dlgReturnToSupplier.
  ///
  /// In en, this message translates to:
  /// **'Return to Supplier'**
  String get dlgReturnToSupplier;

  /// No description provided for @dlgSupplierFallback.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get dlgSupplierFallback;

  /// No description provided for @dlgHireRefNo.
  ///
  /// In en, this message translates to:
  /// **'Hire Ref No.'**
  String get dlgHireRefNo;

  /// No description provided for @dlgSupplierBillNo.
  ///
  /// In en, this message translates to:
  /// **'Supplier Bill No.'**
  String get dlgSupplierBillNo;

  /// No description provided for @dlgReturnDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Return Date: {date}'**
  String dlgReturnDateLabel(Object date);

  /// No description provided for @dlgPenaltyFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Penalty Fee ({currency})'**
  String dlgPenaltyFeeLabel(Object currency);

  /// No description provided for @dlgDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount ({currency})'**
  String dlgDiscountLabel(Object currency);

  /// No description provided for @dlgTaxInclLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax (Incl.):'**
  String get dlgTaxInclLabel;

  /// No description provided for @dlgTaxExclLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax (Excl.):'**
  String get dlgTaxExclLabel;

  /// No description provided for @dlgFinalTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'FINAL TOTAL:'**
  String get dlgFinalTotalLabel;

  /// No description provided for @dlgAdvancePaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Advance/Paid:'**
  String get dlgAdvancePaidLabel;

  /// No description provided for @dlgRefundDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund Due:'**
  String get dlgRefundDueLabel;

  /// No description provided for @dlgBalanceDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Balance Due:'**
  String get dlgBalanceDueLabel;

  /// No description provided for @dlgConfirmSupplierReturn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Supplier Return'**
  String get dlgConfirmSupplierReturn;

  /// No description provided for @dlgPenaltyDiscountInvalidToast.
  ///
  /// In en, this message translates to:
  /// **'Penalty and discount must be valid non-negative numbers.'**
  String get dlgPenaltyDiscountInvalidToast;

  /// No description provided for @dlgSupplierRentalReturnedToast.
  ///
  /// In en, this message translates to:
  /// **'Supplier rental returned & bill finalized!'**
  String get dlgSupplierRentalReturnedToast;

  /// No description provided for @dlgReturnFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Return failed: {error}'**
  String dlgReturnFailedToast(Object error);

  /// No description provided for @dlgEquipmentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Equipment Receipt'**
  String get dlgEquipmentReceipt;

  /// No description provided for @dlgFullReceipt.
  ///
  /// In en, this message translates to:
  /// **'Full Receipt'**
  String get dlgFullReceipt;

  /// No description provided for @dlgPartialReceipt.
  ///
  /// In en, this message translates to:
  /// **'Partial Receipt'**
  String get dlgPartialReceipt;

  /// No description provided for @dlgPoNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'PO Number'**
  String get dlgPoNumberLabel;

  /// No description provided for @dlgReceivedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Received Date: {date}'**
  String dlgReceivedDateLabel(Object date);

  /// No description provided for @dlgConfirmFullReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm Full Receipt'**
  String get dlgConfirmFullReceipt;

  /// No description provided for @dlgConfirmPartialReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm Partial Receipt'**
  String get dlgConfirmPartialReceipt;

  /// No description provided for @dlgQtyDeductNonNegToast.
  ///
  /// In en, this message translates to:
  /// **'Quantities and deduction cannot be negative.'**
  String get dlgQtyDeductNonNegToast;

  /// No description provided for @dlgCannotAcceptRejectOverToast.
  ///
  /// In en, this message translates to:
  /// **'Cannot accept + reject > {rem} for {item}'**
  String dlgCannotAcceptRejectOverToast(Object item, Object rem);

  /// No description provided for @dlgMustAcceptOrRejectDeductToast.
  ///
  /// In en, this message translates to:
  /// **'Must accept or reject >= 1 item to apply deduction.'**
  String get dlgMustAcceptOrRejectDeductToast;

  /// No description provided for @dlgEnterAtLeastOneQtyToast.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 accepted or rejected quantity.'**
  String get dlgEnterAtLeastOneQtyToast;

  /// No description provided for @dlgReceiptRecordedToast.
  ///
  /// In en, this message translates to:
  /// **'Equipment receipt recorded! Stock updated.'**
  String get dlgReceiptRecordedToast;

  /// No description provided for @dlgReceiptFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Receipt failed: {error}'**
  String dlgReceiptFailedToast(Object error);

  /// No description provided for @dlgCannotEditCancelledOrder.
  ///
  /// In en, this message translates to:
  /// **'Cannot edit a cancelled/voided order.'**
  String get dlgCannotEditCancelledOrder;

  /// No description provided for @dlgCannotEditIssuedInvoice.
  ///
  /// In en, this message translates to:
  /// **'Cannot edit: A final invoice has already been issued. Enable \'Allow Invoice Editing\' in Settings.'**
  String get dlgCannotEditIssuedInvoice;

  /// No description provided for @dlgCannotEditCancelledPo.
  ///
  /// In en, this message translates to:
  /// **'Cannot edit a cancelled/voided {type}.'**
  String dlgCannotEditCancelledPo(Object type);

  /// No description provided for @dlgCannotEditFinalizedBill.
  ///
  /// In en, this message translates to:
  /// **'Cannot edit: {reason}. Enable \'Allow Invoice Editing\' in Settings.'**
  String dlgCannotEditFinalizedBill(Object reason);

  /// No description provided for @dlgSaveFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String dlgSaveFailedToast(Object error);

  /// No description provided for @dlgEditingSharedDetails.
  ///
  /// In en, this message translates to:
  /// **'Editing shared details for {count} records.'**
  String dlgEditingSharedDetails(Object count);

  /// No description provided for @payRecordSupplierRefund.
  ///
  /// In en, this message translates to:
  /// **'Record Supplier Refund'**
  String get payRecordSupplierRefund;

  /// No description provided for @payRecordSupplierPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Supplier Payment'**
  String get payRecordSupplierPayment;

  /// No description provided for @payRecordRefund.
  ///
  /// In en, this message translates to:
  /// **'Record Refund'**
  String get payRecordRefund;

  /// No description provided for @payRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get payRecordPayment;

  /// No description provided for @payTotalExceedsBalance.
  ///
  /// In en, this message translates to:
  /// **'Total exceeds balance.'**
  String get payTotalExceedsBalance;

  /// No description provided for @payEnterValidAmountOrDisc.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount or discount.'**
  String get payEnterValidAmountOrDisc;

  /// No description provided for @payCancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get payCancelBtn;

  /// No description provided for @paySaveBtn.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get paySaveBtn;

  /// No description provided for @payTickAtLeastOneDoc.
  ///
  /// In en, this message translates to:
  /// **'Tick at least one document to settle.'**
  String get payTickAtLeastOneDoc;

  /// No description provided for @payInvalidAmountForDoc.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount for {doc}.'**
  String payInvalidAmountForDoc(Object doc);

  /// No description provided for @payEnterAmountOrCredit.
  ///
  /// In en, this message translates to:
  /// **'Enter a payment amount > 0 or select an open CN/DN credit.'**
  String get payEnterAmountOrCredit;

  /// No description provided for @payExcessRefundDue.
  ///
  /// In en, this message translates to:
  /// **'Excess (Refund Due):'**
  String get payExcessRefundDue;

  /// No description provided for @attSavedVerifiedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved & SHA-256 verified {count} file(s).'**
  String attSavedVerifiedToast(Object count);

  /// No description provided for @attErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Attachment error: {error}'**
  String attErrorToast(Object error);

  /// No description provided for @attVerifySummaryToast.
  ///
  /// In en, this message translates to:
  /// **'Verified: {verified} | Missing: {missing} | Corrupted: {corrupted} | Recovered: {recovered}'**
  String attVerifySummaryToast(
      Object corrupted, Object missing, Object recovered, Object verified);

  /// No description provided for @attDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Attachment'**
  String get attDeleteTitle;

  /// No description provided for @attDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete \'{name}\' from this record?'**
  String attDeleteConfirm(Object name);

  /// No description provided for @attDeleteBtn.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get attDeleteBtn;

  /// No description provided for @attRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Removed \'{name}\'.'**
  String attRemovedToast(Object name);

  /// No description provided for @attDeleteFailedToast.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String attDeleteFailedToast(Object error);

  /// No description provided for @attCannotOpenToast.
  ///
  /// In en, this message translates to:
  /// **'Cannot open: integrity status is {status}'**
  String attCannotOpenToast(Object status);

  /// No description provided for @attScopedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} file(s)  |  Scoped & SHA-256 verified'**
  String attScopedSubtitle(Object count);

  /// No description provided for @attVerifyRecoverTooltip.
  ///
  /// In en, this message translates to:
  /// **'Verify & Recover'**
  String get attVerifyRecoverTooltip;

  /// No description provided for @attAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get attAddBtn;

  /// No description provided for @attShareTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get attShareTooltip;

  /// No description provided for @retDeliverSalesOrder.
  ///
  /// In en, this message translates to:
  /// **'Deliver Sales Order'**
  String get retDeliverSalesOrder;

  /// No description provided for @retEquipmentReturn.
  ///
  /// In en, this message translates to:
  /// **'Equipment Return'**
  String get retEquipmentReturn;

  /// No description provided for @retFullDelivery.
  ///
  /// In en, this message translates to:
  /// **'Full Delivery'**
  String get retFullDelivery;

  /// No description provided for @retFullReturn.
  ///
  /// In en, this message translates to:
  /// **'Full Return'**
  String get retFullReturn;

  /// No description provided for @retPartialDelivery.
  ///
  /// In en, this message translates to:
  /// **'Partial Delivery'**
  String get retPartialDelivery;

  /// No description provided for @retPartialReturn.
  ///
  /// In en, this message translates to:
  /// **'Partial Return'**
  String get retPartialReturn;

  /// No description provided for @retInvoiceAutoLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice # (Auto)'**
  String get retInvoiceAutoLabel;

  /// No description provided for @retCustPoRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Cust. PO / Ref'**
  String get retCustPoRefLabel;

  /// No description provided for @retDeliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date: {date}'**
  String retDeliveryDateLabel(Object date);

  /// No description provided for @retPartialDeliveryOk.
  ///
  /// In en, this message translates to:
  /// **'Partial delivery recorded successfully.'**
  String get retPartialDeliveryOk;

  /// No description provided for @retPartialReturnOk.
  ///
  /// In en, this message translates to:
  /// **'Partial return recorded successfully.'**
  String get retPartialReturnOk;

  /// No description provided for @retActionFailed.
  ///
  /// In en, this message translates to:
  /// **'{action} failed: {error}'**
  String retActionFailed(Object action, Object error);

  /// No description provided for @updPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates via Google Play'**
  String get updPlayTitle;

  /// No description provided for @updPlayBody.
  ///
  /// In en, this message translates to:
  /// **'This Google Play build removes the in-app updater and package installer. Please open Google Play to check for and install updates for Rental ERP.'**
  String get updPlayBody;

  /// No description provided for @updFdroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates via F-Droid'**
  String get updFdroidTitle;

  /// No description provided for @updFdroidBody.
  ///
  /// In en, this message translates to:
  /// **'This F-Droid build removes the in-app updater and package installer. Please open the F-Droid app on your device to check for and install updates for Rental ERP.'**
  String get updFdroidBody;

  /// No description provided for @updFdroidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please update Rental ERP from the F-Droid app'**
  String get updFdroidSubtitle;

  /// No description provided for @updAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update Available: v{version}'**
  String updAvailableTitle(Object version);

  /// No description provided for @updLaterBtn.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updLaterBtn;

  /// No description provided for @payWriteOffBadDebt.
  ///
  /// In en, this message translates to:
  /// **'Write off Bad Debt'**
  String get payWriteOffBadDebt;

  /// No description provided for @payCustomerDefaulted.
  ///
  /// In en, this message translates to:
  /// **'Customer defaulted.'**
  String get payCustomerDefaulted;

  /// No description provided for @paySyncLumpSum.
  ///
  /// In en, this message translates to:
  /// **'Sync Lump-Sum'**
  String get paySyncLumpSum;

  /// No description provided for @pickerNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get pickerNoResults;

  /// No description provided for @modeDirectSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct Sale'**
  String get modeDirectSaleTitle;

  /// No description provided for @modeDirectSaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sell items outright (reserves stock until delivered)'**
  String get modeDirectSaleSubtitle;

  /// No description provided for @modeHireInTitle.
  ///
  /// In en, this message translates to:
  /// **'Rent from Supplier (Hire-In)'**
  String get modeHireInTitle;

  /// No description provided for @modeHireInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sub-rent equipment temporarily (tracks return)'**
  String get modeHireInSubtitle;

  /// No description provided for @ledgerViewPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Ledger View'**
  String get ledgerViewPickerTitle;

  /// No description provided for @ledgerViewHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get ledgerViewHistoryTitle;

  /// No description provided for @ledgerViewHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View payment receipts & recorded logs'**
  String get ledgerViewHistorySubtitle;

  /// No description provided for @ledgerViewOutstandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Ledger'**
  String get ledgerViewOutstandingTitle;

  /// No description provided for @ledgerViewOutstandingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check unpaid balance & line item debits'**
  String get ledgerViewOutstandingSubtitle;

  /// No description provided for @riskProceedAnyway.
  ///
  /// In en, this message translates to:
  /// **'Proceed Anyway'**
  String get riskProceedAnyway;

  /// No description provided for @expNoRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No records found.'**
  String get expNoRecordsFound;

  /// No description provided for @expClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get expClearFilters;

  /// No description provided for @cndnAddAnotherItem.
  ///
  /// In en, this message translates to:
  /// **'Add Another Item'**
  String get cndnAddAnotherItem;

  /// No description provided for @cndnItemDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Item details unavailable.'**
  String get cndnItemDetailsUnavailable;

  /// No description provided for @biDefaultTaxRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Default {taxType} %'**
  String biDefaultTaxRateLabel(Object taxType);

  /// No description provided for @biDefaultTaxRateHelper.
  ///
  /// In en, this message translates to:
  /// **'Fallback when item tax % is blank'**
  String get biDefaultTaxRateHelper;

  /// No description provided for @invTaxPercentHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 for no tax • Leave blank to use business tax rate'**
  String get invTaxPercentHelper;

  /// No description provided for @modeCustomerOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'New Customer Order'**
  String get modeCustomerOrderTitle;

  /// No description provided for @modeSupplierOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'New Supplier Order'**
  String get modeSupplierOrderTitle;

  /// No description provided for @modeArSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts Receivable (A/R)'**
  String get modeArSubtitle;

  /// No description provided for @modeApSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts Payable (A/P)'**
  String get modeApSubtitle;

  /// No description provided for @modeRentalOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Rental Order'**
  String get modeRentalOrderTitle;

  /// No description provided for @modeRentalOrderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rent items out (daily/monthly, tracks return)'**
  String get modeRentalOrderSubtitle;

  /// No description provided for @modePurchaseOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Order (Buy)'**
  String get modePurchaseOrderTitle;

  /// No description provided for @modePurchaseOrderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy stock permanently (adds to inventory)'**
  String get modePurchaseOrderSubtitle;

  /// No description provided for @tabTrialBalance.
  ///
  /// In en, this message translates to:
  /// **'Trial Balance'**
  String get tabTrialBalance;

  /// No description provided for @tabBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get tabBalanceSheet;

  /// No description provided for @expRevTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense & Revenue'**
  String get expRevTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'id',
        'pt'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
