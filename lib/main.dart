//---------------------------------------------------------------------
// Rental Manager
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

// =================================================
// I. CORE ARCHITECTURE
// =================================================

// ========Imports========
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'demo_business_seeder.dart';
import 'database/database_helper.dart';
import 'l10n/app_localizations.dart';

export 'database/app_database.dart';
export 'database/database_helper.dart';
export 'services/backup_service.dart';
export 'services/pdf_service.dart';

// ========Rental Manager App========
const String kAppVersion = '3.2.0';
const String kBuildFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'github');
bool get kIsFdroidBuild => kBuildFlavor.toLowerCase() == 'fdroid';
bool get kIsPlayBuild => kBuildFlavor.toLowerCase() == 'play';
bool get kUsesStoreUpdates => kIsFdroidBuild || kIsPlayBuild;
const TextStyle kTabularStyle = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) => Material(
    color: const Color(0xFF161B24),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2430),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.45)),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, color: Color(0xFFF59E0B), size: 32),
              SizedBox(height: 8),
              Text('Something went wrong rendering this view.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
  runApp(const RentalManagerApp());
  unawaited(_initializeServicesInBackground());
}

Future<void> _initializeServicesInBackground() async {
  try {
    await DatabaseHelper.getBusinessInfo();
    await NotificationService.initialize();
  } catch (_) {
    // Keep app startup resilient even if a platform service init fails.
  }
}

// ========App Provider========
class AppProvider extends InheritedNotifier<AppSettingsNotifier> {
  const AppProvider({
    super.key,
    required AppSettingsNotifier super.notifier,
    required super.child,
  });

  static AppSettingsNotifier of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppProvider>();
    if (provider == null) throw Exception('AppProvider not found in context tree');
    return provider.notifier!;
  }
}

// ========Theme Mode Notifier========
class ThemeModeNotifier extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.dark;
  ThemeMode get mode => _mode;
  SharedPreferences? _prefs;
  bool _dirtyBeforeLoad = false;
  Future<void> _saveQueue = Future.value();

  ThemeModeNotifier() { _load(); }

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> _load() async {
    try {
      final prefs = await _getPrefs();
      if (_dirtyBeforeLoad) return;
      final saved = prefs.getString('themeMode') ?? 'dark';
      _mode = saved == 'light' ? ThemeMode.light : saved == 'dark' ? ThemeMode.dark : ThemeMode.system;
      notifyListeners();
    } catch (e) {
      debugPrint('ThemeModeNotifier._load failed: $e');
    }
  }

  Future<void> setMode(ThemeMode m) async {
    _dirtyBeforeLoad = true;
    _mode = m;
    notifyListeners();
    final val = m == ThemeMode.light ? 'light' : m == ThemeMode.dark ? 'dark' : 'system';
    _saveQueue = _saveQueue.then((_) async {
      try {
        final prefs = await _getPrefs();
        await prefs.setString('themeMode', val);
      } catch (e) {
        debugPrint('ThemeModeNotifier.setMode failed: $e');
      }
    });
    return _saveQueue;
  }
}

// ========App Settings Notifier========
class AppSettingsNotifier extends ChangeNotifier {
  String _currencySymbol     = '\u20B9';
  String _activeCountryCode  = 'IN';
  String _numberFormat       = 'auto';
  int    _overdueDays        = 30;
  double _paymentTolerance   = 10.0;
  String _cardDensity        = 'compact';
  String _fontSize           = 'medium';
  String _fontFamily         = 'IBMPlexSansCondensed';
  bool   _showLogoOnThermal  = false;
  String _dateFormat         = 'dd/MMM/yyyy';
  String _timeFormat         = '12h';
  String _localeCode         = 'system';
  bool   _showTopCustomersByRevenue = false;
  bool   _showPaymentHistoryTime = true;
  bool   _showProformaSignatures = true;
  bool   _showInvoiceSignatures  = false;
  bool   _notifyOverdue      = true;
  bool   _notifyPendingPayments = true;
  bool   _notifySummary      = false;
  bool   _allowFinalInvoiceEditing = true;
  bool   _expandOrderCardBreakdown = true;
  String _customerPrefix     = 'C';
  int    _customerSequence   = 1;
  String _supplierPrefix     = 'S';
  int    _supplierSequence   = 1;
  List<String> _quickActions = ['New Rental', 'Ledgers', 'Biz Info', 'Proforma', 'Invoice', 'Parties'];

  SharedPreferences? _prefs;
  final Set<String> _dirtyKeys = {};
  Future<void> _saveQueue = Future.value();

  String get currencySymbol      => _currencySymbol;
  String get activeCountryCode   => _activeCountryCode;
  String get numberFormat        => _numberFormat;
  int    get overdueDays         => _overdueDays;
  double get paymentTolerance    => _paymentTolerance;
  String get cardDensity         => _cardDensity;
  bool   get isCompact           => _cardDensity == 'compact';
  String get fontSize            => _fontSize;
  String get fontFamily          => _fontFamily;
  bool   get showLogoOnThermal   => _showLogoOnThermal;
  String get dateFormat          => _dateFormat;
  String get timeFormat          => _timeFormat;
  String get localeCode          => _localeCode;
  bool   get showTopCustomersByRevenue => _showTopCustomersByRevenue;
  bool   get showPaymentHistoryTime => _showPaymentHistoryTime;
  bool   get showProformaSignatures => _showProformaSignatures;
  bool   get showInvoiceSignatures  => _showInvoiceSignatures;
  bool   get notifyOverdue       => _notifyOverdue;
  bool   get notifyPendingPayments => _notifyPendingPayments;
  bool   get notifySummary       => _notifySummary;
  bool   get allowFinalInvoiceEditing => _allowFinalInvoiceEditing;
  bool   get expandOrderCardBreakdown => _expandOrderCardBreakdown;
  String get customerPrefix      => _customerPrefix;
  int    get customerSequence    => _customerSequence;
  String get supplierPrefix      => _supplierPrefix;
  int    get supplierSequence    => _supplierSequence;
  List<String> get quickActions  => _quickActions;

  double get textScale {
    if (_fontSize == 'small') return 1.035;
    if (_fontSize == 'large') return 1.3225;
    return 1.15;
  }

  EdgeInsets get cardPadding => EdgeInsets.all(isCompact ? 10.0 : 14.0);
  EdgeInsets get pagePadding => EdgeInsets.all(isCompact ? 10.0 : 16.0);
  double get gapSm => isCompact ? 6.0 : 10.0;
  double get gapMd => isCompact ? 10.0 : 16.0;

  AppSettingsNotifier() {
    _load();
  }

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> _load() async {
    try {
      final p = await _getPrefs();
      if (!_dirtyKeys.contains('currencySymbol'))            _currencySymbol            = p.getString('currencySymbol')            ?? '\u20B9';
      if (!_dirtyKeys.contains('activeCountryCode'))         _activeCountryCode         = p.getString('activeCountryCode')         ?? 'IN';
      if (!_dirtyKeys.contains('numberFormat'))              _numberFormat              = p.getString('numberFormat')              ?? 'auto';
      if (!_dirtyKeys.contains('overdueDays'))               _overdueDays               = p.getInt('overdueDays')                  ?? 30;
      if (!_dirtyKeys.contains('paymentTolerance'))          _paymentTolerance          = p.getDouble('paymentTolerance')          ?? 10.0;
      if (!_dirtyKeys.contains('cardDensity'))               _cardDensity               = p.getString('cardDensity')               ?? 'compact';
      if (!_dirtyKeys.contains('fontSize'))                  _fontSize                  = p.getString('fontSize')                  ?? 'medium';
      if (!_dirtyKeys.contains('fontFamily')) {
        final savedFont = p.getString('fontFamily') ?? 'IBMPlexSansCondensed';
        _fontFamily = (savedFont == 'Roboto' || savedFont == 'IBMPlexSansCondensed')
            ? savedFont
            : 'IBMPlexSansCondensed';
      }
      if (!_dirtyKeys.contains('showLogoOnThermal'))         _showLogoOnThermal         = p.getBool('showLogoOnThermal')           ?? false;
      if (!_dirtyKeys.contains('dateFormat'))                _dateFormat                = p.getString('dateFormat')                ?? 'dd/MMM/yyyy';
      if (!_dirtyKeys.contains('timeFormat'))                _timeFormat                = p.getString('timeFormat')                ?? '12h';
      if (!_dirtyKeys.contains('localeCode')) {
        final savedLocale = p.getString('localeCode') ?? 'system';
        _localeCode = _supportedLocaleCodes.contains(savedLocale) ? savedLocale : 'system';
      }
      if (!_dirtyKeys.contains('showTopCustomersByRevenue')) _showTopCustomersByRevenue = p.getBool('showTopCustomersByRevenue')   ?? false;
      if (!_dirtyKeys.contains('showPaymentHistoryTime'))    _showPaymentHistoryTime    = p.getBool('showPaymentHistoryTime')      ?? true;
      if (!_dirtyKeys.contains('showProformaSignatures'))    _showProformaSignatures    = p.getBool('showProformaSignatures')      ?? p.getBool('showPdfSignatures') ?? true;
      if (!_dirtyKeys.contains('showInvoiceSignatures'))     _showInvoiceSignatures     = p.getBool('showInvoiceSignatures')       ?? p.getBool('showPdfSignatures') ?? false;
      if (!_dirtyKeys.contains('notifyOverdue'))             _notifyOverdue             = p.getBool('notifyOverdue')               ?? true;
      if (!_dirtyKeys.contains('notifyPendingPayments'))     _notifyPendingPayments     = p.getBool('notifyPendingPayments')       ?? true;
      if (!_dirtyKeys.contains('notifySummary'))             _notifySummary             = p.getBool('notifySummary')               ?? false;
      if (!_dirtyKeys.contains('allowFinalInvoiceEditing'))  _allowFinalInvoiceEditing  = p.getBool('allowFinalInvoiceEditing')    ?? true;
      if (!_dirtyKeys.contains('expandOrderCardBreakdown'))  _expandOrderCardBreakdown  = p.getBool('expandOrderCardBreakdown')    ?? true;
      if (!_dirtyKeys.contains('customerPrefix'))            _customerPrefix            = p.getString('customerPrefix')            ?? 'C';
      if (!_dirtyKeys.contains('customerSequence'))          _customerSequence          = p.getInt('customerSequence')             ?? 1;
      if (!_dirtyKeys.contains('supplierPrefix'))            _supplierPrefix            = p.getString('supplierPrefix')            ?? 'S';
      if (!_dirtyKeys.contains('supplierSequence'))          _supplierSequence          = p.getInt('supplierSequence')             ?? 1;
      if (!_dirtyKeys.contains('quickActions')) {
        final rawQuickActions = p.getStringList('quickActions') ?? ['New Rental', 'Ledgers', 'Biz Info', 'Proforma', 'Invoice', 'Parties'];
        _quickActions = rawQuickActions.map((k) => k == 'New Order' ? 'New Rental' : k).toList();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('AppSettingsNotifier._load failed: $e');
    }
  }

  Future<void> _save() {
    _saveQueue = _saveQueue.then((_) async {
      try {
        final p = await _getPrefs();
        await p.setString('currencySymbol',      _currencySymbol);
        await p.setString('activeCountryCode',   _activeCountryCode);
        await p.setString('numberFormat',        _numberFormat);
        await p.setInt('overdueDays',            _overdueDays);
        await p.setDouble('paymentTolerance',    _paymentTolerance);
        await p.setString('cardDensity',         _cardDensity);
        await p.setString('fontSize',            _fontSize);
        await p.setString('fontFamily',          _fontFamily);
        await p.setBool('showLogoOnThermal',     _showLogoOnThermal);
        await p.setString('dateFormat',          _dateFormat);
        await p.setString('timeFormat',          _timeFormat);
        await p.setString('localeCode',          _localeCode);
        await p.setBool('showTopCustomersByRevenue', _showTopCustomersByRevenue);
        await p.setBool('showPaymentHistoryTime', _showPaymentHistoryTime);
        await p.setBool('showProformaSignatures', _showProformaSignatures);
        await p.setBool('showInvoiceSignatures',  _showInvoiceSignatures);
        await p.setBool('notifyOverdue',         _notifyOverdue);
        await p.setBool('notifyPendingPayments', _notifyPendingPayments);
        await p.setBool('notifySummary',         _notifySummary);
        await p.setBool('allowFinalInvoiceEditing', _allowFinalInvoiceEditing);
        await p.setBool('expandOrderCardBreakdown', _expandOrderCardBreakdown);
        await p.setString('customerPrefix',      _customerPrefix);
        await p.setInt('customerSequence',       _customerSequence);
        await p.setString('supplierPrefix',      _supplierPrefix);
        await p.setInt('supplierSequence',       _supplierSequence);
        await p.setStringList('quickActions',    _quickActions);
      } catch (e) {
        debugPrint('AppSettingsNotifier._save failed: $e');
      }
    });
    return _saveQueue;
  }

  Future<void> _updateField(String key, VoidCallback assign) async {
    _dirtyKeys.add(key);
    assign();
    notifyListeners();
    await _save();
  }

  Future<void> syncBusinessContext({required String currencySymbol, required String countryCode}) async {
    final normCurrency = currencySymbol.trim().isEmpty ? '\u20B9' : currencySymbol.trim();
    final normCountry = kRegions.containsKey(countryCode) ? countryCode : 'IN';
    if (_currencySymbol == normCurrency && _activeCountryCode == normCountry) return;
    _dirtyKeys..add('currencySymbol')..add('activeCountryCode');
    _currencySymbol = normCurrency;
    _activeCountryCode = normCountry;
    notifyListeners();
    await _save();
  }

  Future<void> setCurrencySymbol(String v)      => _updateField('currencySymbol', () => _currencySymbol = v);
  Future<void> setNumberFormat(String v)        => _updateField('numberFormat', () => _numberFormat = v);
  Future<void> setOverdueDays(int v)            => _updateField('overdueDays', () => _overdueDays = v.clamp(1, 999));
  Future<void> setPaymentTolerance(double v)    => _updateField('paymentTolerance', () => _paymentTolerance = v.clamp(0.0, 100000.0));
  Future<void> setCardDensity(String v)         => _updateField('cardDensity', () => _cardDensity = v);
  Future<void> setFontSize(String v)            => _updateField('fontSize', () => _fontSize = v);
  Future<void> setFontFamily(String v)          => _updateField('fontFamily', () {
    _fontFamily = (v == 'Roboto') ? 'Roboto' : 'IBMPlexSansCondensed';
    DatabaseHelper.invalidateFontCache();
  });
  Future<void> setShowLogoOnThermal(bool v)     => _updateField('showLogoOnThermal', () => _showLogoOnThermal = v);
  static const Set<String> _supportedLocaleCodes = {'system', 'en', 'es', 'fr', 'pt', 'de', 'id'};

  Future<void> setDateFormat(String v)          => _updateField('dateFormat', () => _dateFormat = v);
  Future<void> setTimeFormat(String v)          => _updateField('timeFormat', () => _timeFormat = v);
  Future<void> setLocaleCode(String v)          => _updateField('localeCode', () {
    _localeCode = _supportedLocaleCodes.contains(v) ? v : 'system';
  });
  Future<void> setShowTopCustomersByRevenue(bool v) => _updateField('showTopCustomersByRevenue', () => _showTopCustomersByRevenue = v);
  Future<void> setShowPaymentHistoryTime(bool v) => _updateField('showPaymentHistoryTime', () => _showPaymentHistoryTime = v);
  Future<void> setShowProformaSignatures(bool v) => _updateField('showProformaSignatures', () => _showProformaSignatures = v);
  Future<void> setShowInvoiceSignatures(bool v)  => _updateField('showInvoiceSignatures', () => _showInvoiceSignatures = v);
  Future<void> setNotifyOverdue(bool v)         => _updateField('notifyOverdue', () => _notifyOverdue = v);
  Future<void> setNotifyPendingPayments(bool v) => _updateField('notifyPendingPayments', () => _notifyPendingPayments = v);
  Future<void> setNotifySummary(bool v)         => _updateField('notifySummary', () => _notifySummary = v);
  Future<void> setAllowFinalInvoiceEditing(bool v) => _updateField('allowFinalInvoiceEditing', () => _allowFinalInvoiceEditing = v);
  Future<void> setExpandOrderCardBreakdown(bool v) => _updateField('expandOrderCardBreakdown', () => _expandOrderCardBreakdown = v);
  Future<void> setCustomerPrefix(String v)      => _updateField('customerPrefix', () => _customerPrefix = v);
  Future<void> setCustomerSequence(int v)       => _updateField('customerSequence', () => _customerSequence = v);
  Future<void> setSupplierPrefix(String v)      => _updateField('supplierPrefix', () => _supplierPrefix = v);
  Future<void> setSupplierSequence(int v)       => _updateField('supplierSequence', () => _supplierSequence = v);
  Future<void> setQuickActions(List<String> actions) => _updateField('quickActions', () => _quickActions = actions);
}

// =============================
// Globals
// =============================

final themeModeNotifier  = ThemeModeNotifier();
final appSettingsNotifier = AppSettingsNotifier();

String get curr => appSettingsNotifier.currencySymbol;
String get appLocaleTag {
  switch (appSettingsNotifier.numberFormat) {
    case 'en_IN': return 'en_IN';
    case 'en_US': return 'en_US';
    case 'de_DE': return 'de_DE';
    case 'auto':
    default:
      return appSettingsNotifier.activeCountryCode == 'IN' ? 'en_IN' : 'en_US';
  }
}
Locale get appLocale => appLocaleTag == 'en_IN' ? const Locale('en', 'IN') : const Locale('en', 'US');

final Map<String, NumberFormat> _moneyFormatCache = <String, NumberFormat>{};
final RegExp _isoCodeRegExp = RegExp(r'[A-Za-z]{2,}');
final DateFormat _dfDdMmYyyy = DateFormat('dd/MM/yyyy');
final DateFormat _dfMmDdYyyy = DateFormat('MM/dd/yyyy');
final DateFormat _dfYyyyMmDd = DateFormat('yyyy-MM-dd');
final DateFormat _dfDdMmmYyyy = DateFormat('dd/MMM/yyyy');
final DateFormat _tf24h = DateFormat('HH:mm');
final DateFormat _tf12h = DateFormat('h:mm a');

String formatMoney(num value, {int decimals = 2, bool withSymbol = true, bool absolute = false}) {
  final double raw = (absolute ? value.abs() : value).toDouble();
  final double roundingThreshold = 0.5 / pow(10, decimals);
  final double normalized = raw.abs() < roundingThreshold ? 0.0 : raw;
  final bool isNegative = normalized < 0;
  final String cacheKey = '$appLocaleTag|$decimals';
  final NumberFormat nf = _moneyFormatCache.putIfAbsent(
    cacheKey,
    () => NumberFormat.currency(
      locale: appLocaleTag,
      symbol: '',
      decimalDigits: decimals,
    ),
  );
  final String numText = nf.format(normalized.abs()).trim();
  if (!withSymbol) return '${isNegative ? '-' : ''}$numText';
  final String sym = curr.trim();
  final bool isIsoCode = sym.isNotEmpty && _isoCodeRegExp.hasMatch(sym);
  final String prefix = isIsoCode ? '$sym ' : sym;
  return '${isNegative ? '-' : ''}$prefix$numText';
}

String formatDateByPreference(DateTime dt) {
  switch (appSettingsNotifier.dateFormat) {
    case 'dd/MM/yyyy':
      return _dfDdMmYyyy.format(dt);
    case 'MM/dd/yyyy':
      return _dfMmDdYyyy.format(dt);
    case 'yyyy-MM-dd':
      return _dfYyyyMmDd.format(dt);
    case 'dd/MMM/yyyy':
    default:
      return _dfDdMmmYyyy.format(dt);
  }
}

String formatTimeByPreference(DateTime dt) {
  return appSettingsNotifier.timeFormat == '24h'
      ? _tf24h.format(dt)
      : _tf12h.format(dt);
}

// =============================
// Constants & Regional Metadata
// =============================
List<String> availablePaymentMethods([String? current]) {
  final list = appSettingsNotifier.activeCountryCode == 'IN'
      ? <String>['Cash', 'UPI', 'Bank', 'Card/Online']
      : <String>['Cash', 'Bank', 'Card/Online'];
  if (current != null && current.isNotEmpty && !list.contains(current)) {
    return [...list, current];
  }
  return list;
}

const List<String> kRegionCodes = ['IN', 'US', 'GB', 'EU', 'AE', 'AU', 'CA', 'JP', 'CN', 'OTHER'];

const Map<String, Map<String, dynamic>> kRegions = {
  'IN': {
    'name': 'India',
    'currencySymbol': '\u20B9',
    'currencyCode': 'INR',
    'taxProfile': 'India (GST)',
    'fyStartMonth': 4,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'IFSC Code',
    'bankExtraLabel': 'Branch / SWIFT (Optional)',
    'supportsUpi': true,
  },
  'US': {
    'name': 'United States',
    'currencySymbol': '\$',
    'currencyCode': 'USD',
    'taxProfile': 'USA (Sales Tax)',
    'fyStartMonth': 1,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'Routing No. (ABA)',
    'bankExtraLabel': 'Account Type / SWIFT (Optional)',
    'supportsUpi': false,
  },
  'GB': {
    'name': 'United Kingdom',
    'currencySymbol': '\u00A3',
    'currencyCode': 'GBP',
    'taxProfile': 'UK (VAT)',
    'fyStartMonth': 4,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'Sort Code',
    'bankExtraLabel': 'IBAN / BIC (Optional)',
    'supportsUpi': false,
  },
  'EU': {
    'name': 'European Union',
    'currencySymbol': '\u20AC',
    'currencyCode': 'EUR',
    'taxProfile': 'Germany (VAT)',
    'fyStartMonth': 1,
    'bankAccountLabel': 'IBAN / Account Number',
    'bankCodeLabel': 'BIC / SWIFT Code',
    'bankExtraLabel': 'Branch / Bank Address (Optional)',
    'supportsUpi': false,
  },
  'AE': {
    'name': 'UAE',
    'currencySymbol': 'AED',
    'currencyCode': 'AED',
    'taxProfile': 'UAE (VAT)',
    'fyStartMonth': 1,
    'bankAccountLabel': 'IBAN / Account Number',
    'bankCodeLabel': 'Routing / SWIFT Code',
    'bankExtraLabel': 'Branch (Optional)',
    'supportsUpi': false,
  },
  'AU': {
    'name': 'Australia',
    'currencySymbol': 'A\$',
    'currencyCode': 'AUD',
    'taxProfile': 'Australia (GST)',
    'fyStartMonth': 7,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'BSB Code',
    'bankExtraLabel': 'SWIFT (Optional)',
    'supportsUpi': false,
  },
  'CA': {
    'name': 'Canada',
    'currencySymbol': 'C\$',
    'currencyCode': 'CAD',
    'taxProfile': 'Canada (GST)',
    'fyStartMonth': 1,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'Transit & Institution No.',
    'bankExtraLabel': 'SWIFT / Branch (Optional)',
    'supportsUpi': false,
  },
  'JP': {
    'name': 'Japan',
    'currencySymbol': '\u00A5',
    'currencyCode': 'JPY',
    'taxProfile': 'Japan (Consumption Tax)',
    'fyStartMonth': 4,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'Branch Code',
    'bankExtraLabel': 'Account Type / SWIFT (Optional)',
    'supportsUpi': false,
  },
  'CN': {
    'name': 'China',
    'currencySymbol': '\u00A5',
    'currencyCode': 'CNY',
    'taxProfile': 'China (VAT)',
    'fyStartMonth': 1,
    'bankAccountLabel': 'Account Number',
    'bankCodeLabel': 'Bank / CNAPS Code',
    'bankExtraLabel': 'SWIFT / Branch (Optional)',
    'supportsUpi': false,
  },
  'OTHER': {
    'name': 'Other / International',
    'currencySymbol': '\$',
    'currencyCode': 'USD',
    'taxProfile': 'Custom',
    'fyStartMonth': 1,
    'bankAccountLabel': 'Account No. / IBAN',
    'bankCodeLabel': 'Routing / SWIFT / Bank Code',
    'bankExtraLabel': 'Branch / Additional Info (Optional)',
    'supportsUpi': false,
  },
};

Map<String, dynamic> regionMeta(String? code) => kRegions[code] ?? kRegions['IN']!;

// ========Font Manager========
class AppFontManager {
  static String resolvedUiFontFamily(String family) {
    return family == 'Roboto' ? 'Roboto' : 'IBMPlexSansCondensed';
  }
}

// ========Update Checker (GitHub & GitLab)========
class _DigestSink implements Sink<Digest> {
  Digest? value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

class AppUpdateRelease {
  final String version;
  final String source;
  final String releaseUrl;
  final String notes;
  final List<({String name, String url})> apkAssets;
  final Map<String, String> assetSha256s;
  const AppUpdateRelease({
    required this.version,
    required this.source,
    required this.releaseUrl,
    required this.notes,
    required this.apkAssets,
    this.assetSha256s = const {},
  });
}

class AppUpdateCheckResult {
  final AppUpdateRelease? latest;
  final bool hasUpdate;
  final String? error;
  const AppUpdateCheckResult({this.latest, this.hasUpdate = false, this.error});
}

class AppUpdateService {
  static const String githubReleasesApi = 'https://api.github.com/repos/wjust4435/rental_manager/releases/latest';
  static const String githubTagsApi = 'https://api.github.com/repos/wjust4435/rental_manager/tags?per_page=5';
  static const String githubReleasesWeb = 'https://github.com/wjust4435/rental_manager/releases';
  static const String gitlabReleasesApi = 'https://gitlab.com/api/v4/projects/wjust4435%2Frental_manager/releases?per_page=5';
  static const String gitlabTagsApi = 'https://gitlab.com/api/v4/projects/wjust4435%2Frental_manager/repository/tags?per_page=5';
  static const String gitlabReleasesWeb = 'https://gitlab.com/wjust4435/rental_manager/-/releases';

  static String normalizeVersion(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first.split('-').first;
    return cleaned;
  }

  static int compareVersions(String a, String b) {
    final pa = normalizeVersion(a).split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = normalizeVersion(b).split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = max(pa.length, pb.length);
    for (int i = 0; i < len; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  static Future<({dynamic data, String? error})> _fetchJson(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'RentalManager/$kAppVersion');
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 10));
      final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 10));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final msg = 'HTTP ${res.statusCode}';
        debugPrint('AppUpdateService ($url): $msg');
        return (data: null, error: msg);
      }
      return (data: jsonDecode(body), error: null);
    } on TimeoutException catch (e) {
      debugPrint('AppUpdateService ($url) timeout: $e');
      return (data: null, error: 'Timed out');
    } on SocketException catch (e) {
      debugPrint('AppUpdateService ($url) socket error: $e');
      return (data: null, error: 'Network unreachable');
    } on FormatException catch (e) {
      debugPrint('AppUpdateService ($url) JSON parse error: $e');
      return (data: null, error: 'Invalid JSON response');
    } catch (e) {
      debugPrint('AppUpdateService ($url) unexpected error: $e');
      return (data: null, error: e.toString());
    } finally {
      client.close(force: true);
    }
  }

  static Future<AppUpdateRelease?> _checkGitHub({List<String>? errors}) async {
    final relRes = await _fetchJson(githubReleasesApi);
    final rel = relRes.data;
    if (rel is Map<String, dynamic> && rel['tag_name'] != null) {
      final tag = rel['tag_name'].toString();
      final assetsRaw = rel['assets'] as List<dynamic>? ?? const [];
      final apks = <({String name, String url})>[];
      final shaMap = <String, String>{};
      for (final a in assetsRaw) {
        if (a is Map<String, dynamic>) {
          final name = a['name']?.toString() ?? '';
          final url = a['browser_download_url']?.toString() ?? '';
          if (name.toLowerCase().endsWith('.apk') && url.isNotEmpty) {
            apks.add((name: name, url: url));
            final digest = a['digest']?.toString() ?? '';
            if (digest.toLowerCase().startsWith('sha256:')) {
              final hex = digest.substring(7).trim().toLowerCase();
              if (RegExp(r'^[a-f0-9]{64}$').hasMatch(hex)) {
                shaMap[name] = hex;
              }
            }
          }
        }
      }
      return AppUpdateRelease(
        version: normalizeVersion(tag),
        source: 'GitHub',
        releaseUrl: rel['html_url']?.toString() ?? githubReleasesWeb,
        notes: (rel['body']?.toString() ?? '').trim(),
        apkAssets: apks,
        assetSha256s: shaMap,
      );
    }
    final tagsRes = await _fetchJson(githubTagsApi);
    final tags = tagsRes.data;
    if (tags is List && tags.isNotEmpty) {
      AppUpdateRelease? best;
      for (final t in tags) {
        if (t is Map<String, dynamic> && t['name'] != null) {
          final v = normalizeVersion(t['name'].toString());
          if (best == null || compareVersions(v, best.version) > 0) {
            best = AppUpdateRelease(version: v, source: 'GitHub', releaseUrl: githubReleasesWeb, notes: '', apkAssets: const []);
          }
        }
      }
      return best;
    }
    final err = tagsRes.error ?? (relRes.error != 'HTTP 404' ? relRes.error : null);
    if (err != null) errors?.add('GitHub: $err');
    return null;
  }

  static Future<AppUpdateRelease?> _checkGitLab({List<String>? errors}) async {
    final relsRes = await _fetchJson(gitlabReleasesApi);
    final rels = relsRes.data;
    if (rels is List && rels.isNotEmpty) {
      AppUpdateRelease? best;
      for (final r in rels) {
        if (r is Map<String, dynamic> && r['tag_name'] != null) {
          final v = normalizeVersion(r['tag_name'].toString());
          if (best != null && compareVersions(v, best.version) <= 0) continue;
          final apks = <({String name, String url})>[];
          final assets = r['assets'] as Map<String, dynamic>?;
          final links = assets?['links'] as List<dynamic>? ?? const [];
          for (final l in links) {
            if (l is Map<String, dynamic>) {
              final name = l['name']?.toString() ?? '';
              final url = l['direct_asset_url']?.toString() ?? l['url']?.toString() ?? '';
              if ((name.toLowerCase().endsWith('.apk') || url.toLowerCase().endsWith('.apk')) && url.isNotEmpty) {
                apks.add((name: name.isEmpty ? url.split('/').last : name, url: url));
              }
            }
          }
          final linksMap = r['_links'] as Map<String, dynamic>?;
          best = AppUpdateRelease(
            version: v,
            source: 'GitLab',
            releaseUrl: linksMap?['self']?.toString() ?? gitlabReleasesWeb,
            notes: (r['description']?.toString() ?? '').trim(),
            apkAssets: apks,
          );
        }
      }
      if (best != null) return best;
    }
    final tagsRes = await _fetchJson(gitlabTagsApi);
    final tags = tagsRes.data;
    if (tags is List && tags.isNotEmpty) {
      AppUpdateRelease? best;
      for (final t in tags) {
        if (t is Map<String, dynamic> && t['name'] != null) {
          final v = normalizeVersion(t['name'].toString());
          if (best == null || compareVersions(v, best.version) > 0) {
            best = AppUpdateRelease(version: v, source: 'GitLab', releaseUrl: gitlabReleasesWeb, notes: '', apkAssets: const []);
          }
        }
      }
      return best;
    }
    final err = tagsRes.error ?? relsRes.error;
    if (err != null) errors?.add('GitLab: $err');
    return null;
  }

  static const _updaterChannel = MethodChannel('com.wjust4435.rental_manager/updater');
  static List<String> _cachedSupportedAbis = const [];

  static Future<List<String>> getSupportedAbis() async {
    if (!Platform.isAndroid) return const [];
    if (_cachedSupportedAbis.isNotEmpty) return _cachedSupportedAbis;
    try {
      final abis = await _updaterChannel.invokeMethod<List<dynamic>>('getSupportedAbis');
      _cachedSupportedAbis = abis?.map((e) => e.toString()).where((e) => e.isNotEmpty).toList() ?? const [];
      return _cachedSupportedAbis;
    } catch (_) {
      return const [];
    }
  }

  static ({String name, String url})? pickPreferredApk(
    List<({String name, String url})> apks, {
    List<String>? supportedAbis,
  }) {
    if (apks.isEmpty) return null;
    final abis = (supportedAbis != null && supportedAbis.isNotEmpty)
        ? supportedAbis
        : _cachedSupportedAbis;
    for (final abi in abis) {
      final target = abi.trim().toLowerCase();
      if (target.isEmpty) continue;
      for (final a in apks) {
        final haystack = '${a.name} ${a.url}'.toLowerCase();
        if (haystack.contains(target)) return a;
      }
    }
    final ver = Platform.version.toLowerCase();
    String preferredAbi = '';
    if (ver.contains('arm64')) {
      preferredAbi = 'arm64-v8a';
    } else if (ver.contains('arm')) {
      preferredAbi = 'armeabi-v7a';
    } else if (ver.contains('x64') || ver.contains('x86_64')) {
      preferredAbi = 'x86_64';
    } else if (ver.contains('ia32') || ver.contains('x86')) {
      preferredAbi = 'x86';
    }
    if (preferredAbi.isNotEmpty) {
      for (final a in apks) {
        final haystack = '${a.name} ${a.url}'.toLowerCase();
        if (haystack.contains(preferredAbi)) return a;
      }
    }
    for (final a in apks) {
      final haystack = '${a.name} ${a.url}'.toLowerCase();
      if (haystack.contains('release') && !haystack.contains('x86')) return a;
    }
    return apks.first;
  }

  static String? resolveExpectedSha256(AppUpdateRelease release, String fileName) {
    final direct = release.assetSha256s[fileName];
    if (direct != null && direct.isNotEmpty) return direct;
    if (release.notes.isEmpty) return null;
    final hex64RegExp = RegExp(r'\b[a-fA-F0-9]{64}\b');
    final lowerName = fileName.toLowerCase();
    for (final line in release.notes.split('\n')) {
      final lineLower = line.toLowerCase();
      if (lineLower.contains(lowerName)) {
        final match = hex64RegExp.firstMatch(line);
        if (match != null) return match.group(0)?.toLowerCase();
      }
    }
    for (final line in release.notes.split('\n')) {
      final lineLower = line.toLowerCase();
      if (lineLower.contains('sha256') || lineLower.contains('sha-256')) {
        final match = hex64RegExp.firstMatch(line);
        if (match != null) return match.group(0)?.toLowerCase();
      }
    }
    return null;
  }

  static String sanitizeApkFileName(String rawName) {
    final base = rawName.split(RegExp(r'[/\\]')).last.replaceAll('..', '');
    final cleaned = base.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    if (cleaned.isEmpty) return 'rental_manager_update.apk';
    return cleaned.toLowerCase().endsWith('.apk') ? cleaned : '$cleaned.apk';
  }

  static Future<void> downloadAndInstallApk({
    required String url,
    required String fileName,
    required String? expectedSha256,
    required void Function(int received, int total, double speedMBs, double progress) onProgress,
    required void Function(String status) onStatus,
    required bool Function() isCancelled,
  }) async {
    if (kUsesStoreUpdates) {
      throw UnsupportedError(
        kIsPlayBuild
            ? 'Self-updating is disabled in Google Play builds. Please update via Google Play.'
            : 'Self-updating is disabled in F-Droid builds. Please update via F-Droid.',
      );
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      throw Exception('Update download must use a valid HTTPS URL.');
    }

    final safeName = sanitizeApkFileName(fileName);
    final tempDir = await getTemporaryDirectory();
    final updatesDir = Directory('${tempDir.path}${Platform.pathSeparator}updates');
    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    } else {
      await for (final entity in updatesDir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {}
        }
      }
    }
    final saveFile = File('${updatesDir.path}${Platform.pathSeparator}$safeName');

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    IOSink? sink;
    final digestSink = _DigestSink();
    final hasher = sha256.startChunkedConversion(digestSink);
    List<int>? firstBytes;

    try {
      onStatus('Connecting to server...');
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, 'RentalManager/$kAppVersion');
      request.followRedirects = true;
      final response = await request.close().timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Server returned HTTP ${response.statusCode}');
      }

      final contentLength = response.contentLength;
      onStatus('Downloading update package...');
      sink = saveFile.openWrite();
      int received = 0;
      final stopwatch = Stopwatch()..start();

      await for (final chunk in response.timeout(const Duration(seconds: 30))) {
        if (isCancelled()) {
          throw Exception('Download cancelled by user.');
        }
        if (firstBytes == null && chunk.isNotEmpty) {
          firstBytes = chunk.take(4).toList();
        } else if (firstBytes != null && firstBytes.length < 4 && chunk.isNotEmpty) {
          firstBytes.addAll(chunk.take(4 - firstBytes.length));
        }
        sink.add(chunk);
        hasher.add(chunk);
        received += chunk.length;
        final elapsedSec = stopwatch.elapsedMilliseconds / 1000.0;
        final speedMBs = elapsedSec > 0 ? (received / (1024 * 1024)) / elapsedSec : 0.0;
        final progress = contentLength > 0 ? (received / contentLength).clamp(0.0, 1.0) : 0.0;
        onProgress(received, contentLength, speedMBs, progress);
      }

      await sink.flush();
      await sink.close();
      sink = null;
      hasher.close();

      if (isCancelled()) {
        throw Exception('Download cancelled by user.');
      }
      if (received <= 0 ||
          firstBytes == null ||
          firstBytes.length < 4 ||
          firstBytes[0] != 0x50 ||
          firstBytes[1] != 0x4B ||
          firstBytes[2] != 0x03 ||
          firstBytes[3] != 0x04) {
        throw Exception('Downloaded file is not a valid APK package.');
      }

      if (expectedSha256 != null && expectedSha256.trim().isNotEmpty) {
        onStatus('Verifying SHA-256 checksum...');
        final computedHash = digestSink.value?.toString().toLowerCase() ?? '';
        final cleanExpected = expectedSha256.trim().toLowerCase();
        if (computedHash != cleanExpected) {
          throw Exception('SHA-256 verification failed!\nExpected: $cleanExpected\nComputed: $computedHash');
        }
      }

      onStatus('Opening Android package installer...');
      if (!Platform.isAndroid) {
        throw UnsupportedError('Automatic APK installation is only supported on Android devices.');
      }

      final installed = await _updaterChannel.invokeMethod<bool>('installApk', {
        'filePath': saveFile.path,
      });
      if (installed != true) {
        throw Exception('Failed to launch Android package installer.');
      }
    } catch (e) {
      try {
        await sink?.close();
      } catch (_) {}
      try {
        if (await saveFile.exists()) await saveFile.delete();
      } catch (_) {}
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  static Future<AppUpdateCheckResult> checkForUpdates() async {
    if (kUsesStoreUpdates) {
      return AppUpdateCheckResult(
        error: kIsPlayBuild
            ? 'This Google Play build disables in-app updates. Please update Rental ERP from Google Play.'
            : 'This F-Droid build disables in-app updates. Please update Rental ERP from the F-Droid app.',
      );
    }
    final errors = <String>[];
    final results = await Future.wait([
      _checkGitHub(errors: errors),
      _checkGitLab(errors: errors),
      getSupportedAbis(),
    ]);
    final candidates = results.take(2).whereType<AppUpdateRelease>().toList();
    if (candidates.isEmpty) {
      if (errors.isNotEmpty) {
        return AppUpdateCheckResult(error: 'Update check failed (${errors.join(' · ')}).');
      }
      return const AppUpdateCheckResult();
    }
    candidates.sort((a, b) => compareVersions(b.version, a.version));
    final best = candidates.first;
    final hasUpdate = compareVersions(best.version, kAppVersion) > 0;
    return AppUpdateCheckResult(latest: best, hasUpdate: hasUpdate);
  }
}

// ========Notification Service========
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static const String _channelId   = 'rental_manager_main';
  static const String _channelName = 'Rental ERP Alerts';

  static const int _idOverdue     = 1;
  static const int _idPending     = 2;
  static const int _idSummary     = 3;

  static Future<void> initialize() async {
    const android = AndroidInitializationSettings('@drawable/ic_notification');
    const ios     = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));

    try {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      if (granted == false) {
        debugPrint('Notification permission denied by user');
      }
    } catch (e) {
      debugPrint('Failed to request notification permission: $e');
    }
  }

  static Future<void> checkAndNotify() async {
    final s = appSettingsNotifier;
    if (!s.notifyOverdue && !s.notifyPendingPayments && !s.notifySummary) return;

    Future.microtask(() async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final today = DateTime.now().toIso8601String().split('T')[0];

        Future<void> runOnce(String key, Future<void> Function() task) async {
          if (prefs.getString('notif_$key') == today) return;
          try {
            await task();
            await prefs.setString('notif_$key', today);
          } catch (e, st) {
            debugPrint('NotificationService ($key) failed: $e\n$st');
          }
        }

        final needsGroups = (s.notifyPendingPayments && prefs.getString('notif_pending') != today) ||
            (s.notifySummary && prefs.getString('notif_summary') != today);

        List<RentalGroup> cachedGroups = [];
        List<Map<String, dynamic>> cachedReceivedPOs = [];
        if (needsGroups) {
          final results = await Future.wait([
            DatabaseHelper.getAllRentals(),
            DatabaseHelper.getPurchaseOrders(isReceived: true),
          ]);
          cachedGroups = groupRentalsByInvoice(results[0]);
          cachedReceivedPOs = results[1];
        }

        if (s.notifyOverdue) await runOnce('overdue', () => _checkOverdue(s.overdueDays));
        if (s.notifyPendingPayments) await runOnce('pending', () => _checkPendingPayments(cachedGroups, cachedReceivedPOs));
        if (s.notifySummary) await runOnce('summary', () => _checkSummary(s.overdueDays, cachedGroups, cachedReceivedPOs));
      } catch (e, st) {
        debugPrint('NotificationService.checkAndNotify failed: $e\n$st');
      }
    });
  }

  static Future<void> _checkOverdue(int days) async {
    final counts = await DatabaseHelper.getOverdueNotificationCounts(days);
    final rentalCount = counts.rentalCount;
    final poCount = counts.poCount;
    if (rentalCount == 0 && poCount == 0) return;

    final String title;
    final String body;
    if (rentalCount > 0 && poCount > 0) {
      title = 'Overdue Rentals & POs';
      body = '$rentalCount overdue rental${rentalCount > 1 ? 's' : ''} & $poCount overdue PO deliver${poCount > 1 ? 'ies' : 'y'}. Tap to review.';
    } else if (rentalCount > 0) {
      title = 'Overdue Rentals';
      body = '$rentalCount rental${rentalCount > 1 ? 's are' : ' is'} overdue for return ($days+ days). Tap to review.';
    } else {
      title = 'Overdue POs / Returns';
      body = '$poCount purchase order deliver${poCount > 1 ? 'ies are' : 'y is'} overdue. Tap to review.';
    }
    await _show(_idOverdue, title, body);
  }

  static Future<void> _checkPendingPayments(List<RentalGroup> groups, List<Map<String, dynamic>> receivedPOs) async {
    final now = DateTime.now();
    final pureToday = DateTime(now.year, now.month, now.day);
    bool isPaymentDue(String dueDateStr) {
      final trimmed = dueDateStr.trim();
      if (trimmed.isEmpty) return true; // Payment terms Off -> due immediately
      final due = DateTime.tryParse(trimmed);
      if (due == null) return true;
      final pureDue = DateTime(due.year, due.month, due.day);
      return !pureToday.isBefore(pureDue); // true if today >= dueDate
    }

    final arPending = groups.where((g) =>
      !g.isCancelled &&
      g.isFullyReturned &&
      !g.isSettled &&
      g.balance > 0.01 &&
      isPaymentDue(g.dueDate)
    ).toList();
    final apPending = receivedPOs.where((po) {
      if ((po['isCancelled'] as int? ?? 0) == 1) return false;
      if (DatabaseHelper.poBalance(po) <= 0.01) return false;
      return isPaymentDue(po['dueDate'] as String? ?? '');
    }).toList();
    if (arPending.isEmpty && apPending.isEmpty) return;

    final arTotal = arPending.fold(0.0, (sum, g) => sum + g.balance);
    final apTotal = apPending.fold(0.0, (sum, po) => sum + DatabaseHelper.poBalance(po));

    final String title;
    final String body;
    if (arPending.isNotEmpty && apPending.isNotEmpty) {
      title = 'Pending Payments (A/R & A/P)';
      body = 'A/R: ${arPending.length} invoice${arPending.length > 1 ? 's' : ''} (${formatMoney(arTotal, decimals: 0)})  |  A/P: ${apPending.length} bill${apPending.length > 1 ? 's' : ''} (${formatMoney(apTotal, decimals: 0)}).';
    } else if (arPending.isNotEmpty) {
      title = 'Payment Pending';
      body = '${arPending.length} invoice${arPending.length > 1 ? 's' : ''} unpaid - total due: ${formatMoney(arTotal, decimals: 0)}.';
    } else {
      title = 'Supplier Bills Unpaid';
      body = '${apPending.length} supplier bill${apPending.length > 1 ? 's' : ''} unpaid - total payable: ${formatMoney(apTotal, decimals: 0)}.';
    }
    await _show(_idPending, title, body);
  }

  static Future<void> _checkSummary(int overdueDays, List<RentalGroup> groups, List<Map<String, dynamic>> receivedPOs) async {
    final stats = await DatabaseHelper.getDashboardStats(overdueDays: overdueDays);
    final active = stats['activeRentals'] ?? 0;
    final pendingPOs = stats['pendingPOs'] ?? 0;
    final arPendingTotal = groups
        .where((g) => !g.isCancelled && g.isFullyReturned && !g.isSettled && g.balance > 0.01)
        .fold(0.0, (sum, g) => sum + g.balance);
    final apPendingTotal = receivedPOs
        .where((po) => (po['isCancelled'] as int? ?? 0) == 0)
        .fold(0.0, (sum, po) {
          final bal = DatabaseHelper.poBalance(po);
          return bal > 0.01 ? sum + bal : sum;
        });
    await _show(
      _idSummary,
      'Daily Summary',
      '$active active rental${active != 1 ? 's' : ''}${pendingPOs > 0 ? ', $pendingPOs pending PO${pendingPOs != 1 ? 's' : ''}' : ''}  |  A/R Due: ${formatMoney(arPendingTotal, decimals: 0)}${apPendingTotal > 0.01 ? '  |  A/P Due: ${formatMoney(apPendingTotal, decimals: 0)}' : ''}.',
    );
  }

  static Future<void> _show(int id, String title, String body) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Rental ERP alerts and reminders',
        importance: Importance.high,
        priority:   Priority.high,
        icon: '@drawable/ic_notification',
        color: Color(0xFFF59E0B),
        largeIcon: DrawableResourceAndroidBitmap('ic_notification_large'),
      ),
    );
    await _plugin.show(id, title, body, details);
  }
}

// =============================
// II. BUSINESS LOGIC LAYER (DATA + MODELS + UTILS)
// =============================
// DatabaseHelper lives in lib/database/database_helper.dart (backed by Drift AppDatabase).

// ========Rental Group & Shared Models========
class RentalGroup {
  Map<String, dynamic>? _cachedBreakdown;
  String? _cachedBreakdownKey;
  final int? orderId, fallbackId;
  final List<Map<String, dynamic>> items;
  RentalGroup({this.orderId, this.fallbackId, required this.items});

  String get orderType {
    final t = (items.first['orderOrderType'] as String? ?? items.first['orderType'] as String? ?? 'rental').toLowerCase();
    return t == 'sale' ? 'sale' : 'rental';
  }
  bool get isSale => orderType == 'sale';
  String get proformaNumber => items.first['proformaNumber'] as String? ?? '';
  String get invoiceNumber => items.first['invoiceNumber'] as String? ?? '';
  String get customerRefNo => items.first['customerRefNo'] as String? ?? '';
  int? get customerId => items.first['customerId'] as int?;
  int? get paymentTermDays => items.first['orderPaymentTermDays'] as int?;
  String get dueDate => (items.first['orderDueDate'] as String? ?? '').trim();

  bool get isGroup         => orderId != null;
  bool get isFullyReturned => items.every((r) => r['returned'] == 1);
  bool get isSettled       => items.every((r) => r['isSettled'] == 1);
  bool get isCancelled     => items.every((r) => (r['isCancelled'] as int? ?? 0) == 1);
  String get contractor    => items.first['contractor']    as String? ?? '';
  String get phone         => items.first['phone']         as String? ?? '';
  String get address       => items.first['address']       as String? ?? '';
  String get checkoutDate  => items.first['checkoutDate']  as String? ?? '';
  String get expectedReturnDate => items.first['expectedReturnDate'] as String? ?? '';
  String get notes         => items.first['notes']         as String? ?? '';
  String get phone2        => items.first['phone2']        as String? ?? '';
  String get paymentMethod => items.first['paymentMethod'] as String? ?? '';

  bool get isDueToday {
    if (isFullyReturned || isCancelled || expectedReturnDate.trim().isEmpty) return false;
    final d = DateTime.tryParse(expectedReturnDate.trim());
    if (d == null) return false;
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  bool isOverdueGroup(int fallbackOverdueDays) {
    if (isFullyReturned || isCancelled) return false;
    if (expectedReturnDate.trim().isNotEmpty) {
      final d = DateTime.tryParse(expectedReturnDate.trim());
      if (d != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final due = DateTime(d.year, d.month, d.day);
        return today.isAfter(due);
      }
    }
    if (isSale) return false;
    return RentalUtils.calculateChargeDays(checkoutDate, null, 0) > fallbackOverdueDays;
  }

  String get paymentGroupKey => orderId != null
      ? 'o:$orderId'
      : 'f:${fallbackId ?? (items.firstOrNull?['id'] as int? ?? 0)}';
  double get advance => items.fold(0.0, (s, r) => s + ((r['advanceDeposit'] as num?)?.toDouble() ?? 0.0));
  double get discount => items.fold(0.0, (s, r) => s + ((r['discount'] as num?)?.toDouble() ?? 0.0));
  double get roundOff => items.fold(0.0, (s, r) => s + ((r['roundOff'] as num?)?.toDouble() ?? 0.0));
  double get badDebt => items.fold(0.0, (s, r) => s + ((r['badDebt'] as num?)?.toDouble() ?? 0.0));

  // CPA FIX: Standalone legacy rentals default to 'none'/0.0. Order lines check order-level fallback when line-level taxRate is null.
  String get taxType => orderId != null ? ((items.first['orderTaxType'] ?? items.first['taxType']) as String? ?? 'none') : 'none';
  double get taxRate => orderId != null ? (((items.first['orderTaxRate'] ?? items.first['taxRate']) as num?)?.toDouble() ?? 0.0) : 0.0;
  String get taxMode => orderId != null ? ((items.first['orderTaxMode'] ?? items.first['taxMode']) as String? ?? 'exclusive') : 'exclusive';
  String get taxRegNo => orderId != null ? (items.first['taxRegNo'] as String? ?? '') : '';

  String lineTaxType(Map<String, dynamic> r) {
    final lt = (r['taxType'] as String? ?? '').trim();
    if (lt.isNotEmpty) return lt;
    return taxType;
  }

  String lineTaxMode(Map<String, dynamic> r) {
    final lm = (r['taxMode'] as String? ?? '').trim();
    if (lm.isNotEmpty) return lm;
    return taxMode;
  }

  double lineTaxRate(Map<String, dynamic> r) {
    if (r['taxRate'] != null) return (r['taxRate'] as num).toDouble();
    return taxRate;
  }

  static ({double baseRev, double taxRev, double grossDrop}) lineDeductionBreakdown(
    Map<String, dynamic> r,
    double grossBeforeDed,
    Map<String, dynamic> taxSettings,
  ) {
    final rawDed = (r['deduction'] as num?)?.toDouble() ?? 0.0;
    if (rawDed <= 0.0001 || grossBeforeDed <= 0.0001) {
      return (baseRev: 0.0, taxRev: 0.0, grossDrop: 0.0);
    }
    final tb = DatabaseHelper.taxBreakdown(grossBeforeDed, taxSettings);
    final lineBase = tb['taxableBase'] ?? grossBeforeDed;
    final lineTax = tb['taxAmount'] ?? 0.0;
    final lineGrand = tb['grandTotal'] ?? grossBeforeDed;
    final effDed = rawDed.clamp(0.0, lineGrand);
    final tRate = (taxSettings['enabled'] == true) ? ((taxSettings['rate'] as num?)?.toDouble() ?? 0.0) : 0.0;
    final rawTaxRev = tRate > 0
        ? double.parse((effDed - (effDed / (1.0 + tRate / 100.0))).toStringAsFixed(2))
        : 0.0;
    final taxRev = rawTaxRev.clamp(0.0, lineTax);
    final baseRev = double.parse((effDed - taxRev).clamp(0.0, lineBase).toStringAsFixed(2));
    return (baseRev: baseRev, taxRev: taxRev, grossDrop: effDed);
  }

  Map<String, dynamic> calculateFinancialBreakdown() {
    final now = DateTime.now();
    final cacheKey = '${now.year}-${now.month}-${now.day}|${items.length}|$isCancelled';
    final cached = _cachedBreakdown;
    if (cached != null && _cachedBreakdownKey == cacheKey) {
      return cached;
    }
    if (isCancelled) {
      final res = {
        'lineCostOnly': 0.0,
        'totalPenalty': 0.0,
        'rentalBase': 0.0,
        'penaltyBase': 0.0,
        'subtotal': 0.0,
        'taxableBase': 0.0,
        'taxAmount': 0.0,
        'grandTotal': 0.0,
        'slabs': <Map<String, dynamic>>[],
      };
      _cachedBreakdown = res;
      _cachedBreakdownKey = cacheKey;
      return res;
    }

    double lineCostOnly = 0.0;
    double totalPenalty = 0.0;
    final activeLines = <({Map<String, dynamic> r, double rent, double pen, double gross})>[];

    for (final r in items) {
      if ((r['isCancelled'] as int? ?? 0) == 1) continue;
      final rent = RentalUtils.calculateLineRent(r);
      final pen = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      totalPenalty += pen;
      activeLines.add((r: r, rent: rent, pen: pen, gross: rent + pen));
    }

    final totalDiscount = discount;
    double totalTaxableBase = 0.0;
    double totalRentalBase = 0.0;
    double totalPenaltyBase = 0.0;
    double totalTax = 0.0;
    double preDiscountGrandTotal = 0.0;
    final slabMap = <String, Map<String, dynamic>>{};

    for (final entry in activeLines) {
      // Output tax is assessed on gross taxable supply (Rent + Penalty - damaged/short deduction) before post-invoice settlement discounts/round-off.
      final tType = lineTaxType(entry.r);
      final tMode = lineTaxMode(entry.r);
      final tRate = lineTaxRate(entry.r);
      final taxSettings = DatabaseHelper.buildTaxSettings(tType, tMode, tRate, taxRegNo);
      final tb = DatabaseHelper.taxBreakdown(entry.gross, taxSettings);
      final ded = lineDeductionBreakdown(entry.r, entry.gross, taxSettings);
      final bool isInclusive = (taxSettings['mode'] as String? ?? 'exclusive') == 'inclusive';

      lineCostOnly += (entry.rent - (isInclusive ? ded.grossDrop : ded.baseRev)).clamp(0.0, double.infinity);

      final rawBase = tb['taxableBase'] ?? entry.gross;
      final rawTaxAmt = tb['taxAmount'] ?? 0.0;
      final rawLineGrand = tb['grandTotal'] ?? entry.gross;

      final base = (rawBase - ded.baseRev).clamp(0.0, double.infinity);
      final rentBase = entry.gross > 0.0001 ? base * (entry.rent / entry.gross) : 0.0;
      final penBase = base - rentBase;
      final taxAmt = (rawTaxAmt - ded.taxRev).clamp(0.0, double.infinity);
      final lineGrand = (rawLineGrand - ded.grossDrop).clamp(0.0, double.infinity);

      totalTaxableBase += base;
      totalRentalBase += rentBase;
      totalPenaltyBase += penBase;
      totalTax += taxAmt;
      preDiscountGrandTotal += lineGrand;

      if (taxSettings['enabled'] == true && tRate > 0 && (base > 0.0001 || taxAmt > 0.0001)) {
        final key = '${taxSettings['type']}|${taxSettings['mode']}|${tRate.toStringAsFixed(2)}';
        final slab = slabMap.putIfAbsent(key, () => {
          'type': taxSettings['type'],
          'mode': taxSettings['mode'],
          'rate': tRate,
          'base': 0.0,
          'tax': 0.0,
        });
        slab['base'] = ((slab['base'] as num).toDouble()) + base;
        slab['tax'] = ((slab['tax'] as num).toDouble()) + taxAmt;
      }
    }

    final subtotal = lineCostOnly + totalPenalty;
    final double grandTotal = activeLines.isEmpty
        ? (subtotal - totalDiscount).clamp(0.0, double.infinity)
        : (preDiscountGrandTotal - totalDiscount).clamp(0.0, double.infinity);
    if (activeLines.isEmpty) {
      totalTaxableBase = grandTotal;
    }

    final slabs = slabMap.values.toList()
      ..sort((a, b) => ((a['rate'] as num).toDouble()).compareTo((b['rate'] as num).toDouble()));

    final res = {
      'lineCostOnly': lineCostOnly,
      'totalPenalty': totalPenalty,
      'rentalBase': totalRentalBase,
      'penaltyBase': totalPenaltyBase,
      'subtotal': subtotal,
      'taxableBase': totalTaxableBase,
      'taxAmount': totalTax,
      'grandTotal': grandTotal,
      'slabs': slabs,
    };
    _cachedBreakdown = res;
    _cachedBreakdownKey = cacheKey;
    return res;
  }

  double get grandTotal => calculateFinancialBreakdown()['grandTotal'] as double;
  double get totalTaxAmount => calculateFinancialBreakdown()['taxAmount'] as double;

  double get balance => (grandTotal + roundOff) - advance - badDebt;

  double calculateTotalCost() {
    return calculateFinancialBreakdown()['subtotal'] as double;
  }
}

List<RentalGroup> groupRentalsByInvoice(List<Map<String, dynamic>> rawData) {
  // Merge rental lines into invoice groups: by orderId when present, else standalone rental ID.
  final orderMap = <int, List<Map<String, dynamic>>>{};
  final groups   = <RentalGroup>[];
  for (final r in rawData) {
    final oid = r['orderId'] as int?;
    if (oid != null) { orderMap.putIfAbsent(oid, () => []).add(r); }
    else             { groups.add(RentalGroup(fallbackId: r['id'] as int, items: [r])); }
  }
  for (final e in orderMap.entries) { groups.add(RentalGroup(orderId: e.key, items: e.value)); }
  groups.sort((a, b) => b.checkoutDate.compareTo(a.checkoutDate));
  return groups;
}

// ======= class Rental Utils========

class RentalUtils {
  static DateTime addCalendarMonths(DateTime base, int monthsToAdd) {
    final totalMonths = (base.month - 1) + monthsToAdd;
    final targetYear = base.year + (totalMonths ~/ 12);
    final targetMonth = (totalMonths % 12) + 1;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = base.day > lastDay ? lastDay : base.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  static ({double units, String unitLabel, int fullMonths, int extraDays, int cycleDays, int totalDays}) calculateBillingDuration(
    String? checkoutDateStr,
    String? returnDateStr,
    int returned,
    String billingUnit,
  ) {
    DateTime checkout = DateTime.now();
    try {
      if (checkoutDateStr != null && checkoutDateStr.isNotEmpty) {
        checkout = DateTime.parse(checkoutDateStr);
      }
    } catch (_) {}

    DateTime end = DateTime.now();
    if (returned == 1 && returnDateStr != null && returnDateStr.isNotEmpty) {
      try {
        end = DateTime.parse(returnDateStr);
      } catch (_) {}
    }

    final pureCheckout = DateTime(checkout.year, checkout.month, checkout.day);
    final pureEnd = DateTime(end.year, end.month, end.day);

    int totalDays = pureEnd.difference(pureCheckout).inDays;
    if (totalDays < 1) totalDays = 1; // Minimum 1 calendar day

    if (billingUnit != 'month') {
      return (
        units: totalDays.toDouble(),
        unitLabel: '$totalDays ${totalDays == 1 ? 'day' : 'days'}',
        fullMonths: 0,
        extraDays: totalDays,
        cycleDays: 1,
        totalDays: totalDays,
      );
    }

    // Calendar Anniversary + Exact Cycle-Month Daily Proration
    int fullMonths = 0;
    while (!addCalendarMonths(pureCheckout, fullMonths + 1).isAfter(pureEnd)) {
      fullMonths++;
    }
    final anniv = addCalendarMonths(pureCheckout, fullMonths);
    final nextAnniv = addCalendarMonths(pureCheckout, fullMonths + 1);
    final cycleDays = nextAnniv.difference(anniv).inDays.clamp(28, 31);
    int extraDays = pureEnd.difference(anniv).inDays;
    if (fullMonths == 0 && extraDays < 1) extraDays = 1;

    final double units = fullMonths + (extraDays / cycleDays);
    String unitLabel;
    if (fullMonths > 0 && extraDays == 0) {
      unitLabel = '${fullMonths}mo';
    } else if (fullMonths > 0 && extraDays > 0) {
      unitLabel = '${fullMonths}m ${extraDays}d';
    } else {
      unitLabel = '${extraDays}d/${cycleDays}d';
    }

    return (
      units: units,
      unitLabel: unitLabel,
      fullMonths: fullMonths,
      extraDays: extraDays,
      cycleDays: cycleDays,
      totalDays: totalDays,
    );
  }

  static double calculateLineRent(Map<String, dynamic> r) {
    final qty = (r['qty'] as num?)?.toInt() ?? 0;
    final rate = (r['rentalRate'] as num?)?.toDouble() ?? 0.0;
    final isSale = ((r['orderOrderType'] as String?) ?? (r['orderType'] as String?) ?? 'rental').toLowerCase() == 'sale';
    if (isSale) {
      return ((rate * qty) * 100).roundToDouble() / 100.0;
    }
    final unit = ((r['billingUnit'] as String?) ?? 'day').toLowerCase() == 'month' ? 'month' : 'day';
    final dur = calculateBillingDuration(
      r['checkoutDate'] as String?,
      r['returnDate'] as String?,
      (r['returned'] as num?)?.toInt() ?? 0,
      unit,
    );
    return ((rate * qty * dur.units) * 100).roundToDouble() / 100.0;
  }

  static int calculateChargeDays(String? checkoutDateStr, String? returnDateStr, int returned) {
    DateTime checkout = DateTime.now();
    try {
      if (checkoutDateStr != null && checkoutDateStr.isNotEmpty) {
        checkout = DateTime.parse(checkoutDateStr);
      }
    } catch (_) {}

    DateTime end = DateTime.now();
    if (returned == 1 && returnDateStr != null && returnDateStr.isNotEmpty) {
      try {
        end = DateTime.parse(returnDateStr);
      } catch (_) {}
    }

    // AAD/CPA FIX: Strip time to enforce strict Calendar Day billing.
    // Prevents revenue loss from 23h59m being truncated to 0 days.
    DateTime pureCheckout = DateTime(checkout.year, checkout.month, checkout.day);
    DateTime pureEnd = DateTime(end.year, end.month, end.day);

    int days = pureEnd.difference(pureCheckout).inDays;
    if (days < 0) days = 0;

    // Standard policy: Same day return = 1 day minimum charge
    return days == 0 ? 1 : days;
  }
}

// =============================
// III. ROOT UI APP STRUCTURE
// =============================

// ========App Root========
class RentalManagerApp extends StatefulWidget {
  const RentalManagerApp({super.key});
  @override
  State<RentalManagerApp> createState() => _RentalManagerAppState();
}

class _RentalManagerAppState extends State<RentalManagerApp> {
  @override
  void initState() {
    super.initState();
    themeModeNotifier.addListener(_rebuild);
    // Removed appSettingsNotifier listener; InheritedNotifier handles this natively now.
  }

  @override
  void dispose() {
    themeModeNotifier.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() { if (mounted) setState(() {}); }

  ThemeData _theme(Brightness b, String fontFamily, bool isCompact) {
    final isDark = b == Brightness.dark;
    final accent = isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
    final scaffoldBg = isDark ? const Color(0xFF0D1016) : const Color(0xFFF3F5F9);
    final cardBg = isDark ? const Color(0xFF161B24) : Colors.white;
    final appBarBg = isDark ? const Color(0xFF131720) : Colors.white;
    final appBarFg = isDark ? const Color(0xFFF3F5F9) : const Color(0xFF0F172A);
    final borderCol = isDark ? const Color(0xFF252D3B) : const Color(0xFFE2E8F0);
    final subtleBg = isDark ? const Color(0xFF1E2430) : const Color(0xFFEEF2F6);

    final baseScheme = ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(
      primary: accent,
      onPrimary: isDark ? const Color(0xFF111318) : Colors.white,
      secondary: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
      surface: cardBg,
      surfaceContainerLow: cardBg,
      surfaceContainer: cardBg,
      surfaceContainerHigh: cardBg,
      surfaceContainerHighest: subtleBg,
      outlineVariant: borderCol,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: cardBg,
      visualDensity: isCompact ? const VisualDensity(horizontal: -2, vertical: -2) : VisualDensity.standard,
      materialTapTargetSize: isCompact ? MaterialTapTargetSize.shrinkWrap : MaterialTapTargetSize.padded,
      popupMenuTheme: PopupMenuThemeData(
        color: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderCol, width: 1),
        ),
        textStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 13.5 : 14.5,
          fontWeight: FontWeight.w500,
          color: isDark ? const Color(0xFFF3F5F9) : const Color(0xFF0F172A),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        dividerColor: borderCol,
        headerBackgroundColor: subtleBg,
        headerForegroundColor: appBarFg,
        headerHelpStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 11.5 : 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        headerHeadlineStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 22 : 25,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        subHeaderForegroundColor: appBarFg.withValues(alpha: 0.8),
        toggleButtonTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 13.5 : 14.5,
          fontWeight: FontWeight.w700,
          color: appBarFg.withValues(alpha: 0.85),
        ),
        weekdayStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 11.5 : 12.5,
          fontWeight: FontWeight.w700,
          color: appBarFg.withValues(alpha: 0.55),
          letterSpacing: 0.3,
        ),
        dayStyle: kTabularStyle.copyWith(
          fontFamily: fontFamily,
          fontSize: isCompact ? 13.5 : 14.5,
          fontWeight: FontWeight.w500,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFF111318) : Colors.white;
          }
          if (states.contains(WidgetState.disabled)) {
            return appBarFg.withValues(alpha: 0.32);
          }
          return appBarFg;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return null;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFF111318) : Colors.white;
          }
          return accent;
        }),
        todayBorder: BorderSide(color: accent, width: 1.5),
        yearStyle: kTabularStyle.copyWith(
          fontFamily: fontFamily,
          fontSize: isCompact ? 13.5 : 14.5,
          fontWeight: FontWeight.w600,
        ),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xFF111318) : Colors.white;
          }
          if (states.contains(WidgetState.disabled)) {
            return appBarFg.withValues(alpha: 0.32);
          }
          return appBarFg;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return null;
        }),
        rangePickerBackgroundColor: cardBg,
        rangePickerSurfaceTintColor: Colors.transparent,
        rangePickerHeaderBackgroundColor: subtleBg,
        rangePickerHeaderForegroundColor: appBarFg,
        rangePickerHeaderHelpStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 11.5 : 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
        rangePickerHeaderHeadlineStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 20 : 23,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: appBarFg.withValues(alpha: 0.7),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: isCompact ? 13 : 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        confirmButtonStyle: TextButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: isDark ? const Color(0xFF111318) : Colors.white,
          padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 20, vertical: isCompact ? 8 : 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: isCompact ? 13 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderCol, width: 1),
        ),
      ),
      splashFactory: InkRipple.splashFactory,
      splashColor: accent.withValues(alpha: 0.08),
      highlightColor: accent.withValues(alpha: 0.04),
      focusColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        toolbarHeight: isCompact ? 50 : 58,
        shape: Border(bottom: BorderSide(color: borderCol, width: 1)),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: isCompact ? 17 : 19,
          fontWeight: FontWeight.w700,
          color: appBarFg,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderCol, width: 1),
        ),
      ),
      listTileTheme: ListTileThemeData(
        dense: isCompact,
        visualDensity: isCompact ? const VisualDensity(horizontal: -2, vertical: -2) : VisualDensity.standard,
        minVerticalPadding: isCompact ? 3 : 7,
        contentPadding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16, vertical: isCompact ? 0 : 2),
      ),
      dividerTheme: DividerThemeData(
        color: borderCol,
        thickness: 0.8,
        space: isCompact ? 8 : 16,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: isCompact,
        filled: true,
        fillColor: isDark ? const Color(0xFF12161F) : const Color(0xFFF8FAFC),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: isCompact ? 10 : 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderCol)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: borderCol)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: accent, width: 1.5)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.28),
        selectionHandleColor: accent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: appBarBg,
        surfaceTintColor: Colors.transparent,
        height: isCompact ? 60 : 72,
        indicatorColor: accent.withValues(alpha: isDark ? 0.20 : 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return IconThemeData(color: accent, size: isCompact ? 22 : 24);
          return IconThemeData(color: appBarFg.withValues(alpha: 0.65), size: isCompact ? 21 : 23);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final sel = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: isCompact ? 11 : 12,
            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? accent : appBarFg.withValues(alpha: 0.65),
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: isDark ? const Color(0xFF111318) : Colors.white,
          elevation: 0,
          textStyle: TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: isDark ? const Color(0xFF111318) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: subtleBg,
        selectedColor: accent.withValues(alpha: isDark ? 0.22 : 0.18),
        side: BorderSide(color: borderCol),
        padding: EdgeInsets.symmetric(horizontal: isCompact ? 6 : 10, vertical: isCompact ? 0 : 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: isDark ? const Color(0xFF111318) : Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderCol),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(accent.withValues(alpha: 0.35)),
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppProvider(
    notifier: appSettingsNotifier,
    child: Builder(
        builder: (appContext) {
          final settings = AppProvider.of(appContext);
          final fontFamily = AppFontManager.resolvedUiFontFamily(settings.fontFamily);
          final isCompact = settings.isCompact;

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Rental ERP',
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
            locale: settings.localeCode == 'system' ? null : Locale(settings.localeCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: themeModeNotifier.mode,
            theme: _theme(Brightness.light, fontFamily, isCompact),
            darkTheme: _theme(Brightness.dark, fontFamily, isCompact),
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                textScaler: TextScaler.linear(settings.textScale.clamp(0.85, 1.25)),
              ),
              child: child!,
            ),
            home: const MainShell(),
          );
        }
    ),
  );
}

// ========Main Shell & Hamburger Menu========

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;
  final Set<int> _visitedTabs = {0};
  final List<ScrollController> _tabScrolls = List.generate(4, (_) => ScrollController());
  Timer? _startupTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startupTimer = Timer(const Duration(milliseconds: 500), () async {
        if (!mounted) return;
        try {
          NotificationService.checkAndNotify();
          final biz = await DatabaseHelper.getBusinessInfo();
          if (biz['name'].toString().trim().isNotEmpty) {
            final prefs = await SharedPreferences.getInstance();
            final currentDb = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
            await prefs.setString('display_name_$currentDb', biz['name']);
          }
        } catch (e) {
          debugPrint('MainShell startup task failed: $e');
        }
      });
    });
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    for (final c in _tabScrolls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _nav(Widget screen) async {
    Navigator.pop(context);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  void _onTabTap(int i) {
    HapticFeedback.selectionClick();
    if (i == _idx) {
      final sc = _tabScrolls[i];
      if (sc.hasClients && sc.offset > 0) {
        sc.animateTo(0, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() {
      _visitedTabs.add(i);
      _idx = i;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final isCompact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    final screens = [
      _visitedTabs.contains(0) ? DashboardScreen(scrollController: _tabScrolls[0], onSwitchTab: _onTabTap) : const SizedBox.shrink(),
      _visitedTabs.contains(1) ? InventoryTab(scrollController: _tabScrolls[1]) : const SizedBox.shrink(),
      _visitedTabs.contains(2) ? ActiveCustomerRentalsTab(scrollController: _tabScrolls[2]) : const SizedBox.shrink(),
      _visitedTabs.contains(3) ? CustomerHistoryTab(scrollController: _tabScrolls[3]) : const SizedBox.shrink(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental ERP'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          )
        ],
      ),
      drawer: _buildDrawer(isCompact),
      body: IndexedStack(index: _idx, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cs.outlineVariant, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: _onTabTap,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.dashboard_outlined), selectedIcon: const Icon(Icons.dashboard_rounded), label: AppLocalizations.of(context).tabDashboard),
            NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), selectedIcon: const Icon(Icons.inventory_2_rounded), label: AppLocalizations.of(context).tabInventory),
            NavigationDestination(icon: const Icon(Icons.handshake_outlined), selectedIcon: const Icon(Icons.handshake_rounded), label: AppLocalizations.of(context).tabRentals),
            NavigationDestination(icon: const Icon(Icons.history_outlined), selectedIcon: const Icon(Icons.history_rounded), label: AppLocalizations.of(context).tabHistory),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(bool isCompact) {
    final l10n = AppLocalizations.of(context);
    return Drawer(
    width: isCompact ? 276 : 300,
    child: SafeArea(
      child: Column(
        children: [
          _buildDrawerBusinessHeader(isCompact),
          Expanded(
            child: ListTileTheme(
              dense: isCompact,
              minVerticalPadding: isCompact ? 2 : 6,
              contentPadding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Scrollbar(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(isCompact ? 8 : 10, isCompact ? 4 : 8, isCompact ? 8 : 10, isCompact ? 12 : 16),
                  children: [
                    _drawerSectionLabel(l10n.drawerManagement, isCompact),
                    _drawerNavItem(icon: Icons.store_outlined, title: l10n.drawerBusinessInfo, isCompact: isCompact, onTap: () => _nav(const BusinessInfoScreen())),
                    _drawerNavItem(icon: Icons.group_outlined, title: l10n.drawerParties, isCompact: isCompact, onTap: () => _nav(const PartiesManagementScreen())),
                    _drawerSectionLabel(l10n.drawerTransactions, isCompact),
                    _drawerNavItem(icon: Icons.shopping_cart_checkout_outlined, title: l10n.drawerPosAndBills, isCompact: isCompact, onTap: () => _nav(const VendorOrdersManagerScreen())),
                    _drawerNavItem(icon: Icons.account_balance_wallet_outlined, title: l10n.drawerLedgers, isCompact: isCompact, onTap: () => _nav(const PaymentLedgerScreen())),
                    _drawerNavItem(icon: Icons.note_alt_outlined, title: l10n.drawerCreditDebitNotes, isCompact: isCompact, onTap: () => _nav(const CreditDebitNotesScreen())),
                    _drawerNavItem(icon: Icons.receipt_long_outlined, title: l10n.drawerDocumentCenter, isCompact: isCompact, onTap: () => _nav(const DocumentCenterScreen())),
                    _drawerSectionLabel(l10n.drawerAccounting, isCompact),
                    _drawerNavItem(icon: Icons.bar_chart_rounded, title: l10n.drawerFinancialReports, isCompact: isCompact, onTap: () => _nav(const FinancialReportsScreen())),
                    _drawerNavItem(icon: Icons.swap_horiz_rounded, title: l10n.drawerExpenseRevenue, isCompact: isCompact, onTap: () => _nav(const ExpenseRevenueLedgerScreen())),
                    _drawerNavItem(icon: Icons.money_off_outlined, title: l10n.drawerLossesBadDebt, isCompact: isCompact, onTap: () => _nav(const LossesAndBadDebtScreen())),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 8),
                      child: const Divider(height: 1),
                    ),
                    _drawerSectionLabel(l10n.drawerDataSystem, isCompact),
                    _drawerNavItem(
                      icon: Icons.save_alt_rounded,
                      title: l10n.drawerExportBackup,
                      isCompact: isCompact,
                      onTap: () async {
                        final m = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        final result = await DatabaseHelper.exportBackup();
                        m.showSnackBar(SnackBar(content: Text(result)));
                      },
                    ),
                    _drawerNavItem(
                      icon: Icons.upload_rounded,
                      title: l10n.drawerImportBackup,
                      isCompact: isCompact,
                      onTap: () async {
                        final m = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        final result = await DatabaseHelper.importBackup();
                        m.showSnackBar(SnackBar(content: Text(result)));
                        if (mounted && (result.startsWith('Restored database') || result.startsWith('Legacy .db backup restored'))) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (context) => const MainShell()),
                            (route) => false,
                          );
                        }
                      },
                    ),
                    _drawerNavItem(
                      icon: Icons.verified_user_outlined,
                      title: l10n.drawerVerifyAttachments,
                      isCompact: isCompact,
                      onTap: () async {
                        final navCtx = context;
                        Navigator.pop(context);
                        final report = await DatabaseHelper.diagnoseAndRepairAttachments();
                        if (!navCtx.mounted) return;
                        AppUI.showInfoDialog(
                          navCtx,
                          title: l10n.mediaCheckTitle,
                          icon: Icons.verified_user,
                          closeLabel: l10n.closeLabel,
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${l10n.mediaCheckTotalLinks} ${report['total']}'),
                              const SizedBox(height: 4),
                              Text('${l10n.mediaCheckVerified} ${report['verified']}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                              Text('${l10n.mediaCheckMissing} ${report['missing']}', style: TextStyle(color: (report['missing'] as int) > 0 ? Colors.redAccent : null)),
                              Text('${l10n.mediaCheckCorrupted} ${report['corrupted']}', style: TextStyle(color: (report['corrupted'] as int) > 0 ? Colors.redAccent : null)),
                              Text('${l10n.mediaCheckRecovered} ${report['recovered']}', style: TextStyle(color: (report['recovered'] as int) > 0 ? Colors.blue : null)),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }

  // Reorganized Business Info Header
  Widget _buildDrawerBusinessHeader(bool isCompact) => FutureBuilder<List<dynamic>>(
    future: Future.wait([
      DatabaseHelper.getBusinessInfo(),
      DatabaseHelper.getVerifiedBusinessLogoBytes(),
      DatabaseHelper.getActiveDbFile(),
    ]),
    builder: (context, snapshot) {
      final info = (snapshot.data != null && snapshot.data!.isNotEmpty)
          ? snapshot.data![0] as Map<String, dynamic>
          : <String, dynamic>{};
      final logoBytes = (snapshot.data != null && snapshot.data!.length > 1)
          ? snapshot.data![1] as Uint8List?
          : null;
      final activeDb = (snapshot.data != null && snapshot.data!.length > 2)
          ? snapshot.data![2] as String
          : 'rental_manager_v1.db';
      final isDemo = activeDb == DemoBusinessSeeder.dbFileName;
      final bizName = info['name'] as String? ?? '';
      final displayBizName = bizName.trim().isEmpty ? 'Rental ERP' : bizName;
      final cs = Theme.of(context).colorScheme;
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final bgColor = isDark ? const Color(0xFF151922) : const Color(0xFFF8FAFC);

      return Material(
        color: bgColor,
        child: InkWell(
          onTap: _showAccountSwitchDialog,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 14 : 16, vertical: isCompact ? 14 : 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  cs.primary.withValues(alpha: isDark ? 0.14 : 0.10),
                  bgColor,
                ],
              ),
              border: Border(bottom: BorderSide(color: cs.outlineVariant, width: 1)),
            ),
            width: double.infinity,
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: isCompact ? 46 : 54,
                      height: isCompact ? 46 : 54,
                      decoration: BoxDecoration(
                        color: logoBytes != null ? Colors.white : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDemo ? Colors.amber : cs.primary, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: logoBytes != null
                          ? Image.memory(logoBytes, fit: BoxFit.cover)
                          : Icon(Icons.store_rounded, color: cs.primary, size: isCompact ? 24 : 28),
                    ),
                    Positioned(
                      bottom: -2,
                      right: -2,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: isDemo ? Colors.amber : Colors.greenAccent[400],
                          shape: BoxShape.circle,
                          border: Border.all(color: bgColor, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: isCompact ? 12 : 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayBizName,
                              style: TextStyle(color: cs.primary, fontSize: isCompact ? 16 : 18, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDemo) AppUI.tag(AppLocalizations.of(context).acctSandboxTag, Colors.amber, fontSize: 9.5, radius: 4, margin: const EdgeInsets.only(left: 6)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isDemo ? AppLocalizations.of(context).drawerSandboxMode : AppLocalizations.of(context).drawerAdminMode,
                              style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: isCompact ? 11.5 : 12.5, fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.swap_vert_rounded, size: 14, color: cs.primary),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _drawerNavItem({required IconData icon, required String title, required bool isCompact, required VoidCallback onTap}) => ListTile(
    leading: Icon(icon, size: isCompact ? 19 : 22),
    title: Text(
      title,
      style: TextStyle(fontSize: isCompact ? 13.5 : 14.5, fontWeight: FontWeight.w500),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    horizontalTitleGap: isCompact ? 10 : 14,
    onTap: onTap,
  );

  Widget _drawerSectionLabel(String title, bool isCompact) => Padding(
    padding: EdgeInsets.fromLTRB(12, isCompact ? 8 : 14, 12, isCompact ? 2 : 4),
    child: Text(
      title,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.3, color: Theme.of(context).colorScheme.primary),
    ),
  );

  // Fiscal Note: Method bound to state to securely rebuild the navigation stack upon ledger change.
  Future<void> _showAccountSwitchDialog() async {
    final prefs = await SharedPreferences.getInstance();
    // Rebranded default file identity to Rental Manager
    final List<String> accountFiles = (prefs.getStringList('registered_accounts') ?? ['rental_manager_v1.db'])
        .where((f) => f != DemoBusinessSeeder.dbFileName)
        .toList();
    if (accountFiles.isEmpty) accountFiles.add('rental_manager_v1.db');
    final String currentActive = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    final bool isDemoActive = currentActive == DemoBusinessSeeder.dbFileName;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(ctx).acctSwitchTitle),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.of(ctx).acctSwitchHint,
                    style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color),
                  ),
                  const SizedBox(height: 10),
                  ...accountFiles.map((fileName) {
                    final String cachedName = prefs.getString('display_name_$fileName') ?? '';
                    final String displayName = cachedName.isNotEmpty
                        ? cachedName
                        : fileName.replaceAll('.db', '').replaceAll('_', ' ').replaceAll('v1', '').replaceAll('v3', '').trim().toUpperCase();
                    final bool isActive = fileName == currentActive;

                    return ListTile(
                      leading: Icon(Icons.account_balance, color: isActive ? Theme.of(ctx).colorScheme.primary : Theme.of(ctx).textTheme.bodySmall?.color),
                      title: Text(displayName),
                      subtitle: isActive ? Text(AppLocalizations.of(ctx).acctActive, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)) : null,
                      onTap: isActive ? null : () async {
                        await DatabaseHelper.closeDatabase();
                        await prefs.setString('active_db_file', fileName);
                        await DatabaseHelper.getBusinessInfo();

                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();

                        if (!mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const MainShell()),
                              (route) => false,
                        );
                      },
                      onLongPress: () async {
                        HapticFeedback.mediumImpact();
                        final l10n = AppLocalizations.of(ctx);
                        if (isActive || accountFiles.length <= 1) {
                          if (!ctx.mounted) return;
                          await AppUI.showInfoDialog(
                            ctx,
                            title: l10n.acctCannotDeleteTitle,
                            icon: Icons.block_rounded,
                            iconColor: Colors.orange,
                            content: Text(
                              isActive
                                  ? l10n.acctCannotDeleteActive(displayName)
                                  : l10n.acctCannotDeleteLast,
                            ),
                          );
                          return;
                        }
                        final ok = await _confirmDialog(
                          ctx,
                          title: l10n.acctDeleteConfirmTitle,
                          message: l10n.acctDeleteConfirmMsg(displayName),
                          confirmLabel: 'Delete',
                        );
                        if (!ok) return;
                        final deleted = await DatabaseHelper.deleteBusinessAccount(fileName);
                        if (!deleted) return;
                        accountFiles.remove(fileName);
                        if (ctx.mounted) setDialogState(() {});
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(AppLocalizations.of(context).acctDeletedToast(displayName))),
                          );
                        }
                      },
                    );
                  }),
                  const Divider(),
                  ListTile(
                    leading: Icon(Icons.science_rounded, color: isDemoActive ? Theme.of(ctx).colorScheme.primary : Colors.amber),
                    title: Row(
                      children: [
                        Flexible(child: Text(AppLocalizations.of(ctx).acctDemoName, overflow: TextOverflow.ellipsis)),
                        AppUI.tag(AppLocalizations.of(ctx).acctSandboxTag, Colors.amber, fontSize: 9.5, radius: 4, margin: const EdgeInsets.only(left: 6)),
                      ],
                    ),
                    subtitle: Text(
                      isDemoActive ? AppLocalizations.of(ctx).acctDemoSubtitleActive : AppLocalizations.of(ctx).acctDemoSubtitleIdle,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDemoActive ? Colors.green : Theme.of(ctx).textTheme.bodySmall?.color,
                        fontWeight: isDemoActive ? FontWeight.bold : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.restart_alt_rounded, size: 20),
                      tooltip: AppLocalizations.of(ctx).acctResetDemo,
                      onPressed: () async {
                        final ok = await _confirmDialog(
                          ctx,
                          title: AppLocalizations.of(ctx).acctResetDemo,
                          message: AppLocalizations.of(ctx).acctResetDemoConfirmMsg,
                          confirmLabel: 'Reset',
                        );
                        if (!ok) return;
                        await DatabaseHelper.loadOrResetDemoBusiness(reset: true);
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const MainShell()),
                              (route) => false,
                        );
                      },
                    ),
                    onTap: isDemoActive ? null : () async {
                      await DatabaseHelper.loadOrResetDemoBusiness(reset: false);
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const MainShell()),
                            (route) => false,
                      );
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.add_business, color: Colors.blue),
                    title: Text(AppLocalizations.of(ctx).acctAddNew),
                    onTap: () async {
                      final l10n = AppLocalizations.of(context);
                      final newName = await AppUI.showPromptDialog(
                        context,
                        title: l10n.acctNewBusinessPromptTitle,
                        label: l10n.acctBusinessNameLabel,
                        hintText: l10n.acctBusinessNameHint,
                        confirmLabel: l10n.acctCreateButton,
                      );
                      if (!mounted) return;
                      if (newName != null && newName.isNotEmpty) {
                        final safeStem = newName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
                        final newFile = '${safeStem.isEmpty ? 'business_${DateTime.now().millisecondsSinceEpoch}' : safeStem}.db';
                        if (newFile == DemoBusinessSeeder.dbFileName) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.acctReservedNameToast)),
                          );
                        } else if (accountFiles.contains(newFile)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.acctExistsToast)),
                          );
                        } else {
                          accountFiles.add(newFile);
                          await prefs.setStringList('registered_accounts', accountFiles);
                          await prefs.setString('display_name_$newFile', newName);
                          await DatabaseHelper.closeDatabase();
                          await prefs.setString('active_db_file', newFile);
                          await DatabaseHelper.getBusinessInfo();

                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();

                          // CPA Note: Explicitly check the parent context before stack reset
                          if (!mounted) return;
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (context) => const MainShell()),
                                (route) => false,
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx).closeLabel))],
        ),
      ),
    );
  }
}

// =============================
// IV. SHARED UI COMPONENTS
// =============================

// ========Universal Customer Order Card (A/R)========
class UniversalCustomerOrderCard extends StatefulWidget {
  final RentalGroup group;
  final List<Map<String, dynamic>>? paymentLogs;
  final int attachmentCount;
  final double allocatedCredit;
  final List<({String noteNumber, double amount})> allocatedCreditDetails;
  final bool showCustomerName;
  final VoidCallback? onEdit, onReturn, onPdf, onProforma, onCancel, onViewPayments, onReload;

  const UniversalCustomerOrderCard({
    super.key, required this.group, this.paymentLogs, this.attachmentCount = 0, this.allocatedCredit = 0.0, this.allocatedCreditDetails = const [], this.showCustomerName = true,
    this.onEdit, this.onReturn, this.onPdf, this.onProforma, this.onCancel, this.onViewPayments, this.onReload,
  });

  @override
  State<UniversalCustomerOrderCard> createState() => _UniversalCustomerOrderCardState();
}

class _UniversalCustomerOrderCardState extends State<UniversalCustomerOrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final paymentLogs = widget.paymentLogs;
    final attachmentCount = widget.attachmentCount;
    final showCustomerName = widget.showCustomerName;
    final onEdit = widget.onEdit;
    final onReturn = widget.onReturn;
    final onPdf = widget.onPdf;
    final onProforma = widget.onProforma;
    final onCancel = widget.onCancel;
    final onViewPayments = widget.onViewPayments;
    final onReload = widget.onReload;

    final settings = AppProvider.of(context);
    final compact = settings.isCompact;
    final cs = Theme.of(context).colorScheme;
    final canExpand = settings.expandOrderCardBreakdown;
    final divider = Divider(height: compact ? 10.0 : 16.0);
    final DateTime? checkoutDt = DateTime.tryParse(group.checkoutDate);
    final nowDt = DateTime.now();
    final pureToday = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final pureCheckout = checkoutDt != null
        ? DateTime(checkoutDt.year, checkoutDt.month, checkoutDt.day)
        : pureToday;
    final bool isSale = group.isSale;
    final bool hasAnyReturned = group.items.any((r) => r['returned'] == 1);
    final bool isActiveCard = !group.isFullyReturned && !group.isCancelled;
    final bool isDayZero = !isSale && isActiveCard && !hasAnyReturned && !pureToday.isAfter(pureCheckout);
    String? latestReturnDate;
    if (group.isFullyReturned) {
      for (final r in group.items) {
        final rd = (r['returnDate'] as String? ?? '').trim();
        if (rd.isNotEmpty && (latestReturnDate == null || rd.compareTo(latestReturnDate) > 0)) {
          latestReturnDate = rd;
        }
      }
    }
    final dayCount = isSale
        ? 0
        : (isDayZero
            ? 0
            : RentalUtils.calculateChargeDays(group.checkoutDate, latestReturnDate, group.isFullyReturned ? 1 : 0));
    final isOverdue = group.isOverdueGroup(settings.overdueDays);
    final isDueToday = group.isDueToday;
    final bool hasPhone = group.phone.trim().isNotEmpty || group.phone2.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.only(bottom: compact ? 8 : 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canExpand ? () => setState(() => _expanded = !_expanded) : null,
        child: Container(
        decoration: isOverdue
            ? const BoxDecoration(border: Border(left: BorderSide(color: Colors.orange, width: 4)))
            : (isDueToday ? const BoxDecoration(border: Border(left: BorderSide(color: Colors.amber, width: 4))) : null),
        padding: settings.cardPadding,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (isOverdue) Padding(padding: EdgeInsets.only(right: compact ? 4 : 6), child: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: compact ? 16 : 18)),
            Expanded(child: showCustomerName
                ? Text(
                    group.contractor,
                    style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  )
                : (group.orderId != null
                    ? Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          () {
                            final docLabel = group.invoiceNumber.isNotEmpty
                                ? group.invoiceNumber
                                : (group.proformaNumber.isNotEmpty ? group.proformaNumber : 'ORD-${group.orderId}');
                            return AppUI.copyableInline(
                              context,
                              text: docLabel,
                              copyValue: docLabel,
                              copyLabel: 'Document No.',
                              style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700),
                            );
                          }(),
                          if (group.invoiceNumber.isNotEmpty && group.proformaNumber.isNotEmpty)
                            AppUI.copyableInline(
                              context,
                              text: 'ref ${group.proformaNumber}',
                              copyValue: group.proformaNumber,
                              copyLabel: 'Proforma No.',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                                fontSize: 11.5,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                          if (group.customerRefNo.isNotEmpty)
                            AppUI.copyableInline(
                              context,
                              text: '•  PO: ${group.customerRefNo}',
                              copyValue: group.customerRefNo,
                              copyLabel: 'Customer PO',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                                fontSize: 11.5,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                        ],
                      )
                    : Text(
                        isSale
                            ? (group.isFullyReturned ? 'Direct Sale' : 'Sales Order')
                            : (group.isFullyReturned ? 'Settled Rental' : 'Active Rental'),
                        style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ))),
            AppUI.orderModeTag(isSale ? AppLocalizations.of(context).tagSale : AppLocalizations.of(context).tagRental, margin: const EdgeInsets.only(left: 6)),
            if (group.isCancelled) AppUI.tag(AppLocalizations.of(context).tagCancelled, Colors.redAccent, margin: const EdgeInsets.only(left: 6))
            else if (group.badDebt > 0) AppUI.tag(AppLocalizations.of(context).tagBadDebt, Colors.redAccent, margin: const EdgeInsets.only(left: 6))
            else if (group.isFullyReturned && group.isSettled) AppUI.tag(AppLocalizations.of(context).tagPaid, Colors.greenAccent, margin: const EdgeInsets.only(left: 6))
            else if (group.isFullyReturned) AppUI.tag(group.balance < 0 ? AppLocalizations.of(context).tagRefundDue : AppLocalizations.of(context).tagReceivable, group.balance < 0 ? Colors.orange : Colors.green, margin: const EdgeInsets.only(left: 6)),
            SizedBox(width: 32, child: PopupMenuButton<String>(
              tooltip: 'Options',
              onSelected: (val) async {
                if (val == 'call') { await AppUI.callParty(context, phone1: group.phone, phone2: group.phone2, partyName: group.contractor); }
                else if (val == 'profile') {
                  await AppUI.openPartyProfile(
                    context,
                    partyType: 'Customer',
                    partyId: group.customerId,
                    partyName: group.contractor,
                    onReturn: onReload,
                  );
                }
                else if (val == 'edit') { onEdit?.call(); }
                else if (val == 'ledger') { onViewPayments?.call(); }
                else if (val == 'cancel') { onCancel?.call(); }
                else if (val == 'pdf' && group.orderId != null) { onPdf?.call(); }
                else if (val == 'proforma' && group.orderId != null) { onProforma?.call(); }
                else if (val == 'attachments' && group.orderId != null) {
                  final docLabel = group.invoiceNumber.isNotEmpty
                      ? group.invoiceNumber
                      : (group.proformaNumber.isNotEmpty ? group.proformaNumber : 'ORD-${group.orderId}');
                  await AttachmentSheet.show(context, entityType: 'order', entityId: group.orderId!, title: 'Attachments — $docLabel');
                  onReload?.call();
                }
              },
              itemBuilder: (_) {
                final l10n = AppLocalizations.of(context);
                return [
                  if (hasPhone) PopupMenuItem(value: 'call', child: Row(children: [const Icon(Icons.phone_outlined, size: 18, color: Colors.green), const SizedBox(width: 8), Text(l10n.menuCall, style: const TextStyle(color: Colors.green))])),
                  if (showCustomerName && group.contractor.trim().isNotEmpty) PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_outline, size: 18, color: cs.primary), const SizedBox(width: 8), Text(l10n.menuCustomerProfile, style: TextStyle(color: cs.primary))])),
                  if (onEdit != null && !group.isCancelled) PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit_outlined, size: 18), const SizedBox(width: 8), Text(l10n.menuEdit)])),
                  if (onViewPayments != null && isActiveCard && onReturn != null) AppUI.ledgerMenuItem(context),
                  if (group.orderId != null) PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(attachmentCount > 0 ? '${l10n.menuAttachments} ($attachmentCount)' : l10n.menuAttachments)])),
                  if (onProforma != null && group.orderId != null) PopupMenuItem(value: 'proforma', child: Row(children: [const Icon(Icons.description_outlined, size: 18, color: Colors.blueAccent), const SizedBox(width: 8), Text(isSale ? l10n.menuSalesOrderPdf : l10n.menuProformaPdf, style: const TextStyle(color: Colors.blueAccent))])),
                  if (onPdf != null && group.orderId != null) PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 18, color: cs.primary), const SizedBox(width: 8), Text(l10n.menuInvoicePdf, style: TextStyle(color: cs.primary))])),
                  if (onCancel != null && !group.isCancelled) PopupMenuItem(value: 'cancel', child: Row(children: [const Icon(Icons.cancel_outlined, size: 18, color: Colors.orange), const SizedBox(width: 8), Text(isSale ? (group.isFullyReturned ? l10n.menuCancelSale : l10n.menuCancelSalesOrder) : (group.isFullyReturned ? l10n.menuCancelInvoice : l10n.menuCancelOrder), style: const TextStyle(color: Colors.orange))])),
                ];
              },
              child: const Align(alignment: Alignment.centerRight, child: Icon(Icons.more_vert, size: 20)),
            )),
          ]),
          if (showCustomerName || group.address.isNotEmpty) Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Wrap(
            spacing: 4,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showCustomerName && group.orderId != null) ...[
                () {
                  final docLabel = group.invoiceNumber.isNotEmpty
                      ? group.invoiceNumber
                      : (group.proformaNumber.isNotEmpty ? group.proformaNumber : 'ORD-${group.orderId}');
                  return AppUI.copyableInline(
                    context,
                    text: docLabel,
                    copyValue: docLabel,
                    copyLabel: 'Document No.',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: cs.primary),
                  );
                }(),
                if (group.invoiceNumber.isNotEmpty && group.proformaNumber.isNotEmpty)
                  AppUI.copyableInline(
                    context,
                    text: 'ref ${group.proformaNumber}',
                    copyValue: group.proformaNumber,
                    copyLabel: 'Proforma No.',
                    style: TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                if (group.customerRefNo.isNotEmpty)
                  AppUI.copyableInline(
                    context,
                    text: '•  PO: ${group.customerRefNo}',
                    copyValue: group.customerRefNo,
                    copyLabel: 'Customer PO',
                    style: TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                if (group.address.isNotEmpty)
                  Text('•', style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
              if (group.address.isNotEmpty)
                Text('Site: ${group.address}', style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color)),
            ],
          )),
          Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Text.rich(TextSpan(style: TextStyle(fontSize: compact ? 13 : 13.5), children: [
            TextSpan(text: isSale ? (group.isFullyReturned ? '${AppLocalizations.of(context).labelSaleDate} ${DatabaseHelper.formatDateString(group.checkoutDate)}' : '${AppLocalizations.of(context).labelOrderDate} ${DatabaseHelper.formatDateString(group.checkoutDate)}') : '${AppLocalizations.of(context).labelCheckout} ${DatabaseHelper.formatDateString(group.checkoutDate)}'),
            if (!isSale && !group.isCancelled) ...[
              const TextSpan(text: '  •  '),
              TextSpan(
                text: '$dayCount days',
                style: kTabularStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  color: (!group.isFullyReturned && isOverdue) ? Colors.orange : Colors.blue,
                ),
              ),
            ],
            if (!group.isFullyReturned && !group.isCancelled && group.expectedReturnDate.isNotEmpty) ...[
              const TextSpan(text: '  •  '),
              TextSpan(
                text: '${isSale ? AppLocalizations.of(context).labelDelivery : AppLocalizations.of(context).labelDue} ${DatabaseHelper.formatDateString(group.expectedReturnDate)}',
                style: TextStyle(fontWeight: FontWeight.w600, color: isOverdue ? Colors.orange : (isDueToday ? Colors.amber : Theme.of(context).textTheme.bodySmall?.color)),
              ),
            ] else if (group.isFullyReturned && !group.isCancelled && group.dueDate.isNotEmpty) ...[
              const TextSpan(text: '  •  '),
              () {
                final dDt = DateTime.tryParse(group.dueDate);
                final pureDue = dDt != null ? DateTime(dDt.year, dDt.month, dDt.day) : null;
                final isPastDue = pureDue != null && !group.isSettled && group.balance > 0.01 && pureToday.isAfter(pureDue);
                return TextSpan(
                  text: '${AppLocalizations.of(context).labelDue} ${DatabaseHelper.formatDateString(group.dueDate)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isPastDue ? Colors.orange : Theme.of(context).textTheme.bodySmall?.color,
                  ),
                );
              }(),
            ],
          ]), overflow: TextOverflow.ellipsis)),
          divider,
          ...group.items.map((r) {
            final lineRate = (r['rentalRate'] as num?)?.toDouble() ?? 0.0;
            final lineTaxRate = r['taxRate'] != null ? (r['taxRate'] as num).toDouble() : group.taxRate;
            final taxPart = lineTaxRate > 0 ? ' • ${lineTaxRate == lineTaxRate.roundToDouble() ? lineTaxRate.toStringAsFixed(0) : lineTaxRate.toStringAsFixed(1)}% tax' : '';
            final isRet = r['returned'] == 1;
            final itemName = (r['itemName'] as String? ?? 'Item').trim();
            final uomRaw = (r['unit'] as String? ?? '').trim();
            final uomSuffix = uomRaw.isNotEmpty ? ' $uomRaw' : '';
            if (isSale) {
              final rawLineTotal = RentalUtils.calculateLineRent(r);
              final penAmt = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
              final lineTaxSettings = DatabaseHelper.buildTaxSettings(
                group.lineTaxType(r),
                group.lineTaxMode(r),
                group.lineTaxRate(r),
                group.taxRegNo,
              );
              final ded = RentalGroup.lineDeductionBreakdown(r, rawLineTotal + penAmt, lineTaxSettings);
              final isInclusive = (lineTaxSettings['mode'] as String? ?? 'exclusive') == 'inclusive';
              final lineTotal = (rawLineTotal - (isInclusive ? ded.grossDrop : ded.baseRev)).clamp(0.0, double.infinity);
              final dmgQty = (r['damagedQty'] as int?) ?? 0;
              final rejPart = dmgQty > 0 ? ' • Rej: $dmgQty' : '';
              return AppUI.transactionItemRow(
                context,
                label: itemName,
                subtitle: '${r['qty']}$uomSuffix × ${formatMoney(lineRate)}$taxPart$rejPart',
                isDone: isRet,
                isCancelled: group.isCancelled,
                trailingAmount: formatMoney(lineTotal),
                statusText: group.isCancelled
                    ? null
                    : (isRet ? 'Del: ${DatabaseHelper.formatDateString(r['returnDate'] as String?)}' : 'Pending Delivery'),
              );
            }
            final unit = ((r['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
            final unitSuffix = unit == 'month' ? '/mo' : '/day';
            final dur = RentalUtils.calculateBillingDuration(
              r['checkoutDate'] as String?,
              r['returnDate'] as String?,
              r['returned'] as int? ?? 0,
              unit,
            );
            final durPart = unit == 'month'
                ? (isDayZero && !isRet ? ' • 0d/${dur.cycleDays}d' : ' • ${dur.unitLabel}')
                : '';
            final lineTotal = (group.isCancelled || (isDayZero && !isRet))
                ? 0.0
                : RentalUtils.calculateLineRent(r);
            return AppUI.transactionItemRow(
              context,
              label: itemName,
              subtitle: '${r['qty']}$uomSuffix × ${formatMoney(lineRate)}$unitSuffix$durPart$taxPart',
              isDone: isRet,
              isCancelled: group.isCancelled,
              trailingAmount: formatMoney(lineTotal),
              statusText: group.isCancelled
                  ? null
                  : (isRet ? 'Ret: ${DatabaseHelper.formatDateString(r['returnDate'] as String?)}' : 'Out (Active)'),
            );
          }),
          Builder(
              builder: (context) {
                final fin = group.calculateFinancialBreakdown();
                final lineCostOnly = fin['lineCostOnly'] as double;
                final penalty = fin['totalPenalty'] as double;
                final taxAmount = isDayZero ? 0.0 : (fin['taxAmount'] as double);
                final displayGrandTotal = isDayZero ? 0.0 : group.grandTotal;

                double advancePaid = 0.0;
                double laterPayments = 0.0;
                double totalRefunds = 0.0;
                final List<({String noteNumber, double amount})> cnRows = widget.allocatedCreditDetails.isNotEmpty
                    ? widget.allocatedCreditDetails
                    : (paymentLogs ?? const [])
                        .where((p) {
                          final m = (p['method'] as String? ?? '').trim();
                          return m == 'Credit Note' || m == 'Debit Note';
                        })
                        .map((p) => (
                              noteNumber: (p['referenceNo'] as String? ?? '').trim(),
                              amount: (p['amount'] as num).toDouble().abs(),
                            ))
                        .where((e) => e.amount > 0.009)
                        .toList();
                final double cnApplied = widget.allocatedCredit > 0.009
                    ? widget.allocatedCredit
                    : cnRows.fold<double>(0.0, (s, e) => s + e.amount);

                if (group.isFullyReturned || group.isCancelled) {
                  final cashPayments = (paymentLogs ?? const []).where((p) {
                    final m = (p['method'] as String? ?? '').trim();
                    return m != 'Credit Note' && m != 'Debit Note';
                  }).toList();
                  if (cashPayments.isNotEmpty) {
                    for (var p in cashPayments) {
                      double amt = (p['amount'] as num).toDouble();
                      if (amt.abs() <= 0.0001) continue;
                      if (amt < 0) {
                        totalRefunds += amt.abs();
                      } else {
                        String pDate = (p['paidAt'] as String).split('T')[0];
                        String cDate = group.checkoutDate.split('T')[0];
                        if (pDate == cDate && advancePaid == 0.0 && p['id'] == cashPayments.first['id']) {
                          advancePaid += amt;
                        } else {
                          laterPayments += amt;
                        }
                      }
                    }
                  } else {
                    if (group.advance < 0) {
                      totalRefunds = group.advance.abs();
                    } else {
                      advancePaid = group.advance;
                    }
                  }
                }

                final String summaryText;
                if (!group.isFullyReturned && !group.isCancelled) {
                  final basePart = isDayZero
                      ? 'Day 0 (${formatMoney(0)})'
                      : '${isSale ? 'Total' : 'Est'}: ${formatMoney(displayGrandTotal)}';
                  final discPart = group.discount > 0 ? ' • Disc: -${formatMoney(group.discount)}' : '';
                  final cnSummaryLabel = cnRows.length == 1 && cnRows.first.noteNumber.isNotEmpty ? cnRows.first.noteNumber : 'CN';
                  final cnPart = cnApplied > 0.009 ? ' • $cnSummaryLabel: -${formatMoney(cnApplied)}' : '';
                  final advPart = group.advance > 0
                      ? ' • ${isSale ? 'Paid' : 'Adv'}: ${formatMoney(group.advance)}'
                      : (group.advance < 0 ? ' • Ref: ${formatMoney(group.advance.abs())}' : '');
                  summaryText = '$basePart$advPart$discPart$cnPart';
                } else if (group.isCancelled) {
                  summaryText = 'Voided / Cancelled${totalRefunds > 0 ? ' • Refund: ${formatMoney(totalRefunds)}' : (advancePaid > 0 ? ' • Adv: ${formatMoney(advancePaid)}' : '')}';
                } else {
                  final paidTotal = advancePaid + laterPayments;
                  final cnSummaryLabel = cnRows.length == 1 && cnRows.first.noteNumber.isNotEmpty ? cnRows.first.noteNumber : 'CN';
                  final l10n = AppLocalizations.of(context);
                  final parts = <String>[
                    '${l10n.finTotal}: ${formatMoney(displayGrandTotal)}',
                    if (paidTotal > 0) '${l10n.finPaid}: ${formatMoney(paidTotal)}',
                    if (cnApplied > 0.009) '$cnSummaryLabel: -${formatMoney(cnApplied)}',
                    if (group.badDebt > 0) 'W/O: -${formatMoney(group.badDebt)}',
                    if (group.discount > 0) 'Disc: -${formatMoney(group.discount)}',
                  ];
                  summaryText = parts.join(' • ');
                }

                List<Widget> buildCnRows() {
                  if (cnRows.isNotEmpty) {
                    return cnRows.map((cn) {
                      final label = cn.noteNumber.isNotEmpty ? cn.noteNumber : 'CN Applied';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1.5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppUI.copyableInline(
                              context,
                              text: '$label:',
                              copyValue: cn.noteNumber,
                              copyLabel: 'Credit Note No.',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                            Text('- ${formatMoney(cn.amount)}', style: kTabularStyle.copyWith(fontSize: 12.5)),
                          ],
                        ),
                      );
                    }).toList();
                  }
                  if (cnApplied > 0.009) return [AppUI.finRow('CN Applied:', '- ${formatMoney(cnApplied)}')];
                  return const [];
                }

                final l10n = AppLocalizations.of(context);
                return AppUI.orderBreakdownSection(
                  context,
                  expandable: canExpand,
                  isExpanded: _expanded,
                  summaryText: summaryText,
                  notes: group.notes,
                  hasNoteHint: group.notes.isNotEmpty,
                  breakdownChildren: [
                    if (!group.isFullyReturned && !group.isCancelled) ...[
                      AppUI.finRow(isSale ? l10n.finOrderTotal : l10n.finEstimatedTotal, formatMoney(displayGrandTotal), bold: true),
                      if (taxAmount > 0) AppUI.finRow(isSale ? l10n.finIncludesTax : l10n.finIncludesEstTax, formatMoney(taxAmount), color: Theme.of(context).textTheme.bodySmall?.color),
                      if (group.discount > 0) AppUI.finRow(l10n.finDeductionDiscount, '- ${formatMoney(group.discount)}'),
                      ...buildCnRows(),
                      if (group.advance > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [Text(isSale ? l10n.finAdvancePaid : l10n.finAdvSecurity, style: const TextStyle(fontSize: 12.5)), _PaymentLabel(group.paymentMethod)]), Text(formatMoney(group.advance), style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500))]),
                      if (group.advance < 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [Text(l10n.finRefundIssued, style: const TextStyle(fontSize: 12.5)), _PaymentLabel(group.paymentMethod)]), Text(formatMoney(group.advance.abs()), style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500))]),
                    ] else ...[
                      AppUI.finRow(isSale ? l10n.finItemsSubtotal : l10n.finTotalBilled, formatMoney(lineCostOnly), strike: group.isCancelled),
                      if (penalty > 0) AppUI.finRow(l10n.finPenalty, '+ ${formatMoney(penalty)}', color: Colors.redAccent),
                      if (taxAmount > 0) AppUI.finRow(l10n.finTotalTax, '+ ${formatMoney(taxAmount)}'),
                      if (group.discount > 0) AppUI.finRow(l10n.finDeductionDiscount, '- ${formatMoney(group.discount)}'),
                      ...buildCnRows(),
                      if (group.roundOff < -0.005) AppUI.finRow(l10n.finShortAdj, '- ${formatMoney(-group.roundOff)}'),
                      if (group.roundOff > 0.005) AppUI.finRow(l10n.finOverAdj, '+ ${formatMoney(group.roundOff)}'),
                      if (group.badDebt > 0) AppUI.finRow(l10n.finWrittenOff, '- ${formatMoney(group.badDebt)}', color: Colors.redAccent),
                      if (advancePaid > 0) AppUI.finRow(isSale ? l10n.finPaidAtSale : l10n.finAdvanceSecurity, '- ${formatMoney(advancePaid)}'),
                      if (laterPayments > 0) AppUI.finRow(l10n.finPayments, '- ${formatMoney(laterPayments)}'),
                      if (totalRefunds > 0) AppUI.finRow(l10n.finRefunds, '+ ${formatMoney(totalRefunds)}'),
                    ],
                  ],
                );
              }
          ),
          SizedBox(height: compact ? 6 : 8),
          Builder(builder: (context) {
            final double cnAppliedFooter = widget.allocatedCredit > 0.009
                ? widget.allocatedCredit
                : (paymentLogs ?? const [])
                    .where((p) {
                      final m = (p['method'] as String? ?? '').trim();
                      return m == 'Credit Note' || m == 'Debit Note';
                    })
                    .fold<double>(0.0, (s, p) => s + ((p['amount'] as num).toDouble().abs()));
            final rawBalance = isDayZero ? (0.0 - group.advance - group.badDebt) : group.balance;
            final displayBalance = (group.isCancelled || rawBalance < 0)
                ? rawBalance
                : (rawBalance - cnAppliedFooter).clamp(0.0, double.infinity);
            final effectiveSettled = group.isSettled || displayBalance.abs() <= 0.01;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    group.isCancelled
                        ? (group.balance < -0.01 && !group.isSettled
                            ? '${AppLocalizations.of(context).finRefundPending} ${formatMoney(group.balance, absolute: true)}'
                            : AppLocalizations.of(context).finVoidedCancelled)
                        : (!group.isFullyReturned
                            ? '${AppLocalizations.of(context).finCurrentBalance} ${formatMoney(displayBalance)}'
                            : (effectiveSettled ? AppLocalizations.of(context).finBalanceCleared : '${AppLocalizations.of(context).finFinalBalance} ${formatMoney(displayBalance)}')),
                    style: kTabularStyle.copyWith(
                      color: group.isCancelled
                          ? (group.balance < -0.01 && !group.isSettled ? Colors.orange : Colors.grey)
                          : (effectiveSettled ? Colors.grey : (displayBalance > 0 ? Colors.green : Colors.orange)),
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 13 : 13.5,
                    ),
                  ),
                ),
                if (isActiveCard && onReturn != null) ...[
                  const SizedBox(width: 10),
                  AppUI.cardActionButton(
                    context,
                    icon: isSale ? Icons.local_shipping_outlined : Icons.check_circle_outline,
                    label: isSale ? AppLocalizations.of(context).actionDeliver : AppLocalizations.of(context).actionReturn,
                    color: isSale ? Colors.teal : Colors.blue,
                    onPressed: onReturn,
                  ),
                ] else if (!isActiveCard && onViewPayments != null) ...[
                  const SizedBox(width: 10),
                  AppUI.cardActionButton(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    label: AppLocalizations.of(context).menuViewLedger,
                    color: cs.primary,
                    onPressed: onViewPayments,
                  ),
                ],
              ],
            );
          }),
        ]),
      ),
      ),
    );
  }
}

// ========Universal Vendor Order Card (A/P)========
class UniversalVendorOrderCard extends StatefulWidget {
  final Map<String, dynamic> po;
  final List<Map<String, dynamic>>? paymentLogs;
  final int attachmentCount;
  final double allocatedCredit;
  final List<({String noteNumber, double amount})> allocatedCreditDetails;
  final bool showSupplierName;
  final VoidCallback? onReload;
  final VoidCallback? onViewPayments;

  const UniversalVendorOrderCard({
    super.key,
    required this.po,
    this.paymentLogs,
    this.attachmentCount = 0,
    this.allocatedCredit = 0.0,
    this.allocatedCreditDetails = const [],
    this.showSupplierName = true,
    this.onReload,
    this.onViewPayments,
  });

  @override
  State<UniversalVendorOrderCard> createState() => _UniversalVendorOrderCardState();
}

class _UniversalVendorOrderCardState extends State<UniversalVendorOrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final po = widget.po;
    final paymentLogs = widget.paymentLogs;
    final attachmentCount = widget.attachmentCount;
    final onReload = widget.onReload;
    final onViewPayments = widget.onViewPayments;

    final settings = AppProvider.of(context);
    final compact = settings.isCompact;
    final cs = Theme.of(context).colorScheme;
    final canExpand = settings.expandOrderCardBreakdown;
    final divider = Divider(height: compact ? 10.0 : 16.0);

    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    final date = DatabaseHelper.formatDateString(po['orderDate'] as String?);
    final expectedDeliveryDate = (po['expectedDeliveryDate'] as String? ?? '').trim();
    final expDt = (!isReceived && !isCancelled && expectedDeliveryDate.isNotEmpty)
        ? DateTime.tryParse(expectedDeliveryDate)
        : null;
    final nowDt = DateTime.now();
    final todayPure = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final expPure = expDt != null ? DateTime(expDt.year, expDt.month, expDt.day) : null;
    final bool isOverdueDelivery = expPure != null && expPure.isBefore(todayPure);
    final bool isDueToday = expPure != null && expPure.isAtSameMomentAs(todayPure);
    final roundOff = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
    final amountPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final discount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;

    final parsedItems = DatabaseHelper.parsePoItemsSummary(po);
    final eff = DatabaseHelper.effectivePOFinancials(po, explicitItems: parsedItems);
    final subtotal = eff.subtotal;
    final taxAmount = eff.taxAmount;
    final int poId = po['id'] as int;
    final payments = paymentLogs ?? [];
    final List<({String noteNumber, double amount})> dnRows = widget.allocatedCreditDetails.isNotEmpty
        ? widget.allocatedCreditDetails
        : payments
            .where((p) {
              final m = (p['method'] as String? ?? '').trim();
              return m == 'Credit Note' || m == 'Debit Note';
            })
            .map((p) => (
                  noteNumber: (p['referenceNo'] as String? ?? '').trim(),
                  amount: (p['amount'] as num).toDouble().abs(),
                ))
            .where((e) => e.amount > 0.009)
            .toList();
    final double dnApplied = widget.allocatedCredit > 0.009
        ? widget.allocatedCredit
        : dnRows.fold<double>(0.0, (s, e) => s + e.amount);
    final balance = (isCancelled || eff.balance < 0)
        ? eff.balance
        : (eff.balance - dnApplied).clamp(0.0, double.infinity);
    final isSettled = balance.abs() <= 0.01;

    double initialAdvance = 0.0;
    double laterPaid = 0.0;
    double totalRefunds = 0.0;

    final cashPayments = payments.where((p) {
      final m = (p['method'] as String? ?? '').trim();
      return m != 'Credit Note' && m != 'Debit Note';
    }).toList();
    if (cashPayments.isNotEmpty) {
      for (var p in cashPayments) {
        double amt = (p['amount'] as num).toDouble();
        if (amt.abs() <= 0.0001) continue;
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          String pDate = (p['paidAt'] as String).split('T')[0];
          String cDate = po['orderDate'].toString().split('T')[0];
          if (pDate == cDate && initialAdvance == 0.0 && p['id'] == cashPayments.first['id']) {
            initialAdvance += amt;
          } else {
            laterPaid += amt;
          }
        }
      }
    } else {
      if (amountPaid < 0) {
        totalRefunds = amountPaid.abs();
      } else {
        initialAdvance = amountPaid;
      }
    }

    final supplierName = po['supplierName'] as String? ?? 'Unknown Supplier';
    final phone = po['phone'] as String? ?? '';
    final phone2 = po['phone2'] as String? ?? '';
    final poNum = po['poNumber'] as String? ?? '';
    final billNum = po['billNumber'] as String? ?? '';
    final notes = po['notes'] as String? ?? '';
    final List<Widget> itemWidgets = [];

    for (final pItem in parsedItems) {
      final itemName = pItem['itemName'] as String;
      final qty = pItem['qty'] as int;
      final unitCost = pItem['unitCost'] as double;
      final storedLineTotal = pItem['lineTotal'] as double;
      final taxRate = pItem['taxRate'] as double;
      final recQty = pItem['receivedQty'] as int;
      final damagedQty = pItem['damagedQty'] as int;
      final lineRecDate = pItem['receivedDate'] as String;
      final unit = ((pItem['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
      final taxSuffix = taxRate > 0 ? ' (${taxRate == taxRate.roundToDouble() ? taxRate.toStringAsFixed(0) : taxRate.toStringAsFixed(1)}% tax)' : '';

      if (isVendorRental) {
        final unitSuffix = unit == 'month' ? '/mo' : '/day';
        final dur = RentalUtils.calculateBillingDuration(
          po['orderDate'] as String?,
          isReceived ? (po['receivedDate'] as String?) : null,
          isReceived ? 1 : 0,
          unit,
        );
        final durSuffix = unit == 'month'
            ? (eff.isDayZero && !isReceived ? ' [0d/${dur.cycleDays}d]' : ' [${dur.unitLabel}]')
            : '';
        final liveLineTotal = isCancelled
            ? 0.0
            : (!isReceived
                ? (eff.isDayZero
                    ? 0.0
                    : RentalUtils.calculateLineRent({
                        'qty': qty,
                        'rentalRate': unitCost,
                        'billingUnit': unit,
                        'checkoutDate': po['orderDate'],
                        'returnDate': null,
                        'returned': 0,
                      }))
                : storedLineTotal);
        final retDateStr = (po['receivedDate'] as String? ?? '').trim();
        final uomRaw = (pItem['unit'] as String? ?? '').trim();
        final uomSuffix = uomRaw.isNotEmpty ? ' $uomRaw' : '';
        itemWidgets.add(
          AppUI.transactionItemRow(
            context,
            label: itemName,
            subtitle: '$qty$uomSuffix × ${formatMoney(unitCost)}$unitSuffix${durSuffix.isNotEmpty ? ' • ${durSuffix.trim().replaceAll('[', '').replaceAll(']', '')}' : ''}${taxSuffix.isNotEmpty ? ' • ${taxSuffix.trim().replaceAll('(', '').replaceAll(')', '')}' : ''}',
            isDone: isReceived,
            isCancelled: isCancelled,
            trailingAmount: formatMoney(liveLineTotal),
            statusText: isCancelled
                ? null
                : (isReceived && retDateStr.isNotEmpty
                    ? 'Ret: ${DatabaseHelper.formatDateString(retDateStr)}'
                    : (isReceived ? null : 'Out (Active)')),
          ),
        );
      } else {
        final isItemDone = isReceived || (recQty + damagedQty) >= qty;
        final itemRecDate = lineRecDate.isNotEmpty
            ? lineRecDate
            : (isItemDone ? (po['receivedDate'] as String? ?? '').trim() : '');
        final rejPart = damagedQty > 0 ? ' • Rej: $damagedQty' : '';
        final taxPart = taxSuffix.isNotEmpty ? ' • ${taxSuffix.trim().replaceAll('(', '').replaceAll(')', '')}' : '';
        final uomRaw = (pItem['unit'] as String? ?? '').trim();
        final uomSuffix = uomRaw.isNotEmpty ? ' $uomRaw' : '';
        itemWidgets.add(
          AppUI.transactionItemRow(
            context,
            label: itemName,
            subtitle: '$qty$uomSuffix × ${formatMoney(unitCost)}$taxPart$rejPart',
            isDone: isItemDone,
            isCancelled: isCancelled,
            trailingAmount: formatMoney(storedLineTotal),
            statusText: isCancelled
                ? null
                : (isItemDone && itemRecDate.isNotEmpty
                    ? 'Rec: ${DatabaseHelper.formatDateString(itemRecDate)}'
                    : (isItemDone ? null : 'Pending Receipt')),
          ),
        );
      }
    }

    return Card(
      margin: EdgeInsets.only(bottom: compact ? 8 : 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canExpand ? () => setState(() => _expanded = !_expanded) : null,
        child: Container(
        decoration: isCancelled
            ? BoxDecoration(border: Border(left: BorderSide(color: Colors.redAccent.withValues(alpha: 0.5), width: 4)))
            : (isOverdueDelivery
                ? const BoxDecoration(border: Border(left: BorderSide(color: Colors.orange, width: 4)))
                : (!isReceived
                    ? BoxDecoration(border: Border(left: BorderSide(color: isVendorRental ? Colors.purple : Colors.amber, width: 4)))
                    : null)),
        padding: settings.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isOverdueDelivery) Padding(padding: EdgeInsets.only(right: compact ? 4 : 6), child: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: compact ? 16 : 18)),
                Expanded(child: Text(supplierName, style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                AppUI.orderModeTag(isVendorRental ? AppLocalizations.of(context).tagHireIn : AppLocalizations.of(context).tagBuy, margin: const EdgeInsets.only(left: 6)),
                if (isCancelled) AppUI.tag(AppLocalizations.of(context).tagCancelled, Colors.redAccent, margin: const EdgeInsets.only(left: 6))
                else if (isReceived && isSettled) AppUI.tag(AppLocalizations.of(context).tagPaid, Colors.greenAccent, margin: const EdgeInsets.only(left: 6))
                else if (isReceived) AppUI.tag(balance < 0 ? AppLocalizations.of(context).tagRefundDue : AppLocalizations.of(context).tagPayable, balance < 0 ? Colors.green : Colors.redAccent, margin: const EdgeInsets.only(left: 6)),
                SizedBox(
                  width: 32,
                  child: PopupMenuButton<String>(
                    tooltip: 'Options',
                    onSelected: (val) async {
                      if (val == 'call') {
                        await AppUI.callParty(context, phone1: phone, phone2: phone2, partyName: supplierName);
                      } else if (val == 'profile') {
                        await AppUI.openPartyProfile(
                          context,
                          partyType: 'Supplier',
                          partyId: po['supplierId'] as int?,
                          partyName: supplierName,
                          onReturn: onReload,
                        );
                      } else if (val == 'edit') {
                        await TransactionDialogs.editPO(context, po, () => onReload?.call());
                      } else if (val == 'ledger') {
                        onViewPayments?.call();
                      } else if (val == 'pdf') {
                        final docLabel = billNum.isNotEmpty ? billNum : poNum;
                        await AppUI.openPdfDocument(
                          context,
                          buildPdf: (size) => DatabaseHelper.generatePdfPurchaseOrder(poId, pageSize: size),
                          previewTitle: isVendorRental
                              ? (isReceived ? 'Supplier Rental Bill Preview' : 'Hire-In Order Preview')
                              : (isReceived ? 'Supplier Bill Preview' : 'Purchase Order Preview'),
                          shareFilename: isVendorRental
                              ? (isReceived ? 'vendor_rental_bill_$docLabel.pdf' : 'hire_in_$docLabel.pdf')
                              : (isReceived ? 'vendor_bill_$docLabel.pdf' : 'purchase_order_$docLabel.pdf'),
                          loadingMessage: 'Generating PDF...',
                        );
                      } else if (val == 'attachments') {
                        await AttachmentSheet.show(context, entityType: 'purchase_order', entityId: poId, title: '${isVendorRental ? 'Hire-In' : 'PO'} Docs — $poNum');
                        onReload?.call();
                      } else if (val == 'cancel') {
                        final ok = await _confirmDialog(
                          context,
                          title: isVendorRental ? 'Void Hire-In' : 'Void PO',
                          message: isVendorRental
                              ? 'Cancel this supplier rental?'
                              : 'Cancel this purchase and reverse inventory?',
                          confirmLabel: 'Void',
                        );
                        if (ok) {
                          try {
                            await DatabaseHelper.cancelPurchaseOrder(po['id'] as int);
                            onReload?.call();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
                            }
                          }
                        }
                      }
                    },
                    itemBuilder: (_) {
                      final l10n = AppLocalizations.of(context);
                      return [
                        if (phone.trim().isNotEmpty || phone2.trim().isNotEmpty)
                          PopupMenuItem(value: 'call', child: Row(children: [const Icon(Icons.phone_outlined, size: 18, color: Colors.green), const SizedBox(width: 8), Text(l10n.menuCall, style: const TextStyle(color: Colors.green))])),
                        if (widget.showSupplierName && supplierName.trim().isNotEmpty && supplierName != 'Unknown Supplier')
                          PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.domain_outlined, size: 18, color: cs.primary), const SizedBox(width: 8), Text(l10n.menuSupplierProfile, style: TextStyle(color: cs.primary))])),
                        if (!isCancelled) PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit_outlined, size: 18), const SizedBox(width: 8), Flexible(child: Text(isVendorRental ? l10n.menuEditHireIn : l10n.menuEditPo, overflow: TextOverflow.ellipsis))])),
                        if (onViewPayments != null && !isReceived && !isCancelled) AppUI.ledgerMenuItem(context),
                        PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 18, color: cs.primary), const SizedBox(width: 8), Flexible(child: Text(isVendorRental ? (isReceived ? l10n.menuRentalBillPdf : l10n.menuHireInPdf) : (isReceived ? l10n.menuVendorBillPdf : l10n.menuPoPdf), style: TextStyle(color: cs.primary), overflow: TextOverflow.ellipsis))])),
                        PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Flexible(child: Text(attachmentCount > 0 ? '${l10n.menuAttachments} ($attachmentCount)' : l10n.menuAttachments, overflow: TextOverflow.ellipsis))])),
                        if (!isCancelled) PopupMenuItem(value: 'cancel', child: Row(children: [const Icon(Icons.cancel_outlined, size: 18, color: Colors.orange), const SizedBox(width: 8), Flexible(child: Text(isVendorRental ? l10n.menuCancelHireIn : l10n.menuCancelPo, style: const TextStyle(color: Colors.orange), overflow: TextOverflow.ellipsis))])),
                      ];
                    },
                    child: const Align(alignment: Alignment.centerRight, child: Icon(Icons.more_vert, size: 20)),
                  ),
                ),
              ],
            ),
            Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Wrap(
              spacing: 4,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppUI.copyableInline(
                  context,
                  text: poNum.isNotEmpty ? poNum : 'PO-#$poId',
                  copyValue: poNum.isNotEmpty ? poNum : 'PO-#$poId',
                  copyLabel: 'PO No.',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: cs.primary),
                ),
                if (billNum.isNotEmpty)
                  AppUI.copyableInline(
                    context,
                    text: 'ref $billNum',
                    copyValue: billNum,
                    copyLabel: 'Supplier Bill No.',
                    style: TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
              ],
            )),
            Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Text.rich(TextSpan(style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color), children: [
              TextSpan(text: isVendorRental ? 'Hire Start: $date' : 'Date: $date'),
              if (isVendorRental && !isCancelled) ...[
                const TextSpan(text: '  •  '),
                TextSpan(
                  text: '${eff.dayCount} days',
                  style: kTabularStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: (!isReceived && isOverdueDelivery) ? Colors.orange : Colors.purple,
                  ),
                ),
              ],
              if (!isReceived && expectedDeliveryDate.isNotEmpty) ...[
                const TextSpan(text: '  •  '),
                TextSpan(
                  text: 'Due: ${DatabaseHelper.formatDateString(expectedDeliveryDate)}',
                  style: TextStyle(fontWeight: FontWeight.w600, color: isOverdueDelivery ? Colors.orange : (isDueToday ? Colors.amber : Theme.of(context).textTheme.bodySmall?.color)),
                ),
              ] else if (isReceived && !isCancelled && (po['dueDate'] as String? ?? '').trim().isNotEmpty) ...[
                const TextSpan(text: '  •  '),
                () {
                  final poDueStr = (po['dueDate'] as String).trim();
                  final poDueDt = DateTime.tryParse(poDueStr);
                  final poDuePure = poDueDt != null ? DateTime(poDueDt.year, poDueDt.month, poDueDt.day) : null;
                  final isBillPastDue = poDuePure != null && !isSettled && balance > 0.01 && todayPure.isAfter(poDuePure);
                  return TextSpan(
                    text: 'Due: ${DatabaseHelper.formatDateString(poDueStr)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isBillPastDue ? Colors.redAccent : Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  );
                }(),
              ],
            ]), overflow: TextOverflow.ellipsis)),
            divider,
            if (itemWidgets.isNotEmpty) ...itemWidgets,
            Builder(builder: (context) {
              final String summaryText;
              if (isVendorRental && !isReceived && !isCancelled) {
                final basePart = eff.isDayZero
                    ? 'Day 0 (${formatMoney(0)})'
                    : 'Est: ${formatMoney(eff.grandTotal)}';
                final paidTotal = initialAdvance + laterPaid;
                final advPart = paidTotal > 0
                    ? ' • Adv: ${formatMoney(paidTotal)}'
                    : (totalRefunds > 0 ? ' • Ref: ${formatMoney(totalRefunds)}' : '');
                summaryText = '$basePart$advPart';
              } else if (isCancelled) {
                final paidTotal = initialAdvance + laterPaid;
                summaryText = 'Voided / Cancelled${totalRefunds > 0 ? ' • Refund: ${formatMoney(totalRefunds)}' : (paidTotal > 0 ? ' • Paid: ${formatMoney(paidTotal)}' : '')}';
              } else {
                final paidTotal = initialAdvance + laterPaid;
                final dnSummaryLabel = dnRows.length == 1 && dnRows.first.noteNumber.isNotEmpty ? dnRows.first.noteNumber : 'DN';
                final l10n = AppLocalizations.of(context);
                final parts = <String>[
                  '${l10n.finTotal}: ${formatMoney(eff.grandTotal)}',
                  if (paidTotal > 0) '${l10n.finPaid}: ${formatMoney(paidTotal)}',
                  if (dnApplied > 0.009) '$dnSummaryLabel: -${formatMoney(dnApplied)}',
                  if (discount > 0) 'Disc: -${formatMoney(discount)}',
                ];
                summaryText = parts.join(' • ');
              }

              List<Widget> buildDnRows() {
                if (dnRows.isNotEmpty) {
                  return dnRows.map((dn) {
                    final label = dn.noteNumber.isNotEmpty ? dn.noteNumber : 'DN Applied';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1.5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppUI.copyableInline(
                            context,
                            text: '$label:',
                            copyValue: dn.noteNumber,
                            copyLabel: 'Debit Note No.',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          Text('- ${formatMoney(dn.amount)}', style: kTabularStyle.copyWith(fontSize: 12.5)),
                        ],
                      ),
                    );
                  }).toList();
                }
                if (dnApplied > 0.009) return [AppUI.finRow('DN Applied:', '- ${formatMoney(dnApplied)}')];
                return const [];
              }

              final l10n = AppLocalizations.of(context);
              return AppUI.orderBreakdownSection(
                context,
                expandable: canExpand,
                isExpanded: _expanded,
                summaryText: summaryText,
                notes: notes,
                hasNoteHint: notes.isNotEmpty,
                breakdownChildren: [
                  if (isVendorRental && !isReceived && !isCancelled) ...[
                    AppUI.finRow(l10n.finEstimatedHire, formatMoney(eff.grandTotal), bold: true),
                    if (taxAmount > 0) AppUI.finRow(l10n.finIncludesEstTax, formatMoney(taxAmount), color: Theme.of(context).textTheme.bodySmall?.color),
                    ...buildDnRows(),
                    if (initialAdvance > 0) AppUI.finRow(l10n.finAdvanceSecurity, '- ${formatMoney(initialAdvance)}'),
                    if (laterPaid > 0) AppUI.finRow(l10n.finPayments, '- ${formatMoney(laterPaid)}'),
                    if (totalRefunds > 0) AppUI.finRow(l10n.finRefundsRcvd, '+ ${formatMoney(totalRefunds)}', color: Colors.orange),
                  ] else ...[
                    AppUI.finRow(isVendorRental ? l10n.finHireSubtotal : l10n.finTotalBilled, formatMoney(subtotal), strike: isCancelled),
                    if (penalty > 0) AppUI.finRow(l10n.finPenalty, '+ ${formatMoney(penalty)}', color: Colors.redAccent),
                    if (taxAmount > 0) AppUI.finRow(l10n.finTotalTax, '+ ${formatMoney(taxAmount)}'),
                    if (discount > 0) AppUI.finRow(l10n.finDeductionDiscount, '- ${formatMoney(discount)}'),
                    ...buildDnRows(),
                    if (roundOff < -0.005) AppUI.finRow(l10n.finShortAdj, '- ${formatMoney(-roundOff)}'),
                    if (roundOff > 0.005) AppUI.finRow(l10n.finOverAdj, '+ ${formatMoney(roundOff)}'),
                    if (initialAdvance > 0) AppUI.finRow(l10n.finAdvanceSecurity, '- ${formatMoney(initialAdvance)}'),
                    if (laterPaid > 0) AppUI.finRow(l10n.finPayments, '- ${formatMoney(laterPaid)}'),
                    if (totalRefunds > 0) AppUI.finRow(l10n.finRefundsRcvd, '+ ${formatMoney(totalRefunds)}', color: Colors.orange),
                  ],
                ],
              );
            }),
            SizedBox(height: compact ? 6 : 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    isCancelled
                        ? (balance < -0.01
                            ? '${AppLocalizations.of(context).finRefundPending} ${formatMoney(balance, absolute: true)}'
                            : AppLocalizations.of(context).finVoidedCancelled)
                        : (!isReceived
                            ? '${AppLocalizations.of(context).finCurrentBalance} ${formatMoney(balance)}'
                            : (isSettled ? AppLocalizations.of(context).finBalanceCleared : '${AppLocalizations.of(context).finFinalBalance} ${formatMoney(balance)}')),
                    style: kTabularStyle.copyWith(
                      color: isCancelled
                          ? (balance < -0.01 ? Colors.green : Colors.grey)
                          : (isSettled ? Colors.grey : (balance > 0 ? Colors.redAccent : Colors.green)),
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 13 : 13.5,
                    ),
                  ),
                ),
                if (!isReceived && !isCancelled) ...[
                  const SizedBox(width: 10),
                  AppUI.cardActionButton(
                    context,
                    icon: Icons.check_circle_outline,
                    label: isVendorRental ? 'Return' : 'Receive',
                    color: isVendorRental ? Colors.purple : Colors.blue,
                    onPressed: () => TransactionDialogs.handlePOReceipt(context, po, parsedItems, () => onReload?.call()),
                  ),
                ] else if (onViewPayments != null) ...[
                  const SizedBox(width: 10),
                  AppUI.cardActionButton(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'View Ledger',
                    color: cs.primary,
                    onPressed: onViewPayments,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

// ========Universal Search Bar========
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onClear;
  final ValueChanged<String> onChanged;
  final EdgeInsetsGeometry? padding;
  final String? filterValue;
  final List<String>? filterOptions;
  final ValueChanged<String>? onFilterChanged;
  final String? sortValue;
  final List<String>? sortOptions;
  final ValueChanged<String>? onSortChanged;

  const _SearchBar({
    required this.controller,
    required this.hint,
    required this.onClear,
    required this.onChanged,
    this.padding,
    this.filterValue,
    this.filterOptions,
    this.onFilterChanged,
    this.sortValue,
    this.sortOptions,
    this.onSortChanged,
  });

  Widget _menuButton({
    required BuildContext context,
    required IconData icon,
    required String tooltip,
    required String value,
    required List<String> options,
    required ValueChanged<String> onSelected,
  }) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    String localizeOpt(String o) => switch (o) {
          'All' => l10n.optAll,
          'All Active' => l10n.optAllActive,
          'Rentals Only' => l10n.optRentalsOnly,
          'Pending Delivery' => l10n.optPendingDelivery,
          'Direct Sales Only' => l10n.optDirectSalesOnly,
          'Settled / Closed' => l10n.optSettledClosed,
          'Outstanding / Open' => l10n.optOutstandingOpen,
          'Cancelled' => l10n.optCancelled,
          'Amount Due' => l10n.optAmountDue,
          'Refund Due' => l10n.optRefundDue,
          'Payment' => l10n.optPayment,
          'Refund' => l10n.optRefund,
          'Rental' => l10n.optRental,
          'Sale' => l10n.optSale,
          'Date (Newest)' => l10n.optDateNewest,
          'Date (Oldest)' => l10n.optDateOldest,
          'Highest Balance' => l10n.optHighestBalance,
          _ => o,
        };
    final isFiltered = options.isNotEmpty && value != options.first;
    return PopupMenuButton<String>(
      tooltip: tooltip,
      initialValue: value,
      onSelected: onSelected,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: isFiltered ? cs.primary : null),
          if (isFiltered)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
      itemBuilder: (_) => options
          .map((o) => PopupMenuItem(
                value: o,
                child: Row(
                  children: [
                    Icon(value == o ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: cs.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        localizeOpt(o),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: cs.onSurface, fontWeight: value == o ? FontWeight.w600 : FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final hasActions = controller.text.isNotEmpty ||
        (filterOptions != null && filterValue != null && onFilterChanged != null) ||
        (sortOptions != null && sortValue != null && onSortChanged != null);
    return Padding(
      padding: padding ?? EdgeInsets.fromLTRB(s.isCompact ? 10 : 12, s.isCompact ? 8 : 12, s.isCompact ? 10 : 12, 0),
      child: Semantics(
        label: hint,
        textField: true,
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: hasActions
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.text.isNotEmpty)
                      IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: l10n.searchTooltipClear, onPressed: onClear),
                    if (filterOptions != null && filterValue != null && onFilterChanged != null)
                      _menuButton(
                        context: context,
                        icon: Icons.filter_alt,
                        tooltip: l10n.searchTooltipFilter,
                        value: filterValue!,
                        options: filterOptions!,
                        onSelected: onFilterChanged!,
                      ),
                    if (sortOptions != null && sortValue != null && onSortChanged != null)
                      _menuButton(
                        context: context,
                        icon: Icons.filter_list,
                        tooltip: l10n.searchTooltipSort,
                        value: sortValue!,
                        options: sortOptions!,
                        onSelected: onSortChanged!,
                      ),
                  ],
                )
              : null,
        ),
        onChanged: onChanged,
      ),
      ),
    );
  }
}

// ======== Universal Transaction Dialogs (Optimization Layer) ========
class TransactionDialogs {
  static Future<void> settle(BuildContext context, RentalGroup g, VoidCallback onSuccess) =>
      settleTransaction(context, isVendor: false, group: g, onSuccess: onSuccess);

  static Future<void> settlePO(BuildContext context, Map<String, dynamic> po, VoidCallback onSuccess) =>
      settleTransaction(context, isVendor: true, po: po, onSuccess: onSuccess);

  static Future<void> settleTransaction(
    BuildContext context, {
    required bool isVendor,
    RentalGroup? group,
    Map<String, dynamic>? po,
    required VoidCallback onSuccess,
  }) async {
    assert(isVendor ? po != null : group != null);
    final double signedBal = isVendor
        ? DatabaseHelper.poBalance(po!)
        : group!.balance;
    final bool isRefund = signedBal < 0;
    final double absBal = signedBal.abs();
    final double baseForPct = isVendor
        ? ((po!['grandTotal'] as num?)?.toDouble() ?? absBal)
        : group!.grandTotal;
    final double tol = appSettingsNotifier.paymentTolerance;

    final payC = TextEditingController(text: absBal.toStringAsFixed(2));
    final discC = TextEditingController();
    final refC = TextEditingController();
    final methodOptions = availablePaymentMethods();
    String method = methodOptions.first, discType = 'None';
    bool isBadDebt = false;
    bool autoClearTolerance = true;
    DateTime payDate = DateTime.now();
    final stagedAttachments = <({String name, Uint8List bytes})>[];

    final l10nSettle = AppLocalizations.of(context);
    final title = isVendor
        ? (isRefund ? l10nSettle.payRecordSupplierRefund : l10nSettle.payRecordSupplierPayment)
        : (isRefund ? l10nSettle.payRecordRefund : l10nSettle.payRecordPayment);

    await AppUI.showFormDialog(context, title: title, onSave: () async {
      final amt = double.tryParse(payC.text.trim()) ?? 0.0;
      final dVal = double.tryParse(discC.text.trim()) ?? 0.0;
      final double disc = (isBadDebt || isRefund)
          ? 0.0
          : (discType == 'Percentage'
                  ? (baseForPct * (dVal / 100.0))
                  : (discType == 'Flat' ? dVal : 0.0))
              .clamp(0.0, absBal);

      final double signedDiff = (amt + disc) - absBal;
      double roundOffAmt = 0.0;
      if (!isBadDebt && !isRefund && tol > 0 && amt > 0.0001 && signedDiff.abs() > 0.01 && signedDiff.abs() <= tol + 0.0001) {
        if (autoClearTolerance) {
          roundOffAmt = signedDiff;
        }
      }

      if ((isBadDebt || isRefund) && (amt + disc > absBal + 0.01)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10nSettle.payTotalExceedsBalance)));
        }
        throw Exception('Validation Error');
      }
      if (amt <= 0.0001 && disc <= 0.0001) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10nSettle.payEnterValidAmountOrDisc)));
        }
        throw Exception('Validation Error');
      }

      final bool isFull = (isBadDebt || isRefund)
          ? (amt >= absBal - 0.01)
          : (((amt + disc) - (absBal + roundOffAmt)).abs() <= 0.01);
      final double excessOverpay = (!isBadDebt && !isRefund && roundOffAmt.abs() <= 0.0001 && signedDiff > 0.01) ? signedDiff : 0.0;
      final refNo = refC.text.trim();
      final isoDt = DatabaseHelper.isoDate(payDate);

      try {
        int attSaved = 0;
        if (isVendor) {
          final finalAmount = isRefund ? -amt : amt;
          final logId = await DatabaseHelper.recordPOPayment(
            po!['id'] as int,
            finalAmount,
            method,
            isoDt,
            po['poNumber'] as String? ?? '',
            po['supplierName'] as String? ?? '',
            discountAmount: isRefund ? 0.0 : disc,
            roundOff: isRefund ? 0.0 : roundOffAmt,
            referenceNo: refNo,
          );
          if (logId != null && stagedAttachments.isNotEmpty) {
            for (final f in stagedAttachments) {
              try {
                await DatabaseHelper.saveVerifiedAttachment(
                  entityType: 'vendor_payment_log',
                  entityId: logId,
                  originalName: f.name,
                  bytes: f.bytes,
                );
                attSaved++;
              } catch (e) {
                debugPrint('Failed to save vendor payment proof ${f.name}: $e');
              }
            }
          }
          if (context.mounted) {
            final attSuffix = attSaved > 0 ? ' ($attSaved proof${attSaved == 1 ? '' : 's'})' : '';
            final msg = isRefund
                ? 'Supplier refund recorded'
                : (excessOverpay > 0.01
                    ? 'Overpayment recorded — Refund Due: ${formatMoney(excessOverpay)}'
                    : (isFull ? 'Supplier bill settled fully' : 'Partial supplier payment recorded'));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$msg$attSuffix.')));
          }
        } else if (isBadDebt) {
          await DatabaseHelper.writeOffBadDebt(
            group!.items.first['id'] as int,
            amt,
            isFull ? group.items.map((i) => i['id'] as int).toList() : [],
          );
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(isFull ? 'Debt written off.' : 'Partial bad debt recorded.')),
            );
          }
        } else {
          final logId = await DatabaseHelper.addPaymentToRentalGroup(
            group!.items.first['id'] as int,
            isRefund ? -amt : amt,
            isFull,
            group.items.map((i) => i['id'] as int).toList(),
            paymentMethod: method,
            discountAmount: disc,
            roundOff: isRefund ? 0.0 : roundOffAmt,
            paidAt: isoDt,
            referenceNo: refNo,
          );
          if (logId != null && stagedAttachments.isNotEmpty) {
            for (final f in stagedAttachments) {
              try {
                await DatabaseHelper.saveVerifiedAttachment(
                  entityType: 'payment_log',
                  entityId: logId,
                  originalName: f.name,
                  bytes: f.bytes,
                );
                attSaved++;
              } catch (e) {
                debugPrint('Failed to save payment proof ${f.name}: $e');
              }
            }
          }
          if (context.mounted) {
            final attSuffix = attSaved > 0 ? ' ($attSaved proof${attSaved == 1 ? '' : 's'})' : '';
            final msg = isRefund
                ? 'Refund recorded'
                : (excessOverpay > 0.01
                    ? 'Overpayment recorded — Refund Due: ${formatMoney(excessOverpay)}'
                    : (isFull ? 'Settled fully' : 'Partial recorded'));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$msg$attSuffix.')));
          }
        }
        onSuccess();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Settlement failed: $e')));
        }
        rethrow;
      }
    }, children: [
      StatefulBuilder(builder: (ctx, setSt) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        final enteredAmt = double.tryParse(payC.text.trim()) ?? 0.0;
        final enteredD = double.tryParse(discC.text.trim()) ?? 0.0;
        final manualDisc = (isBadDebt || isRefund)
            ? 0.0
            : (discType == 'Percentage'
                    ? (baseForPct * (enteredD / 100.0))
                    : (discType == 'Flat' ? enteredD : 0.0))
                .clamp(0.0, absBal);
        final double signedDiff = (enteredAmt + manualDisc) - absBal;
        final bool isTolEligible = !isBadDebt &&
            !isRefund &&
            tol > 0 &&
            enteredAmt > 0.0001 &&
            signedDiff.abs() > 0.01 &&
            signedDiff.abs() <= tol + 0.0001;
        final bool isOverTol = signedDiff > 0.01;
        final bool isExcessOverpay = !isBadDebt && !isRefund && enteredAmt > 0.0001 && signedDiff > tol + 0.0001;
        final double roundCashTarget = tol >= 0.50 ? absBal.roundToDouble() : absBal.floorToDouble();

        final bool isFullAmt = (enteredAmt - absBal).abs() < 0.01;
        final bool isHalfAmt = (enteredAmt - (absBal * 0.5)).abs() < 0.01;
        final bool isRoundAmt = (enteredAmt - roundCashTarget).abs() < 0.01 && (roundCashTarget - absBal).abs() >= 0.01;

        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            isRefund
                ? (isVendor ? 'Refund Due from Supplier: ${formatMoney(absBal)}' : 'Refund Due: ${formatMoney(absBal)}')
                : (isVendor ? 'Amount Due to Supplier: ${formatMoney(absBal)}' : 'Total Remaining: ${formatMoney(absBal)}'),
            style: kTabularStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              ActionChip(
                label: Text('Full Bal', style: TextStyle(fontSize: 11.5, fontWeight: isFullAmt ? FontWeight.bold : FontWeight.w500, color: isFullAmt ? cs.primary : null)),
                side: isFullAmt ? BorderSide(color: cs.primary) : null,
                padding: EdgeInsets.zero,
                onPressed: () { payC.text = absBal.toStringAsFixed(2); setSt(() {}); },
              ),
              ActionChip(
                label: Text('50%', style: TextStyle(fontSize: 11.5, fontWeight: isHalfAmt ? FontWeight.bold : FontWeight.w500, color: isHalfAmt ? cs.primary : null)),
                side: isHalfAmt ? BorderSide(color: cs.primary) : null,
                padding: EdgeInsets.zero,
                onPressed: () { payC.text = (absBal * 0.5).toStringAsFixed(2); setSt(() {}); },
              ),
              ActionChip(
                label: Text('Round Cash', style: TextStyle(fontSize: 11.5, fontWeight: isRoundAmt ? FontWeight.bold : FontWeight.w500, color: isRoundAmt ? cs.primary : null)),
                side: isRoundAmt ? BorderSide(color: cs.primary) : null,
                padding: EdgeInsets.zero,
                onPressed: () { payC.text = roundCashTarget.toStringAsFixed(2); setSt(() {}); },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: payC,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: AppUI.inputDecoration(isRefund ? 'Amount Refunded ($curr)' : 'Amount Paid ($curr)'),
            onChanged: (_) => setSt(() {}),
            validator: (v) => (double.tryParse(v ?? '') ?? -1) < 0 ? 'Invalid' : null,
          ),
          const SizedBox(height: 12),
          if (isTolEligible) ...[
            AppUI.accentCard(
              ctx,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              accentColor: isOverTol ? Colors.teal : Colors.green,
              tintColor: isOverTol ? Colors.teal : Colors.green,
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: autoClearTolerance,
                onChanged: (v) => setSt(() => autoClearTolerance = v ?? true),
                title: Text(
                  isOverTol
                      ? 'Auto-clear overpayment (+${formatMoney(signedDiff)})'
                      : 'Auto-clear shortfall (-${formatMoney(-signedDiff)})',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Within ±${formatMoney(tol)} tolerance — marks ${isVendor ? 'bill' : 'invoice'} settled via round-off.',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
          if (isExcessOverpay) ...[
            AppUI.accentCard(
              ctx,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              accentColor: Colors.orange,
              tintColor: Colors.orange,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.warning_amber_rounded, size: 17, color: Colors.orange),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Overpayment of ${formatMoney(signedDiff)} exceeds ${tol > 0 ? formatMoney(tol) : 'configured'} tolerance — ${isVendor ? 'PO' : 'invoice'} will remain open as Refund Due.',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!isBadDebt) ...[
            AppUI.buildMethodDateRow(
              ctx,
              method: method,
              methodOptions: methodOptions,
              onMethodChanged: (v) => setSt(() => method = v),
              payDate: payDate,
              onDateChanged: (p) => setSt(() => payDate = p),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: refC,
              decoration: AppUI.inputDecoration('Ref / UTR / Cheque # (Opt.)'),
            ),
            if (enteredAmt > 0.0001 || manualDisc > 0.0001) ...[
              const SizedBox(height: 10),
              AppUI.buildStagedAttachmentsRow(
                ctx,
                attachments: stagedAttachments,
                emptyLabel: 'Attach Payment Proof',
                onAdd: () async {
                  final added = await AppUI.pickStagedAttachments();
                  if (added.isNotEmpty) setSt(() => stagedAttachments.addAll(added));
                },
                onRemove: (i) => setSt(() => stagedAttachments.removeAt(i)),
              ),
            ],
          ],
          if (!isVendor && !isRefund) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(ctx).payWriteOffBadDebt, style: const TextStyle(color: Colors.red)),
              subtitle: Text(AppLocalizations.of(ctx).payCustomerDefaulted),
              value: isBadDebt,
              activeThumbColor: Colors.red,
              onChanged: (v) => setSt(() {
                isBadDebt = v;
                if (v) {
                  discType = 'None';
                  stagedAttachments.clear();
                }
              }),
            ),
          ],
          if (!isBadDebt && !isRefund) ...[
            SizedBox(height: s.isCompact ? 12 : 14),
            DropdownButtonFormField<String>(
              initialValue: discType,
              isExpanded: true,
              decoration: AppUI.inputDecoration(isVendor ? 'Supplier Discount / Allowance' : 'Discount'),
              items: const [
                DropdownMenuItem(value: 'None', child: Text('None')),
                DropdownMenuItem(value: 'Flat', child: Text('Flat Rate')),
                DropdownMenuItem(value: 'Percentage', child: Text('Percentage (%)')),
              ],
              onChanged: (v) => setSt(() => discType = v!),
            ),
            if (discType != 'None')
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextFormField(
                  controller: discC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: AppUI.inputDecoration(discType == 'Percentage' ? 'Discount %' : 'Discount ($curr)'),
                  onChanged: (_) => setSt(() {}),
                ),
              ),
          ],
        ]);
      })
    ]);
    AppUI.disposeAfterDialog([payC, discC, refC]);
  }

  static Future<void> settleBulk(
    BuildContext context, {
    required bool isVendor,
    required String partyName,
    required List<dynamic> openDocs,
    required VoidCallback onSuccess,
  }) async {
    final targetType = isVendor ? 'purchase_order' : 'order';
    final side = isVendor ? 'AP' : 'AR';
    final allocMap = await DatabaseHelper.getAllocatedCreditByTarget(targetType);
    final allPartyNotes = await DatabaseHelper.getCreditDebitNotes(side: side);
    final pendingByDoc = <int, double>{};
    final openCredits = <Map<String, dynamic>>[];
    final partyNorm = partyName.trim().toLowerCase();
    for (final n in allPartyNotes) {
      final srcId = n['sourceDocId'] as int?;
      final nStatus = (n['status'] as String?) ?? '';
      if (nStatus == 'pending' && srcId != null) {
        pendingByDoc[srcId] = (pendingByDoc[srcId] ?? 0.0) + ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
      } else if (nStatus == 'issued' &&
          ((n['availableCredit'] as num?)?.toDouble() ?? 0.0) > 0.01 &&
          ((n['partyName'] as String?) ?? '').trim().toLowerCase() == partyNorm) {
        openCredits.add(n);
      }
    }

    final rows = <Map<String, dynamic>>[];
    for (final d in openDocs) {
      if (isVendor) {
        final po = d as Map<String, dynamic>;
        if ((po['isCancelled'] as int? ?? 0) == 1) continue;
        final poId = po['id'] as int;
        final applied = allocMap[poId] ?? 0.0;
        final bal = (DatabaseHelper.poBalance(po) - applied).clamp(0.0, double.infinity);
        if (bal <= 0.01) continue;
        rows.add({
          'isCredit': false,
          'poId': poId,
          'targetDocId': poId,
          'docLabel': (po['billNumber'] as String? ?? '').isNotEmpty
              ? po['billNumber'] as String
              : ((po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-#$poId'),
          'docDate': po['orderDate'] as String? ?? '',
          'bal': bal,
          'cnApplied': applied,
          'pendingClaim': pendingByDoc[poId] ?? 0.0,
          'selected': false,
          'ctrl': TextEditingController(text: '0.00'),
        });
      } else {
        final g = d as RentalGroup;
        if (g.isCancelled || g.isSettled || !g.isFullyReturned) continue;
        final ordId = g.orderId;
        final applied = ordId != null ? (allocMap[ordId] ?? 0.0) : 0.0;
        final bal = (g.balance - applied).clamp(0.0, double.infinity);
        if (bal <= 0.01) continue;
        final label = g.invoiceNumber.isNotEmpty
            ? g.invoiceNumber
            : (g.proformaNumber.isNotEmpty ? g.proformaNumber : 'ORD-${g.orderId ?? g.items.first['id']}');
        rows.add({
          'isCredit': false,
          'firstId': g.items.first['id'] as int,
          'allIds': g.items.map((i) => i['id'] as int).toList(),
          'targetDocId': ordId ?? -1,
          'docLabel': label,
          'docDate': g.checkoutDate,
          'bal': bal,
          'cnApplied': applied,
          'pendingClaim': ordId != null ? (pendingByDoc[ordId] ?? 0.0) : 0.0,
          'selected': false,
          'ctrl': TextEditingController(text: '0.00'),
        });
      }
    }

    // Add open Credit Notes / Debit Notes into rows list alongside invoices
    for (final c in openCredits) {
      final avail = (c['availableCredit'] as num?)?.toDouble() ?? 0.0;
      if (avail <= 0.01) continue;
      final noteNo = (c['noteNumber'] as String? ?? '').trim();
      rows.add({
        'isCredit': true,
        'noteId': c['id'] as int,
        'docLabel': noteNo.isNotEmpty ? noteNo : (isVendor ? 'OPEN DEBIT NOTE' : 'OPEN CREDIT NOTE'),
        'docDate': (c['issueDate'] as String? ?? '').trim(),
        'bal': avail,
        'selected': false,
        'ctrl': TextEditingController(text: '0.00'),
      });
    }

    if (rows.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No open payable balances found for this party.')));
      }
      return;
    }

    // Oldest-first FIFO ordering
    rows.sort((a, b) => (a['docDate'] as String).compareTo(b['docDate'] as String));

    final double tol = appSettingsNotifier.paymentTolerance;
    final lumpC = TextEditingController();
    final refC = TextEditingController();
    final methodOptions = availablePaymentMethods();
    String method = methodOptions.first;
    DateTime payDate = DateTime.now();
    bool autoClearTolerance = true;
    bool lumpManuallyEdited = false;
    final stagedAttachments = <({String name, Uint8List bytes})>[];

    int selectedInvoiceCount() => rows.where((r) => !(r['isCredit'] as bool? ?? false) && (r['selected'] as bool)).length;
    int selectedCount() => rows.where((r) => r['selected'] as bool).length;

    double selectedTotalDue() => rows
        .where((r) => !(r['isCredit'] as bool? ?? false) && (r['selected'] as bool))
        .fold(0.0, (s, r) => s + ((r['bal'] as num?)?.toDouble() ?? 0.0));

    double selectedTotalCredit() => rows
        .where((r) => (r['isCredit'] as bool? ?? false) && (r['selected'] as bool))
        .fold(0.0, (s, r) => s + ((r['bal'] as num?)?.toDouble() ?? 0.0));

    double selectedAllocatedSum() => rows
        .where((r) => !(r['isCredit'] as bool? ?? false) && (r['selected'] as bool))
        .fold(
          0.0,
          (s, r) => s + (double.tryParse((r['ctrl'] as TextEditingController).text.trim()) ?? 0.0),
        );

    void applyFifoToSelected(double lump) {
      double rem = lump < 0 ? 0.0 : lump;
      final selectedIndices = <int>[];
      for (int i = 0; i < rows.length; i++) {
        if (rows[i]['isCredit'] as bool? ?? false) continue;
        if (rows[i]['selected'] as bool) {
          selectedIndices.add(i);
        } else {
          (rows[i]['ctrl'] as TextEditingController).text = '0.00';
        }
      }
      for (int k = 0; k < selectedIndices.length; k++) {
        final r = rows[selectedIndices[k]];
        final ctrl = r['ctrl'] as TextEditingController;
        final bal = (r['bal'] as num?)?.toDouble() ?? 0.0;
        final isLastSelected = k == selectedIndices.length - 1;
        final double alloc = isLastSelected ? rem : (rem >= bal ? bal : rem);
        ctrl.text = alloc > 0.0001 ? alloc.toStringAsFixed(2) : '0.00';
        rem = (rem - alloc).clamp(0.0, double.infinity);
      }
    }

    void updateAutoLumpSum() {
      if (!lumpManuallyEdited) {
        final netCash = (selectedAllocatedSum() - selectedTotalCredit()).clamp(0.0, double.infinity);
        lumpC.text = selectedInvoiceCount() == 0 ? '' : netCash.toStringAsFixed(2);
      }
    }

    void toggleRow(int idx, bool checked) {
      rows[idx]['selected'] = checked;
      final ctrl = rows[idx]['ctrl'] as TextEditingController;
      if (!checked) {
        ctrl.text = '0.00';
      } else {
        ctrl.text = ((rows[idx]['bal'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2);
      }
      if (lumpManuallyEdited) {
        final typed = double.tryParse(lumpC.text.trim()) ?? 0.0;
        applyFifoToSelected(typed);
      } else {
        updateAutoLumpSum();
      }
    }

    void toggleSelectAll(bool selectAll) {
      for (final r in rows) {
        r['selected'] = selectAll;
        final ctrl = r['ctrl'] as TextEditingController;
        if (!selectAll) {
          ctrl.text = '0.00';
        } else {
          ctrl.text = ((r['bal'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2);
        }
      }
      if (lumpManuallyEdited) {
        final typed = double.tryParse(lumpC.text.trim()) ?? 0.0;
        applyFifoToSelected(typed);
      } else {
        updateAutoLumpSum();
      }
    }

    ({int? tailIdx, double signedDiff}) findToleranceTarget() {
      if (tol <= 0) return (tailIdx: null, signedDiff: 0.0);
      int? candidateIdx;
      double candidateDiff = 0.0;
      for (int i = 0; i < rows.length; i++) {
        if (rows[i]['isCredit'] as bool? ?? false) continue;
        if (!(rows[i]['selected'] as bool)) continue;
        final bal = rows[i]['bal'] as double;
        final paid = double.tryParse((rows[i]['ctrl'] as TextEditingController).text.trim()) ?? 0.0;
        final diff = paid - bal;
        if (paid > 0.0001 && diff.abs() > 0.01 && diff.abs() <= tol + 0.0001) {
          candidateIdx = i;
          candidateDiff = diff;
        }
      }
      return (tailIdx: candidateIdx, signedDiff: candidateDiff);
    }

    final formKey = GlobalKey<FormState>();
    if (!context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;

        return PopScope(
          onPopInvokedWithResult: (_, __) => FocusManager.instance.primaryFocus?.unfocus(),
          child: StatefulBuilder(builder: (bCtx, setSt) {
            final tolTarget = findToleranceTarget();
            final selCount = selectedCount();
            final selInvoiceCount = selectedInvoiceCount();
            final selDue = selectedTotalDue();
            final selCredit = selectedTotalCredit();
            final allSelected = selCount == rows.length;
            final typedLump = double.tryParse(lumpC.text.trim()) ?? 0.0;
            double totalPaid = 0.0;
            double totalExcessOverpay = 0.0;
            int settledCount = 0;
            for (int i = 0; i < rows.length; i++) {
              if (rows[i]['isCredit'] as bool? ?? false) continue;
              if (!(rows[i]['selected'] as bool)) continue;
              final bal = rows[i]['bal'] as double;
              final paid = double.tryParse((rows[i]['ctrl'] as TextEditingController).text.trim()) ?? 0.0;
              final ro = (autoClearTolerance && tolTarget.tailIdx == i) ? tolTarget.signedDiff : 0.0;
              totalPaid += paid;
              if ((paid - (bal + ro)).abs() <= 0.01) {
                settledCount++;
              } else if ((paid - (bal + ro)) > 0.01) {
                totalExcessOverpay += (paid - bal);
              }
            }
            final double allocDiff = lumpManuallyEdited ? (typedLump - totalPaid) : 0.0;
            final bool hasMismatch = lumpManuallyEdited && selInvoiceCount > 0 && allocDiff.abs() > 0.01;
            final double roundCashSel = tol >= 0.50 ? selDue.roundToDouble() : selDue.floorToDouble();
            final bool isFullSelAmt = selDue > 0.01 && (typedLump - selDue).abs() < 0.01;
            final bool isHalfSelAmt = selDue > 0.01 && (typedLump - (selDue * 0.5)).abs() < 0.01;
            final bool isRoundSelAmt = selDue > 0.01 && (typedLump - roundCashSel).abs() < 0.01 && (roundCashSel - selDue).abs() >= 0.01;

            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: SafeArea(
                top: false,
                child: Container(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.90),
                  padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapMd),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(isVendor ? Icons.payments_outlined : Icons.account_balance_wallet_outlined, color: cs.primary),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isVendor ? 'Bulk Pay Supplier (A/P)' : 'Bulk Settle Customer (A/R)',
                                    style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    partyName,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(ctx).textTheme.bodyMedium?.color),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Builder(builder: (_) {
                                    final invTotal = rows.where((r) => !(r['isCredit'] as bool? ?? false)).fold(0.0, (s, r) => s + (r['bal'] as double));
                                    final credTotal = rows.where((r) => (r['isCredit'] as bool? ?? false)).fold(0.0, (s, r) => s + (r['bal'] as double));
                                    final netDue = (invTotal - credTotal).clamp(0.0, double.infinity);
                                    return Text(
                                      '${rows.length} open ${isVendor ? 'docs' : 'documents'}  •  Net Due: ${formatMoney(netDue)}${credTotal > 0.009 ? " (Credit -${formatMoney(credTotal)})" : ""}',
                                      style: kTabularStyle.copyWith(fontSize: 12.5, color: isVendor ? Colors.redAccent : Colors.green, fontWeight: FontWeight.w700),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: 'Close',
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                Navigator.pop(bCtx);
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 12),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    ActionChip(
                                      avatar: Icon(allSelected ? Icons.deselect : Icons.select_all, size: 15, color: allSelected ? cs.primary : null),
                                      label: Text(allSelected ? 'Clear All' : 'Tick All', style: TextStyle(fontSize: 11.5, fontWeight: allSelected ? FontWeight.bold : FontWeight.w500, color: allSelected ? cs.primary : null)),
                                      side: allSelected ? BorderSide(color: cs.primary) : null,
                                      padding: EdgeInsets.zero,
                                      onPressed: () {
                                        toggleSelectAll(!allSelected);
                                        setSt(() {});
                                      },
                                    ),
                                    ActionChip(
                                      label: Text('Full Selected', style: TextStyle(fontSize: 11.5, fontWeight: isFullSelAmt ? FontWeight.bold : FontWeight.w500, color: isFullSelAmt ? cs.primary : null)),
                                      side: isFullSelAmt ? BorderSide(color: cs.primary) : null,
                                      padding: EdgeInsets.zero,
                                      onPressed: selDue > 0.01
                                          ? () {
                                              lumpManuallyEdited = true;
                                              lumpC.text = selDue.toStringAsFixed(2);
                                              applyFifoToSelected(selDue);
                                              setSt(() {});
                                            }
                                          : null,
                                    ),
                                    ActionChip(
                                      label: Text('50%', style: TextStyle(fontSize: 11.5, fontWeight: isHalfSelAmt ? FontWeight.bold : FontWeight.w500, color: isHalfSelAmt ? cs.primary : null)),
                                      side: isHalfSelAmt ? BorderSide(color: cs.primary) : null,
                                      padding: EdgeInsets.zero,
                                      onPressed: selDue > 0.01
                                          ? () {
                                              final v = selDue * 0.5;
                                              lumpManuallyEdited = true;
                                              lumpC.text = v.toStringAsFixed(2);
                                              applyFifoToSelected(v);
                                              setSt(() {});
                                            }
                                          : null,
                                    ),
                                    ActionChip(
                                      label: Text('Round Cash', style: TextStyle(fontSize: 11.5, fontWeight: isRoundSelAmt ? FontWeight.bold : FontWeight.w500, color: isRoundSelAmt ? cs.primary : null)),
                                      side: isRoundSelAmt ? BorderSide(color: cs.primary) : null,
                                      padding: EdgeInsets.zero,
                                      onPressed: selDue > 0.01
                                          ? () {
                                              lumpManuallyEdited = true;
                                              lumpC.text = roundCashSel.toStringAsFixed(2);
                                              applyFifoToSelected(roundCashSel);
                                              setSt(() {});
                                            }
                                          : null,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: lumpC,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: AppUI.inputDecoration('Lump-Sum Amount ($curr)').copyWith(hintText: 'Type amount or tick items below'),
                                  onChanged: (val) {
                                    final trimmed = val.trim();
                                    if (trimmed.isEmpty) {
                                      lumpManuallyEdited = false;
                                      applyFifoToSelected(0.0);
                                    } else {
                                      lumpManuallyEdited = true;
                                      final v = double.tryParse(trimmed) ?? 0.0;
                                      applyFifoToSelected(v);
                                    }
                                    setSt(() {});
                                  },
                                  validator: (v) {
                                    if (selectedCount() == 0) return 'Tick at least one document below';
                                    final val = double.tryParse((v ?? '').trim());
                                    if ((val == null || val <= 0) && selCredit <= 0.009) return 'Enter amount > 0 or select credit note';
                                    if (lumpManuallyEdited && val != null && (val - selectedAllocatedSum()).abs() > 0.01) {
                                      return 'Mismatch: rows total ${formatMoney(selectedAllocatedSum())}';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                AppUI.buildMethodDateRow(
                                  ctx,
                                  method: method,
                                  methodOptions: methodOptions,
                                  onMethodChanged: (v) => setSt(() => method = v),
                                  payDate: payDate,
                                  onDateChanged: (p) => setSt(() => payDate = p),
                                ),
                                const SizedBox(height: 10),
                                AppUI.buildTextField(controller: refC, label: 'Ref / UTR / Dispute Note (Opt.)'),
                                AppUI.buildStagedAttachmentsRow(
                                  ctx,
                                  attachments: stagedAttachments,
                                  emptyLabel: 'Attach Payment Proof',
                                  onAdd: () async {
                                    final added = await AppUI.pickStagedAttachments();
                                    if (added.isNotEmpty) setSt(() => stagedAttachments.addAll(added));
                                  },
                                  onRemove: (i) => setSt(() => stagedAttachments.removeAt(i)),
                                ),
                                const SizedBox(height: 10),
                                if (tolTarget.tailIdx != null) ...[
                                  AppUI.accentCard(
                                    ctx,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    accentColor: tolTarget.signedDiff > 0 ? Colors.teal : Colors.green,
                                    tintColor: tolTarget.signedDiff > 0 ? Colors.teal : Colors.green,
                                    child: CheckboxListTile(
                                      contentPadding: EdgeInsets.zero,
                                      dense: true,
                                      controlAffinity: ListTileControlAffinity.leading,
                                      value: autoClearTolerance,
                                      onChanged: (v) => setSt(() => autoClearTolerance = v ?? true),
                                      title: Text(
                                        tolTarget.signedDiff > 0
                                            ? 'Auto-clear +${formatMoney(tolTarget.signedDiff)} overpayment on ${rows[tolTarget.tailIdx!]['docLabel']}'
                                            : 'Auto-clear -${formatMoney(-tolTarget.signedDiff)} shortfall on ${rows[tolTarget.tailIdx!]['docLabel']}',
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                      subtitle: Text(
                                        'Within ±${formatMoney(tol)} tolerance — settles ${isVendor ? 'PO' : 'invoice'} cleanly.',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ),
                                  ),
                                ],
                                if (totalExcessOverpay > 0.01) ...[
                                  AppUI.accentCard(
                                    ctx,
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    accentColor: Colors.orange,
                                    tintColor: Colors.orange,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 1),
                                          child: Icon(Icons.warning_amber_rounded, size: 17, color: Colors.orange),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Overpayment of ${formatMoney(totalExcessOverpay)} exceeds tolerance — overpaid ${isVendor ? 'PO(s)' : 'invoice(s)'} will stay open as Refund Due.',
                                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.orange),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (hasMismatch)
                                  AppUI.accentCard(
                                    ctx,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    accentColor: Colors.orange,
                                    tintColor: Colors.orange,
                                    child: Row(
                                      children: [
                                        const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            allocDiff > 0
                                                ? 'Unallocated: ${formatMoney(allocDiff)} left'
                                                : 'Over-allocated by ${formatMoney(allocDiff.abs())}',
                                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.orange),
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          onPressed: () {
                                            lumpManuallyEdited = false;
                                            updateAutoLumpSum();
                                            setSt(() {});
                                          },
                                          child: Text(AppLocalizations.of(bCtx).paySyncLumpSum, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                  ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Select Documents ($selCount/${rows.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                    Text('$settledCount/${rows.where((r) => !(r["isCredit"] as bool? ?? false)).length} full', style: TextStyle(fontSize: 11.5, color: cs.primary, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                if (selCount == 0)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                                    child: Text(
                                      typedLump > 0.0001
                                          ? 'Tick the ${isVendor ? 'POs' : 'invoices'} below to allocate ${formatMoney(typedLump)}.'
                                          : 'Tick one or more documents below and adjust amounts if partial/overpaid.',
                                      style: TextStyle(fontSize: 11.5, color: cs.primary, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                for (int i = 0; i < rows.length; i++)
                                  Builder(builder: (_) {
                                    final r = rows[i];
                                    final isCredit = r['isCredit'] as bool? ?? false;
                                    final isSel = r['selected'] as bool;
                                    final bal = r['bal'] as double;

                                    if (isCredit) {
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Checkbox(
                                              value: isSel,
                                              visualDensity: VisualDensity.compact,
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              onChanged: (v) {
                                                toggleRow(i, v ?? false);
                                                setSt(() {});
                                              },
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: InkWell(
                                                onTap: () {
                                                  toggleRow(i, !isSel);
                                                  setSt(() {});
                                                },
                                                borderRadius: BorderRadius.circular(4),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      r['docLabel'] as String,
                                                      style: TextStyle(
                                                        fontWeight: FontWeight.w600,
                                                        fontSize: 13,
                                                        color: isSel ? null : Theme.of(ctx).textTheme.bodySmall?.color,
                                                      ),
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                    Text(
                                                      '${DatabaseHelper.formatDateString(r['docDate'] as String?)}  •  ${isVendor ? "Open Debit:" : "Open Credit:"} - ${formatMoney(bal)}',
                                                      style: kTabularStyle.copyWith(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            SizedBox(
                                              width: 100,
                                              child: TextFormField(
                                                controller: r['ctrl'] as TextEditingController,
                                                enabled: isSel,
                                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                textAlign: TextAlign.right,
                                                style: kTabularStyle.copyWith(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isSel ? Colors.teal : Theme.of(ctx).disabledColor,
                                                ),
                                                decoration: const InputDecoration(
                                                  isDense: true,
                                                  prefixText: '- ',
                                                  prefixStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                                                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                  border: OutlineInputBorder(),
                                                ),
                                                validator: (v) {
                                                  if (!(r['selected'] as bool)) return null;
                                                  final p = double.tryParse((v ?? '').trim());
                                                  if (p == null || p <= 0) return 'Invalid';
                                                  if (p > bal + 0.01) return 'Max ${formatMoney(bal)}';
                                                  return null;
                                                },
                                                onChanged: (_) {
                                                  updateAutoLumpSum();
                                                  setSt(() {});
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }

                                    final paid = double.tryParse((r['ctrl'] as TextEditingController).text.trim()) ?? 0.0;
                                    final ro = (isSel && autoClearTolerance && tolTarget.tailIdx == i) ? tolTarget.signedDiff : 0.0;
                                    final isFullRow = isSel && (paid - (bal + ro)).abs() <= 0.01;
                                    final isOverpayRow = isSel && (paid - (bal + ro)) > 0.01;
                                    final isPartialRow = isSel && paid > 0.0001 && !isFullRow && !isOverpayRow;
                                    final remAfter = (bal - paid).clamp(0.0, double.infinity);

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Checkbox(
                                            value: isSel,
                                            visualDensity: VisualDensity.compact,
                                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            onChanged: (v) {
                                              toggleRow(i, v ?? false);
                                              setSt(() {});
                                            },
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: InkWell(
                                              onTap: () {
                                                toggleRow(i, !isSel);
                                                setSt(() {});
                                              },
                                              borderRadius: BorderRadius.circular(4),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    r['docLabel'] as String,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.w600,
                                                      fontSize: 13,
                                                      color: isSel ? null : Theme.of(ctx).textTheme.bodySmall?.color,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  Text(
                                                    '${DatabaseHelper.formatDateString(r['docDate'] as String)}  •  Due ${formatMoney(bal)}${(((r['cnApplied'] as num?)?.toDouble() ?? 0.0) > 0.009) ? "  (${isVendor ? "DN" : "CN"} -${formatMoney(((r['cnApplied'] as num?)?.toDouble() ?? 0.0))})" : ""}',
                                                    style: kTabularStyle.copyWith(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color),
                                                  ),
                                                  if ((((r['pendingClaim'] as num?)?.toDouble() ?? 0.0)) > 0.009)
                                                    Text(
                                                      'Pending Claim: ${formatMoney(((r['pendingClaim'] as num?)?.toDouble() ?? 0.0))} (under review)',
                                                      style: const TextStyle(fontSize: 10.5, color: Colors.orange, fontWeight: FontWeight.w600),
                                                    ),
                                                  if (isFullRow)
                                                    Text(
                                                      ro > 0.005
                                                          ? 'Full (incl. +${formatMoney(ro)} overpay)'
                                                          : (ro < -0.005 ? 'Full (incl. -${formatMoney(-ro)} short)' : 'Full settlement'),
                                                      style: TextStyle(fontSize: 10.5, color: ro > 0.005 ? Colors.teal : Colors.green, fontWeight: FontWeight.w600),
                                                    )
                                                  else if (isOverpayRow)
                                                    Text(
                                                      'Overpayment • Refund Due ${formatMoney(paid - bal)}',
                                                      style: const TextStyle(fontSize: 10.5, color: Colors.orange, fontWeight: FontWeight.w600),
                                                    )
                                                  else if (isPartialRow)
                                                    Text(
                                                      'Partial • Rem ${formatMoney(remAfter)}',
                                                      style: const TextStyle(fontSize: 10.5, color: Colors.orange, fontWeight: FontWeight.w600),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            width: 100,
                                            child: TextFormField(
                                              controller: r['ctrl'] as TextEditingController,
                                              enabled: isSel,
                                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                              textAlign: TextAlign.right,
                                              style: kTabularStyle.copyWith(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: isSel ? null : Theme.of(ctx).disabledColor,
                                              ),
                                              decoration: const InputDecoration(
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                border: OutlineInputBorder(),
                                              ),
                                              validator: (v) {
                                                if (!(r['selected'] as bool)) return null;
                                                final p = double.tryParse((v ?? '').trim());
                                                if (p == null || p < 0) return 'Invalid';
                                                return null;
                                              },
                                              onChanged: (_) {
                                                updateAutoLumpSum();
                                                setSt(() {});
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 12),
                        if (selInvoiceCount > 0) AppUI.finRow('Selected Invoice Due:', formatMoney(selDue)),
                        AppUI.finRow('Total Allocated:', formatMoney(totalPaid), bold: true, color: cs.primary),
                        if (selCredit > 0.009)
                          Builder(builder: (_) {
                            final appliedCred = selDue > 0.009 ? (selCredit < selDue ? selCredit : selDue) : selCredit;
                            final cashNet = (totalPaid > 0.009 ? (totalPaid - appliedCred) : (selDue - appliedCred)).clamp(0.0, double.infinity);
                            return Column(
                              children: [
                                AppUI.finRow('${isVendor ? "DN" : "CN"} Applied:', '- ${formatMoney(appliedCred)}'),
                                AppUI.finRow('Cash / Bank Net:', formatMoney(cashNet), bold: true),
                              ],
                            );
                          }),
                        if (autoClearTolerance && tolTarget.tailIdx != null)
                          AppUI.finRow(
                            tolTarget.signedDiff > 0 ? 'Over Adj.:' : 'Short Adj.:',
                            tolTarget.signedDiff > 0 ? '+ ${formatMoney(tolTarget.signedDiff)}' : '- ${formatMoney(-tolTarget.signedDiff)}',
                          ),
                        if (totalExcessOverpay > 0.01)
                          AppUI.finRow(AppLocalizations.of(bCtx).payExcessRefundDue, formatMoney(totalExcessOverpay), color: Colors.orange),
                        SizedBox(height: s.gapSm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                Navigator.pop(bCtx);
                              },
                              child: Text(AppLocalizations.of(bCtx).payCancelBtn),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check_circle_outline, size: 18),
                              label: Text(AppLocalizations.of(bCtx).paySaveBtn),
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                final l10n = AppLocalizations.of(bCtx);
                                if (selectedCount() == 0) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.payTickAtLeastOneDoc)));
                                  }
                                  return;
                                }
                                final allocations = <Map<String, dynamic>>[];
                                double sumCash = 0.0;
                                final tolT = findToleranceTarget();

                                for (int i = 0; i < rows.length; i++) {
                                  final r = rows[i];
                                  if (r['isCredit'] as bool? ?? false) continue;
                                  if (!(r['selected'] as bool)) continue;
                                  final bal = r['bal'] as double;
                                  final paid = double.tryParse((r['ctrl'] as TextEditingController).text.trim()) ?? 0.0;
                                  if (paid < 0) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.payInvalidAmountForDoc('${r['docLabel']}'))));
                                    }
                                    return;
                                  }
                                  double ro = 0.0;
                                  if (autoClearTolerance && tolT.tailIdx == i && tolT.signedDiff.abs() > 0.01) {
                                    ro = tolT.signedDiff;
                                  }
                                  if (paid <= 0.0001 && ro.abs() <= 0.0001) continue;
                                  sumCash += paid;
                                  final isFull = (paid - (bal + ro)).abs() <= 0.01;
                                  if (isVendor) {
                                    allocations.add({'poId': r['poId'], 'amount': paid, 'roundOff': ro});
                                  } else {
                                    allocations.add({'firstId': r['firstId'], 'allIds': r['allIds'], 'amount': paid, 'roundOff': ro, 'isFull': isFull});
                                  }
                                }

                                final selCreditList = rows
                                    .where((r) => (r['isCredit'] as bool? ?? false) && (r['selected'] as bool))
                                    .map((r) => <String, dynamic>{
                                          'noteId': r['noteId'] as int,
                                          'rem': r['bal'] as double,
                                          'available': r['bal'] as double,
                                        })
                                    .toList();
                                final bool hasCredits = selCreditList.isNotEmpty;

                                if (sumCash <= 0.0001 && !hasCredits) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.payEnterAmountOrCredit)));
                                  }
                                  return;
                                }

                                // Distribute ticked open CN/DN credits FIFO across ticked target docs (works with 0 cash!)
                                final creditAllocs = <({int noteId, int targetDocId, double amount})>[];
                                double totalCreditApplied = 0.0;
                                final cashAllocations = <Map<String, dynamic>>[];
                                double totalCashAfterCredit = 0.0;

                                for (final a in allocations) {
                                  double docAmt = (a['amount'] as num?)?.toDouble() ?? 0.0;
                                  final ro = (a['roundOff'] as num?)?.toDouble() ?? 0.0;
                                  final targetId = isVendor
                                      ? (a['poId'] as int)
                                      : (rows.firstWhere((r) => r['firstId'] == a['firstId'])['targetDocId'] as int);
                                  double cashDocAmt = docAmt;
                                  if (targetId > 0 && cashDocAmt > 0.009) {
                                    for (final cr in selCreditList) {
                                      final remCred = cr['rem'] as double;
                                      if (remCred <= 0.009 || cashDocAmt <= 0.009) continue;
                                      final use = double.parse((remCred < cashDocAmt ? remCred : cashDocAmt).toStringAsFixed(2));
                                      if (use <= 0.009) continue;
                                      creditAllocs.add((noteId: cr['noteId'] as int, targetDocId: targetId, amount: use));
                                      cr['rem'] = double.parse((remCred - use).toStringAsFixed(2));
                                      cashDocAmt = double.parse((cashDocAmt - use).toStringAsFixed(2));
                                      totalCreditApplied += use;
                                    }
                                  }
                                  if (cashDocAmt > 0.0001 || ro.abs() > 0.0001) {
                                    final cashAlloc = Map<String, dynamic>.from(a);
                                    cashAlloc['amount'] = cashDocAmt;
                                    cashAllocations.add(cashAlloc);
                                    totalCashAfterCredit += cashDocAmt;
                                  }
                                }

                                final isoDt = DatabaseHelper.isoDate(payDate);
                                final refNo = refC.text.trim();
                                final sharedBatchId = await DatabaseHelper.generateBatchId(isVendor: isVendor);

                                if (creditAllocs.isNotEmpty) {
                                  await DatabaseHelper.applyCreditsInBulk(creditAllocs, batchId: sharedBatchId, paidAt: isoDt);
                                }

                                if (lumpManuallyEdited && totalCreditApplied <= 0.0001) {
                                  final typedLump = double.tryParse(lumpC.text.trim()) ?? 0.0;
                                  if ((typedLump - sumCash).abs() > 0.01) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Allocated ${formatMoney(sumCash)} does not match entered ${formatMoney(typedLump)}.')),
                                      );
                                    }
                                    return;
                                  }
                                }

                                ({String batchId, List<int> logIds}) result;
                                if (cashAllocations.isNotEmpty) {
                                  result = isVendor
                                      ? await DatabaseHelper.recordBulkPOPayment(allocations: cashAllocations, method: method, paidAt: isoDt, referenceNo: refNo, customBatchId: sharedBatchId)
                                      : await DatabaseHelper.recordBulkOrderPayment(allocations: cashAllocations, paymentMethod: method, paidAt: isoDt, referenceNo: refNo, customBatchId: sharedBatchId);
                                } else {
                                  result = (batchId: sharedBatchId, logIds: const <int>[]);
                                }

                                int attSaved = 0;
                                if (stagedAttachments.isNotEmpty && result.logIds.isNotEmpty) {
                                  for (final logId in result.logIds) {
                                    for (final f in stagedAttachments) {
                                      try {
                                        await DatabaseHelper.saveVerifiedAttachment(
                                          entityType: isVendor ? 'vendor_payment_log' : 'payment_log',
                                          entityId: logId,
                                          originalName: f.name,
                                          bytes: f.bytes,
                                          notes: 'Batch ${result.batchId}',
                                        );
                                        attSaved++;
                                      } catch (e) {
                                        debugPrint('Failed to save bulk payment proof ${f.name}: $e');
                                      }
                                    }
                                  }
                                }

                                FocusManager.instance.primaryFocus?.unfocus();
                                if (bCtx.mounted) Navigator.pop(bCtx);
                                if (context.mounted) {
                                  final attSuffix = attSaved > 0 ? ' • ${stagedAttachments.length} proof${stagedAttachments.length == 1 ? '' : 's'} attached' : '';
                                  final msg = totalCreditApplied > 0.009
                                      ? (totalCashAfterCredit > 0.009
                                          ? 'Applied ${formatMoney(totalCreditApplied)} ${isVendor ? "DN" : "CN"} + ${formatMoney(totalCashAfterCredit)} payment$attSuffix.'
                                          : 'Cleared ${formatMoney(totalCreditApplied)} using ${isVendor ? "DN" : "CN"} credit (zero cash).')
                                      : 'Batch ${result.batchId} saved (${cashAllocations.length} ${isVendor ? 'POs' : 'invoices'} updated$attSuffix).';
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                                }
                                onSuccess();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );

    FocusManager.instance.primaryFocus?.unfocus();
    AppUI.disposeAfterDialog([lumpC, refC, ...rows.map((r) => r['ctrl'] as TextEditingController)]);
  }

  static Future<void> handleReturn(BuildContext context, RentalGroup g, VoidCallback onSuccess) async {
    final messenger = ScaffoldMessenger.of(context);
    final activeItems = g.items.where((r) => (r['returned'] as int? ?? 0) == 0).toList();
    if (activeItems.isEmpty) return;

    final bool isSale = g.isSale;
    DateTime cDt = DateTime.tryParse(g.checkoutDate) ?? DateTime(2000);
    DateTime retDt = DateTime.now();
    String returnMode = 'Full';
    String invPreview = g.invoiceNumber.isNotEmpty
        ? g.invoiceNumber
        : (g.orderId != null ? await DatabaseHelper.peekNextSequence('INV', retDt) : '');
    if (!context.mounted) return;

    final custRefC = TextEditingController(text: g.customerRefNo);
    final Map<int, TextEditingController> goodC = {};
    final Map<int, TextEditingController> lostC = {};
    final Map<int, TextEditingController> penC = {};

    for (final r in activeItems) {
      final id = r['id'] as int;
      goodC[id] = TextEditingController(text: r['qty'].toString());
      lostC[id] = TextEditingController(text: '0');
      penC[id] = TextEditingController(text: '0');
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
        bool submitting = false;

        return StatefulBuilder(
          builder: (bCtx, setSt) {
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
                ),
                padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapMd),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(isSale ? Icons.local_shipping_outlined : Icons.check_circle_outline, color: isSale ? Colors.teal : cs.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isSale ? AppLocalizations.of(ctx).retDeliverSalesOrder : AppLocalizations.of(ctx).retEquipmentReturn, style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(g.contractor, style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: AppLocalizations.of(ctx).closeLabel,
                          onPressed: () => Navigator.pop(bCtx),
                        ),
                      ],
                    ),
                    const Divider(),
                    SizedBox(height: s.gapSm),
                    AppUI.pillToggle<String>(
                      bCtx,
                      selected: returnMode,
                      expand: true,
                      onChanged: (val) => setSt(() => returnMode = val),
                      options: [
                        (value: 'Full', label: isSale ? AppLocalizations.of(bCtx).retFullDelivery : AppLocalizations.of(bCtx).retFullReturn, icon: Icons.done_all, activeColor: null, tooltip: null),
                        (value: 'Partial', label: isSale ? AppLocalizations.of(bCtx).retPartialDelivery : AppLocalizations.of(bCtx).retPartialReturn, icon: Icons.pie_chart_outline, activeColor: null, tooltip: null),
                      ],
                    ),
                    SizedBox(height: s.gapSm),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            if (g.orderId != null) ...[
                              const SizedBox(height: 4),
                              AppUI.buildDocAndRefRow(
                                bCtx,
                                docLabel: AppLocalizations.of(bCtx).retInvoiceAutoLabel,
                                docPreview: invPreview,
                                refLabel: AppLocalizations.of(bCtx).retCustPoRefLabel,
                                refController: custRefC,
                              ),
                              SizedBox(height: s.gapSm),
                            ],
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text(isSale ? AppLocalizations.of(bCtx).retDeliveryDateLabel(DatabaseHelper.formatDateFromDt(retDt)) : AppLocalizations.of(bCtx).dlgReturnDateLabel(DatabaseHelper.formatDateFromDt(retDt)), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                trailing: Icon(Icons.calendar_month, color: cs.primary, size: 20),
                                onTap: () async {
                                  final p = await AppUI.pickDateWithCurrentTime(bCtx, retDt, firstDate: cDt);
                                  if (p != null) {
                                    final nextInv = (g.orderId != null && g.invoiceNumber.isEmpty)
                                        ? await DatabaseHelper.peekNextSequence('INV', p)
                                        : invPreview;
                                    if (bCtx.mounted) {
                                      setSt(() {
                                        retDt = p;
                                        invPreview = nextInv;
                                      });
                                    }
                                  }
                                },
                              ),
                            ),
                            SizedBox(height: s.gapSm),
                            if (returnMode == 'Full') ...[
                              Card(
                                child: Padding(
                                  padding: s.cardPadding,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${isSale ? 'Items to Deliver' : 'Items Returning'} (${activeItems.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      const Divider(),
                                      for (final r in activeItems)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(child: Text(r['itemName'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
                                              AppUI.tag('Qty: ${r['qty']}', isSale ? Colors.teal : Colors.blue),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              for (final r in activeItems) ...[
                                Card(
                                  margin: EdgeInsets.only(bottom: s.gapSm),
                                  child: Padding(
                                    padding: s.cardPadding,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(child: Text(r['itemName'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                                            AppUI.tag(isSale ? 'Pending: ${r['qty']}' : 'Out: ${r['qty']}', Colors.orange),
                                          ],
                                        ),
                                        SizedBox(height: s.gapSm),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: AppUI.buildTextField(
                                                controller: goodC[r['id']]!,
                                                label: isSale ? 'Accepted' : 'Good Qty',
                                                type: TextInputType.number,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: AppUI.buildTextField(
                                                controller: lostC[r['id']]!,
                                                label: isSale ? 'Damaged/Rej' : 'Lost Qty',
                                                type: TextInputType.number,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: AppUI.buildTextField(
                                                controller: penC[r['id']]!,
                                                label: isSale
                                                    ? 'Deduct (${appSettingsNotifier.currencySymbol})'
                                                    : 'Penalty (${appSettingsNotifier.currencySymbol})',
                                                type: const TextInputType.numberWithOptions(decimal: true),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: s.gapMd),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(isSale ? Icons.local_shipping : Icons.check_circle),
                        label: Text(isSale
                            ? (returnMode == 'Full' ? 'Confirm Full Delivery' : 'Confirm Partial Delivery')
                            : (returnMode == 'Full' ? 'Confirm Full Return' : 'Confirm Partial Return')),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                        onPressed: submitting
                            ? null
                            : () async {
                                final refText = g.orderId != null ? custRefC.text.trim() : null;
                                if (returnMode == 'Full') {
                                  setSt(() => submitting = true);
                                  try {
                                    await DatabaseHelper.returnOrderGroup(activeItems, DatabaseHelper.isoDate(retDt), customerRefNo: refText);
                                    FocusManager.instance.primaryFocus?.unfocus();
                                    if (bCtx.mounted) Navigator.pop(bCtx);
                                    onSuccess();
                                    messenger.showSnackBar(SnackBar(content: Text(isSale
                                        ? (g.balance > 0 ? 'Items delivered & Invoice issued. Balance sent to Ledger.' : 'Items delivered & Invoice issued.')
                                        : (g.balance > 0 ? 'Items returned. Balance sent to Ledger.' : 'All items returned successfully.'))));
                                  } catch (e) {
                                    if (bCtx.mounted) setSt(() => submitting = false);
                                    messenger.showSnackBar(SnackBar(content: Text('${isSale ? 'Delivery' : 'Return'} failed: $e')));
                                  }
                                } else {
                                  final returns = <Map<String, dynamic>>[];
                                  for (final r in activeItems) {
                                    final id = r['id'] as int;
                                    final goodTxt = goodC[id]!.text.trim();
                                    final lostTxt = lostC[id]!.text.trim();
                                    final penTxt = penC[id]!.text.trim();
                                    final good = goodTxt.isEmpty ? 0 : int.tryParse(goodTxt);
                                    final lost = lostTxt.isEmpty ? 0 : int.tryParse(lostTxt);
                                    final pen = penTxt.isEmpty ? 0.0 : double.tryParse(penTxt);
                                    if (good == null || lost == null || pen == null || good < 0 || lost < 0 || pen < 0) {
                                      messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Quantities and deduction must be valid non-negative numbers.' : 'Quantities and penalty must be valid non-negative numbers.')));
                                      return;
                                    }
                                    if (good + lost > (r['qty'] as int)) {
                                      messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Cannot accept + reject > ${r['qty']} for ${r['itemName']}' : 'Cannot return > rented for ${r['itemName']}')));
                                      return;
                                    }
                                    if (good + lost > 0) {
                                      returns.add({
                                        'rental': r,
                                        'goodQty': good,
                                        'damagedQty': lost,
                                        'penalty': isSale ? 0.0 : pen,
                                        'deduction': isSale ? pen : 0.0,
                                      });
                                    } else if (pen > 0) {
                                      messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Must accept or reject >= 1 item to apply deduction.' : 'Must return >= 1 item to apply penalty.')));
                                      return;
                                    }
                                  }
                                  if (returns.isEmpty) {
                                    messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Enter at least 1 accepted or rejected quantity.' : 'Enter at least 1 quantity to return.')));
                                    return;
                                  }
                                  final l10nAction = AppLocalizations.of(bCtx);
                                  setSt(() => submitting = true);
                                  try {
                                    await DatabaseHelper.returnMultiplePartial(returns, DatabaseHelper.isoDate(retDt), customerRefNo: refText);
                                    FocusManager.instance.primaryFocus?.unfocus();
                                    if (bCtx.mounted) Navigator.pop(bCtx);
                                    onSuccess();
                                    messenger.showSnackBar(SnackBar(content: Text(isSale ? l10nAction.retPartialDeliveryOk : l10nAction.retPartialReturnOk)));
                                  } catch (e) {
                                    if (bCtx.mounted) setSt(() => submitting = false);
                                    messenger.showSnackBar(SnackBar(content: Text(l10nAction.retActionFailed(isSale ? 'Delivery' : 'Return', e.toString()))));
                                  }
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    AppUI.disposeAfterDialog([custRefC, ...goodC.values, ...lostC.values, ...penC.values]);
  }

  static Future<void> _handleVendorRentalReturn(BuildContext context, Map<String, dynamic> po, List<Map<String, dynamic>> poItems, VoidCallback onSuccess) async {
    final messenger = ScaffoldMessenger.of(context);
    final DateTime orderDt = DateTime.tryParse(po['orderDate'] as String? ?? '') ?? DateTime(2000);
    DateTime retDt = DateTime.now();
    final billNumC = TextEditingController(text: po['billNumber'] as String? ?? '');
    final penC = TextEditingController();
    final discC = TextEditingController();

    final bool isInclusive = (po['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
    final double existingPenalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
    final double existingDiscount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final double amountPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final double roundOff = (po['roundOff'] as num?)?.toDouble() ?? 0.0;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;

        return StatefulBuilder(
          builder: (bCtx, setSt) {
            final retIso = DatabaseHelper.isoDate(retDt);
            final newPen = double.tryParse(penC.text.trim()) ?? 0.0;
            final newDisc = double.tryParse(discC.text.trim()) ?? 0.0;
            double sumBase = 0.0;
            double sumTax = 0.0;
            double sumPreDiscGrand = 0.0;
            final lineRows = <Widget>[];

            for (final item in poItems) {
              final qty = item['qty'] as int? ?? 0;
              final rate = (item['unitCost'] as num?)?.toDouble() ?? 0.0;
              final unit = ((item['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
              final tRate = (item['taxRate'] as num?)?.toDouble() ?? 0.0;
              final dur = RentalUtils.calculateBillingDuration(po['orderDate'] as String?, retIso, 1, unit);
              final lineRaw = RentalUtils.calculateLineRent({
                'qty': qty,
                'rentalRate': rate,
                'billingUnit': unit,
                'checkoutDate': po['orderDate'],
                'returnDate': retIso,
                'returned': 1,
              });
              double lineBase = lineRaw;
              double lineTax = 0.0;
              double lineGrand = lineRaw;
              if (tRate > 0) {
                if (isInclusive) {
                  lineBase = lineRaw / (1.0 + tRate / 100.0);
                  lineTax = lineRaw - lineBase;
                } else {
                  lineTax = lineRaw * (tRate / 100.0);
                  lineGrand = lineRaw + lineTax;
                }
              }
              sumBase += lineBase;
              sumTax += lineTax;
              sumPreDiscGrand += lineGrand;
              lineRows.add(AppUI.finRow(
                '${item['itemName']} x$qty (${dur.unitLabel})',
                formatMoney(lineRaw),
              ));
            }

            final finalTotal = (sumPreDiscGrand + existingPenalty + newPen - existingDiscount - newDisc).clamp(0.0, double.infinity);
            final balance = (finalTotal + roundOff) - amountPaid;

            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.88),
                padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapMd),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.assignment_return_outlined, color: Colors.purple),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppLocalizations.of(ctx).dlgReturnToSupplier, style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(po['supplierName'] as String? ?? AppLocalizations.of(ctx).dlgSupplierFallback, style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), tooltip: AppLocalizations.of(ctx).closeLabel, onPressed: () => Navigator.pop(bCtx)),
                      ],
                    ),
                    const Divider(),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            AppUI.buildDocAndRefRow(
                              bCtx,
                              docLabel: AppLocalizations.of(bCtx).dlgHireRefNo,
                              docPreview: (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-${po['id']}',
                              refLabel: AppLocalizations.of(bCtx).dlgSupplierBillNo,
                              refController: billNumC,
                            ),
                            SizedBox(height: s.gapSm),
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text(AppLocalizations.of(bCtx).dlgReturnDateLabel(DatabaseHelper.formatDateFromDt(retDt)), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                trailing: Icon(Icons.calendar_month, color: cs.primary, size: 20),
                                onTap: () async {
                                  final p = await AppUI.pickDateWithCurrentTime(bCtx, retDt, firstDate: orderDt);
                                  if (p != null) setSt(() => retDt = p);
                                },
                              ),
                            ),
                            SizedBox(height: s.gapSm),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: penC,
                                    decoration: AppUI.inputDecoration(AppLocalizations.of(bCtx).dlgPenaltyFeeLabel(curr), i: Icons.warning_amber_outlined),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (_) => setSt(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: discC,
                                    decoration: AppUI.inputDecoration(AppLocalizations.of(bCtx).dlgDiscountLabel(curr), i: Icons.discount_outlined),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (_) => setSt(() {}),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: s.gapSm),
                            AppUI.finSummaryBox(
                              bCtx,
                              children: [
                                ...lineRows,
                                const Divider(height: 10),
                                AppUI.finRow(AppLocalizations.of(bCtx).finHireSubtotal, formatMoney(sumBase)),
                                if (sumTax > 0) AppUI.finRow(isInclusive ? AppLocalizations.of(bCtx).dlgTaxInclLabel : AppLocalizations.of(bCtx).dlgTaxExclLabel, '+ ${formatMoney(sumTax)}'),
                                if (existingPenalty + newPen > 0) AppUI.finRow(AppLocalizations.of(bCtx).finPenalty, '+ ${formatMoney(existingPenalty + newPen)}', color: Colors.redAccent),
                                if (existingDiscount + newDisc > 0) AppUI.finRow(AppLocalizations.of(bCtx).dlgDiscountLabel(curr), '- ${formatMoney(existingDiscount + newDisc)}'),
                                AppUI.finRow(AppLocalizations.of(bCtx).dlgFinalTotalLabel, formatMoney(finalTotal), bold: true),
                                if (amountPaid > 0) AppUI.finRow(AppLocalizations.of(bCtx).dlgAdvancePaidLabel, '- ${formatMoney(amountPaid)}'),
                                AppUI.finRow(balance < 0 ? AppLocalizations.of(bCtx).dlgRefundDueLabel : AppLocalizations.of(bCtx).dlgBalanceDueLabel, formatMoney(balance, absolute: true), bold: true, color: balance > 0 ? Colors.redAccent : Colors.green),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: s.gapMd),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: Text(AppLocalizations.of(bCtx).dlgConfirmSupplierReturn),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                        onPressed: () async {
                          final l10n = AppLocalizations.of(bCtx);
                          final penTxt = penC.text.trim();
                          final discTxt = discC.text.trim();
                          final pen = penTxt.isEmpty ? 0.0 : double.tryParse(penTxt);
                          final disc = discTxt.isEmpty ? 0.0 : double.tryParse(discTxt);
                          if (pen == null || disc == null || pen < 0 || disc < 0) {
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgPenaltyDiscountInvalidToast)));
                            return;
                          }
                          try {
                            await DatabaseHelper.returnVendorRental(
                              po['id'] as int,
                              DatabaseHelper.isoDate(retDt),
                              billNumber: billNumC.text.trim(),
                              penaltyFee: pen,
                              discount: disc,
                            );
                            FocusManager.instance.primaryFocus?.unfocus();
                            if (bCtx.mounted) Navigator.pop(bCtx);
                            onSuccess();
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgSupplierRentalReturnedToast)));
                          } catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgReturnFailedToast(e.toString()))));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    AppUI.disposeAfterDialog([billNumC, penC, discC]);
  }

  static Future<void> handlePOReceipt(BuildContext context, Map<String, dynamic> po, List<Map<String, dynamic>> poItems, VoidCallback onSuccess) async {
    if ((po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental') {
      await _handleVendorRentalReturn(context, po, poItems, onSuccess);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final activeItems = poItems.where((item) {
      final qty = item['qty'] as int? ?? 0;
      final rec = item['receivedQty'] as int? ?? 0;
      final dmg = item['damagedQty'] as int? ?? 0;
      return (rec + dmg) < qty;
    }).toList();

    if (activeItems.isEmpty) return;

    DateTime orderDt = DateTime.tryParse(po['orderDate'] as String? ?? '') ?? DateTime(2000);
    DateTime recDt = DateTime.now();
    String receiveMode = 'Full';

    final Map<int, TextEditingController> acceptedC = {};
    final Map<int, TextEditingController> damagedC = {};
    final Map<int, TextEditingController> deductC = {};
    final billNumC = TextEditingController(text: po['billNumber'] as String? ?? '');

    for (final item in activeItems) {
      final id = item['id'] as int;
      final qty = item['qty'] as int? ?? 0;
      final rec = item['receivedQty'] as int? ?? 0;
      final dmg = item['damagedQty'] as int? ?? 0;
      final rem = (qty - rec - dmg).clamp(0, qty);
      acceptedC[id] = TextEditingController(text: rem.toString());
      damagedC[id] = TextEditingController(text: '0');
      deductC[id] = TextEditingController(text: '0');
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;

        return StatefulBuilder(
          builder: (bCtx, setSt) {
            return Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.88,
                ),
                padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapMd),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.inventory_2_outlined, color: cs.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(AppLocalizations.of(ctx).dlgEquipmentReceipt, style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(po['supplierName'] as String? ?? AppLocalizations.of(ctx).dlgSupplierFallback, style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), tooltip: AppLocalizations.of(ctx).closeLabel, onPressed: () => Navigator.pop(bCtx)),
                      ],
                    ),
                    const Divider(),
                    SizedBox(height: s.gapSm),
                    AppUI.pillToggle<String>(
                      bCtx,
                      selected: receiveMode,
                      expand: true,
                      onChanged: (val) => setSt(() => receiveMode = val),
                      options: [
                        (value: 'Full', label: AppLocalizations.of(bCtx).dlgFullReceipt, icon: Icons.done_all, activeColor: null, tooltip: null),
                        (value: 'Partial', label: AppLocalizations.of(bCtx).dlgPartialReceipt, icon: Icons.pie_chart_outline, activeColor: null, tooltip: null),
                      ],
                    ),
                    SizedBox(height: s.gapSm),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            AppUI.buildDocAndRefRow(
                              bCtx,
                              docLabel: AppLocalizations.of(bCtx).dlgPoNumberLabel,
                              docPreview: (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-${po['id']}',
                              refLabel: AppLocalizations.of(bCtx).dlgSupplierBillNo,
                              refController: billNumC,
                            ),
                            SizedBox(height: s.gapSm),
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text(AppLocalizations.of(bCtx).dlgReceivedDateLabel(DatabaseHelper.formatDateFromDt(recDt)), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                trailing: Icon(Icons.calendar_month, color: cs.primary, size: 20),
                                onTap: () async {
                                  final p = await AppUI.pickDateWithCurrentTime(bCtx, recDt, firstDate: orderDt);
                                  if (p != null) setSt(() => recDt = p);
                                },
                              ),
                            ),
                            SizedBox(height: s.gapSm),
                            if (receiveMode == 'Full') ...[
                              Card(
                                child: Padding(
                                  padding: s.cardPadding,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Items Receiving (${activeItems.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      const Divider(),
                                      for (final item in activeItems)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(child: Text(item['itemName'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w500))),
                                              AppUI.tag('Qty: ${((item['qty'] as int? ?? 0) - (item['receivedQty'] as int? ?? 0) - (item['damagedQty'] as int? ?? 0)).clamp(0, item['qty'] as int? ?? 0)}', Colors.blue),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ] else ...[
                              for (final item in activeItems)
                                Builder(builder: (bCtx2) {
                                  final id = item['id'] as int;
                                  final qty = item['qty'] as int? ?? 0;
                                  final rec = item['receivedQty'] as int? ?? 0;
                                  final dmg = item['damagedQty'] as int? ?? 0;
                                  final rem = (qty - rec - dmg).clamp(0, qty);

                                  return Card(
                                    margin: EdgeInsets.only(bottom: s.gapSm),
                                    child: Padding(
                                      padding: s.cardPadding,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(child: Text(item['itemName'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
                                              AppUI.tag(rem < qty ? 'Pending: $rem / $qty' : 'Pending: $rem', Colors.amber),
                                            ],
                                          ),
                                          SizedBox(height: s.gapSm),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: acceptedC[id]!,
                                                  label: 'Accepted',
                                                  type: TextInputType.number,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: damagedC[id]!,
                                                  label: 'Damaged/Rej',
                                                  type: TextInputType.number,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: deductC[id]!,
                                                  label: 'Deduct (${appSettingsNotifier.currencySymbol})',
                                                  type: const TextInputType.numberWithOptions(decimal: true),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: s.gapMd),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.check_circle),
                        label: Text(receiveMode == 'Full' ? AppLocalizations.of(bCtx).dlgConfirmFullReceipt : AppLocalizations.of(bCtx).dlgConfirmPartialReceipt),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                        onPressed: () async {
                          final l10n = AppLocalizations.of(bCtx);
                          final receipts = <Map<String, dynamic>>[];
                          if (receiveMode == 'Full') {
                            for (final item in activeItems) {
                              final qty = item['qty'] as int? ?? 0;
                              final rec = item['receivedQty'] as int? ?? 0;
                              final dmg = item['damagedQty'] as int? ?? 0;
                              final rem = (qty - rec - dmg).clamp(0, qty);
                              if (rem > 0) {
                                receipts.add({'item': item, 'acceptedQty': rem, 'damagedQty': 0, 'deduction': 0.0});
                              }
                            }
                          } else {
                            for (final item in activeItems) {
                              final id = item['id'] as int;
                              final accepted = int.tryParse(acceptedC[id]!.text) ?? 0;
                              final damaged = int.tryParse(damagedC[id]!.text) ?? 0;
                              final deduct = double.tryParse(deductC[id]!.text) ?? 0.0;
                              final qty = item['qty'] as int? ?? 0;
                              final rec = item['receivedQty'] as int? ?? 0;
                              final dmg = item['damagedQty'] as int? ?? 0;
                              final rem = (qty - rec - dmg).clamp(0, qty);

                              if (accepted < 0 || damaged < 0 || deduct < 0) {
                                messenger.showSnackBar(SnackBar(content: Text(l10n.dlgQtyDeductNonNegToast)));
                                return;
                              }
                              if (accepted + damaged > rem) {
                                messenger.showSnackBar(SnackBar(content: Text(l10n.dlgCannotAcceptRejectOverToast(rem.toString(), '${item['itemName']}'))));
                                return;
                              }
                              if (accepted + damaged > 0) {
                                receipts.add({'item': item, 'acceptedQty': accepted, 'damagedQty': damaged, 'deduction': deduct});
                              } else if (deduct > 0) {
                                messenger.showSnackBar(SnackBar(content: Text(l10n.dlgMustAcceptOrRejectDeductToast)));
                                return;
                              }
                            }
                          }

                          if (receipts.isEmpty) {
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgEnterAtLeastOneQtyToast)));
                            return;
                          }

                          try {
                            await DatabaseHelper.receivePOItemsPartial(
                              po['id'] as int,
                              receipts,
                              DatabaseHelper.isoDate(recDt),
                              billNumber: billNumC.text.trim(),
                            );
                            FocusManager.instance.primaryFocus?.unfocus();
                            if (bCtx.mounted) Navigator.pop(bCtx);
                            onSuccess();
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgReceiptRecordedToast)));
                          } catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text(l10n.dlgReceiptFailedToast(e.toString()))));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    AppUI.disposeAfterDialog([billNumC, ...acceptedC.values, ...damagedC.values, ...deductC.values]);
  }

  static Future<void> editGroup(BuildContext context, RentalGroup g, VoidCallback onSuccess) async {
    if (g.isCancelled) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).dlgCannotEditCancelledOrder)));
      return;
    }
    if (g.orderId != null && g.invoiceNumber.isNotEmpty && !appSettingsNotifier.allowFinalInvoiceEditing) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).dlgCannotEditIssuedInvoice)));
      return;
    }
    final isNegativePaid = g.advance < -0.0001;
    final canEditTerms = g.orderId != null && g.isFullyReturned;
    final nameC = TextEditingController(text: g.contractor), phoneC = TextEditingController(text: g.phone), phone2C = TextEditingController(text: g.phone2), addC = TextEditingController(text: g.address), advC = TextEditingController(text: g.advance.abs() > 0.0001 ? g.advance.toStringAsFixed(2) : ''), noteC = TextEditingController(text: g.notes), custRefC = TextEditingController(text: g.customerRefNo);
    String termPreset = AppUI.paymentTermPresetFor(g.paymentTermDays);
    final customTermC = TextEditingController(text: (termPreset == 'Custom' && g.paymentTermDays != null) ? g.paymentTermDays.toString() : '');
    final methodOptions = availablePaymentMethods(g.paymentMethod);
    String meth = g.paymentMethod.isNotEmpty ? g.paymentMethod : methodOptions.first;
    DateTime dt = DateTime.tryParse(g.checkoutDate) ?? DateTime.now();
    DateTime? expDt = g.expectedReturnDate.isNotEmpty ? DateTime.tryParse(g.expectedReturnDate) : null;

    await AppUI.showFormDialog(context, title: g.isSale ? (g.isFullyReturned ? 'Edit Sale #${g.orderId}' : 'Edit Sales Order #${g.orderId}') : (g.isGroup ? 'Edit Order #${g.orderId}' : 'Edit Rental'),
        onSave: () async {
          try {
            final newTermDays = canEditTerms ? AppUI.resolvePaymentTermDays(termPreset, customTermC) : null;
            await DatabaseHelper.updateRentalGroup(g, contractor: nameC.text.trim(), phone: phoneC.text.trim(), phone2: phone2C.text.trim(), address: addC.text.trim(), advanceDeposit: isNegativePaid ? g.advance : (double.tryParse(advC.text) ?? 0.0), paymentMethod: meth, checkoutDate: DatabaseHelper.isoDate(dt), notes: noteC.text.trim(), expectedReturnDate: ((!g.isSale || !g.isFullyReturned) && expDt != null) ? DatabaseHelper.isoDate(expDt!) : '', customerRefNo: g.orderId != null ? custRefC.text.trim() : null, updatePaymentTerms: canEditTerms, paymentTermDays: newTermDays);
            onSuccess();
          } catch (e) {
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).dlgSaveFailedToast(e.toString()))));
            rethrow;
          }
        }, children: [
          StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, children: [
            if (g.isGroup) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(AppLocalizations.of(ctx).dlgEditingSharedDetails(g.items.length.toString()), style: const TextStyle(fontSize: 12, color: Colors.grey))),
            AppUI.buildTextField(controller: nameC, label: g.isSale ? 'Customer Name *' : 'Contractor Name *', validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
            if (g.orderId != null) AppUI.buildTextField(controller: custRefC, label: 'Customer PO / Ref # (Opt.)', icon: Icons.receipt),
            AppUI.buildTextField(controller: phoneC, label: 'Phone', type: TextInputType.phone), AppUI.buildTextField(controller: phone2C, label: 'Alt Phone', type: TextInputType.phone), AppUI.buildTextField(controller: addC, label: 'Address'),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: AppUI.buildTextField(
                controller: advC,
                label: isNegativePaid ? 'Net Paid ($curr)' : (g.isSale ? 'Advance / Paid ($curr)' : 'Advance ($curr)'),
                readOnly: isNegativePaid,
                suffixIcon: isNegativePaid ? const Icon(Icons.lock_outline, size: 18) : null,
                helperText: isNegativePaid ? 'Refund balance active; edit via Payment History' : null,
                type: const TextInputType.numberWithOptions(decimal: true),
                validator: isNegativePaid ? null : (v) { if (v == null || v.trim().isEmpty) return null; final p = double.tryParse(v.trim()); return (p == null || p < 0) ? 'Invalid' : null; },
              )),
              const SizedBox(width: 8),
              Expanded(child: DropdownButtonFormField<String>(initialValue: meth, isExpanded: true, decoration: AppUI.inputDecoration('Method', i: Icons.payment), items: methodOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(), onChanged: (v) => setSt(() => meth = v!))),
            ]),
            if (canEditTerms)
              ...AppUI.buildPaymentTermsField(
                context: ctx,
                preset: termPreset,
                customController: customTermC,
                onPresetChanged: (v) => setSt(() => termPreset = v),
              ),
            AppUI.buildNotesField(controller: noteC, label: AppLocalizations.of(ctx).orderLabelNotes),
            ListTile(contentPadding: EdgeInsets.zero, title: Text(g.isSale ? '${g.isFullyReturned ? 'Sale Date' : 'Order Date'}: ${DatabaseHelper.formatDateFromDt(dt)}' : 'Checkout: ${DatabaseHelper.formatDateFromDt(dt)}'), trailing: const Icon(Icons.calendar_month), onTap: () async { final p = await AppUI.pickDateWithCurrentTime(ctx, dt); if (p != null) setSt(() => dt = p); }),
            if (!g.isSale || !g.isFullyReturned)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(expDt != null ? '${g.isSale ? 'Expected Delivery' : 'Expected Return'}: ${DatabaseHelper.formatDateFromDt(expDt!)}' : '${g.isSale ? 'Expected Delivery' : 'Expected Return'}: Not set'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (expDt != null) IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: 'Clear', onPressed: () => setSt(() => expDt = null)),
                  const Icon(Icons.event_available),
                ]),
                onTap: () async {
                  final picked = await AppUI.pickDate(
                    ctx,
                    expDt ?? dt.add(const Duration(days: 7)),
                    firstDate: DateTime(dt.year, dt.month, dt.day),
                  );
                  if (picked != null) setSt(() => expDt = picked);
                },
              ),
          ]))
        ]);
    AppUI.disposeAfterDialog([nameC, phoneC, phone2C, addC, advC, noteC, custRefC, customTermC]);
  }

  static Future<void> editPO(BuildContext context, Map<String, dynamic> po, VoidCallback onSuccess) async {
    final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    if ((po['isCancelled'] as int? ?? 0) == 1) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).dlgCannotEditCancelledPo(isVendorRental ? 'hire-in' : 'PO'))));
      return;
    }
    final isReceivedBill = (po['isReceived'] as int? ?? 1) == 1;
    if (isReceivedBill && !appSettingsNotifier.allowFinalInvoiceEditing) {
      final reason = isVendorRental ? 'Supplier Rental Bill has already been finalized' : 'Supplier Bill has already been received';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).dlgCannotEditFinalizedBill(reason))));
      return;
    }

    final poId = po['id'] as int;
    final recordedMeth = await DatabaseHelper.getFirstVendorPaymentMethod(poId);
    if (!context.mounted) return;

    final initialPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final isNegativePaid = initialPaid < -0.0001;
    final existingTermDays = po['paymentTermDays'] as int?;
    String termPreset = AppUI.paymentTermPresetFor(existingTermDays);
    final customTermC = TextEditingController(text: (termPreset == 'Custom' && existingTermDays != null) ? existingTermDays.toString() : '');
    final billNumC = TextEditingController(text: po['billNumber'] as String? ?? '');
    final advC = TextEditingController(text: initialPaid.abs() > 0.0001 ? initialPaid.toStringAsFixed(2) : '');
    final noteC = TextEditingController(text: po['notes'] as String? ?? '');
    final methodOptions = availablePaymentMethods(recordedMeth);
    String meth = (recordedMeth != null && recordedMeth.isNotEmpty) ? recordedMeth : methodOptions.first;
    if (!methodOptions.contains(meth)) meth = methodOptions.first;
    DateTime dt = DateTime.tryParse(po['orderDate'] as String? ?? '') ?? DateTime.now();
    DateTime? expDt = (po['expectedDeliveryDate'] as String? ?? '').isNotEmpty ? DateTime.tryParse(po['expectedDeliveryDate'] as String) : null;

    await AppUI.showFormDialog(
      context,
      title: isVendorRental ? 'Edit Hire-In #${po['poNumber'] ?? poId}' : 'Edit PO #${po['poNumber'] ?? poId}',
      onSave: () async {
        try {
          final newAmountPaid = isNegativePaid ? initialPaid : (double.tryParse(advC.text.trim()) ?? 0.0);
          final newTermDays = isReceivedBill ? AppUI.resolvePaymentTermDays(termPreset, customTermC) : null;
          await DatabaseHelper.updatePurchaseOrder(
            poId: poId,
            isVendorRental: isVendorRental,
            isReceivedBill: isReceivedBill,
            allowFinalInvoiceEditing: appSettingsNotifier.allowFinalInvoiceEditing,
            billNumber: billNumC.text,
            orderDateIso: DatabaseHelper.isoDate(dt),
            expectedDeliveryIso: expDt != null ? DatabaseHelper.isoDate(expDt!) : '',
            notes: noteC.text,
            newAmountPaid: newAmountPaid,
            paymentMethod: meth,
            fallbackReceivedDate: po['receivedDate'] as String? ?? '',
            newTermDays: newTermDays,
            formatMoneyFn: (v) => formatMoney(v),
          );
          onSuccess();
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
          rethrow;
        }
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, children: [
          AppUI.buildTextField(controller: billNumC, label: 'Supplier Bill / Invoice #'),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: AppUI.buildTextField(
              controller: advC,
              label: isNegativePaid ? 'Net Paid ($curr)' : 'Advance ($curr)',
              readOnly: isNegativePaid,
              suffixIcon: isNegativePaid ? const Icon(Icons.lock_outline, size: 18) : null,
              helperText: isNegativePaid ? 'Refund balance active; edit via Payment History' : null,
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: isNegativePaid ? null : (v) { if (v == null || v.trim().isEmpty) return null; final p = double.tryParse(v.trim()); return (p == null || p < 0) ? 'Invalid' : null; },
            )),
            const SizedBox(width: 8),
            Expanded(child: DropdownButtonFormField<String>(
              initialValue: meth,
              isExpanded: true,
              decoration: AppUI.inputDecoration('Method', i: Icons.payment),
              items: methodOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(),
              onChanged: (v) => setSt(() => meth = v!),
            )),
          ]),
          if (isReceivedBill)
            ...AppUI.buildPaymentTermsField(
              context: ctx,
              preset: termPreset,
              customController: customTermC,
              onPresetChanged: (v) => setSt(() => termPreset = v),
            ),
          AppUI.buildNotesField(controller: noteC, label: AppLocalizations.of(ctx).orderLabelNotes),
          ListTile(contentPadding: EdgeInsets.zero, title: Text('${isVendorRental ? 'Hire Start Date' : 'Order Date'}: ${DatabaseHelper.formatDateFromDt(dt)}'), trailing: const Icon(Icons.calendar_month), onTap: () async { final p = await AppUI.pickDateWithCurrentTime(ctx, dt); if (p != null) setSt(() => dt = p); }),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(expDt != null ? '${isVendorRental ? 'Expected Return' : 'Expected Delivery'}: ${DatabaseHelper.formatDateFromDt(expDt!)}' : '${isVendorRental ? 'Expected Return' : 'Expected Delivery'}: Not set'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (expDt != null) IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: 'Clear', onPressed: () => setSt(() => expDt = null)),
              const Icon(Icons.event_available),
            ]),
            onTap: () async {
              final picked = await AppUI.pickDate(
                ctx,
                expDt ?? dt.add(const Duration(days: 7)),
                firstDate: DateTime(dt.year, dt.month, dt.day),
              );
              if (picked != null) setSt(() => expDt = picked);
            },
          ),
        ])),
      ],
    );
    AppUI.disposeAfterDialog([billNumC, advC, noteC, customTermC]);
  }
}

// ======== Universal UI Helpers (Optimization Layer) ========
class SearchablePickerSheet<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final bool Function(T, String) filter;
  final Widget Function(T) itemBuilder;
  final String searchHint;
  final T? Function(String query)? createValue;
  final String Function(String query)? createLabel;
  final bool Function(T item, String query)? exactMatch;

  const SearchablePickerSheet({
    super.key,
    required this.title,
    required this.items,
    required this.filter,
    required this.itemBuilder,
    this.searchHint = 'Search...',
    this.createValue,
    this.createLabel,
    this.exactMatch,
  });

  @override
  State<SearchablePickerSheet<T>> createState() => _SearchablePickerSheetState<T>();
}

class _SearchablePickerSheetState<T> extends State<SearchablePickerSheet<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  late List<T> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _filter(String query) {
    setState(() {
      _filtered = widget.items.where((i) => widget.filter(i, query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final query = _searchCtrl.text;
    final T? creatable = widget.createValue?.call(query);
    final bool hasExact = creatable != null && widget.exactMatch != null && widget.items.any((i) => widget.exactMatch!(i, query));
    final bool showCreate = creatable != null && !hasExact;
    final int totalRows = _filtered.length + (showCreate ? 1 : 0);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + bottomInset, left: 16, right: 16, top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: widget.searchHint,
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: AppLocalizations.of(context).searchTooltipClear, onPressed: () { _searchCtrl.clear(); _filter(''); }) : null,
            ),
            onChanged: _filter,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: totalRows == 0
                ? Center(child: Text(AppLocalizations.of(context).pickerNoResults))
                : Scrollbar(
                    child: ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: totalRows,
                      itemBuilder: (context, index) {
                        if (showCreate && index == _filtered.length) {
                          final cs = Theme.of(context).colorScheme;
                          final label = widget.createLabel?.call(query) ?? 'Create "$creatable"';
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: cs.primary.withValues(alpha: 0.14),
                              child: Icon(Icons.add, size: 18, color: cs.primary),
                            ),
                            title: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
                            onTap: () => Navigator.pop(context, creatable),
                          );
                        }
                        final item = _filtered[index];
                        return InkWell(
                          onTap: () => Navigator.pop(context, item),
                          child: widget.itemBuilder(item),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class TransactionLineItem {
  int? itemId;
  final TextEditingController qtyC = TextEditingController(text: '1');
  final TextEditingController priceC = TextEditingController(text: '0.00'); // Universal for Rate or Cost
  final TextEditingController taxRateC = TextEditingController(text: '0');
  String taxCode = '';
  String billingUnit = 'day';
  String unit = '';

  void dispose() {
    qtyC.dispose();
    priceC.dispose();
    taxRateC.dispose();
  }
}

class _UpdateProgressDialog extends StatefulWidget {
  final AppUpdateRelease release;
  final ({String name, String url}) apk;

  const _UpdateProgressDialog({required this.release, required this.apk});

  @override
  State<_UpdateProgressDialog> createState() => _UpdateProgressDialogState();
}

class _UpdateProgressDialogState extends State<_UpdateProgressDialog> {
  double _progress = 0.0;
  int _received = 0;
  int _total = 0;
  double _speedMBs = 0.0;
  String _status = 'Initializing...';
  bool _isError = false;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  Future<void> _startDownload() async {
    final expectedSha = AppUpdateService.resolveExpectedSha256(widget.release, widget.apk.name);
    try {
      await AppUpdateService.downloadAndInstallApk(
        url: widget.apk.url,
        fileName: widget.apk.name,
        expectedSha256: expectedSha,
        onProgress: (received, total, speed, progress) {
          if (mounted) {
            setState(() {
              _received = received;
              _total = total;
              _speedMBs = speed;
              _progress = progress;
            });
          }
        },
        onStatus: (status) {
          if (mounted) {
            setState(() => _status = status);
          }
        },
        isCancelled: () => _cancelled,
      );
      if (mounted && !_cancelled) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted && !_cancelled) {
        setState(() {
          _isError = true;
          _status = e.toString().replaceFirst(RegExp(r'^(Exception|UnsupportedError):\s*'), '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final recMB = (_received / (1024 * 1024)).toStringAsFixed(1);
    final totMB = _total > 0 ? (_total / (1024 * 1024)).toStringAsFixed(1) : '?';
    final pctText = (_progress * 100).toStringAsFixed(0);

    return PopScope(
      canPop: _isError,
      child: AlertDialog(
        contentPadding: s.cardPadding,
        title: Row(
          children: [
            Icon(
              _isError ? Icons.error_outline_rounded : Icons.system_update_rounded,
              color: _isError ? cs.error : cs.primary,
            ),
            SizedBox(width: s.gapSm),
            Expanded(
              child: Text(
                _isError ? 'Update Failed' : 'Downloading v${widget.release.version}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.apk.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              SizedBox(height: s.gapMd),
              if (!_isError) ...[
                LinearProgressIndicator(
                  value: _total > 0 && _progress > 0 ? _progress : null,
                  borderRadius: BorderRadius.circular(6),
                  minHeight: 8,
                ),
                SizedBox(height: s.gapSm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _total > 0 ? '$pctText% ($recMB / $totMB MB)' : '$recMB MB',
                      style: kTabularStyle.merge(theme.textTheme.labelMedium).copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${_speedMBs.toStringAsFixed(1)} MB/s',
                      style: kTabularStyle.merge(theme.textTheme.labelMedium).copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: s.gapSm),
              ],
              Text(
                _status,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _isError ? cs.error : cs.onSurfaceVariant,
                  fontWeight: _isError ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (_isError)
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).closeLabel),
            )
          else
            TextButton(
              onPressed: () {
                _cancelled = true;
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context).payCancelBtn),
            ),
        ],
      ),
    );
  }
}

class _ResizableNotesField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final EdgeInsetsGeometry padding;

  const _ResizableNotesField({
    required this.controller,
    required this.label,
    this.padding = const EdgeInsets.only(bottom: 12),
  });

  @override
  State<_ResizableNotesField> createState() => _ResizableNotesFieldState();
}

class _ResizableNotesFieldState extends State<_ResizableNotesField> {
  static const double _minHeight = 76.0;
  static const double _maxHeight = 260.0;
  double _height = _minHeight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: widget.padding,
      child: Stack(
        children: [
          SizedBox(
            height: _height,
            child: TextFormField(
              controller: widget.controller,
              expands: true,
              maxLines: null,
              minLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: AppUI.inputDecoration(
                widget.label,
                i: Icons.notes,
              ).copyWith(
                alignLabelWithHint: true,
                contentPadding: const EdgeInsets.fromLTRB(12, 12, 22, 14),
              ),
            ),
          ),
          Positioned(
            right: 2,
            bottom: 2,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragUpdate: (d) {
                setState(() {
                  _height = (_height + d.delta.dy).clamp(_minHeight, _maxHeight);
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: CustomPaint(
                  size: const Size(10, 10),
                  painter: _ResizeGripPainter(cs.onSurfaceVariant.withValues(alpha: 0.65)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResizeGripPainter extends CustomPainter {
  final Color color;
  const _ResizeGripPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * 0.45, size.height), Offset(size.width, size.height * 0.45), paint);
    canvas.drawLine(Offset(size.width * 0.1, size.height), Offset(size.width, size.height * 0.1), paint);
  }

  @override
  bool shouldRepaint(covariant _ResizeGripPainter oldDelegate) => oldDelegate.color != color;
}

class AppUI {
  static Widget buildPartyDateRow({
    required BuildContext context, required String partyLabel, required IconData partyIcon, required int? selectedPartyId,
    required List<Map<String, dynamic>> partyList, required bool Function(Map<String, dynamic>, String) filter,
    required Widget Function(Map<String, dynamic>) itemBuilder, required ValueChanged<int?> onPartySelected,
    required DateTime selectedDate, required TextEditingController dateCtrl, required String dateLabel, required ValueChanged<DateTime> onDateSelected,
  }) {
    return Row(children: [
      Expanded(child: InkWell(
        onTap: () async {
          final selected = await showSearchablePicker<Map<String, dynamic>>(context: context, title: 'Select $partyLabel', items: partyList, filter: filter, itemBuilder: itemBuilder);
          if (selected != null) onPartySelected(selected['id']);
        },
        child: IgnorePointer(child: TextFormField(
          key: ValueKey(selectedPartyId),
          initialValue: selectedPartyId != null ? partyList.firstWhere((p) => p['id'] == selectedPartyId, orElse: () => {'name': ''})['name'] : 'Select $partyLabel',
          decoration: inputDecoration(partyLabel, i: partyIcon).copyWith(
            prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            suffixIcon: const Icon(Icons.search, size: 18),
            suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        )),
      )),
      const SizedBox(width: 8),
      Expanded(child: TextFormField(
        readOnly: true,
        controller: dateCtrl,
        decoration: inputDecoration(dateLabel, i: Icons.calendar_today).copyWith(
          prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
        ),
        onTap: () async {
          final p = await AppUI.pickDateWithCurrentTime(context, selectedDate);
          if (p != null) { onDateSelected(p); dateCtrl.text = DatabaseHelper.formatDateFromDt(p); }
        },
      ))
    ]);
  }

  static Widget buildMethodDateRow(
    BuildContext context, {
    required String method,
    required List<String> methodOptions,
    required ValueChanged<String> onMethodChanged,
    required DateTime payDate,
    required ValueChanged<DateTime> onDateChanged,
    DateTime? lastDate,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: method,
            isExpanded: true,
            decoration: inputDecoration('Method', i: Icons.payment).copyWith(
              prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            ),
            items: methodOptions.map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: (v) {
              if (v != null) onMethodChanged(v);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () async {
              final p = await pickDateWithCurrentTime(context, payDate, lastDate: lastDate ?? DateTime.now());
              if (p != null) onDateChanged(p);
            },
            child: InputDecorator(
              decoration: inputDecoration('Date').copyWith(
                suffixIcon: Icon(Icons.calendar_today, size: 17, color: cs.primary),
                suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(DatabaseHelper.formatDateFromDt(payDate), style: const TextStyle(fontSize: 13), maxLines: 1, softWrap: false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget buildExpectedDateAndTaxModeRow({
    required BuildContext context,
    required String dateLabel,
    required DateTime? expectedDate,
    required DateTime baseDate,
    required ValueChanged<DateTime?> onExpectedDateChanged,
    required String taxMode,
    required ValueChanged<String> onTaxModeChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () async {
              final picked = await AppUI.pickDate(
                context,
                expectedDate ?? baseDate.add(const Duration(days: 7)),
                firstDate: DateTime(baseDate.year, baseDate.month, baseDate.day),
              );
              if (picked != null) onExpectedDateChanged(picked);
            },
            child: InputDecorator(
              decoration: inputDecoration(dateLabel, i: Icons.event_available).copyWith(
                prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                suffixIcon: expectedDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 17),
                        tooltip: 'Clear',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: () => onExpectedDateChanged(null),
                      )
                    : null,
                suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              child: Text(
                expectedDate != null ? DatabaseHelper.formatDateFromDt(expectedDate) : 'Not set',
                style: TextStyle(fontSize: 13, color: expectedDate != null ? null : Theme.of(context).hintColor),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: taxMode,
            isExpanded: true,
            decoration: inputDecoration('Tax Mode'),
            items: const [
              DropdownMenuItem(value: 'exclusive', child: Text('Excl.', overflow: TextOverflow.ellipsis, maxLines: 1)),
              DropdownMenuItem(value: 'inclusive', child: Text('Incl.', overflow: TextOverflow.ellipsis, maxLines: 1)),
            ],
            onChanged: (v) {
              if (v != null) onTaxModeChanged(v);
            },
          ),
        ),
      ],
    );
  }

  static Widget buildDocAndRefRow(
    BuildContext context, {
    required String docLabel,
    required String docPreview,
    IconData docIcon = Icons.receipt_long,
    required String refLabel,
    required TextEditingController refController,
    IconData refIcon = Icons.receipt,
  }) {
    final hintCol = Theme.of(context).hintColor;
    return Row(
      children: [
        Expanded(
          child: InputDecorator(
            decoration: inputDecoration(docLabel, i: docIcon).copyWith(
              prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              suffixIcon: Icon(Icons.lock_outline, size: 15, color: hintCol),
              suffixIconConstraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                docPreview.isNotEmpty ? docPreview : 'Auto',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: hintCol),
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: refController,
            decoration: inputDecoration(refLabel, i: refIcon).copyWith(
              prefixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            ),
          ),
        ),
      ],
    );
  }

  static Widget buildLineItemsList({
    required BuildContext context,
    required List<TransactionLineItem> lines,
    required List<Map<String, dynamic>> inventoryItems,
    required String priceLabel,
    required VoidCallback onAddLine,
    required ValueChanged<int> onRemoveLine,
    required VoidCallback onStateChanged,
    bool showBillingUnit = false,
    bool showTaxRate = true,
    double defaultTaxRate = 0.0,
    String itemPriceMode = 'rental',
    bool shrinkWrap = false,
  }) {
    final s = AppProvider.of(context);
    String fmtRate(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

    Widget buildLineCard(int i, TransactionLineItem line) {
      final qty = int.tryParse(line.qtyC.text) ?? 0;
      final price = double.tryParse(line.priceC.text) ?? 0.0;
      final lineEst = qty * price;
      return Card(
        margin: EdgeInsets.only(bottom: s.gapSm),
        child: Padding(
          padding: s.cardPadding,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: InkWell(
                      onTap: () async {
                        final selected = await showSearchablePicker<Map<String, dynamic>>(
                          context: context,
                          title: 'Select Item',
                          items: inventoryItems,
                          filter: (item, q) => (item['name']?.toString().toLowerCase() ?? '').contains(q.toLowerCase()),
                          itemBuilder: (item) {
                            final total = item['total'] as int? ?? 0;
                            final rented = item['rented'] as int? ?? 0;
                            final lost = item['lostQty'] as int? ?? 0;
                            final avail = (total - rented - lost).clamp(0, total);
                            final bu = ((item['billingUnit'] as String?) ?? 'day') == 'month' ? 'Monthly' : 'Daily';
                            final itemTax = item['defaultTaxRate'] != null ? ' | Tax: ${fmtRate((item['defaultTaxRate'] as num).toDouble())}%' : '';
                            final defRate = item['defaultRentalRate'] != null ? (item['defaultRentalRate'] as num).toDouble() : null;
                            final defSale = item['defaultSalePrice'] != null ? (item['defaultSalePrice'] as num).toDouble() : null;
                            final purPrice = item['purchasePrice'] != null ? (item['purchasePrice'] as num).toDouble() : null;
                            final String priceHint;
                            if (itemPriceMode == 'sale') {
                              priceHint = (defSale != null && defSale > 0) ? ' | Sale: ${formatMoney(defSale)}' : '';
                            } else if (itemPriceMode == 'purchase') {
                              priceHint = (purPrice != null && purPrice > 0) ? ' | Cost: ${formatMoney(purPrice)}' : '';
                            } else if (itemPriceMode == 'vendor_rental') {
                              priceHint = '';
                            } else {
                              priceHint = (defRate != null && defRate > 0) ? ' | ${formatMoney(defRate)}/${bu == 'Monthly' ? 'mo' : 'd'}' : '';
                            }
                            final uomRaw = (item['unit'] as String? ?? '').trim();
                            final uomStr = uomRaw.isNotEmpty ? ' $uomRaw' : '';
                            final lostTxt = lost > 0 ? ' (Lost: $lost)' : '';
                            final bool isOutOfStock = (itemPriceMode == 'rental' || itemPriceMode == 'sale') && avail <= 0;
                            return ListTile(
                              leading: Icon(
                                Icons.inventory_2_outlined,
                                color: isOutOfStock ? Colors.orange : null,
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item['name'] ?? '',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isOutOfStock ? Theme.of(context).disabledColor : null,
                                      ),
                                    ),
                                  ),
                                  if (isOutOfStock)
                                    AppUI.tag('OUT OF STOCK', Colors.redAccent, fontSize: 9.5),
                                ],
                              ),
                              subtitle: Text('Stock: $total$uomStr$lostTxt | Avail: $avail$uomStr | $bu$priceHint$itemTax'),
                              trailing: const Icon(Icons.chevron_right, size: 16),
                            );
                          },
                        );
                        if (selected != null) {
                          line.itemId = selected['id'];
                          if (itemPriceMode == 'purchase') {
                            line.priceC.text = (selected['purchasePrice'] as num?)?.toStringAsFixed(2) ?? '0.00';
                          } else if (itemPriceMode == 'sale') {
                            line.priceC.text = selected['defaultSalePrice'] != null
                                ? (selected['defaultSalePrice'] as num).toDouble().toStringAsFixed(2)
                                : '';
                          } else if (itemPriceMode == 'vendor_rental') {
                            // Supplier hire-in rate is vendor-quoted; do not overwrite with asset cost or customer rate.
                          } else if (selected['defaultRentalRate'] != null) {
                            line.priceC.text = (selected['defaultRentalRate'] as num).toDouble().toStringAsFixed(2);
                          }
                          final itemDefTax = selected['defaultTaxRate'] != null ? (selected['defaultTaxRate'] as num).toDouble() : defaultTaxRate;
                          line.taxRateC.text = fmtRate(itemDefTax);
                          line.taxCode = (selected['taxCode'] as String? ?? '').trim();
                          line.unit = (selected['unit'] as String? ?? '').trim();
                          line.billingUnit = ((selected['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
                          onStateChanged();
                        }
                      },
                      child: IgnorePointer(
                        child: TextFormField(
                          key: ValueKey(line.itemId),
                          initialValue: line.itemId != null
                              ? inventoryItems.firstWhere((it) => it['id'] == line.itemId, orElse: () => {'name': ''})['name']
                              : 'Select Item',
                          decoration: inputDecoration('Item').copyWith(suffixIcon: const Icon(Icons.search)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: line.qtyC,
                      decoration: inputDecoration(line.unit.isNotEmpty ? 'Qty (${line.unit})' : 'Qty'),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => onStateChanged(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: line.priceC,
                      decoration: inputDecoration(showBillingUnit ? 'Rate/${line.billingUnit == 'month' ? 'Mo' : 'Day'}' : priceLabel),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => onStateChanged(),
                    ),
                  ),
                  if (lines.length > 1)
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                      tooltip: 'Remove item',
                      onPressed: () => onRemoveLine(i),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              if (showTaxRate || showBillingUnit) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (showTaxRate)
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: line.taxRateC,
                          decoration: inputDecoration('Tax %'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => onStateChanged(),
                        ),
                      ),
                    if (showTaxRate && showBillingUnit) const SizedBox(width: 8),
                    if (showBillingUnit)
                      Expanded(
                        flex: 4,
                        child: DropdownButtonFormField<String>(
                          initialValue: line.billingUnit,
                          isExpanded: true,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13),
                          decoration: inputDecoration('Cycle'),
                          items: const [
                            DropdownMenuItem(value: 'day', child: Text('Per Day', overflow: TextOverflow.ellipsis, maxLines: 1)),
                            DropdownMenuItem(value: 'month', child: Text('Per Month (Prorated)', overflow: TextOverflow.ellipsis, maxLines: 1)),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              line.billingUnit = v;
                              onStateChanged();
                            }
                          },
                        ),
                      ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            showBillingUnit ? '${formatMoney(lineEst)}/${line.billingUnit == 'month' ? 'mo' : 'd'}' : formatMoney(lineEst),
                            style: kTabularStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left, vertical: s.gapSm),
      children: [
        for (final entry in lines.asMap().entries) buildLineCard(entry.key, entry.value),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(onPressed: onAddLine, icon: const Icon(Icons.add), label: const Text('Add Another Item')),
        ),
      ],
    );
  }

  static bool validateTransactionInputs(
    BuildContext context, {
    required List<TransactionLineItem> lines,
    required String amountText,
    required String amountLabel,
    required String rateLabel,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    final trimmedAmt = amountText.trim();
    if (trimmedAmt.isNotEmpty) {
      final parsedAmt = double.tryParse(trimmedAmt);
      if (parsedAmt == null || parsedAmt < 0) {
        messenger.showSnackBar(SnackBar(content: Text('$amountLabel must be a valid non-negative number.')));
        return false;
      }
    }
    bool hasValidLine = false;
    for (final l in lines) {
      if (l.itemId == null) continue;
      final qtyStr = l.qtyC.text.trim();
      final qty = int.tryParse(qtyStr);
      if (qtyStr.isEmpty || qty == null || qty < 0) {
        messenger.showSnackBar(const SnackBar(content: Text('Quantity must be a valid non-negative whole number.')));
        return false;
      }
      if (qty == 0) continue;
      final priceStr = l.priceC.text.trim();
      final price = priceStr.isEmpty ? 0.0 : double.tryParse(priceStr);
      if (price == null || price < 0) {
        messenger.showSnackBar(SnackBar(content: Text('Enter a valid non-negative $rateLabel.')));
        return false;
      }
      final taxStr = l.taxRateC.text.trim();
      final taxRate = taxStr.isEmpty ? 0.0 : double.tryParse(taxStr);
      if (taxRate == null || taxRate < 0 || taxRate > 100) {
        messenger.showSnackBar(const SnackBar(content: Text('Tax % must be a valid number between 0 and 100.')));
        return false;
      }
      hasValidLine = true;
    }
    if (!hasValidLine) {
      messenger.showSnackBar(const SnackBar(content: Text('Add at least one item with quantity >= 1.')));
      return false;
    }
    return true;
  }

  static Future<T?> showSearchablePicker<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required bool Function(T, String) filter,
    required Widget Function(T) itemBuilder,
    String searchHint = 'Search...',
    T? Function(String query)? createValue,
    String Function(String query)? createLabel,
    bool Function(T item, String query)? exactMatch,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.75,
        child: SearchablePickerSheet<T>(
          title: title,
          items: items,
          filter: filter,
          itemBuilder: itemBuilder,
          searchHint: searchHint,
          createValue: createValue,
          createLabel: createLabel,
          exactMatch: exactMatch,
        ),
      ),
    );
  }

  static TabBar pillTabBar(BuildContext context, List<Tab> tabs, {bool isScrollable = false}) {
    final cs = Theme.of(context).colorScheme;
    final fg = Theme.of(context).appBarTheme.foregroundColor ?? cs.onSurface;
    final s = AppProvider.of(context);
    return TabBar(
      isScrollable: isScrollable,
      tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
      tabs: tabs,
      indicator: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: cs.primary.withValues(alpha: 0.16),
        border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
      ),
      indicatorPadding: EdgeInsets.symmetric(vertical: s.isCompact ? 4 : 6, horizontal: 2),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelColor: cs.primary,
      unselectedLabelColor: fg.withValues(alpha: 0.65),
      labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 12.5 : 13),
      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: s.isCompact ? 12.5 : 13),
      splashBorderRadius: BorderRadius.circular(10),
    );
  }

  static Widget pillToggle<T>(
    BuildContext context, {
    required T selected,
    required List<({T value, String label, IconData? icon, Color? activeColor, String? tooltip})> options,
    required ValueChanged<T> onChanged,
    bool expand = false,
    bool compact = false,
  }) {
    final cs = Theme.of(context).colorScheme;
    final s = AppProvider.of(context);
    final dense = compact || s.isCompact;
    final fg = Theme.of(context).appBarTheme.foregroundColor ?? cs.onSurface;

    Widget buildOption(({T value, String label, IconData? icon, Color? activeColor, String? tooltip}) opt) {
      final isSel = opt.value == selected;
      final accent = opt.activeColor ?? cs.primary;
      final pill = InkWell(
        onTap: () {
          if (!isSel) {
            HapticFeedback.selectionClick();
            onChanged(opt.value);
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: dense ? (expand ? 10 : 9) : (expand ? 14 : 12),
            vertical: dense ? 5 : 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSel ? accent.withValues(alpha: 0.18) : Colors.transparent,
            border: Border.all(
              color: isSel ? accent.withValues(alpha: 0.55) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (opt.icon != null) ...[
                Icon(
                  opt.icon,
                  size: dense ? 14 : 16,
                  color: isSel ? accent : fg.withValues(alpha: 0.6),
                ),
                SizedBox(width: dense ? 4 : 6),
              ],
              Flexible(
                child: Text(
                  opt.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: dense ? 12 : 13,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                    color: isSel ? accent : fg.withValues(alpha: 0.7),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      final wrapped = opt.tooltip != null ? Tooltip(message: opt.tooltip!, child: pill) : pill;
      return expand ? Expanded(child: wrapped) : wrapped;
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85), width: 1),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: options.map(buildOption).toList(),
      ),
    );
  }

  static Widget arApToggle(
    BuildContext context, {
    required bool isAP,
    required ValueChanged<bool> onChanged,
    bool expand = false,
    bool compact = false,
    String arLabel = 'A/R',
    String apLabel = 'A/P',
  }) {
    return pillToggle<bool>(
      context,
      selected: isAP,
      expand: expand,
      compact: compact,
      onChanged: onChanged,
      options: [
        (
          value: false,
          label: arLabel,
          icon: Icons.people_outline,
          activeColor: Colors.green,
          tooltip: 'Accounts Receivable (Customers)',
        ),
        (
          value: true,
          label: apLabel,
          icon: Icons.domain,
          activeColor: Colors.redAccent,
          tooltip: 'Accounts Payable (Suppliers)',
        ),
      ],
    );
  }

  static InputDecoration inputDecoration(String l, {IconData? i, String? p, Widget? suffixIcon, String? helperText}) => InputDecoration(
    labelText: l,
    prefixIcon: i != null ? Icon(i, size: 19) : null,
    prefixText: p,
    suffixIcon: suffixIcon,
    helperText: helperText,
    helperMaxLines: 2,
    isDense: true,
  );

  static Widget buildTextField({required TextEditingController controller, required String label, IconData? icon, TextInputType? type, String? prefix, int maxLines = 1, bool readOnly = false, Widget? suffixIcon, String? helperText, VoidCallback? onTap, String? Function(String?)? validator}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: controller, decoration: inputDecoration(label, i: icon, p: prefix, suffixIcon: suffixIcon, helperText: helperText), keyboardType: type, maxLines: maxLines, readOnly: readOnly, onTap: onTap, validator: validator),
  );

  static Widget buildNotesField({
    required TextEditingController controller,
    required String label,
    EdgeInsetsGeometry padding = const EdgeInsets.only(bottom: 12),
  }) => _ResizableNotesField(
    controller: controller,
    label: label,
    padding: padding,
  );

  static void disposeAfterDialog(Iterable<ChangeNotifier> disposables) {
    Future.delayed(const Duration(milliseconds: 300), () {
      for (final d in disposables) {
        d.dispose();
      }
    });
  }

  static Future<void> showFormDialog(BuildContext ctx, {required String title, required List<Widget> children, required Future<void> Function() onSave, String saveLabel = 'Save'}) async {
    final fKey = GlobalKey<FormState>();
    final s = appSettingsNotifier;
    final hInset = s.isCompact ? 14.0 : 18.0;
    final hPad = s.isCompact ? 18.0 : 22.0;
    await showDialog(
      context: ctx,
      builder: (dCtx) => PopScope(
        onPopInvokedWithResult: (_, __) => FocusManager.instance.primaryFocus?.unfocus(),
        child: AlertDialog(
          insetPadding: EdgeInsets.symmetric(horizontal: hInset, vertical: 20),
          titlePadding: EdgeInsets.fromLTRB(hPad, s.isCompact ? 16 : 20, hPad, 8),
          contentPadding: EdgeInsets.fromLTRB(hPad, 8, hPad, 8),
          actionsPadding: EdgeInsets.fromLTRB(hPad, 4, hPad, s.isCompact ? 12 : 16),
          title: Text(title),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(child: Form(key: fKey, child: Column(mainAxisSize: MainAxisSize.min, children: children))),
            ),
          ),
          actions: [
            TextButton(onPressed: () { FocusManager.instance.primaryFocus?.unfocus(); Navigator.pop(dCtx); }, child: const Text('Cancel')),
            ElevatedButton(onPressed: () async { if (fKey.currentState!.validate()) { await onSave(); FocusManager.instance.primaryFocus?.unfocus(); if (dCtx.mounted) Navigator.pop(dCtx); } }, child: Text(saveLabel)),
          ],
        ),
      ),
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 320));
  }

  static Future<void> showInfoDialog(
    BuildContext ctx, {
    required String title,
    required Widget content,
    IconData? icon,
    Color? iconColor,
    String closeLabel = 'OK',
    List<Widget>? extraActions,
  }) {
    return showDialog<void>(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        title: icon != null
            ? Row(children: [
                Icon(icon, color: iconColor ?? Theme.of(dCtx).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(title)),
              ])
            : Text(title),
        content: content,
        actions: [
          ...?extraActions,
          ElevatedButton(onPressed: () => Navigator.pop(dCtx), child: Text(closeLabel)),
        ],
      ),
    );
  }

  static Widget markdownBody(
    BuildContext context,
    String data, {
    bool selectable = false,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final compact = AppProvider.of(context).isCompact;
    final baseSize = compact ? 12.5 : 13.5;
    final baseStyle = (theme.textTheme.bodyMedium ?? const TextStyle()).copyWith(
      fontSize: baseSize,
      height: 1.4,
      color: cs.onSurface,
    );
    final sheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: baseStyle,
      strong: baseStyle.copyWith(fontWeight: FontWeight.w700),
      em: baseStyle.copyWith(fontStyle: FontStyle.italic),
      h1: baseStyle.copyWith(fontSize: baseSize + 4, fontWeight: FontWeight.w700),
      h2: baseStyle.copyWith(fontSize: baseSize + 3, fontWeight: FontWeight.w700, color: cs.primary),
      h3: baseStyle.copyWith(fontSize: baseSize + 1.5, fontWeight: FontWeight.w700),
      h4: baseStyle.copyWith(fontSize: baseSize + 0.5, fontWeight: FontWeight.w700),
      listBullet: baseStyle.copyWith(fontWeight: FontWeight.w700, color: cs.primary),
      listIndent: 16.0,
      blockSpacing: compact ? 6.0 : 8.0,
      code: baseStyle.copyWith(
        fontFamily: 'monospace',
        fontSize: baseSize - 1,
        backgroundColor: cs.surfaceContainerHighest,
        color: cs.onSurface,
      ),
      codeblockDecoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      blockquoteDecoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.25),
        border: Border(left: BorderSide(color: cs.primary, width: 3)),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
      ),
      tableBorder: TableBorder.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      a: baseStyle.copyWith(
        color: cs.primary,
        decoration: TextDecoration.underline,
      ),
    );
    return MarkdownBody(
      data: data,
      selectable: selectable,
      shrinkWrap: true,
      styleSheet: sheet,
      onTapLink: (_, href, __) {
        if (href == null || href.isEmpty) return;
        final uri = Uri.tryParse(href);
        if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }

  static Future<void> showUpdateAvailableDialog(
    BuildContext context,
    AppUpdateRelease latest, {
    bool? isFdroid,
    bool? isPlay,
  }) {
    final play = isPlay ?? kIsPlayBuild;
    final fdroid = isFdroid ?? kIsFdroidBuild;
    if (play) {
      final l10n = AppLocalizations.of(context);
      return showInfoDialog(
        context,
        title: l10n.updPlayTitle,
        icon: Icons.system_update_alt_rounded,
        content: Text(l10n.updPlayBody),
      );
    }
    if (fdroid) {
      final l10n = AppLocalizations.of(context);
      return showInfoDialog(
        context,
        title: l10n.updFdroidTitle,
        icon: Icons.system_update_alt_rounded,
        content: Text(l10n.updFdroidBody),
      );
    }
    final preferredApk = AppUpdateService.pickPreferredApk(latest.apkAssets);
    final cs = Theme.of(context).colorScheme;
    final bodySmall = Theme.of(context).textTheme.bodySmall;
    final l10n = AppLocalizations.of(context);
    return showInfoDialog(
      context,
      title: l10n.updAvailableTitle(latest.version),
      icon: Icons.system_update_alt_rounded,
      closeLabel: l10n.updLaterBtn,
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Installed: v$kAppVersion  ->  New: v${latest.version}',
                style: kTabularStyle.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Source: ${latest.source}',
                style: bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (preferredApk != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Package: ${preferredApk.name}',
                  style: bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ] else ...[
                const SizedBox(height: 8),
                Text(
                  'No downloadable APK asset was found for this release yet.',
                  style: bodySmall?.copyWith(color: cs.error, fontWeight: FontWeight.w600),
                ),
              ],
              if (latest.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Release Notes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                markdownBody(context, latest.notes, selectable: true),
              ],
            ],
          ),
        ),
      ),
      extraActions: [
        if (preferredApk != null)
          ElevatedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download & Install'),
            onPressed: () {
              Navigator.pop(context);
              showUpdateProgressDialog(context, latest, preferredApk);
            },
          ),
      ],
    );
  }

  static Future<void> showUpdateProgressDialog(
    BuildContext context,
    AppUpdateRelease release,
    ({String name, String url}) apk,
  ) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UpdateProgressDialog(release: release, apk: apk),
    );
  }

  static Future<void> showSelectionDialog<T>(
    BuildContext ctx, {
    required String title,
    required List<({T value, String title, String? subtitle, IconData? icon, Color? iconColor})> options,
    required ValueChanged<T> onSelected,
    T? currentValue,
  }) {
    return showDialog<void>(
      context: ctx,
      builder: (dCtx) => SimpleDialog(
        title: Text(title),
        children: options.map((opt) => ListTile(
          leading: opt.icon != null ? Icon(opt.icon, color: opt.iconColor ?? Theme.of(dCtx).colorScheme.primary) : null,
          title: Text(opt.title),
          subtitle: opt.subtitle != null ? Text(opt.subtitle!) : null,
          trailing: currentValue != null && currentValue == opt.value
              ? Icon(Icons.check, color: Theme.of(dCtx).colorScheme.primary)
              : null,
          onTap: () {
            Navigator.pop(dCtx);
            onSelected(opt.value);
          },
        )).toList(),
      ),
    );
  }

  static Future<void> callParty(
    BuildContext context, {
    required String phone1,
    String phone2 = '',
    String? partyName,
  }) async {
    final p1 = phone1.trim();
    final p2 = phone2.trim();
    if (p1.isEmpty && p2.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No phone numbers saved.')));
      }
      return;
    }
    Future<void> dial(String num) async {
      final cleaned = num.replaceAll(RegExp(r'[^0-9+]'), '');
      if (cleaned.isEmpty) return;
      final u = Uri.parse('tel:$cleaned');
      if (await canLaunchUrl(u)) {
        await launchUrl(u);
      }
    }
    if (p1.isNotEmpty && p2.isNotEmpty && p1 != p2) {
      if (!context.mounted) return;
      final cleanName = partyName?.trim() ?? '';
      await showSelectionDialog<String>(
        context,
        title: cleanName.isNotEmpty ? 'Call $cleanName' : 'Call',
        options: [
          (value: p1, title: p1, subtitle: 'Primary', icon: Icons.phone, iconColor: Colors.green),
          (value: p2, title: p2, subtitle: 'Alternate', icon: Icons.phone, iconColor: Colors.green),
        ],
        onSelected: dial,
      );
    } else {
      await dial(p1.isNotEmpty ? p1 : p2);
    }
  }

  static Future<String?> showPromptDialog(
    BuildContext ctx, {
    required String title,
    required String label,
    String? hintText,
    String initialValue = '',
    String confirmLabel = 'Save',
    String? Function(String?)? validator,
  }) async {
    final ctrl = TextEditingController(text: initialValue);
    String? result;
    await showFormDialog(
      ctx,
      title: title,
      saveLabel: confirmLabel,
      onSave: () async { result = ctrl.text.trim(); },
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            decoration: inputDecoration(label).copyWith(hintText: hintText),
            validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
        ),
      ],
    );
    disposeAfterDialog([ctrl]);
    return result;
  }

  static Widget accentCard(
    BuildContext context, {
    required Widget child,
    Color? accentColor,
    Color? tintColor,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
    VoidCallback? onTap,
  }) {
    final s = AppProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final body = Container(
      decoration: BoxDecoration(
        color: tintColor?.withValues(alpha: isDark ? 0.12 : 0.06),
        border: accentColor != null ? Border(left: BorderSide(color: accentColor, width: 4)) : null,
      ),
      padding: padding ?? s.cardPadding,
      child: child,
    );
    return Card(
      margin: margin ?? EdgeInsets.only(bottom: s.gapSm),
      clipBehavior: Clip.antiAlias,
      child: onTap != null ? InkWell(onTap: onTap, child: body) : body,
    );
  }

  static Future<void> copyText(BuildContext context, String value, {String? label}) async {
    final clean = value.trim();
    if (clean.isEmpty) return;
    await HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: clean));
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(label != null && label.isNotEmpty ? '$label copied: $clean' : 'Copied to clipboard: $clean'),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Widget copyableInline(
    BuildContext context, {
    required String text,
    required String copyValue,
    String? copyLabel,
    TextStyle? style,
    int? maxLines = 1,
    TextOverflow? overflow = TextOverflow.ellipsis,
  }) {
    final txt = Text(text, style: style, maxLines: maxLines, overflow: overflow);
    if (copyValue.trim().isEmpty) return txt;
    return Tooltip(
      message: 'Tap to copy${copyLabel != null && copyLabel.isNotEmpty ? ' $copyLabel' : ''}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => copyText(context, copyValue, label: copyLabel),
        child: txt,
      ),
    );
  }

  static Widget copyableTag(
    BuildContext context,
    String text,
    Color color, {
    required String copyValue,
    String? copyLabel,
    bool bordered = true,
    double fontSize = 10.5,
    double radius = 6,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    EdgeInsetsGeometry? margin,
  }) {
    final chip = tag(
      text,
      color,
      bordered: bordered,
      fontSize: fontSize,
      radius: radius,
      padding: padding,
      margin: margin,
    );
    if (copyValue.trim().isEmpty) return chip;
    return Tooltip(
      message: 'Tap to copy${copyLabel != null && copyLabel.isNotEmpty ? ' $copyLabel' : ''}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => copyText(context, copyValue, label: copyLabel),
        child: chip,
      ),
    );
  }

  static Future<void> openPartyProfile(
    BuildContext context, {
    required String partyType,
    int? partyId,
    required String partyName,
    VoidCallback? onReturn,
  }) async {
    final parties = await DatabaseHelper.getCustomers(partyType: partyType);
    if (!context.mounted) return;
    Map<String, dynamic>? match;
    if (partyId != null) {
      match = parties.where((p) => p['id'] == partyId).firstOrNull;
    }
    final cleanName = partyName.trim().toLowerCase();
    if (match == null && cleanName.isNotEmpty) {
      match = parties.where((p) => (p['name'] as String? ?? '').trim().toLowerCase() == cleanName).firstOrNull;
    }
    if (match == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$partyType profile not found${partyName.trim().isNotEmpty ? ' for "${partyName.trim()}"' : ''}.')),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PartyProfileScreen(party: match!, partyType: partyType)),
    );
    onReturn?.call();
  }

  static Widget tag(
    String text,
    Color color, {
    bool bordered = true,
    double fontSize = 10.5,
    double radius = 6,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    EdgeInsetsGeometry? margin,
  }) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(radius),
      border: bordered ? Border.all(color: color.withValues(alpha: 0.42), width: 0.8) : null,
    ),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w700, letterSpacing: 0.3),
    ),
  );

  /// Universal Order Mode & Document Type Tag Builder.
  /// Enforces canonical tag labels and unified color palette across all cards & screens:
  /// - RENTAL: Colors.blue
  /// - SALE: Colors.teal
  /// - PURCHASE: Colors.amber
  /// - HIRE-IN: Colors.purple
  /// - CN: Colors.teal
  /// - DN: Colors.amber
  /// - CLAIM: Colors.orange
  static Widget orderModeTag(
    String mode, {
    double fontSize = 9.5,
    EdgeInsetsGeometry? margin,
  }) {
    final norm = mode.trim().toUpperCase();
    final Color col = switch (norm) {
      'RENT' || 'RENTAL' => Colors.blue,
      'SALE' || 'DIRECT SALE' => Colors.teal,
      'PURCHASE' || 'BUY' => Colors.amber,
      'HIRE-IN' || 'HIRE_IN' || 'VENDOR RENTAL' => Colors.purple,
      'CN' || 'CREDIT NOTE' => Colors.blueGrey,
      'DN' || 'DEBIT NOTE' => Colors.blueGrey,
      'CLAIM' || 'DEDUCTION CLAIM' => Colors.orange,
      'CANCELLED' || 'VOID' || 'VOIDED' => Colors.redAccent,
      _ => Colors.blueGrey,
    };
    final String label = switch (norm) {
      'RENT' || 'RENTAL' => 'RENTAL',
      'SALE' || 'DIRECT SALE' => 'SALE',
      'PURCHASE' || 'BUY' => 'BUY',
      'HIRE-IN' || 'HIRE_IN' || 'VENDOR RENTAL' => 'HIRE-IN',
      'CN' || 'CREDIT NOTE' => 'CN',
      'DN' || 'DEBIT NOTE' => 'DN',
      'CLAIM' || 'DEDUCTION CLAIM' => 'CLAIM',
      _ => norm,
    };
    return tag(label, col, fontSize: fontSize, margin: margin);
  }

  /// Universal Shimmer Skeleton Loading Card Placeholder.
  /// Replaces generic CircularProgressIndicator spinners with instant, modern skeleton card shapes.
  static Widget skeletonCard(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 15,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 54,
                  height: 18,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: 210,
              height: 13,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 140,
              height: 12,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 130,
                  height: 14,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  width: 84,
                  height: 26,
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget skeletonListView(BuildContext context, {int count = 4}) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount: count,
      itemBuilder: (_, __) => skeletonCard(context),
    );
  }

  static Widget finRow(
    String label,
    String value, {
    Color? color,
    bool strike = false,
    bool bold = false,
    double fontSize = 12.5,
    EdgeInsetsGeometry padding = const EdgeInsets.only(bottom: 2),
  }) => Padding(
    padding: padding,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: fontSize, fontWeight: bold ? FontWeight.bold : FontWeight.normal), overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: kTabularStyle.copyWith(
              fontSize: fontSize,
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              decoration: strike ? TextDecoration.lineThrough : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  static Widget finSummaryBox(BuildContext context, {required List<Widget> children}) {
    final compact = AppProvider.of(context).isCompact;
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 6 : 8),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  static Widget orderBreakdownSection(
    BuildContext context, {
    required bool expandable,
    required bool isExpanded,
    required String summaryText,
    required List<Widget> breakdownChildren,
    String notes = '',
    bool hasNoteHint = false,
  }) {
    final compact = AppProvider.of(context).isCompact;
    final cs = Theme.of(context).colorScheme;
    final bodySmallColor = Theme.of(context).textTheme.bodySmall?.color;

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: (!expandable || isExpanded)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (notes.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: compact ? 2 : 4),
                    child: Text('${AppLocalizations.of(context).finNote}: $notes', style: TextStyle(color: bodySmallColor, fontSize: 12)),
                  ),
                SizedBox(height: compact ? 6 : 8),
                finSummaryBox(
                  context,
                  children: [
                    if (expandable) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context).finBreakdownUpper,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: cs.primary,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppLocalizations.of(context).finTapToHide,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: cs.primary),
                                ),
                                Icon(Icons.keyboard_arrow_up, size: 15, color: cs.primary),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 6, color: cs.outlineVariant.withValues(alpha: 0.5)),
                    ],
                    ...breakdownChildren,
                  ],
                ),
              ],
            )
          : Padding(
              padding: EdgeInsets.only(top: compact ? 5 : 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$summaryText${hasNoteHint ? ' • ${AppLocalizations.of(context).finNote}' : ''}',
                      style: kTabularStyle.copyWith(fontSize: 11.5, color: bodySmallColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context).finBreakdown, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.primary)),
                  Icon(Icons.keyboard_arrow_down, size: 16, color: cs.primary),
                ],
              ),
            ),
    );
  }

  static Widget transactionItemRow(
    BuildContext context, {
    required String label,
    String? subtitle,
    required bool isDone,
    bool isCancelled = false,
    String? trailingAmount,
    String? doneDateText,
    String? statusText,
  }) {
    final compact = AppProvider.of(context).isCompact;
    final muted = isCancelled || isDone;
    final strike = isCancelled ? TextDecoration.lineThrough : null;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final effectiveStatus = statusText ?? ((isDone && !isCancelled && doneDateText != null && doneDateText.isNotEmpty) ? doneDateText : null);
    final statusColor = isCancelled
        ? mutedColor
        : (isDone ? Colors.green : Colors.redAccent);
    if (subtitle != null || statusText != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 2.5 : 4.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1.5),
              child: Icon(
                isCancelled ? Icons.cancel : (isDone ? Icons.check_circle : Icons.radio_button_checked),
                size: compact ? 14 : 16,
                color: isCancelled ? Colors.redAccent : (isDone ? Colors.green : Colors.redAccent),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            decoration: strike,
                            color: isCancelled ? mutedColor : null,
                          ),
                        ),
                      ),
                      if (trailingAmount != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          trailingAmount,
                          style: kTabularStyle.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            decoration: strike,
                            color: isCancelled ? mutedColor : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if ((subtitle != null && subtitle.isNotEmpty) || effectiveStatus != null) ...[
                    const SizedBox(height: 1.5),
                    Row(
                      children: [
                        if (subtitle != null && subtitle.isNotEmpty)
                          Expanded(
                            child: Text(
                              subtitle,
                              style: kTabularStyle.copyWith(
                                fontSize: 11.5,
                                color: mutedColor,
                                decoration: strike,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        else
                          const Spacer(),
                        if (effectiveStatus != null) ...[
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 140),
                            child: Text(
                              effectiveStatus,
                              textAlign: TextAlign.end,
                              style: kTabularStyle.copyWith(
                                fontSize: 11,
                                color: statusColor,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 1.5 : 3.5),
      child: Row(
        children: [
          Icon(
            isCancelled ? Icons.cancel : (isDone ? Icons.check_circle : Icons.radio_button_checked),
            size: compact ? 14 : 16,
            color: isCancelled ? Colors.redAccent : (isDone ? Colors.green : Colors.redAccent),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: kTabularStyle.copyWith(
                fontSize: 12.5,
                decoration: strike,
                color: muted ? mutedColor : null,
              ),
            ),
          ),
          if (trailingAmount != null || effectiveStatus != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingAmount != null)
                  Text(
                    trailingAmount,
                    style: kTabularStyle.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      decoration: strike,
                      color: muted ? mutedColor : null,
                    ),
                  ),
                if (effectiveStatus != null)
                  Text(effectiveStatus, style: TextStyle(color: statusColor, fontSize: 11)),
              ],
            ),
        ],
      ),
    );
  }

  static Widget summaryStrip(
    BuildContext context, {
    required String label1,
    required String value1,
    required Color color1,
    String? label2,
    String? value2,
    Color? color2,
    required String countText,
    EdgeInsetsGeometry? margin,
  }) {
    final s = AppProvider.of(context);
    final subColor = Theme.of(context).textTheme.bodySmall?.color;
    return Card(
      margin: margin ?? EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, s.gapSm),
      child: Padding(
        padding: s.cardPadding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label1, style: TextStyle(fontSize: s.isCompact ? 12 : 13, color: subColor)),
                  const SizedBox(height: 2),
                  Text(value1, style: kTabularStyle.copyWith(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14 : 15, color: color1)),
                ],
              ),
            ),
            if (label2 != null && value2 != null)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label2, style: TextStyle(fontSize: s.isCompact ? 12 : 13, color: subColor)),
                    const SizedBox(height: 2),
                    Text(value2, style: kTabularStyle.copyWith(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14 : 15, color: color2)),
                  ],
                ),
              ),
            Text(countText, style: kTabularStyle.copyWith(fontSize: 12, color: subColor)),
          ],
        ),
      ),
    );
  }

  static Widget scopedBanner(BuildContext context, String text) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(s.isCompact ? 10 : 12, s.isCompact ? 8 : 12, s.isCompact ? 10 : 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.primary.withValues(alpha: 0.42)),
      ),
      child: Row(
        children: [
          Icon(Icons.link, size: 16, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  static void showOrderModePicker(
    BuildContext context, {
    required bool isVendor,
    int? initialPartyId,
    VoidCallback? onDone,
  }) {
    final s = appSettingsNotifier;
    final cs = Theme.of(context).colorScheme;
    final title = isVendor ? 'New Supplier Order' : 'New Customer Order';
    final subtitle = isVendor ? 'Accounts Payable (A/P)' : 'Accounts Receivable (A/R)';

    Widget optionCard({
      required Color color,
      required IconData icon,
      required String optTitle,
      required String optSubtitle,
      required VoidCallback onTap,
    }) {
      return Card(
        margin: EdgeInsets.only(bottom: s.gapSm),
        color: color.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: 1),
        ),
        child: ListTile(
          leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white, size: 20)),
          title: Text(optTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          subtitle: Text(optSubtitle, style: const TextStyle(fontSize: 11.5)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Theme.of(ctx).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant, width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.all(s.isCompact ? 14 : 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(isVendor ? Icons.add_shopping_cart : Icons.playlist_add, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(subtitle, style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              SizedBox(height: s.gapSm),
              if (!isVendor) ...[
                optionCard(
                  color: Colors.blue,
                  icon: Icons.handshake_outlined,
                  optTitle: 'Rental Order',
                  optSubtitle: 'Rent items out (daily/monthly, tracks return)',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => NewCustomerOrderScreen(orderMode: 'rental', initialCustomerId: initialPartyId))).then((_) => onDone?.call());
                  },
                ),
                Card(
                  margin: EdgeInsets.zero,
                  color: Colors.teal.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.teal, width: 1),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.point_of_sale, color: Colors.white, size: 20)),
                    title: Text(AppLocalizations.of(ctx).modeDirectSaleTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(AppLocalizations.of(ctx).modeDirectSaleSubtitle, style: const TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => NewCustomerOrderScreen(orderMode: 'sale', initialCustomerId: initialPartyId))).then((_) => onDone?.call());
                    },
                  ),
                ),
              ] else ...[
                optionCard(
                  color: Colors.orange,
                  icon: Icons.add_shopping_cart,
                  optTitle: 'Purchase Order (Buy)',
                  optSubtitle: 'Buy stock permanently (adds to inventory)',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => NewVendorOrderScreen(orderMode: 'purchase', initialSupplierId: initialPartyId))).then((_) => onDone?.call());
                  },
                ),
                Card(
                  margin: EdgeInsets.zero,
                  color: Colors.purple.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.purple, width: 1),
                  ),
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: Colors.purple, child: Icon(Icons.assignment_return_outlined, color: Colors.white, size: 20)),
                    title: Text(AppLocalizations.of(ctx).modeHireInTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text(AppLocalizations.of(ctx).modeHireInSubtitle, style: const TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => NewVendorOrderScreen(orderMode: 'rental', initialSupplierId: initialPartyId))).then((_) => onDone?.call());
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  }

  static void showLedgerViewPicker(
    BuildContext context, {
    String ledgerType = 'Customer Ledger (A/R)',
    int? orderId,
    int? fallbackRentalId,
    String? displayDocNumber,
    VoidCallback? onReturn,
  }) {
    final s = appSettingsNotifier;
    final cs = Theme.of(context).colorScheme;
    final docLabel = displayDocNumber != null && displayDocNumber.isNotEmpty ? '  |  $displayDocNumber' : '';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Theme.of(ctx).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: cs.outlineVariant, width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.all(s.isCompact ? 14 : 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.receipt_long, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(ctx).ledgerViewPickerTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('$ledgerType$docLabel', style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(),
              SizedBox(height: s.gapSm),
              Card(
                margin: EdgeInsets.only(bottom: s.gapSm),
                color: Colors.blue.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.blue, width: 1),
                ),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.history, color: Colors.white, size: 20)),
                  title: Text(AppLocalizations.of(ctx).ledgerViewHistoryTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(AppLocalizations.of(ctx).ledgerViewHistorySubtitle, style: const TextStyle(fontSize: 11.5)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentLedgerScreen(
                      initialLedgerType: ledgerType,
                      initialTabIndex: 1,
                      initialOrderId: orderId,
                      initialFallbackRentalId: fallbackRentalId,
                      initialDisplayDocNumber: displayDocNumber,
                    ))).then((_) => onReturn?.call());
                  },
                ),
              ),
              Card(
                margin: EdgeInsets.zero,
                color: Colors.orange.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Colors.orange, width: 1),
                ),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.account_balance_wallet, color: Colors.white, size: 20)),
                  title: Text(AppLocalizations.of(ctx).ledgerViewOutstandingTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(AppLocalizations.of(ctx).ledgerViewOutstandingSubtitle, style: const TextStyle(fontSize: 11.5)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentLedgerScreen(
                      initialLedgerType: ledgerType,
                      initialTabIndex: 0,
                      initialOrderId: orderId,
                      initialFallbackRentalId: fallbackRentalId,
                      initialDisplayDocNumber: displayDocNumber,
                    ))).then((_) => onReturn?.call());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }

  static Future<DateTime?> pickDate(
    BuildContext context,
    DateTime initialDate, {
    DateTime? firstDate,
    DateTime? lastDate,
    String? helpText,
  }) {
    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      helpText: helpText,
    );
  }

  static Future<DateTime?> pickDateWithCurrentTime(
    BuildContext context,
    DateTime initialDate, {
    DateTime? firstDate,
    DateTime? lastDate,
    String? helpText,
  }) async {
    final p = await pickDate(
      context,
      initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
    );
    if (p == null) return null;
    return DateTime(p.year, p.month, p.day, initialDate.hour, initialDate.minute, initialDate.second);
  }

  static Future<void> openPdfDocument(
    BuildContext context, {
    required Future<Uint8List> Function(String pageSize) buildPdf,
    required String previewTitle,
    required String shareFilename,
    String loadingMessage = 'Generating PDF...',
    bool share = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final size = await pickPdfSize(context);
    if (size == null || !context.mounted) return;

    messenger.showSnackBar(SnackBar(content: Text(loadingMessage)));
    try {
      final bytes = await buildPdf(size);
      if (share) {
        await Printing.sharePdf(bytes: bytes, filename: shareFilename);
      } else {
        if (!context.mounted) return;
        final is57mm = size == '57mm';
        await nav.push(MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(previewTitle)),
            body: PdfPreview(
              build: (_) async => bytes,
              initialPageFormat: is57mm ? PdfPageFormat.roll57 : PdfPageFormat.a4,
              dpi: is57mm ? 360.0 : 260.0,
              maxPageWidth: null,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              pdfFileName: shareFilename,
            ),
          ),
        ));
      }
    } catch (e) {
      if (context.mounted) messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  static Widget documentCard(
    BuildContext context, {
    required IconData icon,
    required String partyName,
    required String docNumber,
    String refNumber = '',
    String? copyDocValue,
    String? copyRefValue,
    String? copyRefLabel,
    String? orderModeTag,
    Color? orderModeColor,
    required String dateText,
    required String amountText,
    Color? amountColor,
    Color? statusColor,
    bool isCancelled = false,
    int attachmentCount = 0,
    required VoidCallback onPdf,
    required VoidCallback onShare,
    required VoidCallback onAttachments,
    VoidCallback? onOpenLedger,
    VoidCallback? onOpenParty,
    String partyType = 'Customer',
  }) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bodySmallColor = Theme.of(context).textTheme.bodySmall?.color;
    final avatarBg = isCancelled
        ? Colors.red.withValues(alpha: 0.15)
        : (statusColor != null ? statusColor.withValues(alpha: 0.15) : cs.primaryContainer);
    final avatarFg = isCancelled
        ? Colors.redAccent
        : (statusColor ?? cs.primary);

    return Card(
      margin: EdgeInsets.only(bottom: s.gapSm),
      child: Padding(
        padding: s.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: s.isCompact ? 18 : 20,
              backgroundColor: avatarBg,
              child: Icon(icon, size: s.isCompact ? 18 : 20, color: avatarFg),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          partyName,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (orderModeTag != null && orderModeTag.isNotEmpty)
                        AppUI.orderModeTag(
                          orderModeTag,
                          fontSize: 9.5,
                          margin: const EdgeInsets.only(left: 4),
                        ),
                      if (isCancelled)
                        AppUI.tag(
                          'CANCELLED',
                          Colors.redAccent,
                          fontSize: 9.5,
                          margin: const EdgeInsets.only(left: 4),
                        ),
                      const SizedBox(width: 2),
                      InkWell(
                        onTap: onPdf,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: Icon(Icons.picture_as_pdf_outlined, size: 18, color: cs.primary),
                        ),
                      ),
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          tooltip: 'Options',
                          icon: const Icon(Icons.more_vert, size: 19),
                          onSelected: (v) {
                            if (v == 'share') onShare();
                            if (v == 'attachments') onAttachments();
                            if (v == 'ledger') onOpenLedger?.call();
                            if (v == 'party') onOpenParty?.call();
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'share',
                              child: Row(
                                children: [
                                  Icon(Icons.share_outlined, size: 18, color: cs.secondary),
                                  const SizedBox(width: 8),
                                  Text(AppLocalizations.of(context).menuSharePdf),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'attachments',
                              child: Row(
                                children: [
                                  Icon(Icons.attach_file, size: 18, color: attachmentCount > 0 ? Colors.teal : cs.onSurfaceVariant),
                                  const SizedBox(width: 8),
                                  Text(attachmentCount > 0 ? 'Proof ($attachmentCount)' : AppLocalizations.of(context).menuAttachProof),
                                ],
                              ),
                            ),
                            if (onOpenLedger != null)
                              PopupMenuItem(
                                value: 'ledger',
                                child: Row(
                                  children: [
                                    Icon(Icons.account_balance_wallet_outlined, size: 18, color: cs.primary),
                                    const SizedBox(width: 8),
                                    Text(AppLocalizations.of(context).menuOpenPaymentLedger, style: TextStyle(color: cs.primary)),
                                  ],
                                ),
                              ),
                            if (onOpenParty != null)
                              PopupMenuItem(
                                value: 'party',
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 18),
                                    const SizedBox(width: 8),
                                    Text(partyType == 'Supplier' ? AppLocalizations.of(context).menuSupplierProfile : AppLocalizations.of(context).menuCustomerProfile),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      copyableInline(
                        context,
                        text: docNumber,
                        copyValue: copyDocValue ?? docNumber,
                        copyLabel: 'Document No.',
                        style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary, fontSize: 12.5),
                      ),
                      if (refNumber.isNotEmpty)
                        copyableInline(
                          context,
                          text: 'ref $refNumber',
                          copyValue: copyRefValue ?? '',
                          copyLabel: copyRefLabel ?? 'Reference',
                          style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.normal, fontSize: 11.5, color: bodySmallColor),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(dateText, style: TextStyle(color: bodySmallColor, fontSize: 12)),
                  const SizedBox(height: 3),
                  Text(
                    amountText,
                    style: kTabularStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: isCancelled ? bodySmallColor : (amountColor ?? Theme.of(context).textTheme.bodyMedium?.color),
                      decoration: isCancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget attachmentIconButton(
    BuildContext context, {
    required int count,
    required VoidCallback onPressed,
    String tooltip = 'Attachments',
    EdgeInsetsGeometry? padding,
    BoxConstraints? constraints,
    double badgeOffset = 6,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.attach_file, size: 20),
          tooltip: tooltip,
          padding: padding,
          constraints: constraints,
          onPressed: onPressed,
        ),
        if (count > 0)
          Positioned(
            right: badgeOffset,
            top: badgeOffset,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(color: Colors.amber, shape: BoxShape.circle),
                constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                child: Text(
                  '$count',
                  style: const TextStyle(color: Colors.black, fontSize: 9.5, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget cardActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final compact = AppProvider.of(context).isCompact;
    return ElevatedButton.icon(
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.14),
        foregroundColor: color,
        minimumSize: Size(0, compact ? 30 : 34),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
    );
  }

  static PopupMenuItem<String> ledgerMenuItem(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    return PopupMenuItem<String>(
      value: 'ledger',
      child: Row(
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 18, color: c),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context).menuViewLedger, style: TextStyle(color: c)),
        ],
      ),
    );
  }

  static Future<bool> confirmHighRiskParty(
    BuildContext context, {
    required String partyType,
    required bool isBlacklisted,
    double badDebt = 0.0,
  }) async {
    if (!isBlacklisted && badDebt <= 0) return true;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red),
          const SizedBox(width: 8),
          Text('High Risk $partyType'),
        ]),
        content: Text(
          'Warning:\n\n'
          '${isBlacklisted ? '• This ${partyType.toLowerCase()} is strictly BLACKLISTED.\n' : ''}'
          '${badDebt > 0 ? '• Prior bad debt / write-off: ${formatMoney(badDebt)}.\n' : ''}'
          '\nDo you really want to proceed with this order?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(ctx).payCancelBtn)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx).riskProceedAnyway),
          ),
        ],
      ),
    );
    return proceed == true;
  }

  static Future<List<({String name, Uint8List bytes})>> pickStagedAttachments() async {
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'xlsx', 'xls', 'csv', 'doc', 'docx', 'txt', 'zip'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return const [];
    final added = <({String name, Uint8List bytes})>[];
    for (final pf in res.files) {
      Uint8List? b = pf.bytes;
      if (b == null && pf.path != null) {
        b = await File(pf.path!).readAsBytes();
      }
      if (b != null && b.isNotEmpty) {
        added.add((name: pf.name, bytes: b));
      }
    }
    return added;
  }

  static Widget buildStagedAttachmentsRow(
    BuildContext context, {
    required List<({String name, Uint8List bytes})> attachments,
    required VoidCallback onAdd,
    required void Function(int index) onRemove,
    String emptyLabel = 'Attach File / PDF',
  }) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.attach_file, size: 18),
          label: Text(attachments.isEmpty ? emptyLabel : 'Attach More (${attachments.length})'),
        ),
        const SizedBox(width: 8),
        if (attachments.isNotEmpty)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < attachments.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InputChip(
                        label: Text(attachments[i].name, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
                        onDeleted: () => onRemove(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static Widget buildOrderTotalsCard(
    BuildContext context, {
    required String subtotalLabel,
    required double subtotal,
    required String taxLabel,
    required double taxAmount,
    required String totalLabel,
    required String totalText,
    List<({String label, String amountText})>? breakdownRows,
    Color? totalValueColor,
  }) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bodySmallColor = cs.onSurfaceVariant;
    final labelStyle = TextStyle(fontSize: 12.5, color: bodySmallColor, fontWeight: FontWeight.w500);
    final valStyle = kTabularStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface);
    final bool isMixedBreakdown = breakdownRows != null && breakdownRows.isNotEmpty;

    return Container(
      margin: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 0),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      padding: EdgeInsets.symmetric(horizontal: s.isCompact ? 10 : 12, vertical: s.isCompact ? 8 : 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMixedBreakdown) ...[
            for (int i = 0; i < breakdownRows.length; i++) ...[
              if (i > 0) const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(breakdownRows[i].label, style: labelStyle, overflow: TextOverflow.ellipsis, maxLines: 1)),
                  const SizedBox(width: 8),
                  Text(breakdownRows[i].amountText, style: valStyle.copyWith(color: cs.primary)),
                ],
              ),
            ],
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(subtotalLabel, style: labelStyle, overflow: TextOverflow.ellipsis, maxLines: 1)),
                const SizedBox(width: 8),
                Text(formatMoney(subtotal), style: valStyle),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(taxLabel, style: labelStyle, overflow: TextOverflow.ellipsis, maxLines: 1)),
                const SizedBox(width: 8),
                Text('+ ${formatMoney(taxAmount)}', style: valStyle.copyWith(color: bodySmallColor)),
              ],
            ),
          ],
          Divider(height: s.isCompact ? 10 : 12, thickness: 0.8, color: cs.outlineVariant.withValues(alpha: 0.55)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  totalLabel,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: cs.onSurface, letterSpacing: 0.2),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                totalText,
                style: isMixedBreakdown
                    ? TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: bodySmallColor)
                    : kTabularStyle.copyWith(fontWeight: FontWeight.w700, fontSize: 16.5, color: totalValueColor ?? cs.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget buildOrderEditorBody({
    required BuildContext context,
    required String detailsTitle,
    required bool isFormExpanded,
    required VoidCallback onToggleFormExpanded,
    required List<Widget> detailChildren,
    required String itemsSectionTitle,
    required Widget lineItemsList,
    required Widget totalsCard,
    required String saveLabel,
    required VoidCallback onSave,
  }) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(detailsTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis)),
                    TextButton.icon(
                      onPressed: onToggleFormExpanded,
                      icon: Icon(isFormExpanded ? Icons.expand_less : Icons.expand_more),
                      label: Text(isFormExpanded ? 'Hide' : 'Show'),
                    ),
                  ],
                ),
              ),
              if (isFormExpanded)
                Padding(
                  padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, s.gapSm),
                  child: Column(children: detailChildren),
                ),
              Container(
                width: double.infinity,
                color: cs.surfaceContainerHighest,
                padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left, vertical: s.isCompact ? 8 : 10),
                child: Text(itemsSectionTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              lineItemsList,
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(top: s.gapSm),
                child: totalsCard,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, s.gapMd),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: Text(saveLabel),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: onSave,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static List<Widget> buildBankDetailsFields({
    required String countryCode,
    required TextEditingController bankNameC,
    required TextEditingController bankAccountNameC,
    required TextEditingController bankAccountNoC,
    required TextEditingController bankCodeC,
    required TextEditingController bankExtraC,
    required TextEditingController upiIdC,
    required TextEditingController upiNameC,
    required TextEditingController paymentLinkC,
  }) {
    final rMeta = regionMeta(countryCode);
    final supportsUpi = rMeta['supportsUpi'] == true;
    return [
      buildTextField(controller: bankNameC, label: 'Bank Name', icon: Icons.account_balance_outlined),
      buildTextField(controller: bankAccountNameC, label: 'Account Holder Name', icon: Icons.person_outline),
      buildTextField(controller: bankAccountNoC, label: rMeta['bankAccountLabel'] as String, icon: Icons.numbers),
      buildTextField(controller: bankCodeC, label: rMeta['bankCodeLabel'] as String, icon: Icons.pin_outlined),
      buildTextField(controller: bankExtraC, label: rMeta['bankExtraLabel'] as String, icon: Icons.info_outline),
      if (supportsUpi) ...[
        buildTextField(controller: upiIdC, label: 'UPI ID (e.g. 9999999999@ybl)', icon: Icons.qr_code_2),
        buildTextField(controller: upiNameC, label: 'UPI Account Name', icon: Icons.person),
      ] else
        buildTextField(
          controller: paymentLinkC,
          label: 'Payment Link / QR URL (Optional)',
          icon: Icons.qr_code_2,
          type: TextInputType.url,
        ),
    ];
  }

  static const List<({String label, int? days})> paymentTermPresets = [
    (label: 'Off', days: null),
    (label: 'Due on Receipt', days: 0),
    (label: 'NET 7', days: 7),
    (label: 'NET 15', days: 15),
    (label: 'NET 30', days: 30),
    (label: 'NET 45', days: 45),
    (label: 'NET 60', days: 60),
    (label: 'Custom', days: -1),
  ];

  static String paymentTermPresetFor(int? days) {
    if (days == null || days < 0) return 'Off';
    for (final p in paymentTermPresets) {
      if (p.days == days) return p.label;
    }
    return 'Custom';
  }

  static int? resolvePaymentTermDays(String preset, TextEditingController customController) {
    if (preset == 'Off') return null;
    if (preset == 'Custom') {
      final parsed = int.tryParse(customController.text.trim());
      return (parsed != null && parsed >= 0) ? parsed : null;
    }
    for (final p in paymentTermPresets) {
      if (p.label == preset) return p.days;
    }
    return null;
  }

  static List<Widget> buildPaymentTermsField({
    required BuildContext context,
    required String preset,
    required TextEditingController customController,
    required ValueChanged<String> onPresetChanged,
    String label = 'Payment Terms',
  }) {
    final s = AppProvider.of(context);
    return [
      Padding(
        padding: EdgeInsets.only(bottom: s.gapSm),
        child: DropdownButtonFormField<String>(
          initialValue: preset,
          isExpanded: true,
          decoration: inputDecoration(label, i: Icons.event_repeat_outlined),
          items: paymentTermPresets
              .map((p) => DropdownMenuItem<String>(
                    value: p.label,
                    child: Text(
                      p.label == 'Due on Receipt' ? 'Due on Receipt (0 days)' : p.label,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onPresetChanged(v);
          },
        ),
      ),
      if (preset == 'Custom')
        buildTextField(
          controller: customController,
          label: 'Custom Terms (Days) *',
          icon: Icons.schedule_outlined,
          type: TextInputType.number,
          validator: (v) {
            final n = int.tryParse(v?.trim() ?? '');
            return (n == null || n < 1 || n > 999) ? 'Enter 1 - 999 days' : null;
          },
        ),
    ];
  }

  static Future<bool> showPartyFormDialog(
    BuildContext context, {
    required String partyType,
    Map<String, dynamic>? existing,
    int initialAttachmentCount = 0,
  }) async {
    final biz = await DatabaseHelper.getBusinessInfo();
    if (!context.mounted) return false;
    final isTax = (biz['taxType'] ?? 'none') != 'none';
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final isEdit = existing != null;

    final nC = TextEditingController(text: existing?['name'] ?? '');
    final p1C = TextEditingController(text: existing?['phone'] ?? '');
    final p2C = TextEditingController(text: existing?['phone2'] ?? '');
    final eC = TextEditingController(text: existing?['email'] ?? '');
    final aC = TextEditingController(text: existing?['address'] ?? '');
    final ntC = TextEditingController(text: existing?['notes'] ?? '');
    final tC = TextEditingController(text: existing?['taxRegNo'] ?? '');
    final bnC = TextEditingController(text: existing?['bankName'] ?? '');
    final baNameC = TextEditingController(text: existing?['bankAccountName'] ?? '');
    final baNoC = TextEditingController(text: existing?['bankAccountNo'] ?? '');
    final bcC = TextEditingController(text: existing?['bankCode'] ?? '');
    final beC = TextEditingController(text: existing?['bankExtra'] ?? '');
    final upiC = TextEditingController(text: existing?['upiId'] ?? '');
    final upiNameC = TextEditingController(text: existing?['upiName'] ?? '');
    final payLinkC = TextEditingController(text: existing?['paymentLink'] ?? '');
    final existingTermDays = existing?['paymentTermDays'] as int?;
    String termPreset = paymentTermPresetFor(existingTermDays);
    final customTermC = TextEditingController(
      text: (termPreset == 'Custom' && existingTermDays != null) ? existingTermDays.toString() : '',
    );

    bool isBl = (existing?['isBlacklisted'] as int? ?? 0) == 1;
    final hasBankDetails = [
      bnC.text,
      baNameC.text,
      baNoC.text,
      bcC.text,
      beC.text,
      upiC.text,
      upiNameC.text,
      payLinkC.text,
    ].any((v) => v.trim().isNotEmpty);

    final stagedAttachments = <({String name, Uint8List bytes})>[];
    int existingAttCount = initialAttachmentCount;
    bool changed = false;

    await showFormDialog(
      context,
      title: isEdit ? 'Edit $partyType' : 'Add $partyType',
      onSave: () async {
        String cNum = existing?['customerNumber'] as String? ?? '';
        if (cNum.isEmpty) {
          final s = appSettingsNotifier;
          if (partyType == 'Customer') {
            cNum = '${s.customerPrefix}${s.customerSequence.toString().padLeft(4, '0')}';
            s.setCustomerSequence(s.customerSequence + 1);
          } else if (partyType == 'Supplier') {
            cNum = '${s.supplierPrefix}${s.supplierSequence.toString().padLeft(4, '0')}';
            s.setSupplierSequence(s.supplierSequence + 1);
          }
        }

        final resolvedTermDays = resolvePaymentTermDays(termPreset, customTermC);

        if (isEdit) {
          await DatabaseHelper.updateCustomer(
            existing['id'],
            nC.text.trim(),
            p1C.text.trim(),
            p2C.text.trim(),
            eC.text.trim(),
            aC.text.trim(),
            notes: ntC.text.trim(),
            joinedDate: existing['joinedDate'] ?? '',
            isBlacklisted: isBl ? 1 : 0,
            partyType: partyType,
            taxRegNo: tC.text.trim(),
            customerNumber: cNum,
            bankName: bnC.text.trim(),
            bankAccountName: baNameC.text.trim(),
            bankAccountNo: baNoC.text.trim(),
            bankCode: bcC.text.trim(),
            bankExtra: beC.text.trim(),
            upiId: upiC.text.trim(),
            upiName: upiNameC.text.trim(),
            paymentLink: payLinkC.text.trim(),
            updatePaymentTerms: true,
            paymentTermDays: resolvedTermDays,
          );
        } else {
          final newId = await DatabaseHelper.insertCustomer(
            nC.text.trim(),
            p1C.text.trim(),
            p2C.text.trim(),
            eC.text.trim(),
            aC.text.trim(),
            notes: ntC.text.trim(),
            partyType: partyType,
            taxRegNo: tC.text.trim(),
            customerNumber: cNum,
            bankName: bnC.text.trim(),
            bankAccountName: baNameC.text.trim(),
            bankAccountNo: baNoC.text.trim(),
            bankCode: bcC.text.trim(),
            bankExtra: beC.text.trim(),
            upiId: upiC.text.trim(),
            upiName: upiNameC.text.trim(),
            paymentLink: payLinkC.text.trim(),
            paymentTermDays: resolvedTermDays,
          );
          for (final att in stagedAttachments) {
            await DatabaseHelper.saveVerifiedAttachment(
              entityType: 'party',
              entityId: newId,
              originalName: att.name,
              bytes: att.bytes,
            );
          }
        }
        changed = true;
      },
      children: [
        buildTextField(controller: nC, label: 'Name *', validator: (v) => v?.trim().isEmpty == true ? 'Required' : null),
        if (isTax) buildTextField(controller: tC, label: '${DatabaseHelper.taxRegLabel(biz['taxType'])} (Optional)', icon: Icons.badge_outlined),
        StatefulBuilder(
          builder: (ctx, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: buildPaymentTermsField(
              context: ctx,
              preset: termPreset,
              customController: customTermC,
              onPresetChanged: (v) => setSt(() => termPreset = v),
              label: partyType == 'Supplier' ? 'Default Bill Payment Terms' : 'Default Invoice Payment Terms',
            ),
          ),
        ),
        buildTextField(controller: p1C, label: 'Primary Phone', type: TextInputType.phone),
        buildTextField(controller: p2C, label: 'Alternate Phone', type: TextInputType.phone),
        buildTextField(controller: eC, label: 'Email', type: TextInputType.emailAddress),
        buildTextField(controller: aC, label: 'Address'),
        AppUI.buildNotesField(controller: ntC, label: AppLocalizations.of(context).orderLabelNotes),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(top: 6),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Icon(Icons.account_balance_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
          title: Text(
            'Bank Account & Payment Details',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
          ),
          subtitle: Text(
            hasBankDetails ? 'Configured (tap to edit)' : 'Optional (tap to add)',
            style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
          ),
          initiallyExpanded: hasBankDetails,
          children: buildBankDetailsFields(
            countryCode: countryCode,
            bankNameC: bnC,
            bankAccountNameC: baNameC,
            bankAccountNoC: baNoC,
            bankCodeC: bcC,
            bankExtraC: beC,
            upiIdC: upiC,
            upiNameC: upiNameC,
            paymentLinkC: payLinkC,
          ),
        ),
        if (isEdit)
          StatefulBuilder(
            builder: (ctx, setSt) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Blacklist Party'),
              value: isBl,
              activeThumbColor: Colors.red,
              onChanged: (v) => setSt(() => isBl = v),
            ),
          ),
        if (!isEdit)
          StatefulBuilder(
            builder: (ctx, setSt) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: buildStagedAttachmentsRow(
                ctx,
                attachments: stagedAttachments,
                emptyLabel: 'Attach KYC / Doc',
                onAdd: () async {
                  final added = await pickStagedAttachments();
                  if (added.isNotEmpty) setSt(() => stagedAttachments.addAll(added));
                },
                onRemove: (idx) => setSt(() => stagedAttachments.removeAt(idx)),
              ),
            ),
          )
        else
          StatefulBuilder(
            builder: (ctx, setSt) => Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: Text(existingAttCount > 0 ? 'Manage Documents ($existingAttCount)' : 'Attach KYC / Documents'),
                  onPressed: () async {
                    final partyId = existing['id'] as int;
                    final titleName = nC.text.trim().isNotEmpty ? nC.text.trim() : (existing['name'] as String? ?? partyType);
                    await AttachmentSheet.show(
                      ctx,
                      entityType: 'party',
                      entityId: partyId,
                      title: 'Docs — $titleName',
                    );
                    final counts = await DatabaseHelper.getAttachmentCountsByEntity('party');
                    changed = true;
                    setSt(() => existingAttCount = counts[partyId] ?? 0);
                  },
                ),
              ),
            ),
          ),
      ],
    );
    disposeAfterDialog([
      nC, p1C, p2C, eC, aC, ntC, tC, customTermC,
      bnC, baNameC, baNoC, bcC, beC, upiC, upiNameC, payLinkC,
    ]);
    return changed;
  }
}

// ========Universal Payment Label========

class _PaymentLabel extends StatelessWidget {
  final String method;
  const _PaymentLabel(this.method);
  @override
  Widget build(BuildContext context) {
    if (method.isEmpty) return const SizedBox.shrink();
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('  |  '),
      Text(method, style: const TextStyle(color: Colors.blue)),
    ]);
  }
}

// ========Universal Attachment Sheet (POs, Orders, Expenses, Parties, Accounts)========
class AttachmentSheet extends StatefulWidget {
  final String entityType;
  final int entityId;
  final String title;
  const AttachmentSheet({super.key, required this.entityType, required this.entityId, required this.title});

  static Future<void> show(BuildContext context, {required String entityType, required int entityId, required String title}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: AttachmentSheet(entityType: entityType, entityId: entityId, title: title),
      ),
    );
  }

  @override
  State<AttachmentSheet> createState() => _AttachmentSheetState();
}

class _AttachmentSheetState extends State<AttachmentSheet> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final list = await DatabaseHelper.getAttachmentsForEntity(widget.entityType, widget.entityId);
    if (!mounted) return;
    setState(() { _items = list; _loading = false; });
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _addFiles() async {
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'xlsx', 'xls', 'csv', 'doc', 'docx', 'txt', 'zip'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;

    setState(() => _busy = true);
    int savedCount = 0;
    try {
      for (final pf in res.files) {
        Uint8List? bytes = pf.bytes;
        if (bytes == null && pf.path != null) {
          bytes = await File(pf.path!).readAsBytes();
        }
        if (bytes == null || bytes.isEmpty) continue;
        await DatabaseHelper.saveVerifiedAttachment(
          entityType: widget.entityType,
          entityId: widget.entityId,
          originalName: pf.name,
          bytes: bytes,
        );
        savedCount++;
      }
      if (!mounted) return;
      if (savedCount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).attSavedVerifiedToast(savedCount.toString()))));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).attErrorToast(e.toString()))));
    } finally {
      if (mounted) setState(() => _busy = false);
      _load();
    }
  }

  Future<void> _verifyAndRepair() async {
    setState(() => _busy = true);
    final report = await DatabaseHelper.diagnoseAndRepairAttachments();
    if (!mounted) return;
    setState(() => _busy = false);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).attVerifySummaryToast('${report['verified']}', '${report['missing']}', '${report['corrupted']}', '${report['recovered']}'))),
    );
  }

  Future<void> _deleteAttachment(Map<String, dynamic> att) async {
    final l10n = AppLocalizations.of(context);
    final name = att['originalName'] as String? ?? 'Attachment';
    final confirmed = await _confirmDialog(
      context,
      title: l10n.attDeleteTitle,
      message: l10n.attDeleteConfirm(name),
      confirmLabel: l10n.attDeleteBtn,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await DatabaseHelper.deleteAttachment(att['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).attRemovedToast(name))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).attDeleteFailedToast(e.toString()))));
    } finally {
      if (mounted) setState(() => _busy = false);
      _load();
    }
  }

  Future<void> _openPreview(Map<String, dynamic> att) async {
    if (att['valid'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).attCannotOpenToast('${att['status']}'))));
      return;
    }
    final filePath = att['filePath'] as String? ?? '';
    final mime = (att['mimeType'] as String? ?? '').toLowerCase();
    final name = att['originalName'] as String? ?? 'Attachment';
    final file = File(filePath);
    if (!await file.exists()) return;

    if (mime == 'application/pdf' || name.toLowerCase().endsWith('.pdf')) {
      final bytes = await file.readAsBytes();
      await Printing.layoutPdf(name: name, onLayout: (_) async => bytes);
    } else if (mime.startsWith('image/')) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (dCtx) => Dialog(
          insetPadding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(name, style: const TextStyle(fontSize: 15), overflow: TextOverflow.ellipsis),
                leading: IconButton(icon: const Icon(Icons.close), tooltip: AppLocalizations.of(dCtx).closeLabel, onPressed: () => Navigator.pop(dCtx)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: AppLocalizations.of(dCtx).attShareTooltip,
                    onPressed: () => Share.shareXFiles([XFile(filePath)], subject: name),
                  ),
                ],
              ),
              Flexible(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Image.file(file, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      await Share.shareXFiles([XFile(filePath)], subject: name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Icon(Icons.attach_file, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis),
                      Text(l10n.attScopedSubtitle(_items.length.toString()), style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.attVerifyRecoverTooltip,
                  icon: const Icon(Icons.verified_user_outlined),
                  onPressed: _busy ? null : _verifyAndRepair,
                ),
                ElevatedButton.icon(
                  onPressed: _busy ? null : _addFiles,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: Text(l10n.attAddBtn),
                ),
              ],
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? AppUI.skeletonListView(context)
                : _items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('No documents, PDFs, or images attached yet.\nTap "Add" to store a verified copy inside app storage.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final att = _items[i];
                      final valid = att['valid'] == true;
                      final status = att['status'] as String? ?? 'unknown';
                      final mime = (att['mimeType'] as String? ?? '').toLowerCase();
                      final isImg = mime.startsWith('image/');
                      final isPdf = mime == 'application/pdf';
                      final filePath = att['filePath'] as String? ?? '';
                      final sizeStr = _formatBytes((att['byteSize'] as num?)?.toInt() ?? 0);
                      final hashShort = ((att['sha256'] as String? ?? '').length >= 8) ? (att['sha256'] as String).substring(0, 8) : '';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          onTap: () => _openPreview(att),
                          leading: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: valid ? Theme.of(context).colorScheme.surfaceContainerHighest : Colors.red.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: valid && isImg && filePath.isNotEmpty
                                ? Image.file(File(filePath), fit: BoxFit.cover)
                                : Icon(
                                    !valid ? Icons.error_outline : (isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file),
                                    color: !valid ? Colors.redAccent : (isPdf ? Colors.redAccent : Theme.of(context).colorScheme.primary),
                                  ),
                          ),
                          title: Text(att['originalName'] as String? ?? 'File', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$sizeStr  |  ${DatabaseHelper.formatDateString(att['createdAt'] as String?)}${hashShort.isNotEmpty ? '  |  #$hashShort' : ''}', style: const TextStyle(fontSize: 11)),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: (valid ? Colors.green : Colors.redAccent).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  valid ? 'Verified SHA-256' : 'Error: $status',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: valid ? Colors.green : Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (valid && filePath.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.share, size: 19),
                                  tooltip: 'Share',
                                  onPressed: () => Share.shareXFiles([XFile(filePath)], subject: att['originalName'] as String? ?? 'Attachment'),
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 19, color: Colors.redAccent),
                                tooltip: 'Delete',
                                onPressed: _busy ? null : () => _deleteAttachment(att),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// =============================
// V. PRIMARY TABS (USER DAILY FLOW)
// =============================


// ========Dashboard Screen========
class DashboardScreen extends StatefulWidget {
  final ScrollController? scrollController;
  final ValueChanged<int>? onSwitchTab;
  const DashboardScreen({super.key, this.scrollController, this.onSwitchTab});
  @override State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _overdueRentals = [], _overduePOs = [], _topCustomers = [];
  double _pendingCollections = 0.0;
  double _pendingPayables = 0.0;
  bool _loading = true; String? _error;
  bool _bizNameEmpty = false;
  bool _setupDismissed = false;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      final od = appSettingsNotifier.overdueDays;
      final data = await DatabaseHelper.getDashboardData();
      final overdue = await DatabaseHelper.getOverdueRentals(od);
      final overduePOs = await DatabaseHelper.getOverduePurchaseOrders();
      final stats = await DatabaseHelper.getDashboardStats(overdueDays: od);
      final biz = await DatabaseHelper.getBusinessInfo();
      final prefs = await SharedPreferences.getInstance();
      final activeDb = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
      final dismissed = prefs.getBool('dismiss_setup_$activeDb') ?? false;
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _pendingCollections = (data['pendingCollections'] as num?)?.toDouble() ?? 0.0;
        _pendingPayables = (data['pendingPayables'] as num?)?.toDouble() ?? 0.0;
        _topCustomers = data['topCustomers'];
        _overdueRentals = overdue;
        _overduePOs = overduePOs;
        _bizNameEmpty = (biz['name'] as String? ?? '').trim().isEmpty;
        _setupDismissed = dismissed;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() { _error = 'Failed to load dashboard data.\nPlease try again.'; _loading = false; });
    }
  }

  Future<void> _dismissSetup() async {
    final prefs = await SharedPreferences.getInstance();
    final activeDb = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    await prefs.setBool('dismiss_setup_$activeDb', true);
    if (mounted) setState(() => _setupDismissed = true);
  }

  void _nav(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  final Map<String, _QuickAction> _allActions = const {
    'New Rental': _QuickAction(icon: Icons.playlist_add, label: 'New Rental', onTap: _dummy),
    'New PO': _QuickAction(icon: Icons.add_shopping_cart, label: 'New PO', onTap: _dummy),
    'Ledgers': _QuickAction(icon: Icons.account_balance_wallet, label: 'Ledgers', onTap: _dummy),
    'Biz Info': _QuickAction(icon: Icons.store, label: 'Biz Info', onTap: _dummy),
    'Proforma': _QuickAction(icon: Icons.receipt_long, label: 'Proforma', onTap: _dummy),
    'Invoice': _QuickAction(icon: Icons.request_quote, label: 'Invoice', onTap: _dummy),
    'Parties': _QuickAction(icon: Icons.people, label: 'Parties', onTap: _dummy),
    'Inventory': _QuickAction(icon: Icons.inventory_2, label: 'Inventory', onTap: _dummy),
    'Reports': _QuickAction(icon: Icons.bar_chart, label: 'Reports', onTap: _dummy),
  };
  static void _dummy() {}

  String _quickActionLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'New Rental':
      case 'New Order':
        return l10n.qaNewRental;
      case 'New PO': return l10n.qaNewPo;
      case 'Ledgers': return l10n.qaLedgers;
      case 'Biz Info': return l10n.qaBizInfo;
      case 'Proforma': return l10n.qaProforma;
      case 'Invoice': return l10n.qaInvoice;
      case 'Parties': return l10n.qaParties;
      case 'Inventory': return l10n.qaInventory;
      case 'Reports': return l10n.qaReports;
      default: return key;
    }
  }

  void _editQuickActions() {
    final l10n = AppLocalizations.of(context);
    List<String> currentSelected = List.from(appSettingsNotifier.quickActions);
    AppUI.showFormDialog(
      context,
      title: l10n.dashEditQuickActions,
      onSave: () async {
        await appSettingsNotifier.setQuickActions(currentSelected);
        if (mounted) setState(() {});
      },
      children: [
        StatefulBuilder(
          builder: (_, setSt) => Wrap(
            spacing: 8,
            runSpacing: 6,
            children: _allActions.keys.map((key) {
              final isSelected = currentSelected.contains(key);
              return FilterChip(
                label: Text(_quickActionLabel(key, l10n)),
                selected: isSelected,
                onSelected: (selected) {
                  setSt(() {
                    if (selected) {
                      if (currentSelected.length < 6) currentSelected.add(key);
                    } else {
                      currentSelected.remove(key);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _handleQuickAction(String key) {
    switch (key) {
      case 'New Rental':
      case 'New Order':
        AppUI.showOrderModePicker(context, isVendor: false, onDone: _load);
        break;
      case 'New PO':
        AppUI.showOrderModePicker(context, isVendor: true, onDone: _load);
        break;
      case 'Ledgers': _nav(const PaymentLedgerScreen()); break;
      case 'Biz Info': _nav(const BusinessInfoScreen()); break;
      case 'Proforma': _nav(const DocumentCenterScreen(initialIndex: 0)); break;
      case 'Invoice': _nav(const DocumentCenterScreen(initialIndex: 1)); break;
      case 'Parties': _nav(const PartiesManagementScreen()); break;
      case 'Inventory': _nav(const InventoryTab()); break;
      case 'Reports': _nav(const FinancialReportsScreen()); break;
    }
  }

  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) return AppUI.skeletonListView(context);
    if (_error != null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.error_outline, color: Colors.redAccent, size: 48), const SizedBox(height: 16), Text(_error!), const SizedBox(height: 24), ElevatedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: Text(l10n.dashRetry))]));

    final s = AppProvider.of(context);
    final compact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return RefreshIndicator(
      onRefresh: _load,
      child: Scrollbar(
        controller: widget.scrollController,
        child: ListView(
          controller: widget.scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.pagePadding.top, s.pagePadding.right, s.pagePadding.bottom + bottomInset + (compact ? 12 : 20)),
          children: [
            IntrinsicHeight(child: Row(children: [
              Expanded(child: _StatCard(label: l10n.dashTotalItems, value: '${_stats['items'] ?? 0}', icon: Icons.inventory_2_outlined, color: Colors.blue, onTap: () => widget.onSwitchTab?.call(1))),
              SizedBox(width: s.gapSm),
              Expanded(child: _StatCard(label: l10n.dashActiveRentalItems, value: '${_stats['activeRentals'] ?? 0}', subtitle: '${_stats['activeOrders'] ?? 0} orders', icon: Icons.handshake_outlined, color: Colors.orange, onTap: () => widget.onSwitchTab?.call(2))),
            ])),
            SizedBox(height: s.gapSm),
            IntrinsicHeight(child: Row(children: [
              Expanded(child: _StatCard(label: l10n.dashCustomers, value: '${_stats['customers'] ?? 0}', icon: Icons.people_outline, color: Colors.purple, onTap: () => _nav(const PartiesManagementScreen()))),
              SizedBox(width: s.gapSm),
              Expanded(child: _StatCard(label: l10n.dashReturnedItems, value: '${_stats['returned'] ?? 0}', subtitle: '${_stats['returnedOrders'] ?? 0} invoices', icon: Icons.check_circle_outline, color: Colors.green, onTap: () => widget.onSwitchTab?.call(3))),
            ])),
            SizedBox(height: s.gapMd),

            Row(
              children: [
                Expanded(
                  child: AppUI.accentCard(
                    context,
                    margin: EdgeInsets.zero,
                    accentColor: Colors.green,
                    tintColor: Colors.green,
                    padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 10 : 12),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _nav(const PaymentLedgerScreen(initialLedgerType: 'Customer Ledger (A/R)', initialTabIndex: 0));
                    },
                    child: Row(children: [
                      Icon(Icons.account_balance_wallet_outlined, color: Colors.green, size: compact ? 18 : 20),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l10n.dashReceivablesAr, style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 12.5 : 13.5)),
                        Text(formatMoney(_pendingCollections, decimals: 0), style: kTabularStyle.copyWith(fontWeight: FontWeight.w800, fontSize: compact ? 14 : 15, color: Colors.green)),
                      ])),
                    ]),
                  ),
                ),
                SizedBox(width: s.gapSm),
                Expanded(
                  child: AppUI.accentCard(
                    context,
                    margin: EdgeInsets.zero,
                    accentColor: Colors.redAccent,
                    tintColor: Colors.redAccent,
                    padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 10 : 12),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _nav(const PaymentLedgerScreen(initialLedgerType: 'Vendor Ledger (A/P)', initialTabIndex: 0));
                    },
                    child: Row(children: [
                      Icon(Icons.shopping_bag_outlined, color: Colors.redAccent, size: compact ? 18 : 20),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l10n.dashPayablesAp, style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 12.5 : 13.5)),
                        Text(formatMoney(_pendingPayables, decimals: 0), style: kTabularStyle.copyWith(fontWeight: FontWeight.w800, fontSize: compact ? 14 : 15, color: Colors.redAccent)),
                      ])),
                    ]),
                  ),
                ),
              ],
            ),

            SizedBox(height: s.gapMd + 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.dashQuickActions, style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700)),
                IconButton(icon: Icon(Icons.tune_rounded, size: compact ? 18 : 20, color: cs.primary), tooltip: l10n.dashCustomize, onPressed: _editQuickActions, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
              ],
            ),
            SizedBox(height: s.gapSm + 2),

            GridView.count(
              crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: s.gapSm, mainAxisSpacing: s.gapSm,
              childAspectRatio: compact ? 1.55 : 1.35,
              children: appSettingsNotifier.quickActions.where((k) => _allActions.containsKey(k)).map((k) {
                final action = _allActions[k] as _QuickAction;
                return _QuickAction(icon: action.icon, label: _quickActionLabel(k, l10n), onTap: () => _handleQuickAction(k));
              }).toList(),
            ),

            if (!_setupDismissed && (_bizNameEmpty || (_stats['items'] ?? 0) == 0 || (_stats['customers'] ?? 0) == 0)) ...[
              SizedBox(height: s.gapMd + 2),
              AppUI.accentCard(
                context,
                margin: EdgeInsets.zero,
                accentColor: cs.primary,
                tintColor: cs.primary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: [
                          Icon(Icons.rocket_launch_outlined, size: 17, color: cs.primary),
                          const SizedBox(width: 6),
                          Text(l10n.dashQuickSetup, style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 13.5 : 14.5, color: cs.primary)),
                        ]),
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          onPressed: _dismissSetup,
                          child: Text(l10n.dashDismiss, style: const TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final step in [
                      (done: !_bizNameEmpty, label: l10n.dashSetupStep1, onTap: () => _nav(const BusinessInfoScreen())),
                      (done: (_stats['items'] ?? 0) > 0, label: l10n.dashSetupStep2, onTap: () => widget.onSwitchTab?.call(1)),
                      (done: (_stats['customers'] ?? 0) > 0, label: l10n.dashSetupStep3, onTap: () => _nav(const PartiesManagementScreen())),
                    ])
                      InkWell(
                        onTap: step.onTap,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(step.done ? Icons.check_circle : Icons.radio_button_unchecked, size: 17, color: step.done ? Colors.green : cs.primary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(step.label, style: TextStyle(fontSize: 12.5, decoration: step.done ? TextDecoration.lineThrough : null, color: step.done ? Theme.of(context).textTheme.bodySmall?.color : null))),
                              const Icon(Icons.chevron_right, size: 16),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            if ((_stats['overdue'] ?? 0) > 0) ...[
              SizedBox(height: s.gapMd + 4),
              Row(children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 18),
                const SizedBox(width: 6),
                Text('${l10n.dashOverdueOrders} (${_overdueRentals.length})', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700, color: Colors.orange)),
              ]),
              SizedBox(height: s.gapSm),
              ..._overdueRentals.map((r) {
                final isSaleOrder = (r['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
                final expStr = (r['expectedReturnDate'] as String? ?? '').trim();
                final expDt = expStr.isNotEmpty ? DateTime.tryParse(expStr) : null;
                final String subText;
                final itemCnt = (r['itemCount'] as int?) ?? 0;
                final itemWord = itemCnt == 1 ? 'item' : 'items';
                if (expDt != null) {
                  final now = DateTime.now();
                  final lateDays = DateTime(now.year, now.month, now.day).difference(DateTime(expDt.year, expDt.month, expDt.day)).inDays;
                  subText = '$itemCnt $itemWord • ${isSaleOrder ? 'Delivery due' : 'Due'} ${DatabaseHelper.formatDateString(expStr)} (${lateDays}d late)';
                } else {
                  subText = '$itemCnt $itemWord out since: ${DatabaseHelper.formatDateString(r['checkoutDate'])} (${RentalUtils.calculateChargeDays(r['checkoutDate'] as String?, null, 0)} days)';
                }
                final oid = r['orderId'] as int?;
                final fallbackId = r['fallbackRentalId'] as int?;
                final pNum = (r['proformaNumber'] as String? ?? '').trim();
                final docLabel = pNum.isNotEmpty
                    ? pNum
                    : (oid != null ? 'Order #$oid' : (fallbackId != null ? 'Record #$fallbackId' : null));
                final canOpen = oid != null || fallbackId != null;
                return Card(
                  margin: EdgeInsets.only(bottom: s.gapSm),
                  color: Colors.orange.withValues(alpha: 0.12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.orange.withValues(alpha: 0.35))),
                  child: ListTile(
                    leading: Icon(isSaleOrder ? Icons.local_shipping_outlined : Icons.warning_amber_rounded, color: Colors.orange),
                    title: Text('${r['contractor']}${docLabel != null ? ' - $docLabel' : ''}${isSaleOrder ? ' (Sale Order)' : ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(subText),
                    trailing: canOpen ? const Icon(Icons.chevron_right, size: 18) : null,
                    onTap: canOpen
                        ? () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ActiveCustomerRentalsTab(
                                  initialOrderId: oid,
                                  initialFallbackRentalId: oid == null ? fallbackId : null,
                                  initialDisplayDocNumber: docLabel,
                                ),
                              ),
                            );
                            if (mounted) _load();
                          }
                        : null,
                  ),
                );
              }),
            ],
            if (_overduePOs.isNotEmpty) ...[
              SizedBox(height: s.gapMd + 4),
              Row(children: [
                const Icon(Icons.local_shipping_outlined, color: Colors.redAccent, size: 18),
                const SizedBox(width: 6),
                Text('${l10n.dashOverduePos} (${_overduePOs.length})', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700, color: Colors.redAccent)),
              ]),
              SizedBox(height: s.gapSm),
              ..._overduePOs.map((po) {
                final expStr = (po['expectedDeliveryDate'] as String? ?? '').trim();
                final expDt = DateTime.tryParse(expStr);
                final now = DateTime.now();
                final lateDays = expDt != null
                    ? DateTime(now.year, now.month, now.day).difference(DateTime(expDt.year, expDt.month, expDt.day)).inDays
                    : 0;
                final poId = po['id'] as int?;
                final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
                final poNum = (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-#$poId';
                return Card(
                  margin: EdgeInsets.only(bottom: s.gapSm),
                  color: Colors.redAccent.withValues(alpha: 0.10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.35))),
                  child: ListTile(
                    leading: const Icon(Icons.local_shipping_outlined, color: Colors.redAccent),
                    title: Text('${po['supplierName']} - $poNum', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${isVendorRental ? 'Return due' : 'Expected'} ${DatabaseHelper.formatDateString(expStr)} (${lateDays}d late)'),
                    trailing: poId != null ? const Icon(Icons.chevron_right, size: 18) : null,
                    onTap: poId != null
                        ? () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VendorOrdersScreen(
                                  isReceivedFilter: false,
                                  initialPoId: poId,
                                  initialDisplayDocNumber: poNum,
                                ),
                              ),
                            );
                            if (mounted) _load();
                          }
                        : null,
                  ),
                );
              }),
            ],
            if (s.showTopCustomersByRevenue) ...[
              SizedBox(height: s.gapMd + 4),
              Text('Top Customers By Revenue', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700)),
              SizedBox(height: s.gapSm),
              if (_topCustomers.isEmpty)
                const Card(child: ListTile(title: Text('No customer revenue data yet.')))
              else
                ..._topCustomers.asMap().entries.map((e) => Card(
                  margin: EdgeInsets.only(bottom: s.gapSm),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: compact ? 16 : 18,
                      backgroundColor: cs.primary.withValues(alpha: 0.16),
                      child: Text('${e.key + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
                    ),
                    title: Text((e.value['name'] as String?) ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Invoices: ${e.value['invoices']}'),
                    trailing: Text(formatMoney((e.value['revenue'] as double?) ?? 0.0, decimals: 0), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.green)),
                  ),
                )),
            ],
          ],
        ),
      ),
    );
  }
}

// ========Inventory Tab========

class InventoryTab extends StatefulWidget {
  final ScrollController? scrollController;
  const InventoryTab({super.key, this.scrollController});
  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  List<Map<String, dynamic>> _items = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final items = await DatabaseHelper.getItems(search: _searchCtrl.text, category: _selectedCategory);
    final cats  = await DatabaseHelper.getCategories();
    if (!mounted) return;
    setState(() { _items = items; _categories = ['All', ...cats.where((c) => c.isNotEmpty)]; });
  }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  // =================================================
  // MAINTENANCE ENTRY SCREEN
  // =================================================
  Future<void> _showMaintenanceDialog(Map<String, dynamic> item) async {
    final descC = TextEditingController();
    final costC = TextEditingController();
    DateTime date = DateTime.now();

    await AppUI.showFormDialog(
      context,
      title: 'Log Repair: ${item['name']}',
      saveLabel: 'Save Repair',
      onSave: () async {
        await DatabaseHelper.logMaintenance(item['id'] as int, item['name'] as String, descC.text.trim(), double.parse(costC.text), DatabaseHelper.isoDate(date));
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, children: [
          AppUI.buildTextField(controller: descC, label: 'Repair Description *', validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
          AppUI.buildTextField(controller: costC, label: 'Repair Cost ($curr) *', type: const TextInputType.numberWithOptions(decimal: true), validator: (v) { final p = double.tryParse(v?.trim() ?? ''); return (p == null || p <= 0) ? 'Enter cost > 0' : null; }),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Date: ${DatabaseHelper.formatDateFromDt(date)}'),
            trailing: const Icon(Icons.calendar_month),
            onTap: () async {
              final d = await AppUI.pickDateWithCurrentTime(ctx, date, lastDate: DateTime.now());
              if (d != null) setSt(() => date = d);
            },
          ),
        ])),
      ],
    );
    AppUI.disposeAfterDialog([descC, costC]);
  }

  Future<void> _showMaintenanceHistory(Map<String, dynamic> item) async {
    final history = await DatabaseHelper.getMaintenanceHistory(item['id'] as int);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);

    AppUI.showInfoDialog(
      context,
      title: '${l10n.invRepairHistory}: ${item['name']}',
      closeLabel: l10n.closeLabel,
      content: SizedBox(
        width: double.maxFinite,
        child: history.isEmpty
            ? Padding(padding: const EdgeInsets.all(20), child: Text(l10n.invNoRepairLogs))
            : ListView.separated(
                shrinkWrap: true,
                itemCount: history.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (ctx, i) {
                  final log = history[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(log['description']),
                    subtitle: Text(DatabaseHelper.formatDateString(log['logDate'])),
                    trailing: Text(formatMoney((log['cost'] as num?)?.toDouble() ?? 0.0), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _showActiveHolders(Map<String, dynamic> item) async {
    final holders = await DatabaseHelper.getActiveHoldersForItem(item['id'] as int);
    if (!mounted) return;
    final total = item['total'] as int? ?? 0;
    final rented = item['rented'] as int? ?? 0;
    final lost = item['lostQty'] as int? ?? 0;
    final avail = (total - rented - lost).clamp(0, total);
    final l10n = AppLocalizations.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final s = AppProvider.of(ctx);
        final cs = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, 14, s.pagePadding.right, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.people_outline, color: cs.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text('${item['name']} — ${l10n.invActiveRenters}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                    IconButton(icon: const Icon(Icons.close, size: 20), tooltip: l10n.closeLabel, onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                Text(l10n.invHoldersSummary(rented, avail, total), style: TextStyle(fontSize: 12.5, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                const Divider(height: 16),
                if (holders.isEmpty)
                  Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Center(child: Text(l10n.invNoHolders)))
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.55),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: holders.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, idx) {
                        final h = holders[idx];
                        final oid = h['orderId'] as int?;
                        final fId = h['id'] as int?;
                        final isSaleOrder = (h['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
                        final docLabel = (h['proformaNumber'] as String? ?? '').isNotEmpty
                            ? h['proformaNumber'] as String
                            : (oid != null ? 'ORD-$oid' : 'Record #$fId');
                        final rate = (h['rentalRate'] as num?)?.toDouble() ?? 0.0;
                        final unit = (h['billingUnit'] as String? ?? 'day') == 'month' ? 'mo' : 'd';
                        final exp = (h['expectedReturnDate'] as String? ?? '').trim();
                        final canOpen = oid != null || fId != null;
                        final rateLabel = isSaleOrder ? formatMoney(rate) : '${formatMoney(rate)}/$unit';
                        final datePrefix = isSaleOrder ? 'Order' : 'Out';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Row(
                            children: [
                              Expanded(child: Text('${h['contractor']} ($docLabel)', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5))),
                              if (isSaleOrder) ...[
                                const SizedBox(width: 6),
                                AppUI.tag('SALE PENDING', Colors.teal, fontSize: 9.5, radius: 4),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            'Qty: ${h['qty']} @ $rateLabel • $datePrefix: ${DatabaseHelper.formatDateString(h['checkoutDate'] as String?)}${exp.isNotEmpty ? ' • ${isSaleOrder ? 'Delivery' : 'Due'}: ${DatabaseHelper.formatDateString(exp)}' : ''}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: canOpen ? const Icon(Icons.chevron_right, size: 18) : null,
                          onTap: !canOpen
                              ? null
                              : () {
                                  Navigator.pop(ctx);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ActiveCustomerRentalsTab(
                                        initialOrderId: oid,
                                        initialFallbackRentalId: oid == null ? fId : null,
                                        initialDisplayDocNumber: docLabel,
                                      ),
                                    ),
                                  ).then((_) { if (mounted) _load(); });
                                },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickCategory(BuildContext ctx, TextEditingController categoryC) async {
    final dbCats = await DatabaseHelper.getCategories();
    if (!ctx.mounted) return;
    final deduped = <String, String>{};
    void addCat(String raw) {
      final norm = DatabaseHelper.normalizeCategory(raw);
      deduped.putIfAbsent(norm.toLowerCase(), () => norm);
    }
    addCat('General');
    for (final c in dbCats) {
      addCat(c);
    }
    final currentText = categoryC.text.trim();
    if (currentText.isNotEmpty) {
      addCat(currentText);
    }
    final options = deduped.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final selectedKey = DatabaseHelper.normalizeCategory(categoryC.text).toLowerCase();
    final cs = Theme.of(ctx).colorScheme;

    final picked = await AppUI.showSearchablePicker<String>(
      context: ctx,
      title: 'Select or Create Category',
      searchHint: 'Search or type new category...',
      items: options,
      filter: (c, q) {
        final rawQ = q.trim();
        if (rawQ.isEmpty) return true;
        final normQ = DatabaseHelper.normalizeCategory(rawQ).toLowerCase();
        return c.toLowerCase().contains(normQ) || c.toLowerCase().contains(rawQ.toLowerCase());
      },
      exactMatch: (c, q) {
        if (q.trim().isEmpty) return false;
        return DatabaseHelper.normalizeCategory(c).toLowerCase() ==
            DatabaseHelper.normalizeCategory(q).toLowerCase();
      },
      createValue: (q) => q.trim().isEmpty ? null : DatabaseHelper.normalizeCategory(q),
      createLabel: (q) => 'Create "${DatabaseHelper.normalizeCategory(q)}"',
      itemBuilder: (c) {
        final isSel = c.toLowerCase() == selectedKey;
        return ListTile(
          leading: Icon(Icons.label_outline, size: 20, color: isSel ? cs.primary : null),
          title: Text(c, style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.w500)),
          trailing: isSel ? Icon(Icons.check, size: 18, color: cs.primary) : null,
        );
      },
    );
    if (picked != null && ctx.mounted) {
      categoryC.text = picked;
    }
  }

  Future<void> _showRenameCategoryDialog(String oldCat) async {
    final newCatC = TextEditingController(text: oldCat);
    await AppUI.showFormDialog(
      context,
      title: 'Rename / Merge Category',
      saveLabel: 'Apply',
      onSave: () async {
        final target = DatabaseHelper.normalizeCategory(newCatC.text);
        final updated = await DatabaseHelper.renameItemCategory(oldCat, target);
        if (!mounted) return;
        if (_selectedCategory.toLowerCase() == oldCat.toLowerCase()) {
          _selectedCategory = target;
        }
        await _load();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated $updated ${updated == 1 ? 'item' : 'items'} to "$target".')),
        );
      },
      children: [
        Text(
          'Rename "$oldCat" or type an existing category name to merge items cleanly.',
          style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color),
        ),
        const SizedBox(height: 10),
        Builder(
          builder: (fCtx) => AppUI.buildTextField(
            controller: newCatC,
            label: 'Category Name *',
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_drop_down),
              tooltip: 'Pick existing category',
              onPressed: () => _pickCategory(fCtx, newCatC),
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([newCatC]);
  }

  Future<void> _showItemDialog({Map<String, dynamic>? item}) async {
    final isEdit    = item != null;
    final editData  = item ?? {};
    final nameC     = TextEditingController(text: (editData['name']     ?? '') as String);
    final totalC    = TextEditingController(text: isEdit ? (editData['total'] ?? '').toString() : '');
    final lostC     = TextEditingController(text: (editData['lostQty'] ?? 0).toString());
    final initialCat = DatabaseHelper.normalizeCategory(
      (editData['category'] as String?)?.trim().isNotEmpty == true
          ? editData['category'] as String
          : (_selectedCategory != 'All' ? _selectedCategory : 'General'),
    );
    final categoryC = TextEditingController(text: initialCat);
    final notesC    = TextEditingController(text: (editData['notes']    ?? '') as String);

    final priceC    = TextEditingController(text: (editData['purchasePrice'] ?? 0.0).toString());
    final lifeC     = TextEditingController(text: (editData['expectedLifeMonths'] ?? 0).toString());
    final taxRateC  = TextEditingController(text: editData['defaultTaxRate'] != null ? (editData['defaultTaxRate'] as num).toString() : '');
    final taxCodeC  = TextEditingController(text: (editData['taxCode'] ?? '') as String);
    final defRateC  = TextEditingController(text: editData['defaultRentalRate'] != null ? (editData['defaultRentalRate'] as num).toString() : '');
    final defSaleRateC = TextEditingController(text: editData['defaultSalePrice'] != null ? (editData['defaultSalePrice'] as num).toString() : '');
    final unitC     = TextEditingController(text: (editData['unit'] ?? '') as String);
    String billingUnit = ((editData['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
    DateTime pDate  = DateTime.tryParse(editData['purchaseDate'] as String? ?? '') ?? DateTime.now();
    final int existingRented = editData['rented'] as int? ?? 0;
    final bool showLostField = isEdit || ((editData['lostQty'] as int? ?? 0) > 0);

    final l10n = AppLocalizations.of(context);
    await AppUI.showFormDialog(context,
      title: isEdit ? l10n.invEditItemTitle : l10n.invAddItemTitle,
      onSave: () async {
        final cat = DatabaseHelper.normalizeCategory(categoryC.text);
        final args = [nameC.text.trim(), int.parse(totalC.text), cat, notesC.text.trim()];
        final rawDefTax = taxRateC.text.trim().isEmpty ? null : double.tryParse(taxRateC.text.trim());
        final defTax = rawDefTax?.clamp(0.0, 100.0).toDouble();
        final defRate = defRateC.text.trim().isEmpty ? null : double.tryParse(defRateC.text.trim());
        final defSaleRate = defSaleRateC.text.trim().isEmpty ? null : double.tryParse(defSaleRateC.text.trim());
        final tCode = taxCodeC.text.trim();
        final uom = unitC.text.trim();
        final parsedLost = showLostField ? (int.tryParse(lostC.text.trim()) ?? 0) : null;
        final kArgs = {'purchasePrice': (double.tryParse(priceC.text) ?? 0.0).clamp(0.0, double.infinity), 'purchaseDate': DatabaseHelper.isoDate(pDate), 'expectedLifeMonths': (int.tryParse(lifeC.text) ?? 0).clamp(0, 1200)};
        isEdit ? await DatabaseHelper.updateItem(editData['id'], args[0] as String, args[1] as int, args[2] as String, args[3] as String, purchasePrice: kArgs['purchasePrice'] as double, purchaseDate: kArgs['purchaseDate'] as String, expectedLifeMonths: kArgs['expectedLifeMonths'] as int, defaultTaxRate: defTax, taxCode: tCode, billingUnit: billingUnit, unit: uom, defaultRentalRate: defRate, defaultSalePrice: defSaleRate, lostQty: parsedLost)
            : await DatabaseHelper.insertItem(args[0] as String, args[1] as int, args[2] as String, args[3] as String, purchasePrice: kArgs['purchasePrice'] as double, purchaseDate: kArgs['purchaseDate'] as String, expectedLifeMonths: kArgs['expectedLifeMonths'] as int, defaultTaxRate: defTax, taxCode: tCode, billingUnit: billingUnit, unit: uom, defaultRentalRate: defRate, defaultSalePrice: defSaleRate);
        _load();
      },
      children: [
        AppUI.buildTextField(
          controller: nameC,
          label: l10n.invNameLabel,
          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.invNameRequired : null,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppUI.buildTextField(
                controller: totalC,
                label: l10n.invTotalStockLabel,
                type: TextInputType.number,
                validator: (v) {
                  final p = int.tryParse(v?.trim() ?? '');
                  return (p == null || p < 0) ? l10n.invInvalidVal : null;
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppUI.buildTextField(
                controller: unitC,
                label: 'Unit (e.g. pcs, set, bag, kg, ft)',
                suffixIcon: PopupMenuButton<String>(
                  tooltip: 'Preset units',
                  icon: const Icon(Icons.arrow_drop_down, size: 22),
                  onSelected: (v) => unitC.text = v,
                  itemBuilder: (_) => const [
                    'pcs', 'set', 'unit', 'box', 'bag', 'kg', 'm', 'ft', 'sq.ft', 'ltr', 'hr',
                  ].map((u) => PopupMenuItem<String>(value: u, child: Text(u))).toList(),
                ),
              ),
            ),
          ],
        ),
        if (showLostField)
          AppUI.buildTextField(
            controller: lostC,
            label: l10n.invLostDamagedLabel,
            type: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final p = int.tryParse(v.trim());
              if (p == null || p < 0) return l10n.invInvalidVal;
              final curTotal = int.tryParse(totalC.text.trim()) ?? 0;
              final maxLost = (curTotal - existingRented).clamp(0, curTotal);
              if (p > maxLost) return 'Max $maxLost';
              return null;
            },
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppUI.buildTextField(
                controller: defRateC,
                label: l10n.invRateLabel(curr),
                type: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final p = double.tryParse(v.trim());
                  if (p == null || p < 0) return l10n.invInvalidVal;
                  return null;
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppUI.buildTextField(
                controller: defSaleRateC,
                label: l10n.invSaleRateLabel(curr),
                type: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final p = double.tryParse(v.trim());
                  if (p == null || p < 0) return l10n.invInvalidVal;
                  return null;
                },
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: AppUI.buildTextField(
              controller: taxRateC,
              label: l10n.invTaxPercentLabel,
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed < 0 || parsed > 100) return '0-100%';
                return null;
              },
            )),
            const SizedBox(width: 8),
            Expanded(child: AppUI.buildTextField(controller: taxCodeC, label: l10n.invHsnTaxCodeLabel)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              l10n.invTaxPercentHelper,
              style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ),
        ),
        AppUI.buildNotesField(controller: notesC, label: l10n.invNotesLabel),
        const SizedBox(height: 4),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            initiallyExpanded: isEdit && ((double.tryParse(priceC.text) ?? 0) > 0 || (int.tryParse(lifeC.text) ?? 0) > 0),
            title: Text(l10n.invCapitalAssetTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
            subtitle: Text(l10n.invCapitalAssetSubtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            children: [
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: AppUI.buildTextField(controller: priceC, label: l10n.invUnitPurchasePriceLabel(curr), type: const TextInputType.numberWithOptions(decimal: true), validator: (v) { if (v == null || v.trim().isEmpty) return null; final p = double.tryParse(v.trim()); return (p == null || p < 0) ? l10n.invInvalidVal : null; })),
                  const SizedBox(width: 8),
                  Expanded(child: AppUI.buildTextField(controller: lifeC, label: l10n.invLifeMonthsLabel, type: TextInputType.number, validator: (v) { if (v == null || v.trim().isEmpty) return null; final p = int.tryParse(v.trim()); return (p == null || p < 0) ? l10n.invInvalidVal : null; })),
                ],
              ),
              StatefulBuilder(builder: (ctx, setSt) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${l10n.invPurchaseDatePrefix} ${DatabaseHelper.formatDateFromDt(pDate)}', style: const TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.calendar_month, size: 20),
                onTap: () async { final d = await AppUI.pickDateWithCurrentTime(ctx, pDate, lastDate: DateTime.now()); if (d != null) setSt(() => pDate = d); },
              )),
            ],
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([nameC, totalC, lostC, categoryC, notesC, priceC, lifeC, taxRateC, taxCodeC, defRateC, defSaleRateC, unitC]);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final compact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: Navigator.canPop(context) ? AppBar(title: Text(l10n.tabInventory)) : null,
      body: Column(children: [
        _SearchBar(controller: _searchCtrl, hint: l10n.searchItems, onClear: () { _searchCtrl.clear(); _load(); }, onChanged: _onSearch),
        if (_categories.length > 1)
          SizedBox(height: compact ? 38 : 44, child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 4 : 6),
            scrollDirection: Axis.horizontal, itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) {
              final cat = _categories[i];
              final chip = FilterChip(
                label: Text(cat),
                selected: cat == _selectedCategory,
                onSelected: (_) { setState(() => _selectedCategory = cat); _load(); },
              );
              if (cat == 'All' || cat == 'General') return chip;
              return GestureDetector(
                onLongPress: () => _showRenameCategoryDialog(cat),
                child: chip,
              );
            },
          )),
        Expanded(child: _items.isEmpty
            ? Center(child: Text(l10n.invEmpty, textAlign: TextAlign.center))
            : RefreshIndicator(onRefresh: _load, child: Scrollbar(
          controller: widget.scrollController,
          child: ListView.builder(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, 76 + bottomInset),
            itemCount: _items.length,
            itemBuilder: (_, i) {
              final it = _items[i];
              final total = it['total'] as int? ?? 0;
              final rented = it['rented'] as int? ?? 0;
              final lost = it['lostQty'] as int? ?? 0;
              final avail = (total - rented - lost).clamp(0, total);
              final isMonthly = ((it['billingUnit'] as String?) ?? 'day') == 'month';
              final defTax = it['defaultTaxRate'] as num?;
              final defRate = it['defaultRentalRate'] != null ? (it['defaultRentalRate'] as num).toDouble() : null;
              final defSale = it['defaultSalePrice'] != null ? (it['defaultSalePrice'] as num).toDouble() : null;

              final cat = (it['category'] as String? ?? '').trim();
              final mutedColor = cs.onSurfaceVariant;
              final taxVal = defTax?.toDouble();
              final taxStr = taxVal?.toStringAsFixed(taxVal == taxVal.roundToDouble() ? 0 : 1);
              final rateItems = <InlineSpan>[
                if (defRate != null && defRate > 0)
                  TextSpan(
                    text: '${l10n.invRentLabel} ${formatMoney(defRate)}/${isMonthly ? 'mo' : 'd'}',
                    style: kTabularStyle.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                  )
                else if (isMonthly)
                  TextSpan(text: l10n.invMonthlyBilling, style: TextStyle(color: mutedColor)),
                if (defSale != null && defSale > 0)
                  TextSpan(
                    text: '${l10n.invSaleLabel} ${formatMoney(defSale)}',
                    style: kTabularStyle.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                  ),
                if (taxStr != null)
                  TextSpan(text: '${l10n.invTaxLabel} $taxStr%', style: kTabularStyle.copyWith(color: mutedColor)),
                if ((it['taxCode'] as String? ?? '').trim().isNotEmpty)
                  TextSpan(text: 'HSN/Code: ${(it['taxCode'] as String).trim()}', style: TextStyle(color: mutedColor)),
              ];

              return Card(margin: EdgeInsets.only(bottom: s.gapSm), child: Padding(padding: s.cardPadding, child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(it['name'] ?? '', style: TextStyle(fontSize: compact ? 15 : 16, fontWeight: FontWeight.w700))),
                    if (cat.isNotEmpty && cat != 'General')
                      AppUI.tag(cat, cs.primary, bordered: false, fontSize: 10, radius: 6),
                  ]),
                  SizedBox(height: compact ? 4 : 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '$avail ${l10n.invFree}',
                        style: kTabularStyle.copyWith(
                          fontSize: compact ? 12.5 : 13,
                          fontWeight: FontWeight.w700,
                          color: avail > 0 ? Colors.green : Colors.redAccent,
                        ),
                      ),
                      Text('•', style: TextStyle(fontSize: 12, color: mutedColor)),
                      InkWell(
                        onTap: rented > 0 ? () => _showActiveHolders(it) : null,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                          child: Text(
                            '$rented ${l10n.invOut}',
                            style: kTabularStyle.copyWith(
                              fontSize: compact ? 12.5 : 13,
                              fontWeight: rented > 0 ? FontWeight.w600 : FontWeight.w400,
                              color: rented > 0 ? Colors.orange : mutedColor,
                              decoration: rented > 0 ? TextDecoration.underline : null,
                              decorationColor: Colors.orange.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ),
                      Text('•', style: TextStyle(fontSize: 12, color: mutedColor)),
                      Text(
                        '$total${((it['unit'] as String?) ?? '').trim().isNotEmpty ? ' ${(it['unit'] as String).trim()}' : ''} ${l10n.invTotal}',
                        style: kTabularStyle.copyWith(fontSize: compact ? 12.5 : 13, color: mutedColor),
                      ),
                      if (lost > 0) ...[
                        Text('•', style: TextStyle(fontSize: 12, color: mutedColor)),
                        Text(
                          '$lost ${l10n.invLost}',
                          style: kTabularStyle.copyWith(
                            fontSize: compact ? 12.5 : 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (rateItems.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: compact ? 2 : 3),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (int idx = 0; idx < rateItems.length; idx++) ...[
                            if (idx > 0) Text('•', style: TextStyle(fontSize: compact ? 11.5 : 12, color: mutedColor)),
                            Text.rich(
                              TextSpan(
                                style: TextStyle(fontSize: compact ? 12 : 12.5, color: mutedColor),
                                children: [rateItems[idx]],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if ((it['notes'] as String? ?? '').isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(it['notes'] as String, style: TextStyle(color: mutedColor, fontSize: 12))),
                ])),
                SizedBox(
                  width: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert, size: 22),
                    tooltip: 'Options',
                    onSelected: (val) {
                      if (val == 'holders') { _showActiveHolders(it); }
                      if (val == 'edit') { _showItemDialog(item: it); }
                      if (val == 'repair') { _showMaintenanceDialog(it); }
                      if (val == 'history') { _showMaintenanceHistory(it); }
                    },
                    itemBuilder: (_) => [
                      if (rented > 0) PopupMenuItem(value: 'holders', child: Row(children: [const Icon(Icons.people_outline, size: 18, color: Colors.orange), const SizedBox(width: 8), Text('${l10n.invActiveRenters} ($rented)')])),
                      PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit_outlined, size: 18), const SizedBox(width: 8), Text(l10n.invEditDetails)])),
                      PopupMenuItem(value: 'repair', child: Row(children: [const Icon(Icons.build_circle_outlined, size: 18, color: Colors.blueGrey), const SizedBox(width: 8), Text(l10n.invLogRepair)])),
                      PopupMenuItem(value: 'history', child: Row(children: [const Icon(Icons.history, size: 18, color: Colors.blue), const SizedBox(width: 8), Text(l10n.invRepairHistory)])),
                    ],
                  ),
                ),
              ])));
            },
          ),
        ))),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: _showItemDialog,
        tooltip: l10n.invAddItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ========Active Customer Rentals Tab========

class ActiveCustomerRentalsTab extends StatefulWidget {
  final ScrollController? scrollController;
  final int? initialOrderId;
  final int? initialFallbackRentalId;
  final String? initialDisplayDocNumber;
  const ActiveCustomerRentalsTab({
    super.key,
    this.scrollController,
    this.initialOrderId,
    this.initialFallbackRentalId,
    this.initialDisplayDocNumber,
  });
  @override
  State<ActiveCustomerRentalsTab> createState() => _ActiveCustomerRentalsTabState();
}

class _ActiveCustomerRentalsTabState extends State<ActiveCustomerRentalsTab> {
  List<RentalGroup> _groups = [];
  Map<int, int> _attachmentCounts = {};
  Map<int, double> _allocatedCredits = {};
  Map<int, List<({String noteNumber, double amount})>> _allocatedCreditDetails = {};
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;
  String _filterMode = 'All Active';

  bool get _isScoped =>
      widget.initialOrderId != null ||
      widget.initialFallbackRentalId != null ||
      widget.initialDisplayDocNumber != null;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final all = groupRentalsByInvoice(await DatabaseHelper.getAllRentals(search: _isScoped ? '' : _searchCtrl.text));
    final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('order');
    final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('order');
    final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
    var active = all.where((g) => !g.isFullyReturned && !g.isCancelled).toList();
    if (_isScoped) {
      active = active.where((g) {
        if (widget.initialOrderId != null) return g.orderId == widget.initialOrderId;
        if (widget.initialFallbackRentalId != null) {
          return g.orderId == null &&
              (g.fallbackId == widget.initialFallbackRentalId ||
                  g.items.any((it) => it['id'] == widget.initialFallbackRentalId));
        }
        return true;
      }).toList();
    } else if (_filterMode == 'Rentals Only') {
      active = active.where((g) => !g.isSale).toList();
    } else if (_filterMode == 'Pending Delivery') {
      active = active.where((g) => g.isSale).toList();
    }
    _applySort(active, _sortMode);
    if (!mounted) return;
    setState(() {
      _groups = active;
      _attachmentCounts = attCounts;
      _allocatedCredits = allocs;
      _allocatedCreditDetails = allocDetails;
    });
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _openProformaPdf(int orderId, {bool isSale = false, String? docNum}) async {
    await AppUI.openPdfDocument(
      context,
      buildPdf: (size) => DatabaseHelper.generatePdfProformaForOrder(orderId, pageSize: size),
      previewTitle: isSale ? 'Sales Order Preview${docNum != null ? ' ($docNum)' : ''}' : 'Proforma Preview${docNum != null ? ' ($docNum)' : ''}',
      shareFilename: isSale ? 'sales_order_$orderId.pdf' : 'proforma_order_$orderId.pdf',
      loadingMessage: isSale ? 'Generating Sales Order PDF...' : 'Generating Proforma PDF...',
    );
  }

  Future<void> _editGroup(RentalGroup group) async { await TransactionDialogs.editGroup(context, group, _load); }
  Future<void> _handleReturn(RentalGroup group) async { await TransactionDialogs.handleReturn(context, group, _load); }

  Future<void> _cancel(RentalGroup group) async {
    final messenger = ScaffoldMessenger.of(context);
    final label = group.isSale
        ? (group.isFullyReturned ? 'Direct Sale' : 'Sales Order')
        : (group.isFullyReturned ? 'Invoice' : 'Order');
    final msg = group.isSale && !group.isFullyReturned
        ? 'Are you sure you want to cancel this sales order? Reserved stock will be released and it will be marked as CANCELLED.'
        : 'Are you sure you want to cancel this ${label.toLowerCase()}? Rented stock will be reclaimed and it will be marked as CANCELLED.';
    final ok = await _confirmDialog(
      context,
      title: 'Cancel $label',
      message: msg,
    );
    if (!ok) return;
    await DatabaseHelper.cancelRentalGroup(group.items.map((i) => i['id'] as int).toList());
    if (!mounted) return;
    _load();
    messenger.showSnackBar(SnackBar(content: Text('$label successfully cancelled.')));
  }

  Widget _buildCard(RentalGroup g) {
    final docNum = g.invoiceNumber.isNotEmpty
        ? g.invoiceNumber
        : (g.proformaNumber.isNotEmpty ? g.proformaNumber : null);
    return UniversalCustomerOrderCard(
      group: g,
      attachmentCount: g.orderId != null ? (_attachmentCounts[g.orderId!] ?? 0) : 0,
      allocatedCredit: g.orderId != null ? (_allocatedCredits[g.orderId!] ?? 0.0) : 0.0,
      allocatedCreditDetails: g.orderId != null ? (_allocatedCreditDetails[g.orderId!] ?? const []) : const [],
      showCustomerName: true,
      onReload: _load,
      onEdit: () => _editGroup(g),
      onReturn: () => _handleReturn(g),
      onCancel: !g.isCancelled ? () => _cancel(g) : null,
      onProforma: g.orderId != null ? () => _openProformaPdf(g.orderId!, isSale: g.isSale, docNum: docNum) : null,
      onViewPayments: () => AppUI.showLedgerViewPicker(
        context,
        orderId: g.orderId,
        fallbackRentalId: g.orderId == null ? (g.fallbackId ?? (g.items.firstOrNull?['id'] as int?)) : null,
        displayDocNumber: docNum,
        onReturn: _load,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final canPop = Navigator.canPop(context);
    final scopedLabel = widget.initialDisplayDocNumber?.trim().isNotEmpty == true
        ? widget.initialDisplayDocNumber!.trim()
        : 'Order #${widget.initialOrderId ?? widget.initialFallbackRentalId}';

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: canPop ? AppBar(title: Text(_isScoped ? scopedLabel : l10n.activeOrdersTitle)) : null,
      body: Column(children: [
        if (_isScoped) AppUI.scopedBanner(context, 'Showing Active Order for $scopedLabel'),
        if (!_isScoped)
          _SearchBar(
            controller: _searchCtrl,
            hint: l10n.searchActiveOrders,
            onClear: () { _searchCtrl.clear(); _load(); },
            onChanged: _onSearch,
            filterValue: _filterMode,
            filterOptions: const ['All Active', 'Rentals Only', 'Pending Delivery'],
            onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
            sortValue: _sortMode,
            sortOptions: kSortOptions,
            onSortChanged: (v) { setState(() => _sortMode = v); _load(); },
          ),
        SizedBox(height: s.gapSm),
        Expanded(child: _groups.isEmpty
            ? Center(child: Text(_isScoped ? 'This order has been completed or closed.' : l10n.activeOrdersEmpty))
            : RefreshIndicator(onRefresh: _load, child: Scrollbar(
          controller: widget.scrollController,
          child: ListView.builder(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, (_isScoped ? 20 : 76) + bottomInset),
            itemCount: _groups.length,
            itemBuilder: (_, i) => _buildCard(_groups[i]),
          ),
        ))),
      ]),
      floatingActionButton: _isScoped ? null : FloatingActionButton(
        onPressed: () => AppUI.showOrderModePicker(context, isVendor: false, onDone: _load),
        tooltip: l10n.menuNewOrder,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ========Customer History Tab========

class CustomerHistoryTab extends StatefulWidget {
  final ScrollController? scrollController;
  const CustomerHistoryTab({super.key, this.scrollController});
  @override
  State<CustomerHistoryTab> createState() => _CustomerHistoryTabState();
}

class _CustomerHistoryTabState extends State<CustomerHistoryTab> {
  List<RentalGroup> _groups = [];
  Map<String, List<Map<String, dynamic>>> _paymentLogsByGroup = {};
  Map<int, int> _attachmentCounts = {};
  Map<int, double> _allocatedCredits = {};
  Map<int, List<({String noteNumber, double amount})>> _allocatedCreditDetails = {};
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;
  String _filterMode = 'All';

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final all = groupRentalsByInvoice(await DatabaseHelper.getAllRentals(search: _searchCtrl.text));
    List<RentalGroup> history = all.where((g) => g.isFullyReturned || g.isCancelled).toList();
    if (_filterMode == 'Rentals Only') {
      history = history.where((g) => !g.isSale).toList();
    } else if (_filterMode == 'Direct Sales Only') {
      history = history.where((g) => g.isSale).toList();
    } else if (_filterMode == 'Settled / Closed') {
      history = history.where((g) => !g.isCancelled && (g.isSettled || g.balance.abs() <= 0.01)).toList();
    } else if (_filterMode == 'Outstanding / Open') {
      history = history.where((g) => !g.isCancelled && !g.isSettled && g.balance.abs() > 0.01).toList();
    } else if (_filterMode == 'Cancelled') {
      history = history.where((g) => g.isCancelled).toList();
    }
    _applySort(history, _sortMode);
    final paymentMap = await DatabaseHelper.getPaymentLogsForGroups(history);
    final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('order');
    final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('order');
    final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
    if (!mounted) return;
    setState(() {
      _groups = history;
      _paymentLogsByGroup = paymentMap;
      _attachmentCounts = attCounts;
      _allocatedCredits = allocs;
      _allocatedCreditDetails = allocDetails;
    });
  }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  Future<void> _cancel(RentalGroup group) async {
    final messenger = ScaffoldMessenger.of(context);
    final label = group.isSale ? 'Direct Sale' : 'Invoice';
    final msg = group.isSale
        ? 'Are you sure you want to cancel this direct sale? Sold stock will be restored to inventory and it will be marked as CANCELLED.'
        : 'Are you sure you want to cancel this invoice? It will be permanently marked as CANCELLED.';
    final ok = await _confirmDialog(context, title: 'Cancel $label', message: msg);
    if (!ok) return;
    await DatabaseHelper.cancelRentalGroup(group.items.map((i) => i['id'] as int).toList());
    if (!mounted) return;
    _load();
    messenger.showSnackBar(SnackBar(content: Text('$label successfully cancelled.')));
  }

  void _openPaymentHistoryForGroup(RentalGroup g) {
    final displayDocNumber = g.invoiceNumber.isNotEmpty
        ? g.invoiceNumber
        : (g.proformaNumber.isNotEmpty ? g.proformaNumber : null);

    AppUI.showLedgerViewPicker(
      context,
      orderId: g.orderId,
      fallbackRentalId: g.orderId == null ? (g.fallbackId ?? (g.items.firstOrNull?['id'] as int?)) : null,
      displayDocNumber: displayDocNumber,
      onReturn: _load,
    );
  }

  Future<void> _openInvoicePdf(int orderId) async {
    await AppUI.openPdfDocument(
      context,
      buildPdf: (size) => DatabaseHelper.generatePdfFinalInvoiceForOrder(orderId, pageSize: size),
      previewTitle: 'Final Invoice Preview',
      shareFilename: 'final_invoice_order_$orderId.pdf',
    );
  }

  Future<void> _editGroup(RentalGroup group) async { await TransactionDialogs.editGroup(context, group, _load); }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: AppLocalizations.of(context).searchHistory,
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: const ['All', 'Rentals Only', 'Direct Sales Only', 'Settled / Closed', 'Outstanding / Open', 'Cancelled'],
          onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
          sortValue: _sortMode,
          sortOptions: kSortOptions,
          onSortChanged: (v) { setState(() => _sortMode = v); _applySort(_groups, v); setState(() {}); },
        ),
        SizedBox(height: s.gapSm),
        Expanded(child: _groups.isEmpty
            ? Center(child: Text(AppLocalizations.of(context).historyEmpty))
            : RefreshIndicator(onRefresh: _load, child: Scrollbar(
          controller: widget.scrollController,
          child: ListView.builder(
            controller: widget.scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 20 + bottomInset),
            itemCount: _groups.length,
            itemBuilder: (_, i) {
              final g = _groups[i];
              final payments = _paymentLogsByGroup[g.paymentGroupKey];
              return UniversalCustomerOrderCard(
                group: g,
                paymentLogs: payments,
                attachmentCount: g.orderId != null ? (_attachmentCounts[g.orderId!] ?? 0) : 0,
                allocatedCredit: g.orderId != null ? (_allocatedCredits[g.orderId!] ?? 0.0) : 0.0,
                allocatedCreditDetails: g.orderId != null ? (_allocatedCreditDetails[g.orderId!] ?? const []) : const [],
                showCustomerName: true,
                onReload: _load,
                onPdf: g.orderId != null ? () => _openInvoicePdf(g.orderId!) : null,
                onEdit: () => _editGroup(g),
                onCancel: () => _cancel(g),
                onViewPayments: () => _openPaymentHistoryForGroup(g),
              );
            },
          ),
        ))),
      ]),
    );
  }
}

// =============================
// VI. MANAGEMENT MODULE (BACK OFFICE)
// =============================

// ========Business Info Screen========
class BusinessInfoScreen extends StatefulWidget {
  const BusinessInfoScreen({super.key});
  @override
  State<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController(), _phoneC = TextEditingController(), _phone2C = TextEditingController(),
      _emailC = TextEditingController(), _addressC = TextEditingController(),
      _currencyC = TextEditingController(),
      _upiC = TextEditingController(), _upiNameC = TextEditingController(), _paymentLinkC = TextEditingController(),
      _bankNameC = TextEditingController(), _bankAcctNameC = TextEditingController(), _bankAcctNoC = TextEditingController(),
      _bankCodeC = TextEditingController(), _bankExtraC = TextEditingController(),
      _taxRateC = TextEditingController(), _taxRegNoC = TextEditingController(),
      _openingCashC = TextEditingController(), _openingBankC = TextEditingController();
  String _openingBalanceDate = '';
  String _countryCode = 'IN';
  String _currencySymbol = '\u20B9';
  String _taxProfile = 'No Tax';
  String _taxType = 'none';
  String _taxMode = 'exclusive';
  int _fyStartMonth = 4; // Default to April
  Uint8List? _logoBytes;
  bool _logoBusy = false;
  int _accountAttachmentCount = 0;

  static const List<String> _currencyChips = ['\u20B9', '\$', '\u20AC', '\u00A3', '\u00A5', 'AED', 'A\$', 'C\$', '\u0E3F'];

  final List<Map<String, dynamic>> _months = [
    {'val': 1, 'name': 'January'}, {'val': 2, 'name': 'February'}, {'val': 3, 'name': 'March'},
    {'val': 4, 'name': 'April'}, {'val': 5, 'name': 'May'}, {'val': 6, 'name': 'June'},
    {'val': 7, 'name': 'July'}, {'val': 8, 'name': 'August'}, {'val': 9, 'name': 'September'},
    {'val': 10, 'name': 'October'}, {'val': 11, 'name': 'November'}, {'val': 12, 'name': 'December'},
  ];

  String _taxTypeLabel(String type) {
    switch (type) {
      case 'gst': return 'GST';
      case 'vat': return 'VAT';
      case 'sales': return 'Sales Tax';
      case 'consumption': return 'Consumption Tax';
      default: return 'No Tax';
    }
  }

  String _taxRegLabel(String type) => DatabaseHelper.taxRegLabel(type, countryCode: _countryCode);

  String _formatRateText(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toStringAsFixed(2);
  }

  void _applyTaxProfile(String profile) {
    final defaults = taxProfileDefaults(profile);
    setState(() {
      _taxProfile = profile;
      if (profile != 'Custom') {
        _taxType = defaults['taxType'] as String? ?? 'none';
        _taxMode = defaults['taxMode'] as String? ?? 'exclusive';
        final rate = (defaults['taxRate'] as num?)?.toDouble() ?? 0.0;
        _taxRateC.text = _formatRateText(rate);
      }
      if (_taxType == 'none') _taxRegNoC.clear();
    });
  }

  void _applyRegionDefaults(String code) {
    final meta = regionMeta(code);
    final defProfile = meta['taxProfile'] as String? ?? 'Custom';
    final defaults = taxProfileDefaults(defProfile);
    setState(() {
      _countryCode = code;
      _currencySymbol = meta['currencySymbol'] as String? ?? '\$';
      _currencyC.text = _currencySymbol;
      _fyStartMonth = (meta['fyStartMonth'] as int?) ?? 1;
      _taxProfile = kTaxProfiles.contains(defProfile) ? defProfile : 'Custom';
      if (_taxProfile != 'Custom') {
        _taxType = defaults['taxType'] as String? ?? 'none';
        _taxMode = defaults['taxMode'] as String? ?? 'exclusive';
        final rate = (defaults['taxRate'] as num?)?.toDouble() ?? 0.0;
        _taxRateC.text = _formatRateText(rate);
      }
      if (_taxType == 'none') _taxRegNoC.clear();
    });
  }

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() {
    for (final c in [
      _nameC, _phoneC, _phone2C, _emailC, _addressC, _currencyC,
      _upiC, _upiNameC, _paymentLinkC,
      _bankNameC, _bankAcctNameC, _bankAcctNoC, _bankCodeC, _bankExtraC,
      _taxRateC, _taxRegNoC,
      _openingCashC, _openingBankC,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final info = await DatabaseHelper.getBusinessInfo();
    final logoBytes = await DatabaseHelper.getVerifiedBusinessLogoBytes();
    final accAttCounts = await DatabaseHelper.getAttachmentCountsByEntity('business_account');
    if (!mounted) return;
    setState(() {
      _logoBytes          = logoBytes;
      _accountAttachmentCount = accAttCounts[1] ?? 0;
      _nameC.text         = (info['name']    as String?) ?? '';
      _phoneC.text        = (info['phone']   as String?) ?? '';
      _phone2C.text       = (info['phone2']  as String?) ?? '';
      _emailC.text        = (info['email']   as String?) ?? '';
      _addressC.text      = (info['address'] as String?) ?? '';
      final savedCountry  = (info['countryCode'] as String? ?? 'IN').trim();
      _countryCode        = kRegions.containsKey(savedCountry) ? savedCountry : 'IN';
      final savedCurr     = (info['currencySymbol'] as String? ?? '\u20B9').trim();
      _currencySymbol     = savedCurr.isEmpty ? '\u20B9' : savedCurr;
      _currencyC.text     = _currencySymbol;
      _upiC.text          = (info['upiId']   as String?) ?? '';
      _upiNameC.text      = (info['upiName'] as String?) ?? '';
      _paymentLinkC.text  = (info['paymentLink'] as String?) ?? '';
      _bankNameC.text     = (info['bankName'] as String?) ?? '';
      _bankAcctNameC.text = (info['bankAccountName'] as String?) ?? '';
      _bankAcctNoC.text   = (info['bankAccountNo'] as String?) ?? '';
      _bankCodeC.text     = (info['bankCode'] as String?) ?? '';
      _bankExtraC.text    = (info['bankExtra'] as String?) ?? '';
      _fyStartMonth       = (info['fyStartMonth'] as int?) ?? 4;
      final profile = (info['taxProfile'] as String? ?? 'No Tax').trim();
      _taxProfile = kTaxProfiles.contains(profile) ? profile : 'Custom';
      _taxType = (info['taxType'] as String? ?? 'none').trim().toLowerCase();
      if (!['none','gst','vat','sales','consumption'].contains(_taxType)) _taxType = 'none';
      _taxMode = ((info['taxMode'] as String? ?? 'exclusive').trim().toLowerCase() == 'inclusive') ? 'inclusive' : 'exclusive';
      final taxRate = (info['taxRate'] as num?)?.toDouble() ?? double.tryParse((info['taxRate'] ?? '').toString()) ?? 0.0;
      _taxRateC.text = _formatRateText(taxRate);
      _taxRegNoC.text = (info['taxRegNo'] as String? ?? '').trim();
      final openCash = (info['openingCashBalance'] as num?)?.toDouble() ?? 0.0;
      final openBank = (info['openingBankBalance'] as num?)?.toDouble() ?? 0.0;
      _openingCashC.text = openCash == 0.0 ? '' : openCash.toStringAsFixed(2);
      _openingBankC.text = openBank == 0.0 ? '' : openBank.toStringAsFixed(2);
      _openingBalanceDate = (info['openingBalanceDate'] as String? ?? '').trim();
    });
  }

  Future<void> _pickAndSaveLogo() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final pf = res.files.single;
    Uint8List? bytes = pf.bytes;
    if (bytes == null && pf.path != null) {
      bytes = await File(pf.path!).readAsBytes();
    }
    if (bytes == null || bytes.isEmpty) return;
    setState(() => _logoBusy = true);
    try {
      await DatabaseHelper.saveBusinessLogo(bytes, pf.name);
      final verified = await DatabaseHelper.getVerifiedBusinessLogoBytes();
      if (!mounted) return;
      setState(() => _logoBytes = verified);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business logo saved & verified.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save logo: $e')));
    } finally {
      if (mounted) setState(() => _logoBusy = false);
    }
  }

  Future<void> _removeLogo() async {
    setState(() => _logoBusy = true);
    await DatabaseHelper.removeBusinessLogo();
    if (!mounted) return;
    setState(() { _logoBytes = null; _logoBusy = false; });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business logo removed.')));
  }

  Future<void> _openAccountAttachments() async {
    final label = _nameC.text.trim().isNotEmpty ? _nameC.text.trim() : 'Business Account';
    await AttachmentSheet.show(
      context,
      entityType: 'business_account',
      entityId: 1,
      title: 'Account Docs — $label',
    );
    final counts = await DatabaseHelper.getAttachmentCountsByEntity('business_account');
    if (mounted) setState(() => _accountAttachmentCount = counts[1] ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).businessInfoTitle),
        actions: [
          AppUI.attachmentIconButton(
            context,
            count: _accountAttachmentCount,
            tooltip: 'Account Documents & Certificates',
            onPressed: _openAccountAttachments,
          ),
        ],
      ),
      body: Scrollbar(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.pagePadding.top, s.pagePadding.right, 24 + bottomInset),
          child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Icon(Icons.store, size: s.isCompact ? 42 : 48, color: cs.primary), const SizedBox(height: 8),
            Text(AppLocalizations.of(context).biIntroCaption, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
            SizedBox(height: s.gapMd),
            Card(
              child: Padding(
                padding: s.cardPadding,
                child: Row(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: _logoBytes != null ? Colors.white : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.primary, width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _logoBytes != null
                          ? Image.memory(_logoBytes!, fit: BoxFit.contain)
                          : Icon(Icons.add_photo_alternate_outlined, size: 30, color: cs.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context).biBusinessLogo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(AppLocalizations.of(context).biLogoCaption, style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _logoBusy ? null : _pickAndSaveLogo,
                                icon: const Icon(Icons.upload, size: 16),
                                label: Text(_logoBytes == null ? AppLocalizations.of(context).biUploadLogo : AppLocalizations.of(context).biChange),
                                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10)),
                              ),
                              if (_logoBytes != null)
                                TextButton.icon(
                                  onPressed: _logoBusy ? null : _removeLogo,
                                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                  label: Text(AppLocalizations.of(context).biRemove, style: const TextStyle(color: Colors.red)),
                                  style: TextButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: s.gapMd),
            Card(
              child: Padding(
                padding: s.cardPadding,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
                      ),
                      child: Icon(Icons.folder_copy_outlined, color: cs.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppLocalizations.of(context).biAccountDocs,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                              ),
                              if (_accountAttachmentCount > 0)
                                AppUI.tag(
                                  '$_accountAttachmentCount doc${_accountAttachmentCount == 1 ? '' : 's'}',
                                  cs.primary,
                                  fontSize: 10.5,
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppLocalizations.of(context).biDocsCaption,
                            style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _openAccountAttachments,
                            icon: const Icon(Icons.attach_file, size: 16),
                            label: Text(_accountAttachmentCount > 0 ? 'Manage Documents ($_accountAttachmentCount)' : AppLocalizations.of(context).biAttachDoc),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 32),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: s.gapMd),
            TextFormField(controller: _nameC, decoration: AppUI.inputDecoration(AppLocalizations.of(context).biBusinessName, i: Icons.business),
                validator: (v) => v==null||v.trim().isEmpty ? 'Business Name is required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _phoneC,  decoration: AppUI.inputDecoration(AppLocalizations.of(context).biPrimaryPhone, i: Icons.phone), keyboardType: TextInputType.phone)),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _phone2C, decoration: AppUI.inputDecoration(AppLocalizations.of(context).biAlternatePhone), keyboardType: TextInputType.phone)),
            ]),
            const SizedBox(height: 12),
            TextFormField(controller: _emailC,   decoration: AppUI.inputDecoration(AppLocalizations.of(context).biEmailAddress, i: Icons.email), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            TextFormField(controller: _addressC, decoration: AppUI.inputDecoration(AppLocalizations.of(context).biAddress, i: Icons.location_on), maxLines: 2),

            SizedBox(height: s.gapMd + 10),
            Text(AppLocalizations.of(context).biRegionCurrencyHeader, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('country_$_countryCode'),
              initialValue: _countryCode,
              decoration: AppUI.inputDecoration(AppLocalizations.of(context).biCountryRegion, i: Icons.public),
              items: kRegionCodes.map((code) => DropdownMenuItem(value: code, child: Text(regionMeta(code)['name'] as String))).toList(),
              onChanged: (v) { if (v != null && v != _countryCode) _applyRegionDefaults(v); },
            ),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context).biRegionCaption, style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: s.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${AppLocalizations.of(context).biCurrencySymbolLabel} $_currencySymbol', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _currencyChips.map((sym) => ChoiceChip(
                        label: Text(sym, style: const TextStyle(fontSize: 14)),
                        selected: _currencySymbol == sym,
                        onSelected: (_) => setState(() {
                          _currencySymbol = sym;
                          _currencyC.text = sym;
                        }),
                      )).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _currencyC,
                      maxLength: 4,
                      decoration: AppUI.inputDecoration(AppLocalizations.of(context).biCustomCurrencyLabel, i: Icons.currency_exchange).copyWith(counterText: ''),
                      onChanged: (v) {
                        if (v.trim().isNotEmpty) setState(() => _currencySymbol = v.trim());
                      },
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Currency symbol is required' : null,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: s.gapMd + 10),
            Text(AppLocalizations.of(context).biFiscalTaxSetup, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              key: ValueKey('fy_$_fyStartMonth'),
              initialValue: _fyStartMonth,
              decoration: AppUI.inputDecoration(AppLocalizations.of(context).biFyStartMonth, i: Icons.calendar_month),
              items: _months.map((m) => DropdownMenuItem<int>(value: m['val'] as int, child: Text(m['name'] as String))).toList(),
              onChanged: (v) { if (v != null) setState(() => _fyStartMonth = v); },
            ),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context).biFyCaption, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              key: ValueKey('taxp_$_taxProfile'),
              initialValue: _taxProfile,
              decoration: AppUI.inputDecoration(AppLocalizations.of(context).biTaxProfile, i: Icons.account_balance),
              items: kTaxProfiles.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) { if (v != null) _applyTaxProfile(v); },
            ),
            if (_taxProfile == 'Custom') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('taxt_$_taxType'),
                initialValue: _taxType,
                decoration: AppUI.inputDecoration(AppLocalizations.of(context).biTaxType, i: Icons.receipt_long),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('No Tax')),
                  DropdownMenuItem(value: 'gst', child: Text('GST')),
                  DropdownMenuItem(value: 'vat', child: Text('VAT')),
                  DropdownMenuItem(value: 'sales', child: Text('Sales Tax')),
                  DropdownMenuItem(value: 'consumption', child: Text('Consumption Tax')),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _taxType = v;
                    if (_taxType == 'none') _taxRegNoC.clear();
                  });
                },
              ),
            ],
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: _taxRateC,
                  enabled: _taxType != 'none',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: AppUI.inputDecoration(
                    AppLocalizations.of(context).biDefaultTaxRateLabel(_taxTypeLabel(_taxType)),
                    i: Icons.percent,
                  ).copyWith(
                    helperText: AppLocalizations.of(context).biDefaultTaxRateHelper,
                    helperMaxLines: 2,
                  ),
                  validator: (v) {
                    if (_taxType == 'none') return null;
                    final n = double.tryParse((v ?? '').trim());
                    if (n == null) return 'Invalid rate';
                    if (n < 0 || n > 100) return 'Use 0 to 100';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('taxm_$_taxMode'),
                  initialValue: _taxMode,
                  isExpanded: true,
                  decoration: AppUI.inputDecoration(AppLocalizations.of(context).biTaxMode),
                  items: [
                    DropdownMenuItem(value: 'exclusive', child: Text(AppLocalizations.of(context).biTaxExclusive, overflow: TextOverflow.ellipsis, maxLines: 1)),
                    DropdownMenuItem(value: 'inclusive', child: Text(AppLocalizations.of(context).biTaxInclusive, overflow: TextOverflow.ellipsis, maxLines: 1)),
                  ],
                  onChanged: _taxType == 'none' ? null : (v) {
                    if (v == null) return;
                    setState(() => _taxMode = v);
                  },
                ),
              ),
            ]),
            if (_taxType != 'none') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _taxRegNoC,
                decoration: AppUI.inputDecoration(_taxRegLabel(_taxType), i: Icons.badge_outlined).copyWith(
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _taxRegNoC,
                    builder: (ctx, val, _) => val.text.trim().isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            icon: const Icon(Icons.copy_outlined, size: 18),
                            tooltip: 'Copy ${_taxRegLabel(_taxType)}',
                            onPressed: () => AppUI.copyText(ctx, val.text, label: _taxRegLabel(_taxType)),
                          ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _taxType == 'none'
                  ? AppLocalizations.of(context).biNoTaxApplied
                  : 'Final invoices will use ${_taxTypeLabel(_taxType)} (${_taxMode == 'inclusive' ? 'inclusive' : 'exclusive'}) at saved rate.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),

            SizedBox(height: s.gapMd + 10),
            Text(AppLocalizations.of(context).biOpeningBalances, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context).biOpeningBalancesCaption,
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppUI.buildTextField(
                    controller: _openingCashC,
                    label: '${AppLocalizations.of(context).biOpeningCash} ($_currencySymbol)',
                    icon: Icons.payments_outlined,
                    type: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return null;
                      return double.tryParse(t) == null ? 'Invalid amount' : null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppUI.buildTextField(
                    controller: _openingBankC,
                    label: '${AppLocalizations.of(context).biOpeningBank} ($_currencySymbol)',
                    icon: Icons.account_balance_outlined,
                    type: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.isEmpty) return null;
                      return double.tryParse(t) == null ? 'Invalid amount' : null;
                    },
                  ),
                ),
              ],
            ),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.calendar_month_outlined, size: 20),
                title: Text(
                  _openingBalanceDate.isEmpty
                      ? AppLocalizations.of(context).biAsOfDateAllHistory
                      : '${AppLocalizations.of(context).biAsOfDatePrefix} ${DatabaseHelper.formatDateString(_openingBalanceDate)}',
                  style: const TextStyle(fontSize: 13.5),
                ),
                trailing: _openingBalanceDate.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        tooltip: 'Clear date',
                        onPressed: () => setState(() => _openingBalanceDate = ''),
                      ),
                onTap: () async {
                  final initial = DateTime.tryParse(_openingBalanceDate) ?? DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _openingBalanceDate = DatabaseHelper.isoDate(picked));
                  }
                },
              ),
            ),

            SizedBox(height: s.gapMd + 10),
            Text(AppLocalizations.of(context).biBankPaymentDetails, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            ...AppUI.buildBankDetailsFields(
              countryCode: _countryCode,
              bankNameC: _bankNameC,
              bankAccountNameC: _bankAcctNameC,
              bankAccountNoC: _bankAcctNoC,
              bankCodeC: _bankCodeC,
              bankExtraC: _bankExtraC,
              upiIdC: _upiC,
              upiNameC: _upiNameC,
              paymentLinkC: _paymentLinkC,
            ),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(
              icon: const Icon(Icons.save), label: Text(AppLocalizations.of(context).biSaveBusinessInfo),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final messenger = ScaffoldMessenger.of(context); final nav = Navigator.of(context);
                final savedMsg = AppLocalizations.of(context).biSavedToast;
                final effectiveType = _taxType;
                final effectiveRate = effectiveType == 'none' ? 0.0 : (double.tryParse(_taxRateC.text.trim()) ?? 0.0);
                final effectiveMode = effectiveType == 'none' ? 'exclusive' : _taxMode;
                final effectiveRegNo = effectiveType == 'none' ? '' : _taxRegNoC.text.trim();
                final effectiveCurrency = _currencyC.text.trim().isEmpty ? _currencySymbol : _currencyC.text.trim();
                await DatabaseHelper.saveBusinessInfo(
                  _nameC.text.trim(),
                  _phoneC.text.trim(),
                  _phone2C.text.trim(),
                  _emailC.text.trim(),
                  _addressC.text.trim(),
                  _upiC.text.trim(),
                  _upiNameC.text.trim(),
                  taxProfile: _taxProfile,
                  taxType: effectiveType,
                  taxRate: effectiveRate,
                  taxMode: effectiveMode,
                  taxRegNo: effectiveRegNo,
                  fyStartMonth: _fyStartMonth,
                  countryCode: _countryCode,
                  currencySymbol: effectiveCurrency,
                  bankName: _bankNameC.text.trim(),
                  bankAccountName: _bankAcctNameC.text.trim(),
                  bankAccountNo: _bankAcctNoC.text.trim(),
                  bankCode: _bankCodeC.text.trim(),
                  bankExtra: _bankExtraC.text.trim(),
                  paymentLink: _paymentLinkC.text.trim(),
                  openingCashBalance: double.tryParse(_openingCashC.text.trim()) ?? 0.0,
                  openingBankBalance: double.tryParse(_openingBankC.text.trim()) ?? 0.0,
                  openingBalanceDate: _openingBalanceDate,
                );
                if (!mounted) return;
                messenger.showSnackBar(SnackBar(content: Text(savedMsg))); nav.pop();
              },
            )),
          ])),
        ),
      ),
    );
  }
}

// ========Parties Management Screen (Customers & Suppliers)========
class PartiesManagementScreen extends StatelessWidget {
  const PartiesManagementScreen({super.key});
  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: Text(l10n.partiesTitle),
        bottom: AppUI.pillTabBar(context, [Tab(text: l10n.tabCustomers), Tab(text: l10n.tabSuppliers)]),
      ),
      body: const TabBarView(children: [_PartiesListTab(partyType: 'Customer'), _PartiesListTab(partyType: 'Supplier')]),
    ),
  );
  }
}

class _PartiesListTab extends StatefulWidget {
  final String partyType; const _PartiesListTab({required this.partyType});
  @override State<_PartiesListTab> createState() => _PartiesListTabState();
}

class _PartiesListTabState extends State<_PartiesListTab> {
  List<Map<String, dynamic>> _parties = []; Map<int, double> _owedBalances = {}; Map<int, int> _attachmentCounts = {};
  final _searchCtrl = TextEditingController(); Timer? _debounce;
  String _filterMode = 'All';

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final data = await DatabaseHelper.getCustomers(search: _searchCtrl.text, partyType: widget.partyType);
    final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('party');
    final bals = <int, double>{};
    for (final c in data) {
      final id = c['id'] as int;
      final nm = c['name'] as String? ?? '';
      bals[id] = widget.partyType == 'Supplier'
          ? await DatabaseHelper.getSupplierOwedBalance(id, nm)
          : await DatabaseHelper.getCustomerOwedBalance(id, nm);
    }
    List<Map<String, dynamic>> filtered = data;
    if (_filterMode == 'With Balance') {
      filtered = filtered.where((c) => (bals[c['id']] ?? 0.0) > 0).toList();
    } else if (_filterMode == 'Blacklisted') {
      filtered = filtered.where((c) => (c['isBlacklisted'] as int? ?? 0) == 1).toList();
    }
    if (!mounted) return;
    setState(() {
      _parties = filtered;
      _owedBalances = bals;
      _attachmentCounts = attCounts;
    });
  }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  Future<void> _makePhoneCall(String p1, String p2) => AppUI.callParty(context, phone1: p1, phone2: p2);

  Future<void> _showPartyDialog({Map<String, dynamic>? existing}) async {
    final changed = await AppUI.showPartyFormDialog(
      context,
      partyType: widget.partyType,
      existing: existing,
      initialAttachmentCount: existing != null ? (_attachmentCounts[existing['id']] ?? 0) : 0,
    );
    if (changed && mounted) _load();
  }

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: widget.partyType == 'Supplier' ? l10n.searchSuppliers : l10n.searchCustomers,
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: [l10n.partiesFilterAll, l10n.partiesFilterWithBalance, l10n.partiesFilterBlacklisted],
          onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
        ),
        SizedBox(height: s.gapSm),
        Expanded(child: _parties.isEmpty ? Center(child: Text(widget.partyType == 'Supplier' ? l10n.partiesNoSuppliers : l10n.partiesNoCustomers)) : Scrollbar(
          child: ListView.builder(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 76 + bottomInset),
            itemCount: _parties.length,
            itemBuilder: (_, i) {
              final c = _parties[i], name = c['name'] as String? ?? '', owed = _owedBalances[c['id']] ?? 0.0, isBl = (c['isBlacklisted'] as int? ?? 0) == 1, attCount = _attachmentCounts[c['id']] ?? 0;
              final partyNum = c['customerNumber'] as String? ?? '';
              final termDays = c['paymentTermDays'] as int?;
              final hasTerms = termDays != null && termDays >= 0;
              return AppUI.accentCard(
                context,
                accentColor: isBl ? Colors.redAccent : null,
                tintColor: isBl ? Colors.redAccent : null,
                onTap: () async {
                  final nav = Navigator.of(context);
                  await nav.push(MaterialPageRoute(builder: (_) => PartyProfileScreen(party: c, partyType: widget.partyType)));
                  if (!mounted) return;
                  _load();
                },
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(radius: s.isCompact ? 18 : 20, backgroundColor: isBl ? Colors.red.withValues(alpha: 0.15) : Theme.of(context).colorScheme.primary.withValues(alpha: 0.16), child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: TextStyle(color: isBl ? Colors.red : Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      if (isBl) const Padding(padding: EdgeInsets.only(right: 5), child: Icon(Icons.block, size: 14, color: Colors.red)),
                      Expanded(child: Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: isBl ? Colors.red : null), overflow: TextOverflow.ellipsis)),
                      if (owed > 0) ...[
                        const SizedBox(width: 6),
                        AppUI.tag(
                          '${widget.partyType == 'Supplier' ? 'Payable' : 'Owes'} ${formatMoney(owed, decimals: 0)}',
                          widget.partyType == 'Supplier' ? Colors.redAccent : Colors.green,
                          fontSize: 10.5,
                          radius: 6,
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        ),
                      ],
                      SizedBox(
                        width: 28,
                        height: 24,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, size: 18),
                          tooltip: 'Options',
                          padding: EdgeInsets.zero,
                          onSelected: (v) async {
                            if (v == 'new_order') {
                              AppUI.showOrderModePicker(
                                context,
                                isVendor: widget.partyType == 'Supplier',
                                initialPartyId: c['id'] as int,
                                onDone: _load,
                              );
                            } else if (v == 'profile') {
                              await Navigator.push(context, MaterialPageRoute(builder: (_) => PartyProfileScreen(party: c, partyType: widget.partyType)));
                              if (mounted) _load();
                            } else if (v == 'call') {
                              _makePhoneCall(c['phone'] ?? '', c['phone2'] ?? '');
                            } else if (v == 'edit') {
                              _showPartyDialog(existing: c);
                            } else if (v == 'attachments') {
                              await AttachmentSheet.show(
                                context,
                                entityType: 'party',
                                entityId: c['id'] as int,
                                title: 'Docs — $name',
                              );
                              if (mounted) _load();
                            } else if (v == 'blacklist') {
                              final ok = await _confirmDialog(
                                context,
                                title: isBl ? 'Remove Flag' : 'Blacklist',
                                message: isBl ? 'Remove blacklist flag for $name?' : 'Flag $name as blacklisted / high risk?',
                                confirmLabel: isBl ? 'Remove' : 'Flag',
                              );
                              if (ok && mounted) {
                                await DatabaseHelper.toggleBlacklist(c['id'] as int, !isBl);
                                if (mounted) _load();
                              }
                            }
                          },
                          itemBuilder: (_) {
                            final l10n = AppLocalizations.of(context);
                            return [
                              PopupMenuItem(value: 'new_order', child: Row(children: [Icon(widget.partyType == 'Supplier' ? Icons.add_shopping_cart : Icons.playlist_add, size: 18, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text(widget.partyType == 'Supplier' ? l10n.menuNewPo : l10n.menuNewOrder, style: TextStyle(color: Theme.of(context).colorScheme.primary))])),
                              PopupMenuItem(value: 'profile', child: Row(children: [const Icon(Icons.receipt_long_outlined, size: 18), const SizedBox(width: 8), Text(l10n.menuStatementHistory)])),
                              PopupMenuItem(value: 'call', child: Row(children: [const Icon(Icons.call, size: 18, color: Colors.green), const SizedBox(width: 8), Text(l10n.menuCall)])),
                              PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit_outlined, size: 18), const SizedBox(width: 8), Text(l10n.menuEdit)])),
                              PopupMenuItem(value: 'attachments', child: Row(children: [Icon(Icons.attach_file, size: 18, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text(attCount > 0 ? '${l10n.menuDocuments} ($attCount)' : l10n.menuDocuments)])),
                              PopupMenuItem(value: 'blacklist', child: Row(children: [Icon(isBl ? Icons.check_circle_outline : Icons.block, size: 18, color: isBl ? Colors.green : Colors.red), const SizedBox(width: 8), Text(isBl ? l10n.menuRemoveFlag : l10n.menuFlagBlacklist, style: TextStyle(color: isBl ? Colors.green : Colors.red))])),
                            ];
                          },
                        ),
                      ),
                    ]),
                    if (partyNum.isNotEmpty || hasTerms || attCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 2),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (partyNum.isNotEmpty)
                              Tooltip(
                                message: l10n.partiesCopyNoTooltip(widget.partyType),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => AppUI.copyText(context, partyNum, label: '${widget.partyType} No.'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(4)),
                                    child: Text(partyNum, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                                  ),
                                ),
                              ),
                            if (hasTerms)
                              AppUI.tag(
                                DatabaseHelper.formatPaymentTerms(termDays),
                                Colors.blue,
                                fontSize: 10,
                                radius: 4,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              ),
                            if (attCount > 0)
                              AppUI.tag(
                                '$attCount doc${attCount == 1 ? '' : 's'}',
                                Theme.of(context).colorScheme.primary,
                                fontSize: 10,
                                radius: 4,
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              ),
                          ],
                        ),
                      ),
                    if ((c['phone'] ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text('${c['phone']}${c['phone2'].isNotEmpty ? ' / ${c['phone2']}' : ''}', style: const TextStyle(fontSize: 13))),
                    if ((c['joinedDate'] ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(l10n.partiesSince(DatabaseHelper.formatDateString(c['joinedDate'])), style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color))),
                  ])),
                ]),
              );
            },
          ),
        )),
      ]),
      floatingActionButton: FloatingActionButton(onPressed: () => _showPartyDialog(), tooltip: 'Add ${widget.partyType}', child: Icon(widget.partyType == 'Customer' ? Icons.person_add : Icons.domain_add)),
    );
  }
}

// ========Party Profile Screen (Customer & Supplier)========
class PartyProfileScreen extends StatefulWidget {
  final Map<String, dynamic> party;
  final String partyType;
  const PartyProfileScreen({super.key, required this.party, this.partyType = 'Customer'});
  @override State<PartyProfileScreen> createState() => _PartyProfileScreenState();
}

class _PartyProfileScreenState extends State<PartyProfileScreen> {
  late Map<String, dynamic> _customer;
  List<RentalGroup> _allHistory = [], _history = [];
  List<Map<String, dynamic>> _allPOs = [], _supplierPOs = [];
  Map<String, List<Map<String, dynamic>>> _paymentLogsByGroup = {};
  Map<int, List<Map<String, dynamic>>> _paymentLogsByPO = {};
  Map<int, int> _attachmentCounts = {};
  Map<int, double> _allocatedCredits = {};
  Map<int, List<({String noteNumber, double amount})>> _allocatedCreditDetails = {};
  int _partyAttachmentCount = 0;
  Map<String, dynamic> _stats = {};
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;

  @override void initState() { super.initState(); _customer = widget.party; _load(); }
  @override void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final id = _customer['id'] as int, name = _customer['name'] as String? ?? '';
    final isSupplier = widget.partyType == 'Supplier';
    final partyAttCounts = await DatabaseHelper.getAttachmentCountsByEntity('party');

    if (isSupplier) {
      final stats = await DatabaseHelper.getSupplierLifetimeStats(id, name);
      final logs = await DatabaseHelper.getVendorPaymentHistory();
      final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
      final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('purchase_order');
      final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
      Map<int, List<Map<String, dynamic>>> logMap = {};
      for (var l in logs) {
        final pId = l['poId'] as int;
        logMap.putIfAbsent(pId, () => []).add(l);
      }
      final updated = (await DatabaseHelper.getCustomers(partyType: widget.partyType)).where((c) => c['id'] == id).firstOrNull;
      if (!mounted) return;
      setState(() {
        if (updated != null) _customer = updated;
        _stats = stats;
        _paymentLogsByPO = logMap;
        _attachmentCounts = attCounts;
        _allocatedCredits = allocs;
        _allocatedCreditDetails = allocDetails;
        _partyAttachmentCount = partyAttCounts[id] ?? 0;
        _allPOs = List<Map<String, dynamic>>.from(stats['pos'] ?? []);
        _applyFilter();
        _loading = false;
      });
    } else {
      final history = await DatabaseHelper.getCustomerRentalHistory(id, name);
      final paymentMap = await DatabaseHelper.getPaymentLogsForGroups(history);
      final stats = await DatabaseHelper.getCustomerLifetimeStats(id, name);
      final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('order');
      final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('order');
      final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
      final updated = (await DatabaseHelper.getCustomers(partyType: widget.partyType)).where((c) => c['id'] == id).firstOrNull;
      if (!mounted) return;
      setState(() {
        if (updated != null) _customer = updated;
        _allHistory = history;
        _paymentLogsByGroup = paymentMap;
        _attachmentCounts = attCounts;
        _allocatedCredits = allocs;
        _allocatedCreditDetails = allocDetails;
        _partyAttachmentCount = partyAttCounts[id] ?? 0;
        _stats = stats;
        _applyFilter();
        _loading = false;
      });
    }
  }

  Future<void> _openPartyAttachments() async {
    final id = _customer['id'] as int;
    final name = _customer['name'] as String? ?? widget.partyType;
    await AttachmentSheet.show(
      context,
      entityType: 'party',
      entityId: id,
      title: 'Docs — $name',
    );
    if (mounted) _load();
  }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), () => setState(_applyFilter)); }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (widget.partyType == 'Supplier') {
      var f = List<Map<String, dynamic>>.from(_allPOs);
      if (q.isNotEmpty) f = f.where((p) => (p['poNumber']?.toString().toLowerCase() ?? '').contains(q) || (p['billNumber']?.toString().toLowerCase() ?? '').contains(q) || (p['itemsSummary']?.toString().toLowerCase() ?? '').contains(q)).toList();
      _applyPOSort(f, _sortMode);
      _supplierPOs = f;
    } else {
      var f = List<RentalGroup>.from(_allHistory);
      if (q.isNotEmpty) {
        f = f.where((g) =>
          (g.orderId?.toString() ?? '').contains(q) ||
          g.proformaNumber.toLowerCase().contains(q) ||
          g.invoiceNumber.toLowerCase().contains(q) ||
          g.customerRefNo.toLowerCase().contains(q) ||
          g.notes.toLowerCase().contains(q) ||
          g.items.any((i) => (i['itemName'] as String? ?? '').toLowerCase().contains(q)),
        ).toList();
      }
      _applySort(f, _sortMode);
      _history = f;
    }
  }

  Future<void> _toggleBlacklist() async {
    final cur = (_customer['isBlacklisted'] as int? ?? 0) == 1;
    if (await _confirmDialog(context, title: cur ? 'Remove Flag' : 'Blacklist', message: cur ? 'Remove blacklist flag?' : 'Flag as blacklisted / high risk?', confirmLabel: cur ? 'Remove' : 'Flag')) {
      if (!mounted) return;
      await DatabaseHelper.toggleBlacklist(_customer['id'] as int, !cur); _load();
    }
  }

  Future<void> _openInvoicePdf(int orderId, {required bool finalInvoice, bool isSale = false}) async {
    await AppUI.openPdfDocument(
      context,
      buildPdf: (size) => finalInvoice
          ? DatabaseHelper.generatePdfFinalInvoiceForOrder(orderId, pageSize: size)
          : DatabaseHelper.generatePdfProformaForOrder(orderId, pageSize: size),
      previewTitle: finalInvoice ? (isSale ? 'Sales Invoice' : 'Final Invoice') : (isSale ? 'Sales Order' : 'Proforma'),
      shareFilename: finalInvoice
          ? (isSale ? 'sales_invoice_order_$orderId.pdf' : 'final_invoice_order_$orderId.pdf')
          : (isSale ? 'sales_order_$orderId.pdf' : 'proforma_order_$orderId.pdf'),
    );
  }

  Future<void> _handleReturn(RentalGroup g) async => await TransactionDialogs.handleReturn(context, g, _load);

  Widget _buildCard(RentalGroup g) {
    final docNum = g.invoiceNumber.isNotEmpty
        ? g.invoiceNumber
        : (g.proformaNumber.isNotEmpty ? g.proformaNumber : null);
    return UniversalCustomerOrderCard(
      group: g,
      paymentLogs: _paymentLogsByGroup[g.paymentGroupKey],
      attachmentCount: g.orderId != null ? (_attachmentCounts[g.orderId!] ?? 0) : 0,
      allocatedCredit: g.orderId != null ? (_allocatedCredits[g.orderId!] ?? 0.0) : 0.0,
      allocatedCreditDetails: g.orderId != null ? (_allocatedCreditDetails[g.orderId!] ?? const []) : const [],
      showCustomerName: false,
      onReload: _load,
      onEdit: () => TransactionDialogs.editGroup(context, g, _load),
      onReturn: !g.isFullyReturned ? () => _handleReturn(g) : null,
      onProforma: !g.isFullyReturned && g.orderId != null ? () => _openInvoicePdf(g.orderId!, finalInvoice: false, isSale: g.isSale) : null,
      onPdf: g.isFullyReturned && g.orderId != null ? () => _openInvoicePdf(g.orderId!, finalInvoice: true, isSale: g.isSale) : null,
      onCancel: !g.isCancelled ? () async { final label = g.isSale ? (g.isFullyReturned ? 'Direct Sale' : 'Sales Order') : (g.isFullyReturned ? 'Invoice' : 'Order'); final confirmed = await _confirmDialog(context, title: 'Cancel $label', message: 'Cancel $label?'); if (!mounted) return; if (confirmed) { await DatabaseHelper.cancelRentalGroup(g.items.map((i) => i['id'] as int).toList()); _load(); } } : null,
      onViewPayments: () => AppUI.showLedgerViewPicker(
        context,
        orderId: g.orderId,
        fallbackRentalId: g.orderId == null ? (g.fallbackId ?? g.items.firstOrNull?['id']) : null,
        displayDocNumber: docNum,
        onReturn: _load,
      ),
    );
  }

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isSupplier = widget.partyType == 'Supplier';
    final name = _customer['name'] as String? ?? '', isBl = (_customer['isBlacklisted'] as int? ?? 0) == 1, owed = (_stats['owedBalance'] as double?) ?? 0.0, ref = (_stats['refundBalance'] as double?) ?? 0.0;
    final partyNum = (_customer['customerNumber'] as String? ?? '').trim();
    final taxRegNo = (_customer['taxRegNo'] as String? ?? '').trim();
    final rMeta = regionMeta(s.activeCountryCode);
    final taxRegLabel = (rMeta['taxRegLabel'] as String? ?? 'Tax Reg No.').trim();
    final termDays = _customer['paymentTermDays'] as int?;
    final hasTerms = termDays != null && termDays >= 0;
    final bankName = (_customer['bankName'] as String? ?? '').trim();
    final bankAccountName = (_customer['bankAccountName'] as String? ?? '').trim();
    final bankAccountNo = (_customer['bankAccountNo'] as String? ?? '').trim();
    final bankCode = (_customer['bankCode'] as String? ?? '').trim();
    final bankExtra = (_customer['bankExtra'] as String? ?? '').trim();
    final upiId = (_customer['upiId'] as String? ?? '').trim();
    final upiName = (_customer['upiName'] as String? ?? '').trim();
    final paymentLink = (_customer['paymentLink'] as String? ?? '').trim();
    final hasBank = bankName.isNotEmpty ||
        bankAccountName.isNotEmpty ||
        bankAccountNo.isNotEmpty ||
        bankCode.isNotEmpty ||
        bankExtra.isNotEmpty ||
        upiId.isNotEmpty ||
        upiName.isNotEmpty ||
        paymentLink.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          AppUI.attachmentIconButton(
            context,
            count: _partyAttachmentCount,
            tooltip: '${widget.partyType} Documents & KYC',
            onPressed: _openPartyAttachments,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit ${widget.partyType}',
            onPressed: () async {
              final changed = await AppUI.showPartyFormDialog(
                context,
                partyType: widget.partyType,
                existing: _customer,
                initialAttachmentCount: _partyAttachmentCount,
              );
              if (changed && mounted) _load();
            },
          ),
          IconButton(
            icon: Icon(isBl ? Icons.block : Icons.person_off_outlined, color: isBl ? Colors.red : null),
            tooltip: isBl ? 'Remove Flag / Unblacklist' : 'Flag / Blacklist ${widget.partyType}',
            onPressed: _toggleBlacklist,
          ),
        ],
      ),
      body: _loading ? AppUI.skeletonListView(context) : Column(children: [
        Expanded(child: RefreshIndicator(onRefresh: _load, child: Scrollbar(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.pagePadding.top, s.pagePadding.right, 48 + bottomInset),
            children: [
              Card(child: Padding(padding: s.cardPadding, child: Column(children: [
                Row(children: [CircleAvatar(radius: s.isCompact ? 24 : 28, backgroundColor: isBl ? Colors.red.withValues(alpha: 0.15) : cs.primary.withValues(alpha: 0.18), child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: TextStyle(fontSize: s.isCompact ? 20 : 24, fontWeight: FontWeight.bold, color: isBl ? Colors.red : cs.primary))), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Expanded(child: Text(name, style: TextStyle(fontSize: s.isCompact ? 18 : 20, fontWeight: FontWeight.bold))), if (isBl) AppUI.tag('FLAGGED / BLACKLISTED', Colors.red, fontSize: 10, radius: 4)]),
                  if (partyNum.isNotEmpty || (_customer['joinedDate'] ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (partyNum.isNotEmpty)
                            AppUI.copyableTag(
                              context,
                              partyNum,
                              cs.primary,
                              copyValue: partyNum,
                              copyLabel: '${widget.partyType} No.',
                              fontSize: 10.5,
                              radius: 4,
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            ),
                          if ((_customer['joinedDate'] ?? '').isNotEmpty)
                            Text('Since ${DatabaseHelper.formatDateString(_customer['joinedDate'])}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                        ],
                      ),
                    ),
                ]))]),
                if ((_customer['phone']??'').isNotEmpty || (_customer['email']??'').isNotEmpty || (_customer['address']??'').isNotEmpty || (_customer['notes']??'').isNotEmpty || taxRegNo.isNotEmpty || hasTerms) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                if ((_customer['phone']??'').isNotEmpty) _InfoRow(icon: Icons.phone, text: '${_customer['phone']}${(_customer['phone2']??'').isNotEmpty ? ' / ${_customer['phone2']}' : ''}'), if ((_customer['email']??'').isNotEmpty) _InfoRow(icon: Icons.email, text: _customer['email']), if ((_customer['address']??'').isNotEmpty) _InfoRow(icon: Icons.location_on, text: _customer['address']), if ((_customer['notes']??'').isNotEmpty) _InfoRow(icon: Icons.notes, text: _customer['notes']),
                if (taxRegNo.isNotEmpty)
                  Tooltip(
                    message: 'Tap to copy $taxRegLabel',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => AppUI.copyText(context, taxRegNo, label: taxRegLabel),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Icon(Icons.badge_outlined, size: 16, color: cs.primary),
                            const SizedBox(width: 8),
                            Expanded(child: Text('$taxRegLabel: $taxRegNo', style: const TextStyle(fontSize: 13))),
                            Icon(Icons.copy_outlined, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (hasTerms) _InfoRow(icon: Icons.event_repeat_outlined, text: 'Payment Terms: ${DatabaseHelper.formatPaymentTerms(termDays)}'),
                if (hasBank) ...[
                  const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                  Row(
                    children: [
                      Icon(Icons.account_balance_outlined, size: 16, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bank Account & Payment Details',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: cs.primary),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined, size: 17),
                        tooltip: 'Copy bank details',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        onPressed: () async {
                          final lines = <String>[
                            if (bankName.isNotEmpty) 'Bank: $bankName',
                            if (bankAccountName.isNotEmpty) 'A/C Name: $bankAccountName',
                            if (bankAccountNo.isNotEmpty) '${rMeta['bankAccountLabel']}: $bankAccountNo',
                            if (bankCode.isNotEmpty) '${rMeta['bankCodeLabel']}: $bankCode',
                            if (bankExtra.isNotEmpty) 'Branch/Info: $bankExtra',
                            if (upiId.isNotEmpty) 'UPI ID: $upiId${upiName.isNotEmpty ? ' ($upiName)' : ''}',
                            if (paymentLink.isNotEmpty) 'Payment Link: $paymentLink',
                          ];
                          await Clipboard.setData(ClipboardData(text: lines.join('\n')));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank details copied')));
                        },
                      ),
                    ],
                  ),
                  if (bankName.isNotEmpty) _InfoRow(icon: Icons.account_balance, text: 'Bank: $bankName'),
                  if (bankAccountName.isNotEmpty) _InfoRow(icon: Icons.person_outline, text: 'A/C Holder: $bankAccountName'),
                  if (bankAccountNo.isNotEmpty) _InfoRow(icon: Icons.numbers, text: '${rMeta['bankAccountLabel']}: $bankAccountNo'),
                  if (bankCode.isNotEmpty) _InfoRow(icon: Icons.pin_outlined, text: '${rMeta['bankCodeLabel']}: $bankCode'),
                  if (bankExtra.isNotEmpty) _InfoRow(icon: Icons.info_outline, text: bankExtra),
                  if (upiId.isNotEmpty || upiName.isNotEmpty)
                    _InfoRow(
                      icon: Icons.qr_code_2,
                      text: upiId.isNotEmpty
                          ? 'UPI: $upiId${upiName.isNotEmpty ? ' ($upiName)' : ''}'
                          : 'UPI Name: $upiName',
                    ),
                  if (paymentLink.isNotEmpty) _InfoRow(icon: Icons.link, text: 'Payment Link: $paymentLink'),
                ],
                const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _openPartyAttachments,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(Icons.attach_file, size: 16, color: cs.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _partyAttachmentCount > 0
                                ? '$_partyAttachmentCount verified document${_partyAttachmentCount == 1 ? '' : 's'} attached'
                                : 'Documents & KYC (Tap to attach)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: _partyAttachmentCount > 0 ? cs.primary : null,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, size: 18, color: Theme.of(context).textTheme.bodySmall?.color),
                      ],
                    ),
                  ),
                ),
              ]))),
              SizedBox(height: s.gapMd),
              Builder(builder: (_) {
                final statCards = <Widget>[
                  _StatCard(label: isSupplier ? 'Lifetime Procured' : 'Lifetime Billed', value: formatMoney(_stats['totalSpent'] ?? 0), icon: Icons.receipt_long, color: Colors.blue),
                  _StatCard(label: isSupplier ? 'Total PO Bills' : 'Total Invoices', value: '${_stats['totalInvoices'] ?? 0}', icon: Icons.folder_copy, color: Colors.purple),
                  _StatCard(label: isSupplier ? 'Active POs' : 'Active Items', value: '${_stats['activeRentals'] ?? 0}', icon: isSupplier ? Icons.shopping_cart : Icons.handshake, color: Colors.orange),
                  if ((_stats['badDebt'] ?? 0) > 0) _StatCard(label: 'Bad Debt', value: formatMoney(_stats['badDebt']), icon: Icons.money_off, color: Colors.redAccent),
                  if (owed > 0) _StatCard(label: isSupplier ? 'Payable Due' : 'Amount Due', value: formatMoney(owed), icon: Icons.payments, color: isSupplier ? Colors.redAccent : Colors.green),
                  if (ref > 0) _StatCard(label: isSupplier ? 'Overpaid / Refund' : 'Refund Due', value: formatMoney(ref), icon: Icons.undo, color: isSupplier ? Colors.green : Colors.orange),
                ];
                final rows = <Widget>[];
                for (int i = 0; i < statCards.length; i += 2) {
                  if (i > 0) rows.add(SizedBox(height: s.gapSm));
                  final first = statCards[i];
                  final second = i + 1 < statCards.length ? statCards[i + 1] : null;
                  rows.add(IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: first),
                        SizedBox(width: s.gapSm),
                        if (second != null) Expanded(child: second) else const Expanded(child: SizedBox()),
                      ],
                    ),
                  ));
                }
                return Column(children: rows);
              }),
              if (owed > 0 || ref > 0) ...[
                Builder(builder: (_) {
                  final Color alertCol = owed > 0
                      ? (isSupplier ? Colors.redAccent : Colors.green)
                      : (isSupplier ? Colors.green : Colors.orange);
                  final List<dynamic> openDocs = owed > 0
                      ? (isSupplier
                          ? _allPOs.where((po) => (po['isCancelled'] as int? ?? 0) == 0 && (po['isReceived'] as int? ?? 1) == 1 && DatabaseHelper.poBalance(po) > 0.01).toList()
                          : _allHistory.where((g) => !g.isCancelled && g.isFullyReturned && !g.isSettled && g.balance > 0.01).toList())
                      : (ref > 0
                          ? (isSupplier
                              ? _allPOs.where((po) {
                                  final isCanc = (po['isCancelled'] as int? ?? 0) == 1;
                                  final isRec = (po['isReceived'] as int? ?? 1) == 1;
                                  if (!isCanc && !isRec) return false;
                                  return DatabaseHelper.poBalance(po) < -0.01;
                                }).toList()
                              : _allHistory.where((g) => (g.isFullyReturned || g.isCancelled) && !g.isSettled && g.balance < -0.01).toList())
                          : const []);
                  return AppUI.accentCard(
                    context,
                    margin: EdgeInsets.only(top: s.gapMd),
                    accentColor: alertCol,
                    tintColor: alertCol,
                    child: Row(children: [
                      Icon(owed > 0 ? Icons.account_balance_wallet_outlined : Icons.undo, color: alertCol),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(owed > 0 ? (isSupplier ? 'Outstanding Payable' : 'Outstanding Balance') : (isSupplier ? 'Vendor Overpayment' : 'Refund Pending'), style: TextStyle(fontWeight: FontWeight.bold, color: alertCol)),
                        Text(owed > 0 ? (isSupplier ? 'Payable ${formatMoney(owed)}' : 'Owes ${formatMoney(owed)}') : (isSupplier ? 'Supplier owes ${formatMoney(ref)}' : 'You owe ${formatMoney(ref)}'), style: const TextStyle(fontSize: 13)),
                      ])),
                      if (openDocs.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: alertCol.withValues(alpha: 0.16),
                            foregroundColor: alertCol,
                            minimumSize: Size(0, s.isCompact ? 32 : 36),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () async {
                            if (owed > 0 && openDocs.length > 1) {
                              TransactionDialogs.settleBulk(context, isVendor: isSupplier, partyName: name, openDocs: openDocs, onSuccess: _load);
                            } else if (owed <= 0 && openDocs.length > 1) {
                              await Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentLedgerScreen(initialLedgerType: isSupplier ? 'Vendor Ledger (A/P)' : 'Customer Ledger (A/R)')));
                              if (mounted) _load();
                            } else if (isSupplier) {
                              TransactionDialogs.settlePO(context, openDocs.first as Map<String, dynamic>, _load);
                            } else {
                              TransactionDialogs.settle(context, openDocs.first as RentalGroup, _load);
                            }
                          },
                          child: Text(
                            owed > 0
                                ? (openDocs.length > 1 ? 'Bulk Pay (${openDocs.length})' : 'Settle')
                                : (openDocs.length > 1 ? 'Refunds (${openDocs.length})' : 'Refund'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ]),
                  );
                }),
              ],
              SizedBox(height: s.gapMd + 4), Row(children: [Icon(isSupplier ? Icons.shopping_cart_checkout : Icons.history, size: 18), const SizedBox(width: 6), Text(isSupplier ? 'Procurement History (${_supplierPOs.length})' : 'Rental History (${_history.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]), const SizedBox(height: 8),
              _SearchBar(
                controller: _searchCtrl,
                hint: isSupplier ? 'Search POs...' : 'Search invoices...',
                padding: EdgeInsets.zero,
                onClear: () { _searchCtrl.clear(); setState(_applyFilter); },
                onChanged: _onSearch,
                sortValue: _sortMode,
                sortOptions: kSortOptions,
                onSortChanged: (v) => setState(() { _sortMode = v; _applyFilter(); }),
              ),
              SizedBox(height: s.gapMd),
              if (isSupplier) ...[
                if (_supplierPOs.isEmpty) Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No procurement history matches.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color))))
                else ..._supplierPOs.map((po) {
                  final poId = po['id'] as int;
                  final poNum = po['poNumber'] as String? ?? '';
                  return UniversalVendorOrderCard(
                    po: po,
                    paymentLogs: _paymentLogsByPO[poId],
                    attachmentCount: _attachmentCounts[poId] ?? 0,
                    allocatedCredit: _allocatedCredits[poId] ?? 0.0,
                    allocatedCreditDetails: _allocatedCreditDetails[poId] ?? const [],
                    showSupplierName: false,
                    onReload: _load,
                    onViewPayments: () => AppUI.showLedgerViewPicker(
                      context,
                      ledgerType: 'Vendor Ledger (A/P)',
                      orderId: poId,
                      displayDocNumber: poNum.isNotEmpty ? poNum : null,
                      onReturn: _load,
                    ),
                  );
                }),
              ] else ...[
                if (_history.isEmpty) Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('No rental history matches.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color))))
                else ..._history.map(_buildCard),
              ],
            ],
          ),
        ))),
      ]),
    );
  }
}

// Helpers used by PartyProfileScreen
class _InfoRow extends StatelessWidget {
  final IconData icon; final String text;
  const _InfoRow({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
    ]),
  );
}

// =============================
// VII. TRANSACTION MODULE
// =============================



// ========New Customer Order Screen (A/R)========

class NewCustomerOrderScreen extends StatefulWidget {
  final String orderMode;
  final int? initialCustomerId;
  const NewCustomerOrderScreen({super.key, this.orderMode = 'rental', this.initialCustomerId});
  @override State<NewCustomerOrderScreen> createState() => _NewCustomerOrderScreenState();
}

class _NewCustomerOrderScreenState extends State<NewCustomerOrderScreen> {
  List<Map<String, dynamic>> _items = [], _customers = [];
  final List<TransactionLineItem> _lines = [];
  final List<({String name, Uint8List bytes})> _stagedAttachments = [];
  int? _selectedCustomerId; DateTime _selectedDate = DateTime.now(); DateTime? _expectedReturnDate; String _selectedPaymentMethod = 'Cash';
  final _advC = TextEditingController(), _notesC = TextEditingController(), _dateCtrl = TextEditingController(), _custRefC = TextEditingController();
  bool _isFormExpanded = true;
  String _orderPreviewNo = '';
  String _bizTaxType = 'none';
  double _bizDefaultTaxRate = 0.0;
  String _taxMode = 'exclusive';

  bool get _isSale => widget.orderMode == 'sale';

  @override void initState() { super.initState(); _dateCtrl.text = DatabaseHelper.formatDateFromDt(_selectedDate); _addLine(); _load(); }
  @override void dispose() { for (final l in _lines) { l.dispose(); } _advC.dispose(); _notesC.dispose(); _dateCtrl.dispose(); _custRefC.dispose(); super.dispose(); }

  Future<void> _updateOrderPreview(DateTime date) async {
    final nextOrd = await DatabaseHelper.peekNextSequence('ORD', date);
    if (mounted) setState(() => _orderPreviewNo = nextOrd);
  }

  void _addLine() => setState(() {
    final l = TransactionLineItem();
    l.taxRateC.text = _bizDefaultTaxRate == _bizDefaultTaxRate.roundToDouble() ? _bizDefaultTaxRate.toStringAsFixed(0) : _bizDefaultTaxRate.toStringAsFixed(2);
    _lines.add(l);
  });
  void _removeLine(int index) { if (_lines.length > 1) { setState(() { _lines[index].dispose(); _lines.removeAt(index); }); } }

  ({
    bool hasPeriod,
    String periodLabel,
    bool hasDaily,
    bool hasMonthly,
    double subtotal,
    double taxAmount,
    double grandTotal,
    double dailySub,
    double dailyTax,
    double dailyGrand,
    double monthlySub,
    double monthlyTax,
    double monthlyGrand,
  }) _calculateOrderTotals() {
    double sub = 0.0, tax = 0.0, grand = 0.0;
    double dailySub = 0.0, dailyTax = 0.0, dailyGrand = 0.0;
    double monthlySub = 0.0, monthlyTax = 0.0, monthlyGrand = 0.0;
    bool hasDaily = false, hasMonthly = false;
    int periodDays = 1;
    String monthPeriodLabel = '';

    final bool hasPeriod = !_isSale && _expectedReturnDate != null;
    final String checkoutIso = DatabaseHelper.isoDate(_selectedDate);
    final String? returnIso = _expectedReturnDate != null ? DatabaseHelper.isoDate(_expectedReturnDate!) : null;
    if (hasPeriod) {
      final d = RentalUtils.calculateBillingDuration(checkoutIso, returnIso, 1, 'day');
      periodDays = d.totalDays;
    }

    for (final l in _lines) {
      if (l.itemId == null) continue;
      final qty = int.tryParse(l.qtyC.text) ?? 0;
      final rate = double.tryParse(l.priceC.text) ?? 0.0;
      if (qty <= 0) continue;
      final isMonth = !_isSale && l.billingUnit == 'month';
      if (isMonth) {
        hasMonthly = true;
      } else {
        hasDaily = true;
      }

      double lineRaw;
      if (_isSale) {
        lineRaw = ((rate * qty) * 100).roundToDouble() / 100.0;
      } else if (hasPeriod) {
        final dur = RentalUtils.calculateBillingDuration(checkoutIso, returnIso, 1, l.billingUnit);
        periodDays = dur.totalDays;
        if (isMonth) monthPeriodLabel = dur.unitLabel;
        lineRaw = ((rate * qty * dur.units) * 100).roundToDouble() / 100.0;
      } else {
        lineRaw = ((rate * qty) * 100).roundToDouble() / 100.0;
      }

      final taxRate = (double.tryParse(l.taxRateC.text.trim()) ?? 0.0).clamp(0.0, 100.0);
      double lineBase = lineRaw;
      double lineTax = 0.0;
      double lineGrand = lineRaw;
      if (taxRate > 0) {
        if (_taxMode == 'inclusive') {
          lineBase = lineRaw / (1 + (taxRate / 100.0));
          lineTax = lineRaw - lineBase;
        } else {
          lineTax = lineRaw * (taxRate / 100.0);
          lineGrand = lineRaw + lineTax;
        }
      }

      sub += lineBase;
      tax += lineTax;
      grand += lineGrand;
      if (isMonth) {
        monthlySub += lineBase;
        monthlyTax += lineTax;
        monthlyGrand += lineGrand;
      } else {
        dailySub += lineBase;
        dailyTax += lineTax;
        dailyGrand += lineGrand;
      }
    }

    final String periodLabel = !hasPeriod
        ? ''
        : (hasMonthly && !hasDaily && monthPeriodLabel.isNotEmpty)
            ? monthPeriodLabel
            : '$periodDays ${periodDays == 1 ? 'day' : 'days'}';

    if (!_isSale && !hasPeriod && hasMonthly && !hasDaily) {
      sub = monthlySub;
      tax = monthlyTax;
      grand = monthlyGrand;
    }

    return (
      hasPeriod: hasPeriod,
      periodLabel: periodLabel,
      hasDaily: hasDaily,
      hasMonthly: hasMonthly,
      subtotal: sub,
      taxAmount: tax,
      grandTotal: grand,
      dailySub: dailySub,
      dailyTax: dailyTax,
      dailyGrand: dailyGrand,
      monthlySub: monthlySub,
      monthlyTax: monthlyTax,
      monthlyGrand: monthlyGrand,
    );
  }

  Future<void> _load() async {
    final items = await DatabaseHelper.getItems(), customers = await DatabaseHelper.getCustomers();
    final biz = await DatabaseHelper.getBusinessInfo();
    if (!mounted) return;
    final tType = (biz['taxType'] as String? ?? 'none').trim().toLowerCase();
    final tRate = tType == 'none' ? 0.0 : ((biz['taxRate'] as num?)?.toDouble() ?? 0.0);
    final tMode = (biz['taxMode'] as String? ?? 'exclusive').trim().toLowerCase() == 'inclusive' ? 'inclusive' : 'exclusive';
    setState(() {
      _items = items;
      _customers = customers;
      if (_selectedCustomerId == null &&
          widget.initialCustomerId != null &&
          customers.any((c) => c['id'] == widget.initialCustomerId)) {
        _selectedCustomerId = widget.initialCustomerId;
      }
      _bizTaxType = tType;
      _bizDefaultTaxRate = tRate;
      _taxMode = tMode;
      for (final l in _lines) {
        if (l.itemId == null) {
          l.taxRateC.text = tRate == tRate.roundToDouble() ? tRate.toStringAsFixed(0) : tRate.toStringAsFixed(2);
        }
      }
    });
    _updateOrderPreview(_selectedDate);
  }

  Future<void> _saveOrder() async {
    if (_selectedCustomerId == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a customer.'))); return; }
    if (!AppUI.validateTransactionInputs(context, lines: _lines, amountText: _advC.text, amountLabel: _isSale ? 'Amount paid' : 'Advance deposit', rateLabel: _isSale ? 'sale price' : 'rental rate')) return;
    final cust = _customers.firstWhere((c) => c['id']==_selectedCustomerId, orElse: () => <String,dynamic>{});

    // Accounting Control: Verify financial standing and blacklist status before committing inventory.
    final isBlacklisted = (cust['isBlacklisted'] as int? ?? 0) == 1;
    final stats = await DatabaseHelper.getCustomerLifetimeStats(cust['id'] as int, cust['name'] as String? ?? '');
    if (!mounted) return;
    final badDebt = (stats['badDebt'] as num?)?.toDouble() ?? 0.0;

    final proceed = await AppUI.confirmHighRiskParty(
      context,
      partyType: 'Customer',
      isBlacklisted: isBlacklisted,
      badDebt: badDebt,
    );
    if (!mounted || !proceed) return;

    final advDeposit = double.tryParse(_advC.text.trim()) ?? 0.0;

    final sel = <Map<String,dynamic>>[]; bool isFirst = true;
    for (final l in _lines) {
      if (l.itemId == null) continue;
      final qty = int.tryParse(l.qtyC.text.trim()) ?? 0; if (qty <= 0) continue;
      final rate = double.tryParse(l.priceC.text.trim()) ?? 0.0;
      final lineTaxRate = (double.tryParse(l.taxRateC.text.trim()) ?? 0.0).clamp(0.0, 100.0);
      final effectiveTaxType = lineTaxRate > 0 ? (_bizTaxType == 'none' ? 'gst' : _bizTaxType) : 'none';
      sel.add({
        'itemId': l.itemId,
        'customerId': cust['id'],
        'qty': qty,
        'rate': rate,
        'contractor': cust['name']?.toString().isNotEmpty==true ? cust['name'] : 'Walk-in',
        'phone': cust['phone'] ?? '',
        'phone2': cust['phone2'] ?? '',
        'address': cust['address'] ?? '',
        'checkoutDate': DatabaseHelper.isoDate(_selectedDate),
        'expectedReturnDate': _expectedReturnDate != null ? DatabaseHelper.isoDate(_expectedReturnDate!) : '',
        'advanceDeposit': isFirst ? advDeposit : 0.0,
        'notes': _notesC.text.trim(),
        'paymentMethod': isFirst ? _selectedPaymentMethod : '',
        'taxRate': lineTaxRate,
        'taxType': effectiveTaxType,
        'taxMode': _taxMode,
        'taxCode': l.taxCode,
        'billingUnit': _isSale ? 'day' : l.billingUnit,
      });
      isFirst = false;
    }
    if (sel.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item.'))); return; }
    try {
      // Phase 2 CRM Core Ops: Ensure auto-number generation triggers retroactively when a legacy customer makes a new order
      String cNum = cust['customerNumber'] as String? ?? '';
      if (cNum.isEmpty && cust['id'] != null) {
        final s = appSettingsNotifier;
        cNum = '${s.customerPrefix}${s.customerSequence.toString().padLeft(4, '0')}';
        s.setCustomerSequence(s.customerSequence + 1);
        await DatabaseHelper.updateCustomer(cust['id'], cust['name'], cust['phone'] ?? '', cust['phone2'] ?? '', cust['email'] ?? '', cust['address'] ?? '', notes: cust['notes'] ?? '', joinedDate: cust['joinedDate'] ?? '', isBlacklisted: cust['isBlacklisted'] ?? 0, partyType: cust['partyType'] ?? 'Customer', taxRegNo: cust['taxRegNo'] ?? '', customerNumber: cNum);
      }

      final modeStr = _isSale ? 'sale' : 'rental';
      final oid = await DatabaseHelper.createOrder(cust['id'], sel.first['contractor'], DatabaseHelper.isoDate(_selectedDate), taxModeOverride: _taxMode, customerRefNo: _custRefC.text.trim(), orderType: modeStr);
      await DatabaseHelper.createOrderRentals(oid, sel, orderType: modeStr);
      int attSaved = 0;
      for (final f in _stagedAttachments) {
        try {
          await DatabaseHelper.saveVerifiedAttachment(
            entityType: 'order',
            entityId: oid,
            originalName: f.name,
            bytes: f.bytes,
          );
          attSaved++;
        } catch (e) {
          debugPrint('Failed to save staged order attachment ${f.name}: $e');
        }
      }
      if (!mounted) return;
      final attSuffix = attSaved > 0 ? ' ($attSaved attachment${attSaved == 1 ? '' : 's'})' : '';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_isSale ? 'Sales order saved! Mark Delivered once handed over.' : 'Order saved'}$attSuffix!')));
      Navigator.pop(context);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'))); }
  }

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final totals = _calculateOrderTotals();
    final String taxModeShort = _taxMode == 'inclusive' ? 'Incl.' : 'Excl.';
    final bool isMixedOpenEnded = !_isSale && !totals.hasPeriod && totals.hasDaily && totals.hasMonthly;
    final String subtotalLabel = _isSale
        ? (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderItemsSubtotal)
        : (totals.hasPeriod
            ? (_taxMode == 'inclusive' ? l10n.orderEstBase(totals.periodLabel) : l10n.orderEstSubtotal(totals.periodLabel))
            : (totals.hasMonthly && !totals.hasDaily
                ? (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderMonthlySubtotal)
                : (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderDailySubtotal)));
    final String totalLabel = _isSale
        ? l10n.orderGrandTotal
        : (totals.hasPeriod
            ? l10n.orderEstOrderTotal
            : (isMixedOpenEnded
                ? l10n.orderOpenEndedEstimate
                : (totals.hasMonthly && !totals.hasDaily ? l10n.orderEstMonthlyRate : l10n.orderEstDailyRate)));
    final String totalText = _isSale
        ? formatMoney(totals.grandTotal)
        : (totals.hasPeriod
            ? formatMoney(totals.grandTotal)
            : (isMixedOpenEnded
                ? 'Set Return Date'
                : (totals.hasMonthly && !totals.hasDaily ? '${formatMoney(totals.monthlyGrand)}/mo' : '${formatMoney(totals.dailyGrand)}/d')));

    return Scaffold(
      appBar: AppBar(title: Text(_isSale ? l10n.orderTitleCreateSales : l10n.orderTitleCreateRental)),
      body: AppUI.buildOrderEditorBody(
        context: context,
        detailsTitle: l10n.orderSectionCustomerDetails,
        isFormExpanded: _isFormExpanded,
        onToggleFormExpanded: () => setState(() => _isFormExpanded = !_isFormExpanded),
        detailChildren: [
          AppUI.buildPartyDateRow(
            context: context, partyLabel: l10n.orderLabelCustomer, partyIcon: Icons.person, selectedPartyId: _selectedCustomerId,
            partyList: _customers, filter: (c, q) => (c['name']?.toString().toLowerCase() ?? '').contains(q.toLowerCase()) || (c['phone']?.toString() ?? '').contains(q),
            itemBuilder: (c) => ListTile(leading: const CircleAvatar(child: Icon(Icons.person, size: 20)), title: Text(c['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(c['phone']?.toString().isNotEmpty == true ? c['phone'] : 'No phone'), trailing: const Icon(Icons.chevron_right, size: 16)),
            onPartySelected: (id) => setState(() => _selectedCustomerId = id),
            selectedDate: _selectedDate, dateCtrl: _dateCtrl, dateLabel: _isSale ? l10n.orderLabelOrderDate : l10n.orderLabelCheckoutDate, onDateSelected: (d) { setState(() => _selectedDate = d); _updateOrderPreview(d); },
          ),
          SizedBox(height: s.gapSm),
          Row(children: [ Expanded(child: TextFormField(controller: _advC, decoration: AppUI.inputDecoration(_isSale ? l10n.orderLabelAdvancePaid(curr) : l10n.orderLabelAdvance(curr), i: Icons.payments), keyboardType: const TextInputType.numberWithOptions(decimal: true))), const SizedBox(width: 8), Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedPaymentMethod, isExpanded: true, decoration: AppUI.inputDecoration(l10n.orderLabelMethod, i: Icons.payment), items: availablePaymentMethods(_selectedPaymentMethod).map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(), onChanged: (v) { if (v != null) setState(() => _selectedPaymentMethod = v); })) ]),
          SizedBox(height: s.gapSm),
          AppUI.buildDocAndRefRow(
            context,
            docLabel: l10n.orderLabelOrderNoAuto,
            docPreview: _orderPreviewNo,
            refLabel: l10n.orderLabelCustPoRef,
            refController: _custRefC,
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildExpectedDateAndTaxModeRow(
            context: context,
            dateLabel: _isSale ? l10n.orderLabelDeliveryDateOpt : l10n.orderLabelReturnDateOpt,
            expectedDate: _expectedReturnDate,
            baseDate: _selectedDate,
            onExpectedDateChanged: (d) => setState(() => _expectedReturnDate = d),
            taxMode: _taxMode,
            onTaxModeChanged: (v) => setState(() => _taxMode = v),
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildNotesField(controller: _notesC, label: l10n.orderLabelNotes, padding: EdgeInsets.zero),
          SizedBox(height: s.gapSm),
          AppUI.buildStagedAttachmentsRow(
            context,
            attachments: _stagedAttachments,
            emptyLabel: l10n.orderLabelAttachDocPhoto,
            onAdd: () async {
              final added = await AppUI.pickStagedAttachments();
              if (mounted && added.isNotEmpty) setState(() => _stagedAttachments.addAll(added));
            },
            onRemove: (i) => setState(() => _stagedAttachments.removeAt(i)),
          ),
        ],
        itemsSectionTitle: _isSale ? l10n.orderSectionSelectItemsSell : l10n.orderSectionSelectEquipment,
        lineItemsList: AppUI.buildLineItemsList(
          context: context, lines: _lines, inventoryItems: _items, priceLabel: _isSale ? l10n.orderLabelPrice(curr) : l10n.orderLabelRate(curr),
          onAddLine: _addLine, onRemoveLine: _removeLine, onStateChanged: () => setState(() {
            if (_isFormExpanded) _isFormExpanded = false;
          }),
          showBillingUnit: !_isSale,
          showTaxRate: true,
          defaultTaxRate: _bizDefaultTaxRate,
          itemPriceMode: _isSale ? 'sale' : 'rental',
          shrinkWrap: true,
        ),
        totalsCard: AppUI.buildOrderTotalsCard(
          context,
          subtotalLabel: subtotalLabel,
          subtotal: totals.subtotal,
          taxLabel: 'Tax ($taxModeShort):',
          taxAmount: totals.taxAmount,
          totalLabel: totalLabel,
          totalText: totalText,
          breakdownRows: isMixedOpenEnded
              ? [
                  (label: 'Daily (${formatMoney(totals.dailySub)} + ${formatMoney(totals.dailyTax)} tax):', amountText: '${formatMoney(totals.dailyGrand)}/d'),
                  (label: 'Monthly (${formatMoney(totals.monthlySub)} + ${formatMoney(totals.monthlyTax)} tax):', amountText: '${formatMoney(totals.monthlyGrand)}/mo'),
                ]
              : null,
        ),
        saveLabel: _isSale ? l10n.orderSaveSales : l10n.orderSaveRental,
        onSave: _saveOrder,
      ),
    );
  }
}

// ========Vendor Orders List Screen (A/P)========

class VendorOrdersScreen extends StatefulWidget {
  final bool isTab;
  final bool? isReceivedFilter;
  final int? initialPoId;
  final String? initialDisplayDocNumber;
  const VendorOrdersScreen({
    super.key,
    this.isTab = false,
    this.isReceivedFilter,
    this.initialPoId,
    this.initialDisplayDocNumber,
  });

  @override
  State<VendorOrdersScreen> createState() => _VendorOrdersScreenState();
}

class _VendorOrdersScreenState extends State<VendorOrdersScreen> {
  List<Map<String, dynamic>> _pos = [];
  Map<int, List<Map<String, dynamic>>> _paymentLogsByPO = {};
  Map<int, int> _attachmentCounts = {};
  Map<int, double> _allocatedCredits = {};
  Map<int, List<({String noteNumber, double amount})>> _allocatedCreditDetails = {};
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;
  late String _filterMode;

  List<String> _getFilterOptions(AppLocalizations l10n) {
    if (widget.isReceivedFilter == false) {
      return [l10n.poFilterAllPos, l10n.poFilterPurchaseOrders, l10n.poFilterVendorRentals, l10n.poFilterAwaitingReceipt, l10n.poFilterCancelled];
    }
    if (widget.isReceivedFilter == true) {
      return [l10n.poFilterAllBills, l10n.poFilterPurchaseBills, l10n.poFilterRentalBills, l10n.poFilterSettledPaid, l10n.poFilterUnsettledDue, l10n.poFilterCancelled];
    }
    return [l10n.poFilterAllPos, l10n.poFilterPurchaseOrders, l10n.poFilterVendorRentals, l10n.poFilterUnsettledDue, l10n.poFilterSettledPaid, l10n.poFilterCancelled];
  }

  bool get _isScoped =>
      widget.initialPoId != null ||
      widget.initialDisplayDocNumber != null;

  @override
  void initState() {
    super.initState();
    _filterMode = 'All POs';
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final data = await DatabaseHelper.getPurchaseOrders(isReceived: widget.isReceivedFilter);
      final logs = await DatabaseHelper.getVendorPaymentHistory();
      final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
      final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('purchase_order');
      final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));

      Map<int, List<Map<String, dynamic>>> logMap = {};
      for (var l in logs) {
        final pId = l['poId'] as int;
        logMap.putIfAbsent(pId, () => []).add(l);
      }
      for (var key in logMap.keys) {
        logMap[key]!.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
      }

      List<Map<String, dynamic>> filtered = List.from(data);

      if (_isScoped) {
        if (widget.initialPoId != null) {
          filtered = filtered.where((p) => p['id'] == widget.initialPoId).toList();
        } else if (widget.initialDisplayDocNumber != null) {
          filtered = filtered.where((p) => p['poNumber'] == widget.initialDisplayDocNumber).toList();
        }
      } else {
        final q = _searchCtrl.text.trim().toLowerCase();
        if (q.isNotEmpty) {
          filtered = filtered.where((p) {
            final poId = p['id'] as int?;
            final dnMatch = poId != null && (allocDetails[poId] ?? const []).any((d) => d.noteNumber.toLowerCase().contains(q));
            return dnMatch ||
                (p['supplierName']?.toString().toLowerCase() ?? '').contains(q) ||
                (p['poNumber']?.toString().toLowerCase() ?? '').contains(q) ||
                (p['billNumber']?.toString().toLowerCase() ?? '').contains(q);
          }).toList();
        }

        final fNorm = _filterMode.toLowerCase();
        if (fNorm.contains('purchase') || fNorm.contains('kauf')) {
          filtered = filtered.where((p) => (p['orderType'] as String? ?? 'purchase').toLowerCase() != 'rental').toList();
        } else if (fNorm.contains('rental') || fNorm.contains('fremd') || fNorm.contains('subalquiler') || fNorm.contains('locaç') || fNorm.contains('sewa')) {
          filtered = filtered.where((p) => (p['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental').toList();
        } else if (fNorm.contains('awaiting') || fNorm.contains('warten') || fNorm.contains('esperando') || fNorm.contains('attente') || fNorm.contains('menunggu')) {
          filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 0 && (p['isReceived'] as int? ?? 1) == 0).toList();
        } else if (fNorm.contains('unsettled') || fNorm.contains('unpaid') || fNorm.contains('due') || fNorm.contains('offen') || fNorm.contains('pendient') || fNorm.contains('belum')) {
          filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() > 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
        } else if (fNorm.contains('settled') || fNorm.contains('paid') || fNorm.contains('bezahlt') || fNorm.contains('pagad') || fNorm.contains('réglé') || fNorm.contains('lunas')) {
          filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() <= 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
        } else if (fNorm.contains('cancelled') || fNorm.contains('storn') || fNorm.contains('cancelad') || fNorm.contains('annul') || fNorm.contains('dibatalkan')) {
          filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 1).toList();
        }
      }

      _applyPOSort(filtered, _sortMode);

      if (!mounted) return;
      setState(() {
        _pos = filtered;
        _paymentLogsByPO = logMap;
        _attachmentCounts = attCounts;
        _allocatedCredits = allocs;
        _allocatedCreditDetails = allocDetails;
        _isLoading = false;
      });
    } catch (e, st) {
      debugPrint('Error loading POs: $e\n$st');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _loadData);
  }
  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final scopedLabel = widget.initialDisplayDocNumber?.trim().isNotEmpty == true
        ? widget.initialDisplayDocNumber!.trim()
        : 'PO #${widget.initialPoId}';
    final emptyMsg = _isScoped
        ? l10n.poEmptyScoped
        : (widget.isReceivedFilter == false
            ? l10n.poEmptyActive
            : l10n.poEmptyBills);

    return Scaffold(
      appBar: widget.isTab ? null : AppBar(title: Text(_isScoped ? scopedLabel : l10n.posAndBillsTitle)),
      body: Column(
        children: [
          if (_isScoped) AppUI.scopedBanner(context, 'Showing PO for $scopedLabel'),
          if (!_isScoped)
            _SearchBar(
              controller: _searchCtrl,
              hint: widget.isReceivedFilter == false ? AppLocalizations.of(context).searchActivePos : AppLocalizations.of(context).searchVendorBills,
              onClear: () { _searchCtrl.clear(); _loadData(); },
              onChanged: _onSearch,
              filterValue: _filterMode,
              filterOptions: _getFilterOptions(l10n),
              onFilterChanged: (v) { setState(() => _filterMode = v); _loadData(); },
              sortValue: _sortMode,
              sortOptions: kSortOptions,
              onSortChanged: (v) { setState(() => _sortMode = v); _loadData(); },
            ),
          SizedBox(height: s.gapSm),
          Expanded(
            child: _isLoading
                ? AppUI.skeletonListView(context)
                : _pos.isEmpty
                ? Center(child: Text(emptyMsg, textAlign: TextAlign.center))
                : RefreshIndicator(
              onRefresh: _loadData,
              child: Scrollbar(
                child: ListView.builder(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, (_isScoped ? 20 : 76) + bottomInset),
                  itemCount: _pos.length,
                  itemBuilder: (context, index) {
                    final po = _pos[index];
                    final poId = po['id'] as int;
                    final poNum = po['poNumber'] as String? ?? '';
                    return UniversalVendorOrderCard(
                      po: po,
                      paymentLogs: _paymentLogsByPO[poId],
                      attachmentCount: _attachmentCounts[poId] ?? 0,
                      allocatedCredit: _allocatedCredits[poId] ?? 0.0,
                      allocatedCreditDetails: _allocatedCreditDetails[poId] ?? const [],
                      onReload: _loadData,
                      onViewPayments: () => AppUI.showLedgerViewPicker(
                        context,
                        ledgerType: 'Vendor Ledger (A/P)',
                        orderId: poId,
                        displayDocNumber: poNum.isNotEmpty ? poNum : null,
                        onReturn: _loadData,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _isScoped ? null : FloatingActionButton(
        onPressed: () => AppUI.showOrderModePicker(context, isVendor: true, onDone: _loadData),
        tooltip: 'New Supplier Order',
        child: const Icon(Icons.add_shopping_cart),
      ),
    );
  }
}

// ========New Vendor Order Screen (A/P)========

class NewVendorOrderScreen extends StatefulWidget {
  final String orderMode;
  final int? initialSupplierId;
  const NewVendorOrderScreen({super.key, this.orderMode = 'purchase', this.initialSupplierId});

  @override
  State<NewVendorOrderScreen> createState() => _NewVendorOrderScreenState();
}

class _NewVendorOrderScreenState extends State<NewVendorOrderScreen> {
  List<Map<String, dynamic>> _suppliers = [];
  List<Map<String, dynamic>> _inventoryItems = [];

  int? _selectedSupplierId;
  DateTime _orderDate = DateTime.now();
  DateTime? _expectedDeliveryDate;
  String _selectedPaymentMethod = 'Cash';
  bool _isFormExpanded = true;
  String _poPreviewNo = '';
  String _bizTaxType = 'none';
  double _bizDefaultTaxRate = 0.0;
  String _taxMode = 'exclusive';

  final _dateCtrl = TextEditingController();
  final _billNumC = TextEditingController();
  final _notesC = TextEditingController();
  final _amountPaidC = TextEditingController(text: '0');

  final List<TransactionLineItem> _lines = [];
  final List<({String name, Uint8List bytes})> _stagedAttachments = [];

  bool get _isRental => widget.orderMode == 'rental';

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = DatabaseHelper.formatDateFromDt(_orderDate);
    _addLine();
    _loadData();
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _billNumC.dispose();
    _notesC.dispose();
    _amountPaidC.dispose();
    for (var l in _lines) { l.dispose(); }
    super.dispose();
  }

  Future<void> _updatePoNumber(DateTime date) async {
    final nextPo = await DatabaseHelper.peekNextSequence('PO', date);
    if (mounted) setState(() => _poPreviewNo = nextPo);
  }

  Future<void> _loadData() async {
    final suppliers = await DatabaseHelper.getSuppliers();
    final items = await DatabaseHelper.getItems();
    final biz = await DatabaseHelper.getBusinessInfo();
    if (!mounted) return;
    final tType = (biz['taxType'] as String? ?? 'none').trim().toLowerCase();
    final tRate = tType == 'none' ? 0.0 : ((biz['taxRate'] as num?)?.toDouble() ?? 0.0);
    final tMode = (biz['taxMode'] as String? ?? 'exclusive').trim().toLowerCase() == 'inclusive' ? 'inclusive' : 'exclusive';
    setState(() {
      _suppliers = suppliers;
      _inventoryItems = items;
      if (_selectedSupplierId == null &&
          widget.initialSupplierId != null &&
          suppliers.any((s) => s['id'] == widget.initialSupplierId)) {
        _selectedSupplierId = widget.initialSupplierId;
      }
      _bizTaxType = tType;
      _bizDefaultTaxRate = tRate;
      _taxMode = tMode;
      for (final l in _lines) {
        if (l.itemId == null) {
          l.taxRateC.text = tRate == tRate.roundToDouble() ? tRate.toStringAsFixed(0) : tRate.toStringAsFixed(2);
        }
      }
    });
    _updatePoNumber(_orderDate);
  }

  void _addLine() => setState(() {
    final l = TransactionLineItem();
    l.taxRateC.text = _bizDefaultTaxRate == _bizDefaultTaxRate.roundToDouble() ? _bizDefaultTaxRate.toStringAsFixed(0) : _bizDefaultTaxRate.toStringAsFixed(2);
    _lines.add(l);
  });
  void _removeLine(int index) { if (_lines.length > 1) setState(() { _lines[index].dispose(); _lines.removeAt(index); }); }

  ({
    bool hasPeriod,
    String periodLabel,
    bool hasDaily,
    bool hasMonthly,
    double subtotal,
    double taxAmount,
    double grandTotal,
    double dailySub,
    double dailyTax,
    double dailyGrand,
    double monthlySub,
    double monthlyTax,
    double monthlyGrand,
  }) _calculatePOTotals() {
    double sub = 0.0, tax = 0.0, grand = 0.0;
    double dailySub = 0.0, dailyTax = 0.0, dailyGrand = 0.0;
    double monthlySub = 0.0, monthlyTax = 0.0, monthlyGrand = 0.0;
    bool hasDaily = false, hasMonthly = false;
    int periodDays = 1;
    String monthPeriodLabel = '';

    final bool hasPeriod = _isRental && _expectedDeliveryDate != null;
    final String startIso = DatabaseHelper.isoDate(_orderDate);
    final String? retIso = _expectedDeliveryDate != null ? DatabaseHelper.isoDate(_expectedDeliveryDate!) : null;
    if (hasPeriod) {
      final d = RentalUtils.calculateBillingDuration(startIso, retIso, 1, 'day');
      periodDays = d.totalDays;
    }

    for (var l in _lines) {
      if (l.itemId == null) continue;
      final qty = int.tryParse(l.qtyC.text) ?? 0;
      if (qty <= 0) continue;
      final cost = double.tryParse(l.priceC.text) ?? 0.0;
      final isMonth = _isRental && l.billingUnit == 'month';
      if (isMonth) {
        hasMonthly = true;
      } else {
        hasDaily = true;
      }

      double lineRaw;
      if (_isRental && hasPeriod) {
        final dur = RentalUtils.calculateBillingDuration(startIso, retIso, 1, l.billingUnit);
        periodDays = dur.totalDays;
        if (isMonth) monthPeriodLabel = dur.unitLabel;
        lineRaw = ((cost * qty * dur.units) * 100).roundToDouble() / 100.0;
      } else {
        lineRaw = ((qty * cost) * 100).roundToDouble() / 100.0;
      }

      final rate = (double.tryParse(l.taxRateC.text.trim()) ?? 0.0).clamp(0.0, 100.0);
      double lineBase = lineRaw;
      double lineTax = 0.0;
      double lineGrand = lineRaw;
      if (rate > 0) {
        if (_taxMode == 'inclusive') {
          lineBase = lineRaw / (1 + (rate / 100.0));
          lineTax = lineRaw - lineBase;
        } else {
          lineTax = lineRaw * (rate / 100.0);
          lineGrand = lineRaw + lineTax;
        }
      }

      sub += lineBase;
      tax += lineTax;
      grand += lineGrand;
      if (isMonth) {
        monthlySub += lineBase;
        monthlyTax += lineTax;
        monthlyGrand += lineGrand;
      } else {
        dailySub += lineBase;
        dailyTax += lineTax;
        dailyGrand += lineGrand;
      }
    }

    final String periodLabel = !hasPeriod
        ? ''
        : (hasMonthly && !hasDaily && monthPeriodLabel.isNotEmpty)
            ? monthPeriodLabel
            : '$periodDays ${periodDays == 1 ? 'day' : 'days'}';

    if (_isRental && !hasPeriod && hasMonthly && !hasDaily) {
      sub = monthlySub;
      tax = monthlyTax;
      grand = monthlyGrand;
    }

    return (
      hasPeriod: hasPeriod,
      periodLabel: periodLabel,
      hasDaily: hasDaily,
      hasMonthly: hasMonthly,
      subtotal: sub,
      taxAmount: tax,
      grandTotal: grand,
      dailySub: dailySub,
      dailyTax: dailyTax,
      dailyGrand: dailyGrand,
      monthlySub: monthlySub,
      monthlyTax: monthlyTax,
      monthlyGrand: monthlyGrand,
    );
  }

  Future<void> _savePO() async {
    if (_selectedSupplierId == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a supplier.'))); return; }
    if (!AppUI.validateTransactionInputs(context, lines: _lines, amountText: _amountPaidC.text, amountLabel: 'Amount paid', rateLabel: _isRental ? 'hire rate' : 'unit cost')) return;

    final supplier = _suppliers.firstWhere((s) => s['id'] == _selectedSupplierId, orElse: () => <String, dynamic>{});
    final isBlacklisted = (supplier['isBlacklisted'] as int? ?? 0) == 1;
    final proceed = await AppUI.confirmHighRiskParty(
      context,
      partyType: 'Vendor',
      isBlacklisted: isBlacklisted,
    );
    if (!mounted || !proceed) return;

    // Phase 2 CRM Core Ops: Ensure auto-number generation triggers retroactively when a legacy supplier gets a new PO
    String vNum = supplier['customerNumber'] as String? ?? '';
    if (vNum.isEmpty && supplier.isNotEmpty) {
      final s = appSettingsNotifier;
      vNum = '${s.supplierPrefix}${s.supplierSequence.toString().padLeft(4, '0')}';
      s.setSupplierSequence(s.supplierSequence + 1);
      // We re-use updateCustomer since suppliers live in the customers table with partyType='Supplier'
      await DatabaseHelper.updateCustomer(supplier['id'], supplier['name'], supplier['phone'] ?? '', supplier['phone2'] ?? '', supplier['email'] ?? '', supplier['address'] ?? '', notes: supplier['notes'] ?? '', joinedDate: supplier['joinedDate'] ?? '', isBlacklisted: supplier['isBlacklisted'] ?? 0, partyType: 'Supplier', taxRegNo: supplier['taxRegNo'] ?? '', customerNumber: vNum);
    }

    final totals = _calculatePOTotals();
    final amountPaid = double.tryParse(_amountPaidC.text.trim()) ?? 0.0;

    List<Map<String, dynamic>> processedItems = [];
    for (var l in _lines) {
      if (l.itemId == null) continue;
      final qty = int.tryParse(l.qtyC.text.trim()) ?? 0;
      final cost = double.tryParse(l.priceC.text.trim()) ?? 0.0;
      if (qty <= 0) continue;
      final lineRaw = qty * cost;
      final rate = (double.tryParse(l.taxRateC.text.trim()) ?? 0.0).clamp(0.0, 100.0);
      final double lineTax = rate <= 0
          ? 0.0
          : (_taxMode == 'inclusive'
              ? lineRaw - (lineRaw / (1 + (rate / 100.0)))
              : lineRaw * (rate / 100.0));

      processedItems.add({
        'itemId': l.itemId,
        'qty': qty,
        'unitCost': cost,
        'lineTotal': lineRaw,
        'taxRate': rate,
        'taxAmount': lineTax,
        'taxCode': l.taxCode,
        'billingUnit': _isRental ? l.billingUnit : 'day',
      });
    }

    if (processedItems.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one valid item line.')));
      return;
    }

    final poData = {
      'supplierId': _selectedSupplierId,
      'poNumber': '',
      'billNumber': _billNumC.text.trim(),
      'orderDate': DatabaseHelper.isoDate(_orderDate),
      'expectedDeliveryDate': _expectedDeliveryDate != null ? DatabaseHelper.isoDate(_expectedDeliveryDate!) : '',
      'subtotal': totals.subtotal,
      'taxAmount': totals.taxAmount,
      'grandTotal': totals.grandTotal,
      'amountPaid': amountPaid,
      'paymentMethod': _selectedPaymentMethod,
      'notes': _notesC.text.trim(),
      'taxType': totals.taxAmount > 0 ? (_bizTaxType == 'none' ? 'gst' : _bizTaxType) : 'none',
      'taxMode': _taxMode,
      'orderType': _isRental ? 'rental' : 'purchase',
      'isReceived': false,
    };

    try {
      final poId = await DatabaseHelper.createPurchaseOrder(poData, processedItems);
      int attSaved = 0;
      for (final f in _stagedAttachments) {
        try {
          await DatabaseHelper.saveVerifiedAttachment(
            entityType: 'purchase_order',
            entityId: poId,
            originalName: f.name,
            bytes: f.bytes,
          );
          attSaved++;
        } catch (e) {
          debugPrint('Failed to save staged attachment ${f.name}: $e');
        }
      }
      if (!mounted) return;
      final attSuffix = attSaved > 0 ? ' ($attSaved attachment${attSaved == 1 ? '' : 's'})' : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isRental
            ? 'Active Supplier Rental saved$attSuffix. Track return under POs & Bills.'
            : 'Active Purchase Order saved$attSuffix. Pending delivery.')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save order: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final totals = _calculatePOTotals();
    final String taxModeShort = _taxMode == 'inclusive' ? 'Incl.' : 'Excl.';
    final bool isMixedOpenEnded = _isRental && !totals.hasPeriod && totals.hasDaily && totals.hasMonthly;
    final String subtotalLabel = !_isRental
        ? (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderItemsSubtotal)
        : (totals.hasPeriod
            ? (_taxMode == 'inclusive' ? l10n.orderEstBase(totals.periodLabel) : l10n.orderEstSubtotal(totals.periodLabel))
            : (totals.hasMonthly && !totals.hasDaily
                ? (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderMonthlySubtotal)
                : (_taxMode == 'inclusive' ? l10n.orderTaxableBase : l10n.orderDailySubtotal)));
    final String totalLabel = !_isRental
        ? l10n.orderGrandTotal
        : (totals.hasPeriod
            ? l10n.orderEstOrderTotal
            : (isMixedOpenEnded
                ? l10n.orderOpenEndedEstimate
                : (totals.hasMonthly && !totals.hasDaily ? l10n.orderEstMonthlyRate : l10n.orderEstDailyRate)));
    final String totalText = !_isRental
        ? formatMoney(totals.grandTotal)
        : (totals.hasPeriod
            ? formatMoney(totals.grandTotal)
            : (isMixedOpenEnded
                ? 'Set Return Date'
                : (totals.hasMonthly && !totals.hasDaily ? '${formatMoney(totals.monthlyGrand)}/mo' : '${formatMoney(totals.dailyGrand)}/d')));

    return Scaffold(
      appBar: AppBar(title: Text(_isRental ? l10n.orderTitleCreateHireIn : l10n.orderTitleCreatePurchase)),
      body: AppUI.buildOrderEditorBody(
        context: context,
        detailsTitle: l10n.orderSectionSupplierDetails,
        isFormExpanded: _isFormExpanded,
        onToggleFormExpanded: () => setState(() => _isFormExpanded = !_isFormExpanded),
        detailChildren: [
          AppUI.buildPartyDateRow(
              context: context, partyLabel: l10n.orderLabelSupplier, partyIcon: Icons.domain, selectedPartyId: _selectedSupplierId, partyList: _suppliers,
              filter: (s, q) => (s['name']?.toString().toLowerCase() ?? '').contains(q.toLowerCase()),
              itemBuilder: (s) => ListTile(leading: const CircleAvatar(child: Icon(Icons.domain, size: 20)), title: Text(s['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.chevron_right, size: 16)),
              onPartySelected: (id) => setState(() => _selectedSupplierId = id),
              selectedDate: _orderDate, dateCtrl: _dateCtrl, dateLabel: _isRental ? l10n.orderLabelCheckoutDate : l10n.orderLabelOrderDate, onDateSelected: (d) { setState(() { _orderDate = d; }); _updatePoNumber(d); }
          ),
          SizedBox(height: s.gapSm),
          Row(children: [ Expanded(child: TextFormField(controller: _amountPaidC, decoration: AppUI.inputDecoration(l10n.orderLabelAdvance(curr), i: Icons.payments), keyboardType: const TextInputType.numberWithOptions(decimal: true))), const SizedBox(width: 8), Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedPaymentMethod, isExpanded: true, decoration: AppUI.inputDecoration(l10n.orderLabelMethod, i: Icons.payment), items: availablePaymentMethods(_selectedPaymentMethod).map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(), onChanged: (v) { if (v != null) setState(() => _selectedPaymentMethod = v); })) ]),
          SizedBox(height: s.gapSm),
          AppUI.buildDocAndRefRow(
            context,
            docLabel: _isRental ? l10n.orderLabelPoNoAuto : l10n.orderLabelPoNoAuto,
            docPreview: _poPreviewNo,
            refLabel: l10n.orderLabelSupplierPoRef,
            refController: _billNumC,
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildExpectedDateAndTaxModeRow(
            context: context,
            dateLabel: _isRental ? l10n.orderLabelReturnDateOpt : l10n.orderLabelExpectedDeliveryOpt,
            expectedDate: _expectedDeliveryDate,
            baseDate: _orderDate,
            onExpectedDateChanged: (d) => setState(() => _expectedDeliveryDate = d),
            taxMode: _taxMode,
            onTaxModeChanged: (v) => setState(() => _taxMode = v),
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildNotesField(controller: _notesC, label: l10n.orderLabelNotes, padding: EdgeInsets.zero),
          SizedBox(height: s.gapSm),
          AppUI.buildStagedAttachmentsRow(
            context,
            attachments: _stagedAttachments,
            emptyLabel: l10n.orderLabelAttachDocPhoto,
            onAdd: () async {
              final added = await AppUI.pickStagedAttachments();
              if (mounted && added.isNotEmpty) setState(() => _stagedAttachments.addAll(added));
            },
            onRemove: (i) => setState(() => _stagedAttachments.removeAt(i)),
          ),
        ],
        itemsSectionTitle: _isRental ? l10n.orderSectionSelectEquipment : l10n.orderSectionSelectMaterials,
        lineItemsList: AppUI.buildLineItemsList(
          context: context, lines: _lines, inventoryItems: _inventoryItems, priceLabel: _isRental ? l10n.orderLabelRate(curr) : l10n.orderLabelUnitCost(curr),
          onAddLine: _addLine, onRemoveLine: _removeLine, onStateChanged: () => setState(() {
            if (_isFormExpanded) _isFormExpanded = false;
          }),
          showBillingUnit: _isRental,
          showTaxRate: true,
          defaultTaxRate: _bizDefaultTaxRate,
          itemPriceMode: _isRental ? 'vendor_rental' : 'purchase',
          shrinkWrap: true,
        ),
        totalsCard: AppUI.buildOrderTotalsCard(
          context,
          subtotalLabel: subtotalLabel,
          subtotal: totals.subtotal,
          taxLabel: 'Input Tax ($taxModeShort):',
          taxAmount: totals.taxAmount,
          totalLabel: totalLabel,
          totalText: totalText,
          breakdownRows: isMixedOpenEnded
              ? [
                  (label: 'Daily (${formatMoney(totals.dailySub)} + ${formatMoney(totals.dailyTax)} tax):', amountText: '${formatMoney(totals.dailyGrand)}/d'),
                  (label: 'Monthly (${formatMoney(totals.monthlySub)} + ${formatMoney(totals.monthlyTax)} tax):', amountText: '${formatMoney(totals.monthlyGrand)}/mo'),
                ]
              : null,
        ),
        saveLabel: _isRental ? l10n.orderSaveHireIn : l10n.orderSavePurchase,
        onSave: _savePO,
      ),
    );
  }
}

// =============================
// VIII. FINANCIAL SYSTEM
// =============================

// ========Payment Ledger Screen========
class PaymentLedgerScreen extends StatefulWidget {
  final int? initialOrderId, initialFallbackRentalId; final String? initialDisplayDocNumber; final int initialTabIndex;
  final String initialLedgerType;
  const PaymentLedgerScreen({super.key, this.initialOrderId, this.initialFallbackRentalId, this.initialDisplayDocNumber, this.initialTabIndex = 0, this.initialLedgerType = 'Customer Ledger (A/R)'});
  @override State<PaymentLedgerScreen> createState() => _PaymentLedgerScreenState();
}

class _PaymentLedgerScreenState extends State<PaymentLedgerScreen> {
  List<RentalGroup> _ledger = []; List<Map<String, dynamic>> _vendorLedger = [];
  Map<int, int> _docAttachmentCounts = {};
  Map<int, double> _allocatedCredits = {};
  Map<int, List<({String noteNumber, double amount})>> _allocatedCreditDetails = {};
  Map<int, double> _pendingClaimsByDoc = {};
  String _filterMode = kLedgerFilterOptions.first; String _ledgerType = 'Customer Ledger (A/R)';
  final _searchCtrl = TextEditingController(), _scrollCtrl = ScrollController(); Timer? _debounce;
  bool _isLoadingMore = false, _hasMore = true; int _offset = 0; final int _limit = 20;
  double _totalDue = 0.0, _totalRefund = 0.0; int _totalCount = 0;
  late final int _initialTabIndex; int? _scopedOrderId, _scopedFallbackRentalId; String? _displayDocNumber;

  @override void initState() { super.initState(); _initialTabIndex = widget.initialTabIndex.clamp(0, 1); _scopedOrderId = widget.initialOrderId; _scopedFallbackRentalId = widget.initialFallbackRentalId; _displayDocNumber = widget.initialDisplayDocNumber; _ledgerType = widget.initialLedgerType; _scrollCtrl.addListener(_onScroll); _load(); }
  @override void dispose() { _searchCtrl.dispose(); _scrollCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  void _onScroll() { if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) _fetchPage(); }

  Future<void> _load() async {
    if (!mounted) return; setState(() { _offset = 0; _hasMore = true; _ledger = []; _vendorLedger = []; });
    try {
      if (_ledgerType == 'Customer Ledger (A/R)') {
        final totals = await DatabaseHelper.getLedgerTotals(filterMode: _filterMode, search: _searchCtrl.text, orderId: _scopedOrderId, fallbackRentalId: _scopedFallbackRentalId);
        final docAtts = await DatabaseHelper.getAttachmentCountsByEntity('order');
        final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('order');
        final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
        final pendingNotes = await DatabaseHelper.getCreditDebitNotes(side: 'AR', status: 'pending');
        final pMap = <int, double>{};
        for (final n in pendingNotes) {
          final id = n['sourceDocId'] as int?;
          if (id != null) pMap[id] = (pMap[id] ?? 0.0) + ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
        }
        if (!mounted) return; setState(() { _docAttachmentCounts = docAtts; _allocatedCredits = allocs; _allocatedCreditDetails = allocDetails; _pendingClaimsByDoc = pMap; _totalDue = totals['totalDue'] ?? 0.0; _totalRefund = totals['totalRefund'] ?? 0.0; _totalCount = (totals['count'] ?? 0).toInt(); });
        await _fetchPage();
      } else {
        final pos = await DatabaseHelper.getPurchaseOrders();
        final docAtts = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
        final allocDetails = await DatabaseHelper.getAllocatedCreditDetailsByTarget('purchase_order');
        final allocs = allocDetails.map((k, v) => MapEntry(k, v.fold(0.0, (s, e) => s + e.amount)));
        final pendingNotes = await DatabaseHelper.getCreditDebitNotes(side: 'AP', status: 'pending');
        final pMap = <int, double>{};
        for (final n in pendingNotes) {
          final id = n['sourceDocId'] as int?;
          if (id != null) pMap[id] = (pMap[id] ?? 0.0) + ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
        }
        List<Map<String, dynamic>> outstanding = [];
        double tDue = 0.0;
        double tRef = 0.0;
        final s = _searchCtrl.text.trim().toLowerCase();
        final isScoped = _displayDocNumber != null || _scopedOrderId != null;
        for (var po in pos) {
          final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
          final isReceived = (po['isReceived'] as int? ?? 1) == 1;
          if (!isScoped && !isReceived && !isCancelled) continue;
          final bal = DatabaseHelper.poBalance(po);

          if (_scopedOrderId != null) {
            if (po['id'] != _scopedOrderId) continue;
          } else if (_displayDocNumber != null && po['poNumber'] != _displayDocNumber) {
            continue;
          }

          // If it's cancelled and fully refunded/unpaid (balance is 0), ignore it.
          // We only care if there is an orphaned advance we need to refund.
          if (isCancelled && bal.abs() <= 0.01) continue;

          // Apply Ledger Filters for A/P
          if (_filterMode == 'Amount Due' && bal <= 0.01) continue;
          if (_filterMode == 'Refund Due' && bal >= -0.01) continue;
          if (_filterMode == 'All' && bal.abs() <= 0.01) continue;

          final poId = po['id'] as int?;
          final dnMatch = s.isNotEmpty && poId != null && (allocDetails[poId] ?? const []).any((d) => d.noteNumber.toLowerCase().contains(s));
          if (s.isNotEmpty &&
              !dnMatch &&
              !(po['supplierName']?.toString().toLowerCase().contains(s) ?? false) &&
              !(po['poNumber']?.toString().toLowerCase().contains(s) ?? false) &&
              !(po['billNumber']?.toString().toLowerCase().contains(s) ?? false)) {
            continue;
          }

          outstanding.add(po);
          if (bal > 0) tDue += bal;
          if (bal < 0) tRef += bal.abs();
        }
        if (!mounted) return;
        setState(() { _vendorLedger = outstanding; _docAttachmentCounts = docAtts; _allocatedCredits = allocs; _allocatedCreditDetails = allocDetails; _pendingClaimsByDoc = pMap; _totalDue = tDue; _totalRefund = tRef; _totalCount = outstanding.length; _hasMore = false; _isLoadingMore = false; });
      }
    } catch (e) { if (mounted) setState(() { _totalDue = 0.0; _totalRefund = 0.0; _totalCount = 0; _hasMore = false; _isLoadingMore = false; }); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'))); }
  }

  Future<void> _fetchPage() async {
    if (_isLoadingMore || !_hasMore) return; setState(() => _isLoadingMore = true);
    try {
      final newGroups = await DatabaseHelper.getPaginatedLedgerGroups(offset: _offset, limit: _limit, filterMode: _filterMode, search: _searchCtrl.text, orderId: _scopedOrderId, fallbackRentalId: _scopedFallbackRentalId);
      if (!mounted) return; setState(() { if (newGroups.length < _limit) _hasMore = false; _ledger.addAll(newGroups); _offset += newGroups.length; _isLoadingMore = false; });
    } catch (e) { if (mounted) setState(() { _isLoadingMore = false; _hasMore = false; }); if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'))); }
  }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  Future<void> _settleGroup(RentalGroup g) async => await TransactionDialogs.settle(context, g, _load);
  Future<void> _settlePO(Map<String, dynamic> po) async => await TransactionDialogs.settlePO(context, po, _load);

  Future<void> _openBulkSettlePicker() async {
    final isVendor = _ledgerType == 'Vendor Ledger (A/P)';
    final side = isVendor ? 'AP' : 'AR';
    final targetType = isVendor ? 'purchase_order' : 'order';
    final allocMap = await DatabaseHelper.getAllocatedCreditByTarget(targetType);
    final allPartyNotes = await DatabaseHelper.getCreditDebitNotes(side: side);
    final openCreditsByParty = <String, double>{};
    final cnCountByParty = <String, int>{};

    for (final n in allPartyNotes) {
      if ((n['status'] as String? ?? '') == 'issued') {
        final avail = (n['availableCredit'] as num?)?.toDouble() ?? 0.0;
        if (avail > 0.01) {
          final pName = ((n['partyName'] as String?) ?? '').trim();
          openCreditsByParty[pName] = (openCreditsByParty[pName] ?? 0.0) + avail;
          cnCountByParty[pName] = (cnCountByParty[pName] ?? 0) + 1;
        }
      }
    }

    final Map<String, List<dynamic>> byParty = {};
    if (isVendor) {
      final pos = await DatabaseHelper.getPurchaseOrders(isReceived: true);
      for (final po in pos) {
        if ((po['isCancelled'] as int? ?? 0) == 1) continue;
        if (DatabaseHelper.poBalance(po) <= 0.01) continue;
        final name = (po['supplierName'] as String? ?? 'Unknown').trim();
        byParty.putIfAbsent(name, () => []).add(po);
      }
    } else {
      final groups = await DatabaseHelper.getFilteredLedgerGroups(filterMode: 'Amount Due', search: '');
      for (final g in groups) {
        if (g.balance <= 0.01) continue;
        final name = g.contractor.trim().isEmpty ? 'Walk-in' : g.contractor.trim();
        byParty.putIfAbsent(name, () => []).add(g);
      }
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (byParty.isEmpty && openCreditsByParty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isVendor ? l10n.bulkNoOpenVendorPayables : l10n.bulkNoOpenCustomerReceivables)));
      return;
    }

    final entries = byParty.entries.map((e) {
      final pName = e.key;
      double invoiceGross = 0.0;
      for (final d in e.value) {
        if (isVendor) {
          final po = d as Map<String, dynamic>;
          final poId = po['id'] as int;
          final applied = allocMap[poId] ?? 0.0;
          invoiceGross += (DatabaseHelper.poBalance(po) - applied).clamp(0.0, double.infinity);
        } else {
          final g = d as RentalGroup;
          final ordId = g.orderId;
          final applied = ordId != null ? (allocMap[ordId] ?? 0.0) : 0.0;
          invoiceGross += (g.balance - applied).clamp(0.0, double.infinity);
        }
      }

      final openCredit = openCreditsByParty[pName] ?? 0.0;
      final cnCount = cnCountByParty[pName] ?? 0;
      final netTotal = (invoiceGross - openCredit).clamp(0.0, double.infinity);
      final totalDocCount = e.value.length + cnCount;

      return {
        'name': pName,
        'docs': e.value,
        'grossTotal': invoiceGross,
        'openCredit': openCredit,
        'total': netTotal,
        'invCount': e.value.length,
        'cnCount': cnCount,
        'docCount': totalDocCount,
      };
    }).where((item) => (item['total'] as double) > 0.01 || (item['grossTotal'] as double) > 0.01).toList()
      ..sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));

    if (entries.length == 1) {
      final only = entries.first;
      await TransactionDialogs.settleBulk(
        context,
        isVendor: isVendor,
        partyName: only['name'] as String,
        openDocs: only['docs'] as List<dynamic>,
        onSuccess: _load,
      );
      return;
    }

    final selected = await AppUI.showSearchablePicker<Map<String, dynamic>>(
      context: context,
      title: isVendor ? l10n.bulkPayTitle : l10n.bulkSettleTitle,
      items: entries,
      filter: (item, q) => (item['name'] as String).toLowerCase().contains(q.toLowerCase()),
      itemBuilder: (item) {
        final total = item['total'] as double;
        final openCredit = item['openCredit'] as double;
        final invCount = item['invCount'] as int;
        final cnCount = item['cnCount'] as int;
        final col = isVendor ? Colors.redAccent : Colors.green;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: col.withValues(alpha: 0.14),
                child: Icon(isVendor ? Icons.domain : Icons.person, color: col, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item['name'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$invCount open ${isVendor ? (invCount == 1 ? "PO" : "POs") : (invCount == 1 ? "invoice" : "invoices")}'
                      '${cnCount > 0 ? " • $cnCount open ${isVendor ? "DN" : "CN"}" : ""}',
                      style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatMoney(total),
                    style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col, fontSize: 13.5),
                  ),
                  if (openCredit > 0.009) ...[
                    const SizedBox(height: 1),
                    Text(
                      '${isVendor ? "DN" : "CN"}: -${formatMoney(openCredit)}',
                      style: kTabularStyle.copyWith(fontSize: 10.5, color: Theme.of(context).textTheme.bodySmall?.color, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );

    if (selected != null && mounted) {
      await TransactionDialogs.settleBulk(
        context,
        isVendor: isVendor,
        partyName: selected['name'] as String,
        openDocs: selected['docs'] as List<dynamic>,
        onSuccess: _load,
      );
    }
  }

  Widget _txtRow(String l, String r, {bool strike = false, bool bld = false, Color? c}) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(fontWeight: bld ? FontWeight.bold : null)), Text(r, style: TextStyle(fontWeight: bld ? FontWeight.bold : null, decoration: strike ? TextDecoration.lineThrough : null, color: c))]);

  @override Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isScoped = _scopedOrderId != null || _scopedFallbackRentalId != null || _displayDocNumber != null;
    final isVendor = _ledgerType == 'Vendor Ledger (A/P)';
    return DefaultTabController(length: 2, initialIndex: _initialTabIndex, child: Scaffold(
      appBar: AppBar(
        centerTitle: isScoped,
        title: Text(
          isScoped ? _ledgerType : (isVendor ? l10n.ledgerVendor : l10n.ledgerCustomer),
          overflow: TextOverflow.ellipsis,
        ),
        actions: isScoped
            ? null
            : [
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Center(
                    child: AppUI.arApToggle(
                      context,
                      isAP: isVendor,
                      compact: true,
                      onChanged: (ap) {
                        final next = ap ? 'Vendor Ledger (A/P)' : 'Customer Ledger (A/R)';
                        if (next != _ledgerType) {
                          setState(() {
                            _ledgerType = next;
                            _searchCtrl.clear();
                            _load();
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
        bottom: AppUI.pillTabBar(context, [Tab(text: l10n.tabOutstanding), Tab(text: l10n.tabLedgerHistory)]),
      ),
      body: TabBarView(children: [_buildLedgerTab(), PaymentHistoryScreen(key: ValueKey('hist_${_scopedOrderId??'n'}_${_scopedFallbackRentalId??'n'}_$_ledgerType'), isTab: true, initialOrderId: _scopedOrderId, initialFallbackRentalId: _scopedFallbackRentalId, initialDisplayDocNumber: _displayDocNumber, ledgerType: _ledgerType, onPaymentMutated: _load)]),
    ));
  }

  Widget _buildLedgerTab() {
    final s = AppProvider.of(context);
    final isScoped = _scopedOrderId != null || _scopedFallbackRentalId != null || _displayDocNumber != null;
    final isVendor = _ledgerType == 'Vendor Ledger (A/P)';
    final showBulkFab = !isScoped && _totalDue > 0.01;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: Column(children: [
        if (isScoped) Container(width: double.infinity, margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, 0), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber.withValues(alpha: 0.45))), child: Row(children: [const Icon(Icons.link, size: 16, color: Colors.amber), const SizedBox(width: 8), Expanded(child: Text(_displayDocNumber != null ? 'Showing Outstanding for $_displayDocNumber' : 'Showing Outstanding for ${isVendor ? 'PO' : 'Invoice'} #${_scopedOrderId ?? _scopedFallbackRentalId}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)))])),
        _SearchBar(
          controller: _searchCtrl,
          hint: _displayDocNumber != null || _scopedOrderId != null ? 'Filtered by ID' : (!isVendor ? 'Search customer, phone, or invoice...' : 'Search supplier or PO...'),
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: kLedgerFilterOptions,
          onFilterChanged: (v) { setState(() { _filterMode = v; _load(); }); },
        ),
        Card(
          margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Row(
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(AppLocalizations.of(context).ledgerTotalDue, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(_totalDue), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(!isVendor ? AppLocalizations.of(context).ledgerTotalRefunds : AppLocalizations.of(context).ledgerTotalOverpaid, style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(_totalRefund), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: !isVendor ? Colors.orange : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
                Text('$_totalCount ${!isVendor ? 'inv' : 'pos'}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
        ),
        Expanded(child: (!isVendor ? _ledger.isEmpty : _vendorLedger.isEmpty) && !_isLoadingMore ? Center(child: Text(isScoped ? 'Settled or not found.' : AppLocalizations.of(context).ledgerAllSettled, style: const TextStyle(fontSize: 16, color: Colors.green))) : RefreshIndicator(onRefresh: _load, child: ListView.builder(controller: _scrollCtrl, padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, showBulkFab ? 76 + bottomInset : 20), itemCount: (!isVendor ? _ledger.length : _vendorLedger.length) + (_hasMore ? 1 : 0), itemBuilder: (_, i) {
          if (i == (!isVendor ? _ledger.length : _vendorLedger.length)) return const Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator()));

          if (isVendor) {
            final g = _vendorLedger[i];
            final poId = g['id'] as int?;
            final attCount = poId != null ? (_docAttachmentCounts[poId] ?? 0) : 0;
            final billNum = (g['billNumber'] as String? ?? '').trim();
            final supplierName = (g['supplierName'] as String? ?? 'Unknown').trim();
            final phone = (g['phone'] as String? ?? '').trim();
            final phone2 = (g['phone2'] as String? ?? '').trim();
            final hasPhone = phone.isNotEmpty || phone2.isNotEmpty;
            final isReceived = (g['isReceived'] as int? ?? 1) == 1;
            final isCancelled = (g['isCancelled'] as int? ?? 0) == 1;
            final isVendorRental = (g['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
            final eff = DatabaseHelper.effectivePOFinancials(g);
            final ro = isCancelled ? 0.0 : ((g['roundOff'] as num?)?.toDouble() ?? 0.0);
            final disc = (g['discount'] as num?)?.toDouble() ?? 0.0;
            final preDiscBilled = isCancelled ? ((g['grandTotal'] as num?)?.toDouble() ?? 0.0) : (eff.grandTotal + disc);
            final ap = (g['amountPaid'] as num?)?.toDouble() ?? 0.0;
            final bal = eff.balance;
            final isRef = bal < 0;
            final col = isCancelled ? Colors.redAccent : (isRef ? Colors.green : Colors.redAccent);
            final poLabel = (g['poNumber'] as String? ?? '').isNotEmpty ? g['poNumber'] as String : 'PO-#$poId';
            final pdfLabel = isVendorRental
                ? (isReceived ? 'Rental Bill PDF' : 'Hire-In PDF')
                : (isReceived ? 'Supplier Bill PDF' : 'PO PDF');

            return AppUI.accentCard(
              context,
              accentColor: isCancelled ? Colors.redAccent : (isRef ? Colors.green : null),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(supplierName.isEmpty ? 'Unknown' : supplierName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5), overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 6),
                  Flexible(
                    flex: 0,
                    child: Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppUI.copyableInline(
                          context,
                          text: poLabel,
                          copyValue: poLabel,
                          copyLabel: 'PO No.',
                          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        if (billNum.isNotEmpty)
                          AppUI.copyableInline(
                            context,
                            text: '• $billNum',
                            copyValue: billNum,
                            copyLabel: 'Supplier Bill No.',
                            style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert, size: 18),
                      tooltip: 'Options',
                      onSelected: (v) async {
                        if (v == 'pdf' && poId != null) {
                          final docLabel = billNum.isNotEmpty ? billNum : poLabel;
                          await AppUI.openPdfDocument(
                            context,
                            buildPdf: (size) => DatabaseHelper.generatePdfPurchaseOrder(poId, isVendorBill: isReceived, pageSize: size),
                            previewTitle: isVendorRental
                                ? (isReceived ? 'Supplier Rental Bill Preview' : 'Hire-In Order Preview')
                                : (isReceived ? 'Supplier Bill Preview' : 'Purchase Order Preview'),
                            shareFilename: isVendorRental
                                ? (isReceived ? 'vendor_rental_bill_$docLabel.pdf' : 'hire_in_$docLabel.pdf')
                                : (isReceived ? 'vendor_bill_$docLabel.pdf' : 'purchase_order_$docLabel.pdf'),
                            loadingMessage: 'Generating PDF...',
                          );
                        } else if (v == 'call') {
                          await AppUI.callParty(context, phone1: phone, phone2: phone2, partyName: supplierName);
                        } else if (v == 'attachments' && poId != null) {
                          await AttachmentSheet.show(context, entityType: 'purchase_order', entityId: poId, title: 'PO Docs — $poLabel');
                          if (mounted) _load();
                        } else if (v == 'profile') {
                          await AppUI.openPartyProfile(
                            context,
                            partyType: 'Supplier',
                            partyId: g['supplierId'] as int?,
                            partyName: supplierName,
                            onReturn: _load,
                          );
                        }
                      },
                      itemBuilder: (_) => [
                        if (poId != null)
                          PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 17, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text(pdfLabel, style: TextStyle(color: Theme.of(context).colorScheme.primary))])),
                        if (poId != null)
                          PopupMenuItem(value: 'attachments', child: Row(children: [Icon(Icons.attach_file, size: 17, color: attCount > 0 ? Colors.teal : Colors.blueGrey), const SizedBox(width: 8), Text(attCount > 0 ? 'PO Docs ($attCount)' : 'Attach / View PO Docs')])),
                        if (hasPhone)
                          const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 17, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                        if (supplierName.isNotEmpty && supplierName != 'Unknown' && supplierName != 'Unknown Supplier')
                          PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.domain_outlined, size: 17, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text('Supplier Profile', style: TextStyle(color: Theme.of(context).colorScheme.primary))])),
                      ],
                    ),
                  ),
                ]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('${isVendorRental ? 'Hire Start' : 'Date'}: ${DatabaseHelper.formatDateString(g['orderDate'] as String?)}', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12)),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (isVendorRental) AppUI.tag('HIRE-IN', Colors.purple, margin: const EdgeInsets.only(right: 4)),
                    if (isCancelled) AppUI.tag(isVendorRental ? 'CANCELLED HIRE' : 'CANCELLED PO', Colors.redAccent),
                  ]),
                ]),
                Divider(height: s.isCompact ? 12 : 16),
                _txtRow('Total Billed:', formatMoney(preDiscBilled), strike: isCancelled), _txtRow('Paid:', '- ${formatMoney(ap)}'),
                if (!isCancelled && disc > 0) _txtRow('Discount:', '- ${formatMoney(disc)}'),
                if (!isCancelled && poId != null && (_allocatedCreditDetails[poId] ?? const []).isNotEmpty)
                  ...(_allocatedCreditDetails[poId]!.map((dn) => _txtRow('${dn.noteNumber.isNotEmpty ? dn.noteNumber : 'DN Applied'}:', '- ${formatMoney(dn.amount)}'))),
                if (!isCancelled && ro < -0.005) _txtRow('Short Adj.:', '- ${formatMoney(-ro)}'),
                if (!isCancelled && ro > 0.005) _txtRow('Over Adj.:', '+ ${formatMoney(ro)}'),
                if (!isCancelled && poId != null && (_pendingClaimsByDoc[poId] ?? 0.0) > 0.009)
                  _txtRow('Pending Claim:', formatMoney(_pendingClaimsByDoc[poId]!), c: Colors.orange),
                const SizedBox(height: 4), _txtRow(isRef ? 'Refund Due:' : 'Amount Due:', formatMoney(isRef ? bal : (bal - (poId != null ? (_allocatedCredits[poId] ?? 0.0) : 0.0)).clamp(0.0, double.infinity), absolute: true), bld: true, c: col),
                SizedBox(height: s.gapSm),
                Row(children: [
                  Expanded(child: ElevatedButton.icon(icon: Icon(isRef ? Icons.undo : Icons.payment), label: Text(isRef ? 'Record Refund' : 'Record Payment/Discount'), style: ElevatedButton.styleFrom(backgroundColor: col.withValues(alpha: 0.16), foregroundColor: col), onPressed: () => _settlePO(g))),
                ]),
              ]),
            );
          }

          final g = _ledger[i], isRef = g.balance < 0, col = g.isCancelled ? Colors.redAccent : (isRef ? Colors.orange : Colors.green);
          final orderAttCount = g.orderId != null ? (_docAttachmentCounts[g.orderId!] ?? 0) : 0;
          final orderLabel = g.orderId != null ? (g.invoiceNumber.isNotEmpty ? g.invoiceNumber : (g.proformaNumber.isNotEmpty ? g.proformaNumber : 'ORD-${g.orderId}')) : '';
          final preDiscBilled = g.isCancelled ? 0.0 : (g.grandTotal + g.discount);
          final hasPhone = g.phone.trim().isNotEmpty || g.phone2.trim().isNotEmpty;
          final useFinalPdf = g.invoiceNumber.isNotEmpty || g.isFullyReturned;
          final arPdfLabel = useFinalPdf ? 'Invoice PDF' : (g.isSale ? 'Sales Order PDF' : 'Proforma PDF');
          return AppUI.accentCard(
            context,
            accentColor: g.isCancelled ? Colors.redAccent : (isRef ? Colors.orange : null),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(g.contractor, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5), overflow: TextOverflow.ellipsis)),
                if (g.orderId != null) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    flex: 0,
                    child: Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppUI.copyableInline(
                          context,
                          text: orderLabel,
                          copyValue: orderLabel,
                          copyLabel: 'Document No.',
                          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                        if (g.customerRefNo.isNotEmpty)
                          AppUI.copyableInline(
                            context,
                            text: '• PO: ${g.customerRefNo}',
                            copyValue: g.customerRefNo,
                            copyLabel: 'Customer PO',
                            style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                  ),
                ],
                SizedBox(
                  width: 28,
                  height: 28,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_vert, size: 18),
                    tooltip: 'Options',
                    onSelected: (v) async {
                      if (v == 'pdf' && g.orderId != null) {
                        await AppUI.openPdfDocument(
                          context,
                          buildPdf: (size) => useFinalPdf
                              ? DatabaseHelper.generatePdfFinalInvoiceForOrder(g.orderId!, pageSize: size)
                              : DatabaseHelper.generatePdfProformaForOrder(g.orderId!, pageSize: size),
                          previewTitle: useFinalPdf ? 'Invoice Preview ($orderLabel)' : 'Proforma Preview ($orderLabel)',
                          shareFilename: useFinalPdf ? 'final_invoice_order_${g.orderId}.pdf' : 'proforma_order_${g.orderId}.pdf',
                          loadingMessage: 'Generating PDF...',
                        );
                      } else if (v == 'call') {
                        await AppUI.callParty(context, phone1: g.phone, phone2: g.phone2, partyName: g.contractor);
                      } else if (v == 'attachments' && g.orderId != null) {
                        await AttachmentSheet.show(context, entityType: 'order', entityId: g.orderId!, title: 'Attachments — $orderLabel');
                        if (mounted) _load();
                      } else if (v == 'profile') {
                        await AppUI.openPartyProfile(
                          context,
                          partyType: 'Customer',
                          partyId: g.customerId,
                          partyName: g.contractor,
                          onReturn: _load,
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      if (g.orderId != null)
                        PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 17, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text(arPdfLabel, style: TextStyle(color: Theme.of(context).colorScheme.primary))])),
                      if (g.orderId != null)
                        PopupMenuItem(value: 'attachments', child: Row(children: [Icon(Icons.attach_file, size: 17, color: orderAttCount > 0 ? Colors.teal : Colors.blueGrey), const SizedBox(width: 8), Text(orderAttCount > 0 ? 'Order Docs ($orderAttCount)' : 'Attach / View Order Docs')])),
                      if (hasPhone)
                        const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 17, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                      if (g.contractor.trim().isNotEmpty)
                        PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_outline, size: 17, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text('Customer Profile', style: TextStyle(color: Theme.of(context).colorScheme.primary))])),
                    ],
                  ),
                ),
              ]),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${g.isSale ? 'Sale Date' : 'Out'}: ${DatabaseHelper.formatDateString(g.checkoutDate)}', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  if (g.isSale) AppUI.tag('SALE', Colors.teal, margin: const EdgeInsets.only(right: 4)),
                  if (g.isCancelled) AppUI.tag('CANCELLED INVOICE', Colors.redAccent),
                ]),
              ]),
              Divider(height: s.isCompact ? 12 : 16),
              _txtRow('Total Billed:', formatMoney(preDiscBilled), strike: g.isCancelled), _txtRow('Paid:', '- ${formatMoney(g.advance)}'),
              if (!g.isCancelled && g.discount > 0) _txtRow('Discount:', '- ${formatMoney(g.discount)}'),
              if (!g.isCancelled && g.orderId != null && (_allocatedCreditDetails[g.orderId!] ?? const []).isNotEmpty)
                ...(_allocatedCreditDetails[g.orderId!]!.map((cn) => _txtRow('${cn.noteNumber.isNotEmpty ? cn.noteNumber : 'CN Applied'}:', '- ${formatMoney(cn.amount)}'))),
              if (!g.isCancelled && g.roundOff < -0.005) _txtRow('Short Adj.:', '- ${formatMoney(-g.roundOff)}'),
              if (!g.isCancelled && g.roundOff > 0.005) _txtRow('Over Adj.:', '+ ${formatMoney(g.roundOff)}'),
              if (!g.isCancelled && g.badDebt > 0) _txtRow('Written Off:', '- ${formatMoney(g.badDebt)}', c: Colors.redAccent),
              if (!g.isCancelled && g.orderId != null && (_pendingClaimsByDoc[g.orderId!] ?? 0.0) > 0.009)
                _txtRow('Pending Claim:', formatMoney(_pendingClaimsByDoc[g.orderId!]!), c: Colors.orange),
              const SizedBox(height: 4), _txtRow(isRef ? 'Refund Due:' : 'Amount Due:', formatMoney(isRef ? g.balance : (g.balance - (g.orderId != null ? (_allocatedCredits[g.orderId!] ?? 0.0) : 0.0)).clamp(0.0, double.infinity), absolute: true), bld: true, c: col),
              SizedBox(height: s.gapSm),
              Row(children: [
                Expanded(child: ElevatedButton.icon(icon: Icon(isRef ? Icons.undo : Icons.payment), label: Text(isRef ? (g.isCancelled ? 'Record Refund' : 'Record Refund/Discount') : 'Record Payment/Discount'), style: ElevatedButton.styleFrom(backgroundColor: col.withValues(alpha: 0.16), foregroundColor: col), onPressed: () => _settleGroup(g))),
              ]),
            ]),
          );
        }))),
      ]),
      floatingActionButton: showBulkFab
          ? FloatingActionButton(
              onPressed: _openBulkSettlePicker,
              tooltip: isVendor ? 'Bulk Pay Supplier' : 'Bulk Settle Customer',
              child: const Icon(Icons.playlist_add_check_rounded),
            )
          : null,
    );
  }
}

// ========Payment History Screen========

class PaymentHistoryScreen extends StatefulWidget {
  final int? initialOrderId, initialFallbackRentalId; final String? initialDisplayDocNumber; final bool isTab;
  final String ledgerType;
  final VoidCallback? onPaymentMutated;
  @visibleForTesting final List<Map<String, dynamic>>? debugTestRows;
  const PaymentHistoryScreen({super.key, this.initialOrderId, this.initialFallbackRentalId, this.initialDisplayDocNumber, this.isTab = false, this.ledgerType = 'Customer Ledger (A/R)', this.onPaymentMutated, this.debugTestRows});
  @override State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final _searchCtrl = TextEditingController(); Timer? _debounce; String _filterMode = 'All';
  bool _loading = true; List<Map<String, dynamic>> _rows = []; double _totalPayments = 0.0, _totalRefunds = 0.0, _totalDiscounts = 0.0, _totalRoundOff = 0.0;
  Map<int, int> _paymentAttCounts = {};
  Map<int, int> _parentDocAttCounts = {};
  final Set<String> _expandedBatches = {};
  late final int? _scopedOrderId, _scopedFallbackRentalId; late final String? _displayDocNumber;

  @override void initState() {
    super.initState();
    _scopedOrderId = widget.initialOrderId;
    _scopedFallbackRentalId = widget.initialFallbackRentalId;
    _displayDocNumber = widget.initialDisplayDocNumber;
    if (widget.debugTestRows != null) {
      _rows = List<Map<String, dynamic>>.from(widget.debugTestRows!);
      for (final r in _rows) {
        final m = (r['method'] as String? ?? '').trim();
        if (m == 'Credit Note' || m == 'Debit Note') continue;
        final a = (r['amount'] as num?)?.toDouble() ?? 0.0;
        final d = (r['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
        if (widget.ledgerType == 'Vendor Ledger (A/P)') {
          if (a >= 0) { _totalRefunds += a; } else { _totalPayments += a.abs(); }
        } else {
          if (a >= 0) { _totalPayments += a; } else { _totalRefunds += a.abs(); }
        }
        if (d > 0) _totalDiscounts += d;
        _totalRoundOff += ro;
      }
      _loading = false;
    } else {
      _load();
    }
  }
  @override void dispose() { _debounce?.cancel(); _searchCtrl.dispose(); super.dispose(); }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  Future<void> _load() async {
    if (widget.ledgerType == 'Customer Ledger (A/R)') {
      final rows = await DatabaseHelper.getPaymentHistory(search: _searchCtrl.text, type: _filterMode, orderId: _scopedOrderId, fallbackRentalId: _scopedFallbackRentalId);
      final payAtt = await DatabaseHelper.getAttachmentCountsByEntity('payment_log');
      final orderAtt = await DatabaseHelper.getAttachmentCountsByEntity('order');
      double inAmt = 0.0, outAmt = 0.0, discAmt = 0.0, roAmt = 0.0;
      for (final r in rows) {
        final m = (r['method'] as String? ?? '').trim();
        if (m == 'Credit Note' || m == 'Debit Note') continue;
        final a = (r['amount'] as num?)?.toDouble() ?? 0.0;
        final d = (r['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
        if (a >= 0) { inAmt += a; } else { outAmt += a.abs(); }
        if (d > 0) discAmt += d;
        roAmt += ro;
      }
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _paymentAttCounts = payAtt;
        _parentDocAttCounts = orderAtt;
        _totalPayments = inAmt;
        _totalRefunds = outAmt;
        _totalDiscounts = discAmt;
        _totalRoundOff = roAmt;
        _loading = false;
      });
    } else {
      // Fetch directly from the dedicated Vendor Payment Logs table
      final vendorLogs = await DatabaseHelper.getVendorPaymentHistory(
        poNumber: _scopedOrderId == null ? _displayDocNumber : null,
        poId: _scopedOrderId,
      );
      final payAtt = await DatabaseHelper.getAttachmentCountsByEntity('vendor_payment_log');
      final poAtt = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
      List<Map<String, dynamic>> apLogs = [];
      double outAmt = 0.0;
      double inAmt = 0.0;
      double discAmt = 0.0;
      double roAmt = 0.0;
      final s = _searchCtrl.text.trim().toLowerCase();
      final Set<String> matchingBatchIds = {};
      if (s.isNotEmpty) {
        for (var v in vendorLogs) {
          final supplierName = v['supplierName'] as String? ?? 'Unknown';
          final poNum = v['poNumber'] as String? ?? '';
          final billNum = (v['billNumber'] as String? ?? '').trim();
          final method = v['method'] as String? ?? '';
          final batchId = (v['batchId'] as String? ?? '').trim();
          final referenceNo = (v['referenceNo'] as String? ?? '').trim();
          final matches = supplierName.toLowerCase().contains(s) ||
              poNum.toLowerCase().contains(s) ||
              billNum.toLowerCase().contains(s) ||
              method.toLowerCase().contains(s) ||
              batchId.toLowerCase().contains(s) ||
              referenceNo.toLowerCase().contains(s);
          if (matches && batchId.isNotEmpty) {
            matchingBatchIds.add(batchId);
          }
        }
      }

      for (var v in vendorLogs) {
        final amt = (v['amount'] as num?)?.toDouble() ?? 0.0;
        final disc = (v['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (v['roundOff'] as num?)?.toDouble() ?? 0.0;
        if (_filterMode == 'Payment' && amt <= 0 && disc <= 0 && ro.abs() <= 0.0001) continue;
        if (_filterMode == 'Refund' && (amt >= 0 || (amt == 0 && (disc > 0 || ro.abs() > 0.0001)))) continue;

        final supplierName = v['supplierName'] as String? ?? 'Unknown';
        final poNum = v['poNumber'] as String? ?? '';
        final billNum = (v['billNumber'] as String? ?? '').trim();
        final method = v['method'] as String? ?? '';
        final batchId = (v['batchId'] as String? ?? '').trim();
        final referenceNo = (v['referenceNo'] as String? ?? '').trim();

        final rowMatches = s.isEmpty ||
            supplierName.toLowerCase().contains(s) ||
            poNum.toLowerCase().contains(s) ||
            billNum.toLowerCase().contains(s) ||
            method.toLowerCase().contains(s) ||
            batchId.toLowerCase().contains(s) ||
            referenceNo.toLowerCase().contains(s) ||
            (batchId.isNotEmpty && matchingBatchIds.contains(batchId));
        if (!rowMatches) continue;

        apLogs.add({
          'id': v['id'],
          'poId': v['poId'],
          'amount': amt,
          'discount': disc,
          'roundOff': ro,
          'customerName': supplierName,
          'method': method,
          'paidAt': v['paidAt'],
          'baseDate': v['paidAt'],
          'proformaNumber': poNum,
          'billNumber': billNum,
          'isCancelled': v['isCancelled'] as int? ?? 0,
          'isReceived': v['isReceived'] as int? ?? 1,
          'orderType': v['orderType'] as String? ?? 'purchase',
          'firstLogId': v['firstLogId'],
          'batchId': batchId,
          'referenceNo': referenceNo,
        });

        // outAmt = Outbound to Vendor. inAmt = Inbound Refunds from Vendor. (Skip non-cash DN/CN rows)
        if (method != 'Credit Note' && method != 'Debit Note') {
          if (amt >= 0) { outAmt += amt; } else { inAmt += amt.abs(); }
          if (disc > 0) discAmt += disc;
          roAmt += ro;
        }
      }
      if (!mounted) return;
      setState(() {
        _rows = apLogs;
        _paymentAttCounts = payAtt;
        _parentDocAttCounts = poAtt;
        _totalRefunds = outAmt;
        _totalPayments = inAmt;
        _totalDiscounts = discAmt;
        _totalRoundOff = roAmt;
        _loading = false;
      });
    }
  }

  Future<void> _openPaymentAttachments(int logId, String docRef, String partyName) async {
    final isVendor = widget.ledgerType == 'Vendor Ledger (A/P)';
    final titleRef = docRef.isNotEmpty ? docRef : (partyName.isNotEmpty ? partyName : 'Payment #$logId');
    await AttachmentSheet.show(
      context,
      entityType: isVendor ? 'vendor_payment_log' : 'payment_log',
      entityId: logId,
      title: 'Payment Proof — $titleRef',
    );
    if (mounted) _load();
  }

  Future<void> _openParentDocAttachments(int parentId, String docRef) async {
    final isVendor = widget.ledgerType == 'Vendor Ledger (A/P)';
    final titleRef = docRef.isNotEmpty ? docRef : '${isVendor ? 'PO' : 'Order'} #$parentId';
    await AttachmentSheet.show(
      context,
      entityType: isVendor ? 'purchase_order' : 'order',
      entityId: parentId,
      title: '${isVendor ? 'PO' : 'Order'} Docs — $titleRef',
    );
    if (mounted) _load();
  }

  Future<void> _reverseLog(Map<String, dynamic> r, {bool wholeBatch = false}) async {
    final isVendor = widget.ledgerType == 'Vendor Ledger (A/P)';
    final logId = r['id'] as int;
    final amt = (r['amount'] as num?)?.toDouble() ?? 0.0;
    final disc = (r['discount'] as num?)?.toDouble() ?? 0.0;
    final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
    final batchId = (r['batchId'] as String? ?? '').trim();
    final extras = <String>[
      if (disc > 0.0001) '+ ${formatMoney(disc)} discount',
      if (ro < -0.005) '- ${formatMoney(-ro)} underpayment',
      if (ro > 0.005) '+ ${formatMoney(ro)} overpayment',
    ];
    final entryDesc = (amt.abs() <= 0.0001 && disc > 0.0001)
        ? '${formatMoney(disc)} discount'
        : (extras.isNotEmpty
            ? '${formatMoney(amt, absolute: true)} (${extras.join(', ')})'
            : formatMoney(amt, absolute: true));
    final ok = await _confirmDialog(
      context,
      title: wholeBatch ? 'Reverse Batch $batchId' : 'Reverse Payment Entry',
      message: wholeBatch
          ? 'Delete all entries in batch $batchId and restore open balances across every ${isVendor ? 'PO' : 'invoice'} in this batch?'
          : 'Delete this $entryDesc entry and restore the open balance on the ${isVendor ? 'PO' : 'invoice'}?',
    );
    if (!ok || !mounted) return;
    final count = isVendor
        ? await DatabaseHelper.deleteVendorPaymentLog(logId, deleteWholeBatch: wholeBatch)
        : await DatabaseHelper.deleteOrderPaymentLog(logId, deleteWholeBatch: wholeBatch);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(count > 0 ? 'Reversed $count payment ${count == 1 ? 'entry' : 'entries'}.' : 'Entry not found.')),
    );
    await _load();
    widget.onPaymentMutated?.call();
  }

  String _fmtTm(String p, String f) { final raw = p.trim().isNotEmpty ? p.trim() : f.trim(); return raw.isEmpty ? '' : (DateTime.tryParse(raw) != null ? formatTimeByPreference(DateTime.parse(raw)) : ''); }
  String _fmtDt(String p, String f) { final raw = p.trim().isNotEmpty ? p.trim() : f.trim(); return raw.isEmpty ? '-' : (DateTime.tryParse(raw) != null ? DatabaseHelper.formatDateFromDt(DateTime.parse(raw)) : DatabaseHelper.formatDateString(raw)); }

  String _historyDocLabel(Map<String, dynamic> r, bool isVendor, {bool includeBillSuffix = false}) {
    final oId = r['orderId'] as int?;
    final fId = r['fallbackRentalId'] as int?;
    final poId = r['poId'] as int?;
    final inv = (r['invoiceNumber'] as String? ?? '').trim();
    final prf = (r['proformaNumber'] as String? ?? '').trim();
    final billNum = (r['billNumber'] as String? ?? '').trim();
    if (isVendor) {
      final base = prf.isNotEmpty ? prf : (poId != null ? 'PO #$poId' : 'PO');
      if (includeBillSuffix && billNum.isNotEmpty && billNum != base) return '$base ($billNum)';
      return base;
    }
    if (oId != null) return inv.isNotEmpty ? inv : (prf.isNotEmpty ? prf : 'Invoice #$oId');
    return fId != null ? 'Record #$fId' : 'Record';
  }

  Widget _buildSingleHistoryCard(BuildContext context, Map<String, dynamic> r, {required bool isVendor}) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final int logId = r['id'] as int;
    final amt = (r['amount'] as num?)?.toDouble() ?? 0.0, disc = (r['discount'] as num?)?.toDouble() ?? 0.0, ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
    final isRef = amt < 0, isDiscOnly = amt.abs() <= 0.0001 && disc > 0.0001;
    final cust = (r['customerName'] as String? ?? '').trim(), mth = (r['method'] as String? ?? '').trim(), oId = r['orderId'] as int?, inv = r['invoiceNumber'] as String? ?? '', prf = r['proformaNumber'] as String? ?? '';
    final billNum = (r['billNumber'] as String? ?? '').trim();
    final custRef = (r['customerRefNo'] as String? ?? '').trim();
    final batchId = (r['batchId'] as String? ?? '').trim();
    final refNo = (r['referenceNo'] as String? ?? '').trim();
    final ref = _historyDocLabel(r, isVendor);
    final tm = _fmtTm(r['paidAt'] ?? '', r['baseDate'] ?? ''), dt = _fmtDt(r['paidAt'] ?? '', r['baseDate'] ?? ''), isCan = (r['isCancelled'] as int? ?? 0) == 1;
    final bool isSingleCreditNote = mth == 'Credit Note' || mth == 'Debit Note';
    final Color? bodySmallColor = Theme.of(context).textTheme.bodySmall?.color;
    final col = isDiscOnly
        ? Colors.teal
        : (isSingleCreditNote
            ? (bodySmallColor ?? cs.onSurface)
            : (isVendor ? (isRef ? Colors.green : Colors.redAccent) : (isRef ? Colors.orange : Colors.green)));
    final pDate = (r['paidAt'] as String? ?? '').split('T')[0];
    final cDate = (r['baseDate'] as String? ?? '').split('T')[0];
    final isAdv = !isRef && !isDiscOnly && !isSingleCreditNote && (r['id'] == r['firstLogId']) && (pDate == cDate);
    final int attCount = _paymentAttCounts[logId] ?? 0;
    final int? parentId = isVendor ? (r['poId'] as int?) : oId;
    final int parentAttCount = parentId != null ? (_parentDocAttCounts[parentId] ?? 0) : 0;
    final bool isPoReceived = (r['isReceived'] as int? ?? 1) == 1;
    final bool isVendorRental = (r['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    final bool canOpenPdf = parentId != null && (isVendor || oId != null);
    final String pdfMenuLabel = isVendor
        ? (isVendorRental ? (isPoReceived ? 'Rental Bill PDF' : 'Hire-In PDF') : (isPoReceived ? 'Supplier Bill PDF' : 'PO PDF'))
        : (inv.isNotEmpty ? 'Invoice PDF' : 'Proforma PDF');
    final String dateTail = s.showPaymentHistoryTime && tm.isNotEmpty ? '$dt  |  $tm' : dt;

    final String secondaryDocRef = isVendor ? billNum : custRef;
    final String secondaryDocPrefix = isVendor ? 'Bill' : 'PO';
    final String secondaryDocCopyLabel = isVendor ? 'Supplier Bill No.' : 'Customer PO';
    final Widget docRefWrap = isSingleCreditNote
        ? Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (refNo.isNotEmpty) ...[
                AppUI.copyableInline(
                  context,
                  text: refNo,
                  copyValue: refNo,
                  copyLabel: isVendor ? 'Debit Note No.' : 'Credit Note No.',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: bodySmallColor),
                ),
                Text('|', style: TextStyle(fontSize: 13, color: bodySmallColor)),
              ],
              AppUI.copyableInline(
                context,
                text: ref,
                copyValue: (oId != null || isVendor) ? ref : '',
                copyLabel: 'Document No.',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: bodySmallColor),
              ),
            ],
          )
        : Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppUI.copyableInline(
                context,
                text: ref,
                copyValue: (oId != null || isVendor) ? ref : '',
                copyLabel: 'Document No.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: bodySmallColor),
              ),
              if (secondaryDocRef.isNotEmpty) ...[
                Text('|', style: TextStyle(fontSize: 13, color: bodySmallColor)),
                AppUI.copyableInline(
                  context,
                  text: '$secondaryDocPrefix: $secondaryDocRef',
                  copyValue: secondaryDocRef,
                  copyLabel: secondaryDocCopyLabel,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: bodySmallColor),
                ),
              ],
            ],
          );

    final String? typeTagLabel = isDiscOnly
        ? 'Discount'
        : (isSingleCreditNote
            ? null
            : (isAdv
                ? 'Adv/Security'
                : (isRef ? (isVendor ? 'Supplier Refund' : 'Refund') : null)));

    return AppUI.accentCard(
      context,
      accentColor: isCan ? Colors.redAccent : (batchId.isNotEmpty ? cs.primary : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          CircleAvatar(radius: 13.5, backgroundColor: col.withValues(alpha: 0.15), child: Icon(isDiscOnly ? Icons.discount_outlined : (isVendor ? (isRef ? Icons.undo : Icons.payment) : (isRef ? Icons.undo : Icons.payments)), color: col, size: 14.5)), const SizedBox(width: 8),
          Expanded(
            child: Text(cust.isEmpty ? 'Unknown' : cust, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
          ),
          const SizedBox(width: 8),
          Text(
            isDiscOnly
                ? 'Disc ${formatMoney(disc)}'
                : (isSingleCreditNote
                    ? '-${formatMoney(amt, absolute: true)}'
                    : '${isVendor ? (isRef ? '+' : '-') : (isRef ? '-' : '+')}${formatMoney(amt, absolute: true)}'),
            style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col, fontSize: 14),
          ),
          const SizedBox(width: 2),
          SizedBox(
            width: 24,
            height: 24,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert, size: 19),
              tooltip: 'Options',
              onSelected: (v) async {
                if (v == 'pdf' && parentId != null) {
                  if (isVendor) {
                    final docLabel = billNum.isNotEmpty ? billNum : (prf.isNotEmpty ? prf : 'PO-$parentId');
                    await AppUI.openPdfDocument(
                      context,
                      buildPdf: (size) => DatabaseHelper.generatePdfPurchaseOrder(parentId, isVendorBill: isPoReceived, pageSize: size),
                      previewTitle: isVendorRental
                          ? (isPoReceived ? 'Supplier Rental Bill Preview' : 'Hire-In Order Preview')
                          : (isPoReceived ? 'Supplier Bill Preview' : 'Purchase Order Preview'),
                      shareFilename: isVendorRental
                          ? (isPoReceived ? 'vendor_rental_bill_$docLabel.pdf' : 'hire_in_$docLabel.pdf')
                          : (isPoReceived ? 'vendor_bill_$docLabel.pdf' : 'purchase_order_$docLabel.pdf'),
                      loadingMessage: 'Generating PDF...',
                    );
                  } else if (oId != null) {
                    await AppUI.openPdfDocument(
                      context,
                      buildPdf: (size) => inv.isNotEmpty
                          ? DatabaseHelper.generatePdfFinalInvoiceForOrder(oId, pageSize: size)
                          : DatabaseHelper.generatePdfProformaForOrder(oId, pageSize: size),
                      previewTitle: inv.isNotEmpty ? 'Invoice Preview ($ref)' : 'Proforma Preview ($ref)',
                      shareFilename: inv.isNotEmpty ? 'final_invoice_order_$oId.pdf' : 'proforma_order_$oId.pdf',
                      loadingMessage: 'Generating PDF...',
                    );
                  }
                }
                if (v == 'attachments') _openPaymentAttachments(logId, ref, cust);
                if (v == 'parent_attachments' && parentId != null) _openParentDocAttachments(parentId, ref);
                if (v == 'reverse') _reverseLog(r);
                if (v == 'reverse_batch') _reverseLog(r, wholeBatch: true);
              },
              itemBuilder: (_) => [
                if (canOpenPdf)
                  PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 17, color: cs.primary), const SizedBox(width: 8), Text(pdfMenuLabel, style: TextStyle(color: cs.primary))])),
                PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 17, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Attachments ($attCount)' : 'Attach Proof')])),
                if (parentId != null)
                  PopupMenuItem(value: 'parent_attachments', child: Row(children: [const Icon(Icons.folder_open_outlined, size: 17, color: Colors.blueGrey), const SizedBox(width: 8), Text('${isVendor ? 'PO' : 'Order'} Docs${parentAttCount > 0 ? ' ($parentAttCount)' : ''}')])),
                const PopupMenuItem(value: 'reverse', child: Row(children: [Icon(Icons.undo, size: 17, color: Colors.redAccent), SizedBox(width: 8), Text('Reverse Entry', style: TextStyle(color: Colors.redAccent))])),
                if (batchId.isNotEmpty)
                  PopupMenuItem(value: 'reverse_batch', child: Row(children: [const Icon(Icons.layers_clear_outlined, size: 17, color: Colors.red), const SizedBox(width: 8), Text('Reverse Batch ($batchId)', style: const TextStyle(color: Colors.red))])),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 3),
        if (secondaryDocRef.isNotEmpty) ...[
          docRefWrap,
          const SizedBox(height: 1),
          Text(dateTail, style: TextStyle(fontSize: 12.5, color: bodySmallColor)),
        ] else
          Wrap(
            spacing: 8,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              docRefWrap,
              Text(dateTail, style: TextStyle(fontSize: 12.5, color: bodySmallColor)),
            ],
          ),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (typeTagLabel != null) AppUI.tag(typeTagLabel, col),
          if (!isSingleCreditNote && (!isDiscOnly || mth.isNotEmpty))
            AppUI.tag(mth.isEmpty ? 'Method: N/A' : 'Method: $mth', Colors.blueGrey),
          if (!isDiscOnly && disc > 0.0001)
            AppUI.tag('Disc: ${formatMoney(disc)}', Colors.blueGrey),
          if (ro < -0.005)
            AppUI.tag('Short: -${formatMoney(-ro)}', Colors.blueGrey),
          if (ro > 0.005)
            AppUI.tag('Over: +${formatMoney(ro)}', Colors.blueGrey),
          if (batchId.isNotEmpty) AppUI.copyableTag(context, 'Batch: $batchId', cs.primary, copyValue: batchId, copyLabel: 'Batch ID'),
          if (refNo.isNotEmpty && !isSingleCreditNote) AppUI.copyableTag(context, 'Ref: $refNo', Colors.indigoAccent, copyValue: refNo, copyLabel: 'Reference No.'),
          if (attCount > 0)
            GestureDetector(
              onTap: () => _openPaymentAttachments(logId, ref, cust),
              child: AppUI.tag('Proof: $attCount', Colors.teal),
            ),
          if (isAdv && parentId != null && parentAttCount > 0)
            GestureDetector(
              onTap: () => _openParentDocAttachments(parentId, ref),
              child: AppUI.tag('${isVendor ? 'PO' : 'Order'} Docs: $parentAttCount', Colors.cyan),
            ),
          if (isCan) AppUI.tag('Cancelled', Colors.redAccent),
        ]),
      ]),
    );
  }

  Widget _buildBatchGroupCard(BuildContext context, List<Map<String, dynamic>> rawGroup, {required bool isVendor}) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bodySmallColor = Theme.of(context).textTheme.bodySmall?.color;
    final sortedGroup = List<Map<String, dynamic>>.from(rawGroup)
      ..sort((a, b) => ((a['id'] as int?) ?? 0).compareTo((b['id'] as int?) ?? 0));
    final first = sortedGroup.first;
    final batchId = (first['batchId'] as String? ?? '').trim();
    final canExpand = s.expandOrderCardBreakdown;
    final isExpanded = _expandedBatches.contains(batchId);
    final showBreakout = !canExpand || isExpanded;

    double sumCashAmt = 0.0, sumCreditAmt = 0.0, sumDisc = 0.0, sumRo = 0.0;
    final Map<String, double> creditByDoc = {};
    bool anyCancelled = false;
    for (final r in sortedGroup) {
      final rowMth = (r['method'] as String? ?? '').trim();
      final rowAmt = (r['amount'] as num?)?.toDouble() ?? 0.0;
      final isCred = rowMth == 'Credit Note' || rowMth == 'Debit Note';
      if (isCred) {
        final absCred = rowAmt.abs();
        sumCreditAmt += absCred;
        final docKey = _historyDocLabel(r, isVendor);
        creditByDoc[docKey] = (creditByDoc[docKey] ?? 0.0) + absCred;
      } else {
        sumCashAmt += rowAmt;
      }
      sumDisc += (r['discount'] as num?)?.toDouble() ?? 0.0;
      sumRo += (r['roundOff'] as num?)?.toDouble() ?? 0.0;
      if ((r['isCancelled'] as int? ?? 0) == 1) anyCancelled = true;
    }

    final bool isCreditOnly = sumCashAmt.abs() <= 0.0001 && sumCreditAmt > 0.0001;
    final bool hasAnyCredit = sumCreditAmt > 0.0001;
    final isRef = !isCreditOnly && sumCashAmt < 0;
    final isDiscOnly = sumCashAmt.abs() <= 0.0001 && sumCreditAmt <= 0.0001 && sumDisc > 0.0001;
    final col = isDiscOnly
        ? Colors.teal
        : (isCreditOnly
            ? (bodySmallColor ?? cs.onSurface)
            : (isVendor ? (isRef ? Colors.green : Colors.redAccent) : (isRef ? Colors.orange : Colors.green)));
    final cust = (first['customerName'] as String? ?? '').trim();
    final tm = _fmtTm(first['paidAt'] ?? '', first['baseDate'] ?? '');
    final dt = _fmtDt(first['paidAt'] ?? '', first['baseDate'] ?? '');
    final dateTail = s.showPaymentHistoryTime && tm.isNotEmpty ? '$dt  |  $tm' : dt;
    final uniqueDocLabels = sortedGroup.map((r) => _historyDocLabel(r, isVendor)).toSet();
    final uniqueDocCount = uniqueDocLabels.length;
    final docWord = isVendor ? (uniqueDocCount == 1 ? 'PO' : 'POs') : (uniqueDocCount == 1 ? 'invoice' : 'invoices');
    final heroAmt = isDiscOnly
        ? 'Disc ${formatMoney(sumDisc)}'
        : (isCreditOnly
            ? formatMoney(0)
            : '${isVendor ? (isRef ? '+' : '-') : (isRef ? '-' : '+')}${formatMoney(sumCashAmt, absolute: true)}');

    final realMethods = sortedGroup
        .map((r) => (r['method'] as String? ?? '').trim())
        .where((m) => m.isNotEmpty && m != 'Credit Note' && m != 'Debit Note')
        .toSet()
        .toList();
    final methodLabel = realMethods.isEmpty
        ? ''
        : (realMethods.length == 1 ? 'Method: ${realMethods.first}' : 'Method: ${realMethods.join(' + ')}');

    final references = sortedGroup
        .where((r) {
          final m = (r['method'] as String? ?? '').trim();
          return m != 'Credit Note' && m != 'Debit Note';
        })
        .map((r) => (r['referenceNo'] as String? ?? '').trim())
        .where((rf) => rf.isNotEmpty)
        .toSet()
        .toList();
    final combinedRef = references.join(', ');

    final attLogRow = sortedGroup.firstWhere(
      (r) => (_paymentAttCounts[r['id'] as int] ?? 0) > 0,
      orElse: () => first,
    );
    final int attLogId = attLogRow['id'] as int;
    final int attCount = _paymentAttCounts[attLogId] ?? 0;

    final creditNoteNumbers = sortedGroup
        .where((r) {
          final m = (r['method'] as String? ?? '').trim();
          return m == 'Credit Note' || m == 'Debit Note';
        })
        .map((r) => (r['referenceNo'] as String? ?? '').trim())
        .where((rf) => rf.isNotEmpty)
        .toSet()
        .toList();
    final String hintText = [...uniqueDocLabels, ...creditNoteNumbers].join(', ');
    final String batchSubtitle = isDiscOnly
        ? 'Discount ($uniqueDocCount $docWord)'
        : '${isRef ? 'Bulk Refund' : 'Bulk Pay'} ($uniqueDocCount $docWord)';

    return AppUI.accentCard(
      context,
      accentColor: anyCancelled ? Colors.redAccent : cs.primary,
      onTap: canExpand
          ? () => setState(() {
                if (isExpanded) {
                  _expandedBatches.remove(batchId);
                } else {
                  _expandedBatches.add(batchId);
                }
              })
          : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
            radius: 13.5,
            backgroundColor: col.withValues(alpha: 0.15),
            child: Icon(
              isDiscOnly ? Icons.discount_outlined : (isVendor ? (isRef ? Icons.undo : Icons.payment) : (isRef ? Icons.undo : Icons.payments)),
              color: col,
              size: 14.5,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cust.isEmpty ? 'Unknown' : cust, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                batchSubtitle,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: bodySmallColor),
              ),
              const SizedBox(height: 1),
              Text(
                dateTail,
                style: TextStyle(fontSize: 13, color: bodySmallColor),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          Text(heroAmt, style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col)),
          SizedBox(
            width: 28,
            height: 28,
            child: PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert, size: 18),
              tooltip: 'Options',
              onSelected: (v) {
                if (v == 'attachments') _openPaymentAttachments(attLogId, batchId.isNotEmpty ? 'Batch $batchId' : cust, cust);
                if (v == 'reverse_batch') _reverseLog(first, wholeBatch: batchId.isNotEmpty);
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'attachments',
                  child: Row(children: [
                    const Icon(Icons.attach_file, size: 17, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(attCount > 0 ? 'Attachments ($attCount)' : 'Attach Proof'),
                  ]),
                ),
                PopupMenuItem(
                  value: 'reverse_batch',
                  child: Row(children: [
                    const Icon(Icons.layers_clear_outlined, size: 17, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(batchId.isNotEmpty ? 'Reverse Batch ($batchId)' : 'Reverse Entry', style: const TextStyle(color: Colors.red)),
                  ]),
                ),
              ],
            ),
          ),
        ]),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: showBreakout
              ? Padding(
                  padding: EdgeInsets.only(top: s.isCompact ? 6 : 8),
                  child: AppUI.finSummaryBox(
                    context,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'BREAKOUT',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: cs.primary),
                            ),
                            if (canExpand)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Tap to hide', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: cs.primary)),
                                  Icon(Icons.keyboard_arrow_up, size: 15, color: cs.primary),
                                ],
                              ),
                          ],
                        ),
                      ),
                      Divider(height: 6, color: cs.outlineVariant.withValues(alpha: 0.5)),
                      ...(() {
                        final cashRows = sortedGroup.where((item) {
                          final m = (item['method'] as String? ?? '').trim();
                          return m != 'Credit Note' && m != 'Debit Note';
                        }).toList();
                        final creditRows = sortedGroup.where((item) {
                          final m = (item['method'] as String? ?? '').trim();
                          return m == 'Credit Note' || m == 'Debit Note';
                        }).toList();
                        final coveredDocs = cashRows.map((item) => _historyDocLabel(item, isVendor)).toSet();
                        final syntheticDocRows = <Map<String, dynamic>>[];
                        for (final cr in creditRows) {
                          final docKey = _historyDocLabel(cr, isVendor);
                          if (coveredDocs.add(docKey)) {
                            syntheticDocRows.add({
                              ...cr,
                              'amount': 0.0,
                              'method': '',
                              'referenceNo': '',
                              'discount': 0.0,
                              'roundOff': 0.0,
                              '_isSyntheticDoc': true,
                            });
                          }
                        }
                        return [...cashRows, ...syntheticDocRows, ...creditRows];
                      }()).map((item) {
                        final rowAmt = (item['amount'] as num?)?.toDouble() ?? 0.0;
                        final rowDisc = (item['discount'] as num?)?.toDouble() ?? 0.0;
                        final rowRo = (item['roundOff'] as num?)?.toDouble() ?? 0.0;
                        final rowCancelled = (item['isCancelled'] as int? ?? 0) == 1;
                        final rowMth = (item['method'] as String? ?? '').trim();
                        final rowRef = (item['referenceNo'] as String? ?? '').trim();
                        final isCreditRow = rowMth == 'Credit Note' || rowMth == 'Debit Note';
                        final docKey = _historyDocLabel(item, isVendor);

                        final String rowLabel;
                        if (isCreditRow) {
                          rowLabel = rowRef.isNotEmpty ? rowRef : (isVendor ? 'Debit Note Applied' : 'Credit Note Applied');
                        } else {
                          rowLabel = _historyDocLabel(item, isVendor, includeBillSuffix: true);
                        }

                        final copyDocNo = isCreditRow ? rowRef : docKey;
                        final double displayAmt = isCreditRow
                            ? rowAmt.abs()
                            : (rowAmt + (creditByDoc[docKey] ?? 0.0));
                        final String rowVal;
                        if (!isCreditRow && displayAmt.abs() <= 0.0001 && rowDisc > 0.0001) {
                          rowVal = 'Disc ${formatMoney(rowDisc)}';
                        } else if (isCreditRow) {
                          rowVal = '- ${formatMoney(displayAmt)}';
                        } else {
                          rowVal = formatMoney(displayAmt);
                        }

                        final extras = <String>[
                          if (!isCreditRow && realMethods.length > 1 && rowMth.isNotEmpty)
                            rowRef.isNotEmpty ? '$rowMth: $rowRef' : rowMth,
                          if (rowAmt.abs() > 0.0001 && rowDisc > 0.0001) 'Disc ${formatMoney(rowDisc)}',
                          if (rowRo.abs() > 0.005) '${rowRo > 0 ? '+' : '-'}${formatMoney(rowRo, absolute: true)} rnd',
                          if (rowCancelled) 'Cancelled',
                        ];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 5,
                                  runSpacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    AppUI.copyableInline(
                                      context,
                                      text: rowLabel,
                                      copyValue: copyDocNo,
                                      copyLabel: 'Document No.',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                    if (extras.isNotEmpty)
                                      Text(
                                        '(${extras.join(', ')})',
                                        style: TextStyle(fontSize: 10.5, color: rowCancelled ? Colors.redAccent : bodySmallColor),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(rowVal, style: kTabularStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        );
                      }),
                      if (hasAnyCredit) ...[
                        Divider(height: 8, color: cs.outlineVariant.withValues(alpha: 0.5)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isVendor ? 'Net Cash Paid:' : 'Net Cash Received:',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              heroAmt,
                              style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.bold, color: col),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.only(top: s.isCompact ? 6 : 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          hintText,
                          style: kTabularStyle.copyWith(fontSize: 11.5, color: bodySmallColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Breakout', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.primary)),
                      Icon(Icons.keyboard_arrow_down, size: 16, color: cs.primary),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (isRef) AppUI.tag(isVendor ? 'Vendor Refund' : 'Refund', col),
          if (!isDiscOnly && methodLabel.isNotEmpty)
            AppUI.tag(methodLabel, Colors.blueGrey),
          if (!isDiscOnly && sumDisc > 0.0001)
            AppUI.tag('Disc: ${formatMoney(sumDisc)}', Colors.blueGrey),
          if (sumRo < -0.005)
            AppUI.tag('Short: -${formatMoney(-sumRo)}', Colors.blueGrey),
          if (sumRo > 0.005)
            AppUI.tag('Over: +${formatMoney(sumRo)}', Colors.blueGrey),
          if (batchId.isNotEmpty) AppUI.copyableTag(context, 'Batch: $batchId', cs.primary, copyValue: batchId, copyLabel: 'Batch ID'),
          if (combinedRef.isNotEmpty) AppUI.copyableTag(context, 'Ref: $combinedRef', Colors.indigoAccent, copyValue: combinedRef, copyLabel: 'Reference No.'),
          if (attCount > 0)
            GestureDetector(
              onTap: () => _openPaymentAttachments(attLogId, 'Batch $batchId', cust),
              child: AppUI.tag('Proof: $attCount', Colors.teal),
            ),
          if (anyCancelled) AppUI.tag('Cancelled', Colors.redAccent),
        ]),
      ]),
    );
  }

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final isVendor = widget.ledgerType == 'Vendor Ledger (A/P)';
    final List<List<Map<String, dynamic>>> groupedRows = [];
    final Map<String, int> batchGroupIndex = {};
    for (final r in _rows) {
      final bId = (r['batchId'] as String? ?? '').trim();
      if (bId.isNotEmpty) {
        final idx = batchGroupIndex[bId];
        if (idx != null) {
          groupedRows[idx].add(r);
          continue;
        }
        batchGroupIndex[bId] = groupedRows.length;
      }
      groupedRows.add([r]);
    }
    return Scaffold(
      appBar: widget.isTab ? null : AppBar(title: const Text('Payment History')),
      body: Column(children: [
        if (_scopedOrderId != null || _scopedFallbackRentalId != null || _displayDocNumber != null) Container(width: double.infinity, margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, 0), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber.withValues(alpha: 0.45))), child: Row(children: [const Icon(Icons.link, size: 16, color: Colors.amber), const SizedBox(width: 8), Expanded(child: Text(_displayDocNumber != null ? 'Showing Payments for $_displayDocNumber' : 'Showing payments for ${isVendor ? 'PO' : 'Invoice'} #${_scopedOrderId ?? _scopedFallbackRentalId}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)))])),
        _SearchBar(
          controller: _searchCtrl,
          hint: isVendor ? 'Search vendor, bill, method, batch, or PO...' : 'Search customer, method, batch, or invoice...',
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: const ['All', 'Payment', 'Refund'],
          onFilterChanged: (v) { setState(() { _filterMode = v; _loading = true; }); _load(); },
        ),
        SizedBox(height: s.gapSm),
        if (_loading) Expanded(child: AppUI.skeletonListView(context)) else if (_rows.isEmpty) const Expanded(child: Center(child: Text('No payment history found.'))) else Expanded(child: RefreshIndicator(onRefresh: _load, child: ListView(padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 20), children: [
          Card(margin: EdgeInsets.only(bottom: s.gapSm), child: Padding(padding: s.cardPadding, child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isVendor ? 'Payments Sent' : 'Total Payments', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(isVendor ? _totalRefunds : _totalPayments), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isVendor ? 'Refunds Rcvd' : 'Total Refunds', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(isVendor ? _totalPayments : _totalRefunds), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.green : Colors.orange, fontSize: s.isCompact ? 15 : 16))])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(
                groupedRows.length < _rows.length ? '${groupedRows.length} entries • ${_rows.length} txn' : '${_rows.length} txn',
                style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              if (_totalDiscounts > 0.005)
                Text('Disc: ${formatMoney(_totalDiscounts)}', style: kTabularStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.teal)),
              if (_totalRoundOff.abs() > 0.005)
                Text(
                  'Round: ${_totalRoundOff > 0 ? '+' : '-'}${formatMoney(_totalRoundOff, absolute: true)}',
                  style: kTabularStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: _totalRoundOff > 0 ? Colors.teal : Colors.orange),
                ),
            ]),
          ]))),
          ...groupedRows.map((group) {
            final hasCreditRow = group.any((r) {
              final m = (r['method'] as String? ?? '').trim();
              return m == 'Credit Note' || m == 'Debit Note';
            });
            return (group.length > 1 || hasCreditRow)
                ? _buildBatchGroupCard(context, group, isVendor: isVendor)
                : _buildSingleHistoryCard(context, group.first, isVendor: isVendor);
          }),
        ]))),
      ]),
    );
  }
}

// =============================
// IX. ACCOUNTING & REPORTS
// =============================

// ========Financial Reports Screen========

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});
  @override State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  Map<String, dynamic> _plData = {}, _taxData = {};
  List<Map<String, dynamic>> _arAging = [];
  List<Map<String, dynamic>> _apAging = [];
  bool _loading = true;
  String _period = 'This Month';
  DateTime? _customStart, _customEnd;
  String _agingType = 'A/R (Customers)';

  @override void initState() { super.initState(); _load(); }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final initialRange = (_customStart != null && _customEnd != null)
        ? DateTimeRange(start: _customStart!, end: _customEnd!)
        : DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      initialDateRange: initialRange,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _period = 'Custom Range';
      _customStart = picked.start;
      _customEnd = picked.end;
    });
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return; setState(() => _loading = true);
    try {
      final pl = await DatabaseHelper.getProfitAndLoss(_period, customStart: _customStart, customEnd: _customEnd);
      final ar = await DatabaseHelper.getARAging();
      final ap = await DatabaseHelper.getAPAging();
      final tax = await DatabaseHelper.getTaxLiability(_period, customStart: _customStart, customEnd: _customEnd);
      if (!mounted) return; setState(() { _plData = pl; _arAging = ar; _apAging = ap; _taxData = tax; _loading = false; });
    } catch (e) { if (mounted) { setState(() => _loading = false); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading reports: $e'))); } }
  }

  Widget _customRangeBanner(BuildContext context) {
    if (_period != 'Custom Range' || _customStart == null || _customEnd == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return AppUI.accentCard(
      context,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      accentColor: cs.primary,
      tintColor: cs.primary,
      onTap: _pickCustomRange,
      child: Row(
        children: [
          Icon(Icons.date_range, size: 17, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Period: ${DatabaseHelper.formatDateFromDt(_customStart!)} – ${DatabaseHelper.formatDateFromDt(_customEnd!)}',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          Text('Change', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: cs.primary)),
        ],
      ),
    );
  }

  Widget _finRow(String l, double v, {bool bld = false, Color? c, double fs = 14}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(fontWeight: bld ? FontWeight.bold : null, fontSize: fs)), Text(formatMoney(v), style: TextStyle(fontWeight: bld ? FontWeight.bold : null, color: c ?? (v < 0 ? Colors.red : null), fontSize: fs))]));
  Widget _hdr(String t) => Padding(padding: const EdgeInsets.only(bottom: 8, top: 8), child: Text(t, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.primary)));

  Widget _buildPLTab(BuildContext context) {
    final s = AppProvider.of(context);
    final rev = (_plData['revenue'] as num?)?.toDouble() ?? 0.0;
    final rentalRev = (_plData['rentalRevenue'] as num?)?.toDouble() ?? rev;
    final salesRev = (_plData['salesRevenue'] as num?)?.toDouble() ?? 0.0;
    final pen = (_plData['penalties'] as num?)?.toDouble() ?? 0.0;
    final otherRev = (_plData['otherRevenue'] as num?)?.toDouble() ?? 0.0;
    final exp = (_plData['expenses'] as num?)?.toDouble() ?? 0.0;
    final vendorRentals = (_plData['vendorRentals'] as num?)?.toDouble() ?? 0.0;
    final disc = (_plData['discounts'] as num?)?.toDouble() ?? 0.0;
    final cn = (_plData['creditNotes'] as num?)?.toDouble() ?? 0.0;
    final dn = (_plData['debitNotes'] as num?)?.toDouble() ?? 0.0;
    final bd = (_plData['badDebt'] as num?)?.toDouble() ?? 0.0;
    final ro = (_plData['roundOff'] as num?)?.toDouble() ?? 0.0;
    final net = (_plData['net'] as num?)?.toDouble() ??
        ((rentalRev + salesRev + pen + otherRev + ro + dn) - exp - vendorRentals - disc - cn - bd);
    return ListView(padding: s.pagePadding, children: [
      _customRangeBanner(context),
      Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hdr(AppLocalizations.of(context).plIncomeStatement), const Divider(),
        _finRow(AppLocalizations.of(context).plRentalRevenue, rentalRev),
        if (salesRev > 0) _finRow(AppLocalizations.of(context).plDirectSalesRevenue, salesRev),
        _finRow(AppLocalizations.of(context).plDamagesPenalties, pen),
        if (otherRev > 0) _finRow(AppLocalizations.of(context).plOtherRevenue, otherRev),
        if (dn > 0.005) _finRow('Debit Notes (A/P)', dn),
        if (ro.abs() > 0.005) _finRow(AppLocalizations.of(context).plPaymentRoundOff, ro, c: ro >= 0 ? Colors.teal : Colors.orange),
        const Divider(height: 24), _hdr(AppLocalizations.of(context).plDeductionsExpenses),
        _finRow(AppLocalizations.of(context).plDiscountsGiven, -disc),
        if (cn > 0.005) _finRow('Credit Notes (A/R)', -cn),
        _finRow(AppLocalizations.of(context).plBadDebtWrittenOff, -bd),
        if (vendorRentals > 0) _finRow(AppLocalizations.of(context).plVendorEquipmentHire, -vendorRentals),
        _finRow(AppLocalizations.of(context).plOperationalExpenses, -exp),
        const Divider(height: 24, thickness: 2), _finRow(AppLocalizations.of(context).plNetProfitLoss, net, bld: true, c: net >= 0 ? Colors.green : Colors.red, fs: 16),
      ]))),
    ]);
  }

  Widget _buildAgingTab(BuildContext context) {
    final s = AppProvider.of(context);
    final isAP = _agingType == 'A/P (Suppliers)';
    final activeList = isAP ? _apAging : _arAging;

    double tCurrent = 0, t1_30 = 0, t31_60 = 0, t61_90 = 0, t90p = 0;
    for (var r in activeList) {
      tCurrent += (r['current'] as num?)?.toDouble() ?? 0.0;
      t1_30 += (r['1_30'] as num?)?.toDouble() ?? 0.0;
      t31_60 += (r['31_60'] as num?)?.toDouble() ?? 0.0;
      t61_90 += (r['61_90'] as num?)?.toDouble() ?? 0.0;
      t90p += (r['90_plus'] as num?)?.toDouble() ?? 0.0;
    }
    final total = tCurrent + t1_30 + t31_60 + t61_90 + t90p;

    return ListView(padding: s.pagePadding, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppUI.arApToggle(
          context,
          isAP: isAP,
          expand: true,
          arLabel: 'A/R (Customers)',
          apLabel: 'A/P (Suppliers)',
          onChanged: (ap) => setState(() => _agingType = ap ? 'A/P (Suppliers)' : 'A/R (Customers)'),
        ),
      ),
      Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hdr(isAP ? 'A/P Aging Summary (Payables)' : 'A/R Aging Summary (Receivables)'), const Divider(),
        _finRow('Current (Not Due)', tCurrent, c: Colors.teal),
        _finRow('1 - 30 Days', t1_30),
        _finRow('31 - 60 Days', t31_60),
        _finRow('61 - 90 Days', t61_90, c: Colors.orange),
        _finRow('90+ Days (High Risk)', t90p, c: Colors.redAccent),
        const Divider(height: 24, thickness: 2), _finRow('TOTAL OUTSTANDING', total, bld: true, c: isAP ? Colors.redAccent : Colors.green, fs: 16),
      ]))),
      SizedBox(height: s.gapMd), Text(isAP ? 'Supplier Breakdown' : 'Customer Breakdown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), SizedBox(height: s.gapSm),
      if (activeList.isEmpty) Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(isAP ? 'No A/P payables due.' : 'No A/R receivables due.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color))))
      else ...activeList.map((c) {
        final oldestDays = c['oldest_inv'] as int?;
        final hasDueDate = c['hasDueDate'] == true;
        final String statusText;
        Color? statusColor;
        if (oldestDays == null) {
          statusText = 'Current';
        } else if (oldestDays > 0) {
          statusText = hasDueDate
              ? 'Past due: $oldestDays day${oldestDays == 1 ? '' : 's'}'
              : 'Age: $oldestDays day${oldestDays == 1 ? '' : 's'}';
          statusColor = oldestDays > 60 ? Colors.redAccent : (hasDueDate ? Colors.orange : null);
        } else if (oldestDays == 0) {
          statusText = hasDueDate ? 'Current (Due today)' : 'Current (Today)';
          statusColor = Colors.teal;
        } else {
          final rem = -oldestDays;
          statusText = 'Current (Due in $rem day${rem == 1 ? '' : 's'})';
          statusColor = Colors.teal;
        }
        return Card(
          margin: EdgeInsets.only(bottom: s.gapSm),
          child: ListTile(
            title: Text(c['name'], style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5)),
            subtitle: Text(statusText, style: TextStyle(fontSize: 12, color: statusColor)),
            trailing: Text(formatMoney(c['total']), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isAP ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 14 : 15)),
          ),
        );
      })
    ]);
  }

  Widget _buildTaxTab(BuildContext context) {
    final s = AppProvider.of(context);
    final outputTax = (_taxData['collected'] as num?)?.toDouble() ?? 0.0;
    final outputBase = (_taxData['base'] as num?)?.toDouble() ?? 0.0;
    final inputTax = (_taxData['inputTax'] as num?)?.toDouble() ?? 0.0;
    final inputBase = (_taxData['inputBase'] as num?)?.toDouble() ?? 0.0;
    final netPayable = (_taxData['netPayable'] as num?)?.toDouble() ?? (outputTax - inputTax);
    final slabs = (_taxData['slabs'] as List<dynamic>?) ?? const [];
    final inputSlabs = (_taxData['inputSlabs'] as List<dynamic>?) ?? const [];

    final l10n = AppLocalizations.of(context);
    return ListView(padding: s.pagePadding, children: [
      _customRangeBanner(context),
      Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hdr(l10n.taxReportTitle), const Divider(),
        _finRow(l10n.taxOutputBase, outputBase),
        _finRow(l10n.taxOutputCollected, outputTax, c: Colors.blue),
        const SizedBox(height: 6),
        _finRow(l10n.taxInputBase, inputBase),
        _finRow(l10n.taxInputCredit, -inputTax, c: Colors.green),
        const Divider(height: 24, thickness: 2),
        _finRow(netPayable >= 0 ? l10n.taxNetPayable : l10n.taxNetCredit, netPayable.abs(), bld: true, c: netPayable >= 0 ? Colors.orange : Colors.green, fs: 16),
      ]))),
      if (slabs.isNotEmpty) ...[
        SizedBox(height: s.gapSm),
        Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _hdr(l10n.taxOutputBySlab), const Divider(),
          for (final slab in slabs)
            _finRow(
              '${(slab['type'] as String).toUpperCase()} ${(slab['rate'] as num).toDouble().toStringAsFixed(1)}% (Base: ${formatMoney((slab['base'] as num).toDouble())})',
              (slab['tax'] as num).toDouble(),
            ),
        ]))),
      ],
      if (inputSlabs.isNotEmpty) ...[
        SizedBox(height: s.gapSm),
        Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _hdr(l10n.taxInputBySlab), const Divider(),
          for (final slab in inputSlabs)
            _finRow(
              '${(slab['type'] as String).toUpperCase()} ${(slab['rate'] as num).toDouble().toStringAsFixed(1)}% (Base: ${formatMoney((slab['base'] as num).toDouble())})',
              (slab['tax'] as num).toDouble(),
              c: Colors.green,
            ),
        ]))),
      ],
    ]);
  }

  @override Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final appBarFg = Theme.of(context).appBarTheme.foregroundColor ?? cs.onSurface;
    const periodOptions = ['This Month', 'Last Month', 'This Financial Year', 'This Year', 'All Time', 'Custom Range'];
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(length: 4, child: Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(l10n.reportsTitle, overflow: TextOverflow.ellipsis),
        bottom: AppUI.pillTabBar(
          context,
          [Tab(text: l10n.tabProfitLoss), Tab(text: l10n.tabAgingSummary), Tab(text: l10n.tabTaxLiability), Tab(text: l10n.tabAssetRoi)],
          isScrollable: true,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: PopupMenuButton<String>(
                tooltip: 'Reporting Period',
                initialValue: _period,
                onSelected: (v) {
                  if (v == 'Custom Range') {
                    _pickCustomRange();
                  } else {
                    setState(() => _period = v);
                    _load();
                  }
                },
                itemBuilder: (_) => periodOptions
                    .map((val) => PopupMenuItem<String>(
                          value: val,
                          child: Row(
                            children: [
                              Icon(
                                val == _period ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 17,
                                color: val == _period ? cs.primary : null,
                              ),
                              const SizedBox(width: 8),
                              Text(val, style: TextStyle(fontWeight: val == _period ? FontWeight.w700 : FontWeight.normal)),
                            ],
                          ),
                        ))
                    .toList(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.85)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_month, color: cs.primary, size: 15),
                      const SizedBox(width: 5),
                      Text(
                        _period == 'This Financial Year' ? 'This FY' : _period,
                        style: TextStyle(color: appBarFg, fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.keyboard_arrow_down_rounded, color: appBarFg.withValues(alpha: 0.7), size: 16),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
      body: _loading
          ? AppUI.skeletonListView(context)
          : TabBarView(children: [_buildPLTab(context), _buildAgingTab(context), _buildTaxTab(context), const InventoryValuationScreen()]),
    ));
  }
}

// ========Inventory Valuation & ROI Screen========
class InventoryValuationScreen extends StatefulWidget {
  const InventoryValuationScreen({super.key});
  @override
  State<InventoryValuationScreen> createState() => _InventoryValuationScreenState();
}

class _InventoryValuationScreenState extends State<InventoryValuationScreen> {
  String _depreciationMethod = 'SLM';
  List<Map<String, dynamic>> _data = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final results = await DatabaseHelper.getInventoryValuationReport(method: _depreciationMethod);
    if (!mounted) return;
    setState(() {
      _data = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return AppUI.skeletonListView(context);
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;

    double totalInitialCost = 0;
    double totalBookValue = 0;
    for (var item in _data) {
      totalInitialCost += (item['initialCost'] as num).toDouble();
      totalBookValue += (item['bookValue'] as num).toDouble();
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.pagePadding.top, s.pagePadding.right, s.gapSm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Depreciation Method:', style: TextStyle(fontWeight: FontWeight.bold)),
              AppUI.pillToggle<String>(
                context,
                selected: _depreciationMethod,
                compact: true,
                onChanged: (val) {
                  setState(() => _depreciationMethod = val);
                  _load();
                },
                options: const [
                  (value: 'SLM', label: 'SLM', icon: null, activeColor: null, tooltip: 'Straight Line Method'),
                  (value: 'WDV', label: 'WDV', icon: null, activeColor: null, tooltip: 'Written Down Value'),
                ],
              ),
            ],
          ),
        ),

        AppUI.accentCard(
          context,
          margin: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, s.gapSm),
          accentColor: cs.primary,
          tintColor: cs.primary,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Net Book Value', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                    Text(formatMoney(totalBookValue, decimals: 0), style: kTabularStyle.copyWith(fontSize: 19, fontWeight: FontWeight.bold, color: cs.primary)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fleet Capital Cost', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                    Text(formatMoney(totalInitialCost, decimals: 0), style: kTabularStyle.copyWith(fontSize: 19, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: _data.isEmpty
              ? const Center(child: Text('No capital equipment with purchase prices found.'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: Scrollbar(
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, s.pagePadding.bottom),
                      itemCount: _data.length,
                      itemBuilder: (ctx, i) {
                        final item = _data[i];
                        final roi = (item['roiPercentage'] as num).toDouble();
                        final units = item['units'] as int? ?? 1;
                        final unitCost = (item['unitCost'] as num?)?.toDouble() ?? 0.0;

                        return Card(
                          margin: EdgeInsets.only(bottom: s.gapSm),
                          child: Padding(
                            padding: s.cardPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item['name']} ($units × ${formatMoney(unitCost, decimals: 0)})',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AppUI.tag('ROI: ${roi.toStringAsFixed(1)}%', roi >= 100 ? Colors.green : Colors.amber[800]!),
                                  ],
                                ),
                                const Divider(),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _subStat('Book Value', formatMoney(item['bookValue'])),
                                    _subStat('Depreciation', formatMoney(item['accumulatedDepreciation'])),
                                    _subStat('Revenue', formatMoney(item['generatedRevenue'])),
                                  ],
                                ),
                                SizedBox(height: s.gapSm),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: (roi / 100).clamp(0, 1.0),
                                    backgroundColor: cs.outlineVariant,
                                    color: roi >= 100 ? Colors.green : cs.primary,
                                    minHeight: 6,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  roi >= 100 ? 'Asset has paid for itself!' : '${(100 - roi).clamp(0, 100).toStringAsFixed(0)}% more needed to break even.',
                                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Theme.of(context).textTheme.bodySmall?.color),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _subStat(String label, dynamic value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10.5, color: Colors.grey)),
        Text('$value', style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}

// ========Expense & Revenue Ledger Screen========
class ExpenseRevenueLedgerScreen extends StatefulWidget {
  const ExpenseRevenueLedgerScreen({super.key});
  @override
  State<ExpenseRevenueLedgerScreen> createState() => _ExpenseRevenueLedgerScreenState();
}

class _ExpenseRevenueLedgerScreenState extends State<ExpenseRevenueLedgerScreen> {
  List<Map<String, dynamic>> _entries = [];
  Map<int, int> _attachmentCounts = {};
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  double _totalExpense = 0.0, _totalRevenue = 0.0;
  double _cashBalance = 0.0, _bankBalance = 0.0;
  String _openingDate = '';
  int _fyStartMonth = 4;

  String _sortMode = 'Date (Newest)';
  String _filterMode = 'All'; // All, Expenses, Revenues, Transfers
  String _filterAccount = 'All'; // All, Cash, Bank
  String _filterCategory = '';
  String _filterVendor = '';
  String _filterDatePreset = 'All Time'; // All Time, This Month, Last Month, This FY, Custom
  DateTimeRange? _customDateRange;

  final List<String> _sortOptions = ['Date (Newest)', 'Date (Oldest)', 'Highest Amount'];

  static const List<String> _defaultExpenseCategories = [
    'Fuel & Transport', 'Repairs & Maintenance', 'Warehouse Rent',
    'Utilities', 'Payroll', 'Advertising', 'Office Supplies', 'Other Expense'
  ];
  static const List<String> _defaultRevenueCategories = [
    'Retired Asset Sale', 'Consulting / Services', 'Sub-leasing',
    'Scrap Material', 'Sponsorship', 'Other Revenue'
  ];
  List<String> _expenseCategories = List<String>.from(_defaultExpenseCategories);
  List<String> _revenueCategories = List<String>.from(_defaultRevenueCategories);
  List<String> _savedVendors = [];

  int get _activeFilterCount {
    int c = 0;
    if (_filterMode != 'All') c++;
    if (_filterAccount != 'All') c++;
    if (_filterCategory.isNotEmpty) c++;
    if (_filterVendor.isNotEmpty) c++;
    if (_filterDatePreset != 'All Time') c++;
    return c;
  }

  List<String> _mergeCategories(List<String> defaults, List<String> saved, {String? extra}) {
    final deduped = <String, String>{};
    void addCat(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return;
      final norm = DatabaseHelper.normalizeCategory(t);
      final key = norm.toLowerCase();
      if (!deduped.containsKey(key) || (t == norm && deduped[key] != norm)) {
        deduped[key] = norm;
      }
    }
    for (final c in defaults) { addCat(c); }
    for (final c in saved) { addCat(c); }
    if (extra != null) addCat(extra);
    return deduped.values.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  DateTimeRange? _resolveDateFilterRange() {
    final now = DateTime.now();
    switch (_filterDatePreset) {
      case 'This Month':
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case 'Last Month':
        final prevMonth = DateTime(now.year, now.month - 1, 1);
        return DateTimeRange(
          start: prevMonth,
          end: DateTime(prevMonth.year, prevMonth.month + 1, 0),
        );
      case 'This FY':
        final fyYear = now.month >= _fyStartMonth ? now.year : now.year - 1;
        return DateTimeRange(
          start: DateTime(fyYear, _fyStartMonth, 1),
          end: DateTime(fyYear + 1, _fyStartMonth, 0),
        );
      case 'Custom':
        return _customDateRange;
      default:
        return null;
    }
  }

  String _acctLabel(String acct) => acct.toLowerCase() == 'bank' ? 'Bank' : 'Cash';

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final rawData = await DatabaseHelper.getExpenses(search: _searchCtrl.text);
    final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('expense');
    final savedExpCats = await DatabaseHelper.getExpenseCategories(type: 'Expense');
    final savedRevCats = await DatabaseHelper.getExpenseCategories(type: 'Revenue');
    final vendors = await DatabaseHelper.getExpenseVendors();
    final balances = await DatabaseHelper.getCashBankBalances();
    final biz = await DatabaseHelper.getBusinessInfo();
    final fyMonth = (biz['fyStartMonth'] as int?) ?? 4;
    final mergedExpCats = _mergeCategories(_defaultExpenseCategories, savedExpCats);
    final mergedRevCats = _mergeCategories(_defaultRevenueCategories, savedRevCats);
    List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(rawData);

    // Filter by type
    if (_filterMode == 'Expenses') {
      data = data.where((e) => (e['type'] as String? ?? 'Expense') == 'Expense').toList();
    } else if (_filterMode == 'Revenues') {
      data = data.where((e) => (e['type'] as String? ?? 'Expense') == 'Revenue').toList();
    } else if (_filterMode == 'Transfers') {
      data = data.where((e) => (e['type'] as String? ?? 'Expense') == 'Transfer').toList();
    }

    // Filter by account
    if (_filterAccount != 'All') {
      final target = _filterAccount.toLowerCase();
      data = data.where((e) {
        final t = (e['type'] as String? ?? 'Expense');
        final fromA = DatabaseHelper.normalizeAccountType(
          (e['accountType'] as String?) ?? '',
          fallbackMethod: (e['paymentMethod'] as String?) ?? '',
        );
        if (t == 'Transfer') {
          final toA = ((e['toAccountType'] as String?) ?? '').toLowerCase();
          return fromA == target || toA == target;
        }
        return fromA == target;
      }).toList();
    }

    // Filter by category
    if (_filterCategory.isNotEmpty) {
      final target = DatabaseHelper.normalizeCategory(_filterCategory).toLowerCase();
      data = data.where((e) =>
          DatabaseHelper.normalizeCategory((e['category'] as String?) ?? '').toLowerCase() == target).toList();
    }

    // Filter by vendor / source
    if (_filterVendor.isNotEmpty) {
      final target = DatabaseHelper.normalizeCategory(_filterVendor).toLowerCase();
      data = data.where((e) =>
          DatabaseHelper.normalizeCategory((e['vendor'] as String?) ?? '').toLowerCase() == target).toList();
    }

    // Filter by date range
    final range = _resolveDateFilterRange();
    if (range != null) {
      final startDay = DateTime(range.start.year, range.start.month, range.start.day);
      final endDay = DateTime(range.end.year, range.end.month, range.end.day);
      data = data.where((e) {
        final dt = DateTime.tryParse((e['date'] as String?) ?? '');
        if (dt == null) return false;
        final d = DateTime(dt.year, dt.month, dt.day);
        return !d.isBefore(startDay) && !d.isAfter(endDay);
      }).toList();
    }

    if (_sortMode == 'Date (Newest)') {
      data.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    } else if (_sortMode == 'Date (Oldest)') {
      data.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
    } else if (_sortMode == 'Highest Amount') {
      data.sort((a, b) => (b['amount'] as num).compareTo(a['amount'] as num));
    }

    double tRev = 0.0, tExp = 0.0;
    for (final row in data) {
      final type = (row['type'] as String? ?? 'Expense');
      if (type == 'Transfer') continue; // Transfers do not affect Revenue or Expense totals
      final amt = (row['amount'] as num).toDouble();
      if (type == 'Revenue') {
        tRev += amt;
      } else if ((row['isReimbursement'] as int? ?? 0) == 1) {
        tExp -= amt;
      } else {
        tExp += amt;
      }
    }

    if (!mounted) return;
    setState(() {
      _entries = data;
      _attachmentCounts = attCounts;
      _totalRevenue = tRev;
      _totalExpense = tExp;
      _cashBalance = (balances['cash'] as num?)?.toDouble() ?? 0.0;
      _bankBalance = (balances['bank'] as num?)?.toDouble() ?? 0.0;
      _openingDate = (balances['openingDate'] as String?) ?? '';
      _fyStartMonth = fyMonth;
      _expenseCategories = mergedExpCats;
      _revenueCategories = mergedRevCats;
      _savedVendors = vendors;
    });
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _showFilterSheet() async {
    String tmpType = _filterMode;
    String tmpAcct = _filterAccount;
    String tmpCat = _filterCategory;
    String tmpVendor = _filterVendor;
    String tmpDatePreset = _filterDatePreset;
    DateTimeRange? tmpCustomRange = _customDateRange;
    final allCats = _mergeCategories(_expenseCategories, _revenueCategories);
    final cs = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppLocalizations.of(ctx).filterEntries, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () => setSt(() {
                          tmpType = 'All';
                          tmpAcct = 'All';
                          tmpCat = '';
                          tmpVendor = '';
                          tmpDatePreset = 'All Time';
                          tmpCustomRange = null;
                        }),
                        child: Text(AppLocalizations.of(ctx).filterReset),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(ctx).filterEntryType, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ['All', 'Expenses', 'Revenues', 'Transfers'].map((t) {
                      final l10n = AppLocalizations.of(ctx);
                      final lbl = t == 'Expenses' ? l10n.filterExpenses : t == 'Revenues' ? l10n.filterRevenues : t == 'Transfers' ? l10n.filterTransfers : l10n.filterAll;
                      return ChoiceChip(
                        label: Text(lbl),
                        selected: tmpType == t,
                        onSelected: (_) => setSt(() => tmpType = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(ctx).filterAccount, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ['All', 'Cash', 'Bank'].map((a) {
                      final l10n = AppLocalizations.of(ctx);
                      final lbl = a == 'Cash' ? l10n.filterCash : a == 'Bank' ? l10n.filterBank : l10n.filterAll;
                      return ChoiceChip(
                        label: Text(lbl),
                        selected: tmpAcct == a,
                        onSelected: (_) => setSt(() => tmpAcct = a),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(ctx).filterDateRange, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: ['All Time', 'This Month', 'Last Month', 'This FY', 'Custom'].map((p) {
                      final l10n = AppLocalizations.of(ctx);
                      final pLbl = p == 'All Time' ? l10n.filterAllTime : p == 'This Month' ? l10n.filterThisMonth : p == 'Last Month' ? l10n.filterLastMonth : p == 'This FY' ? l10n.filterThisFy : l10n.filterCustom;
                      return ChoiceChip(
                      label: Text(p == 'Custom' && tmpCustomRange != null
                          ? '${DatabaseHelper.formatDateFromDt(tmpCustomRange!.start)} – ${DatabaseHelper.formatDateFromDt(tmpCustomRange!.end)}'
                          : pLbl),
                      selected: tmpDatePreset == p,
                      onSelected: (_) async {
                        if (p == 'Custom') {
                          final picked = await showDateRangePicker(
                            context: ctx,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                            initialDateRange: tmpCustomRange,
                          );
                          if (picked != null) {
                            setSt(() {
                              tmpDatePreset = 'Custom';
                              tmpCustomRange = picked;
                            });
                          }
                        } else {
                          setSt(() => tmpDatePreset = p);
                        }
                      },
                    );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.label_outline, size: 20),
                    title: Text(tmpCat.isEmpty ? '${AppLocalizations.of(ctx).filterCategory}: ${AppLocalizations.of(ctx).filterAll}' : '${AppLocalizations.of(ctx).filterCategory}: $tmpCat'),
                    trailing: tmpCat.isEmpty
                        ? const Icon(Icons.chevron_right)
                        : IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setSt(() => tmpCat = '')),
                    onTap: () async {
                      final picked = await AppUI.showSearchablePicker<String>(
                        context: ctx,
                        title: 'Filter by Category',
                        searchHint: 'Search category...',
                        items: allCats,
                        filter: (c, q) => q.trim().isEmpty || c.toLowerCase().contains(q.trim().toLowerCase()),
                        itemBuilder: (c) => ListTile(
                          leading: Icon(Icons.label_outline, size: 20, color: c == tmpCat ? cs.primary : null),
                          title: Text(c, style: TextStyle(fontWeight: c == tmpCat ? FontWeight.bold : FontWeight.w500)),
                          trailing: c == tmpCat ? Icon(Icons.check, size: 18, color: cs.primary) : null,
                        ),
                      );
                      if (picked != null) setSt(() => tmpCat = picked);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.storefront_outlined, size: 20),
                    title: Text(tmpVendor.isEmpty ? '${AppLocalizations.of(ctx).filterVendorSource}: ${AppLocalizations.of(ctx).filterAll}' : '${AppLocalizations.of(ctx).filterVendorSource}: $tmpVendor'),
                    trailing: tmpVendor.isEmpty
                        ? const Icon(Icons.chevron_right)
                        : IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => setSt(() => tmpVendor = '')),
                    onTap: () async {
                      final picked = await AppUI.showSearchablePicker<String>(
                        context: ctx,
                        title: 'Filter by Supplier / Source',
                        searchHint: 'Search supplier or source...',
                        items: _savedVendors,
                        filter: (v, q) => q.trim().isEmpty || v.toLowerCase().contains(q.trim().toLowerCase()),
                        itemBuilder: (v) => ListTile(
                          leading: Icon(Icons.storefront_outlined, size: 20, color: v == tmpVendor ? cs.primary : null),
                          title: Text(v, style: TextStyle(fontWeight: v == tmpVendor ? FontWeight.bold : FontWeight.w500)),
                          trailing: v == tmpVendor ? Icon(Icons.check, size: 18, color: cs.primary) : null,
                        ),
                      );
                      if (picked != null) setSt(() => tmpVendor = picked);
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(AppLocalizations.of(ctx).filterApply),
                      onPressed: () {
                        setState(() {
                          _filterMode = tmpType;
                          _filterAccount = tmpAcct;
                          _filterCategory = tmpCat;
                          _filterVendor = tmpVendor;
                          _filterDatePreset = tmpDatePreset;
                          _customDateRange = tmpCustomRange;
                        });
                        Navigator.pop(ctx);
                        _load();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEntryDialog({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final amtC = TextEditingController(text: isEdit ? ((existing['amount'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2) : '');
    final noteC = TextEditingController(text: existing?['notes'] as String? ?? '');
    String vendor = (existing?['vendor'] as String? ?? '').trim();
    final rawType = ((existing?['type'] as String?) ?? 'Expense');
    String entryType = rawType == 'Revenue'
        ? 'Revenue'
        : (rawType == 'Transfer' ? 'Transfer' : 'Expense');
    final methodOptions = availablePaymentMethods(
      entryType == 'Transfer' ? null : (existing?['paymentMethod'] as String?),
    );
    String cat = (existing?['category'] as String? ?? '').trim();
    if (cat.isEmpty && entryType != 'Transfer') {
      cat = entryType == 'Expense' ? _expenseCategories.first : _revenueCategories.first;
    }
    String meth = (existing?['paymentMethod'] as String? ?? '').trim();
    if (!methodOptions.contains(meth)) meth = methodOptions.first;
    String accountType = DatabaseHelper.normalizeAccountType(
      (existing?['accountType'] as String?) ?? '',
      fallbackMethod: meth,
    );
    String toAccountType = ((existing?['toAccountType'] as String?) ?? '').trim().toLowerCase();
    if (toAccountType != 'cash' && toAccountType != 'bank') {
      toAccountType = accountType == 'cash' ? 'bank' : 'cash';
    }
    bool isReimbursement = (existing?['isReimbursement'] as int? ?? 0) == 1;
    DateTime dt = DateTime.tryParse(existing?['date'] as String? ?? '') ?? DateTime.now();
    final stagedFiles = <({String name, Uint8List bytes})>[];
    int existingAttCount = isEdit ? (_attachmentCounts[existing['id'] as int] ?? 0) : 0;
    bool attChanged = false;

    await AppUI.showFormDialog(context,
      title: isEdit ? 'Edit Ledger Entry' : 'Log Ledger Entry',
      onSave: () async {
        final dateIso = DatabaseHelper.isoDate(dt);
        final parsedAmt = double.parse(amtC.text);
        final effectiveCat = entryType == 'Transfer'
            ? '${_acctLabel(accountType)} → ${_acctLabel(toAccountType)}'
            : cat;
        if (isEdit) {
          await DatabaseHelper.updateExpenseRevenue(
            existing['id'] as int,
            dateIso,
            entryType,
            effectiveCat,
            parsedAmt,
            entryType == 'Transfer' ? 'Transfer' : meth,
            entryType == 'Transfer' ? '' : vendor.trim(),
            noteC.text.trim(),
            accountType: accountType,
            toAccountType: entryType == 'Transfer' ? toAccountType : '',
            isReimbursement: (entryType == 'Expense' && isReimbursement) ? 1 : 0,
          );
        } else {
          final expId = await DatabaseHelper.insertExpenseRevenue(
            dateIso,
            entryType,
            effectiveCat,
            parsedAmt,
            entryType == 'Transfer' ? 'Transfer' : meth,
            entryType == 'Transfer' ? '' : vendor.trim(),
            noteC.text.trim(),
            accountType: accountType,
            toAccountType: entryType == 'Transfer' ? toAccountType : '',
            isReimbursement: (entryType == 'Expense' && isReimbursement) ? 1 : 0,
          );
          for (final f in stagedFiles) {
            try {
              await DatabaseHelper.saveVerifiedAttachment(
                entityType: 'expense',
                entityId: expId,
                originalName: f.name,
                bytes: f.bytes,
              );
            } catch (_) {}
          }
        }
        _load();
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) {
          final isTransfer = entryType == 'Transfer';
          final baseCats = entryType == 'Expense' ? _expenseCategories : _revenueCategories;
          final catItems = _mergeCategories(
            entryType == 'Expense' ? _defaultExpenseCategories : _defaultRevenueCategories,
            baseCats,
            extra: cat,
          );
          final selectedKey = DatabaseHelper.normalizeCategory(cat).toLowerCase();
          final cs = Theme.of(ctx).colorScheme;
          return Column(children: [
            AppUI.pillToggle<String>(
              ctx,
              selected: entryType,
              expand: true,
              onChanged: (val) {
                setSt(() {
                  entryType = val;
                  if (entryType == 'Transfer') {
                    toAccountType = accountType == 'cash' ? 'bank' : 'cash';
                    isReimbursement = false;
                  } else {
                    final targetList = entryType == 'Expense' ? _expenseCategories : _revenueCategories;
                    final normCat = DatabaseHelper.normalizeCategory(cat).toLowerCase();
                    final match = targetList.cast<String?>().firstWhere(
                      (c) => DatabaseHelper.normalizeCategory(c!).toLowerCase() == normCat,
                      orElse: () => null,
                    );
                    cat = match ?? (entryType == 'Expense' ? _defaultExpenseCategories.first : _defaultRevenueCategories.first);
                    if (entryType != 'Expense') isReimbursement = false;
                  }
                });
              },
              options: const [
                (value: 'Expense', label: 'Expense', icon: Icons.outbox, activeColor: Colors.redAccent, tooltip: null),
                (value: 'Revenue', label: 'Revenue', icon: Icons.move_to_inbox, activeColor: Colors.green, tooltip: null),
                (value: 'Transfer', label: 'Transfer', icon: Icons.swap_horiz, activeColor: Colors.blueAccent, tooltip: null),
              ],
            ),
            const SizedBox(height: 16),
            AppUI.buildTextField(
              controller: amtC,
              label: 'Amount ($curr) *',
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final p = double.tryParse(v?.trim() ?? '');
                return (p == null || p <= 0) ? 'Enter amount > 0' : null;
              },
            ),
            if (isTransfer) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Transfer Direction', style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 6),
              AppUI.pillToggle<String>(
                ctx,
                selected: accountType,
                expand: true,
                onChanged: (v) => setSt(() {
                  accountType = v;
                  toAccountType = v == 'cash' ? 'bank' : 'cash';
                }),
                options: const [
                  (value: 'cash', label: 'Cash → Bank', icon: Icons.account_balance_outlined, activeColor: Colors.blueAccent, tooltip: null),
                  (value: 'bank', label: 'Bank → Cash', icon: Icons.payments_outlined, activeColor: Colors.blueAccent, tooltip: null),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Moves money between Cash & Bank without affecting Profit & Loss.',
                style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color),
              ),
              const SizedBox(height: 12),
            ] else ...[
              InkWell(
                onTap: () async {
                  final picked = await AppUI.showSearchablePicker<String>(
                    context: ctx,
                    title: 'Select or Create $entryType Category',
                    searchHint: 'Search or type new category...',
                    items: catItems,
                    filter: (c, q) {
                      final rawQ = q.trim();
                      if (rawQ.isEmpty) return true;
                      final normQ = DatabaseHelper.normalizeCategory(rawQ).toLowerCase();
                      return c.toLowerCase().contains(normQ) || c.toLowerCase().contains(rawQ.toLowerCase());
                    },
                    exactMatch: (c, q) {
                      if (q.trim().isEmpty) return false;
                      return DatabaseHelper.normalizeCategory(c).toLowerCase() ==
                          DatabaseHelper.normalizeCategory(q).toLowerCase();
                    },
                    createValue: (q) => q.trim().isEmpty ? null : DatabaseHelper.normalizeCategory(q),
                    createLabel: (q) => 'Create "${DatabaseHelper.normalizeCategory(q)}"',
                    itemBuilder: (c) {
                      final isSel = DatabaseHelper.normalizeCategory(c).toLowerCase() == selectedKey;
                      return ListTile(
                        leading: Icon(Icons.label_outline, size: 20, color: isSel ? cs.primary : null),
                        title: Text(c, style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.w500)),
                        trailing: isSel ? Icon(Icons.check, size: 18, color: cs.primary) : null,
                      );
                    },
                  );
                  if (picked != null) {
                    setSt(() => cat = DatabaseHelper.normalizeCategory(picked));
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: AppUI.inputDecoration('Category', i: Icons.label_outline).copyWith(
                    suffixIcon: const Icon(Icons.arrow_drop_down),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(fontSize: 15, color: Theme.of(ctx).colorScheme.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: meth,
                      decoration: AppUI.inputDecoration('Method'),
                      items: methodOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setSt(() {
                        meth = v ?? meth;
                        accountType = DatabaseHelper.inferAccountType(meth);
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('acct_$accountType'),
                      initialValue: accountType,
                      decoration: AppUI.inputDecoration('Account'),
                      items: const [
                        DropdownMenuItem(value: 'cash', child: Text('Cash')),
                        DropdownMenuItem(value: 'bank', child: Text('Bank')),
                      ],
                      onChanged: (v) => setSt(() => accountType = v ?? accountType),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final vendorItems = <String>{
                    ..._savedVendors,
                    if (vendor.trim().isNotEmpty) vendor.trim(),
                  }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
                  final vKey = DatabaseHelper.normalizeCategory(vendor).toLowerCase();
                  final picked = await AppUI.showSearchablePicker<String>(
                    context: ctx,
                    title: 'Select or Add Vendor / Source',
                    searchHint: 'Search or type supplier/source...',
                    items: vendorItems,
                    filter: (v, q) {
                      final rawQ = q.trim();
                      if (rawQ.isEmpty) return true;
                      final normQ = DatabaseHelper.normalizeCategory(rawQ).toLowerCase();
                      return v.toLowerCase().contains(normQ) || v.toLowerCase().contains(rawQ.toLowerCase());
                    },
                    exactMatch: (v, q) {
                      if (q.trim().isEmpty) return false;
                      return DatabaseHelper.normalizeCategory(v).toLowerCase() ==
                          DatabaseHelper.normalizeCategory(q).toLowerCase();
                    },
                    createValue: (q) => q.trim().isEmpty ? null : DatabaseHelper.normalizeCategory(q),
                    createLabel: (q) => 'Use "${DatabaseHelper.normalizeCategory(q)}"',
                    itemBuilder: (v) {
                      final isSel = vKey.isNotEmpty && DatabaseHelper.normalizeCategory(v).toLowerCase() == vKey;
                      return ListTile(
                        leading: Icon(Icons.storefront_outlined, size: 20, color: isSel ? cs.primary : null),
                        title: Text(v, style: TextStyle(fontWeight: isSel ? FontWeight.bold : FontWeight.w500)),
                        trailing: isSel ? Icon(Icons.check, size: 18, color: cs.primary) : null,
                      );
                    },
                  );
                  if (picked != null) {
                    setSt(() => vendor = DatabaseHelper.normalizeCategory(picked));
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: AppUI.inputDecoration('Supplier / Source (Opt.)', i: Icons.storefront_outlined).copyWith(
                    suffixIcon: vendor.isEmpty
                        ? const Icon(Icons.arrow_drop_down)
                        : IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => setSt(() => vendor = ''),
                          ),
                  ),
                  child: Text(
                    vendor.isEmpty ? 'Select or add...' : vendor,
                    style: TextStyle(
                      fontSize: 15,
                      color: vendor.isEmpty
                          ? Theme.of(ctx).textTheme.bodySmall?.color
                          : Theme.of(ctx).colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Date: ${DatabaseHelper.formatDateFromDt(dt)}'),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final p = await AppUI.pickDateWithCurrentTime(ctx, dt, lastDate: DateTime.now());
                if (p != null) setSt(() => dt = p);
              },
            ),
            if (!isEdit)
              AppUI.buildStagedAttachmentsRow(
                ctx,
                attachments: stagedFiles,
                emptyLabel: 'Attach Receipt / PDF',
                onAdd: () async {
                  final added = await AppUI.pickStagedAttachments();
                  if (added.isNotEmpty) setSt(() => stagedFiles.addAll(added));
                },
                onRemove: (i) => setSt(() => stagedFiles.removeAt(i)),
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: Text(existingAttCount > 0 ? 'Manage Documents ($existingAttCount)' : 'Attach Receipt / PDF'),
                  onPressed: () async {
                    final expId = existing['id'] as int;
                    await AttachmentSheet.show(
                      ctx,
                      entityType: 'expense',
                      entityId: expId,
                      title: 'Receipts — ${isTransfer ? 'Transfer' : cat}',
                    );
                    final counts = await DatabaseHelper.getAttachmentCountsByEntity('expense');
                    attChanged = true;
                    setSt(() => existingAttCount = counts[expId] ?? 0);
                  },
                ),
              ),
          ]);
        }),
        const SizedBox(height: 8),
        AppUI.buildNotesField(controller: noteC, label: AppLocalizations.of(context).orderLabelNotes),
      ],
    );
    AppUI.disposeAfterDialog([amtC, noteC]);
    if (attChanged && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final netCashflow = _totalRevenue - _totalExpense;
    final filterCount = _activeFilterCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense & Revenue'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: filterCount > 0,
              label: Text('$filterCount'),
              child: const Icon(Icons.tune),
            ),
            tooltip: 'Filter entries',
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: 'Search category, supplier or notes...',
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          sortValue: _sortMode,
          sortOptions: _sortOptions,
          onSortChanged: (v) { setState(() => _sortMode = v); _load(); },
        ),
        Card(
          margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Revenues', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                          const SizedBox(height: 2),
                          Text(formatMoney(_totalRevenue), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13.5)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Expenses', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                          const SizedBox(height: 2),
                          Text(formatMoney(_totalExpense), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13.5)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${_entries.length} txn', style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                        const SizedBox(height: 2),
                        Text(
                          '${netCashflow >= 0 ? '+' : ''}${formatMoney(netCashflow)}',
                          style: kTabularStyle.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: netCashflow >= 0 ? Colors.green : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.payments_outlined, size: 15, color: cs.primary),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Cash: ${formatMoney(_cashBalance)}',
                              overflow: TextOverflow.ellipsis,
                              style: kTabularStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.account_balance_outlined, size: 15, color: cs.primary),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Bank: ${formatMoney(_bankBalance)}',
                              overflow: TextOverflow.ellipsis,
                              style: kTabularStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_openingDate.isNotEmpty)
                      Tooltip(
                        message: 'Balances calculated from ${DatabaseHelper.formatDateString(_openingDate)}',
                        child: Icon(Icons.info_outline, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _entries.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(AppLocalizations.of(context).expNoRecordsFound),
                      if (filterCount > 0) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.clear_all),
                          label: Text(AppLocalizations.of(context).expClearFilters),
                          onPressed: () {
                            setState(() {
                              _filterMode = 'All';
                              _filterAccount = 'All';
                              _filterCategory = '';
                              _filterVendor = '';
                              _filterDatePreset = 'All Time';
                              _customDateRange = null;
                            });
                            _load();
                          },
                        ),
                      ],
                    ],
                  ),
                )
              : ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
            itemCount: _entries.length,
            itemBuilder: (_, i) {
              final e = _entries[i];
              final expId = e['id'] as int;
              final attCount = _attachmentCounts[expId] ?? 0;
              final amount = (e['amount'] as num).toDouble();
              final vendor = (e['vendor'] as String? ?? '').trim();
              final rawType = (e['type'] as String? ?? 'Expense');
              final isRev = rawType == 'Revenue';
              final isTransfer = rawType == 'Transfer';
              final isReimb = !isRev && !isTransfer && (e['isReimbursement'] as int? ?? 0) == 1;
              final col = isTransfer
                  ? Colors.blueAccent
                  : ((isRev || isReimb) ? Colors.green : Colors.redAccent);
              final mth = (e['paymentMethod'] as String? ?? '').trim();
              final fromAcct = DatabaseHelper.normalizeAccountType(
                (e['accountType'] as String?) ?? '',
                fallbackMethod: mth,
              );
              final toAcct = ((e['toAccountType'] as String?) ?? '').trim().toLowerCase();

              final tagType = isTransfer
                  ? 'Transfer'
                  : (isReimb ? 'Reimbursement' : (isRev ? 'Revenue' : 'Expense'));

              return Card(
                margin: EdgeInsets.only(bottom: s.gapSm),
                child: Padding(
                  padding: s.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 13.5,
                            backgroundColor: col.withValues(alpha: 0.15),
                            child: Icon(
                              isTransfer
                                  ? Icons.swap_horiz
                                  : (isReimb ? Icons.undo : (isRev ? Icons.move_to_inbox : Icons.outbox)),
                              color: col,
                              size: 14.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(e['category'], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${isTransfer ? '' : ((isRev || isReimb) ? '+' : '- ')}${formatMoney(amount)}',
                            style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col, fontSize: 14),
                          ),
                          const SizedBox(width: 2),
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 19),
                              padding: EdgeInsets.zero,
                              tooltip: 'Options',
                              onSelected: (val) async {
                                if (val == 'edit') {
                                  await _showEntryDialog(existing: e);
                                } else if (val == 'rename_cat') {
                                  final oldCat = (e['category'] as String? ?? '').trim();
                                  final catType = isRev ? 'Revenue' : 'Expense';
                                  final newCatC = TextEditingController(text: oldCat);
                                  final messenger = ScaffoldMessenger.of(context);
                                  await AppUI.showFormDialog(
                                    context,
                                    title: 'Rename / Merge Category',
                                    saveLabel: 'Apply',
                                    onSave: () async {
                                      final target = DatabaseHelper.normalizeCategory(newCatC.text);
                                      final updated = await DatabaseHelper.renameExpenseCategory(catType, oldCat, target);
                                      if (!mounted) return;
                                      await _load();
                                      if (!mounted) return;
                                      messenger.showSnackBar(
                                        SnackBar(content: Text('Updated $updated ${updated == 1 ? 'entry' : 'entries'} to "$target".')),
                                      );
                                    },
                                    children: [
                                      Text(
                                        'Rename "$oldCat" or type an existing $catType category name to merge entries cleanly.',
                                        style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color),
                                      ),
                                      const SizedBox(height: 12),
                                      AppUI.buildTextField(
                                        controller: newCatC,
                                        label: 'Category Name *',
                                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                                      ),
                                    ],
                                  );
                                  AppUI.disposeAfterDialog([newCatC]);
                                } else if (val == 'attachments') {
                                  await AttachmentSheet.show(context, entityType: 'expense', entityId: expId, title: 'Receipts — ${e['category']}');
                                  _load();
                                } else if (val == 'delete') {
                                  final ok = await _confirmDialog(
                                    context,
                                    title: 'Delete Entry',
                                    message: 'Delete this ${isTransfer ? 'transfer' : (isRev ? 'revenue' : 'expense')} entry (${formatMoney(amount)}) and its attached receipts?',
                                    confirmLabel: 'Delete',
                                  );
                                  if (ok) {
                                    await DatabaseHelper.deleteExpense(expId);
                                    if (mounted) _load();
                                  }
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                                if (!isTransfer)
                                  const PopupMenuItem(value: 'rename_cat', child: Row(children: [Icon(Icons.drive_file_rename_outline, size: 18), SizedBox(width: 8), Text('Rename / Merge Category')])),
                                PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Attachments ($attCount)' : 'Attachments')])),
                                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.redAccent))])),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${DatabaseHelper.formatDateString(e['date'])}${vendor.isNotEmpty ? ' • $vendor' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color),
                      ),
                      if (((e['notes'] as String?) ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Note: ${e['notes']}', style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Theme.of(context).textTheme.bodySmall?.color)),
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          AppUI.tag(tagType, col),
                          if (isTransfer)
                            AppUI.tag('${_acctLabel(fromAcct)} → ${_acctLabel(toAcct)}', Colors.blueGrey)
                          else if (mth.isNotEmpty)
                            AppUI.tag('Method: $mth', Colors.blueGrey),
                          if (attCount > 0)
                            GestureDetector(
                              onTap: () async {
                                await AttachmentSheet.show(context, entityType: 'expense', entityId: expId, title: 'Receipts — ${e['category']}');
                                _load();
                              },
                              child: AppUI.tag('Receipts: $attCount', Colors.teal),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEntryDialog(),
        tooltip: 'Log Entry',
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ========Losses & Bad Debt Screen========
class LossesAndBadDebtScreen extends StatefulWidget {
  const LossesAndBadDebtScreen({super.key});
  @override
  State<LossesAndBadDebtScreen> createState() => _LossesAndBadDebtScreenState();
}

class _LossesAndBadDebtScreenState extends State<LossesAndBadDebtScreen> {
  List<RentalGroup> _allBadDebts = [];
  List<RentalGroup> _badDebts = [];
  List<Map<String, dynamic>> _allRecoveries = [];
  List<Map<String, dynamic>> _recoveries = [];
  Map<int, int> _orderAttCounts = {};
  Map<int, int> _logAttCounts = {};
  final Set<int> _expandedOrderIds = {};
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;
  String _filterType = 'All'; // All, Rental, Sale

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final all = groupRentalsByInvoice(await DatabaseHelper.getAllRentals());
    final recs = await DatabaseHelper.getBadDebtRecoveries();
    final orderAtts = await DatabaseHelper.getAttachmentCountsByEntity('order');
    final logAtts = await DatabaseHelper.getAttachmentCountsByEntity('payment_log');
    _allBadDebts = all.where((g) => g.badDebt > 0).toList();
    _allRecoveries = recs;
    _orderAttCounts = orderAtts;
    _logAttCounts = logAtts;
    _applyFilter();
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _applyFilter);
  }

  void _applyFilter() {
    List<RentalGroup> filteredDebt = List.from(_allBadDebts);
    List<Map<String, dynamic>> filteredRec = List.from(_allRecoveries);
    final q = _searchCtrl.text.trim().toLowerCase();

    if (_filterType == 'Rental') {
      filteredDebt = filteredDebt.where((g) => !g.isSale).toList();
      filteredRec = filteredRec.where((r) => ((r['orderType'] as String?) ?? 'rental').toLowerCase() != 'sale').toList();
    } else if (_filterType == 'Sale') {
      filteredDebt = filteredDebt.where((g) => g.isSale).toList();
      filteredRec = filteredRec.where((r) => ((r['orderType'] as String?) ?? 'rental').toLowerCase() == 'sale').toList();
    }

    if (q.isNotEmpty) {
      filteredDebt = filteredDebt.where((g) {
        return g.contractor.toLowerCase().contains(q) ||
            (g.orderId?.toString() ?? '').contains(q) ||
            g.proformaNumber.toLowerCase().contains(q) ||
            g.invoiceNumber.toLowerCase().contains(q) ||
            g.customerRefNo.toLowerCase().contains(q);
      }).toList();
      filteredRec = filteredRec.where((r) {
        return ((r['contractor'] as String?) ?? '').toLowerCase().contains(q) ||
            ((r['invoiceNumber'] as String?) ?? '').toLowerCase().contains(q) ||
            ((r['proformaNumber'] as String?) ?? '').toLowerCase().contains(q) ||
            ((r['customerRefNo'] as String?) ?? '').toLowerCase().contains(q) ||
            ((r['referenceNo'] as String?) ?? '').toLowerCase().contains(q) ||
            ((r['method'] as String?) ?? '').toLowerCase().contains(q);
      }).toList();
    }
    _applySort(filteredDebt, _sortMode);

    if (_sortMode == 'Date (Oldest)') {
      filteredRec.sort((a, b) => ((a['paidAt'] as String?) ?? '').compareTo((b['paidAt'] as String?) ?? ''));
    } else if (_sortMode == 'Highest Balance') {
      filteredRec.sort((a, b) => ((b['amount'] as num?)?.toDouble() ?? 0.0).compareTo((a['amount'] as num?)?.toDouble() ?? 0.0));
    } else {
      filteredRec.sort((a, b) => ((b['paidAt'] as String?) ?? '').compareTo((a['paidAt'] as String?) ?? ''));
    }

    if (!mounted) return;
    setState(() {
      _badDebts = filteredDebt;
      _recoveries = filteredRec;
    });
  }

  double _recoveredForGroup(RentalGroup g) {
    double sum = 0.0;
    for (final r in _allRecoveries) {
      final matchOrder = g.orderId != null && r['orderId'] == g.orderId;
      final matchFallback = g.orderId == null && g.items.isNotEmpty && r['fallbackRentalId'] == g.items.first['id'];
      if (matchOrder || matchFallback) {
        sum += (r['amount'] as num?)?.toDouble() ?? 0.0;
      }
    }
    return sum;
  }

  void _copyTag(String value, String label) {
    if (value.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: value.trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label: ${value.trim()}'), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _recoverFunds(RentalGroup group) async {
    final payC = TextEditingController(text: group.badDebt.toStringAsFixed(2));
    final refC = TextEditingController();
    final methodOptions = availablePaymentMethods();
    String method = methodOptions.first;
    DateTime recoveryDate = DateTime.now();
    final stagedAttachments = <({String name, Uint8List bytes})>[];
    bool saved = false;
    int attSaved = 0;
    final messenger = ScaffoldMessenger.of(context);

    await AppUI.showFormDialog(
      context,
      title: 'Recover Bad Debt',
      saveLabel: 'Record Recovery',
      onSave: () async {
        final amount = double.parse(payC.text);
        final logId = await DatabaseHelper.recoverBadDebt(
          group.items.first['id'] as int,
          amount,
          method,
          paidAt: DatabaseHelper.isoDate(recoveryDate),
          referenceNo: refC.text.trim(),
        );
        for (final f in stagedAttachments) {
          try {
            await DatabaseHelper.saveVerifiedAttachment(
              entityType: 'payment_log',
              entityId: logId,
              originalName: f.name,
              bytes: f.bytes,
            );
            attSaved++;
          } catch (e) {
            debugPrint('Failed to save bad debt recovery proof ${f.name}: $e');
          }
        }
        saved = true;
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(AppLocalizations.of(ctx).badDebtDialogCaption),
          const SizedBox(height: 12),
          Text('Remaining written off: ${formatMoney(group.badDebt)}', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          AppUI.buildTextField(
            controller: payC,
            label: 'Amount Recovered ($curr)',
            type: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final val = double.tryParse(v ?? '');
              if (val == null || val <= 0) return 'Invalid amount';
              if (val > group.badDebt + 0.01) return 'Cannot exceed written off amount';
              return null;
            },
          ),
          AppUI.buildMethodDateRow(
            ctx,
            method: method,
            methodOptions: methodOptions,
            onMethodChanged: (v) => setSt(() => method = v),
            payDate: recoveryDate,
            onDateChanged: (p) => setSt(() => recoveryDate = p),
          ),
          const SizedBox(height: 12),
          AppUI.buildTextField(controller: refC, label: 'Ref / UTR / Cheque # (Opt.)'),
          AppUI.buildStagedAttachmentsRow(
            ctx,
            attachments: stagedAttachments,
            emptyLabel: 'Attach Payment Proof',
            onAdd: () async {
              final added = await AppUI.pickStagedAttachments();
              if (added.isNotEmpty) setSt(() => stagedAttachments.addAll(added));
            },
            onRemove: (i) => setSt(() => stagedAttachments.removeAt(i)),
          ),
        ])),
      ],
    );

    AppUI.disposeAfterDialog([payC, refC]);
    if (!saved || !mounted) return;
    _load();
    final attSuffix = attSaved > 0 ? ' ($attSaved proof${attSaved == 1 ? '' : 's'})' : '';
    messenger.showSnackBar(SnackBar(content: Text('Bad debt recovery recorded successfully$attSuffix.')));
  }

  Widget _buildWrittenOffTab(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final canExpand = s.expandOrderCardBreakdown;

    if (_badDebts.isEmpty) {
      return const Center(
        child: Text('No bad debt recorded. Awesome!', style: TextStyle(color: Colors.green, fontSize: 16)),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
      itemCount: _badDebts.length,
      itemBuilder: (_, i) {
        final g = _badDebts[i];
        final keyId = g.orderId ?? (g.items.isNotEmpty ? -(g.items.first['id'] as int) : -i);
        final isExpanded = !canExpand || _expandedOrderIds.contains(keyId);
        final docLabel = g.invoiceNumber.isNotEmpty
            ? g.invoiceNumber
            : (g.proformaNumber.isNotEmpty ? g.proformaNumber : (g.orderId != null ? 'ORD-${g.orderId}' : 'Order'));
        final useFinalPdf = g.invoiceNumber.isNotEmpty;
        final attCount = g.orderId != null ? (_orderAttCounts[g.orderId!] ?? 0) : 0;
        final recovered = _recoveredForGroup(g);
        final originalWriteOff = g.badDebt + recovered;
        final paidBefore = (g.advance - recovered).clamp(0.0, double.infinity);

        return AppUI.accentCard(
          context,
          accentColor: Colors.redAccent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: canExpand
                ? () => setState(() {
                      if (_expandedOrderIds.contains(keyId)) {
                        _expandedOrderIds.remove(keyId);
                      } else {
                        _expandedOrderIds.add(keyId);
                      }
                    })
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(g.contractor, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5)),
                          if (g.isSale) AppUI.tag('SALE', Colors.teal),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _copyTag(docLabel, 'Doc #'),
                      child: Text.rich(
                        TextSpan(
                          text: docLabel,
                          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12, fontWeight: FontWeight.w600),
                          children: [
                            if (g.customerRefNo.isNotEmpty)
                              TextSpan(
                                text: ' • PO: ${g.customerRefNo}',
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                          ],
                        ),
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      height: 26,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert, size: 18),
                        tooltip: 'Options',
                        onSelected: (v) async {
                          if (v == 'pdf' && g.orderId != null) {
                            await AppUI.openPdfDocument(
                              context,
                              buildPdf: (size) => useFinalPdf
                                  ? DatabaseHelper.generatePdfFinalInvoiceForOrder(g.orderId!, pageSize: size)
                                  : DatabaseHelper.generatePdfProformaForOrder(g.orderId!, pageSize: size),
                              previewTitle: useFinalPdf ? 'Invoice Preview ($docLabel)' : 'Proforma Preview ($docLabel)',
                              shareFilename: useFinalPdf ? 'final_invoice_order_${g.orderId}.pdf' : 'proforma_order_${g.orderId}.pdf',
                              loadingMessage: 'Generating PDF...',
                            );
                          } else if (v == 'call') {
                            await AppUI.callParty(context, phone1: g.phone, phone2: g.phone2, partyName: g.contractor);
                          } else if (v == 'attachments' && g.orderId != null) {
                            await AttachmentSheet.show(context, entityType: 'order', entityId: g.orderId!, title: 'Attachments — $docLabel');
                            if (mounted) _load();
                          } else if (v == 'profile') {
                            await AppUI.openPartyProfile(
                              context,
                              partyType: 'Customer',
                              partyId: g.customerId,
                              partyName: g.contractor,
                              onReturn: _load,
                            );
                          }
                        },
                        itemBuilder: (_) => [
                          if (g.orderId != null)
                            PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 17, color: cs.primary), const SizedBox(width: 8), Text(useFinalPdf ? 'Invoice PDF' : 'Proforma PDF', style: TextStyle(color: cs.primary))])),
                          if (g.phone.trim().isNotEmpty || g.phone2.trim().isNotEmpty)
                            const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 17, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                          if (g.orderId != null)
                            PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 17, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Attachments ($attCount)' : 'Attachments')])),
                          PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_outline, size: 17, color: cs.primary), const SizedBox(width: 8), Text('Customer Profile', style: TextStyle(color: cs.primary))])),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Out: ${DatabaseHelper.formatDateString(g.checkoutDate)}',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                    if (recovered > 0) AppUI.tag('Recovered: ${formatMoney(recovered)}', Colors.green),
                    if (attCount > 0) AppUI.tag('Docs: $attCount', Colors.teal),
                  ],
                ),
                if (canExpand && !isExpanded) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Breakdown', style: TextStyle(fontSize: 11.5, color: cs.primary, fontWeight: FontWeight.w600)),
                      Icon(Icons.expand_more, size: 16, color: cs.primary),
                    ],
                  ),
                ],
                if (isExpanded) ...[
                  Divider(height: s.isCompact ? 12 : 16),
                  AppUI.finRow('Original Bill:', formatMoney(g.grandTotal)),
                  if (paidBefore > 0) AppUI.finRow('Paid Before Write-Off:', '- ${formatMoney(paidBefore)}'),
                  if (recovered > 0) AppUI.finRow('Total Written Off:', formatMoney(originalWriteOff)),
                  if (recovered > 0) AppUI.finRow('Recovered to Date:', '- ${formatMoney(recovered)}', color: Colors.green),
                  if (canExpand)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('Tap to hide ▴', style: TextStyle(fontSize: 11, color: cs.primary)),
                      ),
                    ),
                ],
                const Divider(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Remaining Loss', style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color)),
                          Text(formatMoney(g.badDebt), style: kTabularStyle.copyWith(fontWeight: FontWeight.w700, color: Colors.redAccent, fontSize: 13.5)),
                        ],
                      ),
                    ),
                    AppUI.cardActionButton(
                      context,
                      icon: Icons.settings_backup_restore,
                      label: 'Recover Funds',
                      color: Colors.green,
                      onPressed: () => _recoverFunds(g),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecoveredTab(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);

    if (_recoveries.isEmpty) {
      return const Center(
        child: Text('No bad debt recoveries recorded yet.', style: TextStyle(fontSize: 14)),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
      itemCount: _recoveries.length,
      itemBuilder: (_, i) {
        final r = _recoveries[i];
        final logId = r['id'] as int;
        final amount = (r['amount'] as num?)?.toDouble() ?? 0.0;
        final contractor = (r['contractor'] as String? ?? 'Unknown').trim();
        final inv = (r['invoiceNumber'] as String? ?? '').trim();
        final pro = (r['proformaNumber'] as String? ?? '').trim();
        final custRef = (r['customerRefNo'] as String? ?? '').trim();
        final refNo = (r['referenceNo'] as String? ?? '').trim();
        final method = (r['method'] as String? ?? '').trim();
        final paidAt = (r['paidAt'] as String? ?? '').trim();
        final phone1 = (r['phone'] as String? ?? '').trim();
        final phone2 = (r['phone2'] as String? ?? '').trim();
        final customerId = r['customerId'] as int?;
        final attCount = _logAttCounts[logId] ?? 0;
        final docLabel = inv.isNotEmpty ? inv : (pro.isNotEmpty ? pro : (r['orderId'] != null ? 'ORD-${r['orderId']}' : 'Order'));

        return AppUI.accentCard(
          context,
          accentColor: Colors.green,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.green.withValues(alpha: 0.16),
                    child: const Icon(Icons.settings_backup_restore, color: Colors.green, size: 15),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contractor, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14 : 15)),
                        GestureDetector(
                          onTap: () => _copyTag(docLabel, 'Doc #'),
                          child: Text.rich(
                            TextSpan(
                              text: docLabel,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodySmall?.color),
                              children: [
                                if (custRef.isNotEmpty)
                                  TextSpan(text: ' • PO: $custRef', style: const TextStyle(fontWeight: FontWeight.w500)),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('+${formatMoney(amount)}', style: kTabularStyle.copyWith(fontWeight: FontWeight.w700, color: Colors.green)),
                  SizedBox(
                    width: 28,
                    height: 26,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert, size: 18),
                      tooltip: 'Options',
                      onSelected: (v) async {
                        if (v == 'attachments') {
                          await AttachmentSheet.show(context, entityType: 'payment_log', entityId: logId, title: 'Recovery Proof — $docLabel');
                          if (mounted) _load();
                        } else if (v == 'call') {
                          await AppUI.callParty(context, phone1: phone1, phone2: phone2, partyName: contractor);
                        } else if (v == 'profile') {
                          await AppUI.openPartyProfile(
                            context,
                            partyType: 'Customer',
                            partyId: customerId,
                            partyName: contractor,
                            onReturn: _load,
                          );
                        } else if (v == 'reverse') {
                          final ok = await _confirmDialog(
                            context,
                            title: 'Reverse Recovery',
                            message: 'Reverse this bad debt recovery (${formatMoney(amount)}) and restore it back to Written Off balance?',
                            confirmLabel: 'Reverse',
                          );
                          if (ok) {
                            await DatabaseHelper.reverseBadDebtRecovery(logId);
                            if (mounted) {
                              _load();
                              messenger.showSnackBar(const SnackBar(content: Text('Recovery reversed. Bad debt restored.')));
                            }
                          }
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 17, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Proof ($attCount)' : 'Attach Proof')])),
                        if (phone1.isNotEmpty || phone2.isNotEmpty)
                          const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 17, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                        PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_outline, size: 17, color: cs.primary), const SizedBox(width: 8), Text('Customer Profile', style: TextStyle(color: cs.primary))])),
                        const PopupMenuItem(value: 'reverse', child: Row(children: [Icon(Icons.undo, size: 17, color: Colors.redAccent), SizedBox(width: 8), Text('Reverse Recovery', style: TextStyle(color: Colors.redAccent))])),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                DatabaseHelper.formatDateString(paidAt),
                style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  AppUI.tag('Recovered', Colors.green),
                  if (method.isNotEmpty) AppUI.tag('Method: $method', Colors.blueGrey),
                  if (refNo.isNotEmpty)
                    GestureDetector(
                      onTap: () => _copyTag(refNo, 'Ref'),
                      child: AppUI.tag('Ref: $refNo', Colors.indigo),
                    ),
                  if (attCount > 0)
                    GestureDetector(
                      onTap: () async {
                        await AttachmentSheet.show(context, entityType: 'payment_log', entityId: logId, title: 'Recovery Proof — $docLabel');
                        if (mounted) _load();
                      },
                      child: AppUI.tag('Proof: $attCount', Colors.teal),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final double totalRemaining = _badDebts.fold(0.0, (sum, g) => sum + g.badDebt);
    final double totalRecovered = _recoveries.fold(0.0, (sum, r) => sum + ((r['amount'] as num?)?.toDouble() ?? 0.0));
    final double totalWrittenOff = totalRemaining + totalRecovered;
    final double netLoss = totalRemaining;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.badDebtTitle),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(s.isCompact ? 48 : 54),
            child: Padding(
              padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 6),
              child: AppUI.pillTabBar(
                context,
                [
                  Tab(text: '${l10n.badDebtTabWrittenOff} (${_badDebts.length})'),
                  Tab(text: '${l10n.badDebtTabRecovered} (${_recoveries.length})'),
                ],
              ),
            ),
          ),
        ),
        body: Column(children: [
          _SearchBar(
            controller: _searchCtrl,
            hint: 'Search customer, invoice, PO or ref...',
            onClear: () { _searchCtrl.clear(); _applyFilter(); },
            onChanged: _onSearch,
            filterValue: _filterType,
            filterOptions: const ['All', 'Rental', 'Sale'],
            onFilterChanged: (v) { setState(() => _filterType = v); _applyFilter(); },
            sortValue: _sortMode,
            sortOptions: kSortOptions,
            onSortChanged: (v) { setState(() => _sortMode = v); _applyFilter(); },
          ),
          Card(
            margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, s.gapSm),
            child: Padding(
              padding: s.cardPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.badDebtStatWrittenOff, style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                        const SizedBox(height: 2),
                        Text(formatMoney(totalWrittenOff), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13.5)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.badDebtStatRecovered, style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                        const SizedBox(height: 2),
                        Text(formatMoney(totalRecovered), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13.5)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(l10n.badDebtStatNetLoss, style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                      const SizedBox(height: 2),
                      Text(formatMoney(netLoss), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildWrittenOffTab(context),
                _buildRecoveredTab(context),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

const List<String> kSortOptions       = ['Date (Newest)', 'Date (Oldest)', 'Highest Balance'];
const List<String> kLedgerFilterOptions = ['All', 'Amount Due', 'Refund Due'];
const List<String> kTaxProfiles = [
  'No Tax',
  'India (GST)',
  'USA (Sales Tax)',
  'UK (VAT)',
  'Germany (VAT)',
  'UAE (VAT)',
  'Australia (GST)',
  'Canada (GST)',
  'Japan (Consumption Tax)',
  'China (VAT)',
  'Custom',
];

Map<String, dynamic> taxProfileDefaults(String profile) {
  switch (profile) {
    case 'India (GST)':
      return {'taxType': 'gst', 'taxRate': 18.0, 'taxMode': 'exclusive'};
    case 'USA (Sales Tax)':
      return {'taxType': 'sales', 'taxRate': 0.0, 'taxMode': 'exclusive'};
    case 'UK (VAT)':
      return {'taxType': 'vat', 'taxRate': 20.0, 'taxMode': 'exclusive'};
    case 'Germany (VAT)':
      return {'taxType': 'vat', 'taxRate': 19.0, 'taxMode': 'exclusive'};
    case 'UAE (VAT)':
      return {'taxType': 'vat', 'taxRate': 5.0, 'taxMode': 'exclusive'};
    case 'Australia (GST)':
      return {'taxType': 'gst', 'taxRate': 10.0, 'taxMode': 'exclusive'};
    case 'Canada (GST)':
      return {'taxType': 'gst', 'taxRate': 5.0, 'taxMode': 'exclusive'};
    case 'Japan (Consumption Tax)':
      return {'taxType': 'consumption', 'taxRate': 10.0, 'taxMode': 'exclusive'};
    case 'China (VAT)':
      return {'taxType': 'vat', 'taxRate': 13.0, 'taxMode': 'exclusive'};
    case 'No Tax':
      return {'taxType': 'none', 'taxRate': 0.0, 'taxMode': 'exclusive'};
    case 'Custom':
    default:
      return {'taxType': 'none', 'taxRate': 0.0, 'taxMode': 'exclusive'};
  }
}

// =================================================
// Shared Helper Widgets & Functions
// =================================================

Future<bool> _confirmDialog(BuildContext context, {required String title, required String message, String confirmLabel = 'Delete'}) async {
  final isDestructive = confirmLabel.toLowerCase().contains('delete') ||
      confirmLabel.toLowerCase().contains('cancel') ||
      confirmLabel.toLowerCase().contains('void') ||
      confirmLabel.toLowerCase().contains('reject') ||
      title.toLowerCase().contains('delete') ||
      title.toLowerCase().contains('cancel') ||
      title.toLowerCase().contains('void') ||
      title.toLowerCase().contains('reject');
  final result = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Row(
        children: [
          Icon(isDestructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded, color: isDestructive ? Colors.redAccent : Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: Text('Cancel', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color))),
        ElevatedButton(
          style: isDestructive ? ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white) : null,
          onPressed: () => Navigator.pop(d, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result == true;
}

Future<String?> pickPdfSize(BuildContext ctx) {
  final cs = Theme.of(ctx).colorScheme;
  final s = appSettingsNotifier;
  final l10n = AppLocalizations.of(ctx);
  return showDialog<String>(
    context: ctx,
    builder: (d) => Dialog(
      backgroundColor: Theme.of(ctx).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(s.isCompact ? 14 : 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.print_outlined, color: cs.primary),
                const SizedBox(width: 8),
                Text(l10n.pdfSelectPaperFormat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pop(d, 'A4'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.description_outlined, size: 32, color: cs.primary),
                          const SizedBox(height: 8),
                          Text(l10n.pdfA4Sheet, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(l10n.pdfFullPage, style: TextStyle(fontSize: 11, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.pop(d, '57mm'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.receipt_long_outlined, size: 32, color: cs.primary),
                          const SizedBox(height: 8),
                          Text(l10n.pdf57mmThermal, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(l10n.pdfPocketReceipt, style: TextStyle(fontSize: 11, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void _applySort(List<RentalGroup> list, String mode) {
  switch (mode) {
    case 'Date (Newest)':   list.sort((a, b) => b.checkoutDate.compareTo(a.checkoutDate)); break;
    case 'Date (Oldest)':   list.sort((a, b) => a.checkoutDate.compareTo(b.checkoutDate)); break;
    case 'Highest Balance': list.sort((a, b) => b.balance.compareTo(a.balance)); break;
  }
}

void _applyPOSort(List<Map<String, dynamic>> list, String mode) {
  switch (mode) {
    case 'Date (Newest)':
      list.sort((a, b) => (b['orderDate'] ?? '').toString().compareTo((a['orderDate'] ?? '').toString()));
      break;
    case 'Date (Oldest)':
      list.sort((a, b) => (a['orderDate'] ?? '').toString().compareTo((b['orderDate'] ?? '').toString()));
      break;
    case 'Highest Balance':
    case 'Highest Amount':
      list.sort((a, b) => DatabaseHelper.poBalance(b).compareTo(DatabaseHelper.poBalance(a)));
      break;
  }
}



class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon; final Color color; final String? subtitle; final VoidCallback? onTap;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color, this.subtitle, this.onTap});
  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final compact = s.isCompact;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null ? null : () { HapticFeedback.selectionClick(); onTap!(); },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 14, vertical: compact ? 10 : 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(compact ? 6 : 7),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: compact ? 17 : 19),
                  ),
                  if (onTap != null) Icon(Icons.arrow_outward_rounded, size: 14, color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.45)),
                ],
              ),
              SizedBox(height: compact ? 8 : 10),
              Text(label, style: TextStyle(fontSize: compact ? 11.5 : 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: kTabularStyle.copyWith(fontSize: compact ? 20 : 22, fontWeight: FontWeight.w800),
                        maxLines: 1,
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '($subtitle)',
                        style: TextStyle(fontSize: 10.5, color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.7)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final compact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () { HapticFeedback.selectionClick(); onTap(); },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: compact ? 6 : 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(compact ? 6 : 8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: compact ? 19 : 22, color: cs.primary),
              ),
              SizedBox(height: compact ? 4 : 6),
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: compact ? 12 : 13), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}

// ========Vendor Orders Manager Screen (Dedicated A/P)========
class VendorOrdersManagerScreen extends StatelessWidget {
  final int initialIndex;
  const VendorOrdersManagerScreen({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
    length: 2,
    initialIndex: initialIndex,
    child: Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Text(l10n.posAndBillsTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        bottom: AppUI.pillTabBar(
          context,
          [Tab(text: l10n.tabPurchaseOrder), Tab(text: l10n.tabVendorBill)],
        ),
      ),
      body: const TabBarView(
        children: [
          VendorOrdersScreen(isTab: true, isReceivedFilter: false),
          VendorOrdersScreen(isTab: true, isReceivedFilter: true),
        ],
      ),
    ),
  );
  }
}

// ========Credit & Debit Notes Screen (Unified A/R Credit Notes <-> A/P Debit Notes & Deduction Claims)========
class CreditDebitNotesScreen extends StatefulWidget {
  final String initialSide; // 'AR' or 'AP'
  const CreditDebitNotesScreen({super.key, this.initialSide = 'AR'});

  @override
  State<CreditDebitNotesScreen> createState() => _CreditDebitNotesScreenState();
}

class _CreditDebitNotesScreenState extends State<CreditDebitNotesScreen> {
  late String _side;
  List<Map<String, dynamic>> _allNotes = [];
  List<Map<String, dynamic>> _filtered = [];
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _filter = 'All Statuses';
  String _sort = 'Date: Newest First';

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide == 'AP' ? 'AP' : 'AR';
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final notes = await DatabaseHelper.getCreditDebitNotes(side: _side);
    if (!mounted) return;
    _allNotes = notes;
    _applySearch();
  }

  void _applySearch() {
    final q = _searchCtrl.text.trim().toLowerCase();
    final isAP = _side == 'AP';
    final openLabel = isAP ? 'Open Debit Only' : 'Open Credit Only';

    var res = _allNotes.where((n) {
      if (q.isNotEmpty) {
        final matchesQuery = ((n['noteNumber'] as String?) ?? '').toLowerCase().contains(q) ||
            ((n['partyName'] as String?) ?? '').toLowerCase().contains(q) ||
            ((n['sourceDocLabel'] as String?) ?? '').toLowerCase().contains(q) ||
            ((n['externalRefNo'] as String?) ?? '').toLowerCase().contains(q);
        if (!matchesQuery) return false;
      }

      final avail = (n['availableCredit'] as num?)?.toDouble() ?? 0.0;
      if (_filter == openLabel) {
        return avail > 0.01;
      } else if (_filter == 'Fully Applied Only') {
        return avail <= 0.01 && n['status'] == 'issued';
      }
      return true;
    }).toList();

    res.sort((a, b) {
      if (_sort == 'Date: Oldest First') {
        return (a['issueDate'] as String? ?? '').compareTo(b['issueDate'] as String? ?? '');
      } else if (_sort == 'Amount: High to Low') {
        return ((b['grandTotal'] as num?)?.toDouble() ?? 0.0).compareTo((a['grandTotal'] as num?)?.toDouble() ?? 0.0);
      } else if (_sort == 'Amount: Low to High') {
        return ((a['grandTotal'] as num?)?.toDouble() ?? 0.0).compareTo((b['grandTotal'] as num?)?.toDouble() ?? 0.0);
      } else if (_sort == 'Party Name') {
        return (a['partyName'] as String? ?? '').compareTo(b['partyName'] as String? ?? '');
      }
      return (b['issueDate'] as String? ?? '').compareTo(a['issueDate'] as String? ?? '');
    });

    if (!mounted) return;
    setState(() => _filtered = res);
  }

  Future<void> _showCreateDialog() async {
    final isAP = _side == 'AP';
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final status = await showDialog<String>(
      context: context,
      builder: (ctx) {
        Widget optionCard({
          required Color color,
          required IconData icon,
          required String title,
          required String subtitle,
          required String value,
        }) {
          return Card(
            margin: EdgeInsets.only(bottom: s.gapSm),
            color: color.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: color, width: 1),
            ),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white, size: 20)),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(subtitle, style: const TextStyle(fontSize: 11.5)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(ctx, value),
            ),
          );
        }

        return Dialog(
          backgroundColor: Theme.of(ctx).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: cs.outlineVariant, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.all(s.isCompact ? 14 : 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(isAP ? Icons.note_add_outlined : Icons.note_alt_outlined, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isAP ? AppLocalizations.of(ctx).cndnNewVendorDebit : AppLocalizations.of(ctx).cndnNewCustomerCredit, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Text(isAP ? 'Accounts Payable (A/P)' : 'Accounts Receivable (A/R)', style: TextStyle(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                        ],
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.close, size: 20), tooltip: AppLocalizations.of(ctx).closeLabel, onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const Divider(),
                SizedBox(height: s.gapSm),
                optionCard(
                  color: isAP ? Colors.orange : Colors.teal,
                  icon: Icons.check_circle_outline,
                  title: isAP ? AppLocalizations.of(ctx).cndnDebitNote : AppLocalizations.of(ctx).cndnCreditNote,
                  subtitle: isAP ? 'Issue a debit note against a received supplier bill' : 'Issue a credit note against a finalized customer invoice',
                  value: 'issued',
                ),
                optionCard(
                  color: Colors.deepOrange,
                  icon: Icons.hourglass_top_outlined,
                  title: AppLocalizations.of(ctx).cndnDeductionClaim,
                  subtitle: isAP ? 'Record a supplier claim for review' : 'Record a customer deduction claim for review',
                  value: 'pending',
                ),
              ],
            ),
          ),
        );
      },
    );
    if (status == null || !mounted) return;

    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NewCreditDebitNoteScreen(initialSide: _side, initialStatus: status)),
    );
    if (created == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAP = _side == 'AP';
    final s = AppProvider.of(context);
    final pending = _filtered.where((n) => n['status'] == 'pending').toList();
    final issued = _filtered.where((n) => n['status'] == 'issued').toList();
    final closed = _filtered.where((n) => n['status'] == 'rejected' || n['status'] == 'voided').toList();

    final filterOpts = ['All Statuses', isAP ? 'Open Debit Only' : 'Open Credit Only', 'Fully Applied Only'];
    final sortOpts = ['Date: Newest First', 'Date: Oldest First', 'Amount: High to Low', 'Amount: Low to High', 'Party Name'];

    return DefaultTabController(
      key: ValueKey('cndn_$_side'),
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text(isAP ? l10n.cndnDebitNotesTitle : l10n.cndnCreditNotesTitle, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Center(
                child: AppUI.arApToggle(
                  context,
                  isAP: isAP,
                  compact: true,
                  onChanged: (ap) {
                    setState(() {
                      _side = ap ? 'AP' : 'AR';
                      _filter = 'All Statuses';
                    });
                    _load();
                  },
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(s.isCompact ? 46 : 52),
            child: Padding(
              padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 6),
              child: AppUI.pillTabBar(
                context,
                [
                  Tab(text: '${l10n.cndnTabPending} (${pending.length})'),
                  Tab(text: '${l10n.cndnTabIssued} (${issued.length})'),
                  Tab(text: '${l10n.cndnTabVoidRej} (${closed.length})'),
                ],
                isScrollable: false,
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            _SearchBar(
              controller: _searchCtrl,
              hint: 'Search note #, party, invoice or ref...',
              filterValue: _filter,
              filterOptions: filterOpts,
              onFilterChanged: (v) {
                setState(() => _filter = v);
                _applySearch();
              },
              sortValue: _sort,
              sortOptions: sortOpts,
              onSortChanged: (v) {
                setState(() => _sort = v);
                _applySearch();
              },
              onClear: () {
                _searchCtrl.clear();
                _applySearch();
              },
              onChanged: (_) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 250), _applySearch);
              },
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _CreditDebitNoteListView(notes: pending, isAP: isAP, onReload: _load),
                  _CreditDebitNoteListView(notes: issued, isAP: isAP, onReload: _load),
                  _CreditDebitNoteListView(notes: closed, isAP: isAP, onReload: _load),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showCreateDialog,
          tooltip: isAP ? l10n.cndnNewVendorDebit : l10n.cndnNewCustomerCredit,
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _CreditDebitNoteDocTab extends StatefulWidget {
  final String side; // 'AR' or 'AP'
  const _CreditDebitNoteDocTab({required this.side});

  @override
  State<_CreditDebitNoteDocTab> createState() => _CreditDebitNoteDocTabState();
}

class _CreditDebitNoteDocTabState extends State<_CreditDebitNoteDocTab> {
  List<Map<String, dynamic>> _notes = [];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _CreditDebitNoteDocTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.side != widget.side) _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await DatabaseHelper.getCreditDebitNotes(side: widget.side);
    if (!mounted) return;
    setState(() => _notes = rows.where((n) => n['status'] != 'pending').toList());
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _notes
        : _notes.where((n) {
            return ((n['noteNumber'] as String?) ?? '').toLowerCase().contains(q) ||
                ((n['partyName'] as String?) ?? '').toLowerCase().contains(q) ||
                ((n['sourceDocLabel'] as String?) ?? '').toLowerCase().contains(q) ||
                ((n['allocatedTargetLabels'] as String?) ?? '').toLowerCase().contains(q) ||
                ((n['externalRefNo'] as String?) ?? '').toLowerCase().contains(q);
          }).toList();
    return Column(
      children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: 'Search ${widget.side == "AP" ? "debit" : "credit"} note # or party...',
          onClear: () => setState(() => _searchCtrl.clear()),
          onChanged: (_) => setState(() {}),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No ${widget.side == "AP" ? "debit" : "credit"} notes found.',
                    style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    AppProvider.of(context).pagePadding.left,
                    AppProvider.of(context).gapSm,
                    AppProvider.of(context).pagePadding.right,
                    16,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final n = filtered[i];
                    final isAP = widget.side == 'AP';
                    final noteId = n['id'] as int;
                    final status = (n['status'] as String? ?? 'issued');
                    final isVoid = status == 'voided' || status == 'rejected';
                    final noteNo = (n['noteNumber'] as String? ?? '').trim();
                    final partyName = (n['partyName'] as String? ?? '').trim();
                    final srcLabel = (n['sourceDocLabel'] as String? ?? '').trim();
                    final targetLabels = (n['allocatedTargetLabels'] as String? ?? '').trim();
                    final extRef = (n['externalRefNo'] as String? ?? '').trim();
                    final total = (n['grandTotal'] as num?)?.toDouble() ?? 0.0;
                    final alloc = (n['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
                    final avail = (n['availableCredit'] as num?)?.toDouble() ?? 0.0;
                    final attCount = (n['attachmentCount'] as int?) ?? 0;

                    final amountSummary = isVoid
                        ? 'Note: -${formatMoney(total)} | ${status.toUpperCase()}'
                        : (avail > 0.01
                            ? 'Note: -${formatMoney(total)} | Open: -${formatMoney(avail)}'
                            : 'Note: -${formatMoney(total)} | Applied: -${formatMoney(alloc)}');
                    final Color statusColor = isVoid
                        ? Colors.redAccent
                        : (avail > 0.01 ? Colors.blueGrey : Colors.green);
                    final String refLine = [
                      srcLabel,
                      if (targetLabels.isNotEmpty && targetLabels != srcLabel) 'Applied: $targetLabels',
                      if (extRef.isNotEmpty) extRef,
                    ].where((e) => e.isNotEmpty).join(' • ');

                    return AppUI.documentCard(
                      context,
                      icon: Icons.note_alt_outlined,
                      partyName: partyName.isEmpty ? (isAP ? 'Supplier' : 'Customer') : partyName,
                      docNumber: noteNo.isNotEmpty ? noteNo : status.toUpperCase(),
                      orderModeTag: isAP ? 'DN' : 'CN',
                      orderModeColor: Colors.blueGrey,
                      refNumber: refLine,
                      copyDocValue: noteNo.isNotEmpty ? noteNo : null,
                      copyRefValue: srcLabel.isNotEmpty ? srcLabel : null,
                      copyRefLabel: isAP ? 'Bill #' : 'Invoice #',
                      dateText: DatabaseHelper.formatDateString(n['issueDate'] as String?),
                      amountText: amountSummary,
                      amountColor: statusColor,
                      statusColor: statusColor,
                      isCancelled: isVoid,
                      attachmentCount: attCount,
                      partyType: isAP ? 'Supplier' : 'Customer',
                      onPdf: () => AppUI.openPdfDocument(
                        context,
                        buildPdf: (size) => DatabaseHelper.generatePdfCreditDebitNote(noteId, pageSize: size),
                        previewTitle: '${isAP ? "Debit Note" : "Credit Note"} (${noteNo.isNotEmpty ? noteNo : status.toUpperCase()})',
                        shareFilename: '${isAP ? "debit_note" : "credit_note"}_$noteId.pdf',
                        loadingMessage: 'Generating PDF...',
                      ),
                      onShare: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final size = await pickPdfSize(context);
                        if (size == null) return;
                        try {
                          final bytes = await DatabaseHelper.generatePdfCreditDebitNote(noteId, pageSize: size);
                          await Printing.sharePdf(
                            bytes: bytes,
                            filename: '${isAP ? "debit_note" : "credit_note"}_${noteNo.isNotEmpty ? noteNo : noteId}.pdf',
                          );
                        } catch (e) {
                          messenger.showSnackBar(SnackBar(content: Text('Failed to share PDF: $e')));
                        }
                      },
                      onAttachments: () async {
                        await AttachmentSheet.show(
                          context,
                          entityType: 'credit_debit_note',
                          entityId: noteId,
                          title: 'Proof — ${noteNo.isNotEmpty ? noteNo : status.toUpperCase()}',
                        );
                        if (mounted) _load();
                      },
                      onOpenLedger: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CreditDebitNotesScreen(initialSide: widget.side)),
                      ).then((_) => _load()),
                      onOpenParty: () => AppUI.openPartyProfile(
                        context,
                        partyType: isAP ? 'Supplier' : 'Customer',
                        partyId: n['partyId'] as int?,
                        partyName: partyName,
                        onReturn: _load,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CnDnLineDraft {
  final int? itemId;
  final TextEditingController nameC;
  final TextEditingController qtyC;
  final TextEditingController rateC;
  final TextEditingController taxRateC;
  final String taxCode;

  _CnDnLineDraft({
    this.itemId,
    required String name,
    required double qty,
    required double rate,
    required double taxRate,
    this.taxCode = '',
  })  : nameC = TextEditingController(text: name),
        qtyC = TextEditingController(text: qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toString()),
        rateC = TextEditingController(text: rate.toStringAsFixed(2)),
        taxRateC = TextEditingController(text: taxRate == taxRate.roundToDouble() ? taxRate.toStringAsFixed(0) : taxRate.toString());

  double get qty => double.tryParse(qtyC.text.trim()) ?? 0.0;
  double get rate => double.tryParse(rateC.text.trim()) ?? 0.0;
  double get taxRate => double.tryParse(taxRateC.text.trim()) ?? 0.0;

  void dispose() {
    nameC.dispose();
    qtyC.dispose();
    rateC.dispose();
    taxRateC.dispose();
  }
}

class _CnDnSourceDoc {
  final int id;
  final String label;
  final String partyName;
  final int? partyId;
  final String taxMode;
  final double defaultTaxRate;
  final List<Map<String, dynamic>> rawLines;

  const _CnDnSourceDoc({
    required this.id,
    required this.label,
    required this.partyName,
    this.partyId,
    required this.taxMode,
    required this.defaultTaxRate,
    required this.rawLines,
  });
}

/// Full-screen itemized Credit Note (A/R) / Debit Note (A/P) & Deduction Claim editor.
/// Mirrors NewCustomerOrderScreen & NewVendorOrderScreen using shared AppUI builders.
/// Notes are NEVER auto-allocated on issue — clearing happens inside Bulk Settle.
class NewCreditDebitNoteScreen extends StatefulWidget {
  final String initialSide;
  final String initialStatus;
  const NewCreditDebitNoteScreen({super.key, this.initialSide = 'AR', this.initialStatus = 'issued'});

  @override
  State<NewCreditDebitNoteScreen> createState() => _NewCreditDebitNoteScreenState();
}

class _NewCreditDebitNoteScreenState extends State<NewCreditDebitNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _extRefC = TextEditingController();
  final _notesC = TextEditingController();
  late String _side;
  late String _status;
  bool get _affectsTax => true;
  bool _isFormExpanded = true;
  bool _loading = true;
  bool _saving = false;
  DateTime _issueDate = DateTime.now();
  final _dateCtrl = TextEditingController();
  String _notePreviewNo = '';
  String _taxMode = 'exclusive';
  List<Map<String, dynamic>> _parties = [];
  int? _selectedPartyId;
  List<_CnDnSourceDoc> _sources = [];
  _CnDnSourceDoc? _selectedSrc;
  final List<_CnDnLineDraft> _lines = [];
  final List<({String name, Uint8List bytes})> _stagedFiles = [];

  bool get _isAP => _side == 'AP';
  bool get _isInclusive => _taxMode == 'inclusive';

  List<_CnDnSourceDoc> get _partySources => _selectedPartyId == null
      ? const []
      : _sources.where((src) => src.partyId == _selectedPartyId).toList();

  Future<void> _updateNotePreview(DateTime date) async {
    if (_status == 'pending') {
      if (mounted) setState(() => _notePreviewNo = 'Assigned on approval');
      return;
    }
    final next = await DatabaseHelper.peekNextCreditDebitNoteNumber(_side, date);
    if (mounted) setState(() => _notePreviewNo = next);
  }

  void _onPartySelected(int? partyId) {
    setState(() {
      _selectedPartyId = partyId;
      for (final line in _lines) {
        line.dispose();
      }
      _lines.clear();
      _selectedSrc = null;
    });
  }

  Widget _buildSourcePicker() {
    final cs = Theme.of(context).colorScheme;
    final availableSources = _partySources;
    return InkWell(
      onTap: availableSources.isEmpty
          ? null
          : () async {
              final picked = await AppUI.showSearchablePicker<_CnDnSourceDoc>(
                context: context,
                title: _isAP ? 'Select Source Supplier Bill' : 'Select Source Invoice',
                searchHint: 'Search doc #...',
                items: availableSources,
                filter: (doc, query) => query.trim().isEmpty || doc.label.toLowerCase().contains(query.trim().toLowerCase()),
                itemBuilder: (doc) => ListTile(
                  title: Text(doc.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${doc.rawLines.length} items • ${doc.taxMode} tax'),
                  trailing: doc.id == _selectedSrc?.id ? Icon(Icons.check, color: cs.primary) : null,
                ),
              );
              if (picked != null) {
                setState(() => _selectSource(picked));
              }
            },
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: AppUI.inputDecoration(
          _isAP ? 'Source Supplier Bill *' : 'Source Invoice *',
          i: Icons.receipt_outlined,
        ).copyWith(suffixIcon: const Icon(Icons.arrow_drop_down)),
        child: Text(
          _selectedSrc?.label ??
              (_selectedPartyId == null
                  ? (_isAP ? 'Select supplier first' : 'Select customer first')
                  : (availableSources.isEmpty ? 'No source documents' : 'Select...')),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide == 'AP' ? 'AP' : 'AR';
    _status = widget.initialStatus == 'pending' ? 'pending' : 'issued';
    _dateCtrl.text = DatabaseHelper.formatDateFromDt(_issueDate);
    _updateNotePreview(_issueDate);
    _loadSources();
  }

  @override
  void dispose() {
    _extRefC.dispose();
    _notesC.dispose();
    _dateCtrl.dispose();
    for (final l in _lines) { l.dispose(); }
    super.dispose();
  }

  Future<void> _loadSources() async {
    setState(() => _loading = true);
    final parties = _isAP ? await DatabaseHelper.getSuppliers() : await DatabaseHelper.getCustomers();
    final list = <_CnDnSourceDoc>[];
    if (_isAP) {
      final pos = await DatabaseHelper.getPurchaseOrders();
      for (final po in pos) {
        if ((po['isCancelled'] as int? ?? 0) == 1) continue;
        if ((po['isReceived'] as int? ?? 0) != 1) continue;
        final id = po['id'] as int;
        final bill = (po['billNumber'] as String? ?? '').trim();
        final poNo = (po['poNumber'] as String? ?? 'PO-$id').trim();
        final parsed = DatabaseHelper.parsePoItemsSummary(po);
        list.add(_CnDnSourceDoc(
          id: id,
          label: bill.isNotEmpty ? bill : poNo,
          partyName: (po['supplierName'] as String? ?? 'Supplier').trim(),
          partyId: po['supplierId'] as int?,
          taxMode: (po['taxMode'] as String? ?? 'exclusive').toLowerCase(),
          defaultTaxRate: 0.0,
          rawLines: parsed,
        ));
      }
    } else {
      final groups = groupRentalsByInvoice(await DatabaseHelper.getAllRentals());
      for (final g in groups) {
        if (g.orderId == null || g.isCancelled || g.invoiceNumber.isEmpty) continue;
        list.add(_CnDnSourceDoc(
          id: g.orderId!,
          label: g.invoiceNumber,
          partyName: g.contractor,
          partyId: g.customerId,
          taxMode: g.taxMode.toLowerCase(),
          defaultTaxRate: g.taxRate,
          rawLines: g.items,
        ));
      }
    }
    if (!mounted) return;
    setState(() {
      _parties = parties;
      _sources = list;
      _selectedPartyId = null;
      _selectedSrc = null;
      _loading = false;
    });
  }

  void _selectSource(_CnDnSourceDoc src) {
    for (final l in _lines) { l.dispose(); }
    _lines.clear();
    _selectedSrc = src;
    _selectedPartyId = src.partyId;
    _taxMode = src.taxMode == 'inclusive' ? 'inclusive' : 'exclusive';
    for (final raw in src.rawLines) {
      final name = ((raw['itemName'] ?? raw['name']) as String? ?? 'Item').trim();
      final qty = ((raw['receivedQty'] ?? raw['qty']) as num?)?.toDouble() ?? 1.0;
      final rate = ((raw['unitCost'] ?? raw['rentalRate']) as num?)?.toDouble() ?? 0.0;
      final tRate = (raw['taxRate'] as num?)?.toDouble() ?? src.defaultTaxRate;
      final tCode = (raw['taxCode'] as String? ?? '').trim();
      final itemId = raw['itemId'] as int?;
      _lines.add(_CnDnLineDraft(
        itemId: itemId,
        name: name,
        qty: qty > 0 ? qty : 1.0,
        rate: rate,
        taxRate: tRate,
        taxCode: tCode,
      ));
    }
  }

  ({double subtotal, double taxAmount, double grandTotal}) _computeTotals() {
    double sub = 0.0;
    double tax = 0.0;
    for (final l in _lines) {
      final base = l.qty * l.rate;
      if (base <= 0) continue;
      if (!_affectsTax || l.taxRate <= 0) {
        sub += base;
      } else if (_isInclusive) {
        final ex = base / (1 + l.taxRate / 100);
        sub += ex;
        tax += (base - ex);
      } else {
        sub += base;
        tax += base * (l.taxRate / 100);
      }
    }
    sub = double.parse(sub.toStringAsFixed(2));
    tax = double.parse(tax.toStringAsFixed(2));
    return (subtotal: sub, taxAmount: tax, grandTotal: double.parse((sub + tax).toStringAsFixed(2)));
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_selectedSrc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Select a source ${_isAP ? "Supplier Bill" : "Invoice"} first.')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? true)) return;
    final totals = _computeTotals();
    if (totals.grandTotal <= 0.009) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one line item with amount > 0.')),
      );
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final linePayloads = <Map<String, dynamic>>[];
      double weightedRate = 0.0;
      for (final l in _lines) {
        final base = l.qty * l.rate;
        if (base <= 0) continue;
        final double lTax;
        final double lTot;
        if (!_affectsTax || l.taxRate <= 0) {
          lTax = 0.0;
          lTot = base;
        } else if (_isInclusive) {
          final ex = base / (1 + l.taxRate / 100);
          lTax = base - ex;
          lTot = base;
        } else {
          lTax = base * (l.taxRate / 100);
          lTot = base + lTax;
        }
        if (l.taxRate > weightedRate) weightedRate = l.taxRate;
        linePayloads.add({
          'itemId': l.itemId,
          'itemName': l.nameC.text.trim().isEmpty ? 'Adjustment' : l.nameC.text.trim(),
          'qty': l.qty,
          'unitRate': l.rate,
          'taxRate': _affectsTax ? l.taxRate : 0.0,
          'taxAmount': double.parse(lTax.toStringAsFixed(2)),
          'taxCode': l.taxCode,
          'lineTotal': double.parse(lTot.toStringAsFixed(2)),
        });
      }

      // NO auto-allocation on issue — user clears CN/DN explicitly via Bulk Settle.
      final noteId = await DatabaseHelper.createCreditDebitNote(
        side: _side,
        sourceDocType: _isAP ? 'purchase_order' : 'order',
        sourceDocId: _selectedSrc!.id,
        partyId: _selectedSrc!.partyId,
        partyName: _selectedSrc!.partyName,
        issueDate: DatabaseHelper.isoDate(_issueDate),
        status: _status,
        externalRefNo: _extRefC.text.trim(),
        affectsTax: _affectsTax,
        subtotal: totals.subtotal,
        taxRate: _affectsTax ? weightedRate : 0.0,
        taxAmount: totals.taxAmount,
        grandTotalOverride: totals.grandTotal,
        autoAllocateCap: 0.0,
        lineItems: linePayloads,
        notes: _notesC.text.trim(),
      );

      for (final f in _stagedFiles) {
        try {
          await DatabaseHelper.saveVerifiedAttachment(
            entityType: 'credit_debit_note',
            entityId: noteId,
            originalName: f.name,
            bytes: f.bytes,
          );
        } catch (_) {}
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _status == 'pending'
                ? 'Deduction claim saved (pending review).'
                : '${_isAP ? "Debit Note" : "Credit Note"} issued (open). Apply it in Bulk Settle.',
          ),
        ),
      );
      nav.pop(true);
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Failed to save: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final totals = _computeTotals();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _status == 'pending'
              ? (_isAP ? 'New Supplier Claim (A/P)' : 'New Customer Claim (A/R)')
              : (_isAP ? 'New Debit Note (A/P)' : 'New Credit Note (A/R)'),
        ),
      ),
      body: _loading
          ? AppUI.skeletonListView(context)
          : _sources.isEmpty
              ? Center(
                  child: Padding(
                    padding: s.pagePadding,
                    child: Text(
                      _isAP
                          ? 'No received Supplier Bills found.\nReceive a PO first before creating a Debit Note.'
                          : 'No finalized Customer Invoices found.\nFinalize an invoice first before creating a Credit Note.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: AppUI.buildOrderEditorBody(
                    context: context,
                    detailsTitle: 'Note Details',
                    isFormExpanded: _isFormExpanded,
                    onToggleFormExpanded: () => setState(() => _isFormExpanded = !_isFormExpanded),
                    detailChildren: [
                      AppUI.buildPartyDateRow(
                        context: context,
                        partyLabel: _isAP ? 'Supplier' : 'Customer',
                        partyIcon: _isAP ? Icons.domain : Icons.person,
                        selectedPartyId: _selectedPartyId,
                        partyList: _parties,
                        filter: (party, query) {
                          final name = (party['name']?.toString() ?? '').toLowerCase();
                          final phone = party['phone']?.toString() ?? '';
                          final q = query.trim().toLowerCase();
                          return q.isEmpty || name.contains(q) || phone.contains(q);
                        },
                        itemBuilder: (party) => ListTile(
                          leading: CircleAvatar(child: Icon(_isAP ? Icons.domain : Icons.person, size: 20)),
                          title: Text(party['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text((party['phone']?.toString() ?? '').isEmpty ? 'No phone' : party['phone'].toString()),
                          trailing: const Icon(Icons.chevron_right, size: 16),
                        ),
                        onPartySelected: _onPartySelected,
                        selectedDate: _issueDate,
                        dateCtrl: _dateCtrl,
                        dateLabel: _isAP ? 'Debit Note Date' : 'Credit Note Date',
                        onDateSelected: (date) {
                          setState(() => _issueDate = date);
                          _updateNotePreview(date);
                        },
                      ),
                      SizedBox(height: s.gapSm),
                      AppUI.buildDocAndRefRow(
                        context,
                        docLabel: _isAP ? 'Debit Note No. (Auto)' : 'Credit Note No. (Auto)',
                        docPreview: _notePreviewNo,
                        docIcon: Icons.note_alt_outlined,
                        refLabel: _isAP ? 'Supplier CN / Ref' : 'Customer DN / Ref',
                        refController: _extRefC,
                      ),
                      SizedBox(height: s.gapSm),
                      Row(
                        children: [
                          Expanded(child: _buildSourcePicker()),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _taxMode,
                              isExpanded: true,
                              decoration: AppUI.inputDecoration('Tax Mode'),
                              items: const [
                                DropdownMenuItem(value: 'exclusive', child: Text('Exclusive', overflow: TextOverflow.ellipsis, maxLines: 1)),
                                DropdownMenuItem(value: 'inclusive', child: Text('Inclusive', overflow: TextOverflow.ellipsis, maxLines: 1)),
                              ],
                              onChanged: _selectedSrc == null ? null : (mode) {
                                if (mode != null) setState(() => _taxMode = mode);
                              },
                            ),
                          ),
                        ],
                      ),
                      AppUI.buildNotesField(controller: _notesC, label: AppLocalizations.of(context).orderLabelNotes),
                      SizedBox(height: s.gapSm),
                      AppUI.buildStagedAttachmentsRow(
                        context,
                        attachments: _stagedFiles,
                        emptyLabel: _isAP ? 'Attach DN / Proof' : 'Attach Customer DN / Proof',
                        onAdd: () async {
                          final added = await AppUI.pickStagedAttachments();
                          if (added.isNotEmpty) setState(() => _stagedFiles.addAll(added));
                        },
                        onRemove: (i) => setState(() => _stagedFiles.removeAt(i)),
                      ),
                    ],
                    itemsSectionTitle: '${_isAP ? 'Bill' : 'Invoice'} Items (${_lines.length})',
                    lineItemsList: Padding(
                      padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left, vertical: s.gapSm),
                      child: Column(
                        children: [
                          if (_lines.isEmpty)
                            Padding(
                              padding: EdgeInsets.all(s.gapMd),
                              child: Text(
                                _selectedSrc == null
                                    ? 'Select a source document or add an item.'
                                    : 'No source items. Add an item to continue.',
                                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
                              ),
                            ),
                          for (int i = 0; i < _lines.length; i++)
                            Card(
                              margin: EdgeInsets.only(bottom: s.gapSm),
                              child: Padding(
                                padding: s.cardPadding,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: TextFormField(
                                            controller: _lines[i].nameC,
                                            decoration: AppUI.inputDecoration('Item / Description'),
                                            onChanged: (_) => setState(() {}),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 2,
                                          child: TextFormField(
                                            controller: _lines[i].qtyC,
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            decoration: AppUI.inputDecoration('Qty'),
                                            onChanged: (_) => setState(() {}),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 2,
                                          child: TextFormField(
                                            controller: _lines[i].rateC,
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            decoration: AppUI.inputDecoration(_isAP ? 'Cost ($curr)' : 'Rate ($curr)'),
                                            onChanged: (_) => setState(() {}),
                                          ),
                                        ),
                                        if (_lines.length > 1)
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                            tooltip: 'Remove item',
                                            onPressed: () {
                                              final removed = _lines.removeAt(i);
                                              removed.dispose();
                                              setState(() {});
                                            },
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: s.gapSm),
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: TextFormField(
                                            controller: _lines[i].taxRateC,
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            decoration: AppUI.inputDecoration('Tax %'),
                                            onChanged: (_) => setState(() {}),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          flex: 3,
                                          child: Align(
                                            alignment: Alignment.centerRight,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                formatMoney(_lines[i].qty * _lines[i].rate),
                                                style: kTabularStyle.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Theme.of(context).colorScheme.primary,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => setState(() {
                                _lines.add(_CnDnLineDraft(
                                  name: '',
                                  qty: 1,
                                  rate: 0,
                                  taxRate: _selectedSrc?.defaultTaxRate ?? 0,
                                ));
                              }),
                              icon: const Icon(Icons.add),
                              label: Text(AppLocalizations.of(context).cndnAddAnotherItem),
                            ),
                          ),
                        ],
                      ),
                    ),
                    totalsCard: AppUI.buildOrderTotalsCard(
                      context,
                      subtotalLabel: 'Subtotal:',
                      subtotal: totals.subtotal,
                      taxLabel: _affectsTax ? (_isInclusive ? 'Tax (incl.):' : 'Tax Adjustment:') : 'Non-Tax:',
                      taxAmount: totals.taxAmount,
                      totalLabel: _status == 'pending' ? 'Claim Total:' : (_isAP ? 'Debit Note Total:' : 'Credit Note Total:'),
                      totalText: formatMoney(totals.grandTotal),
                    ),
                    saveLabel: _saving
                        ? 'Saving...'
                        : (_status == 'pending'
                            ? 'Save Deduction Claim'
                            : (_isAP ? 'Issue Debit Note (Open)' : 'Issue Credit Note (Open)')),
                    onSave: _save,
                  ),
                ),
    );
  }
}

class _CreditDebitNoteListView extends StatefulWidget {
  final List<Map<String, dynamic>> notes;
  final bool isAP;
  final Future<void> Function() onReload;

  const _CreditDebitNoteListView({
    required this.notes,
    required this.isAP,
    required this.onReload,
  });

  @override
  State<_CreditDebitNoteListView> createState() => _CreditDebitNoteListViewState();
}

class _CreditDebitNoteListViewState extends State<_CreditDebitNoteListView> {
  final Set<int> _expandedIds = {};
  final Map<int, List<Map<String, dynamic>>> _itemsByNote = {};
  final Set<int> _loadingItems = {};

  Future<void> _loadNoteItems(int noteId) async {
    if (_itemsByNote.containsKey(noteId) || !_loadingItems.add(noteId)) return;
    try {
      final items = await DatabaseHelper.getCreditDebitNoteItems(noteId);
      if (!mounted) return;
      setState(() => _itemsByNote[noteId] = items);
    } catch (_) {
      if (mounted) setState(() => _itemsByNote[noteId] = const []);
    } finally {
      _loadingItems.remove(noteId);
    }
  }

  Future<void> _approveClaim(BuildContext context, Map<String, dynamic> n) async {
    final isAP = widget.isAP;
    final noteId = n['id'] as int;
    final claimed = (n['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final initTaxRate = (n['taxRate'] as num?)?.toDouble() ?? 0.0;
    final bool affectsTax = (n['affectsTax'] as int? ?? 1) == 1;
    final amtC = TextEditingController(text: claimed.toStringAsFixed(2));
    final noteC = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    bool approved = false;

    await AppUI.showFormDialog(
      context,
      title: 'Approve Claim → Issue ${isAP ? "DN" : "CN"}',
      saveLabel: 'Approve & Issue',
      onSave: () async {
        final appAmt = double.parse(amtC.text.trim());
        // NO auto-allocation on approval — user clears CN/DN explicitly via Bulk Settle.
        await DatabaseHelper.approvePendingClaim(
          noteId,
          approvedAmount: appAmt,
          affectsTax: affectsTax,
          taxRate: affectsTax ? initTaxRate : 0.0,
          autoAllocateCap: 0.0,
          noteSuffix: noteC.text.trim(),
        );
        approved = true;
      },
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Claimed: ${formatMoney(claimed)} (approve less for partial approval).', style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 10),
            AppUI.buildTextField(
              controller: amtC,
              label: 'Approved Amount ($curr) *',
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final p = double.tryParse(v?.trim() ?? '');
                if (p == null || p <= 0) return 'Enter amount > 0';
                if (p > claimed + 0.01) return 'Cannot exceed claimed amount';
                return null;
              },
            ),
            AppUI.buildNotesField(controller: noteC, label: AppLocalizations.of(context).cndnApprovalNoteLabel),
          ],
        ),
      ],
    );
    AppUI.disposeAfterDialog([amtC, noteC]);
    if (approved) {
      await widget.onReload();
      messenger.showSnackBar(SnackBar(content: Text('${isAP ? "Debit Note" : "Credit Note"} issued (open). Apply it in Bulk Settle.')));
    }
  }

  Future<void> _refundCredit(BuildContext context, Map<String, dynamic> n) async {
    final isAP = widget.isAP;
    final noteId = n['id'] as int;
    final avail = (n['availableCredit'] as num?)?.toDouble() ?? 0.0;
    final amtC = TextEditingController(text: avail.toStringAsFixed(2));
    final refC = TextEditingController();
    final methodOptions = availablePaymentMethods();
    String method = methodOptions.first;
    DateTime dt = DateTime.now();
    final messenger = ScaffoldMessenger.of(context);
    bool done = false;

    await AppUI.showFormDialog(
      context,
      title: isAP ? 'Record Supplier Refund' : 'Refund Available Credit',
      saveLabel: 'Record Refund',
      onSave: () async {
        await DatabaseHelper.refundAvailableCredit(
          noteId,
          amount: double.parse(amtC.text.trim()),
          method: method,
          paidAt: DatabaseHelper.isoDate(dt),
          referenceNo: refC.text.trim(),
        );
        done = true;
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available credit: ${formatMoney(avail)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            AppUI.buildTextField(
              controller: amtC,
              label: 'Refund Amount ($curr) *',
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final p = double.tryParse(v?.trim() ?? '');
                if (p == null || p <= 0) return 'Invalid amount';
                if (p > avail + 0.01) return 'Cannot exceed available credit';
                return null;
              },
            ),
            AppUI.buildMethodDateRow(
              ctx,
              method: method,
              methodOptions: methodOptions,
              onMethodChanged: (v) => setSt(() => method = v),
              payDate: dt,
              onDateChanged: (p) => setSt(() => dt = p),
            ),
            const SizedBox(height: 10),
            AppUI.buildTextField(controller: refC, label: 'Ref / UTR # (Opt.)'),
          ],
        )),
      ],
    );
    AppUI.disposeAfterDialog([amtC, refC]);
    if (done) {
      await widget.onReload();
      messenger.showSnackBar(const SnackBar(content: Text('Credit refund recorded.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final canExpand = s.expandOrderCardBreakdown;
    final isAP = widget.isAP;

    if (widget.notes.isEmpty) {
      return Center(
        child: Text(
          'No ${isAP ? "debit notes" : "credit notes"} in this tab.',
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapSm, s.pagePadding.right, 80),
      itemCount: widget.notes.length,
      itemBuilder: (_, i) {
        final n = widget.notes[i];
        final noteId = n['id'] as int;
        final isExpanded = !canExpand || _expandedIds.contains(noteId);
        final status = (n['status'] as String? ?? 'issued');
        final noteNo = (n['noteNumber'] as String? ?? '').trim();
        final partyName = (n['partyName'] as String? ?? '').trim();
        final srcLabel = (n['sourceDocLabel'] as String? ?? '').trim();
        final extRef = (n['externalRefNo'] as String? ?? '').trim();
        final affectsTax = (n['affectsTax'] as int? ?? 1) == 1;
        final sub = (n['subtotal'] as num?)?.toDouble() ?? 0.0;
        final taxAmt = (n['taxAmount'] as num?)?.toDouble() ?? 0.0;
        final total = (n['grandTotal'] as num?)?.toDouble() ?? 0.0;
        final alloc = (n['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
        final refunded = (n['refundedAmount'] as num?)?.toDouble() ?? 0.0;
        final avail = (n['availableCredit'] as num?)?.toDouble() ?? 0.0;
        final itemCount = (n['itemCount'] as int?) ?? 0;
        final attCount = (n['attachmentCount'] as int?) ?? 0;
        if (isExpanded && itemCount > 0 && !_itemsByNote.containsKey(noteId)) {
          _loadNoteItems(noteId);
        }

        final Color accent = status == 'pending'
            ? Colors.orange
            : (status == 'issued' ? (avail > 0.01 ? Colors.blueGrey : Colors.green) : Colors.grey);
        final String noteText = (n['notes'] as String? ?? n['reason'] as String? ?? n['remarks'] as String? ?? '').trim();

        return AppUI.accentCard(
          context,
          accentColor: accent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: canExpand
                ? () {
                    final opening = !_expandedIds.contains(noteId);
                    setState(() {
                      if (opening) {
                        _expandedIds.add(noteId);
                      } else {
                        _expandedIds.remove(noteId);
                      }
                    });
                    if (opening) _loadNoteItems(noteId);
                  }
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        partyName.isEmpty ? (isAP ? 'Supplier' : 'Customer') : partyName,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!affectsTax) ...[
                      const SizedBox(width: 6),
                      AppUI.tag('Non-Tax', Colors.orange, fontSize: 9.5),
                    ],
                    const SizedBox(width: 4),
                    if (status == 'pending')
                      AppUI.tag('CLAIM', Colors.orange)
                    else if (status == 'voided' || status == 'rejected')
                      AppUI.tag(status.toUpperCase(), Colors.redAccent)
                    else if (avail > 0.01)
                      AppUI.tag('OPEN', isAP ? Colors.amber : Colors.teal)
                    else
                      AppUI.tag('APPLIED', Colors.green),
                    SizedBox(
                      width: 28,
                      height: 24,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert, size: 18),
                        onSelected: (val) async {
                          final messenger = ScaffoldMessenger.of(context);
                          if (val == 'pdf') {
                            await AppUI.openPdfDocument(
                              context,
                              buildPdf: (size) => DatabaseHelper.generatePdfCreditDebitNote(noteId, pageSize: size),
                              previewTitle: '${isAP ? "Debit Note" : "Credit Note"} (${noteNo.isNotEmpty ? noteNo : "Pending"})',
                              shareFilename: '${isAP ? "debit_note" : "credit_note"}_$noteId.pdf',
                              loadingMessage: 'Generating PDF...',
                            );
                          } else if (val == 'attachments') {
                            await AttachmentSheet.show(
                              context,
                              entityType: 'credit_debit_note',
                              entityId: noteId,
                              title: 'Proof — ${noteNo.isNotEmpty ? noteNo : "Claim"}',
                            );
                            await widget.onReload();
                          } else if (val == 'approve') {
                            await _approveClaim(context, n);
                          } else if (val == 'reject') {
                            final ok = await _confirmDialog(
                              context,
                              title: 'Reject Claim',
                              message: 'Reject this deduction claim (${formatMoney(total)})? The amount stays open on $srcLabel.',
                              confirmLabel: 'Reject',
                            );
                            if (ok) {
                              await DatabaseHelper.rejectPendingClaim(noteId);
                              await widget.onReload();
                              messenger.showSnackBar(const SnackBar(content: Text('Claim rejected.')));
                            }
                          } else if (val == 'refund') {
                            await _refundCredit(context, n);
                          } else if (val == 'void') {
                            final ok = await _confirmDialog(
                              context,
                              title: 'Void Note',
                              message: 'Void $noteNo and restore its allocated balance back to $srcLabel?',
                              confirmLabel: 'Void',
                            );
                            if (ok) {
                              try {
                                await DatabaseHelper.voidCreditDebitNote(noteId);
                                await widget.onReload();
                                messenger.showSnackBar(const SnackBar(content: Text('Note voided.')));
                              } catch (e) {
                                messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
                              }
                            }
                          } else if (val == 'edit') {
                            await _editNote(context, n);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 17, color: cs.primary), const SizedBox(width: 8), Text('PDF Preview', style: TextStyle(color: cs.primary))])),
                          PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 17, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Proof ($attCount)' : 'Attach Proof')])),
                          if (status == 'pending' || status == 'issued')
                            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 17), SizedBox(width: 8), Text('Edit Note')])),
                          if (status == 'pending') ...[
                            const PopupMenuItem(value: 'approve', child: Row(children: [Icon(Icons.check_circle_outline, size: 17, color: Colors.green), SizedBox(width: 8), Text('Approve & Issue', style: TextStyle(color: Colors.green))])),
                            const PopupMenuItem(value: 'reject', child: Row(children: [Icon(Icons.close, size: 17, color: Colors.redAccent), SizedBox(width: 8), Text('Reject Claim', style: TextStyle(color: Colors.redAccent))])),
                          ],
                          if (status == 'issued')
                            const PopupMenuItem(value: 'void', child: Row(children: [Icon(Icons.cancel_outlined, size: 17, color: Colors.orange), SizedBox(width: 8), Text('Void Note', style: TextStyle(color: Colors.orange))])),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      noteNo.isNotEmpty ? noteNo : 'Pending',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '• ${DatabaseHelper.formatDateString(n['issueDate'] as String?)}',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Against $srcLabel${extRef.isNotEmpty ? " • Ref: $extRef" : ""}${itemCount > 0 ? " • $itemCount item${itemCount == 1 ? "" : "s"}" : ""}${attCount > 0 ? " • Proof ($attCount)" : ""}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                ),
                if (noteText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      'Note: $noteText',
                      style: TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: Theme.of(context).textTheme.bodyMedium?.color),
                    ),
                  ),
                ],
                if (canExpand && !isExpanded) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Breakdown', style: TextStyle(fontSize: 11.5, color: cs.primary, fontWeight: FontWeight.w600)),
                      Icon(Icons.expand_more, size: 16, color: cs.primary),
                    ],
                  ),
                ],
                if (isExpanded) ...[
                  Divider(height: s.isCompact ? 10 : 14),
                  if (itemCount > 0) ...[
                    if (_itemsByNote[noteId] == null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('Loading $itemCount item${itemCount == 1 ? '' : 's'}…', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                      )
                    else if (_itemsByNote[noteId]!.isEmpty)
                      Text(AppLocalizations.of(context).cndnItemDetailsUnavailable, style: const TextStyle(fontSize: 12, color: Colors.orange))
                    else
                      ..._itemsByNote[noteId]!.map((item) {
                        final qty = (item['qty'] as num?)?.toDouble() ?? 0.0;
                        final rate = (item['unitRate'] as num?)?.toDouble() ?? 0.0;
                        final lineTotal = (item['lineTotal'] as num?)?.toDouble() ?? 0.0;
                        final taxRate = (item['taxRate'] as num?)?.toDouble() ?? 0.0;
                        final name = (item['itemName'] as String? ?? 'Item').trim();
                        final qtyStr = qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toStringAsFixed(2);
                        final taxPart = taxRate > 0 ? ' • ${taxRate == taxRate.roundToDouble() ? taxRate.toStringAsFixed(0) : taxRate.toStringAsFixed(1)}% tax' : '';
                        final uomRaw = (item['unit'] as String? ?? '').trim();
                        final uomSuffix = uomRaw.isNotEmpty ? ' $uomRaw' : '';
                        return AppUI.transactionItemRow(
                          context,
                          label: name,
                          subtitle: '$qtyStr$uomSuffix × ${formatMoney(rate)}$taxPart',
                          isDone: status != 'pending',
                          isCancelled: status == 'voided' || status == 'rejected',
                          trailingAmount: formatMoney(lineTotal),
                          statusText: (status == 'voided' || status == 'rejected')
                              ? null
                              : (status == 'pending' ? 'Pending' : DatabaseHelper.formatDateString(n['issueDate'] as String?)),
                        );
                      }),
                    const SizedBox(height: 6),
                  ],
                  AppUI.finSummaryBox(
                    context,
                    children: [
                      AppUI.finRow('Base Subtotal:', formatMoney(sub)),
                      if (affectsTax && taxAmt > 0.009) AppUI.finRow('Tax Adjustment:', '+ ${formatMoney(taxAmt)}'),
                      if (status == 'issued' && alloc > 0.009) ...[
                        () {
                          final targets = (n['allocatedTargetLabels'] as String? ?? '').trim();
                          return AppUI.finRow(
                            targets.isNotEmpty ? 'Applied ($targets):' : 'Applied:',
                            '- ${formatMoney(alloc)}',
                          );
                        }(),
                      ],
                      if (status == 'issued' && refunded > 0.009) AppUI.finRow('Refunded:', '- ${formatMoney(refunded)}'),
                      Divider(height: s.isCompact ? 8 : 10),
                      AppUI.finRow('Note Grand Total:', '- ${formatMoney(total)}', bold: true),
                    ],
                  ),
                  if (canExpand) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('Tap to hide ▴', style: TextStyle(fontSize: 11, color: cs.primary)),
                    ),
                  ],
                ],
                Divider(height: s.isCompact ? 10 : 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (status == 'issued' && avail > 0.01) ...[
                            Text(
                              '${isAP ? "Available Debit:" : "Available Credit:"} - ${formatMoney(avail)}',
                              style: kTabularStyle.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: s.isCompact ? 13 : 14,
                              ),
                            ),
                          ] else if (status == 'pending' && !isExpanded) ...[
                            Text(
                              'Claim Amount: - ${formatMoney(total)}',
                              style: kTabularStyle.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: s.isCompact ? 13 : 14,
                                color: Colors.orange,
                              ),
                            ),
                          ] else ...[
                            if (!isExpanded)
                              Text(
                                'Total: - ${formatMoney(total)}',
                                style: kTabularStyle.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: s.isCompact ? 13 : 14,
                                  color: status == 'voided' || status == 'rejected' ? Colors.redAccent : null,
                                ),
                              ),
                            if (status == 'issued' && alloc > 0.01)
                              Text(
                                (n['allocatedTargetLabels'] as String? ?? '').trim().isNotEmpty
                                    ? 'Fully Applied → ${(n['allocatedTargetLabels'] as String).trim()}'
                                    : 'Fully Applied',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    if (status == 'pending')
                      AppUI.cardActionButton(
                        context,
                        icon: Icons.check_circle_outline,
                        label: 'Approve → ${isAP ? "DN" : "CN"}',
                        color: Colors.green,
                        onPressed: () => _approveClaim(context, n),
                      )
                    else if (status == 'issued' && avail > 0.01)
                      AppUI.cardActionButton(
                        context,
                        icon: Icons.payments_outlined,
                        label: 'Refund Credit',
                        color: Colors.teal,
                        onPressed: () => _refundCredit(context, n),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editNote(BuildContext context, Map<String, dynamic> n) async {
    final messenger = ScaffoldMessenger.of(context);
    final status = (n['status'] as String? ?? 'issued').toLowerCase();
    final isVoid = status == 'voided' || status == 'rejected';
    if (isVoid) {
      messenger.showSnackBar(const SnackBar(content: Text('Cannot edit a voided or rejected note.')));
      return;
    }

    final noteId = n['id'] as int;
    final noteNo = (n['noteNumber'] as String? ?? '').trim();
    final alloc = (n['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
    final ref = (n['refundedAmount'] as num?)?.toDouble() ?? 0.0;

    if (status == 'issued' && !appSettingsNotifier.allowFinalInvoiceEditing) {
      messenger.showSnackBar(SnackBar(content: Text('Cannot edit: This ${widget.isAP ? "Debit Note" : "Credit Note"} is finalized. Enable "Allow Invoice Editing" in Settings.')));
      return;
    }

    if (alloc > 0.009 || ref > 0.009) {
      messenger.showSnackBar(SnackBar(content: Text('Cannot edit: This ${widget.isAP ? "Debit Note" : "Credit Note"} has active allocations (${formatMoney(alloc)}) or refunds. Void or un-allocate in Bulk Settle before editing.')));
      return;
    }

    final extRefC = TextEditingController(text: (n['externalRefNo'] as String? ?? '').trim());
    final noteC = TextEditingController(text: (n['notes'] as String? ?? n['reason'] as String? ?? n['remarks'] as String? ?? '').trim());
    DateTime dt = DateTime.tryParse(n['issueDate'] as String? ?? '') ?? DateTime.now();

    await AppUI.showFormDialog(
      context,
      title: 'Edit ${widget.isAP ? "Debit Note" : "Credit Note"} ${noteNo.isNotEmpty ? noteNo : ""}',
      onSave: () async {
        try {
          await DatabaseHelper.updateCreditDebitNote(
            noteId,
            externalRefNo: extRefC.text.trim(),
            notes: noteC.text.trim(),
            issueDate: DatabaseHelper.isoDate(dt),
          );
          await widget.onReload();
          messenger.showSnackBar(const SnackBar(content: Text('Note updated successfully.')));
        } catch (e) {
          if (context.mounted) messenger.showSnackBar(SnackBar(content: Text('Save failed: $e')));
          rethrow;
        }
      },
      children: [
        StatefulBuilder(
          builder: (ctx, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppUI.buildTextField(controller: extRefC, label: widget.isAP ? 'Supplier Ref / DN #' : 'External Ref #', icon: Icons.receipt),
              AppUI.buildNotesField(controller: noteC, label: AppLocalizations.of(context).orderLabelNotes),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Issue Date: ${DatabaseHelper.formatDateFromDt(dt)}'),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final p = await AppUI.pickDateWithCurrentTime(ctx, dt);
                  if (p != null) setSt(() => dt = p);
                },
              ),
            ],
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([extRefC, noteC]);
  }
}

// ========Document Center Screen (Unified A/R & A/P)========
class DocumentCenterScreen extends StatefulWidget {
  final int initialIndex;
  final String initialDocType;
  const DocumentCenterScreen({super.key, this.initialIndex = 0, this.initialDocType = 'Sales Docs (A/R)'});

  @override
  State<DocumentCenterScreen> createState() => _DocumentCenterScreenState();
}

class _DocumentCenterScreenState extends State<DocumentCenterScreen> {
  late String _docType;

  @override
  void initState() {
    super.initState();
    _docType = widget.initialDocType;
  }

  @override
  Widget build(BuildContext context) {
    final isAP = _docType.contains('A/P') || _docType.toLowerCase().contains('purchase') || _docType.toLowerCase().contains('procurement') || _docType.toLowerCase().contains('vendor');
    final l10n = AppLocalizations.of(context);
    final dropdownVal = isAP ? 'Purchase Docs (A/P)' : 'Sales Docs (A/R)';

    return DefaultTabController(
      key: ValueKey('doc_mgr_$dropdownVal'),
      length: 3,
      initialIndex: widget.initialIndex.clamp(0, 2),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text(isAP ? l10n.docsPurchase : l10n.docsSales, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Center(
                child: AppUI.arApToggle(
                  context,
                  isAP: isAP,
                  compact: true,
                  onChanged: (ap) => setState(() => _docType = ap ? 'Purchase Docs (A/P)' : 'Sales Docs (A/R)'),
                ),
              ),
            ),
          ],
          bottom: AppUI.pillTabBar(
            context,
            isAP
                ? [Tab(text: l10n.tabPos), Tab(text: l10n.tabVendorBills), Tab(text: l10n.tabDebitNotes)]
                : [Tab(text: l10n.tabProformas), Tab(text: l10n.tabInvoices), Tab(text: l10n.tabCreditNotes)],
          ),
        ),
        body: TabBarView(
          children: isAP
              ? const [
                  UniversalDocumentListScreen(kind: DocumentListKind.purchaseOrder, isTab: true),
                  UniversalDocumentListScreen(kind: DocumentListKind.vendorBill, isTab: true),
                  _CreditDebitNoteDocTab(side: 'AP'),
                ]
              : const [
                  UniversalDocumentListScreen(kind: DocumentListKind.proforma, isTab: true),
                  UniversalDocumentListScreen(kind: DocumentListKind.finalInvoice, isTab: true),
                  _CreditDebitNoteDocTab(side: 'AR'),
                ],
        ),
      ),
    );
  }
}

// ========Unified Document Center List Screen (A/R Proformas & Final Invoices <-> A/P POs & Vendor Bills)========

enum DocumentListKind { proforma, finalInvoice, purchaseOrder, vendorBill }

class _DocEntry {
  final int id;
  final int? partyId;
  final String partyType;
  final String partyName;
  final String docNumber;
  final String refNumber;
  final String copyRefValue;
  final String copyRefLabel;
  final String? orderModeTag;
  final Color? orderModeColor;
  final String ledgerType;
  final String ledgerDocNumber;
  final int ledgerTabIndex;
  final String dateText;
  final String amountText;
  final Color? statusColor;
  final bool isCancelled;
  final int attachmentCount;
  final String entityType;
  final IconData icon;
  final String previewTitle;
  final String shareFilename;
  final String loadingMessage;
  final Future<Uint8List> Function(String pageSize) buildPdf;

  const _DocEntry({
    required this.id,
    this.partyId,
    required this.partyType,
    required this.partyName,
    required this.docNumber,
    this.refNumber = '',
    this.copyRefValue = '',
    this.copyRefLabel = 'Reference',
    this.orderModeTag,
    this.orderModeColor,
    required this.ledgerType,
    required this.ledgerDocNumber,
    this.ledgerTabIndex = 0,
    required this.dateText,
    required this.amountText,
    this.statusColor,
    required this.isCancelled,
    required this.attachmentCount,
    required this.entityType,
    required this.icon,
    required this.previewTitle,
    required this.shareFilename,
    required this.loadingMessage,
    required this.buildPdf,
  });
}

class UniversalDocumentListScreen extends StatefulWidget {
  final DocumentListKind kind;
  final bool isTab;
  const UniversalDocumentListScreen({super.key, required this.kind, this.isTab = false});
  @override
  State<UniversalDocumentListScreen> createState() => _UniversalDocumentListScreenState();
}

class _UniversalDocumentListScreenState extends State<UniversalDocumentListScreen> {
  List<_DocEntry> _entries = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  late String _filterMode;
  String _sortMode = 'Date (Newest)';

  @override
  void initState() {
    super.initState();
    _filterMode = _filterOptions.first;
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  String get _appBarTitle => switch (widget.kind) {
    DocumentListKind.proforma => 'Proforma',
    DocumentListKind.finalInvoice => 'Invoice',
    DocumentListKind.purchaseOrder => 'Purchase Orders',
    DocumentListKind.vendorBill => 'Supplier Bills',
  };

  String get _searchHint => switch (widget.kind) {
    DocumentListKind.proforma => 'Search proforma, customer...',
    DocumentListKind.finalInvoice => 'Search invoice, customer...',
    DocumentListKind.purchaseOrder => 'Search PO number, supplier...',
    DocumentListKind.vendorBill => 'Search bill number, supplier...',
  };

  List<String> get _filterOptions => switch (widget.kind) {
    DocumentListKind.proforma => const ['All Orders', 'Invoices Only', 'Proformas / Sales Orders', 'Voided / Cancelled'],
    DocumentListKind.finalInvoice => const ['All Invoices', 'Settled / Paid', 'Unsettled / Due', 'Voided / Cancelled'],
    DocumentListKind.purchaseOrder => const ['All POs', 'Pending Receipt', 'Cancelled'],
    DocumentListKind.vendorBill => const ['All Bills', 'Settled / Paid', 'Unsettled / Due', 'Cancelled'],
  };

  List<String> get _sortOptions => (widget.kind == DocumentListKind.proforma || widget.kind == DocumentListKind.finalInvoice)
      ? const ['Date (Newest)', 'Date (Oldest)', 'Highest Amount', 'Customer Name']
      : const ['Date (Newest)', 'Date (Oldest)', 'Highest Amount', 'Supplier Name'];

  String get _emptyMessage => switch (widget.kind) {
    DocumentListKind.proforma => 'No proforma or sales order documents found.',
    DocumentListKind.finalInvoice => 'No final invoices found.\nReturn rented items or deliver sales orders first.',
    DocumentListKind.purchaseOrder => 'No purchase order documents found.',
    DocumentListKind.vendorBill => 'No supplier bill documents found.',
  };

  String _lastReturnDate(RentalGroup g) {
    DateTime? latest;
    for (final r in g.items) {
      final s = (r['returnDate'] as String?) ?? '';
      if (s.isEmpty) continue;
      try {
        final d = DateTime.parse(s);
        if (latest == null || d.isAfter(latest)) latest = d;
      } catch (_) {}
    }
    return latest == null ? 'Pending' : DatabaseHelper.formatDateFromDt(latest);
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final q = _searchCtrl.text.trim().toLowerCase();
      final List<_DocEntry> entries = [];

      if (widget.kind == DocumentListKind.proforma) {
        final data = await DatabaseHelper.getOrders();
        final groups = groupRentalsByInvoice(await DatabaseHelper.getAllRentals());
        final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('order');
        final groupMap = <int, RentalGroup>{for (final g in groups) if (g.orderId != null) g.orderId!: g};

        List<Map<String, dynamic>> filtered = List.from(data);
        if (q.isNotEmpty) {
          filtered = filtered.where((o) =>
            (o['customerName']?.toString().toLowerCase() ?? '').contains(q) ||
            (o['proformaNumber']?.toString().toLowerCase() ?? '').contains(q) ||
            (o['invoiceNumber']?.toString().toLowerCase() ?? '').contains(q) ||
            (o['customerRefNo']?.toString().toLowerCase() ?? '').contains(q),
          ).toList();
        }
        bool isOrderVoided(Map<String, dynamic> o) =>
            (o['voidedAt'] as String? ?? '').isNotEmpty || (groupMap[o['id'] as int]?.isCancelled ?? false);

        if (_filterMode == 'Invoices Only') {
          filtered = filtered.where((o) => (o['invoiceNumber'] as String? ?? '').isNotEmpty).toList();
        } else if (_filterMode == 'Proformas / Sales Orders' || _filterMode == 'Proformas Only') {
          filtered = filtered.where((o) => (o['proformaNumber'] as String? ?? '').isNotEmpty && (o['invoiceNumber'] as String? ?? '').isEmpty && !isOrderVoided(o)).toList();
        } else if (_filterMode == 'Voided / Cancelled') {
          filtered = filtered.where(isOrderVoided).toList();
        }

        if (_sortMode == 'Date (Newest)') {
          filtered.sort((a, b) => (b['createdDate'] ?? '').toString().compareTo((a['createdDate'] ?? '').toString()));
        } else if (_sortMode == 'Date (Oldest)') {
          filtered.sort((a, b) => (a['createdDate'] ?? '').toString().compareTo((b['createdDate'] ?? '').toString()));
        } else if (_sortMode == 'Highest Amount') {
          filtered.sort((a, b) => (groupMap[b['id'] as int]?.grandTotal ?? 0.0).compareTo(groupMap[a['id'] as int]?.grandTotal ?? 0.0));
        } else if (_sortMode == 'Customer Name') {
          filtered.sort((a, b) => (a['customerName'] ?? '').toString().compareTo((b['customerName'] ?? '').toString()));
        }

        for (final o in filtered) {
          final orderId = o['id'] as int;
          final group = groupMap[orderId];
          final isSaleOrder = (o['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
          final name = (o['customerName'] as String? ?? '').isNotEmpty ? o['customerName'] as String : 'Walk-in Customer';
          final docNum = (o['proformaNumber'] as String? ?? '').isNotEmpty ? o['proformaNumber'] as String : 'ORD-#$orderId';
          final custRef = (o['customerRefNo'] as String? ?? '').trim();
          final isCancelled = (o['voidedAt'] as String? ?? '').isNotEmpty || (group?.isCancelled ?? false);
          final estTotal = group?.grandTotal ?? 0.0;
          final hasOpenDue = group != null && ((group.isFullyReturned && !group.isSettled && group.balance.abs() > 0.01) || (group.isCancelled && group.balance < -0.01));
          entries.add(_DocEntry(
            id: orderId,
            partyId: (o['customerId'] as int?) ?? group?.customerId,
            partyType: 'Customer',
            partyName: name,
            docNumber: docNum,
            orderModeTag: isSaleOrder ? 'SALE' : 'RENTAL',
            orderModeColor: isSaleOrder ? Colors.amber : Colors.purple,
            refNumber: custRef.isNotEmpty ? 'PO: $custRef' : '',
            copyRefValue: custRef,
            copyRefLabel: 'Customer PO',
            ledgerType: 'Customer Ledger (A/R)',
            ledgerDocNumber: docNum,
            ledgerTabIndex: hasOpenDue ? 0 : 1,
            dateText: 'Order Date: ${DatabaseHelper.formatDateString(o['createdDate'] as String? ?? '')}',
            amountText: '${isSaleOrder ? 'Order Total' : 'Est. Total'}: ${formatMoney(estTotal, decimals: 0)}',
            isCancelled: isCancelled,
            attachmentCount: attCounts[orderId] ?? 0,
            entityType: 'order',
            icon: isSaleOrder ? Icons.local_shipping_outlined : Icons.receipt_long,
            previewTitle: isSaleOrder ? 'Sales Order Preview ($docNum)' : 'Proforma Preview ($docNum)',
            shareFilename: isSaleOrder ? 'sales_order_$orderId.pdf' : 'proforma_order_$orderId.pdf',
            loadingMessage: isSaleOrder ? 'Generating Sales Order PDF...' : 'Generating Proforma PDF...',
            buildPdf: (size) => DatabaseHelper.generatePdfProformaForOrder(orderId, pageSize: size),
          ));
        }
      } else if (widget.kind == DocumentListKind.finalInvoice) {
        final all = groupRentalsByInvoice(await DatabaseHelper.getAllRentals(search: _searchCtrl.text));
        final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('order');
        List<RentalGroup> finals = all.where((g) => g.orderId != null && g.isFullyReturned).toList();

        if (_filterMode == 'Settled / Paid') {
          finals = finals.where((g) => !g.isCancelled && (g.isSettled || g.balance.abs() <= 0.01)).toList();
        } else if (_filterMode == 'Unsettled / Due') {
          finals = finals.where((g) => !g.isCancelled && !g.isSettled && g.balance.abs() > 0.01).toList();
        } else if (_filterMode == 'Voided / Cancelled') {
          finals = finals.where((g) => g.isCancelled).toList();
        }

        if (_sortMode == 'Date (Newest)') {
          finals.sort((a, b) => b.checkoutDate.compareTo(a.checkoutDate));
        } else if (_sortMode == 'Date (Oldest)') {
          finals.sort((a, b) => a.checkoutDate.compareTo(b.checkoutDate));
        } else if (_sortMode == 'Highest Amount') {
          finals.sort((a, b) => b.grandTotal.compareTo(a.grandTotal));
        } else if (_sortMode == 'Customer Name') {
          finals.sort((a, b) => a.contractor.compareTo(b.contractor));
        }

        for (final g in finals) {
          final orderId = g.orderId!;
          final billed = g.grandTotal;
          final balance = g.balance;
          final name = g.contractor.isNotEmpty ? g.contractor : 'Walk-in Customer';
          final docNum = g.invoiceNumber.isNotEmpty ? g.invoiceNumber : 'Invoice #$orderId';
          final statusColor = balance.abs() > 0.01 ? Colors.orange : Colors.green;
          final invRefs = [
            if (!g.isSale && g.proformaNumber.isNotEmpty) g.proformaNumber,
            if (g.customerRefNo.isNotEmpty) 'PO: ${g.customerRefNo}',
          ].join(' • ');
          final copyRefVal = (!g.isSale && g.proformaNumber.isNotEmpty)
              ? g.proformaNumber
              : g.customerRefNo;
          final copyRefLbl = (!g.isSale && g.proformaNumber.isNotEmpty)
              ? 'Proforma No.'
              : 'Customer PO';
          final hasOpenDue = !g.isSettled && (g.isCancelled ? balance < -0.01 : balance.abs() > 0.01);
          entries.add(_DocEntry(
            id: orderId,
            partyId: g.customerId,
            partyType: 'Customer',
            partyName: name,
            docNumber: docNum,
            orderModeTag: g.isSale ? 'SALE' : 'RENTAL',
            orderModeColor: g.isSale ? Colors.amber : Colors.purple,
            refNumber: invRefs,
            copyRefValue: copyRefVal,
            copyRefLabel: copyRefLbl,
            ledgerType: 'Customer Ledger (A/R)',
            ledgerDocNumber: docNum,
            ledgerTabIndex: hasOpenDue ? 0 : 1,
            dateText: g.isSale
                ? 'Sale Date: ${DatabaseHelper.formatDateString(g.checkoutDate)}'
                : 'Out: ${DatabaseHelper.formatDateString(g.checkoutDate)}  |  In: ${_lastReturnDate(g)}',
            amountText: 'Billed: ${formatMoney(billed, decimals: 0)}  |  ${balance > 0.01 ? 'Due' : balance < -0.01 ? 'Refund' : 'Settled'}: ${formatMoney(balance, decimals: 0, absolute: true)}',
            statusColor: statusColor,
            isCancelled: g.isCancelled,
            attachmentCount: attCounts[orderId] ?? 0,
            entityType: 'order',
            icon: g.isSale ? Icons.point_of_sale : Icons.request_quote,
            previewTitle: g.isSale ? 'Sales Invoice Preview ($docNum)' : 'Final Invoice Preview ($docNum)',
            shareFilename: g.isSale ? 'sales_invoice_order_$orderId.pdf' : 'final_invoice_order_$orderId.pdf',
            loadingMessage: 'Generating Invoice PDF...',
            buildPdf: (size) => DatabaseHelper.generatePdfFinalInvoiceForOrder(orderId, pageSize: size),
          ));
        }
      } else {
        final isVendorBill = widget.kind == DocumentListKind.vendorBill;
        final data = await DatabaseHelper.getPurchaseOrders(isReceived: isVendorBill);
        final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
        List<Map<String, dynamic>> filtered = List.from(data);

        if (q.isNotEmpty) {
          filtered = filtered.where((p) =>
            (p['supplierName']?.toString().toLowerCase() ?? '').contains(q) ||
            (p['poNumber']?.toString().toLowerCase() ?? '').contains(q) ||
            (p['billNumber']?.toString().toLowerCase() ?? '').contains(q),
          ).toList();
        }

        if (!isVendorBill) {
          if (_filterMode == 'Pending Receipt') {
            filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 0).toList();
          } else if (_filterMode == 'Cancelled') {
            filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 1).toList();
          }
        } else {
          if (_filterMode == 'Settled / Paid') {
            filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() <= 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
          } else if (_filterMode == 'Unsettled / Due') {
            filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() > 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
          } else if (_filterMode == 'Cancelled') {
            filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 1).toList();
          }
        }

        String effectivePoDate(Map<String, dynamic> po) {
          final rec = (po['receivedDate'] as String? ?? '').trim();
          return (isVendorBill && rec.isNotEmpty) ? rec : (po['orderDate'] ?? '').toString();
        }
        if (_sortMode == 'Date (Newest)') {
          filtered.sort((a, b) => effectivePoDate(b).compareTo(effectivePoDate(a)));
        } else if (_sortMode == 'Date (Oldest)') {
          filtered.sort((a, b) => effectivePoDate(a).compareTo(effectivePoDate(b)));
        } else if (_sortMode == 'Supplier Name') {
          filtered.sort((a, b) => (a['supplierName'] ?? '').toString().compareTo((b['supplierName'] ?? '').toString()));
        } else if (_sortMode == 'Highest Amount') {
          filtered.sort((a, b) {
            final gtA = DatabaseHelper.effectivePOFinancials(a).grandTotal;
            final gtB = DatabaseHelper.effectivePOFinancials(b).grandTotal;
            return gtB.compareTo(gtA);
          });
        }

        for (final po in filtered) {
          final poId = po['id'] as int;
          final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
          final name = (po['supplierName'] as String? ?? '').isNotEmpty ? po['supplierName'] as String : 'Unknown Vendor';
          final poNum = po['poNumber'] as String? ?? '';
          final rawBillNum = po['billNumber'] as String? ?? '';
          final docNum = isVendorBill
              ? (rawBillNum.isNotEmpty ? rawBillNum : (poNum.isNotEmpty ? poNum : 'BILL-#$poId'))
              : (poNum.isNotEmpty ? poNum : 'PO-#$poId');
          final baseRef = (isVendorBill && rawBillNum.isNotEmpty && poNum.isNotEmpty && rawBillNum != poNum) ? poNum : '';
          final eff = DatabaseHelper.effectivePOFinancials(po);
          final gt = eff.grandTotal;
          final bal = eff.balance;
          final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
          final statusColor = isVendorBill ? (bal.abs() > 0.01 ? Colors.orange : Colors.green) : null;
          final rawDate = isVendorBill && (po['receivedDate'] as String? ?? '').isNotEmpty
              ? po['receivedDate'] as String
              : po['orderDate'] as String?;
          final hasOpenDue = isCancelled ? bal < -0.01 : (isVendorBill && bal.abs() > 0.01);

          entries.add(_DocEntry(
            id: poId,
            partyId: po['supplierId'] as int?,
            partyType: 'Supplier',
            partyName: name,
            docNumber: docNum,
            orderModeTag: isVendorRental ? 'HIRE-IN' : 'PURCHASE',
            orderModeColor: isVendorRental ? Colors.purple : Colors.amber,
            refNumber: baseRef,
            copyRefValue: baseRef,
            copyRefLabel: 'PO No.',
            ledgerType: 'Vendor Ledger (A/P)',
            ledgerDocNumber: poNum.isNotEmpty ? poNum : docNum,
            ledgerTabIndex: hasOpenDue ? 0 : 1,
            dateText: isVendorBill
                ? '${isVendorRental ? 'Returned' : 'Date'}: ${DatabaseHelper.formatDateString(rawDate)}'
                : '${isVendorRental ? 'Hire Start' : 'Order Date'}: ${DatabaseHelper.formatDateString(rawDate)}',
            amountText: isVendorBill
                ? 'Billed: ${formatMoney(gt, decimals: 0)}  |  ${bal > 0.01 ? 'Due' : bal < -0.01 ? 'Overpaid' : 'Settled'}: ${formatMoney(bal, decimals: 0, absolute: true)}'
                : '${isVendorRental ? 'Est. Hire' : 'Total Billed'}: ${formatMoney(gt, decimals: 0)}',
            statusColor: statusColor,
            isCancelled: isCancelled,
            attachmentCount: attCounts[poId] ?? 0,
            entityType: 'purchase_order',
            icon: isVendorRental ? Icons.assignment_return_outlined : (isVendorBill ? Icons.receipt_long : Icons.shopping_bag_outlined),
            previewTitle: isVendorRental
                ? (isVendorBill ? 'Supplier Rental Bill Preview ($docNum)' : 'Hire-In Preview ($docNum)')
                : (isVendorBill ? 'Supplier Bill Preview ($docNum)' : 'PO Preview ($docNum)'),
            shareFilename: isVendorRental
                ? (isVendorBill ? 'vendor_rental_bill_$docNum.pdf' : 'hire_in_$docNum.pdf')
                : (isVendorBill ? 'vendor_bill_$docNum.pdf' : 'purchase_order_$docNum.pdf'),
            loadingMessage: 'Generating PDF...',
            buildPdf: (size) => DatabaseHelper.generatePdfPurchaseOrder(poId, isVendorBill: isVendorBill, pageSize: size),
          ));
        }
      }

      if (!mounted) return;
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: widget.isTab ? null : AppBar(title: Text(_appBarTitle)),
      body: Column(
        children: [
          _SearchBar(
            controller: _searchCtrl,
            hint: _searchHint,
            onClear: () { _searchCtrl.clear(); _load(); },
            onChanged: _onSearch,
            filterValue: _filterMode,
            filterOptions: _filterOptions,
            onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
            sortValue: _sortMode,
            sortOptions: _sortOptions,
            onSortChanged: (v) { setState(() => _sortMode = v); _load(); },
          ),
          SizedBox(height: s.gapSm),
          Expanded(
            child: _isLoading
                ? AppUI.skeletonListView(context)
                : _entries.isEmpty
                    ? Center(child: Text(_emptyMessage, textAlign: TextAlign.center))
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 20 + bottomInset),
                          itemCount: _entries.length,
                          itemBuilder: (_, i) {
                            final e = _entries[i];
                            return AppUI.documentCard(
                              context,
                              icon: e.icon,
                              partyName: e.partyName,
                              docNumber: e.docNumber,
                              orderModeTag: e.orderModeTag,
                              orderModeColor: e.orderModeColor,
                              refNumber: e.refNumber,
                              copyRefValue: e.copyRefValue,
                              copyRefLabel: e.copyRefLabel,
                              dateText: e.dateText,
                              amountText: e.amountText,
                              amountColor: e.statusColor,
                              statusColor: e.statusColor,
                              isCancelled: e.isCancelled,
                              attachmentCount: e.attachmentCount,
                              partyType: e.partyType,
                              onPdf: () => AppUI.openPdfDocument(
                                context,
                                buildPdf: e.buildPdf,
                                previewTitle: e.previewTitle,
                                shareFilename: e.shareFilename,
                                loadingMessage: e.loadingMessage,
                              ),
                              onShare: () => AppUI.openPdfDocument(
                                context,
                                buildPdf: e.buildPdf,
                                previewTitle: e.previewTitle,
                                shareFilename: e.shareFilename,
                                loadingMessage: e.loadingMessage,
                                share: true,
                              ),
                              onAttachments: () async {
                                await AttachmentSheet.show(context, entityType: e.entityType, entityId: e.id, title: 'Attachments - ${e.docNumber}');
                                _load();
                              },
                              onOpenLedger: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentLedgerScreen(
                                      initialLedgerType: e.ledgerType,
                                      initialOrderId: e.id,
                                      initialDisplayDocNumber: e.ledgerDocNumber,
                                      initialTabIndex: e.ledgerTabIndex,
                                    ),
                                  ),
                                );
                                if (mounted) _load();
                              },
                              onOpenParty: () => AppUI.openPartyProfile(
                                context,
                                partyType: e.partyType,
                                partyId: e.partyId,
                                partyName: e.partyName,
                                onReturn: _load,
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

// ==============================
// X. System Configuration
// ==============================

// ========Settings Screen========
class SettingsScreen extends StatefulWidget {
  final bool? isFdroid;
  final bool? isPlay;
  const SettingsScreen({super.key, this.isFdroid, this.isPlay});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    appSettingsNotifier.addListener(_rebuild);
    themeModeNotifier.addListener(_rebuild);
  }

  @override
  void dispose() {
    appSettingsNotifier.removeListener(_rebuild);
    themeModeNotifier.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() { if (mounted) setState(() {}); }

  void _showPartyPrefixDialog({required String partyType}) {
    final s = appSettingsNotifier;
    final isCustomer = partyType == 'Customer';
    final defaultPrefix = isCustomer ? 'C' : 'S';
    final prefixC = TextEditingController(text: isCustomer ? s.customerPrefix : s.supplierPrefix);
    final seqC = TextEditingController(text: (isCustomer ? s.customerSequence : s.supplierSequence).toString());

    AppUI.showFormDialog(
      context,
      title: '$partyType IDs',
      onSave: () async {
        final newPrefix = prefixC.text.trim().isEmpty ? defaultPrefix : prefixC.text.trim();
        final newSeq = int.tryParse(seqC.text) ?? 1;
        if (isCustomer) {
          await s.setCustomerPrefix(newPrefix);
          await s.setCustomerSequence(newSeq);
        } else {
          await s.setSupplierPrefix(newPrefix);
          await s.setSupplierSequence(newSeq);
        }
      },
      children: [
        Text('Auto-generate IDs for ${partyType.toLowerCase()}s (e.g. ${defaultPrefix}0001)'),
        const SizedBox(height: 14),
        TextFormField(
          controller: prefixC,
          decoration: AppUI.inputDecoration('Prefix').copyWith(helperText: isCustomer ? 'e.g., C, CUST' : 'e.g., V, VEN, S'),
          maxLength: 5,
        ),
        const SizedBox(height: 10),
        AppUI.buildTextField(
          controller: seqC,
          label: 'Next Sequence No.',
          type: TextInputType.number,
          validator: (v) { final n = int.tryParse(v?.trim() ?? ''); return (n == null || n < 1) ? 'Enter >= 1' : null; },
        ),
      ],
    ).then((_) => AppUI.disposeAfterDialog([prefixC, seqC]));
  }

  void _showOverdueDaysDialog() {
    final s = appSettingsNotifier;
    final ctrl = TextEditingController(text: s.overdueDays.toString());
    AppUI.showFormDialog(
      context,
      title: 'Open Rental Alert',
      onSave: () async {
        final n = int.tryParse(ctrl.text.trim());
        if (n != null && n > 0) await s.setOverdueDays(n);
      },
      children: [
        Text('Active unreturned rentals with no Expected Return Date will be flagged as overdue after this many days.', style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color)),
        const SizedBox(height: 14),
        TextFormField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          decoration: AppUI.inputDecoration('Alert After').copyWith(suffixText: 'days'),
          validator: (v) { final n = int.tryParse(v?.trim() ?? ''); return (n == null || n <= 0) ? 'Enter > 0' : null; },
        ),
      ],
    ).then((_) => AppUI.disposeAfterDialog([ctrl]));
  }

  void _showPaymentToleranceDialog() {
    final s = appSettingsNotifier;
    final ctrl = TextEditingController(text: s.paymentTolerance == s.paymentTolerance.roundToDouble() ? s.paymentTolerance.toStringAsFixed(0) : s.paymentTolerance.toStringAsFixed(2));
    AppUI.showFormDialog(
      context,
      title: 'Payment Tolerance (Round-Off)',
      onSave: () async {
        final v = double.tryParse(ctrl.text.trim());
        if (v != null && v >= 0) await s.setPaymentTolerance(v);
      },
      children: [
        StatefulBuilder(builder: (dCtx, setSt) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Auto-clear small underpayments or overpayments (up to ± this amount) as a payment round-off when closing an invoice or PO, without altering discounts or tax.', style: TextStyle(fontSize: 13, color: Theme.of(dCtx).textTheme.bodySmall?.color)),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 4, children: [
            for (final preset in const [0.0, 5.0, 10.0, 50.0])
              ActionChip(
                label: Text(preset == 0 ? 'Off (0)' : '±${formatMoney(preset, decimals: 0)}', style: const TextStyle(fontSize: 12)),
                padding: EdgeInsets.zero,
                onPressed: () { ctrl.text = preset.toStringAsFixed(0); setSt(() {}); },
              ),
          ]),
          const SizedBox(height: 12),
          TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            decoration: AppUI.inputDecoration('Max Tolerance (±)', p: '$curr '),
            validator: (v) { final p = double.tryParse(v?.trim() ?? ''); return (p == null || p < 0) ? 'Enter >= 0' : null; },
          ),
        ])),
      ],
    ).then((_) => AppUI.disposeAfterDialog([ctrl]));
  }

  bool get _isFdroid => widget.isFdroid ?? kIsFdroidBuild;
  bool get _isPlay => widget.isPlay ?? kIsPlayBuild;

  Future<void> _showFdroidUpdateAdviceDialog() => AppUI.showInfoDialog(
    context,
    title: AppLocalizations.of(context).updFdroidTitle,
    icon: Icons.system_update_alt_rounded,
    content: Text(AppLocalizations.of(context).updFdroidBody),
  );

  void _showPrivacyDialog() => AppUI.showInfoDialog(
    context,
    title: 'Privacy & Terms',
    content: SingleChildScrollView(
      child: Text(
        'Offline-First & Data Handling:\n'
        '• All business records (inventory, orders, ledgers, attachments) are stored locally in SQLite on your device.\n'
        '• No cloud sync, analytics, ads, or background network activity.\n'
        '• ${_isPlay ? 'This Google Play build removes the in-app updater and package installer; updates are managed directly by Google Play.' : (_isFdroid ? 'This F-Droid build removes the in-app updater and package installer; updates are managed directly by F-Droid.' : 'Internet permission is used ONLY when you manually tap "Check for Updates", making read-only HTTPS requests to public GitHub/GitLab releases and downloading the verified APK inside the app (no business data is sent).')}\n\n'
        'Terms & Disclaimer:\n'
        '• Open-source under GNU GPL v3.0-or-later, provided "AS IS" without warranty.\n'
        '• You are responsible for safeguarding local .zip backups and verifying tax rates/compliance with a qualified accountant/CPA.',
      ),
    ),
  );

  String _numberFormatSubtitle(AppSettingsNotifier s) {
    switch (s.numberFormat) {
      case 'en_IN': return 'Indian (1,00,000.00)';
      case 'en_US': return 'International (100,000.00)';
      case 'de_DE': return 'European (100.000,00)';
      case 'auto':
      default:
        return s.activeCountryCode == 'IN' ? 'Match Region (1,00,000.00)' : 'Match Region (100,000.00)';
    }
  }

  String _languageSubtitle(AppSettingsNotifier s, AppLocalizations l10n) {
    switch (s.localeCode) {
      case 'en': return 'English';
      case 'es': return 'Español';
      case 'fr': return 'Français';
      case 'pt': return 'Português';
      case 'de': return 'Deutsch';
      case 'id': return 'Bahasa Indonesia';
      case 'system':
      default:
        return l10n.languageSystemDefault;
    }
  }

  String _fontSubtitle(AppSettingsNotifier s) {
    if (s.fontFamily == 'Roboto') return 'Roboto';
    return 'Aptos Narrow (Default)';
  }

  Future<void> _checkForUpdates() async {
    if (_isPlay) return;
    if (_isFdroid) {
      await _showFdroidUpdateAdviceDialog();
      return;
    }
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await AppUpdateService.checkForUpdates();
      if (!mounted) return;
      if (res.error != null) {
        messenger.showSnackBar(SnackBar(content: Text(res.error!)));
        return;
      }
      final latest = res.latest;
      if (latest == null) {
        messenger.showSnackBar(const SnackBar(content: Text('No release information found on GitHub or GitLab.')));
        return;
      }
      if (!res.hasUpdate) {
        AppUI.showInfoDialog(
          context,
          title: 'Up to Date',
          icon: Icons.check_circle_outline,
          iconColor: Colors.green,
          content: Text('You are running the latest version (v$kAppVersion).\n\nLatest checked on ${latest.source}: v${latest.version}'),
        );
        return;
      }
      await AppUI.showUpdateAvailableDialog(context, latest);
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Widget _hdr(String t, bool compact) => Padding(
    padding: EdgeInsets.fromLTRB(16, compact ? 14 : 22, 16, compact ? 3 : 6),
    child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Theme.of(context).colorScheme.primary)),
  );
  Widget _infoBox(String t, bool compact) => Container(
    margin: EdgeInsets.fromLTRB(16, compact ? 2 : 4, 16, compact ? 6 : 8),
    padding: EdgeInsets.all(compact ? 8 : 10),
    decoration: BoxDecoration(color: Colors.blue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.withValues(alpha: 0.3))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline, size: 15, color: Colors.blue), const SizedBox(width: 8), Expanded(child: Text(t, style: const TextStyle(fontSize: 12, color: Colors.blue)))]),
  );
  Widget _tile({required IconData i, required String t, required String s, VoidCallback? onTap, Widget? trail, bool compact = false}) => ListTile(
    leading: Icon(i, color: Theme.of(context).colorScheme.primary, size: compact ? 20 : 22),
    title: Text(t, style: TextStyle(fontSize: compact ? 14 : 15, fontWeight: FontWeight.w500)),
    subtitle: Text(s, style: TextStyle(fontSize: compact ? 12 : 13)),
    trailing: trail ?? const Icon(Icons.chevron_right, size: 20),
    onTap: onTap,
  );
  Widget _swt({required IconData i, required String t, required String s, required bool v, required ValueChanged<bool> onChange, bool compact = false}) => SwitchListTile(
    secondary: Icon(i, color: Theme.of(context).colorScheme.primary, size: compact ? 20 : 22),
    title: Text(t, style: TextStyle(fontSize: compact ? 14 : 15, fontWeight: FontWeight.w500)),
    subtitle: Text(s, style: TextStyle(fontSize: compact ? 12 : 13)),
    value: v,
    onChanged: onChange,
  );

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final l10n = AppLocalizations.of(context);
    final compact = s.isCompact;
    final tm = themeModeNotifier.mode;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Scrollbar(
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + bottomInset),
          children: [
            _hdr(l10n.sectionAppearance, compact),
            _tile(compact: compact, i: tm == ThemeMode.light ? Icons.light_mode : tm == ThemeMode.dark ? Icons.dark_mode : Icons.brightness_auto, t: l10n.themeLabel, s: tm == ThemeMode.light ? l10n.themeLight : tm == ThemeMode.dark ? l10n.themeDark : l10n.themeSystem, onTap: () => themeModeNotifier.setMode(tm == ThemeMode.system ? ThemeMode.light : tm == ThemeMode.light ? ThemeMode.dark : ThemeMode.system)),
            _tile(compact: compact, i: Icons.density_medium, t: l10n.uiDensityLabel, s: s.isCompact ? 'Compact (Default)' : 'Comfortable', onTap: () => AppUI.showSelectionDialog<String>(context, title: l10n.uiDensityLabel, currentValue: s.cardDensity, options: const [(value: 'compact', title: 'Compact (Default)', subtitle: 'High-density layout for menus, dashboard & cards', icon: null, iconColor: null), (value: 'comfortable', title: 'Comfortable', subtitle: 'Relaxed padding & taller controls', icon: null, iconColor: null)], onSelected: s.setCardDensity)),
            _swt(compact: compact, i: Icons.unfold_more_outlined, t: l10n.settTapToExpand, s: 'Tap order, PO & bulk payment cards to expand or collapse details', v: s.expandOrderCardBreakdown, onChange: s.setExpandOrderCardBreakdown),
            _tile(compact: compact, i: Icons.text_fields, t: l10n.fontSizeLabel, s: s.fontSize == 'small' ? 'Small (90%)' : s.fontSize == 'large' ? 'Large (115%)' : 'Medium (100% Default)', onTap: () => AppUI.showSelectionDialog<String>(context, title: l10n.fontSizeLabel, currentValue: s.fontSize, options: const [(value: 'small', title: 'Small', subtitle: '90%', icon: null, iconColor: null), (value: 'medium', title: 'Medium (Default)', subtitle: '100%', icon: null, iconColor: null), (value: 'large', title: 'Large', subtitle: '115%', icon: null, iconColor: null)], onSelected: s.setFontSize)),
            _tile(compact: compact, i: Icons.font_download_outlined, t: l10n.fontStyleLabel, s: _fontSubtitle(s), onTap: () => AppUI.showSelectionDialog<String>(context, title: l10n.fontStyleLabel, currentValue: s.fontFamily, options: const [(value: 'IBMPlexSansCondensed', title: 'Aptos Narrow (Default)', subtitle: 'Condensed high-density typography', icon: null, iconColor: null), (value: 'Roboto', title: 'Roboto', subtitle: 'Standard Material typography', icon: null, iconColor: null)], onSelected: s.setFontFamily)),
            const Divider(height: 1),

            _hdr(l10n.sectionBusiness, compact),
            _tile(
              compact: compact,
              i: Icons.currency_exchange,
              t: l10n.settRegionCurrencyBank,
              s: '${regionMeta(s.activeCountryCode)['name']} (${s.currencySymbol}) — Set per business',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessInfoScreen())),
            ),
            _tile(compact: compact, i: Icons.warning_amber_rounded, t: l10n.settOpenRentalAlert, s: 'Flag active rentals (no due date) after ${s.overdueDays} days', onTap: _showOverdueDaysDialog),
            _tile(compact: compact, i: Icons.price_check_outlined, t: l10n.settPaymentTolerance, s: s.paymentTolerance <= 0 ? 'Disabled (Exact payment required)' : 'Auto-clear ±${formatMoney(s.paymentTolerance)} difference', onTap: _showPaymentToleranceDialog),
            _tile(compact: compact, i: Icons.badge_outlined, t: l10n.settCustomerAutoId, s: 'Prefix: ${s.customerPrefix} (Next: ${s.customerPrefix}${s.customerSequence.toString().padLeft(4, '0')})', onTap: () => _showPartyPrefixDialog(partyType: 'Customer')),
            _tile(compact: compact, i: Icons.storefront_outlined, t: l10n.settSupplierAutoId, s: 'Prefix: ${s.supplierPrefix} (Next: ${s.supplierPrefix}${s.supplierSequence.toString().padLeft(4, '0')})', onTap: () => _showPartyPrefixDialog(partyType: 'Supplier')),
            _swt(compact: compact, i: Icons.draw_outlined, t: l10n.settProformaSignatures, s: 'Show signature lines on Proforma PDFs', v: s.showProformaSignatures, onChange: s.setShowProformaSignatures),
            _swt(compact: compact, i: Icons.draw, t: l10n.settInvoiceSignatures, s: 'Show signature lines on Final Invoices', v: s.showInvoiceSignatures, onChange: s.setShowInvoiceSignatures),
            _swt(compact: compact, i: Icons.image_outlined, t: l10n.settLogoOnThermal, s: 'Print business logo on 57mm thermal receipts', v: s.showLogoOnThermal, onChange: s.setShowLogoOnThermal),
            _swt(compact: compact, i: Icons.edit_document, t: l10n.settAllowInvoiceEditing, s: 'Modify finalized Invoices & received Vendor Bills', v: s.allowFinalInvoiceEditing, onChange: s.setAllowFinalInvoiceEditing),
            const Divider(height: 1),

            _hdr(l10n.sectionDashboard, compact),
            _swt(compact: compact, i: Icons.leaderboard_outlined, t: l10n.settTopCustomersByRevenue, s: 'Show Top 5 list on dashboard', v: s.showTopCustomersByRevenue, onChange: s.setShowTopCustomersByRevenue),
            _swt(compact: compact, i: Icons.history, t: l10n.settPaymentHistoryTimeStamp, s: 'Show time (AM/PM) in Payment History', v: s.showPaymentHistoryTime, onChange: s.setShowPaymentHistoryTime),
            const Divider(height: 1),

            _hdr(l10n.sectionNotifications, compact),
            _swt(compact: compact, i: Icons.alarm_on, t: l10n.settOverdueAlert, s: 'Alert for unreturned rentals (> ${s.overdueDays} days) & overdue PO deliveries', v: s.notifyOverdue, onChange: s.setNotifyOverdue),
            _swt(compact: compact, i: Icons.payments_outlined, t: l10n.settPendingPaymentReminder, s: 'Remind about due unpaid invoices & vendor bills', v: s.notifyPendingPayments, onChange: s.setNotifyPendingPayments),
            _hdr(l10n.sectionScheduledDigests, compact),
            _swt(compact: compact, i: Icons.summarize_outlined, t: l10n.settDailySummary, s: 'Snapshot of active orders, A/R & A/P dues', v: s.notifySummary, onChange: s.setNotifySummary),
            _infoBox('Fires once per app open, at most once per day.', compact),
            const Divider(height: 1),

            _hdr(l10n.sectionRegional, compact),
            _tile(
              compact: compact,
              i: Icons.language_outlined,
              t: l10n.languageLabel,
              s: _languageSubtitle(s, l10n),
              onTap: () => AppUI.showSelectionDialog<String>(
                context,
                title: l10n.languageLabel,
                currentValue: s.localeCode,
                options: [
                  (value: 'system', title: l10n.languageSystemDefault, subtitle: l10n.languageFollowsAndroid, icon: Icons.smartphone_outlined, iconColor: null),
                  (value: 'en', title: 'English', subtitle: null, icon: null, iconColor: null),
                  (value: 'es', title: 'Español', subtitle: 'Spanish', icon: null, iconColor: null),
                  (value: 'fr', title: 'Français', subtitle: 'French', icon: null, iconColor: null),
                  (value: 'pt', title: 'Português', subtitle: 'Portuguese', icon: null, iconColor: null),
                  (value: 'de', title: 'Deutsch', subtitle: 'German', icon: null, iconColor: null),
                  (value: 'id', title: 'Bahasa Indonesia', subtitle: 'Indonesian', icon: null, iconColor: null),
                ],
                onSelected: s.setLocaleCode,
              ),
            ),
            _tile(
              compact: compact,
              i: Icons.pin_outlined,
              t: l10n.numberFormatLabel,
              s: _numberFormatSubtitle(s),
              onTap: () => AppUI.showSelectionDialog<String>(
                context,
                title: l10n.numberFormatLabel,
                currentValue: s.numberFormat,
                options: const [
                  (value: 'auto', title: 'Match Business Region (Default)', subtitle: 'Uses Indian grouping for India, International elsewhere', icon: null, iconColor: null),
                  (value: 'en_IN', title: 'Indian (1,00,000.00)', subtitle: null, icon: null, iconColor: null),
                  (value: 'en_US', title: 'International (100,000.00)', subtitle: null, icon: null, iconColor: null),
                  (value: 'de_DE', title: 'European (100.000,00)', subtitle: null, icon: null, iconColor: null),
                ],
                onSelected: s.setNumberFormat,
              ),
            ),
            _tile(compact: compact, i: Icons.date_range_outlined, t: l10n.dateFormatLabel, s: 'Currently: ${s.dateFormat}', onTap: () => AppUI.showSelectionDialog<String>(context, title: l10n.dateFormatLabel, currentValue: s.dateFormat, options: const [(value: 'dd/MMM/yyyy', title: 'dd/MMM/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'dd/MM/yyyy', title: 'dd/MM/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'MM/dd/yyyy', title: 'MM/dd/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'yyyy-MM-dd', title: 'yyyy-MM-dd', subtitle: null, icon: null, iconColor: null)], onSelected: s.setDateFormat)),
            _tile(compact: compact, i: Icons.access_time, t: l10n.timeFormatLabel, s: s.timeFormat == '24h' ? '24-hour' : '12-hour (AM/PM)', onTap: () => AppUI.showSelectionDialog<String>(context, title: l10n.timeFormatLabel, currentValue: s.timeFormat, options: const [(value: '12h', title: '12-hour (AM/PM)', subtitle: null, icon: null, iconColor: null), (value: '24h', title: '24-hour', subtitle: null, icon: null, iconColor: null)], onSelected: s.setTimeFormat)),
            const Divider(height: 1),

            _hdr(l10n.sectionAbout, compact),
            ListTile(leading: Icon(Icons.construction, color: Theme.of(context).colorScheme.primary), title: const Text('Rental ERP', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Version $kAppVersion  |  Database v${DatabaseHelper.dbVersion}')),
            if (_isFdroid)
              _tile(
                compact: compact,
                i: Icons.system_update_alt_rounded,
                t: l10n.updFdroidTitle,
                s: l10n.updFdroidSubtitle,
                onTap: _showFdroidUpdateAdviceDialog,
              )
            else if (!_isPlay)
              _tile(
                compact: compact,
                i: Icons.system_update_alt_rounded,
                t: l10n.settCheckForUpdates,
                s: _checkingUpdate ? 'Checking GitHub & GitLab...' : 'Check GitHub & GitLab for new releases',
                trail: _checkingUpdate
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.chevron_right, size: 20),
                onTap: _checkingUpdate ? null : _checkForUpdates,
              ),
            _tile(compact: compact, i: Icons.privacy_tip_outlined, t: l10n.privacyTermsLabel, s: (_isFdroid || _isPlay) ? 'Offline-first policy & terms' : 'Offline-first policy, update notice & terms', onTap: _showPrivacyDialog),
            _tile(compact: compact, i: Icons.share, t: l10n.tellAFriendLabel, s: l10n.tellAFriendSubtitle, onTap: () => Share.share('Check out Rental ERP, a great offline tool for tracking inventory and invoices: https://rental-manager-ab0a02.gitlab.io/')),
          ],
        ),
      ),
    );
  }
}
