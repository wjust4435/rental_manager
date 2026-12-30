// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Rental ERP';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get tabDashboard => 'Übersicht';

  @override
  String get tabInventory => 'Inventar';

  @override
  String get tabRentals => 'Aufträge';

  @override
  String get tabHistory => 'Rechnungen';

  @override
  String get drawerManagement => 'VERWALTUNG';

  @override
  String get drawerBusinessInfo => 'Unternehmensdaten';

  @override
  String get drawerParties => 'Kontakte';

  @override
  String get drawerTransactions => 'TRANSAKTIONEN';

  @override
  String get drawerPosAndBills => 'Bestellungen & Belege';

  @override
  String get drawerLedgers => 'Kontenbücher (A/R ↔ A/P)';

  @override
  String get drawerCreditDebitNotes => 'Gutschriften & Lastschriften';

  @override
  String get drawerDocumentCenter => 'Dokumentencenter';

  @override
  String get drawerAccounting => 'BUCHHALTUNG';

  @override
  String get drawerFinancialReports => 'Finanzberichte';

  @override
  String get drawerExpenseRevenue => 'Ausgaben & Einnahmen';

  @override
  String get drawerLossesBadDebt => 'Verluste & Forderungsausfall';

  @override
  String get drawerDataSystem => 'DATEN & SYSTEM';

  @override
  String get drawerExportBackup => 'Backup exportieren (.zip)';

  @override
  String get drawerImportBackup => 'Backup importieren (.zip/.db)';

  @override
  String get drawerVerifyAttachments => 'Anhänge prüfen';

  @override
  String get dashTotalItems => 'Artikel gesamt';

  @override
  String get dashActiveRentalItems => 'Aktive Mietartikel';

  @override
  String get dashCustomers => 'Kunden';

  @override
  String get dashReturnedItems => 'Zurückgegebene Artikel';

  @override
  String get dashReceivablesAr => 'Forderungen (A/R)';

  @override
  String get dashPayablesAp => 'Verbindlichkeiten (A/P)';

  @override
  String get dashQuickActions => 'Schnellaktionen';

  @override
  String get dashEditQuickActions => 'Schnellaktionen bearbeiten';

  @override
  String get dashCustomize => 'Anpassen';

  @override
  String get dashQuickSetup => 'Schnelleinrichtung';

  @override
  String get dashSetupStep1 => '1. Firma, Region & Steuern festlegen';

  @override
  String get dashSetupStep2 => '2. Inventarartikel hinzufügen';

  @override
  String get dashSetupStep3 => '3. Kunde & erste Vermietung anlegen';

  @override
  String get dashOverdueOrders => 'Überfällige Aufträge';

  @override
  String get dashOverduePos => 'Überfällige Bestellungen / Rückgaben';

  @override
  String get dashDismiss => 'Ausblenden';

  @override
  String get dashRetry => 'Erneut versuchen';

  @override
  String get qaNewRental => 'Vermietung';

  @override
  String get qaNewPo => 'Bestellung';

  @override
  String get qaLedgers => 'Konten';

  @override
  String get qaBizInfo => 'Firma';

  @override
  String get qaProforma => 'Proforma';

  @override
  String get qaInvoice => 'Rechnung';

  @override
  String get qaParties => 'Kontakte';

  @override
  String get qaInventory => 'Inventar';

  @override
  String get qaReports => 'Berichte';

  @override
  String get businessInfoTitle => 'Unternehmensdaten';

  @override
  String get partiesTitle => 'Kontakte';

  @override
  String get tabCustomers => 'KUNDEN';

  @override
  String get tabSuppliers => 'LIEFERANTEN';

  @override
  String get posAndBillsTitle => 'Bestellungen & Belege';

  @override
  String get tabPurchaseOrder => 'BESTELLUNG';

  @override
  String get tabVendorBill => 'LIEFER.BELEG';

  @override
  String get ledgerCustomer => 'Kundenkonto';

  @override
  String get ledgerVendor => 'Lieferantenkonto';

  @override
  String get tabOutstanding => 'OFFEN';

  @override
  String get tabLedgerHistory => 'VERLAUF';

  @override
  String get ledgerTotalDue => 'Gesamt offen';

  @override
  String get ledgerTotalRefunds => 'Erstattungen';

  @override
  String get ledgerTotalOverpaid => 'Überzahlt';

  @override
  String get ledgerAllSettled => 'Alle Konten sind ausgeglichen!';

  @override
  String get docsSales => 'Verkaufsdokumente';

  @override
  String get docsPurchase => 'Einkaufsdokumente';

  @override
  String get tabProformas => 'PROFORMAS';

  @override
  String get tabInvoices => 'RECHNUNGEN';

  @override
  String get tabCreditNotes => 'GUTSCHRIFTEN';

  @override
  String get tabPos => 'BESTELL.';

  @override
  String get tabVendorBills => 'BELEGE';

  @override
  String get tabDebitNotes => 'LASTSCHR.';

  @override
  String get reportsTitle => 'Finanzberichte';

  @override
  String get tabProfitLoss => 'GEWINN & VERLUST';

  @override
  String get tabAgingSummary => 'FÄLLIGKEIT';

  @override
  String get tabTaxLiability => 'STEUERN';

  @override
  String get tabAssetRoi => 'ANLAGEN-ROI';

  @override
  String get plIncomeStatement => 'Gewinn- & Verlustrechnung';

  @override
  String get plRentalRevenue => 'Mieteinnahmen';

  @override
  String get plDirectSalesRevenue => 'Direktverkäufe';

  @override
  String get plDamagesPenalties => 'Schäden & Gebühren';

  @override
  String get plOtherRevenue => 'Sonstige Einnahmen';

  @override
  String get plPaymentRoundOff => 'Zahlungsrundung (Netto)';

  @override
  String get plDeductionsExpenses => 'Abzüge & Ausgaben';

  @override
  String get plDiscountsGiven => 'Gewährte Rabatte';

  @override
  String get plBadDebtWrittenOff => 'Forderungsausfälle';

  @override
  String get plVendorEquipmentHire => 'Fremdmiete';

  @override
  String get plOperationalExpenses => 'Betriebsausgaben';

  @override
  String get plNetProfitLoss => 'NETTOGEWINN / -VERLUST';

  @override
  String get sectionAppearance => 'DARSTELLUNG';

  @override
  String get sectionBusiness => 'UNTERNEHMEN';

  @override
  String get sectionDashboard => 'ÜBERSICHT';

  @override
  String get sectionNotifications => 'BENACHRICHTIGUNGEN';

  @override
  String get sectionScheduledDigests => 'GEPLANTE ZUSAMMENFASSUNGEN';

  @override
  String get sectionRegional => 'REGIONAL';

  @override
  String get sectionAbout => 'ÜBER';

  @override
  String get themeLabel => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get uiDensityLabel => 'Oberflächendichte';

  @override
  String get fontSizeLabel => 'Schriftgröße';

  @override
  String get fontStyleLabel => 'Schriftart';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get languageFollowsAndroid => 'Folgt der Android-Gerätesprache';

  @override
  String get numberFormatLabel => 'Zahlenformat';

  @override
  String get dateFormatLabel => 'Datumsformat';

  @override
  String get timeFormatLabel => 'Zeitformat';

  @override
  String get privacyTermsLabel => 'Datenschutz & Bedingungen';

  @override
  String get tellAFriendLabel => 'Empfehlen';

  @override
  String get tellAFriendSubtitle => 'App mit anderen teilen';

  @override
  String get closeLabel => 'Schließen';

  @override
  String get settRegionCurrencyBank => 'Region, Währung & Bank';

  @override
  String get settOpenRentalAlert => 'Hinweis offene Miete';

  @override
  String get settPaymentTolerance => 'Zahlungstoleranz (Rundung)';

  @override
  String get settCustomerAutoId => 'Kunden-Auto-ID';

  @override
  String get settSupplierAutoId => 'Lieferanten-Auto-ID';

  @override
  String get settProformaSignatures => 'Proforma-Unterschriften';

  @override
  String get settInvoiceSignatures => 'Rechnungs-Unterschriften';

  @override
  String get settLogoOnThermal => 'Logo auf 57mm-Bon';

  @override
  String get settAllowInvoiceEditing => 'Rechnungsbearbeitung erlauben';

  @override
  String get settTopCustomersByRevenue => 'Top-Kunden nach Umsatz';

  @override
  String get settPaymentHistoryTimeStamp => 'Uhrzeit im Zahlungsverlauf';

  @override
  String get settOverdueAlert => 'Überfälligkeitswarnung';

  @override
  String get settPendingPaymentReminder => 'Zahlungserinnerung';

  @override
  String get settDailySummary => 'Tagesübersicht';

  @override
  String get settCheckForUpdates => 'Nach Updates suchen';

  @override
  String get settTapToExpand => 'Tippen zum Aufklappen';

  @override
  String get biBusinessLogo => 'Firmenlogo';

  @override
  String get biUploadLogo => 'Logo hochladen';

  @override
  String get biChange => 'Ändern';

  @override
  String get biRemove => 'Entfernen';

  @override
  String get biAccountDocs => 'Unterlagen & Zertifikate';

  @override
  String get biAttachDoc => 'Dokument anhängen';

  @override
  String get biBusinessName => 'Firmenname *';

  @override
  String get biPrimaryPhone => 'Haupttelefon';

  @override
  String get biAlternatePhone => 'Zweittelefon';

  @override
  String get biEmailAddress => 'E-Mail-Adresse';

  @override
  String get biAddress => 'Adresse';

  @override
  String get biRegionCurrencyHeader => 'Region & Währung (pro Firma)';

  @override
  String get biCountryRegion => 'Land / Region';

  @override
  String get searchCustomers => 'Kunden suchen...';

  @override
  String get searchSuppliers => 'Lieferanten suchen...';

  @override
  String get searchActivePos => 'Aktive Bestellungen suchen...';

  @override
  String get searchVendorBills => 'Lieferantenbelege suchen...';

  @override
  String get menuNewOrder => 'Neuer Auftrag';

  @override
  String get menuNewPo => 'Neue Bestellung';

  @override
  String get menuStatementHistory => 'Auszug / Verlauf';

  @override
  String get menuCall => 'Anrufen';

  @override
  String get menuEdit => 'Bearbeiten';

  @override
  String get menuDocuments => 'Dokumente';

  @override
  String get menuFlagBlacklist => 'Markieren / Sperren';

  @override
  String get menuRemoveFlag => 'Markierung entfernen';

  @override
  String get menuSharePdf => 'PDF teilen';

  @override
  String get menuAttachProof => 'Beleg anhängen';

  @override
  String get menuOpenPaymentLedger => 'Im Zahlungskonto öffnen';

  @override
  String get menuCustomerProfile => 'Kundenprofil';

  @override
  String get menuSupplierProfile => 'Lieferantenprofil';

  @override
  String get filterEntries => 'Einträge filtern';

  @override
  String get filterReset => 'Zurücksetzen';

  @override
  String get filterEntryType => 'Eintragsart';

  @override
  String get filterAccount => 'Konto';

  @override
  String get filterDateRange => 'Zeitraum';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterExpenses => 'Ausgaben';

  @override
  String get filterRevenues => 'Einnahmen';

  @override
  String get filterTransfers => 'Umbuchungen';

  @override
  String get filterCash => 'Bar';

  @override
  String get filterBank => 'Bank';

  @override
  String get filterAllTime => 'Gesamt';

  @override
  String get filterThisMonth => 'Dieser Monat';

  @override
  String get filterLastMonth => 'Letzter Monat';

  @override
  String get filterThisFy => 'Dieses GJ';

  @override
  String get filterCustom => 'Benutzerdef.';

  @override
  String get filterCategory => 'Kategorie';

  @override
  String get filterVendorSource => 'Lieferant / Quelle';

  @override
  String get filterApply => 'Filter anwenden';

  @override
  String get menuViewLedger => 'Konto anzeigen';

  @override
  String get menuAttachments => 'Anhänge';

  @override
  String get menuEditPo => 'Bestellung bearb.';

  @override
  String get menuEditHireIn => 'Fremdmiete bearb.';

  @override
  String get menuPoPdf => 'Bestellung PDF';

  @override
  String get menuVendorBillPdf => 'Beleg PDF';

  @override
  String get menuHireInPdf => 'Fremdmiete PDF';

  @override
  String get menuRentalBillPdf => 'Mietbeleg PDF';

  @override
  String get menuProformaPdf => 'Proforma PDF';

  @override
  String get menuSalesOrderPdf => 'Auftrag PDF';

  @override
  String get menuInvoicePdf => 'Rechnung PDF';

  @override
  String get menuCancelOrder => 'Auftrag stornieren';

  @override
  String get menuCancelInvoice => 'Rechnung stornieren';

  @override
  String get menuCancelSale => 'Verkauf stornieren';

  @override
  String get menuCancelSalesOrder => 'Verk.auftrag storn.';

  @override
  String get menuCancelPo => 'Bestellung storn.';

  @override
  String get menuCancelHireIn => 'Fremdmiete storn.';

  @override
  String get finBreakdown => 'Details';

  @override
  String get finBreakdownUpper => 'AUFSCHLÜSSELUNG';

  @override
  String get finTapToHide => 'Ausblenden';

  @override
  String get finNote => 'Notiz';

  @override
  String get finTotal => 'Gesamt';

  @override
  String get finPaid => 'Bezahlt';

  @override
  String get finOrderTotal => 'Auftragssumme:';

  @override
  String get finEstimatedTotal => 'Geschätzt gesamt:';

  @override
  String get finEstimatedHire => 'Geschätzte Miete:';

  @override
  String get finIncludesTax => 'Inkl. Steuer:';

  @override
  String get finIncludesEstTax => 'Inkl. gesch. Steuer:';

  @override
  String get finItemsSubtotal => 'Zwischensumme:';

  @override
  String get finHireSubtotal => 'Miete Zwischensumme:';

  @override
  String get finTotalBilled => 'Gesamt berechnet:';

  @override
  String get finPenalty => 'Gebühr / Strafe:';

  @override
  String get finTotalTax => 'Steuer gesamt:';

  @override
  String get finDeductionDiscount => 'Abzug / Rabatt:';

  @override
  String get finShortAdj => 'Abrundung:';

  @override
  String get finOverAdj => 'Aufrundung:';

  @override
  String get finWrittenOff => 'Abgeschrieben:';

  @override
  String get finAdvanceSecurity => 'Anzahlung / Kaution:';

  @override
  String get finAdvSecurity => 'Anz./Kaution:';

  @override
  String get finAdvancePaid => 'Anzahlung / Bezahlt:';

  @override
  String get finPaidAtSale => 'Bei Verkauf bez.:';

  @override
  String get finPayments => 'Zahlung(en):';

  @override
  String get finRefunds => 'Erstattung(en):';

  @override
  String get finRefundsRcvd => 'Erstattung erh.:';

  @override
  String get finRefundIssued => 'Erstattung gezahlt:';

  @override
  String get finCurrentBalance => 'Aktueller Saldo:';

  @override
  String get finFinalBalance => 'Endsaldo:';

  @override
  String get finBalanceCleared => 'Ausgeglichen';

  @override
  String get finRefundPending => 'Erstattung offen:';

  @override
  String get finVoidedCancelled => 'STORNIERT';

  @override
  String get tagSale => 'VERKAUF';

  @override
  String get tagRental => 'MIETE';

  @override
  String get tagBuy => 'KAUF';

  @override
  String get tagHireIn => 'FREMDMIETE';

  @override
  String get tagCancelled => 'STORNIERT';

  @override
  String get tagBadDebt => 'AUSFALL';

  @override
  String get tagPaid => 'BEZAHLT';

  @override
  String get tagRefundDue => 'ERSTATTUNG';

  @override
  String get tagReceivable => 'FORDERUNG';

  @override
  String get tagPayable => 'VERBINDL.';

  @override
  String get actionDeliver => 'Liefern';

  @override
  String get actionReturn => 'Rückgabe';

  @override
  String get labelSaleDate => 'Verkaufsdatum:';

  @override
  String get labelOrderDate => 'Auftragsdatum:';

  @override
  String get labelCheckout => 'Ausgabe:';

  @override
  String get labelDelivery => 'Lieferung:';

  @override
  String get labelDue => 'Fällig:';

  @override
  String get searchItems => 'Artikel suchen...';

  @override
  String get invEmpty =>
      'Keine Artikel gefunden.\\nTippe auf +, um welche hinzuzufügen.';

  @override
  String get invFree => 'Frei';

  @override
  String get invOut => 'Ausgel.';

  @override
  String get invTotal => 'Gesamt';

  @override
  String get invLost => 'Verlust';

  @override
  String get invRentLabel => 'Miete';

  @override
  String get invSaleLabel => 'Verkauf';

  @override
  String get invTaxLabel => 'Steuer';

  @override
  String get invMonthlyBilling => 'Monatsabrechnung';

  @override
  String get invActiveRenters => 'Aktive Mieter';

  @override
  String get invEditDetails => 'Details bearbeiten';

  @override
  String get invLogRepair => 'Reparatur erfassen';

  @override
  String get invRepairHistory => 'Reparaturverlauf';

  @override
  String get invAddItem => 'Artikel hinzufügen';

  @override
  String get activeOrdersTitle => 'Aktive Aufträge & Mieten';

  @override
  String get searchActiveOrders => 'Aktive Mieten & Aufträge suchen...';

  @override
  String get activeOrdersEmpty =>
      'Keine aktiven Mieten oder offenen Lieferungen.';

  @override
  String get searchHistory => 'Verlauf suchen...';

  @override
  String get historyEmpty => 'Noch kein abgeschlossener Verlauf.';

  @override
  String get drawerSandboxMode => 'Demo-Modus  •  Konto wechseln';

  @override
  String get drawerAdminMode => 'Admin  •  Konto wechseln';

  @override
  String get mediaCheckTitle => 'Medien-Integritätsprüfung';

  @override
  String get mediaCheckTotalLinks => 'DB-Verknüpfungen gesamt:';

  @override
  String get mediaCheckVerified => 'Verifiziert (SHA-256 OK):';

  @override
  String get mediaCheckMissing => 'Fehlende Dateien:';

  @override
  String get mediaCheckCorrupted => 'Beschädigt / Abweichend:';

  @override
  String get mediaCheckRecovered => 'Wiederhergestellt:';

  @override
  String get acctSwitchTitle => 'Geschäftskonto wechseln';

  @override
  String get acctSwitchHint =>
      'Konto antippen zum Laden. Ein anderes Konto gedrückt halten zum Löschen.';

  @override
  String get acctActive => 'Aktiv';

  @override
  String get acctDemoSubtitleActive => 'Aktiv (isolierte Sandbox)';

  @override
  String get acctDemoSubtitleIdle => 'Alle Funktionen mit Beispieldaten testen';

  @override
  String get acctAddNew => 'Neue Firma hinzufügen';

  @override
  String get acctResetDemo => 'Demo-Daten zurücksetzen';

  @override
  String get biIntroCaption =>
      'Diese Daten erscheinen auf Rechnungen, Angeboten und Konten.';

  @override
  String get biLogoCaption =>
      'Wird im Menü, auf Proformas und Endrechnungen angezeigt.';

  @override
  String get biDocsCaption =>
      'Nachweise, Steuerunterlagen, Bankbriefe oder QR (SHA-256 geprüft).';

  @override
  String get biRegionCaption =>
      'Legt Bankcodes, Steuervorlagen und Zahlungsoptionen fest.';

  @override
  String get biCurrencySymbolLabel => 'Währungssymbol:';

  @override
  String get biCustomCurrencyLabel => 'Eigenes Symbol (max. 4 Zeichen)';

  @override
  String get biFiscalTaxSetup => 'Geschäftsjahr & Steuern';

  @override
  String get biFyStartMonth => 'Startmonat des Geschäftsjahres';

  @override
  String get biFyCaption => 'Wird für Belegnummern genutzt (z. B. INV-2025-1).';

  @override
  String get biTaxProfile => 'Steuerprofil';

  @override
  String get biTaxType => 'Steuerart';

  @override
  String get biTaxMode => 'Steuermodus';

  @override
  String get biTaxExclusive => 'Netto (zzgl.)';

  @override
  String get biTaxInclusive => 'Brutto (inkl.)';

  @override
  String get biNoTaxApplied =>
      'Keine Steuer wird auf Endrechnungen angewendet.';

  @override
  String get biOpeningBalances => 'Anfangssalden (Kasse & Bank)';

  @override
  String get biOpeningBalancesCaption =>
      'Optionale Startsalden ab dem ausgewählten Stichtag.';

  @override
  String get biOpeningCash => 'Kasse Anfang';

  @override
  String get biOpeningBank => 'Bank Anfang';

  @override
  String get biAsOfDateAllHistory => 'Stichtag: Gesamter Verlauf (tippen)';

  @override
  String get biAsOfDatePrefix => 'Stichtag:';

  @override
  String get biBankPaymentDetails => 'Bankkonto & Zahlungsdaten (Rechnungen)';

  @override
  String get biSaveBusinessInfo => 'Firmendaten speichern';

  @override
  String get biSavedToast => 'Firmendaten gespeichert';

  @override
  String get cndnDebitNotesTitle => 'Lastschriften (A/P)';

  @override
  String get cndnCreditNotesTitle => 'Gutschriften (A/R)';

  @override
  String get cndnNewVendorDebit => 'Neue Lieferantenlastschrift';

  @override
  String get cndnNewCustomerCredit => 'Neue Kundengutschrift';

  @override
  String get cndnDebitNote => 'Lastschrift';

  @override
  String get cndnCreditNote => 'Gutschrift';

  @override
  String get cndnDeductionClaim => 'Abzugsforderung';

  @override
  String get cndnTabPending => 'Offen';

  @override
  String get cndnTabIssued => 'Ausgestellt';

  @override
  String get cndnTabVoidRej => 'Storn./Abg.';

  @override
  String get taxReportTitle => 'Steuerbericht (USt − Vorsteuer)';

  @override
  String get taxOutputBase => 'Bemessungsgrundlage Ausgang';

  @override
  String get taxOutputCollected => 'Erhobene Ausgangssteuer';

  @override
  String get taxInputBase => 'Bemessungsgrundlage Eingang';

  @override
  String get taxInputCredit => 'Vorsteuerabzug (Bestellungen)';

  @override
  String get taxNetPayable => 'NETTO-STEUERSCHULD';

  @override
  String get taxNetCredit => 'NETTO-VORSTEUERGUTHABEN';

  @override
  String get taxOutputBySlab => 'Ausgangssteuer nach Satz';

  @override
  String get taxInputBySlab => 'Vorsteuer nach Satz';

  @override
  String get acctCannotDeleteTitle => 'Konto kann nicht gelöscht werden';

  @override
  String acctCannotDeleteActive(Object name) {
    return 'Wechseln Sie zu einem anderen Geschäftskonto, bevor Sie \"$name\" löschen.';
  }

  @override
  String get acctCannotDeleteLast =>
      'Mindestens ein persönliches Geschäftskonto muss bestehen bleiben.';

  @override
  String get acctDeleteConfirmTitle => 'Geschäftskonto löschen';

  @override
  String acctDeleteConfirmMsg(Object name) {
    return 'Möchten Sie \"$name\" und alle lokalen Bestände, Aufträge, Rechnungen und Anhänge dauerhaft löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String acctDeletedToast(Object name) {
    return '\"$name\" gelöscht';
  }

  @override
  String get acctDemoName => 'DEMO-BETRIEB';

  @override
  String get acctSandboxTag => 'SANDBOX';

  @override
  String get acctResetDemoConfirmMsg =>
      'Demo-Betrieb auf den ursprünglichen Beispieldatensatz zurücksetzen? Ihre persönlichen Konten sind nicht betroffen.';

  @override
  String get acctNewBusinessPromptTitle => 'Neuer Firmenname';

  @override
  String get acctBusinessNameLabel => 'Firmenname *';

  @override
  String get acctBusinessNameHint => 'z. B. Filiale Süd';

  @override
  String get acctCreateButton => 'Erstellen';

  @override
  String get acctReservedNameToast =>
      'Dieser Name ist für die Demo-Sandbox reserviert. Bitte wählen Sie einen anderen Namen.';

  @override
  String get acctExistsToast =>
      'Ein Geschäftskonto mit diesem Namen existiert bereits.';

  @override
  String get invAddItemTitle => 'Material / Artikel hinzufügen';

  @override
  String get invEditItemTitle => 'Artikel bearbeiten';

  @override
  String get invNameLabel => 'Material- / Artikelname *';

  @override
  String get invTotalStockLabel => 'Gesamtbestand *';

  @override
  String get invLostDamagedLabel => 'Verloren / Beschädigt';

  @override
  String get invCategoryLabel => 'Kategorie';

  @override
  String get invBillingCycleLabel => 'Abrechnungszyklus';

  @override
  String invRateLabel(Object currency) {
    return 'Mietpreis ($currency)';
  }

  @override
  String invSaleRateLabel(Object currency) {
    return 'Verkaufspreis ($currency)';
  }

  @override
  String get invTaxPercentLabel => 'Steuersatz %';

  @override
  String get invHsnTaxCodeLabel => 'HSN / Steuercode';

  @override
  String get invNotesLabel => 'Notizen';

  @override
  String get invCapitalAssetTitle => 'Anlagevermögen (Optional)';

  @override
  String get invCapitalAssetSubtitle =>
      'Kaufpreis, Nutzungsdauer & Abschreibungsdatum';

  @override
  String invUnitPurchasePriceLabel(Object currency) {
    return 'Kaufpreis pro Einheit ($currency)';
  }

  @override
  String get invLifeMonthsLabel => 'Nutzungsdauer (Monate)';

  @override
  String get invPurchaseDatePrefix => 'Kaufdatum:';

  @override
  String get invPerDay => 'Pro Tag';

  @override
  String get invPerMonth => 'Pro Monat';

  @override
  String get invNameRequired => 'Name ist erforderlich';

  @override
  String get invValidQtyRequired => 'Gültige Menge eingeben';

  @override
  String get invInvalidVal => 'Ungültig';

  @override
  String get invLogMaintenanceTitle => 'Wartung erfassen';

  @override
  String invRepairCostLabel(Object currency) {
    return 'Reparaturkosten ($currency)';
  }

  @override
  String get invMaintenanceNotesLabel => 'Wartungsnotizen';

  @override
  String invRepairHistoryTitle(Object name) {
    return 'Reparaturverlauf — $name';
  }

  @override
  String get invNoRepairLogs =>
      'Keine Reparatureinträge für diesen Artikel gefunden.';

  @override
  String invHoldersSummary(Object avail, Object rented, Object total) {
    return 'Ausgel.: $rented  •  Frei: $avail  •  Gesamt: $total';
  }

  @override
  String get invNoHolders => 'Keine aktiven Mieter für diesen Artikel.';

  @override
  String get invRenameCategoryTitle => 'Kategorie umbenennen';

  @override
  String get invCategoryNameLabel => 'Kategoriename';

  @override
  String get invRenameButton => 'Umbenennen';

  @override
  String get rentalsFilterAllActive => 'Alle Aktiven';

  @override
  String get rentalsFilterRentalsOnly => 'Nur Mieten';

  @override
  String get rentalsFilterPendingDelivery => 'Offene Lieferungen';

  @override
  String rentalsScopedBanner(Object label) {
    return 'Aktiver Auftrag für $label';
  }

  @override
  String get rentalsScopedEmpty =>
      'Dieser Auftrag wurde abgeschlossen oder geschlossen.';

  @override
  String get historyFilterAll => 'Alle';

  @override
  String get historyFilterRentalsOnly => 'Nur Mieten';

  @override
  String get historyFilterSalesOnly => 'Nur Direktverkäufe';

  @override
  String get historyFilterSettledClosed => 'Ausgeglichen / Geschlossen';

  @override
  String get historyFilterOutstandingOpen => 'Offen';

  @override
  String get historyFilterCancelled => 'Storniert';

  @override
  String historyCancelTitle(Object label) {
    return '$label stornieren';
  }

  @override
  String get historyCancelDirectSaleMsg =>
      'Möchten Sie diesen Direktverkauf wirklich stornieren? Der Lagerbestand wird wiederhergestellt.';

  @override
  String get historyCancelInvoiceMsg =>
      'Möchten Sie diese Rechnung wirklich stornieren? Sie wird als STORNIERT markiert.';

  @override
  String historyCancelSuccessToast(Object label) {
    return '$label erfolgreich storniert.';
  }

  @override
  String get partiesFilterAll => 'Alle';

  @override
  String get partiesFilterWithBalance => 'Mit Saldo';

  @override
  String get partiesFilterBlacklisted => 'Gesperrt';

  @override
  String get partiesAddCustomer => 'Kunde hinzufügen';

  @override
  String get partiesAddSupplier => 'Lieferant hinzufügen';

  @override
  String get partiesEditCustomer => 'Kunde bearbeiten';

  @override
  String get partiesEditSupplier => 'Lieferant bearbeiten';

  @override
  String get partiesNameLabel => 'Firmen- / Name *';

  @override
  String get partiesPrimaryPhoneLabel => 'Haupttelefon *';

  @override
  String get partiesAltPhoneLabel => 'Zweite Telefonnummer';

  @override
  String get partiesEmailLabel => 'E-Mail-Adresse';

  @override
  String get partiesBillingAddressLabel => 'Rechnungsadresse';

  @override
  String get partiesTaxRegNoLabel => 'Steuernummer / USt-IdNr.';

  @override
  String get partiesPaymentTermsLabel => 'Zahlungsziel';

  @override
  String partiesCreditLimitLabel(Object currency) {
    return 'Kreditlimit ($currency)';
  }

  @override
  String get partiesBlacklistFlagLabel => 'Sperre / Risiko-Kennzeichnung';

  @override
  String partiesCopyNoTooltip(Object partyType) {
    return 'Tippen zum Kopieren der $partyType-Nr.';
  }

  @override
  String partiesSince(Object date) {
    return 'Seit $date';
  }

  @override
  String partiesPayableTag(Object amount) {
    return 'Zahlbar $amount';
  }

  @override
  String partiesOwesTag(Object amount) {
    return 'Schuldet $amount';
  }

  @override
  String get partiesNoCustomers => 'Noch keine Kunden.';

  @override
  String get partiesNoSuppliers => 'Noch keine Lieferanten.';

  @override
  String get partiesFlagTitle => 'Sperrliste';

  @override
  String get partiesRemoveFlagTitle => 'Sperre aufheben';

  @override
  String partiesFlagMsg(Object name) {
    return '$name sperren / als Risikokunde markieren?';
  }

  @override
  String partiesRemoveFlagMsg(Object name) {
    return 'Sperre für $name aufheben?';
  }

  @override
  String get partiesFlagButton => 'Sperren';

  @override
  String get partiesRemoveButton => 'Aufheben';

  @override
  String get profileLifetimeBilled => 'Gesamt abgerechnet';

  @override
  String get profileLifetimePaid => 'Gesamt bezahlt';

  @override
  String get profileOwedBalance => 'Offener Saldo';

  @override
  String get profileRefundBalance => 'Guthabensaldo';

  @override
  String get profileTabOrders => 'Aufträge';

  @override
  String get profileTabLedger => 'Zahlungen / Konto';

  @override
  String get profileTabItemsOut => 'Unterwegs';

  @override
  String get profileBankSectionTitle => 'Bankkonto & Zahlungsdaten';

  @override
  String get profileBankName => 'Bankname';

  @override
  String get profileAccountName => 'Kontoinhaber';

  @override
  String get profileAccountNo => 'Kontonummer / IBAN';

  @override
  String get profileBankCode => 'BLZ / BIC / IFSC';

  @override
  String get orderSectionCustomerDetails => 'Kundendaten';

  @override
  String get orderSectionSupplierDetails => 'Lieferantendaten';

  @override
  String get orderSectionSelectItemsSell => 'Artikel zum Verkauf auswählen';

  @override
  String get orderSectionSelectEquipment => 'Ausrüstung auswählen';

  @override
  String get orderSectionSelectMaterials => 'Materialien auswählen';

  @override
  String get orderSectionOrderDetails => 'Auftragsdetails';

  @override
  String get orderTitleCreateRental => 'Mietauftrag erstellen';

  @override
  String get orderTitleCreateSales => 'Verkaufsauftrag erstellen';

  @override
  String get orderTitleCreatePurchase => 'Bestellung erstellen';

  @override
  String get orderTitleCreateHireIn => 'Fremdmiete erstellen';

  @override
  String get orderLabelCustomer => 'Kunde';

  @override
  String get orderLabelSupplier => 'Lieferant';

  @override
  String get orderLabelOrderDate => 'Auftragsdatum';

  @override
  String get orderLabelCheckoutDate => 'Ausgabedatum';

  @override
  String orderLabelAdvancePaid(Object currency) {
    return 'Anzahlung / Bezahlt ($currency)';
  }

  @override
  String orderLabelAdvance(Object currency) {
    return 'Anzahlung ($currency)';
  }

  @override
  String get orderLabelMethod => 'Zahlungsart';

  @override
  String get orderLabelOrderNoAuto => 'Auftragsnummer (Auto)';

  @override
  String get orderLabelPoNoAuto => 'Bestellnummer (Auto)';

  @override
  String get orderLabelCustPoRef => 'Kunden-Bestell-Nr. / Ref';

  @override
  String get orderLabelSupplierPoRef => 'Lieferanten-Ref';

  @override
  String get orderLabelDeliveryDateOpt => 'Lieferdatum (Opt.)';

  @override
  String get orderLabelReturnDateOpt => 'Rückgabedatum (Opt.)';

  @override
  String get orderLabelExpectedDeliveryOpt => 'Erwartete Lieferung (Opt.)';

  @override
  String get orderLabelNotes => 'Auftragsnotizen';

  @override
  String get orderLabelAttachDocPhoto => 'Beleg / Foto anhängen';

  @override
  String orderLabelPrice(Object currency) {
    return 'Preis ($currency)';
  }

  @override
  String orderLabelRate(Object currency) {
    return 'Mietpreis ($currency)';
  }

  @override
  String orderLabelUnitCost(Object currency) {
    return 'Stückkosten ($currency)';
  }

  @override
  String get orderTaxableBase => 'Steuerbasis:';

  @override
  String get orderItemsSubtotal => 'Zwischensumme Artikel:';

  @override
  String orderEstBase(Object period) {
    return 'Geschätzte Basis ($period):';
  }

  @override
  String orderEstSubtotal(Object period) {
    return 'Geschätzte Zwischensumme ($period):';
  }

  @override
  String get orderMonthlySubtotal => 'Monatliche Zwischensumme:';

  @override
  String get orderDailySubtotal => 'Tägliche Zwischensumme:';

  @override
  String get orderGrandTotal => 'GESAMTSUMME';

  @override
  String get orderEstOrderTotal => 'GESCHÄTZTE GESAMTSUMME';

  @override
  String get orderOpenEndedEstimate => 'OFFENE SCHÄTZUNG';

  @override
  String get orderEstMonthlyRate => 'GESCHÄTZTER MONATSSATZ';

  @override
  String get orderEstDailyRate => 'GESCHÄTZTER TAGESSATZ';

  @override
  String get orderSaveSales => 'Verkaufsauftrag speichern';

  @override
  String get orderSaveRental => 'Mietauftrag speichern';

  @override
  String get orderSavePurchase => 'Bestellung speichern';

  @override
  String get orderSaveHireIn => 'Fremdmiete speichern';

  @override
  String get orderSelectCustomerToast => 'Bitte wählen Sie einen Kunden aus.';

  @override
  String get orderSelectSupplierToast =>
      'Bitte wählen Sie einen Lieferanten aus.';

  @override
  String get orderAddOneItemToast => 'Mindestens einen Artikel hinzufügen.';

  @override
  String get orderAddOneValidLineToast =>
      'Bitte mindestens eine gültige Artikelzeile hinzufügen.';

  @override
  String get poEmptyScoped => 'Bestellung erhalten oder nicht mehr offen.';

  @override
  String get poEmptyActive =>
      'Keine aktiven Bestellungen oder Fremdmieten offen.\\nTippe auf +, um eine zu erstellen.';

  @override
  String get poEmptyBills => 'Noch keine Lieferantenrechnungen erfasst.';

  @override
  String get poTooltipNewOrder => 'Neue Bestellung';

  @override
  String get poFilterAllPos => 'Alle Bestellungen';

  @override
  String get poFilterPurchaseOrders => 'Kaufbestellungen';

  @override
  String get poFilterVendorRentals => 'Fremdmieten';

  @override
  String get poFilterAwaitingReceipt => 'Warten auf Eingang';

  @override
  String get poFilterCancelled => 'Storniert';

  @override
  String get poFilterAllBills => 'Alle Rechnungen';

  @override
  String get poFilterPurchaseBills => 'Kaufrechnungen';

  @override
  String get poFilterRentalBills => 'Mietrechnungen';

  @override
  String get poFilterSettledPaid => 'Bezahlt';

  @override
  String get poFilterUnsettledDue => 'Offen';

  @override
  String get bulkPayTitle => 'Sammelzahlung — Lieferant wählen';

  @override
  String get bulkSettleTitle => 'Sammelabrechnung — Kunde wählen';

  @override
  String get bulkNoOpenVendorPayables =>
      'Keine offenen Lieferantenverbindlichkeiten für Sammelzahlung.';

  @override
  String get bulkNoOpenCustomerReceivables =>
      'Keine offenen Kundenforderungen für Sammelabrechnung.';

  @override
  String get settleRecordPaymentDiscount => 'Zahlung / Skonto erfassen';

  @override
  String get settleRecordSupplierPayment => 'Lieferantenzahlung erfassen';

  @override
  String get settleRecordRefund => 'Erstattung erfassen';

  @override
  String get settleDateLabel => 'Zahlungsdatum';

  @override
  String settleAmountLabel(Object currency) {
    return 'Zahlungsbetrag ($currency)';
  }

  @override
  String get settleModeLabel => 'Zahlungsart';

  @override
  String get settleAccountLabel => 'Konto';

  @override
  String get settleRefLabel => 'Ref- / Scheck-Nr.';

  @override
  String get settleDiscountWriteOff => 'Rabatt / Skonto';

  @override
  String get settleNotesLabel => 'Notizen';

  @override
  String get settleFullSelected => 'Vollständig';

  @override
  String get settleHalfSelected => '50%';

  @override
  String get settleRoundCash => 'Bar runden';

  @override
  String get settleWriteOffBadDebt => 'Forderungsausfall abschreiben';

  @override
  String get cndnFilterAllStatuses => 'Alle Status';

  @override
  String get cndnFilterOpenDebitOnly => 'Nur offene Lastschriften';

  @override
  String get cndnFilterOpenCreditOnly => 'Nur offene Gutschriften';

  @override
  String get cndnFilterFullyAppliedOnly => 'Vollständig verrechnet';

  @override
  String get cndnSortNewestFirst => 'Datum: Neueste zuerst';

  @override
  String get cndnSortOldestFirst => 'Datum: Älteste zuerst';

  @override
  String get cndnSortHighToLow => 'Betrag: Hoch bis Niedrig';

  @override
  String get cndnSortLowToHigh => 'Betrag: Niedrig bis Hoch';

  @override
  String get cndnSortPartyName => 'Name';

  @override
  String get cndnEmptyDebit => 'Keine Lastschriften in diesem Tab.';

  @override
  String get cndnEmptyCredit => 'Keine Gutschriften in diesem Tab.';

  @override
  String get cndnLabelVendor => 'Lieferant';

  @override
  String get cndnLabelCustomer => 'Kunde';

  @override
  String get cndnLabelDebitNoteDate => 'Lastschrift-Datum';

  @override
  String get cndnLabelCreditNoteDate => 'Gutschrift-Datum';

  @override
  String get cndnLabelDebitNoteNoAuto => 'Lastschrift-Nr. (Auto)';

  @override
  String get cndnLabelCreditNoteNoAuto => 'Gutschrift-Nr. (Auto)';

  @override
  String get cndnLabelSupplierCnRef => 'Lieferanten-Gutschrift / Ref';

  @override
  String get cndnLabelCustomerDnRef => 'Kunden-Lastschrift / Ref';

  @override
  String get cndnLabelSourceBill => 'Quell-Lieferantenrechnung *';

  @override
  String get cndnLabelSourceInvoice => 'Quellrechnung *';

  @override
  String get cndnLabelAttachDnProof => 'Lastschriftbeleg anhängen';

  @override
  String get cndnLabelAttachCustomerDnProof => 'Kundenbeleg anhängen';

  @override
  String get cndnLabelItemDesc => 'Artikel / Beschreibung';

  @override
  String get cndnLabelQty => 'Menge';

  @override
  String cndnLabelCost(Object currency) {
    return 'Kosten ($currency)';
  }

  @override
  String cndnLabelRate(Object currency) {
    return 'Satz ($currency)';
  }

  @override
  String get cndnLabelTaxRate => 'Steuer %';

  @override
  String get cndnLabelSubtotal => 'Zwischensumme:';

  @override
  String get cndnLabelTaxIncl => 'Steuer (inkl.):';

  @override
  String get cndnLabelTaxAdj => 'Steueranpassung:';

  @override
  String get cndnLabelNonTax => 'Steuerfrei:';

  @override
  String get cndnLabelClaimTotal => 'Forderungssumme:';

  @override
  String get cndnLabelDebitNoteTotal => 'Lastschrift Gesamt:';

  @override
  String get cndnLabelCreditNoteTotal => 'Gutschrift Gesamt:';

  @override
  String get cndnSaveClaim => 'Abzugsforderung speichern';

  @override
  String get cndnIssueDebitNote => 'Lastschrift ausstellen (Offen)';

  @override
  String get cndnIssueCreditNote => 'Gutschrift ausstellen (Offen)';

  @override
  String get cndnClaimSavedToast =>
      'Abzugsforderung gespeichert (Prüfung ausstehend).';

  @override
  String get cndnDebitIssuedToast =>
      'Lastschrift ausgestellt (offen). In Sammelabrechnung anwenden.';

  @override
  String get cndnCreditIssuedToast =>
      'Gutschrift ausgestellt (offen). In Sammelabrechnung anwenden.';

  @override
  String get cndnSelectSourceBillToast =>
      'Zuerst eine Lieferantenrechnung auswählen.';

  @override
  String get cndnSelectSourceInvoiceToast => 'Zuerst eine Rechnung auswählen.';

  @override
  String get cndnAddOneItemToast =>
      'Mindestens eine Zeile mit Betrag > 0 hinzufügen.';

  @override
  String get cndnApproveDnTitle => 'Anspruch genehmigen → Lastschrift';

  @override
  String get cndnApproveCnTitle => 'Anspruch genehmigen → Gutschrift';

  @override
  String get cndnRecordSupplierRefundTitle => 'Lieferanten-Erstattung erfassen';

  @override
  String get cndnRefundCreditTitle => 'Guthaben erstattem';

  @override
  String cndnClaimedLabel(Object amount) {
    return 'Gefordert: $amount (für Teilgenehmigung niedrigeren Betrag eingeben).';
  }

  @override
  String cndnApprovedAmountLabel(Object currency) {
    return 'Genehmigter Betrag ($currency) *';
  }

  @override
  String get cndnApprovalNoteLabel => 'Genehmigungsnotiz (Opt.)';

  @override
  String get docFilterAllOrders => 'Alle Aufträge';

  @override
  String get docFilterInvoicesOnly => 'Nur Rechnungen';

  @override
  String get docFilterProformasSales => 'Proformas / Verkaufsaufträge';

  @override
  String get docFilterVoidedCancelled => 'Storniert';

  @override
  String get docFilterAllInvoices => 'Alle Rechnungen';

  @override
  String get docFilterSettledPaid => 'Bezahlt';

  @override
  String get docFilterUnsettledDue => 'Offen';

  @override
  String get docFilterAllPos => 'Alle Bestellungen';

  @override
  String get docFilterPendingReceipt => 'Ausstehender Eingang';

  @override
  String get docFilterAllBills => 'Alle Rechnungen';

  @override
  String get docEmptyProformas =>
      'Keine Proforma- oder Verkaufsbelege gefunden.';

  @override
  String get docEmptyInvoices => 'Keine Endrechnungen gefunden.';

  @override
  String get docEmptyPos => 'Keine Bestellbelege gefunden.';

  @override
  String get docEmptyBills => 'Keine Lieferantenrechnungen gefunden.';

  @override
  String get expFilterTitle => 'Einträge filtern';

  @override
  String get expFilterType => 'Eintragsart';

  @override
  String get expFilterAccount => 'Konto';

  @override
  String get expFilterDateRange => 'Datumsbereich';

  @override
  String get expFilterCategory => 'Kategorie';

  @override
  String get expFilterVendor => 'Lieferant / Quelle';

  @override
  String get expFilterLogTitle => 'Eintrag erfassen';

  @override
  String get expFilterEditTitle => 'Eintrag bearbeiten';

  @override
  String get expTypeExpense => 'Ausgabe';

  @override
  String get expTypeRevenue => 'Einnahme';

  @override
  String get expTypeTransfer => 'Umbuchung';

  @override
  String expLabelAmount(Object currency) {
    return 'Betrag ($currency) *';
  }

  @override
  String get expTransferDirection => 'Umbuchungsrichtung';

  @override
  String get expCashToBank => 'Kasse → Bank';

  @override
  String get expBankToCash => 'Bank → Kasse';

  @override
  String get expTransferCaption =>
      'Bucht Geld zwischen Kasse & Bank um, ohne GuV zu beeinflussen.';

  @override
  String expSelectCategoryTitle(Object type) {
    return '$type-Kategorie auswählen / erstellen';
  }

  @override
  String get expSelectVendorTitle => 'Lieferanten / Quelle wählen';

  @override
  String get expAttachProof => 'Beleg / PDF anhängen';

  @override
  String get badDebtTitle => 'Ausfälle & Verluste';

  @override
  String get badDebtTabWrittenOff => 'Abgeschrieben';

  @override
  String get badDebtTabRecovered => 'Eingebracht';

  @override
  String get badDebtStatWrittenOff => 'Abgeschrieben';

  @override
  String get badDebtStatRecovered => 'Eingebracht';

  @override
  String get badDebtStatNetLoss => 'Nettoverlust';

  @override
  String get badDebtStatRemainingLoss => 'Verbleibender Verlust';

  @override
  String get badDebtActionRecover => 'Mittel einbringen';

  @override
  String get badDebtOriginalBill => 'Ursprüngliche Rechnung:';

  @override
  String get badDebtPaidBefore => 'Vor Abschreibung bezahlt:';

  @override
  String get badDebtTotalWrittenOff => 'Gesamt abgeschrieben:';

  @override
  String get badDebtRecoveredToDate => 'Bisher eingebracht:';

  @override
  String get badDebtDialogTitle => 'Forderungsausfall einbringen';

  @override
  String get badDebtDialogCaption =>
      'Kunde leistet Zahlung auf eine bereits abgeschriebene Rechnung.';

  @override
  String badDebtRemainingWrittenOff(Object amount) {
    return 'Verbleibend abgeschrieben: $amount';
  }

  @override
  String badDebtAmountLabel(Object currency) {
    return 'Eingebrachter Betrag ($currency)';
  }

  @override
  String get badDebtAttachProof => 'Zahlungsbeleg anhängen';

  @override
  String get badDebtSuccessToast => 'Forderung erfolgreich wieder eingebracht.';

  @override
  String get badDebtReverseTitle => 'Rücknahme der Einbringung';

  @override
  String badDebtReverseMsg(Object amount) {
    return 'Möchten Sie diese Rückholung ($amount) rückgängig machen?';
  }

  @override
  String get badDebtReverseButton => 'Rückgängig machen';

  @override
  String get pdfSelectPaperFormat => 'Papierformat wählen';

  @override
  String get pdfA4Sheet => 'A4-Blatt';

  @override
  String get pdfFullPage => 'Ganze Seite';

  @override
  String get pdf57mmThermal => '57mm Thermodruck';

  @override
  String get pdfPocketReceipt => 'Bon-Druck';

  @override
  String get phoneNoNumbersSaved => 'Keine Telefonnummern gespeichert.';

  @override
  String get phonePrimary => 'Hauptnummer';

  @override
  String get phoneAlternate => 'Zweitnummer';

  @override
  String get formRequired => 'Erforderlich';

  @override
  String copyCopiedToast(Object label, Object value) {
    return '$label kopiert: $value';
  }

  @override
  String copyCopiedClipboardToast(Object value) {
    return 'In Zwischenablage kopiert: $value';
  }

  @override
  String get optAll => 'Alle';

  @override
  String get optAllActive => 'Alle aktiven';

  @override
  String get optRentalsOnly => 'Nur Mieten';

  @override
  String get optPendingDelivery => 'Lieferung ausstehend';

  @override
  String get optDirectSalesOnly => 'Nur Direktverkäufe';

  @override
  String get optSettledClosed => 'Beglichen / Abgeschlossen';

  @override
  String get optOutstandingOpen => 'Offen / Ausstehend';

  @override
  String get optCancelled => 'Storniert';

  @override
  String get optAmountDue => 'Fälliger Betrag';

  @override
  String get optRefundDue => 'Erstattung fällig';

  @override
  String get optPayment => 'Zahlung';

  @override
  String get optRefund => 'Erstattung';

  @override
  String get optRental => 'Miete';

  @override
  String get optSale => 'Verkauf';

  @override
  String get optDateNewest => 'Datum (neueste)';

  @override
  String get optDateOldest => 'Datum (älteste)';

  @override
  String get optHighestBalance => 'Höchster Saldo';

  @override
  String get searchTooltipClear => 'Löschen';

  @override
  String get searchTooltipFilter => 'Filtern';

  @override
  String get searchTooltipSort => 'Sortieren nach';

  @override
  String get dlgReturnToSupplier => 'An Lieferant zurückgeben';

  @override
  String get dlgSupplierFallback => 'Lieferant';

  @override
  String get dlgHireRefNo => 'Miet-Ref.-Nr.';

  @override
  String get dlgSupplierBillNo => 'Lieferantenbeleg-Nr.';

  @override
  String dlgReturnDateLabel(Object date) {
    return 'Rückgabedatum: $date';
  }

  @override
  String dlgPenaltyFeeLabel(Object currency) {
    return 'Strafgebühr ($currency)';
  }

  @override
  String dlgDiscountLabel(Object currency) {
    return 'Rabatt ($currency)';
  }

  @override
  String get dlgTaxInclLabel => 'Steuer (inkl.):';

  @override
  String get dlgTaxExclLabel => 'Steuer (exkl.):';

  @override
  String get dlgFinalTotalLabel => 'ENDBETRAG:';

  @override
  String get dlgAdvancePaidLabel => 'Vorschuss/Bezahlt:';

  @override
  String get dlgRefundDueLabel => 'Erstattung fällig:';

  @override
  String get dlgBalanceDueLabel => 'Offener Betrag:';

  @override
  String get dlgConfirmSupplierReturn => 'Rückgabe bestätigen';

  @override
  String get dlgPenaltyDiscountInvalidToast =>
      'Strafgebühr und Rabatt müssen gültige nicht-negative Zahlen sein.';

  @override
  String get dlgSupplierRentalReturnedToast =>
      'Fremdmiete zurückgegeben & Rechnung abgeschlossen!';

  @override
  String dlgReturnFailedToast(Object error) {
    return 'Rückgabe fehlgeschlagen: $error';
  }

  @override
  String get dlgEquipmentReceipt => 'Geräteeingang';

  @override
  String get dlgFullReceipt => 'Vollständiger Eingang';

  @override
  String get dlgPartialReceipt => 'Teileingang';

  @override
  String get dlgPoNumberLabel => 'Bestellnummer';

  @override
  String dlgReceivedDateLabel(Object date) {
    return 'Eingangsdatum: $date';
  }

  @override
  String get dlgConfirmFullReceipt => 'Volleingang bestätigen';

  @override
  String get dlgConfirmPartialReceipt => 'Teileingang bestätigen';

  @override
  String get dlgQtyDeductNonNegToast =>
      'Mengen und Abzug dürfen nicht negativ sein.';

  @override
  String dlgCannotAcceptRejectOverToast(Object item, Object rem) {
    return 'Annahme + Ablehnung darf > $rem für $item nicht überschreiten';
  }

  @override
  String get dlgMustAcceptOrRejectDeductToast =>
      'Mindestens 1 Artikel annehmen oder ablehnen für Abzug.';

  @override
  String get dlgEnterAtLeastOneQtyToast =>
      'Mindestens 1 angenommene oder abgelehnte Menge eingeben.';

  @override
  String get dlgReceiptRecordedToast =>
      'Geräteeingang erfasst! Bestand aktualisiert.';

  @override
  String dlgReceiptFailedToast(Object error) {
    return 'Eingang fehlgeschlagen: $error';
  }

  @override
  String get dlgCannotEditCancelledOrder =>
      'Stornierter Auftrag kann nicht bearbeitet werden.';

  @override
  String get dlgCannotEditIssuedInvoice =>
      'Bearbeitung nicht möglich: Schlussrechnung bereits erstellt. Aktivieren Sie \'Rechnungsbearbeitung\' in den Einstellungen.';

  @override
  String dlgCannotEditCancelledPo(Object type) {
    return 'Stornierte(r) $type kann nicht bearbeitet werden.';
  }

  @override
  String dlgCannotEditFinalizedBill(Object reason) {
    return 'Bearbeitung nicht möglich: $reason. Aktivieren Sie \'Rechnungsbearbeitung\' in den Einstellungen.';
  }

  @override
  String dlgSaveFailedToast(Object error) {
    return 'Speichern fehlgeschlagen: $error';
  }

  @override
  String dlgEditingSharedDetails(Object count) {
    return 'Gemeinsame Details für $count Einträge bearbeiten.';
  }

  @override
  String get payRecordSupplierRefund => 'Lieferanten-Erstattung erfassen';

  @override
  String get payRecordSupplierPayment => 'Lieferantenzahlung erfassen';

  @override
  String get payRecordRefund => 'Erstattung erfassen';

  @override
  String get payRecordPayment => 'Zahlung erfassen';

  @override
  String get payTotalExceedsBalance => 'Gesamtbetrag übersteigt Saldo.';

  @override
  String get payEnterValidAmountOrDisc =>
      'Gültigen Betrag oder Rabatt eingeben.';

  @override
  String get payCancelBtn => 'Abbrechen';

  @override
  String get paySaveBtn => 'Speichern';

  @override
  String get payTickAtLeastOneDoc =>
      'Mindestens ein Dokument zum Ausgleich auswählen.';

  @override
  String payInvalidAmountForDoc(Object doc) {
    return 'Ungültiger Betrag für $doc.';
  }

  @override
  String get payEnterAmountOrCredit =>
      'Zahlungsbetrag > 0 eingeben oder offene Gutschrift wählen.';

  @override
  String get payExcessRefundDue => 'Überzahlung (Erstattung):';

  @override
  String attSavedVerifiedToast(Object count) {
    return 'Gespeichert & SHA-256 geprüft: $count Datei(en).';
  }

  @override
  String attErrorToast(Object error) {
    return 'Anhangfehler: $error';
  }

  @override
  String attVerifySummaryToast(
      Object corrupted, Object missing, Object recovered, Object verified) {
    return 'Geprüft: $verified | Fehlend: $missing | Beschädigt: $corrupted | Wiederherg.: $recovered';
  }

  @override
  String get attDeleteTitle => 'Anhang löschen';

  @override
  String attDeleteConfirm(Object name) {
    return '\'$name\' dauerhaft aus diesem Datensatz löschen?';
  }

  @override
  String get attDeleteBtn => 'Löschen';

  @override
  String attRemovedToast(Object name) {
    return '\'$name\' entfernt.';
  }

  @override
  String attDeleteFailedToast(Object error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String attCannotOpenToast(Object status) {
    return 'Öffnen nicht möglich: Integrität $status';
  }

  @override
  String attScopedSubtitle(Object count) {
    return '$count Datei(en)  |  SHA-256 geprüft';
  }

  @override
  String get attVerifyRecoverTooltip => 'Prüfen & wiederherstellen';

  @override
  String get attAddBtn => 'Hinzufügen';

  @override
  String get attShareTooltip => 'Teilen';

  @override
  String get retDeliverSalesOrder => 'Verkaufsauftrag liefern';

  @override
  String get retEquipmentReturn => 'Geräterückgabe';

  @override
  String get retFullDelivery => 'Volllieferung';

  @override
  String get retFullReturn => 'Vollrückgabe';

  @override
  String get retPartialDelivery => 'Teillieferung';

  @override
  String get retPartialReturn => 'Teilrückgabe';

  @override
  String get retInvoiceAutoLabel => 'Rechnung # (Auto)';

  @override
  String get retCustPoRefLabel => 'Kunden-Ref.';

  @override
  String retDeliveryDateLabel(Object date) {
    return 'Lieferdatum: $date';
  }

  @override
  String get retPartialDeliveryOk => 'Teillieferung erfolgreich erfasst.';

  @override
  String get retPartialReturnOk => 'Teilrückgabe erfolgreich erfasst.';

  @override
  String retActionFailed(Object action, Object error) {
    return '$action fehlgeschlagen: $error';
  }

  @override
  String get updPlayTitle => 'Updates über Google Play';

  @override
  String get updPlayBody =>
      'Dieser Google Play-Build enthält keinen integrierten Updater. Bitte öffnen Sie Google Play, um Rental ERP zu aktualisieren.';

  @override
  String get updFdroidTitle => 'Updates über F-Droid';

  @override
  String get updFdroidBody =>
      'Dieser F-Droid-Build enthält keinen integrierten Updater. Bitte öffnen Sie F-Droid, um Rental ERP zu aktualisieren.';

  @override
  String get updFdroidSubtitle =>
      'Bitte Rental ERP über die F-Droid-App aktualisieren';

  @override
  String updAvailableTitle(Object version) {
    return 'Update verfügbar: v$version';
  }

  @override
  String get updLaterBtn => 'Später';

  @override
  String get payWriteOffBadDebt => 'Forderung abschreiben';

  @override
  String get payCustomerDefaulted => 'Kunde in Zahlungsverzug.';

  @override
  String get paySyncLumpSum => 'Summe abgleichen';

  @override
  String get pickerNoResults => 'Keine Ergebnisse gefunden.';

  @override
  String get modeDirectSaleTitle => 'Direktverkauf';

  @override
  String get modeDirectSaleSubtitle =>
      'Artikel verkaufen (reserviert Bestand bis Lieferung)';

  @override
  String get modeHireInTitle => 'Von Lieferant mieten';

  @override
  String get modeHireInSubtitle =>
      'Geräte vorübergehend anmieten (mit Rückgabe)';

  @override
  String get ledgerViewPickerTitle => 'Kontoansicht wählen';

  @override
  String get ledgerViewHistoryTitle => 'Zahlungshistorie';

  @override
  String get ledgerViewHistorySubtitle =>
      'Zahlungsbelege und Protokolle anzeigen';

  @override
  String get ledgerViewOutstandingTitle => 'Offene Posten';

  @override
  String get ledgerViewOutstandingSubtitle =>
      'Unbezahlte Salden und Belastungen prüfen';

  @override
  String get riskProceedAnyway => 'Trotzdem fortfahren';

  @override
  String get expNoRecordsFound => 'Keine Einträge gefunden.';

  @override
  String get expClearFilters => 'Filter zurücksetzen';

  @override
  String get cndnAddAnotherItem => 'Weiteren Artikel hinzufügen';

  @override
  String get cndnItemDetailsUnavailable => 'Artikeldetails nicht verfügbar.';

  @override
  String biDefaultTaxRateLabel(Object taxType) {
    return 'Standard-$taxType %';
  }

  @override
  String get biDefaultTaxRateHelper => 'Falls Artikel-Steuersatz leer ist';

  @override
  String get invTaxPercentHelper =>
      '0 für steuerfrei • Leer lassen für Unternehmens-Steuersatz';

  @override
  String get modeCustomerOrderTitle => 'Neuer Kundenauftrag';

  @override
  String get modeSupplierOrderTitle => 'Neue Lieferantenbestellung';

  @override
  String get modeArSubtitle => 'Forderungen (A/R)';

  @override
  String get modeApSubtitle => 'Verbindlichkeiten (A/P)';

  @override
  String get modeRentalOrderTitle => 'Mietauftrag';

  @override
  String get modeRentalOrderSubtitle =>
      'Artikel vermieten (täglich/monatlich, mit Rückgabe)';

  @override
  String get modePurchaseOrderTitle => 'Bestellung (Kauf)';

  @override
  String get modePurchaseOrderSubtitle =>
      'Bestand dauerhaft kaufen (erhöht Lager)';

  @override
  String get tabTrialBalance => 'Summen- & Saldenliste';

  @override
  String get tabBalanceSheet => 'Bilanz';

  @override
  String get expRevTitle => 'Ausgaben & Einnahmen';
}
