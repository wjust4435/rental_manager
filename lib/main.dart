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
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'demo_business_seeder.dart';

// ========Rental Manager App========
const String kAppVersion = '2.10.1';
const String kBuildFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'github');
bool get kIsFdroidBuild => kBuildFlavor.toLowerCase() == 'fdroid';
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
  bool   _showTopCustomersByRevenue = false;
  bool   _showPaymentHistoryTime = true;
  bool   _showProformaSignatures = true;
  bool   _showInvoiceSignatures  = false;
  bool   _notifyOverdue      = true;
  bool   _notifyPendingPayments = true;
  bool   _notifySummary      = false;
  String _appIcon            = 'icon2';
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
  String get appIcon             => _appIcon;
  int    get overdueDays         => _overdueDays;
  double get paymentTolerance    => _paymentTolerance;
  String get cardDensity         => _cardDensity;
  bool   get isCompact           => _cardDensity == 'compact';
  String get fontSize            => _fontSize;
  String get fontFamily          => _fontFamily;
  bool   get showLogoOnThermal   => _showLogoOnThermal;
  String get dateFormat          => _dateFormat;
  String get timeFormat          => _timeFormat;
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
      if (!_dirtyKeys.contains('showTopCustomersByRevenue')) _showTopCustomersByRevenue = p.getBool('showTopCustomersByRevenue')   ?? false;
      if (!_dirtyKeys.contains('showPaymentHistoryTime'))    _showPaymentHistoryTime    = p.getBool('showPaymentHistoryTime')      ?? true;
      if (!_dirtyKeys.contains('showProformaSignatures'))    _showProformaSignatures    = p.getBool('showProformaSignatures')      ?? p.getBool('showPdfSignatures') ?? true;
      if (!_dirtyKeys.contains('showInvoiceSignatures'))     _showInvoiceSignatures     = p.getBool('showInvoiceSignatures')       ?? p.getBool('showPdfSignatures') ?? false;
      if (!_dirtyKeys.contains('notifyOverdue'))             _notifyOverdue             = p.getBool('notifyOverdue')               ?? true;
      if (!_dirtyKeys.contains('notifyPendingPayments'))     _notifyPendingPayments     = p.getBool('notifyPendingPayments')       ?? true;
      if (!_dirtyKeys.contains('notifySummary'))             _notifySummary             = p.getBool('notifySummary')               ?? false;
      if (!_dirtyKeys.contains('appIcon')) {
        final savedIcon = p.getString('appIcon') ?? 'icon2';
        _appIcon = savedIcon == 'default' ? 'icon2' : savedIcon;
      }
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
        await p.setBool('showTopCustomersByRevenue', _showTopCustomersByRevenue);
        await p.setBool('showPaymentHistoryTime', _showPaymentHistoryTime);
        await p.setBool('showProformaSignatures', _showProformaSignatures);
        await p.setBool('showInvoiceSignatures',  _showInvoiceSignatures);
        await p.setBool('notifyOverdue',         _notifyOverdue);
        await p.setBool('notifyPendingPayments', _notifyPendingPayments);
        await p.setBool('notifySummary',         _notifySummary);
        await p.setString('appIcon',             _appIcon);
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
  Future<void> setDateFormat(String v)          => _updateField('dateFormat', () => _dateFormat = v);
  Future<void> setTimeFormat(String v)          => _updateField('timeFormat', () => _timeFormat = v);
  Future<void> setShowTopCustomersByRevenue(bool v) => _updateField('showTopCustomersByRevenue', () => _showTopCustomersByRevenue = v);
  Future<void> setShowPaymentHistoryTime(bool v) => _updateField('showPaymentHistoryTime', () => _showPaymentHistoryTime = v);
  Future<void> setShowProformaSignatures(bool v) => _updateField('showProformaSignatures', () => _showProformaSignatures = v);
  Future<void> setShowInvoiceSignatures(bool v)  => _updateField('showInvoiceSignatures', () => _showInvoiceSignatures = v);
  Future<void> setNotifyOverdue(bool v)         => _updateField('notifyOverdue', () => _notifyOverdue = v);
  Future<void> setNotifyPendingPayments(bool v) => _updateField('notifyPendingPayments', () => _notifyPendingPayments = v);
  Future<void> setNotifySummary(bool v)         => _updateField('notifySummary', () => _notifySummary = v);
  Future<void> setAppIcon(String v)             => _updateField('appIcon', () => _appIcon = v);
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

String formatMoney(num value, {int decimals = 2, bool withSymbol = true, bool absolute = false}) {
  final v = absolute ? value.abs() : value;
  final text = NumberFormat.currency(
    locale: appLocaleTag,
    symbol: '',
    decimalDigits: decimals,
  ).format(v).trim();
  return withSymbol ? '$curr$text' : text;
}

String formatDateByPreference(DateTime dt) {
  switch (appSettingsNotifier.dateFormat) {
    case 'dd/MM/yyyy':
      return DateFormat('dd/MM/yyyy').format(dt);
    case 'MM/dd/yyyy':
      return DateFormat('MM/dd/yyyy').format(dt);
    case 'yyyy-MM-dd':
      return DateFormat('yyyy-MM-dd').format(dt);
    case 'dd/MMM/yyyy':
    default:
      return DateFormat('dd/MMM/yyyy').format(dt);
  }
}

String formatTimeByPreference(DateTime dt) {
  if (appSettingsNotifier.timeFormat == '24h') {
    return DateFormat('HH:mm').format(dt);
  }
  return DateFormat('h:mm a').format(dt);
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
class AppUpdateRelease {
  final String version;
  final String source;
  final String releaseUrl;
  final String notes;
  final List<({String name, String url})> apkAssets;
  const AppUpdateRelease({
    required this.version,
    required this.source,
    required this.releaseUrl,
    required this.notes,
    required this.apkAssets,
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
      for (final a in assetsRaw) {
        if (a is Map<String, dynamic>) {
          final name = a['name']?.toString() ?? '';
          final url = a['browser_download_url']?.toString() ?? '';
          if (name.toLowerCase().endsWith('.apk') && url.isNotEmpty) {
            apks.add((name: name, url: url));
          }
        }
      }
      return AppUpdateRelease(
        version: normalizeVersion(tag),
        source: 'GitHub',
        releaseUrl: rel['html_url']?.toString() ?? githubReleasesWeb,
        notes: (rel['body']?.toString() ?? '').trim(),
        apkAssets: apks,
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

  static ({String name, String url})? pickPreferredApk(List<({String name, String url})> apks) {
    if (apks.isEmpty) return null;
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

  static Future<AppUpdateCheckResult> checkForUpdates() async {
    if (kIsFdroidBuild) {
      return const AppUpdateCheckResult(error: 'Updates are managed through F-Droid in this build.');
    }
    final errors = <String>[];
    final results = await Future.wait([
      _checkGitHub(errors: errors),
      _checkGitLab(errors: errors),
    ]);
    final candidates = results.whereType<AppUpdateRelease>().toList();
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
  static const String _channelName = 'Rental Manager Alerts';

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
    final db = await DatabaseHelper.getDatabase();
    final cutoff = DatabaseHelper.isoDate(DateTime.now().subtract(Duration(days: days)));
    final rentalRows = await db.rawQuery(
      "SELECT COUNT(*) as c FROM rentals WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0 AND ((COALESCE(expectedReturnDate, '') != '' AND date(expectedReturnDate) < date('now', 'localtime')) OR (COALESCE(expectedReturnDate, '') = '' AND checkoutDate <= ?))",
      [cutoff],
    );
    final poRows = await db.rawQuery(
      "SELECT COUNT(*) as c FROM purchase_orders WHERE COALESCE(isReceived, 0) = 0 AND COALESCE(isCancelled, 0) = 0 AND COALESCE(expectedDeliveryDate, '') != '' AND date(expectedDeliveryDate) < date('now', 'localtime')",
    );
    final rentalCount = rentalRows.first['c'] as int? ?? 0;
    final poCount = poRows.first['c'] as int? ?? 0;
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
      title = 'Overdue PO Deliveries';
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
      title = 'Vendor Bills Unpaid';
      body = '${apPending.length} vendor bill${apPending.length > 1 ? 's' : ''} unpaid - total payable: ${formatMoney(apTotal, decimals: 0)}.';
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
        channelDescription: 'Rental manager alerts and reminders',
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

// ========Database Helper========
class DatabaseHelper {
  static const int _dbVersion = 52;
  static Database? _db;
  static Future<Database>? _dbFuture;
  static String _activeDbFile = 'rental_manager_v1.db';

  static double poBalance(Map<String, dynamic> po) {
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    if (isCancelled) {
      final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
      return -ap;
    }
    final eff = effectivePOFinancials(po);
    return eff.balance;
  }

  static List<Map<String, dynamic>> parsePoItemsSummary(Map<String, dynamic> po) {
    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final itemsSummary = po['itemsSummary'] as String? ?? '';
    final List<Map<String, dynamic>> parsedItems = [];
    if (itemsSummary.isEmpty) return parsedItems;
    for (final line in itemsSummary.split('^')) {
      final parts = line.split('|');
      if (parts.length < 4) continue;
      final qty = int.tryParse(parts[1]) ?? 0;
      final recQty = parts.length >= 8 ? (int.tryParse(parts[7]) ?? (isReceived ? qty : 0)) : (isReceived ? qty : 0);
      parsedItems.add({
        'id': parts.length >= 9 ? (int.tryParse(parts[8]) ?? 0) : 0,
        'itemId': parts.length >= 10 ? (int.tryParse(parts[9]) ?? 0) : 0,
        'itemName': parts[0],
        'qty': qty,
        'receivedQty': recQty,
        'damagedQty': parts.length >= 11 ? (int.tryParse(parts[10]) ?? 0) : 0,
        'unitCost': double.tryParse(parts[2]) ?? 0.0,
        'lineTotal': double.tryParse(parts[3]) ?? 0.0,
        'taxRate': parts.length >= 5 ? (double.tryParse(parts[4]) ?? 0.0) : 0.0,
        'taxAmount': parts.length >= 6 ? (double.tryParse(parts[5]) ?? 0.0) : 0.0,
        'taxCode': parts.length >= 7 ? parts[6] : '',
        'receivedDate': parts.length >= 12 ? parts[11].trim() : '',
        'billingUnit': parts.length >= 13 && parts[12].trim() == 'month' ? 'month' : 'day',
      });
    }
    parsedItems.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
    return parsedItems;
  }

  static ({
    bool isRental,
    bool isDayZero,
    int dayCount,
    double subtotal,
    double taxAmount,
    double grandTotal,
    double balance,
  }) effectivePOFinancials(Map<String, dynamic> po, {List<Map<String, dynamic>>? explicitItems}) {
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final isRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final ro = isCancelled ? 0.0 : ((po['roundOff'] as num?)?.toDouble() ?? 0.0);

    if (isCancelled) {
      return (
        isRental: isRental,
        isDayZero: false,
        dayCount: 0,
        subtotal: 0.0,
        taxAmount: 0.0,
        grandTotal: 0.0,
        balance: -ap,
      );
    }

    if (!isRental || isReceived) {
      final sub = (po['subtotal'] as num?)?.toDouble() ?? 0.0;
      final tax = (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      final gt = (po['grandTotal'] as num?)?.toDouble() ?? 0.0;
      return (
        isRental: isRental,
        isDayZero: false,
        dayCount: isRental
            ? RentalUtils.calculateChargeDays(po['orderDate'] as String?, po['receivedDate'] as String?, 1)
            : 0,
        subtotal: sub,
        taxAmount: tax,
        grandTotal: gt,
        balance: (gt + ro) - ap,
      );
    }

    final orderDateStr = po['orderDate'] as String? ?? '';
    final orderDt = DateTime.tryParse(orderDateStr);
    final nowDt = DateTime.now();
    final pureToday = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final pureOrder = orderDt != null ? DateTime(orderDt.year, orderDt.month, orderDt.day) : pureToday;
    final isDayZero = !pureToday.isAfter(pureOrder);
    final dayCount = isDayZero ? 0 : RentalUtils.calculateChargeDays(orderDateStr, null, 0);

    final items = explicitItems ?? parsePoItemsSummary(po);
    if (items.isEmpty) {
      final sub = (po['subtotal'] as num?)?.toDouble() ?? 0.0;
      final tax = (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      final gt = (po['grandTotal'] as num?)?.toDouble() ?? 0.0;
      return (
        isRental: true,
        isDayZero: isDayZero,
        dayCount: dayCount,
        subtotal: isDayZero ? 0.0 : sub,
        taxAmount: isDayZero ? 0.0 : tax,
        grandTotal: isDayZero ? 0.0 : gt,
        balance: ((isDayZero ? 0.0 : gt) + ro) - ap,
      );
    }

    if (isDayZero) {
      return (
        isRental: true,
        isDayZero: true,
        dayCount: 0,
        subtotal: 0.0,
        taxAmount: 0.0,
        grandTotal: 0.0,
        balance: ro - ap,
      );
    }

    final taxMode = (po['taxMode'] as String? ?? 'exclusive').toLowerCase();
    final discount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
    double sub = 0.0;
    double tax = 0.0;
    double preDiscGrand = 0.0;

    for (final it in items) {
      final qty = (it['qty'] as num?)?.toInt() ?? 0;
      final rate = (it['unitCost'] as num?)?.toDouble() ?? 0.0;
      final unit = ((it['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
      final tRate = (it['taxRate'] as num?)?.toDouble() ?? 0.0;
      final lineRaw = RentalUtils.calculateLineRent({
        'qty': qty,
        'rentalRate': rate,
        'billingUnit': unit,
        'checkoutDate': orderDateStr,
        'returnDate': null,
        'returned': 0,
      });
      if (tRate <= 0) {
        sub += lineRaw;
        preDiscGrand += lineRaw;
      } else if (taxMode == 'inclusive') {
        final base = lineRaw / (1.0 + tRate / 100.0);
        sub += base;
        tax += (lineRaw - base);
        preDiscGrand += lineRaw;
      } else {
        final t = lineRaw * (tRate / 100.0);
        sub += lineRaw;
        tax += t;
        preDiscGrand += lineRaw + t;
      }
    }

    final gt = (preDiscGrand + penalty - discount).clamp(0.0, double.infinity);
    return (
      isRental: true,
      isDayZero: false,
      dayCount: dayCount,
      subtotal: sub,
      taxAmount: tax,
      grandTotal: gt,
      balance: (gt + ro) - ap,
    );
  }

  // Financial Reversal Logic for Procurement & Vendor Rentals
  static Future<void> cancelPurchaseOrder(int poId) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      final po = (await txn.query('purchase_orders', where: 'id = ?', whereArgs: [poId])).firstOrNull;
      if (po != null && (po['isCancelled'] as int? ?? 0) == 0) {
        final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
        final isReceived = (po['isReceived'] as int? ?? 1) == 1;
        if (!isVendorRental) {
          final items = await txn.query('purchase_order_items', where: 'poId = ?', whereArgs: [poId]);
          for (var item in items) {
            final qty = item['qty'] as int? ?? 0;
            final rec = item['receivedQty'] as int? ?? 0;
            final dmg = item['damagedQty'] as int? ?? 0;
            final effectiveReceived = (isReceived && rec == 0 && dmg == 0) ? qty : rec;
            if (effectiveReceived > 0) {
              final itemRow = (await txn.rawQuery(
                'SELECT total, rented, COALESCE(lostQty, 0) as lostQty, name FROM items WHERE id = ?',
                [item['itemId']],
              )).firstOrNull;
              if (itemRow != null) {
                final total = itemRow['total'] as int? ?? 0;
                final rented = itemRow['rented'] as int? ?? 0;
                final lostQty = itemRow['lostQty'] as int? ?? 0;
                final itemName = itemRow['name'] as String? ?? 'Item #${item['itemId']}';
                if (total - effectiveReceived < rented + lostQty) {
                  throw Exception(
                    'Cannot cancel PO: reversing $effectiveReceived unit(s) of "$itemName" would drop serviceable stock below $rented currently rented unit(s).',
                  );
                }
              }
              await txn.rawUpdate('UPDATE items SET total = MAX(0, total - ?) WHERE id = ?', [effectiveReceived, item['itemId']]);
            }
          }
        }
        await txn.update('purchase_orders', {'isCancelled': 1}, where: 'id = ?', whereArgs: [poId]);
      }
    });
  }

  static Future<void> _ensureVendorPaymentLogsTableExists(dynamic db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS vendor_payment_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        poId INTEGER NOT NULL,
        amount REAL NOT NULL,
        method TEXT NOT NULL,
        paidAt TEXT NOT NULL,
        batchId TEXT DEFAULT '',
        referenceNo TEXT DEFAULT '',
        discount REAL DEFAULT 0,
        roundOff REAL DEFAULT 0
      )
    ''');
  }

  static Future<List<Map<String, dynamic>>> getVendorPaymentHistory({String? poNumber, int? poId}) async {
    final db = await getDatabase();
    await _ensureVendorPaymentLogsTableExists(db);

    String where = '';
    List<dynamic> args = [];
    if (poNumber != null && poNumber.isNotEmpty) {
      where = 'WHERE po.poNumber = ?';
      args.add(poNumber);
    } else if (poId != null) {
      where = 'WHERE po.id = ?';
      args.add(poId);
    }

    return await db.rawQuery('''
          SELECT v.*, po.poNumber, COALESCE(po.billNumber, '') as billNumber, po.isCancelled, c.name as supplierName,
                 (SELECT MIN(id) FROM vendor_payment_logs v2 WHERE v2.poId = v.poId) AS firstLogId
          FROM vendor_payment_logs v
          JOIN purchase_orders po ON v.poId = po.id
          LEFT JOIN customers c ON po.supplierId = c.id
          $where
          ORDER BY v.paidAt DESC, v.id DESC
        ''', args);
  }

  static Future<String> getActiveDbFile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
  }

  static Future<void> loadOrResetDemoBusiness({bool reset = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await closeDatabase();
    final dir = await getApplicationDocumentsDirectory();
    final demoFile = File('${dir.path}/${DemoBusinessSeeder.dbFileName}');
    final mediaDir = await getBusinessMediaDir(DemoBusinessSeeder.dbFileName);

    if (reset) {
      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        final f = File('${demoFile.path}$suffix');
        if (await f.exists()) {
          try { await f.delete(); } catch (_) {}
        }
      }
      if (await mediaDir.exists()) {
        try { await mediaDir.delete(recursive: true); } catch (_) {}
      }
    }

    _activeDbFile = DemoBusinessSeeder.dbFileName;
    await prefs.setString('active_db_file', DemoBusinessSeeder.dbFileName);
    await prefs.setString('display_name_${DemoBusinessSeeder.dbFileName}', DemoBusinessSeeder.displayName);

    final db = await getDatabase();
    final itemCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM items')) ?? 0;
    final partyCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM customers')) ?? 0;
    final bizRows = await db.query('business_info', columns: ['name'], where: 'id = 1');
    final bizName = bizRows.isNotEmpty ? (bizRows.first['name'] as String? ?? '').trim() : '';

    if (reset || (itemCount == 0 && partyCount == 0 && bizName.isEmpty)) {
      await DemoBusinessSeeder.seedDatabase(db, mediaDir);
    }
    await getBusinessInfo();
  }

  static Future<bool> deleteBusinessAccount(String dbFileName) async {
    if (dbFileName == DemoBusinessSeeder.dbFileName) return false;
    final prefs = await SharedPreferences.getInstance();
    final currentActive = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    if (dbFileName == currentActive) return false;

    final accounts = (prefs.getStringList('registered_accounts') ?? ['rental_manager_v1.db'])
        .where((f) => f != DemoBusinessSeeder.dbFileName)
        .toList();
    if (accounts.isEmpty) accounts.add('rental_manager_v1.db');
    if (accounts.length <= 1) return false;

    final docs = await getApplicationDocumentsDirectory();
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${docs.path}/$dbFileName$suffix');
      if (await f.exists()) {
        try { await f.delete(); } catch (_) {}
      }
    }
    final mediaDir = Directory('${docs.path}/media/${_dbMediaKey(dbFileName)}');
    if (await mediaDir.exists()) {
      try { await mediaDir.delete(recursive: true); } catch (_) {}
    }

    accounts.remove(dbFileName);
    await prefs.setStringList('registered_accounts', accounts);
    await prefs.remove('display_name_$dbFileName');
    return true;
  }

  static Future<void> closeDatabase() async {
    _cachedBizInfo = null;
    final pending = _dbFuture;
    _dbFuture = null;
    if (pending != null) {
      try {
        final opened = await pending;
        if (opened.isOpen) await opened.close();
      } catch (_) {}
    }
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  static Future<Database> getDatabase() {
    if (_db != null && _db!.isOpen) return Future.value(_db!);
    return _dbFuture ??= _openDatabaseInternal().catchError((Object e) {
      _dbFuture = null;
      throw e;
    });
  }

  static Future<Database> _openDatabaseInternal() async {
    final prefs = await SharedPreferences.getInstance();
    _activeDbFile = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$_activeDbFile';
    final db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, v) async {
        await db.execute(
            "CREATE TABLE items(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, category TEXT DEFAULT 'General', total INTEGER NOT NULL DEFAULT 0, rented INTEGER DEFAULT 0, lostQty INTEGER DEFAULT 0, notes TEXT DEFAULT '', purchasePrice REAL DEFAULT 0, purchaseDate TEXT DEFAULT '', expectedLifeMonths INTEGER DEFAULT 0, supplierId INTEGER DEFAULT NULL, defaultTaxRate REAL DEFAULT NULL, taxCode TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day', defaultRentalRate REAL DEFAULT NULL, defaultSalePrice REAL DEFAULT NULL)"
        );
        await db.execute(
            "CREATE TABLE rentals(id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER, orderId INTEGER, customerId INTEGER, contractor TEXT, phone TEXT, phone2 TEXT DEFAULT '', address TEXT, advanceDeposit REAL DEFAULT 0, discount REAL DEFAULT 0, roundOff REAL DEFAULT 0, badDebt REAL DEFAULT 0, qty INTEGER, checkoutDate TEXT, rentalRate REAL DEFAULT 0, returned INTEGER DEFAULT 0, returnDate TEXT, notes TEXT DEFAULT '', isSettled INTEGER DEFAULT 0, paymentMethod TEXT DEFAULT '', penaltyFee REAL DEFAULT 0, damagedQty INTEGER DEFAULT 0, isCancelled INTEGER DEFAULT 0, invoiceNumber TEXT DEFAULT '', voidedAt TEXT DEFAULT '', taxRate REAL DEFAULT NULL, taxType TEXT DEFAULT '', taxMode TEXT DEFAULT '', taxCode TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day', expectedReturnDate TEXT DEFAULT '', orderType TEXT DEFAULT 'rental')"
        );
        await db.execute(
            "CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, customerNumber TEXT DEFAULT '', name TEXT, phone TEXT, phone2 TEXT DEFAULT '', email TEXT DEFAULT '', address TEXT, notes TEXT DEFAULT '', joinedDate TEXT DEFAULT '', isBlacklisted INTEGER DEFAULT 0, partyType TEXT DEFAULT 'Customer', taxRegNo TEXT DEFAULT '', bankName TEXT DEFAULT '', bankAccountName TEXT DEFAULT '', bankAccountNo TEXT DEFAULT '', bankCode TEXT DEFAULT '', bankExtra TEXT DEFAULT '', upiId TEXT DEFAULT '', upiName TEXT DEFAULT '', paymentLink TEXT DEFAULT '', paymentTermDays INTEGER DEFAULT NULL)"
        );
        await db.execute(
            "CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, customerId INTEGER, customerName TEXT, createdDate TEXT, proformaNumber TEXT DEFAULT '', invoiceNumber TEXT DEFAULT '', customerRefNo TEXT DEFAULT '', voidedAt TEXT DEFAULT '', taxType TEXT DEFAULT 'none', taxRate REAL DEFAULT 0, taxMode TEXT DEFAULT 'exclusive', taxRegNo TEXT DEFAULT '', paymentTermDays INTEGER DEFAULT NULL, dueDate TEXT DEFAULT '', orderType TEXT DEFAULT 'rental')"
        );
        await db.execute(
            "CREATE TABLE payment_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, orderId INTEGER, fallbackRentalId INTEGER, amount REAL NOT NULL, method TEXT DEFAULT '', paidAt TEXT DEFAULT '', isCleared INTEGER DEFAULT 0, batchId TEXT DEFAULT '', referenceNo TEXT DEFAULT '', discount REAL DEFAULT 0, roundOff REAL DEFAULT 0, isRecovery INTEGER DEFAULT 0)"
        );
        await db.execute(
            "CREATE TABLE vendor_payment_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER NOT NULL, amount REAL NOT NULL, method TEXT NOT NULL, paidAt TEXT NOT NULL, batchId TEXT DEFAULT '', referenceNo TEXT DEFAULT '', discount REAL DEFAULT 0, roundOff REAL DEFAULT 0)"
        );
        await db.execute(
            "CREATE TABLE business_info(id INTEGER PRIMARY KEY, name TEXT DEFAULT '', phone TEXT DEFAULT '', phone2 TEXT DEFAULT '', email TEXT DEFAULT '', address TEXT DEFAULT '', upiId TEXT DEFAULT '', upiName TEXT DEFAULT '', taxProfile TEXT DEFAULT 'No Tax', taxType TEXT DEFAULT 'none', taxRate REAL DEFAULT 0, taxMode TEXT DEFAULT 'exclusive', taxRegNo TEXT DEFAULT '', fyStartMonth INTEGER DEFAULT 4, logoPath TEXT DEFAULT '', countryCode TEXT DEFAULT 'IN', currencySymbol TEXT DEFAULT '\\u20B9', bankName TEXT DEFAULT '', bankAccountName TEXT DEFAULT '', bankAccountNo TEXT DEFAULT '', bankCode TEXT DEFAULT '', bankExtra TEXT DEFAULT '', paymentLink TEXT DEFAULT '')"
        );
        await db.execute(
            "CREATE TABLE sequences(seqKey TEXT PRIMARY KEY, seqValue INTEGER)"
        );
        await db.execute(
            "CREATE TABLE expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL, paymentMethod TEXT, vendor TEXT, receiptPath TEXT, notes TEXT)"
        );
        await db.execute(
            "CREATE TABLE suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, vendorNumber TEXT DEFAULT '', name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)"
        );
        await db.execute(
            "CREATE TABLE purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '', orderDate TEXT, receivedDate TEXT DEFAULT '', expectedDeliveryDate TEXT DEFAULT '', isReceived INTEGER DEFAULT 1, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, discount REAL DEFAULT 0, penaltyFee REAL DEFAULT 0, grandTotal REAL DEFAULT 0, roundOff REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT, isCancelled INTEGER DEFAULT 0, taxType TEXT DEFAULT 'none', taxMode TEXT DEFAULT 'exclusive', paymentTermDays INTEGER DEFAULT NULL, dueDate TEXT DEFAULT '', orderType TEXT DEFAULT 'purchase')"
        );
        await db.execute(
            "CREATE TABLE purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, receivedQty INTEGER DEFAULT 0, damagedQty INTEGER DEFAULT 0, unitCost REAL, lineTotal REAL, taxRate REAL DEFAULT 0, taxAmount REAL DEFAULT 0, taxCode TEXT DEFAULT '', receivedDate TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day')"
        );
        await db.execute(
            "CREATE TABLE attachments(id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId INTEGER NOT NULL, attachmentUuid TEXT NOT NULL, storedRelPath TEXT NOT NULL, originalName TEXT NOT NULL, mimeType TEXT DEFAULT '', byteSize INTEGER DEFAULT 0, sha256 TEXT DEFAULT '', notes TEXT DEFAULT '', createdAt TEXT NOT NULL)"
        );

        await db.insert('business_info', {
          'id': 1, 'name': '', 'phone': '', 'phone2': '', 'email': '', 'address': '', 'upiId': '', 'upiName': '',
          'taxProfile': 'No Tax', 'taxType': 'none', 'taxRate': 0.0, 'taxMode': 'exclusive', 'taxRegNo': '', 'fyStartMonth': 4, 'logoPath': '',
          'countryCode': 'IN', 'currencySymbol': '\u20B9', 'bankName': '', 'bankAccountName': '', 'bankAccountNo': '', 'bankCode': '', 'bankExtra': '', 'paymentLink': '',
        });
        await db.execute("CREATE INDEX IF NOT EXISTS idx_items_name ON items(name)");
        await db.execute("CREATE INDEX IF NOT EXISTS idx_rentals_checkout ON rentals(checkoutDate)");
        await db.execute("CREATE INDEX IF NOT EXISTS idx_rentals_returned ON rentals(returned)");
        await db.execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_order ON payment_logs(orderId)");
        await db.execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_fallback ON payment_logs(fallbackRentalId)");
        await db.execute("CREATE INDEX IF NOT EXISTS idx_attachments_entity ON attachments(entityType, entityId)");
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 29) {
          try {
            await db.execute("CREATE TABLE suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)");
            await db.execute("ALTER TABLE items ADD COLUMN supplierId INTEGER DEFAULT NULL");
          } catch (e, st) { debugPrint('Migration v29 error: $e\n$st'); }
        }

        if (oldV < 30) {
          try {
            await db.execute("CREATE TABLE purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, orderDate TEXT, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT)");
            await db.execute("CREATE TABLE purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, unitCost REAL, lineTotal REAL)");
          } catch (e, st) { debugPrint('Migration v30 error: $e\n$st'); }
        }

        if (oldV < 31) {
          try {
            await db.execute("ALTER TABLE purchase_orders ADD COLUMN billNumber TEXT DEFAULT ''");
          } catch (e, st) { debugPrint('Migration v31 error: $e\n$st'); }
        }

        if (oldV < 32) {
          try {
            // FINANCIAL SYNC: Ensure existing databases have the cancellation flag for POs
            await db.execute("ALTER TABLE purchase_orders ADD COLUMN isCancelled INTEGER DEFAULT 0");
          } catch (e, st) { debugPrint('Migration v32 error: $e\n$st'); }
        }

        if (oldV < 33) {
          try {
            // HEALING MIGRATION: Restore any missing schemas deleted between v23-v28 in v2.8.1
            // 1. Ensure all auxiliary tables exist safely
            await db.execute("CREATE TABLE IF NOT EXISTS sequences(seqKey TEXT PRIMARY KEY, seqValue INTEGER)");
            await db.execute("CREATE TABLE IF NOT EXISTS expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL, paymentMethod TEXT, vendor TEXT, receiptPath TEXT, notes TEXT)");
            await db.execute("CREATE TABLE IF NOT EXISTS suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)");
            await db.execute("CREATE TABLE IF NOT EXISTS purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '', orderDate TEXT, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT, isCancelled INTEGER DEFAULT 0)");
            await db.execute("CREATE TABLE IF NOT EXISTS purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, unitCost REAL, lineTotal REAL)");
            await db.execute("CREATE TABLE IF NOT EXISTS vendor_payment_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER NOT NULL, amount REAL NOT NULL, method TEXT NOT NULL, paidAt TEXT NOT NULL)");
            await db.execute("CREATE TABLE IF NOT EXISTS maintenance_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER NOT NULL, description TEXT NOT NULL, cost REAL NOT NULL, logDate TEXT NOT NULL, FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE)");

            // 2. Universalized abstract to safely patch missing columns
            Future<void> safeAddColumn(String table, String definition) async {
              try {
                await db.execute("ALTER TABLE $table ADD COLUMN $definition");
              } catch (_) {
                // Ignore duplicate column errors if the user already has it
              }
            }

            // 3. Apply schema patches for data integrity
            await safeAddColumn("items", "supplierId INTEGER DEFAULT NULL");
            await safeAddColumn("purchase_orders", "billNumber TEXT DEFAULT ''");
            await safeAddColumn("purchase_orders", "isCancelled INTEGER DEFAULT 0");
            await safeAddColumn("rentals", "isCancelled INTEGER DEFAULT 0");
            await safeAddColumn("rentals", "invoiceNumber TEXT DEFAULT ''");
            await safeAddColumn("rentals", "voidedAt TEXT DEFAULT ''");
            await safeAddColumn("orders", "invoiceNumber TEXT DEFAULT ''");
            await safeAddColumn("orders", "voidedAt TEXT DEFAULT ''");
            await safeAddColumn("customers", "partyType TEXT DEFAULT 'Customer'");
            await safeAddColumn("customers", "taxRegNo TEXT DEFAULT ''");

            // 4. Financial & Tax System columns
            await safeAddColumn("business_info", "taxProfile TEXT DEFAULT 'No Tax'");
            await safeAddColumn("business_info", "taxType TEXT DEFAULT 'none'");
            await safeAddColumn("business_info", "taxRate REAL DEFAULT 0");
            await safeAddColumn("business_info", "taxMode TEXT DEFAULT 'exclusive'");
            await safeAddColumn("business_info", "taxRegNo TEXT DEFAULT ''");
            await safeAddColumn("business_info", "fyStartMonth INTEGER DEFAULT 4");

          } catch (e, st) {
            debugPrint('Critical Migration v33 error: $e\n$st');
          }
        }

        if (oldV < 34) {
          try {
            // FINANCIAL SYNC: Add explicit type to ledger to support non-operational revenues
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("expenses", "type TEXT DEFAULT 'Expense'");
          } catch (e, st) {
            debugPrint('Migration v34 error: $e\n$st');
          }
        }

        if (oldV < 35) {
          try {
            // FINANCIAL IMMUTABILITY: Freeze tax settings at the time of order creation.
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("orders", "taxType TEXT DEFAULT 'none'");
            await safeAddColumn("orders", "taxRate REAL DEFAULT 0");
            await safeAddColumn("orders", "taxMode TEXT DEFAULT 'exclusive'");
            await safeAddColumn("orders", "taxRegNo TEXT DEFAULT ''");

            // HEALING PATCH: Copy current business tax settings to all legacy orders
            // to preserve their exact financial state before this update.
            final bizRows = await db.query('business_info', where: 'id=1');
            if (bizRows.isNotEmpty) {
              final biz = bizRows.first;
              await db.update('orders', {
                'taxType': biz['taxType'] ?? 'none',
                'taxRate': biz['taxRate'] ?? 0.0,
                'taxMode': biz['taxMode'] ?? 'exclusive',
                'taxRegNo': biz['taxRegNo'] ?? ''
              }, where: "taxType = 'none' OR taxType IS NULL");
            }
          } catch (e, st) {
            debugPrint('Migration v35 error: $e\n$st');
          }
        }

        if (oldV < 36) {
          try {
            await db.rawUpdate("UPDATE orders SET taxType = 'none', taxRate = 0, taxRegNo = ''");
          } catch (e, st) {
            debugPrint('Migration v36 error: $e\n$st');
          }
        }

        if (oldV < 37) {
          try {
            // CPA HEALING SCRIPT: Prevent historical settled invoices from "zombifying" due to the strict midnight-to-midnight day calculation fix. Any unpaid variance on already-settled items is absorbed into the discount ledger, permanently locking the balance to exactly $0.00.
            await db.rawUpdate('''
              UPDATE rentals 
              SET discount = (
                (qty * rentalRate * MAX(1, CAST(julianday(date(IFNULL(NULLIF(returnDate, ''), date('now', 'localtime')))) - julianday(date(checkoutDate)) AS INTEGER))) 
                + penaltyFee - advanceDeposit - badDebt
              )
              WHERE isSettled = 1 AND isCancelled = 0
            ''');
          } catch (e, st) {
            debugPrint('Migration v37 error: $e\n$st');
          }
        }

        if (oldV < 38) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("customers", "customerNumber TEXT DEFAULT ''");
            await safeAddColumn("suppliers", "vendorNumber TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v38 error: $e\n$st');
          }
        }

        if (oldV < 39) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("business_info", "logoPath TEXT DEFAULT ''");
            await db.execute("CREATE TABLE IF NOT EXISTS attachments(id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId INTEGER NOT NULL, attachmentUuid TEXT NOT NULL, storedRelPath TEXT NOT NULL, originalName TEXT NOT NULL, mimeType TEXT DEFAULT '', byteSize INTEGER DEFAULT 0, sha256 TEXT DEFAULT '', notes TEXT DEFAULT '', createdAt TEXT NOT NULL)");
            await db.execute("CREATE INDEX IF NOT EXISTS idx_attachments_entity ON attachments(entityType, entityId)");
          } catch (e, st) {
            debugPrint('Migration v39 error: $e\n$st');
          }
        }

        if (oldV < 40) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            // Item-wise tax & daily/monthly billing unit
            await safeAddColumn("items", "defaultTaxRate REAL DEFAULT NULL");
            await safeAddColumn("items", "taxCode TEXT DEFAULT ''");
            await safeAddColumn("items", "billingUnit TEXT DEFAULT 'day'");

            // Immutable rental line snapshot (NULL taxRate = legacy invoice -> inherit orders.taxRate)
            await safeAddColumn("rentals", "taxRate REAL DEFAULT NULL");
            await safeAddColumn("rentals", "taxType TEXT DEFAULT ''");
            await safeAddColumn("rentals", "taxMode TEXT DEFAULT ''");
            await safeAddColumn("rentals", "taxCode TEXT DEFAULT ''");
            await safeAddColumn("rentals", "billingUnit TEXT DEFAULT 'day'");

            // PO item-wise tax symmetry
            await safeAddColumn("purchase_orders", "taxType TEXT DEFAULT 'none'");
            await safeAddColumn("purchase_orders", "taxMode TEXT DEFAULT 'exclusive'");
            await safeAddColumn("purchase_order_items", "taxRate REAL DEFAULT 0");
            await safeAddColumn("purchase_order_items", "taxAmount REAL DEFAULT 0");
            await safeAddColumn("purchase_order_items", "taxCode TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v40 error: $e\n$st');
          }
        }

        if (oldV < 41) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("purchase_orders", "isReceived INTEGER DEFAULT 1");
            await safeAddColumn("purchase_orders", "receivedDate TEXT DEFAULT ''");
            await safeAddColumn("purchase_order_items", "receivedQty INTEGER DEFAULT 0");
            await db.rawUpdate("UPDATE purchase_order_items SET receivedQty = qty WHERE poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)");
          } catch (e, st) {
            debugPrint('Migration v41 error: $e\n$st');
          }
        }

        if (oldV < 42) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("business_info", "countryCode TEXT DEFAULT 'IN'");
            await safeAddColumn("business_info", "currencySymbol TEXT DEFAULT ''");
            await safeAddColumn("business_info", "bankName TEXT DEFAULT ''");
            await safeAddColumn("business_info", "bankAccountName TEXT DEFAULT ''");
            await safeAddColumn("business_info", "bankAccountNo TEXT DEFAULT ''");
            await safeAddColumn("business_info", "bankCode TEXT DEFAULT ''");
            await safeAddColumn("business_info", "bankExtra TEXT DEFAULT ''");
            await safeAddColumn("business_info", "paymentLink TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v42 error: $e\n$st');
          }
        }

        if (oldV < 43) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await _ensureVendorPaymentLogsTableExists(db);
            await safeAddColumn("payment_logs", "batchId TEXT DEFAULT ''");
            await safeAddColumn("payment_logs", "referenceNo TEXT DEFAULT ''");
            await safeAddColumn("vendor_payment_logs", "batchId TEXT DEFAULT ''");
            await safeAddColumn("vendor_payment_logs", "referenceNo TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v43 error: $e\n$st');
          }
        }

        if (oldV < 44) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("items", "defaultRentalRate REAL DEFAULT NULL");
            await safeAddColumn("rentals", "expectedReturnDate TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v44 error: $e\n$st');
          }
        }

        if (oldV < 45) {
          try {
            await db.execute("ALTER TABLE purchase_orders ADD COLUMN expectedDeliveryDate TEXT DEFAULT ''");
          } catch (_) {}
        }

        if (oldV < 46) {
          try {
            Future<void> safeAddColumn(String table, String definition) async {
              try { await db.execute("ALTER TABLE $table ADD COLUMN $definition"); } catch (_) {}
            }
            await safeAddColumn("customers", "bankName TEXT DEFAULT ''");
            await safeAddColumn("customers", "bankAccountName TEXT DEFAULT ''");
            await safeAddColumn("customers", "bankAccountNo TEXT DEFAULT ''");
            await safeAddColumn("customers", "bankCode TEXT DEFAULT ''");
            await safeAddColumn("customers", "bankExtra TEXT DEFAULT ''");
            await safeAddColumn("customers", "upiId TEXT DEFAULT ''");
            await safeAddColumn("customers", "upiName TEXT DEFAULT ''");
            await safeAddColumn("customers", "paymentLink TEXT DEFAULT ''");
          } catch (e, st) {
            debugPrint('Migration v46 error: $e\n$st');
          }
        }

        if (oldV < 47) {
          try {
            await db.execute("ALTER TABLE purchase_order_items ADD COLUMN receivedDate TEXT DEFAULT ''");
          } catch (_) {}
          try {
            await _migrateSplitPoItems(db);
          } catch (e, st) {
            debugPrint('Migration v47 error: $e\n$st');
          }
        }

        if (oldV < 48) {
          try {
            await db.execute("ALTER TABLE orders ADD COLUMN customerRefNo TEXT DEFAULT ''");
          } catch (_) {}
        }

        if (oldV < 49) {
          try {
            await db.execute("ALTER TABLE payment_logs ADD COLUMN discount REAL DEFAULT 0");
          } catch (_) {}
          try {
            await db.execute("ALTER TABLE vendor_payment_logs ADD COLUMN discount REAL DEFAULT 0");
          } catch (_) {}
        }

        if (oldV < 51) {
          try {
            await db.execute("ALTER TABLE rentals ADD COLUMN roundOff REAL DEFAULT 0");
          } catch (_) {}
          try {
            await db.execute("ALTER TABLE purchase_orders ADD COLUMN roundOff REAL DEFAULT 0");
          } catch (_) {}
          try {
            await db.execute("ALTER TABLE payment_logs ADD COLUMN roundOff REAL DEFAULT 0");
          } catch (_) {}
          try {
            await db.execute("ALTER TABLE vendor_payment_logs ADD COLUMN roundOff REAL DEFAULT 0");
          } catch (_) {}
        }

        if (oldV < 52) {
          try { await db.execute("ALTER TABLE items ADD COLUMN defaultSalePrice REAL DEFAULT NULL"); } catch (_) {}
          try { await db.execute("ALTER TABLE orders ADD COLUMN orderType TEXT DEFAULT 'rental'"); } catch (_) {}
          try { await db.execute("ALTER TABLE rentals ADD COLUMN orderType TEXT DEFAULT 'rental'"); } catch (_) {}
          try { await db.execute("ALTER TABLE purchase_orders ADD COLUMN orderType TEXT DEFAULT 'purchase'"); } catch (_) {}
          try { await db.execute("ALTER TABLE purchase_order_items ADD COLUMN billingUnit TEXT DEFAULT 'day'"); } catch (_) {}
        }
      },
    );
    await _healSchema(db);
    _db = db;
    return db;
  }

  static Future<void> _healSchema(Database db) async {
    final Map<String, Set<String>> tableColsCache = {};

    Future<void> safeAddColumn(String table, String definition) async {
      final colName = definition.trim().split(RegExp(r'\s+')).first.toLowerCase();
      final cols = tableColsCache.putIfAbsent(table, () => <String>{});
      if (cols.isEmpty) {
        final info = await db.rawQuery('PRAGMA table_info($table)');
        for (final row in info) {
          final name = row['name']?.toString().toLowerCase();
          if (name != null) cols.add(name);
        }
      }
      if (cols.contains(colName)) return;
      try {
        await db.execute("ALTER TABLE $table ADD COLUMN $definition");
        cols.add(colName);
      } catch (_) {}
    }

    await db.execute("CREATE TABLE IF NOT EXISTS sequences(seqKey TEXT PRIMARY KEY, seqValue INTEGER)");
    await db.execute("CREATE TABLE IF NOT EXISTS expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL, paymentMethod TEXT, vendor TEXT, receiptPath TEXT, notes TEXT, type TEXT DEFAULT 'Expense')");
    await db.execute("CREATE TABLE IF NOT EXISTS suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, vendorNumber TEXT DEFAULT '', name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)");
    await db.execute("CREATE TABLE IF NOT EXISTS purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '', orderDate TEXT, receivedDate TEXT DEFAULT '', expectedDeliveryDate TEXT DEFAULT '', isReceived INTEGER DEFAULT 1, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, discount REAL DEFAULT 0, penaltyFee REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT, isCancelled INTEGER DEFAULT 0, taxType TEXT DEFAULT 'none', taxMode TEXT DEFAULT 'exclusive')");
    await db.execute("CREATE TABLE IF NOT EXISTS purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, receivedQty INTEGER DEFAULT 0, damagedQty INTEGER DEFAULT 0, unitCost REAL, lineTotal REAL, taxRate REAL DEFAULT 0, taxAmount REAL DEFAULT 0, taxCode TEXT DEFAULT '', receivedDate TEXT DEFAULT '')");
    await db.execute("CREATE TABLE IF NOT EXISTS vendor_payment_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER NOT NULL, amount REAL NOT NULL, method TEXT NOT NULL, paidAt TEXT NOT NULL, batchId TEXT DEFAULT '', referenceNo TEXT DEFAULT '', discount REAL DEFAULT 0)");
    await db.execute("CREATE TABLE IF NOT EXISTS maintenance_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER NOT NULL, description TEXT NOT NULL, cost REAL NOT NULL, logDate TEXT NOT NULL, FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE)");
    await db.execute("CREATE TABLE IF NOT EXISTS attachments(id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId INTEGER NOT NULL, attachmentUuid TEXT NOT NULL, storedRelPath TEXT NOT NULL, originalName TEXT NOT NULL, mimeType TEXT DEFAULT '', byteSize INTEGER DEFAULT 0, sha256 TEXT DEFAULT '', notes TEXT DEFAULT '', createdAt TEXT NOT NULL)");

    await safeAddColumn("items", "supplierId INTEGER DEFAULT NULL");
    await safeAddColumn("items", "defaultTaxRate REAL DEFAULT NULL");
    await safeAddColumn("items", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("items", "billingUnit TEXT DEFAULT 'day'");
    await safeAddColumn("items", "defaultRentalRate REAL DEFAULT NULL");
    await safeAddColumn("items", "defaultSalePrice REAL DEFAULT NULL");

    await safeAddColumn("customers", "customerNumber TEXT DEFAULT ''");
    await safeAddColumn("customers", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("customers", "partyType TEXT DEFAULT 'Customer'");
    await safeAddColumn("customers", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("customers", "isBlacklisted INTEGER DEFAULT 0");
    await safeAddColumn("customers", "bankName TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankAccountName TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankAccountNo TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankCode TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankExtra TEXT DEFAULT ''");
    await safeAddColumn("customers", "upiId TEXT DEFAULT ''");
    await safeAddColumn("customers", "upiName TEXT DEFAULT ''");
    await safeAddColumn("customers", "paymentLink TEXT DEFAULT ''");
    await safeAddColumn("customers", "paymentTermDays INTEGER DEFAULT NULL");

    await safeAddColumn("suppliers", "vendorNumber TEXT DEFAULT ''");
    await safeAddColumn("suppliers", "taxRegNo TEXT DEFAULT ''");

    await safeAddColumn("rentals", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("rentals", "isCancelled INTEGER DEFAULT 0");
    await safeAddColumn("rentals", "invoiceNumber TEXT DEFAULT ''");
    await safeAddColumn("rentals", "voidedAt TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxRate REAL DEFAULT NULL");
    await safeAddColumn("rentals", "taxType TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxMode TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("rentals", "billingUnit TEXT DEFAULT 'day'");
    await safeAddColumn("rentals", "expectedReturnDate TEXT DEFAULT ''");
    await safeAddColumn("rentals", "roundOff REAL DEFAULT 0");
    await safeAddColumn("rentals", "orderType TEXT DEFAULT 'rental'");

    await safeAddColumn("orders", "proformaNumber TEXT DEFAULT ''");
    await safeAddColumn("orders", "invoiceNumber TEXT DEFAULT ''");
    await safeAddColumn("orders", "customerRefNo TEXT DEFAULT ''");
    await safeAddColumn("orders", "paymentTermDays INTEGER DEFAULT NULL");
    await safeAddColumn("orders", "dueDate TEXT DEFAULT ''");
    await safeAddColumn("orders", "voidedAt TEXT DEFAULT ''");
    await safeAddColumn("orders", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("orders", "taxRate REAL DEFAULT 0");
    await safeAddColumn("orders", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("orders", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("orders", "orderType TEXT DEFAULT 'rental'");

    await safeAddColumn("purchase_orders", "billNumber TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "receivedDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "expectedDeliveryDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "paymentTermDays INTEGER DEFAULT NULL");
    await safeAddColumn("purchase_orders", "dueDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "isReceived INTEGER DEFAULT 1");
    await safeAddColumn("purchase_orders", "discount REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "penaltyFee REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "roundOff REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "isCancelled INTEGER DEFAULT 0");
    await safeAddColumn("purchase_orders", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("purchase_orders", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("purchase_orders", "orderType TEXT DEFAULT 'purchase'");

    await safeAddColumn("purchase_order_items", "receivedQty INTEGER DEFAULT 0");
    await safeAddColumn("purchase_order_items", "damagedQty INTEGER DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxRate REAL DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxAmount REAL DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("purchase_order_items", "receivedDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_order_items", "billingUnit TEXT DEFAULT 'day'");
    try {
      await db.rawUpdate(
        "UPDATE purchase_order_items SET receivedQty = qty WHERE COALESCE(receivedQty, 0) = 0 AND COALESCE(damagedQty, 0) = 0 AND poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)",
      );
      await _migrateSplitPoItems(db);
    } catch (_) {}

    await safeAddColumn("business_info", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("business_info", "taxProfile TEXT DEFAULT 'No Tax'");
    await safeAddColumn("business_info", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("business_info", "taxRate REAL DEFAULT 0");
    await safeAddColumn("business_info", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("business_info", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("business_info", "fyStartMonth INTEGER DEFAULT 4");
    await safeAddColumn("business_info", "logoPath TEXT DEFAULT ''");
    await safeAddColumn("business_info", "countryCode TEXT DEFAULT 'IN'");
    await safeAddColumn("business_info", "currencySymbol TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankName TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankAccountName TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankAccountNo TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankCode TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankExtra TEXT DEFAULT ''");
    await safeAddColumn("business_info", "paymentLink TEXT DEFAULT ''");

    await safeAddColumn("expenses", "type TEXT DEFAULT 'Expense'");

    await safeAddColumn("payment_logs", "batchId TEXT DEFAULT ''");
    await safeAddColumn("payment_logs", "referenceNo TEXT DEFAULT ''");
    await safeAddColumn("payment_logs", "discount REAL DEFAULT 0");
    await safeAddColumn("payment_logs", "roundOff REAL DEFAULT 0");
    await safeAddColumn("payment_logs", "isRecovery INTEGER DEFAULT 0");
    await safeAddColumn("vendor_payment_logs", "batchId TEXT DEFAULT ''");
    await safeAddColumn("vendor_payment_logs", "referenceNo TEXT DEFAULT ''");
    await safeAddColumn("vendor_payment_logs", "discount REAL DEFAULT 0");
    await safeAddColumn("vendor_payment_logs", "roundOff REAL DEFAULT 0");
  }

  // --- EXPENSE TRACKING LOGIC ---
  static Future<List<Map<String, dynamic>>> getExpenses({String? search}) async {
    final db = await getDatabase();
    if (search != null && search.isNotEmpty) {
      return db.query('expenses', where: 'category LIKE ? OR vendor LIKE ? OR notes LIKE ?', whereArgs: ['%$search%', '%$search%', '%$search%'], orderBy: 'date DESC, id DESC');
    }
    return db.query('expenses', orderBy: 'date DESC, id DESC');
  }

  static Future<int> insertExpenseRevenue(String date, String type, String category, double amount, String method, String vendor, String notes) async {
    final db = await getDatabase();
    return db.insert('expenses', {
      'date': date, 'type': type, 'category': category, 'amount': amount, 'paymentMethod': method, 'vendor': vendor, 'notes': notes, 'receiptPath': ''
    });
  }

  static Future<int> updateExpenseRevenue(int id, String date, String type, String category, double amount, String method, String vendor, String notes) async {
    final db = await getDatabase();
    return db.update('expenses', {
      'date': date, 'type': type, 'category': category, 'amount': amount, 'paymentMethod': method, 'vendor': vendor, 'notes': notes
    }, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteExpense(int id) async {
    final db = await getDatabase();
    final attRows = await db.query('attachments', where: 'entityType = ? AND entityId = ?', whereArgs: ['expense', id]);
    final filesToDelete = <File>[];
    for (final a in attRows) {
      final f = await resolveAttachmentFile(a['storedRelPath'] as String? ?? '');
      if (f != null) filesToDelete.add(f);
    }
    await db.delete('attachments', where: 'entityType = ? AND entityId = ?', whereArgs: ['expense', id]);
    final deleted = await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
    for (final f in filesToDelete) {
      try { if (await f.exists()) await f.delete(); } catch (_) {}
    }
    return deleted;
  }

  // ------------------------------------------
  // PROCUREMENT & SUPPLIER LOGISTICS
  // ------------------------------------------

  static Future<List<Map<String, dynamic>>> getSuppliers() async {
    final db = await getDatabase();
    return await db.query('customers', where: 'partyType = ?', whereArgs: ['Supplier'], orderBy: 'name ASC');
  }

  static Future<int> createPurchaseOrder(Map<String, dynamic> poData, List<Map<String, dynamic>> items) async {
    final db = await getDatabase();
    int poId = 0;
    await db.transaction((txn) async {
      final passedPoNum = poData['poNumber'] as String? ?? '';

      // Auto-generate PO Sequence by Financial Year
      final bizRows = await txn.query('business_info', where: 'id=1');
      final fyStartMonth = bizRows.isNotEmpty ? (bizRows.first['fyStartMonth'] as int? ?? 4) : 4;
      final dt = DateTime.tryParse(poData['orderDate'] as String? ?? '') ?? DateTime.now();
      final fyPrefix = getFiscalYear(dt, fyStartMonth);

      if (passedPoNum.trim().isEmpty) {
        poData['poNumber'] = await generateNextSequence(txn, 'PO', fyPrefix);
      } else {
        // FINANCIAL SYNC: If user kept the pre-filled sequence, safely bump the tracker to prevent dupes later.
        final seqKey = 'PO-$fyPrefix';
        final rows = await txn.query('sequences', where: 'seqKey=?', whereArgs: [seqKey]);
        int nextVal = rows.isEmpty ? 1 : (rows.first['seqValue'] as int) + 1;
        String expectedNext = 'PO-$fyPrefix-$nextVal';

        if (passedPoNum.trim() == expectedNext) {
          if (rows.isEmpty) {
            await txn.insert('sequences', {'seqKey': seqKey, 'seqValue': 1});
          } else {
            await txn.update('sequences', {'seqValue': nextVal}, where: 'seqKey=?', whereArgs: [seqKey]);
          }
        }
      }

      // FIX: Extract payment method and remove it from the map so SQL doesn't crash
      final paymentMethod = poData.remove('paymentMethod') as String? ?? 'Cash';
      final isReceived = (poData.remove('isReceived') as bool?) ?? true;
      final isVendorRental = (poData['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
      poData['orderType'] = isVendorRental ? 'rental' : 'purchase';

      poData['isReceived'] = isReceived ? 1 : 0;
      final recDateStr = isReceived ? ((poData['orderDate'] as String? ?? '').isNotEmpty ? poData['orderDate'] as String : isoDate(DateTime.now())) : '';
      poData['receivedDate'] = recDateStr;
      if (isReceived && poData['paymentTermDays'] == null && (poData['dueDate'] as String? ?? '').trim().isEmpty) {
        final supId = poData['supplierId'] as int?;
        if (supId != null) {
          final supRow = (await txn.query('customers', columns: ['paymentTermDays'], where: 'id = ?', whereArgs: [supId], limit: 1)).firstOrNull;
          final termDays = supRow?['paymentTermDays'] as int?;
          if (termDays != null && termDays >= 0) {
            poData['paymentTermDays'] = termDays;
            poData['dueDate'] = computeDueDate(recDateStr, termDays);
          }
        }
      }

      poId = await txn.insert('purchase_orders', poData);

      // FINANCIAL SYNC: Log PO advances strictly to the dedicated A/P payment logs
      final amtPaid = (poData['amountPaid'] as num?)?.toDouble() ?? 0.0;
      if (amtPaid > 0) {
        await _ensureVendorPaymentLogsTableExists(txn);
        await txn.insert('vendor_payment_logs', {
          'poId': poId,
          'amount': amtPaid,
          'method': paymentMethod,
          'paidAt': poData['orderDate'],
        });
      }

      for (var item in items) {
        item['poId'] = poId;
        item['receivedQty'] = (isReceived && !isVendorRental) ? item['qty'] : 0;
        item['receivedDate'] = isReceived ? (poData['receivedDate'] ?? '') : '';
        item['billingUnit'] = ((item['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
        await txn.insert('purchase_order_items', item);

        if (isReceived && !isVendorRental) {
          await txn.rawUpdate(
              '''
              UPDATE items 
              SET total = total + ?, 
                  purchasePrice = ?, 
                  supplierId = ?, 
                  purchaseDate = ? 
              WHERE id = ?
              ''',
              [
                item['qty'],
                item['unitCost'],
                poData['supplierId'],
                poData['orderDate'],
                item['itemId']
              ]
          );
        }
      }
    });
    return poId;
  }

  static Future<void> _migrateSplitPoItems(Database db) async {
    await db.transaction((txn) async {
      final legacyPartial = await txn.rawQuery('''
        SELECT poi.*, po.receivedDate AS poReceivedDate, po.orderDate AS poOrderDate
        FROM purchase_order_items poi
        JOIN purchase_orders po ON po.id = poi.poId
        WHERE (COALESCE(poi.receivedQty, 0) + COALESCE(poi.damagedQty, 0)) > 0
          AND (COALESCE(poi.receivedQty, 0) + COALESCE(poi.damagedQty, 0)) < COALESCE(poi.qty, 0)
      ''');

      for (final row in legacyPartial) {
        final rowId = row['id'] as int;
        final qty = row['qty'] as int? ?? 0;
        final rec = row['receivedQty'] as int? ?? 0;
        final dmg = row['damagedQty'] as int? ?? 0;
        final doneQty = rec + dmg;
        final remQty = qty - doneQty;
        if (doneQty <= 0 || remQty <= 0) continue;

        final lineTotal = (row['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final taxAmount = (row['taxAmount'] as num?)?.toDouble() ?? 0.0;
        final recLineTotal = qty > 0 ? double.parse((lineTotal * doneQty / qty).toStringAsFixed(2)) : 0.0;
        final remLineTotal = double.parse((lineTotal - recLineTotal).toStringAsFixed(2));
        final recTaxAmount = qty > 0 ? double.parse((taxAmount * doneQty / qty).toStringAsFixed(2)) : 0.0;
        final remTaxAmount = double.parse((taxAmount - recTaxAmount).toStringAsFixed(2));

        final lineRecDate = (row['receivedDate'] as String? ?? '').trim();
        final poRecDate = (row['poReceivedDate'] as String? ?? '').trim();
        final poOrdDate = (row['poOrderDate'] as String? ?? '').trim();
        final effRecDate = lineRecDate.isNotEmpty
            ? lineRecDate
            : (poRecDate.isNotEmpty ? poRecDate : poOrdDate);

        await txn.insert('purchase_order_items', {
          'poId': row['poId'],
          'itemId': row['itemId'],
          'qty': doneQty,
          'receivedQty': rec,
          'damagedQty': dmg,
          'unitCost': row['unitCost'],
          'lineTotal': recLineTotal,
          'taxRate': row['taxRate'] ?? 0.0,
          'taxAmount': recTaxAmount,
          'taxCode': row['taxCode'] ?? '',
          'receivedDate': effRecDate,
        });

        await txn.update(
          'purchase_order_items',
          {
            'qty': remQty,
            'receivedQty': 0,
            'damagedQty': 0,
            'lineTotal': remLineTotal,
            'taxAmount': remTaxAmount,
            'receivedDate': '',
          },
          where: 'id = ?',
          whereArgs: [rowId],
        );
      }

      await txn.rawUpdate('''
        UPDATE purchase_order_items
        SET receivedDate = COALESCE(
          (SELECT CASE WHEN COALESCE(receivedDate, '') != '' THEN receivedDate ELSE orderDate END FROM purchase_orders WHERE id = purchase_order_items.poId),
          ''
        )
        WHERE COALESCE(receivedDate, '') = ''
          AND (
            (COALESCE(receivedQty, 0) + COALESCE(damagedQty, 0)) >= COALESCE(qty, 0)
            OR poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)
          )
      ''');
    });
  }

  static Future<void> receivePOItemsPartial(int poId, List<Map<String, dynamic>> receipts, String receivedDate, {String billNumber = ''}) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      final po = (await txn.query('purchase_orders', where: 'id = ?', whereArgs: [poId])).firstOrNull;
      if (po == null) return;

      final bool isInclusive = (po['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
      double totalGrossDeduction = 0.0;
      double totalBaseDeduction = 0.0;
      double totalTaxDeduction = 0.0;
      double totalCommercialDiscount = 0.0;

      for (final r in receipts) {
        final item = r['item'] as Map<String, dynamic>;
        final acceptedQty = (r['acceptedQty'] as int?) ?? (r['receivingQty'] as int? ?? 0);
        final damagedQty = (r['damagedQty'] as int?) ?? 0;
        final deduction = (r['deduction'] as num?)?.toDouble() ?? 0.0;

        if (acceptedQty <= 0 && damagedQty <= 0 && deduction <= 0) continue;

        final itemId = item['itemId'] as int;
        final poItemId = item['id'] as int;

        final row = (await txn.query('purchase_order_items', where: 'id = ?', whereArgs: [poItemId])).firstOrNull;
        if (row == null) continue;

        final rowQty = row['qty'] as int? ?? 0;
        final oldRec = row['receivedQty'] as int? ?? 0;
        final oldDmg = row['damagedQty'] as int? ?? 0;
        final pendingQty = (rowQty - oldRec - oldDmg).clamp(0, rowQty);
        final totalActionQty = acceptedQty + damagedQty;

        int targetPoiId = poItemId;
        double targetLineTax = (row['taxAmount'] as num?)?.toDouble() ?? 0.0;

        if (totalActionQty >= pendingQty) {
          await txn.rawUpdate(
            'UPDATE purchase_order_items SET receivedQty = COALESCE(receivedQty, 0) + ?, damagedQty = COALESCE(damagedQty, 0) + ?, receivedDate = ? WHERE id = ?',
            [acceptedQty, damagedQty, receivedDate, poItemId],
          );
        } else if (totalActionQty > 0) {
          final rowLineTotal = (row['lineTotal'] as num?)?.toDouble() ?? 0.0;
          final rowTaxAmount = (row['taxAmount'] as num?)?.toDouble() ?? 0.0;
          final recLineTotal = rowQty > 0
              ? double.parse((rowLineTotal * totalActionQty / rowQty).toStringAsFixed(2))
              : 0.0;
          final remLineTotal = double.parse((rowLineTotal - recLineTotal).toStringAsFixed(2));
          final recTaxAmount = rowQty > 0
              ? double.parse((rowTaxAmount * totalActionQty / rowQty).toStringAsFixed(2))
              : 0.0;
          final remTaxAmount = double.parse((rowTaxAmount - recTaxAmount).toStringAsFixed(2));

          targetPoiId = await txn.insert('purchase_order_items', {
            'poId': poId,
            'itemId': itemId,
            'qty': totalActionQty,
            'receivedQty': acceptedQty,
            'damagedQty': damagedQty,
            'unitCost': row['unitCost'],
            'lineTotal': recLineTotal,
            'taxRate': row['taxRate'] ?? 0.0,
            'taxAmount': recTaxAmount,
            'taxCode': row['taxCode'] ?? '',
            'receivedDate': receivedDate,
          });
          targetLineTax = recTaxAmount;

          await txn.update(
            'purchase_order_items',
            {
              'qty': rowQty - totalActionQty,
              'lineTotal': remLineTotal,
              'taxAmount': remTaxAmount,
            },
            where: 'id = ?',
            whereArgs: [poItemId],
          );
        }

        if (deduction > 0) {
          if (damagedQty > 0) {
            final rate = (row['taxRate'] as num?)?.toDouble() ?? 0.0;
            final rawTaxRev = rate > 0
                ? double.parse((deduction - (deduction / (1.0 + rate / 100.0))).toStringAsFixed(2))
                : 0.0;
            final taxRev = rawTaxRev.clamp(0.0, targetLineTax);
            final baseRev = double.parse((deduction - taxRev).toStringAsFixed(2));
            final lineDrop = isInclusive ? deduction : baseRev;
            await txn.rawUpdate(
              'UPDATE purchase_order_items SET lineTotal = MAX(0, COALESCE(lineTotal, 0) - ?), taxAmount = MAX(0, COALESCE(taxAmount, 0) - ?) WHERE id = ?',
              [lineDrop, taxRev, targetPoiId],
            );
            totalGrossDeduction += deduction;
            totalBaseDeduction += baseRev;
            totalTaxDeduction += taxRev;
          } else {
            totalCommercialDiscount += deduction;
          }
        }

        if (acceptedQty > 0) {
          await txn.rawUpdate(
            '''
            UPDATE items 
            SET total = total + ?, 
                purchasePrice = ?, 
                supplierId = ?, 
                purchaseDate = ? 
            WHERE id = ?
            ''',
            [
              acceptedQty,
              item['unitCost'],
              po['supplierId'],
              receivedDate,
              itemId,
            ],
          );
        }
      }

      if (totalGrossDeduction > 0 || totalCommercialDiscount > 0) {
        await txn.rawUpdate(
          'UPDATE purchase_orders SET subtotal = MAX(0, COALESCE(subtotal, 0) - ?), taxAmount = MAX(0, COALESCE(taxAmount, 0) - ?), discount = COALESCE(discount, 0) + ?, grandTotal = MAX(0, COALESCE(grandTotal, 0) - ?) WHERE id = ?',
          [
            totalBaseDeduction,
            totalTaxDeduction,
            totalCommercialDiscount,
            totalGrossDeduction + totalCommercialDiscount,
            poId,
          ],
        );
      }

      final allPoi = await txn.query('purchase_order_items', where: 'poId = ?', whereArgs: [poId]);
      final isAllReceived = allPoi.every((poi) {
        final qty = poi['qty'] as int? ?? 0;
        final rec = poi['receivedQty'] as int? ?? 0;
        final dmg = poi['damagedQty'] as int? ?? 0;
        return (rec + dmg) >= qty;
      });

      if (isAllReceived) {
        final updates = <String, dynamic>{
          'isReceived': 1,
          'receivedDate': receivedDate,
        };
        if (billNumber.trim().isNotEmpty) {
          updates['billNumber'] = billNumber.trim();
        }
        final existingDue = (po['dueDate'] as String? ?? '').trim();
        if (existingDue.isEmpty && po['paymentTermDays'] == null) {
          final supId = po['supplierId'] as int?;
          if (supId != null) {
            final supRow = (await txn.query('customers', columns: ['paymentTermDays'], where: 'id = ?', whereArgs: [supId], limit: 1)).firstOrNull;
            final termDays = supRow?['paymentTermDays'] as int?;
            if (termDays != null && termDays >= 0) {
              updates['paymentTermDays'] = termDays;
              updates['dueDate'] = computeDueDate(receivedDate, termDays);
            }
          }
        }
        await txn.update('purchase_orders', updates, where: 'id = ?', whereArgs: [poId]);
      } else if (billNumber.trim().isNotEmpty) {
        await txn.update('purchase_orders', {'billNumber': billNumber.trim()}, where: 'id = ?', whereArgs: [poId]);
      }
    });
  }

  static Future<void> returnVendorRental(
    int poId,
    String returnDate, {
    String billNumber = '',
    double penaltyFee = 0.0,
    double discount = 0.0,
  }) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      final po = (await txn.query('purchase_orders', where: 'id = ?', whereArgs: [poId])).firstOrNull;
      if (po == null) return;
      if ((po['isCancelled'] as int? ?? 0) == 1) {
        throw Exception('Cannot return a cancelled vendor rental.');
      }

      final bool isInclusive = (po['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
      final String orderDateStr = po['orderDate'] as String? ?? returnDate;
      final poItems = await txn.query('purchase_order_items', where: 'poId = ?', whereArgs: [poId]);

      double sumBase = 0.0;
      double sumTax = 0.0;
      double sumPreDiscGrand = 0.0;

      for (final poi in poItems) {
        final poiId = poi['id'] as int;
        final qty = poi['qty'] as int? ?? 0;
        final rate = (poi['unitCost'] as num?)?.toDouble() ?? 0.0;
        final unit = ((poi['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
        final taxRate = (poi['taxRate'] as num?)?.toDouble() ?? 0.0;
        final lineRaw = RentalUtils.calculateLineRent({
          'qty': qty,
          'rentalRate': rate,
          'billingUnit': unit,
          'checkoutDate': orderDateStr,
          'returnDate': returnDate,
          'returned': 1,
        });

        double lineBase = lineRaw;
        double lineTax = 0.0;
        double lineGrand = lineRaw;
        if (taxRate > 0) {
          if (isInclusive) {
            lineBase = lineRaw / (1.0 + taxRate / 100.0);
            lineTax = lineRaw - lineBase;
          } else {
            lineTax = lineRaw * (taxRate / 100.0);
            lineGrand = lineRaw + lineTax;
          }
        }
        sumBase += lineBase;
        sumTax += lineTax;
        sumPreDiscGrand += lineGrand;

        await txn.update(
          'purchase_order_items',
          {
            'lineTotal': lineRaw,
            'taxAmount': lineTax,
            'receivedQty': qty,
            'receivedDate': returnDate,
          },
          where: 'id = ?',
          whereArgs: [poiId],
        );
      }

      final existingPenalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      final existingDiscount = (po['discount'] as num?)?.toDouble() ?? 0.0;
      final totalPenalty = existingPenalty + penaltyFee;
      final totalDiscount = existingDiscount + discount;
      final grandTotal = (sumPreDiscGrand + totalPenalty - totalDiscount).clamp(0.0, double.infinity);

      final updates = <String, dynamic>{
        'isReceived': 1,
        'receivedDate': returnDate,
        'subtotal': sumBase,
        'taxAmount': sumTax,
        'penaltyFee': totalPenalty,
        'discount': totalDiscount,
        'grandTotal': grandTotal,
      };
      if (billNumber.trim().isNotEmpty) {
        updates['billNumber'] = billNumber.trim();
      }
      final existingDue = (po['dueDate'] as String? ?? '').trim();
      if (existingDue.isEmpty && po['paymentTermDays'] == null) {
        final supId = po['supplierId'] as int?;
        if (supId != null) {
          final supRow = (await txn.query('customers', columns: ['paymentTermDays'], where: 'id = ?', whereArgs: [supId], limit: 1)).firstOrNull;
          final termDays = supRow?['paymentTermDays'] as int?;
          if (termDays != null && termDays >= 0) {
            updates['paymentTermDays'] = termDays;
            updates['dueDate'] = computeDueDate(returnDate, termDays);
          }
        }
      }
      await txn.update('purchase_orders', updates, where: 'id = ?', whereArgs: [poId]);
    });
  }

  static const String _poItemsSummarySql = '''
               (SELECT GROUP_CONCAT(COALESCE(i.name, 'Item #' || poi.itemId) || '|' || poi.qty || '|' || poi.unitCost || '|' || poi.lineTotal || '|' || COALESCE(poi.taxRate, 0) || '|' || COALESCE(poi.taxAmount, 0) || '|' || COALESCE(poi.taxCode, '') || '|' || COALESCE(poi.receivedQty, 0) || '|' || poi.id || '|' || poi.itemId || '|' || COALESCE(poi.damagedQty, 0) || '|' || COALESCE(poi.receivedDate, '') || '|' || COALESCE(poi.billingUnit, 'day'), '^') 
                FROM purchase_order_items poi 
                LEFT JOIN items i ON poi.itemId = i.id 
                WHERE poi.poId = po.id) as itemsSummary''';

  static Future<List<Map<String, dynamic>>> getPurchaseOrders({bool? isReceived}) async {
    final db = await getDatabase();
    await _ensureVendorPaymentLogsTableExists(db);
    String whereClause = '';
    List<dynamic> whereArgs = [];
    if (isReceived != null) {
      if (isReceived) {
        whereClause = 'WHERE po.isReceived = 1';
      } else {
        whereClause = 'WHERE COALESCE(po.isReceived, 0) = 0';
      }
    }
    return await db.rawQuery('''
        SELECT po.*, 
               COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), 'Unknown Supplier') as supplierName, 
               COALESCE(c.phone, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone, 
               COALESCE(c.phone2, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone2,
$_poItemsSummarySql
        FROM purchase_orders po 
        LEFT JOIN customers c ON po.supplierId = c.id 
        $whereClause
        ORDER BY po.id DESC
     ''', whereArgs);
  }

  // ------------------------------------------
  // ACCOUNTS PAYABLE (A/P) LEDGER
  // ------------------------------------------
  static Future<int?> recordPOPayment(int poId, double amount, String method, String date, String poNumber, String supplierName, {double discountAmount = 0.0, double roundOff = 0.0, String batchId = '', String referenceNo = ''}) async {
    final db = await getDatabase();
    return db.transaction((txn) async {
      int? insertedLogId;
      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        if (amount.abs() > 0.0001) {
          await txn.rawUpdate('UPDATE purchase_orders SET amountPaid = amountPaid + ? WHERE id = ?', [amount, poId]);
        }
        await _ensureVendorPaymentLogsTableExists(txn);
        insertedLogId = await txn.insert('vendor_payment_logs', {
          'poId': poId,
          'amount': amount,
          'method': method,
          'paidAt': date,
          'batchId': batchId,
          'referenceNo': referenceNo,
          'discount': discountAmount > 0.0001 ? discountAmount : 0.0,
          'roundOff': roundOff.abs() > 0.0001 ? roundOff : 0.0,
        });
      }
      if (discountAmount > 0.0001) {
        await txn.rawUpdate(
          'UPDATE purchase_orders SET discount = COALESCE(discount, 0) + ?, grandTotal = MAX(0, COALESCE(grandTotal, 0) - ?) WHERE id = ?',
          [discountAmount, discountAmount, poId],
        );
      }
      if (roundOff.abs() > 0.0001) {
        await txn.rawUpdate(
          'UPDATE purchase_orders SET roundOff = COALESCE(roundOff, 0) + ? WHERE id = ?',
          [roundOff, poId],
        );
      }
      return insertedLogId;
    });
  }

  static Future<({String batchId, List<int> logIds})> recordBulkPOPayment({
    required List<Map<String, dynamic>> allocations,
    required String method,
    required String paidAt,
    String referenceNo = '',
  }) async {
    final db = await getDatabase();
    return db.transaction((txn) async {
      await _ensureVendorPaymentLogsTableExists(txn);
      final bizRows = await txn.query('business_info', where: 'id=1');
      final fyStartMonth = bizRows.isNotEmpty ? (bizRows.first['fyStartMonth'] as int? ?? 4) : 4;
      final dt = _safeParseDate(paidAt) ?? DateTime.now();
      final fyPrefix = getFiscalYear(dt, fyStartMonth);
      final batchId = await generateNextSequence(txn, 'VPAY', fyPrefix);
      final logIds = <int>[];

      for (final alloc in allocations) {
        final poId = alloc['poId'] as int;
        final amount = (alloc['amount'] as num).toDouble();
        final disc = (alloc['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (alloc['roundOff'] as num?)?.toDouble() ?? 0.0;
        if (amount.abs() <= 0.0001 && disc <= 0.0001 && ro.abs() <= 0.0001) continue;

        if (amount.abs() > 0.0001) {
          await txn.rawUpdate('UPDATE purchase_orders SET amountPaid = amountPaid + ? WHERE id = ?', [amount, poId]);
        }
        final id = await txn.insert('vendor_payment_logs', {
          'poId': poId,
          'amount': amount,
          'method': method,
          'paidAt': paidAt,
          'batchId': batchId,
          'referenceNo': referenceNo,
          'discount': disc > 0.0001 ? disc : 0.0,
          'roundOff': ro.abs() > 0.0001 ? ro : 0.0,
        });
        logIds.add(id);
        if (disc > 0.0001) {
          await txn.rawUpdate(
            'UPDATE purchase_orders SET discount = COALESCE(discount, 0) + ?, grandTotal = MAX(0, COALESCE(grandTotal, 0) - ?) WHERE id = ?',
            [disc, disc, poId],
          );
        }
        if (ro.abs() > 0.0001) {
          await txn.rawUpdate(
            'UPDATE purchase_orders SET roundOff = COALESCE(roundOff, 0) + ? WHERE id = ?',
            [ro, poId],
          );
        }
      }
      return (batchId: batchId, logIds: logIds);
    });
  }

  static Future<int> deleteVendorPaymentLog(int logId, {bool deleteWholeBatch = false}) async {
    final db = await getDatabase();
    final relPathsToDelete = <String>[];
    final deletedCount = await db.transaction((txn) async {
      await _ensureVendorPaymentLogsTableExists(txn);
      final target = (await txn.query('vendor_payment_logs', where: 'id = ?', whereArgs: [logId])).firstOrNull;
      if (target == null) return 0;

      final batchId = (target['batchId'] as String? ?? '').trim();
      final logsToDelete = (deleteWholeBatch && batchId.isNotEmpty)
          ? await txn.query('vendor_payment_logs', where: 'batchId = ?', whereArgs: [batchId])
          : [target];

      final Map<int, ({double amt, double disc, double ro})> byPo = {};
      for (final row in logsToDelete) {
        final poId = row['poId'] as int;
        final amt = (row['amount'] as num?)?.toDouble() ?? 0.0;
        final disc = (row['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (row['roundOff'] as num?)?.toDouble() ?? 0.0;
        final prev = byPo[poId];
        byPo[poId] = (amt: (prev?.amt ?? 0.0) + amt, disc: (prev?.disc ?? 0.0) + disc, ro: (prev?.ro ?? 0.0) + ro);
      }

      final ids = logsToDelete.map((r) => r['id'] as int).toList();
      final placeholders = List.filled(ids.length, '?').join(',');
      final attRows = await txn.rawQuery(
        'SELECT storedRelPath FROM attachments WHERE entityType = ? AND entityId IN ($placeholders)',
        ['vendor_payment_log', ...ids],
      );
      for (final a in attRows) {
        final rel = a['storedRelPath'] as String? ?? '';
        if (rel.isNotEmpty) relPathsToDelete.add(rel);
      }
      await txn.rawDelete(
        'DELETE FROM attachments WHERE entityType = ? AND entityId IN ($placeholders)',
        ['vendor_payment_log', ...ids],
      );
      await txn.rawDelete('DELETE FROM vendor_payment_logs WHERE id IN ($placeholders)', ids);

      for (final e in byPo.entries) {
        await txn.rawUpdate(
          'UPDATE purchase_orders SET amountPaid = COALESCE(amountPaid, 0) - ?, discount = MAX(0, COALESCE(discount, 0) - ?), grandTotal = COALESCE(grandTotal, 0) + ?, roundOff = COALESCE(roundOff, 0) - ? WHERE id = ?',
          [e.value.amt, e.value.disc, e.value.disc, e.value.ro, e.key],
        );
      }
      return ids.length;
    });
    for (final rel in relPathsToDelete) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return deletedCount;
  }

  static Future<void> writeOffBadDebt(int firstId, double amount, List<int> allIds) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      // Bad debt is tracked on the head rental line for the group.
      await txn.rawUpdate('UPDATE rentals SET badDebt=badDebt+? WHERE id=?', [amount, firstId]);
      // Full write-off closes the rest of the invoice lines.
      for (final id in allIds) {
        await txn.rawUpdate('UPDATE rentals SET isSettled=1 WHERE id=?', [id]);
      }
    });
  }

  static Future<int> recoverBadDebt(int firstId, double amount, String method, {String? paidAt, String referenceNo = ''}) async {
    final db = await getDatabase();
    return db.transaction((txn) async {
      final head = (await txn.query('rentals', columns: ['orderId'], where: 'id=?', whereArgs: [firstId], limit: 1)).firstOrNull;
      final orderId = head?['orderId'] as int?;
      // Recovery is recorded as a normal incoming payment log entry.
      final logId = await txn.insert('payment_logs', {
        'orderId': orderId,
        'fallbackRentalId': orderId == null ? firstId : null,
        'amount': amount,
        'method': method,
        'paidAt': paidAt ?? DateTime.now().toIso8601String(),
        'referenceNo': referenceNo,
        'isRecovery': 1,
      });
      await txn.rawUpdate('UPDATE rentals SET badDebt=MAX(0, badDebt-?), advanceDeposit=advanceDeposit+? WHERE id=?', [amount, amount, firstId]);
      await _syncGroupSettlement(txn, orderId: orderId, rentalId: firstId);
      return logId;
    });
  }

  static String formatDateFromDt(DateTime dt) => formatDateByPreference(dt);

  static String formatDateString(String? s) {
    if (s == null || s.isEmpty) return '';
    try {
      return formatDateFromDt(DateTime.parse(s));
    } catch (_) {
      return s;
    }
  }

  static String isoDate(DateTime dt) => dt.toIso8601String();
  static String isoNow() => DateTime.now().toIso8601String();

  static String formatPaymentTerms(int? days) {
    if (days == null || days < 0) return 'Off';
    if (days == 0) return 'Due on Receipt';
    return 'NET $days';
  }

  static String computeDueDate(String baseIso, int? termDays) {
    if (termDays == null || termDays < 0) return '';
    final dt = _safeParseDate(baseIso) ?? DateTime.now();
    return DateTime(dt.year, dt.month, dt.day + termDays).toIso8601String();
  }

  // ------------------------------------------
  // SQL SCALABILITY & PAGINATION ENGINE
  // ------------------------------------------
  static Future<Map<String, dynamic>> getDashboardData() async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE COALESCE(rentals.isCancelled, 0) = 0",
    );
    final groups = groupRentalsByInvoice(rows);

    double pendingCollections = 0.0;
    final custStats = <String, ({int invoices, double revenue})>{};

    for (final g in groups) {
      if (!g.isCancelled && g.isFullyReturned && !g.isSettled && g.balance > 0.01) {
        pendingCollections += g.balance;
      }
      final name = g.contractor.trim();
      if (name.isNotEmpty && (!g.isSale || g.isFullyReturned)) {
        final prev = custStats[name] ?? (invoices: 0, revenue: 0.0);
        custStats[name] = (
          invoices: prev.invoices + 1,
          revenue: prev.revenue + g.calculateTotalCost(),
        );
      }
    }

    final topList = custStats.entries
        .map((e) => {'name': e.key, 'invoices': e.value.invoices, 'revenue': e.value.revenue})
        .toList()
      ..sort((a, b) => (b['revenue'] as double).compareTo(a['revenue'] as double));

    final pos = await db.query('purchase_orders', where: 'COALESCE(isCancelled, 0) = 0 AND COALESCE(isReceived, 1) = 1');
    double pendingPayables = 0.0;
    for (final po in pos) {
      final bal = poBalance(po);
      if (bal > 0.01) pendingPayables += bal;
    }

    return {
      'pendingCollections': pendingCollections,
      'pendingPayables': pendingPayables,
      'topCustomers': topList.take(5).toList(),
    };
  }

  static Future<List<Map<String, dynamic>>> getOverdueRentals(int overdueDays) async {
    final db = await getDatabase();
    final cutoff = isoDate(DateTime.now().subtract(Duration(days: overdueDays)));
    return db.rawQuery('''
      SELECT rentals.orderId,
             MIN(rentals.id) as fallbackRentalId,
             MAX(COALESCE(o.proformaNumber, '')) as proformaNumber,
             MAX(COALESCE(NULLIF(o.orderType, ''), rentals.orderType, 'rental')) as orderType,
             rentals.contractor, rentals.checkoutDate,
             MAX(COALESCE(rentals.expectedReturnDate, '')) as expectedReturnDate,
             COUNT(rentals.id) as itemCount 
      FROM rentals 
      LEFT JOIN orders o ON rentals.orderId = o.id
      WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0
        AND (
          (COALESCE(expectedReturnDate, '') != '' AND date(expectedReturnDate) < date('now', 'localtime'))
          OR (LOWER(COALESCE(NULLIF(o.orderType, ''), rentals.orderType, 'rental')) != 'sale' AND COALESCE(expectedReturnDate, '') = '' AND checkoutDate <= ?)
        )
      GROUP BY rentals.orderId, rentals.contractor, rentals.checkoutDate
      ORDER BY rentals.checkoutDate ASC
    ''', [cutoff]);
  }

  static Future<List<Map<String, dynamic>>> getOverduePurchaseOrders() async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT po.*,
             COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), 'Unknown Supplier') as supplierName
      FROM purchase_orders po
      LEFT JOIN customers c ON po.supplierId = c.id
      WHERE COALESCE(po.isReceived, 0) = 0
        AND COALESCE(po.isCancelled, 0) = 0
        AND COALESCE(po.expectedDeliveryDate, '') != ''
        AND date(po.expectedDeliveryDate) < date('now', 'localtime')
      ORDER BY po.expectedDeliveryDate ASC
    ''');
  }

  // ------------------------------------------
  // Ledger Search & Filtering (Outstanding tab)
  // ------------------------------------------
  // Treat invoice-like input as explicit ID intent: "15", "#15", "INV#15", "Invoice 15".
  static bool _isLedgerIdIntent(String rawSearch) {
    final trimmed = rawSearch.trim();
    if (trimmed.isEmpty) return false;
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return false;
    return RegExp(r'^\s*#?\s*\d+\s*$').hasMatch(trimmed) ||
        RegExp(r'\b(?:inv|invoice)\s*#?\s*\d+\b', caseSensitive: false).hasMatch(trimmed);
  }

  static String _normalizeLedgerText(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]'), '');

  // Unified invoice key across grouped and fallback rentals.
  static int? _ledgerGroupIdOf(RentalGroup group) =>
      group.orderId ?? group.fallbackId ?? (group.items.firstOrNull?['id'] as int?);

  // Search matcher used only for the Outstanding ledger list.
  // Supports plain text matching plus normalized matching (ignores spaces/symbols).
  static bool _ledgerMatchesSearch(RentalGroup group, String rawSearch) {
    final trimmed = rawSearch.trim();
    if (trimmed.isEmpty) return true;

    final lower = trimmed.toLowerCase();
    final normalized = _normalizeLedgerText(trimmed);
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    final parsedSearchId = int.tryParse(digitsOnly);
    final groupId = _ledgerGroupIdOf(group);

    if (_isLedgerIdIntent(trimmed) && parsedSearchId != null && groupId == parsedSearchId) {
      return true;
    }

    final fields = <String>[
      group.contractor,
      group.phone,
      group.phone2,
      group.address,
      group.proformaNumber,
      group.invoiceNumber,
      group.customerRefNo,
      if (groupId != null) groupId.toString(),
      ...group.items.map((i) => i['orderCustomerName'] as String? ?? ''),
    ];

    for (final f in fields) {
      final v = f.toLowerCase();
      if (v.contains(lower)) return true;
      if (normalized.isNotEmpty && _normalizeLedgerText(v).contains(normalized)) return true;
    }

    if (parsedSearchId != null && groupId != null && groupId.toString().contains(parsedSearchId.toString())) {
      return true;
    }
    return false;
  }

  static Future<List<RentalGroup>> _getFilteredLedgerGroups({
    required String filterMode,
    required String search,
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final db = await getDatabase();
    // Pull once, then apply business rules in Dart to keep search behavior deterministic.
    final lines = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, COALESCE(orders.customerName, '') as orderCustomerName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
          "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo, "
          "CASE WHEN (rentals.phone2 IS NULL OR rentals.phone2 = '') THEN COALESCE(customers.phone2, '') ELSE rentals.phone2 END as phone2 "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN customers ON customers.name=rentals.contractor "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "ORDER BY rentals.checkoutDate ASC, rentals.id ASC",
    );

    var groups = groupRentalsByInvoice(lines);

    final trimmedSearch = search.trim();
    final digitsOnly = trimmedSearch.replaceAll(RegExp(r'[^0-9]'), '');
    final parsedSearchId = int.tryParse(digitsOnly);
    final scopedGroupId = orderId ??
        fallbackRentalId ??
        ((_isLedgerIdIntent(trimmedSearch) && parsedSearchId != null) ? parsedSearchId : null);

    // Scoped mode (navigation from History/Transactions): bypass global outstanding rules.
    if (scopedGroupId != null) {
      groups = groups.where((g) => _ledgerGroupIdOf(g) == scopedGroupId).toList();
      // Ensure we do not show fully paid/settled records in the Outstanding tab.
      groups = groups.where((g) => !g.isSettled && (g.isCancelled ? g.balance < -0.01 : g.balance.abs() > 0.01)).toList();
      return groups;
    }

    // Global Outstanding view rules (includes cancelled invoices with orphaned unrefunded advances).
    groups = groups.where((g) => (g.isFullyReturned || g.isCancelled) && !g.isSettled).toList();
    if (filterMode == 'Amount Due') {
      groups = groups.where((g) => !g.isCancelled && g.balance > 0.01).toList();
    } else if (filterMode == 'Refund Due') {
      groups = groups.where((g) => g.balance < -0.01).toList();
    } else {
      groups = groups.where((g) => (!g.isCancelled && g.balance > 0.01) || g.balance < -0.01).toList();
    }

    if (trimmedSearch.isNotEmpty) {
      groups = groups.where((g) => _ledgerMatchesSearch(g, trimmedSearch)).toList();
    }

    groups.sort((a, b) {
      final byDate = b.checkoutDate.compareTo(a.checkoutDate);
      if (byDate != 0) return byDate;
      return (_ledgerGroupIdOf(b) ?? 0).compareTo(_ledgerGroupIdOf(a) ?? 0);
    });
    return groups;
  }

  static Future<Map<String, double>> getLedgerTotals({
    required String filterMode,
    required String search,
    int? orderId,
    int? fallbackRentalId
  }) async {
    // Totals are derived from the exact same filtered set as the list to avoid mismatch.
    final groups = await _getFilteredLedgerGroups(
      filterMode: filterMode,
      search: search,
      orderId: orderId,
      fallbackRentalId: fallbackRentalId,
    );
    double totalDue = 0.0;
    double totalRefund = 0.0;
    for (final g in groups) {
      if (g.balance > 0.01) totalDue += g.balance;
      if (g.balance < -0.01) totalRefund += g.balance.abs();
    }
    return {
      'totalDue': totalDue,
      'totalRefund': totalRefund,
      'count': groups.length.toDouble(),
    };
  }

  static Future<List<RentalGroup>> getPaginatedLedgerGroups({
    required int offset,
    required int limit,
    required String filterMode,
    required String search,
    int? orderId,
    int? fallbackRentalId
  }) async {
    final groups = await _getFilteredLedgerGroups(
      filterMode: filterMode,
      search: search,
      orderId: orderId,
      fallbackRentalId: fallbackRentalId,
    );
    if (offset >= groups.length || limit <= 0) return [];
    final end = (offset + limit) > groups.length ? groups.length : (offset + limit);
    return groups.sublist(offset, end);
  }

  static Map<String, pw.Font>? _cachedFonts;
  static String? _cachedFontKey;

  static void invalidateFontCache() {
    _cachedFonts = null;
    _cachedFontKey = null;
  }

  static Future<Map<String, pw.Font>> _loadPdfFonts() async {
    final family = appSettingsNotifier.fontFamily;
    if (_cachedFonts != null && _cachedFontKey == family) return _cachedFonts!;

    String regAsset = 'assets/fonts/IBMPlexSansCondensed-Regular.ttf';
    String boldAsset = 'assets/fonts/IBMPlexSansCondensed-Bold.ttf';
    String italicAsset = 'assets/fonts/IBMPlexSansCondensed-Italic.ttf';

    if (family == 'Roboto') {
      regAsset = 'assets/fonts/Roboto-Regular.ttf';
      boldAsset = 'assets/fonts/Roboto-Bold.ttf';
      italicAsset = 'assets/fonts/Roboto-Italic.ttf';
    }

    final regular = pw.Font.ttf(await rootBundle.load(regAsset));
    final bold = pw.Font.ttf(await rootBundle.load(boldAsset));
    final italic = pw.Font.ttf(await rootBundle.load(italicAsset));
    _cachedFonts = {'regular': regular, 'bold': bold, 'italic': italic};
    _cachedFontKey = family;
    return _cachedFonts!;
  }

  static Future<Map<String, int>> getDashboardStats({int overdueDays = 30}) async {
    final db = await getDatabase();
    int q(List<Map> r) => r.first['c'] as int? ?? 0;
    final cutoff = isoDate(DateTime.now().subtract(Duration(days: overdueDays)));
    return {
      'items': q(await db.rawQuery('SELECT COUNT(*) as c FROM items')),
      'activeRentals': q(await db.rawQuery('SELECT COUNT(*) as c FROM rentals WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0')),
      'activeOrders': q(await db.rawQuery("SELECT COUNT(DISTINCT COALESCE('o:' || orderId, 'r:' || id)) as c FROM rentals WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0")),
      'returned': q(await db.rawQuery('SELECT COUNT(*) as c FROM rentals WHERE returned=1 AND COALESCE(isCancelled, 0) = 0')),
      'returnedOrders': q(await db.rawQuery("SELECT COUNT(DISTINCT COALESCE('o:' || orderId, 'r:' || id)) as c FROM rentals WHERE returned=1 AND COALESCE(isCancelled, 0) = 0")),
      'customers': q(await db.rawQuery("SELECT COUNT(*) as c FROM customers WHERE partyType = 'Customer'")),
      'overdue': q(await db.rawQuery(
        "SELECT COUNT(*) as c FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE (r.returned=0 OR r.returned IS NULL) AND COALESCE(r.isCancelled, 0) = 0 AND ((COALESCE(r.expectedReturnDate, '') != '' AND date(r.expectedReturnDate) < date('now', 'localtime')) OR (LOWER(COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental')) != 'sale' AND COALESCE(r.expectedReturnDate, '') = '' AND r.checkoutDate <= ?))",
        [cutoff],
      )),
      'overduePOs': q(await db.rawQuery(
        "SELECT COUNT(*) as c FROM purchase_orders WHERE COALESCE(isReceived, 0) = 0 AND COALESCE(isCancelled, 0) = 0 AND COALESCE(expectedDeliveryDate, '') != '' AND date(expectedDeliveryDate) < date('now', 'localtime')",
      )),
      'pendingPOs': q(await db.rawQuery(
        "SELECT COUNT(*) as c FROM purchase_orders WHERE COALESCE(isReceived, 0) = 0 AND COALESCE(isCancelled, 0) = 0",
      )),
    };
  }

  static Future<List<Map<String, dynamic>>> getActiveHoldersForItem(int itemId) async {
    final db = await getDatabase();
    return db.rawQuery('''
      SELECT r.id, r.orderId, r.contractor, r.phone, r.qty, r.checkoutDate,
             COALESCE(r.expectedReturnDate, '') as expectedReturnDate,
             r.rentalRate, COALESCE(r.billingUnit, 'day') as billingUnit,
             COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType,
             COALESCE(o.proformaNumber, '') as proformaNumber
      FROM rentals r
      LEFT JOIN orders o ON o.id = r.orderId
      WHERE r.itemId = ? AND (r.returned = 0 OR r.returned IS NULL) AND COALESCE(r.isCancelled, 0) = 0
      ORDER BY r.checkoutDate ASC, r.id ASC
    ''', [itemId]);
  }

  static Future<List<Map<String, dynamic>>> getItems({String? search, String? category}) async {
    final db = await getDatabase();
    final where = <String>[];
    final args = <dynamic>[];
    if (search != null && search.isNotEmpty) {
      where.add('(name LIKE ? OR category LIKE ? OR taxCode LIKE ? OR notes LIKE ?)');
      args.addAll(['%$search%', '%$search%', '%$search%', '%$search%']);
    }
    if (category != null && category != 'All') {
      where.add('category = ?');
      args.add(category);
    }
    return db.query(
        'items',
        where: where.isEmpty ? null : where.join(' AND '),
        whereArgs: args.isEmpty ? null : args,
        orderBy: 'name ASC'
    );
  }

  static Future<List<String>> getCategories() async {
    final db = await getDatabase();
    final rows = await db.rawQuery("SELECT DISTINCT category FROM items ORDER BY category ASC");
    return rows.map((r) => r['category'] as String? ?? 'General').toList();
  }

  static Future<void> insertItem(String name, int total, String category, String notes, {double purchasePrice = 0.0, String purchaseDate = '', int expectedLifeMonths = 0, double? defaultTaxRate, String taxCode = '', String billingUnit = 'day', double? defaultRentalRate, double? defaultSalePrice}) async {
    final db = await getDatabase();
    await db.insert('items', {
      'name': name,
      'total': total,
      'rented': 0,
      'category': category,
      'notes': notes,
      'purchasePrice': purchasePrice,
      'purchaseDate': purchaseDate,
      'expectedLifeMonths': expectedLifeMonths,
      'defaultTaxRate': defaultTaxRate,
      'taxCode': taxCode,
      'billingUnit': billingUnit == 'month' ? 'month' : 'day',
      'defaultRentalRate': defaultRentalRate,
      'defaultSalePrice': defaultSalePrice,
    });
  }

  static Future<void> updateItem(int id, String name, int total, String category, String notes, {double purchasePrice = 0.0, String purchaseDate = '', int expectedLifeMonths = 0, double? defaultTaxRate, String taxCode = '', String billingUnit = 'day', double? defaultRentalRate, double? defaultSalePrice, int? lostQty}) async {
    final db = await getDatabase();
    final rows = await db.query('items', columns: ['rented', 'lostQty'], where: 'id=?', whereArgs: [id]);
    final rented = rows.firstOrNull?['rented'] as int? ?? 0;
    final clampedRented = rented > total ? total : rented;
    final currentLost = rows.firstOrNull?['lostQty'] as int? ?? 0;
    final maxLost = (total - clampedRented).clamp(0, total);
    final clampedLost = (lostQty ?? currentLost).clamp(0, maxLost);
    await db.update('items', {
      'name': name,
      'total': total,
      'rented': clampedRented,
      'lostQty': clampedLost,
      'category': category,
      'notes': notes,
      'purchasePrice': purchasePrice,
      'purchaseDate': purchaseDate,
      'expectedLifeMonths': expectedLifeMonths,
      'defaultTaxRate': defaultTaxRate,
      'taxCode': taxCode,
      'billingUnit': billingUnit == 'month' ? 'month' : 'day',
      'defaultRentalRate': defaultRentalRate,
      'defaultSalePrice': defaultSalePrice,
    }, where: 'id=?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getAllRentals({String? search, int? limit, int? offset}) async {
    final db = await getDatabase();
    final args = <dynamic>[];
    String where = '';

    if (search != null && search.isNotEmpty) {
      where = "WHERE rentals.contractor LIKE ? OR items.name LIKE ? OR COALESCE(orders.proformaNumber, '') LIKE ? OR COALESCE(orders.invoiceNumber, '') LIKE ? OR COALESCE(orders.customerRefNo, '') LIKE ?";
      args.addAll(['%$search%', '%$search%', '%$search%', '%$search%', '%$search%']);
    }

    String limitClause = '';
    if (limit != null) {
      limitClause = " LIMIT $limit";
      if (offset != null) {
        limitClause += " OFFSET $offset";
      }
    }

    final rows = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
          "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo, "
          "CASE WHEN (rentals.phone2 IS NULL OR rentals.phone2 = '') THEN COALESCE(customers.phone2, '') ELSE rentals.phone2 END as phone2 "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN customers ON (rentals.customerId IS NOT NULL AND customers.id = rentals.customerId) OR (rentals.customerId IS NULL AND customers.name = rentals.contractor AND customers.partyType = 'Customer') "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "$where ORDER BY rentals.checkoutDate ASC, rentals.id ASC$limitClause",
      args.isEmpty ? null : args,
    );
    return rows;
  }

  static Future<void> _syncGroupSettlement(Transaction txn, {int? orderId, int? rentalId}) async {
    assert(orderId != null || rentalId != null);
    final lines = await txn.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE ${orderId != null ? 'rentals.orderId = ?' : 'rentals.id = ?'}",
      [orderId ?? rentalId],
    );
    if (lines.isEmpty) return;
    final grp = RentalGroup(orderId: orderId, fallbackId: orderId == null ? rentalId : null, items: lines);
    final int settledVal = (grp.isCancelled || grp.isFullyReturned) && grp.balance.abs() <= 0.01 ? 1 : 0;
    await txn.rawUpdate(
      'UPDATE rentals SET isSettled = ? WHERE ${orderId != null ? 'orderId = ?' : 'id = ?'}',
      [settledVal, orderId ?? rentalId],
    );
  }

  static Future<void> updateRentalGroup(RentalGroup group, {
    required String contractor, required String phone, required String phone2,
    required String address, required double advanceDeposit, required String paymentMethod,
    required String checkoutDate, required String notes, String expectedReturnDate = '', String? customerRefNo,
    bool updatePaymentTerms = false, int? paymentTermDays,
  }) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      if (group.isCancelled) {
        throw Exception('Cannot edit a cancelled/voided order.');
      }
      if (group.orderId != null) {
        // Check if a final invoice already exists for this order
        final orderData = await txn.query('orders', columns: ['invoiceNumber', 'voidedAt'], where: 'id=?', whereArgs: [group.orderId]);
        final hasInvoice = orderData.isNotEmpty && (orderData.first['invoiceNumber'] as String? ?? '').isNotEmpty;
        final isVoided = orderData.isNotEmpty && (orderData.first['voidedAt'] as String? ?? '').isNotEmpty;

        if (isVoided) {
          throw Exception('Cannot edit a cancelled/voided order.');
        }
        if (hasInvoice && !appSettingsNotifier.allowFinalInvoiceEditing) {
          throw Exception('Cannot edit: A final invoice has already been issued. Change the lock setting in Settings.');
        }

        final orderUpdates = <String, dynamic>{
          'customerName': contractor,
          'createdDate': checkoutDate,
        };
        if (customerRefNo != null) orderUpdates['customerRefNo'] = customerRefNo.trim();
        if (updatePaymentTerms) {
          DateTime? latestRet;
          for (final r in group.items) {
            final d = _safeParseDate(r['returnDate']);
            if (d != null && (latestRet == null || d.isAfter(latestRet))) latestRet = d;
          }
          final baseIso = latestRet != null ? isoDate(latestRet) : checkoutDate;
          orderUpdates['paymentTermDays'] = (paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null;
          orderUpdates['dueDate'] = computeDueDate(baseIso, paymentTermDays);
        }
        await txn.update('orders', orderUpdates, where: 'id=?', whereArgs: [group.orderId]);
      }

      bool isFirst = true;
      for (final r in group.items) {
        await txn.update('rentals', {
          'contractor': contractor,
          'phone': phone,
          'phone2': phone2,
          'address': address,
          'advanceDeposit': isFirst ? advanceDeposit : 0.0,
          'checkoutDate': checkoutDate,
          'expectedReturnDate': expectedReturnDate,
          'notes': notes,
          'paymentMethod': isFirst ? paymentMethod : ''
        }, where: 'id=?', whereArgs: [r['id']]);
        isFirst = false;
      }

      final fallbackId = group.fallbackId ?? (group.items.first['id'] as int);
      final logs = group.orderId != null
          ? await txn.query('payment_logs', where: 'orderId=?', whereArgs: [group.orderId], orderBy: 'id ASC')
          : await txn.query('payment_logs', where: 'fallbackRentalId=?', whereArgs: [fallbackId], orderBy: 'id ASC');

      final laterSum = logs.length > 1
          ? logs.skip(1).fold<double>(0.0, (s, l) => s + ((l['amount'] as num?)?.toDouble() ?? 0.0))
          : 0.0;
      final firstTarget = advanceDeposit - laterSum;

      if (logs.length > 1 && laterSum > 0.0001 && firstTarget < -0.0001) {
        throw Exception('Advance/Paid cannot be less than subsequent recorded payments (${formatMoney(laterSum)}). Delete later payment logs first.');
      }

      if (logs.isNotEmpty) {
        final firstLogId = logs.first['id'] as int;
        final firstDisc = (logs.first['discount'] as num?)?.toDouble() ?? 0.0;
        if (firstTarget.abs() < 0.0001 && firstDisc <= 0.0001) {
          await txn.delete('payment_logs', where: 'id=?', whereArgs: [firstLogId]);
        } else {
          final logUpdates = <String, dynamic>{
            'amount': firstTarget,
            'method': paymentMethod,
          };
          final oldPaidDate = (logs.first['paidAt'] as String? ?? '').split('T').first;
          final oldCheckoutDate = group.checkoutDate.split('T').first;
          if (oldPaidDate == oldCheckoutDate) {
            logUpdates['paidAt'] = checkoutDate;
          }
          await txn.update('payment_logs', logUpdates, where: 'id=?', whereArgs: [firstLogId]);
        }
      } else if (advanceDeposit.abs() > 0.0001) {
        await txn.insert('payment_logs', {
          'orderId': group.orderId,
          'fallbackRentalId': group.orderId == null ? fallbackId : null,
          'amount': advanceDeposit,
          'method': paymentMethod,
          'paidAt': checkoutDate,
        });
      }

      await _syncGroupSettlement(txn, orderId: group.orderId, rentalId: fallbackId);
    });
  }

  static Future<void> _finalizeOrderInvoice(Transaction txn, int orderId, String returnDate) async {
    final orderRow = (await txn.query('orders', where: 'id=?', whereArgs: [orderId])).firstOrNull;
    if (orderRow == null) return;
    final updates = <String, dynamic>{};
    if ((orderRow['invoiceNumber'] as String? ?? '').isEmpty) {
      final bizRows = await txn.query('business_info', where: 'id=1');
      final fyStartMonth = bizRows.isNotEmpty ? (bizRows.first['fyStartMonth'] as int? ?? 4) : 4;
      final dt = DateTime.parse(returnDate);
      final fyPrefix = getFiscalYear(dt, fyStartMonth);
      updates['invoiceNumber'] = await generateNextSequence(txn, 'INV', fyPrefix);
    }
    final existingDue = (orderRow['dueDate'] as String? ?? '').trim();
    if (existingDue.isEmpty && orderRow['paymentTermDays'] == null) {
      final custId = orderRow['customerId'] as int?;
      if (custId != null) {
        final custRow = (await txn.query('customers', columns: ['paymentTermDays'], where: 'id=?', whereArgs: [custId], limit: 1)).firstOrNull;
        final termDays = custRow?['paymentTermDays'] as int?;
        if (termDays != null && termDays >= 0) {
          updates['paymentTermDays'] = termDays;
          updates['dueDate'] = computeDueDate(returnDate, termDays);
        }
      }
    }
    if (updates.isNotEmpty) {
      await txn.update('orders', updates, where: 'id=?', whereArgs: [orderId]);
    }
  }

  static Future<void> returnOrderGroup(List<Map<String, dynamic>> items, String returnDate, {String? customerRefNo}) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      for (final r in items) {
        final itemId = r['itemId'] as int;
        final qty = r['qty'] as int;
        final rInfo = (await txn.rawQuery(
          "SELECT COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType "
          "FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE r.id = ?",
          [r['id']],
        )).firstOrNull;
        final isSale = ((rInfo?['orderType'] ?? r['orderOrderType'] ?? r['orderType']) as String? ?? 'rental').toLowerCase() == 'sale';
        final rows = await txn.query('items', columns: ['rented'], where: 'id=?', whereArgs: [itemId]);
        final rented = rows.firstOrNull?['rented'] as int? ?? 0;
        await txn.rawUpdate('UPDATE items SET rented=rented-? WHERE id=?', [qty.clamp(0, rented), itemId]);
        if (isSale) {
          await txn.rawUpdate('UPDATE items SET total = MAX(0, total - ?) WHERE id = ?', [qty, itemId]);
        }
        await txn.rawUpdate('UPDATE rentals SET returned=1, returnDate=? WHERE id=?', [returnDate, r['id']]);
      }

      if (items.isNotEmpty && items.first['orderId'] != null) {
        final orderId = items.first['orderId'] as int;
        if (customerRefNo != null) {
          await txn.update('orders', {'customerRefNo': customerRefNo.trim()}, where: 'id=?', whereArgs: [orderId]);
        }
        final activeCount = (await txn.rawQuery('SELECT COUNT(*) as c FROM rentals WHERE orderId=? AND (returned=0 OR returned IS NULL)', [orderId])).first['c'] as int? ?? 0;
        if (activeCount == 0) {
          await _finalizeOrderInvoice(txn, orderId, returnDate);
        }
        await _syncGroupSettlement(txn, orderId: orderId);
      } else {
        for (final r in items) {
          await _syncGroupSettlement(txn, rentalId: r['id'] as int);
        }
      }
    });
  }

  static Future<void> returnMultiplePartial(List<Map<String, dynamic>> returns, String returnDate, {String? customerRefNo}) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      int? orderId;
      final Set<int> touchedStandaloneIds = {};
      for (final ret in returns) {
        final rental = ret['rental'] as Map<String, dynamic>;
        int? lineOrderId = rental['orderId'] as int?;
        orderId ??= lineOrderId;
        final goodQty = ret['goodQty'] as int;
        final damagedQty = ret['damagedQty'] as int;
        final penalty = ret['penalty'] as double;
        final totalReturnQty = goodQty + damagedQty;

        if (totalReturnQty <= 0) continue;

        final rentalId = rental['id'] as int;
        final itemId = rental['itemId'] as int;
        final currentQty = rental['qty'] as int;
        final rInfo = (await txn.rawQuery(
          "SELECT COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType "
          "FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE r.id = ?",
          [rentalId],
        )).firstOrNull;
        final isSale = ((rInfo?['orderType'] ?? rental['orderOrderType'] ?? rental['orderType']) as String? ?? 'rental').toLowerCase() == 'sale';

        await txn.rawUpdate('UPDATE items SET rented=MAX(0, rented-?) WHERE id=?', [totalReturnQty, itemId]);

        if (isSale) {
          await txn.rawUpdate('UPDATE items SET total=MAX(0, total-?) WHERE id=?', [totalReturnQty, itemId]);
        } else if (damagedQty > 0) {
          await txn.rawUpdate('UPDATE items SET lostQty=lostQty+? WHERE id=?', [damagedQty, itemId]);
        }

        if (totalReturnQty >= currentQty) {
          await txn.rawUpdate('UPDATE rentals SET returned=1, returnDate=?, penaltyFee=?, damagedQty=? WHERE id=?', [returnDate, penalty, damagedQty, rentalId]);
          if (lineOrderId == null) touchedStandaloneIds.add(rentalId);
        } else {
          if (lineOrderId == null) {
            final bizRows = await txn.query('business_info', where: 'id=1');
            final biz = bizRows.isNotEmpty ? bizRows.first : <String, dynamic>{};
            final fyStartMonth = biz['fyStartMonth'] as int? ?? 4;
            final cDateStr = (rental['checkoutDate'] as String? ?? '').trim();
            final dt = _safeParseDate(cDateStr) ?? DateTime.now();
            final fyPrefix = getFiscalYear(dt, fyStartMonth);
            final proformaNum = await generateNextSequence(txn, 'ORD', fyPrefix);
            final newOrderId = await txn.insert('orders', {
              'customerId': rental['customerId'],
              'customerName': rental['contractor'] ?? '',
              'createdDate': cDateStr.isNotEmpty ? cDateStr : returnDate,
              'proformaNumber': proformaNum,
              'customerRefNo': (customerRefNo ?? '').trim(),
              'taxType': (rental['taxType'] as String?)?.isNotEmpty == true ? rental['taxType'] : 'none',
              'taxRate': rental['taxRate'] ?? 0.0,
              'taxMode': (rental['taxMode'] as String?)?.isNotEmpty == true ? rental['taxMode'] : 'exclusive',
              'taxRegNo': biz['taxRegNo'] ?? '',
              'orderType': isSale ? 'sale' : 'rental',
            });
            await txn.update('rentals', {'orderId': newOrderId}, where: 'id=?', whereArgs: [rentalId]);
            await txn.update(
              'payment_logs',
              {'orderId': newOrderId, 'fallbackRentalId': null},
              where: 'fallbackRentalId=?',
              whereArgs: [rentalId],
            );
            lineOrderId = newOrderId;
            orderId ??= newOrderId;
          }
          await txn.insert('rentals', {
            'itemId': itemId,
            'orderId': lineOrderId,
            'customerId': rental['customerId'],
            'contractor': rental['contractor'],
            'phone': rental['phone'] ?? '',
            'phone2': rental['phone2'] ?? '',
            'address': rental['address'],
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'qty': totalReturnQty,
            'checkoutDate': rental['checkoutDate'],
            'expectedReturnDate': rental['expectedReturnDate'] ?? '',
            'rentalRate': rental['rentalRate'],
            'returned': 1,
            'returnDate': returnDate,
            'notes': rental['notes'],
            'isSettled': 0,
            'paymentMethod': rental['paymentMethod'] ?? '',
            'penaltyFee': penalty,
            'damagedQty': damagedQty,
            'taxRate': rental['taxRate'],
            'taxType': rental['taxType'] ?? '',
            'taxMode': rental['taxMode'] ?? '',
            'taxCode': rental['taxCode'] ?? '',
            'billingUnit': rental['billingUnit'] ?? 'day',
            'orderType': isSale ? 'sale' : 'rental',
          });
          await txn.rawUpdate('UPDATE rentals SET qty=qty-? WHERE id=?', [totalReturnQty, rentalId]);
        }
      }

      if (orderId != null) {
        if (customerRefNo != null) {
          await txn.update('orders', {'customerRefNo': customerRefNo.trim()}, where: 'id=?', whereArgs: [orderId]);
        }
        final activeCount = (await txn.rawQuery('SELECT COUNT(*) as c FROM rentals WHERE orderId=? AND (returned=0 OR returned IS NULL)', [orderId])).first['c'] as int? ?? 0;
        if (activeCount == 0) {
          await _finalizeOrderInvoice(txn, orderId, returnDate);
        }
        await _syncGroupSettlement(txn, orderId: orderId);
      }
      for (final rid in touchedStandaloneIds) {
        await _syncGroupSettlement(txn, rentalId: rid);
      }
    });
  }

  static Future<int?> addPaymentToRentalGroup(int firstId, double amount, bool isFull, List<int> allIds, {String paymentMethod = '', double discountAmount = 0.0, double roundOff = 0.0, String? paidAt, String batchId = '', String referenceNo = ''}) async {
    final db = await getDatabase();
    return db.transaction((txn) async {
      int? insertedLogId;
      final head = (await txn.query('rentals', columns: ['orderId'], where: 'id=?', whereArgs: [firstId], limit: 1)).firstOrNull;
      final orderId = head?['orderId'] as int?;
      // Store an explicit payment/refund log when a monetary amount, discount, or round-off was entered.
      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        insertedLogId = await txn.insert('payment_logs', {
          'orderId': orderId,
          'fallbackRentalId': orderId == null ? firstId : null,
          'amount': amount,
          'method': paymentMethod,
          'paidAt': paidAt ?? DateTime.now().toIso8601String(),
          'batchId': batchId,
          'referenceNo': referenceNo,
          'discount': discountAmount > 0.0001 ? discountAmount : 0.0,
          'roundOff': roundOff.abs() > 0.0001 ? roundOff : 0.0,
        });
      }
      // Keep running financial state on the group head row.
      await txn.rawUpdate(
        'UPDATE rentals SET advanceDeposit=advanceDeposit+?, discount=discount+?, roundOff=COALESCE(roundOff, 0)+?, paymentMethod=? WHERE id=?',
        [amount, discountAmount, roundOff, paymentMethod, firstId],
      );
      await _syncGroupSettlement(txn, orderId: orderId, rentalId: firstId);
      return insertedLogId;
    });
  }

  static Future<({String batchId, List<int> logIds})> recordBulkOrderPayment({
    required List<Map<String, dynamic>> allocations,
    required String paymentMethod,
    required String paidAt,
    String referenceNo = '',
  }) async {
    final db = await getDatabase();
    return db.transaction((txn) async {
      final bizRows = await txn.query('business_info', where: 'id=1');
      final fyStartMonth = bizRows.isNotEmpty ? (bizRows.first['fyStartMonth'] as int? ?? 4) : 4;
      final dt = _safeParseDate(paidAt) ?? DateTime.now();
      final fyPrefix = getFiscalYear(dt, fyStartMonth);
      final batchId = await generateNextSequence(txn, 'PAY', fyPrefix);
      final logIds = <int>[];

      for (final alloc in allocations) {
        final firstId = alloc['firstId'] as int;
        final amount = (alloc['amount'] as num).toDouble();
        final disc = (alloc['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (alloc['roundOff'] as num?)?.toDouble() ?? 0.0;
        final isFull = alloc['isFull'] as bool? ?? false;
        if (amount.abs() <= 0.0001 && disc <= 0.0001 && ro.abs() <= 0.0001 && !isFull) continue;

        final head = (await txn.query('rentals', columns: ['orderId'], where: 'id=?', whereArgs: [firstId], limit: 1)).firstOrNull;
        final orderId = head?['orderId'] as int?;
        if (amount.abs() > 0.0001 || disc > 0.0001 || ro.abs() > 0.0001) {
          final id = await txn.insert('payment_logs', {
            'orderId': orderId,
            'fallbackRentalId': orderId == null ? firstId : null,
            'amount': amount,
            'method': paymentMethod,
            'paidAt': paidAt,
            'batchId': batchId,
            'referenceNo': referenceNo,
            'discount': disc > 0.0001 ? disc : 0.0,
            'roundOff': ro.abs() > 0.0001 ? ro : 0.0,
          });
          logIds.add(id);
        }
        await txn.rawUpdate(
          'UPDATE rentals SET advanceDeposit=advanceDeposit+?, discount=discount+?, roundOff=COALESCE(roundOff, 0)+?, paymentMethod=? WHERE id=?',
          [amount, disc, ro, paymentMethod, firstId],
        );
        await _syncGroupSettlement(txn, orderId: orderId, rentalId: firstId);
      }
      return (batchId: batchId, logIds: logIds);
    });
  }

  static Future<int> deleteOrderPaymentLog(int logId, {bool deleteWholeBatch = false}) async {
    final db = await getDatabase();
    final relPathsToDelete = <String>[];
    final deletedCount = await db.transaction((txn) async {
      final target = (await txn.query('payment_logs', where: 'id = ?', whereArgs: [logId])).firstOrNull;
      if (target == null) return 0;

      final batchId = (target['batchId'] as String? ?? '').trim();
      final logsToDelete = (deleteWholeBatch && batchId.isNotEmpty)
          ? await txn.query('payment_logs', where: 'batchId = ?', whereArgs: [batchId])
          : [target];

      final Map<String, ({int? orderId, int? fallbackId, double sumAmt, double sumDisc, double sumRoundOff, double sumRecovery})> affected = {};
      for (final row in logsToDelete) {
        final oid = row['orderId'] as int?;
        final fid = row['fallbackRentalId'] as int?;
        final amt = (row['amount'] as num?)?.toDouble() ?? 0.0;
        final disc = (row['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (row['roundOff'] as num?)?.toDouble() ?? 0.0;
        final isRec = (row['isRecovery'] as int? ?? 0) == 1;
        final key = oid != null ? 'o:$oid' : 'f:${fid ?? 0}';
        final prev = affected[key];
        affected[key] = (
          orderId: oid,
          fallbackId: fid,
          sumAmt: (prev?.sumAmt ?? 0.0) + amt,
          sumDisc: (prev?.sumDisc ?? 0.0) + disc,
          sumRoundOff: (prev?.sumRoundOff ?? 0.0) + ro,
          sumRecovery: (prev?.sumRecovery ?? 0.0) + (isRec ? amt : 0.0),
        );
      }

      final ids = logsToDelete.map((r) => r['id'] as int).toList();
      final placeholders = List.filled(ids.length, '?').join(',');
      final attRows = await txn.rawQuery(
        'SELECT storedRelPath FROM attachments WHERE entityType = ? AND entityId IN ($placeholders)',
        ['payment_log', ...ids],
      );
      for (final a in attRows) {
        final rel = a['storedRelPath'] as String? ?? '';
        if (rel.isNotEmpty) relPathsToDelete.add(rel);
      }
      await txn.rawDelete(
        'DELETE FROM attachments WHERE entityType = ? AND entityId IN ($placeholders)',
        ['payment_log', ...ids],
      );
      await txn.rawDelete('DELETE FROM payment_logs WHERE id IN ($placeholders)', ids);

      for (final entry in affected.values) {
        int? headId;
        if (entry.orderId != null) {
          final head = (await txn.query('rentals', columns: ['id'], where: 'orderId = ?', whereArgs: [entry.orderId], orderBy: 'id ASC', limit: 1)).firstOrNull;
          headId = head?['id'] as int?;
        } else {
          headId = entry.fallbackId;
        }
        if (headId == null) continue;

        final remLogs = entry.orderId != null
            ? await txn.query('payment_logs', columns: ['method'], where: 'orderId = ?', whereArgs: [entry.orderId], orderBy: 'id DESC', limit: 1)
            : await txn.query('payment_logs', columns: ['method'], where: 'fallbackRentalId = ?', whereArgs: [headId], orderBy: 'id DESC', limit: 1);
        final lastMethod = remLogs.isNotEmpty ? (remLogs.first['method'] as String? ?? '') : '';

        await txn.rawUpdate(
          'UPDATE rentals SET advanceDeposit = advanceDeposit - ?, badDebt = COALESCE(badDebt, 0) + ?, discount = MAX(0, COALESCE(discount, 0) - ?), roundOff = COALESCE(roundOff, 0) - ?, paymentMethod = ? WHERE id = ?',
          [entry.sumAmt, entry.sumRecovery, entry.sumDisc, entry.sumRoundOff, lastMethod, headId],
        );

        await _syncGroupSettlement(txn, orderId: entry.orderId, rentalId: entry.orderId == null ? headId : null);
      }
      return ids.length;
    });
    for (final rel in relPathsToDelete) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return deletedCount;
  }

  static Future<void> cancelRentalGroup(List<int> rentalIds) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      final nowIso = isoNow();
      final Set<int> touchedOrders = {};
      final Set<int> touchedStandalone = {};
      for (final id in rentalIds) {
        // Fetch current rental state to handle inventory
        final List<Map<String, dynamic>> result = await txn.query('rentals', where: 'id=?', whereArgs: [id]);
        if (result.isNotEmpty) {
          final rental = result.first;
          final int itemId = rental['itemId'] as int;
          final int qty = rental['qty'] as int;
          final int returned = rental['returned'] as int? ?? 0;
          final int wasCancelled = rental['isCancelled'] as int? ?? 0;
          final int? orderId = rental['orderId'] as int?;

          if (wasCancelled == 0) {
            final isSale = (rental['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
            if (isSale && returned == 1) {
              // Restore already-delivered sold units back to owned inventory.
              await txn.rawUpdate('UPDATE items SET total = total + ? WHERE id = ?', [qty, itemId]);
            } else if (returned == 0) {
              // Reclaim inventory reservation if the rented or pending-delivery item was still "Out".
              await txn.rawUpdate('UPDATE items SET rented = MAX(0, rented - ?) WHERE id = ?', [qty, itemId]);
            }
            // Mark as cancelled with audit timestamp
            await txn.rawUpdate('UPDATE rentals SET isCancelled=1, voidedAt=? WHERE id=?', [nowIso, id]);
          }
          if (orderId != null) {
            touchedOrders.add(orderId);
          } else {
            touchedStandalone.add(id);
          }
        }
      }
      // Keep cancelled groups with orphaned advances open (isSettled=0) so Refund Due surfaces in Ledger.
      for (final oid in touchedOrders) {
        final rows = await txn.query('rentals', columns: ['advanceDeposit'], where: 'orderId=?', whereArgs: [oid]);
        final totalAdv = rows.fold<double>(0.0, (s, r) => s + ((r['advanceDeposit'] as num?)?.toDouble() ?? 0.0));
        await txn.rawUpdate('UPDATE rentals SET isSettled=? WHERE orderId=?', [totalAdv > 0.01 ? 0 : 1, oid]);
        await txn.rawUpdate("UPDATE orders SET voidedAt = CASE WHEN COALESCE(voidedAt, '') = '' THEN ? ELSE voidedAt END WHERE id=?", [nowIso, oid]);
      }
      for (final rid in touchedStandalone) {
        final rows = await txn.query('rentals', columns: ['advanceDeposit'], where: 'id=?', whereArgs: [rid]);
        final totalAdv = rows.fold<double>(0.0, (s, r) => s + ((r['advanceDeposit'] as num?)?.toDouble() ?? 0.0));
        await txn.rawUpdate('UPDATE rentals SET isSettled=? WHERE id=?', [totalAdv > 0.01 ? 0 : 1, rid]);
      }
    });
  }

  static Future<List<Map<String, dynamic>>> getCustomers({String? search, String partyType = 'Customer'}) async {
    final db = await getDatabase();
    if (search != null && search.isNotEmpty) {
      return db.query('customers', where: 'partyType = ? AND (name LIKE ? OR phone LIKE ? OR phone2 LIKE ? OR customerNumber LIKE ? OR taxRegNo LIKE ?)', whereArgs: [partyType, '%$search%', '%$search%', '%$search%', '%$search%', '%$search%'], orderBy: 'name ASC');
    }
    return db.query('customers', where: 'partyType = ?', whereArgs: [partyType], orderBy: 'name ASC');
  }

  static Future<int> insertCustomer(
    String name,
    String phone,
    String phone2,
    String email,
    String address, {
    String notes = '',
    String joinedDate = '',
    String partyType = 'Customer',
    String taxRegNo = '',
    String customerNumber = '',
    String bankName = '',
    String bankAccountName = '',
    String bankAccountNo = '',
    String bankCode = '',
    String bankExtra = '',
    String upiId = '',
    String upiName = '',
    String paymentLink = '',
    int? paymentTermDays,
  }) async {
    final db = await getDatabase();
    return db.insert('customers', {
      'customerNumber': customerNumber,
      'name': name,
      'phone': phone,
      'phone2': phone2,
      'email': email,
      'address': address,
      'notes': notes,
      'joinedDate': joinedDate.isNotEmpty ? joinedDate : isoNow(),
      'isBlacklisted': 0,
      'partyType': partyType,
      'taxRegNo': taxRegNo,
      'bankName': bankName,
      'bankAccountName': bankAccountName,
      'bankAccountNo': bankAccountNo,
      'bankCode': bankCode,
      'bankExtra': bankExtra,
      'upiId': upiId,
      'upiName': upiName,
      'paymentLink': paymentLink,
      'paymentTermDays': (paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null,
    });
  }

  static Future<void> updateCustomer(
    int id,
    String name,
    String phone,
    String phone2,
    String email,
    String address, {
    String notes = '',
    String joinedDate = '',
    int isBlacklisted = 0,
    String partyType = 'Customer',
    String taxRegNo = '',
    String customerNumber = '',
    String? bankName,
    String? bankAccountName,
    String? bankAccountNo,
    String? bankCode,
    String? bankExtra,
    String? upiId,
    String? upiName,
    String? paymentLink,
    bool updatePaymentTerms = false,
    int? paymentTermDays,
  }) async {
    final db = await getDatabase();
    final data = <String, dynamic>{
      'customerNumber': customerNumber,
      'name': name,
      'phone': phone,
      'phone2': phone2,
      'email': email,
      'address': address,
      'notes': notes,
      'joinedDate': joinedDate,
      'isBlacklisted': isBlacklisted,
      'partyType': partyType,
      'taxRegNo': taxRegNo,
    };
    if (bankName != null) data['bankName'] = bankName;
    if (bankAccountName != null) data['bankAccountName'] = bankAccountName;
    if (bankAccountNo != null) data['bankAccountNo'] = bankAccountNo;
    if (bankCode != null) data['bankCode'] = bankCode;
    if (bankExtra != null) data['bankExtra'] = bankExtra;
    if (upiId != null) data['upiId'] = upiId;
    if (upiName != null) data['upiName'] = upiName;
    if (paymentLink != null) data['paymentLink'] = paymentLink;
    if (updatePaymentTerms) {
      data['paymentTermDays'] = (paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null;
    }
    await db.transaction((txn) async {
      final existing = (await txn.query('customers', columns: ['name'], where: 'id=?', whereArgs: [id], limit: 1)).firstOrNull;
      final oldName = existing?['name'] as String? ?? '';
      await txn.update('customers', data, where: 'id=?', whereArgs: [id]);
      if (oldName != name) {
        await txn.update('orders', {'customerName': name}, where: 'customerId=?', whereArgs: [id]);
        await txn.update('rentals', {'contractor': name}, where: 'customerId=?', whereArgs: [id]);
      }
    });
  }

  static Future<void> toggleBlacklist(int id, bool blacklist) async {
    final db = await getDatabase();
    await db.update('customers', {'isBlacklisted': blacklist ? 1 : 0}, where: 'id=?', whereArgs: [id]);
  }

  static Future<double> getCustomerOwedBalance(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
        "SELECT rentals.*, items.name as itemName, COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo FROM rentals JOIN items ON rentals.itemId=items.id LEFT JOIN orders ON orders.id=rentals.orderId WHERE rentals.customerId=? OR (rentals.customerId IS NULL AND rentals.contractor=?) ORDER BY rentals.checkoutDate ASC, rentals.id ASC",
        [customerId, customerName]
    );
    return groupRentalsByInvoice(rows).where((g) => !g.isCancelled && g.isFullyReturned && !g.isSettled && g.balance > 0.01).fold<double>(0.0, (s, g) => s + g.balance);
  }

  static Future<double> getSupplierOwedBalance(int supplierId, String supplierName) async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
      '''
      SELECT po.grandTotal, po.roundOff, po.amountPaid, po.isCancelled, po.isReceived
      FROM purchase_orders po
      LEFT JOIN customers c ON po.supplierId = c.id
      WHERE po.supplierId = ? OR c.name = ? OR po.supplierId IN (SELECT s.id FROM suppliers s WHERE s.name = ?)
      ''',
      [supplierId, supplierName, supplierName],
    );
    double owed = 0.0;
    for (final po in rows) {
      if ((po['isCancelled'] as int? ?? 0) == 1) continue;
      if ((po['isReceived'] as int? ?? 1) != 1) continue;
      final bal = poBalance(po);
      if (bal > 0.01) owed += bal;
    }
    return owed;
  }

  static Future<List<RentalGroup>> getCustomerRentalHistory(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
          "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE rentals.customerId=? OR (rentals.customerId IS NULL AND rentals.contractor=?) "
          "ORDER BY rentals.checkoutDate DESC, rentals.id DESC",
      [customerId, customerName],
    );
    return groupRentalsByInvoice(rows);
  }

  static Future<Map<String, dynamic>> getCustomerLifetimeStats(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE rentals.customerId=? OR (rentals.customerId IS NULL AND rentals.contractor=?) "
          "ORDER BY rentals.checkoutDate ASC, rentals.id ASC",
      [customerId, customerName],
    );
    final groups = groupRentalsByInvoice(rows);
    double totalSpent   = 0.0;
    double owedBalance  = 0.0;
    double refundBalance = 0.0;
    double badDebtTotal = 0.0;
    int activeRentals   = 0;

    // Stats are computed per grouped invoice to avoid double counting line items.
    for (final g in groups) {
      if (g.isCancelled) {
        if (!g.isSettled && g.balance < -0.01) {
          refundBalance += g.balance.abs();
        }
        continue;
      }
      if (!g.isSale || g.isFullyReturned) totalSpent += g.calculateTotalCost();
      badDebtTotal += g.badDebt;
      if (!g.isFullyReturned) activeRentals += g.items.where((r) => r['returned'] == 0 && (r['isCancelled'] as int? ?? 0) == 0).length;
      if (g.isFullyReturned && !g.isSettled) {
        if (g.balance > 0.01) owedBalance  += g.balance;
        if (g.balance < -0.01) refundBalance += g.balance.abs();
      }
    }

    return {
      'totalSpent': totalSpent,
      'totalInvoices': groups.length,
      'activeRentals': activeRentals,
      'owedBalance': owedBalance,
      'refundBalance': refundBalance,
      'badDebt': badDebtTotal,
    };
  }

  static Future<Map<String, dynamic>> getSupplierLifetimeStats(int supplierId, String supplierName) async {
    final db = await getDatabase();
    final pos = await db.rawQuery('''
        SELECT po.*, 
               COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), ?) as supplierName, 
               COALESCE(c.phone, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone, 
               COALESCE(c.phone2, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone2,
$_poItemsSummarySql
        FROM purchase_orders po 
        LEFT JOIN customers c ON po.supplierId = c.id 
        WHERE po.supplierId = ? OR c.name = ? OR po.supplierId IN (SELECT s.id FROM suppliers s WHERE s.name = ?)
        ORDER BY po.id DESC
    ''', [supplierName, supplierId, supplierName, supplierName]);

    double totalProcured = 0.0;
    double payableBal = 0.0;
    double overpaidBal = 0.0;
    int activePOs = 0;

    for (final po in pos) {
      final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
      final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
      if (isCancelled) {
        if (ap > 0.01) overpaidBal += ap;
        continue;
      }

      final gt = effectivePOFinancials(po).grandTotal;
      final bal = poBalance(po);
      final isReceived = (po['isReceived'] as int? ?? 1) == 1;

      totalProcured += gt;
      if (!isReceived) {
        activePOs++;
      } else {
        if (bal > 0.01) {
          payableBal += bal;
        } else if (bal < -0.01) {
          overpaidBal += bal.abs();
        }
      }
    }

    return {
      'totalSpent': totalProcured,
      'totalInvoices': pos.length,
      'activeRentals': activePOs,
      'owedBalance': payableBal,
      'refundBalance': overpaidBal,
      'badDebt': 0.0,
      'pos': pos,
    };
  }

  static Future<int> createOrder(int? customerId, String customerName, String createdDate, {String? taxModeOverride, String customerRefNo = '', String orderType = 'rental'}) async {
    final db = await getDatabase();
    final normalizedType = orderType.toLowerCase() == 'sale' ? 'sale' : 'rental';
    return db.transaction((txn) async {
      final bizRows = await txn.query('business_info', where: 'id=1');
      final biz = bizRows.isNotEmpty ? bizRows.first : {};
      final fyStartMonth = biz['fyStartMonth'] as int? ?? 4;
      final dt = DateTime.parse(createdDate);
      final fyPrefix = getFiscalYear(dt, fyStartMonth);
      final proformaNum = await generateNextSequence(txn, 'ORD', fyPrefix);

      return await txn.insert('orders', {
        'customerId': customerId,
        'customerName': customerName,
        'createdDate': createdDate,
        'proformaNumber': proformaNum,
        'customerRefNo': customerRefNo.trim(),
        'taxType': biz['taxType'] ?? 'none',
        'taxRate': biz['taxRate'] ?? 0.0,
        'taxMode': taxModeOverride ?? (biz['taxMode'] ?? 'exclusive'),
        'taxRegNo': biz['taxRegNo'] ?? '',
        'orderType': normalizedType,
      });
    });
  }

  static Future<void> createOrderRentals(int orderId, List<Map<String, dynamic>> items, {String? orderType}) async {
    final db = await getDatabase();
    await db.transaction((txn) async {
      String resolvedType = (orderType ?? '').toLowerCase();
      if (resolvedType.isEmpty) {
        final ordRow = (await txn.query('orders', columns: ['orderType'], where: 'id=?', whereArgs: [orderId], limit: 1)).firstOrNull;
        resolvedType = (ordRow?['orderType'] as String? ?? 'rental').toLowerCase();
      }
      final bool isSale = resolvedType == 'sale';

      double initialAdvance = 0.0;
      String initialMethod = '';
      String initialPaidAt = isoNow();

      for (final it in items) {
        final itemId = it['itemId'] as int;
        final qty = it['qty'] as int;
        final rate = (it['rate'] as num?)?.toDouble() ?? 0.0;
        final advance = (it['advanceDeposit'] as num?)?.toDouble() ?? 0.0;
        final lineDate = (it['checkoutDate'] as String? ?? '').trim().isNotEmpty
            ? (it['checkoutDate'] as String)
            : isoNow();

        if (initialAdvance.abs() < 0.0001 && advance.abs() > 0.0001) {
          initialAdvance = advance;
          initialMethod = (it['paymentMethod'] as String? ?? '').trim();
          initialPaidAt = lineDate;
        }

        final rows = await txn.query('items', columns: ['total', 'rented', 'lostQty'], where: 'id=?', whereArgs: [itemId]);
        if (rows.isEmpty) throw Exception('Item not found');

        final total = rows.first['total'] as int? ?? 0;
        final rented = rows.first['rented'] as int? ?? 0;
        final lost = rows.first['lostQty'] as int? ?? 0;
        final avail = (total - rented - lost).clamp(0, total);
        if (qty > avail) throw Exception('Not enough available stock for item $itemId (Available: $avail)');

        await txn.insert('rentals', {
          'itemId': itemId,
          'customerId': it['customerId'],
          'contractor': it['contractor'] ?? '',
          'phone': it['phone'] ?? '',
          'phone2': it['phone2'] ?? '',
          'address': it['address'] ?? '',
          'advanceDeposit': it['advanceDeposit'] ?? 0.0,
          'discount': it['discount'] ?? 0.0,
          'rentalRate': rate,
          'qty': qty,
          'checkoutDate': lineDate,
          'orderId': orderId,
          'returned': 0,
          'returnDate': null,
          'notes': it['notes'] ?? '',
          'isSettled': 0,
          'paymentMethod': it['paymentMethod'] ?? '',
          'taxRate': it['taxRate'],
          'taxType': it['taxType'] ?? '',
          'taxMode': it['taxMode'] ?? '',
          'taxCode': it['taxCode'] ?? '',
          'billingUnit': isSale ? 'day' : (((it['billingUnit'] as String? ?? 'day') == 'month') ? 'month' : 'day'),
          'expectedReturnDate': (it['expectedReturnDate'] as String? ?? '').trim(),
          'orderType': isSale ? 'sale' : 'rental',
        });
        await txn.update('items', {'rented': rented + qty}, where: 'id=?', whereArgs: [itemId]);
      }

      if (initialAdvance.abs() > 0.0001) {
        await txn.insert('payment_logs', {
          'orderId': orderId,
          'fallbackRentalId': null,
          'amount': initialAdvance,
          'method': initialMethod,
          'paidAt': initialPaidAt,
        });
      }
    });
  }

  static Future<Map<String, List<Map<String, dynamic>>>> getPaymentLogsForGroups(List<RentalGroup> groups) async {
    final orderIds = <int>{};
    final fallbackIds = <int>{};
    for (final g in groups) {
      if (g.orderId != null) {
        orderIds.add(g.orderId!);
      } else if (g.fallbackId != null) {
        fallbackIds.add(g.fallbackId!);
      } else {
        final id = g.items.firstOrNull?['id'] as int?;
        if (id != null) fallbackIds.add(id);
      }
    }
    if (orderIds.isEmpty && fallbackIds.isEmpty) return {};

    final db = await getDatabase();
    final rows = <Map<String, dynamic>>[];

    if (orderIds.isNotEmpty) {
      final placeholders = List.filled(orderIds.length, '?').join(',');
      final result = await db.rawQuery(
        "SELECT id, orderId, fallbackRentalId, amount, method, paidAt "
            "FROM payment_logs WHERE orderId IN ($placeholders) ORDER BY paidAt ASC, id ASC",
        orderIds.toList(),
      );
      rows.addAll(result.map((r) => Map<String, dynamic>.from(r)));
    }

    if (fallbackIds.isNotEmpty) {
      final placeholders = List.filled(fallbackIds.length, '?').join(',');
      final result = await db.rawQuery(
        "SELECT id, orderId, fallbackRentalId, amount, method, paidAt "
            "FROM payment_logs WHERE fallbackRentalId IN ($placeholders) ORDER BY paidAt ASC, id ASC",
        fallbackIds.toList(),
      );
      rows.addAll(result.map((r) => Map<String, dynamic>.from(r)));
    }

    rows.sort((a, b) {
      final byDate = (a['paidAt'] as String? ?? '').compareTo(b['paidAt'] as String? ?? '');
      if (byDate != 0) return byDate;
      return ((a['id'] as int?) ?? 0).compareTo((b['id'] as int?) ?? 0);
    });

    final map = <String, List<Map<String, dynamic>>>{};
    for (final r in rows) {
      final orderId = r['orderId'] as int?;
      final fallbackId = r['fallbackRentalId'] as int?;
      final key = orderId != null ? 'o:$orderId' : 'f:$fallbackId';
      map.putIfAbsent(key, () => []).add(r);
    }
    return map;
  }

  static Future<List<Map<String, dynamic>>> getPaymentHistory({
    String search = '',
    String type = 'All',
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final db = await getDatabase();
    final where = <String>[];
    final args = <dynamic>[];

    // Scoped mode: show logs for one specific invoice group only.
    if (orderId != null) {
      where.add('p.orderId = ?');
      args.add(orderId);
    } else if (fallbackRentalId != null) {
      where.add('p.fallbackRentalId = ?');
      args.add(fallbackRentalId);
    }

    if (type == 'Payment') {
      where.add('(p.amount > 0 OR (p.amount = 0 AND (COALESCE(p.discount, 0) > 0 OR COALESCE(p.roundOff, 0) != 0)))');
    }
    if (type == 'Refund') {
      where.add('p.amount < 0');
    }

    final s = search.trim();
    if (s.isNotEmpty) {
      where.add(
        "(COALESCE(o.customerName, r.contractor, '') LIKE ? "
            "OR COALESCE(o.proformaNumber, '') LIKE ? "
            "OR COALESCE(o.invoiceNumber, '') LIKE ? "
            "OR COALESCE(o.customerRefNo, '') LIKE ? "
            "OR COALESCE(p.method, '') LIKE ? "
            "OR COALESCE(p.batchId, '') LIKE ? "
            "OR COALESCE(p.referenceNo, '') LIKE ? "
            "OR CAST(COALESCE(p.orderId, p.fallbackRentalId) AS TEXT) LIKE ?)",
      );
      args.addAll(['%$s%', '%$s%', '%$s%', '%$s%', '%$s%', '%$s%', '%$s%', '%$s%']);
    }

    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    // firstLogId helps UI tag the original advance/security entry per invoice group.
    final rows = await db.rawQuery(
      "SELECT p.id, p.orderId, p.fallbackRentalId, p.amount, COALESCE(p.discount, 0) AS discount, COALESCE(p.roundOff, 0) AS roundOff, p.method, p.paidAt, "
          "COALESCE(p.batchId, '') AS batchId, COALESCE(p.referenceNo, '') AS referenceNo, "
          "COALESCE(o.customerName, r.contractor, '') AS customerName, "
          "COALESCE(o.proformaNumber, '') AS proformaNumber, COALESCE(o.invoiceNumber, '') AS invoiceNumber, COALESCE(o.customerRefNo, '') AS customerRefNo, "
          "COALESCE(o.createdDate, r.checkoutDate, '') AS baseDate, "
          "COALESCE(r.isCancelled, (SELECT MAX(isCancelled) FROM rentals WHERE orderId = p.orderId), 0) AS isCancelled, "
          "(SELECT MIN(id) FROM payment_logs p2 WHERE COALESCE(p2.orderId, -1) = COALESCE(p.orderId, -1) AND COALESCE(p2.fallbackRentalId, -1) = COALESCE(p.fallbackRentalId, -1)) AS firstLogId "
          "FROM payment_logs p "
          "LEFT JOIN orders o ON p.orderId = o.id "
          "LEFT JOIN rentals r ON p.fallbackRentalId = r.id "
          "$whereSql "
          "ORDER BY p.paidAt DESC, p.id DESC",
      args,
    );
    return rows.map((r) => Map<String, dynamic>.from(r)).toList();
  }

  static Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await getDatabase();
    return db.query('orders', orderBy: 'createdDate DESC');
  }

  static Future<List<Map<String, dynamic>>> getRentalsByOrder(int orderId) async {
    final db = await getDatabase();
    return db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
          "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE rentals.orderId=?",
      [orderId],
    );
  }

  static Map<String, dynamic>? _cachedBizInfo;

  static String _inferCountryFromLegacyBiz(Map<String, dynamic> row, String fallbackCurr) {
    final tp = (row['taxProfile'] as String? ?? '').trim();
    if (tp == 'USA (Sales Tax)') return 'US';
    if (tp == 'UK (VAT)') return 'GB';
    if (tp == 'Germany (VAT)') return 'EU';
    if (tp == 'Japan (Consumption Tax)') return 'JP';
    if (tp == 'China (VAT)') return 'CN';
    if (tp == 'UAE (VAT)') return 'AE';
    if (tp == 'Australia (GST)') return 'AU';
    if (tp == 'Canada (GST)') return 'CA';
    if (tp == 'India (GST)' || (row['upiId'] as String? ?? '').trim().isNotEmpty) return 'IN';
    switch (fallbackCurr) {
      case '\$': return 'US';
      case '\u20AC': return 'EU';
      case '\u00A3': return 'GB';
      case '\u00A5': return 'JP';
      case 'AED': return 'AE';
      case 'A\$': return 'AU';
      case 'C\$': return 'CA';
      default: return 'IN';
    }
  }

  static Future<Map<String, dynamic>> getBusinessInfo() async {
    final db = await getDatabase();
    final rows = await db.query('business_info', where: 'id=?', whereArgs: [1]);
    if (rows.isEmpty) {
      _cachedBizInfo = {
        'name': '', 'phone': '', 'phone2': '', 'email': '', 'address': '', 'upiId': '', 'upiName': '',
        'taxProfile': 'No Tax', 'taxType': 'none', 'taxRate': 0.0, 'taxMode': 'exclusive', 'taxRegNo': '', 'fyStartMonth': 4, 'logoPath': '',
        'countryCode': 'IN', 'currencySymbol': '\u20B9', 'bankName': '', 'bankAccountName': '', 'bankAccountNo': '', 'bankCode': '', 'bankExtra': '', 'paymentLink': '',
      };
    } else {
      final row = Map<String, dynamic>.from(rows.first);
      final rawCurr = (row['currencySymbol'] as String? ?? '').trim();
      if (rawCurr.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final migratedCurr = (prefs.getString('currencySymbol') ?? '\u20B9').trim();
        final effectiveCurr = migratedCurr.isEmpty ? '\u20B9' : migratedCurr;
        final inferredCountry = _inferCountryFromLegacyBiz(row, effectiveCurr);
        row['currencySymbol'] = effectiveCurr;
        row['countryCode'] = inferredCountry;
        await db.update(
          'business_info',
          {'currencySymbol': effectiveCurr, 'countryCode': inferredCountry},
          where: 'id=?',
          whereArgs: [1],
        );
      }
      _cachedBizInfo = row;
    }
    final effCurr = (_cachedBizInfo!['currencySymbol'] as String? ?? '\u20B9').trim();
    final effCountry = (_cachedBizInfo!['countryCode'] as String? ?? 'IN').trim();
    await appSettingsNotifier.syncBusinessContext(
      currencySymbol: effCurr.isEmpty ? '\u20B9' : effCurr,
      countryCode: effCountry.isEmpty ? 'IN' : effCountry,
    );
    return _cachedBizInfo!;
  }

  static Future<void> saveBusinessInfo(
      String name, String phone, String phone2, String email, String address, String upiId, String upiName, {
        String taxProfile = 'No Tax', String taxType = 'none', double taxRate = 0.0, String taxMode = 'exclusive', String taxRegNo = '', int fyStartMonth = 4, String? logoPath,
        String countryCode = 'IN', String currencySymbol = '\u20B9', String bankName = '', String bankAccountName = '', String bankAccountNo = '', String bankCode = '', String bankExtra = '', String paymentLink = '',
      }) async {
    final db = await getDatabase();
    final current = await getBusinessInfo();
    final effectiveLogoPath = logoPath ?? (current['logoPath'] as String? ?? '');
    final effectiveCurr = currencySymbol.trim().isEmpty ? '\u20B9' : currencySymbol.trim();
    final effectiveCountry = kRegions.containsKey(countryCode) ? countryCode : 'IN';

    final updatedData = {
      'name': name, 'phone': phone, 'phone2': phone2, 'email': email, 'address': address, 'upiId': upiId, 'upiName': upiName,
      'taxProfile': taxProfile, 'taxType': taxType, 'taxRate': taxRate, 'taxMode': taxMode, 'taxRegNo': taxRegNo, 'fyStartMonth': fyStartMonth,
      'logoPath': effectiveLogoPath,
      'countryCode': effectiveCountry, 'currencySymbol': effectiveCurr,
      'bankName': bankName, 'bankAccountName': bankAccountName, 'bankAccountNo': bankAccountNo, 'bankCode': bankCode, 'bankExtra': bankExtra, 'paymentLink': paymentLink,
    };

    await db.update('business_info', updatedData, where: 'id=?', whereArgs: [1]);
    _cachedBizInfo = updatedData;
    await appSettingsNotifier.syncBusinessContext(currencySymbol: effectiveCurr, countryCode: effectiveCountry);

    // Update display name cache for the Account Switcher UI
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String currentDb = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    await prefs.setString('display_name_$currentDb', name);
  }

  // ------------------------------------------
  // FOOLPROOF MEDIA, LOGO & ATTACHMENT ENGINE
  // ------------------------------------------
  static String _dbMediaKey(String dbFileName) {
    final stem = dbFileName.replaceAll(RegExp(r'\.db$', caseSensitive: false), '');
    return stem.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
  }

  static Future<Directory> getBusinessMediaDir([String? dbFileName]) async {
    final prefs = await SharedPreferences.getInstance();
    final activeDb = dbFileName ?? prefs.getString('active_db_file') ?? _activeDbFile;
    final docs = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${docs.path}/media/${_dbMediaKey(activeDb)}');
    if (!await mediaDir.exists()) await mediaDir.create(recursive: true);
    return mediaDir;
  }

  static Future<File?> resolveAttachmentFile(String storedRelPath, [String? dbFileName]) async {
    final rel = storedRelPath.trim();
    if (rel.isEmpty) return null;
    final cleanRel = rel.replaceAll('\\', '/').split('/').last;
    if (cleanRel.isEmpty) return null;
    final mediaDir = await getBusinessMediaDir(dbFileName);
    return File('${mediaDir.path}/$cleanRel');
  }

  static String _generateSecureUuid() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static String _safeExtFromName(String fileName, {String fallback = '.bin'}) {
    final idx = fileName.lastIndexOf('.');
    if (idx < 0 || idx == fileName.length - 1) return fallback;
    final ext = fileName.substring(idx).toLowerCase().replaceAll(RegExp(r'[^a-z0-9.]'), '');
    return (ext.length >= 2 && ext.length <= 8) ? ext : fallback;
  }

  static String _guessMimeType(String fileName) {
    final ext = _safeExtFromName(fileName, fallback: '');
    switch (ext) {
      case '.pdf': return 'application/pdf';
      case '.png': return 'image/png';
      case '.jpg':
      case '.jpeg': return 'image/jpeg';
      case '.webp': return 'image/webp';
      default: return 'application/octet-stream';
    }
  }

  static Future<Map<String, dynamic>> saveVerifiedAttachment({
    required String entityType,
    required int entityId,
    required String originalName,
    required Uint8List bytes,
    String? mimeType,
    String notes = '',
  }) async {
    final db = await getDatabase();
    final mediaDir = await getBusinessMediaDir();
    final uuid = _generateSecureUuid();
    final ext = _safeExtFromName(originalName, fallback: '.dat');
    final relPath = '${entityType}_${entityId}_$uuid$ext';
    final targetPath = '${mediaDir.path}/$relPath';
    final tmpPath = '$targetPath.tmp';
    final digest = sha256.convert(bytes).toString();
    final byteSize = bytes.length;

    final tmpFile = File(tmpPath);
    await tmpFile.writeAsBytes(bytes, flush: true);
    final writtenBytes = await tmpFile.readAsBytes();
    if (writtenBytes.length != byteSize || sha256.convert(writtenBytes).toString() != digest) {
      try { if (await tmpFile.exists()) await tmpFile.delete(); } catch (_) {}
      throw Exception('Attachment integrity check failed while writing file.');
    }
    final finalFile = await tmpFile.rename(targetPath);

    final row = {
      'entityType': entityType,
      'entityId': entityId,
      'attachmentUuid': uuid,
      'storedRelPath': relPath,
      'originalName': originalName.trim().isEmpty ? relPath : originalName.trim(),
      'mimeType': mimeType ?? _guessMimeType(originalName),
      'byteSize': byteSize,
      'sha256': digest,
      'notes': notes.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    final id = await db.insert('attachments', row);
    return {...row, 'id': id, 'status': 'verified', 'valid': true, 'filePath': finalFile.path};
  }

  static Future<Map<String, dynamic>> verifyAttachmentRow(Map<String, dynamic> row, {bool checkHash = true}) async {
    final entityType = row['entityType'] as String? ?? '';
    final entityId = row['entityId'] as int? ?? 0;
    final relPath = row['storedRelPath'] as String? ?? '';
    final expectedSize = (row['byteSize'] as num?)?.toInt() ?? 0;
    final expectedHash = row['sha256'] as String? ?? '';

    final expectedPrefix = '${entityType}_${entityId}_';
    if (!relPath.startsWith(expectedPrefix)) {
      return {...row, 'valid': false, 'status': 'link_mismatch', 'filePath': ''};
    }
    final file = await resolveAttachmentFile(relPath);
    if (file == null || !await file.exists()) {
      return {...row, 'valid': false, 'status': 'missing', 'filePath': ''};
    }
    final actualSize = await file.length();
    if (expectedSize > 0 && actualSize != expectedSize) {
      return {...row, 'valid': false, 'status': 'size_mismatch', 'filePath': file.path};
    }
    if (checkHash && expectedHash.isNotEmpty) {
      final bytes = await file.readAsBytes();
      final actualHash = sha256.convert(bytes).toString();
      if (actualHash != expectedHash) {
        return {...row, 'valid': false, 'status': 'hash_mismatch', 'filePath': file.path};
      }
    }
    return {...row, 'valid': true, 'status': 'verified', 'filePath': file.path};
  }

  static Future<List<Map<String, dynamic>>> getAttachmentsForEntity(String entityType, int entityId) async {
    final db = await getDatabase();
    final rows = await db.query(
      'attachments',
      where: 'entityType = ? AND entityId = ?',
      whereArgs: [entityType, entityId],
      orderBy: 'id DESC',
    );
    final verified = <Map<String, dynamic>>[];
    for (final r in rows) {
      verified.add(await verifyAttachmentRow(r, checkHash: true));
    }
    return verified;
  }

  static Future<Map<int, int>> getAttachmentCountsByEntity(String entityType) async {
    final db = await getDatabase();
    final rows = await db.rawQuery(
      'SELECT entityId, COUNT(*) as c FROM attachments WHERE entityType = ? GROUP BY entityId',
      [entityType],
    );
    final map = <int, int>{};
    for (final r in rows) {
      final id = r['entityId'] as int?;
      final c = (r['c'] as num?)?.toInt() ?? 0;
      if (id != null && c > 0) map[id] = c;
    }
    return map;
  }

  static Future<void> deleteAttachment(int attachmentId) async {
    final db = await getDatabase();
    final rows = await db.query('attachments', where: 'id = ?', whereArgs: [attachmentId], limit: 1);
    if (rows.isEmpty) return;
    final relPath = rows.first['storedRelPath'] as String? ?? '';
    await db.delete('attachments', where: 'id = ?', whereArgs: [attachmentId]);
    final file = await resolveAttachmentFile(relPath);
    if (file != null && await file.exists()) {
      try { await file.delete(); } catch (_) {}
    }
  }

  static Future<void> saveBusinessLogo(Uint8List rawBytes, String originalName) async {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw Exception('Invalid or unsupported image format.');
    }
    img.Image resized = decoded;
    if (decoded.width > 512 || decoded.height > 512) {
      resized = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: 512)
          : img.copyResize(decoded, height: 512);
    }
    final pngBytes = Uint8List.fromList(img.encodePng(resized));

    final db = await getDatabase();
    final oldLogos = await db.query('attachments', where: 'entityType = ? AND entityId = ?', whereArgs: ['business_logo', 1]);
    for (final old in oldLogos) {
      await deleteAttachment(old['id'] as int);
    }

    final saved = await saveVerifiedAttachment(
      entityType: 'business_logo',
      entityId: 1,
      originalName: 'business_logo.png',
      bytes: pngBytes,
      mimeType: 'image/png',
      notes: 'Business Profile Logo',
    );
    await db.update('business_info', {'logoPath': saved['storedRelPath']}, where: 'id = ?', whereArgs: [1]);
    _cachedBizInfo = null;
  }

  static Future<void> removeBusinessLogo() async {
    final db = await getDatabase();
    final oldLogos = await db.query('attachments', where: 'entityType = ? AND entityId = ?', whereArgs: ['business_logo', 1]);
    for (final old in oldLogos) {
      await deleteAttachment(old['id'] as int);
    }
    await db.update('business_info', {'logoPath': ''}, where: 'id = ?', whereArgs: [1]);
    _cachedBizInfo = null;
  }

  static Future<Uint8List?> getVerifiedBusinessLogoBytes() async {
    try {
      final db = await getDatabase();
      final rows = await db.query('attachments', where: 'entityType = ? AND entityId = ?', whereArgs: ['business_logo', 1], orderBy: 'id DESC', limit: 1);
      if (rows.isNotEmpty) {
        final verified = await verifyAttachmentRow(rows.first, checkHash: true);
        if (verified['valid'] == true) {
          return await File(verified['filePath'] as String).readAsBytes();
        }
      }
      final biz = await getBusinessInfo();
      final fallbackRel = biz['logoPath'] as String? ?? '';
      if (fallbackRel.isNotEmpty) {
        final f = await resolveAttachmentFile(fallbackRel);
        if (f != null && await f.exists()) return await f.readAsBytes();
      }
    } catch (e) {
      debugPrint('Logo load warning: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>> diagnoseAndRepairAttachments() async {
    final db = await getDatabase();
    final mediaDir = await getBusinessMediaDir();
    final rows = await db.query('attachments');

    int verifiedCount = 0;
    int corruptedCount = 0;
    int missingCount = 0;
    int recoveredOrphans = 0;
    final referencedFiles = <String>{};

    for (final r in rows) {
      final res = await verifyAttachmentRow(r, checkHash: true);
      final rel = r['storedRelPath'] as String? ?? '';
      if (rel.isNotEmpty) referencedFiles.add(rel);
      if (res['valid'] == true) {
        verifiedCount++;
      } else if (res['status'] == 'missing') {
        missingCount++;
      } else {
        corruptedCount++;
      }
    }

    // Scan disk for orphaned self-identifying files (<entityType>_<entityId>_<uuid>.<ext>)
    if (await mediaDir.exists()) {
      final pattern = RegExp(r'^(purchase_order|order|expense|business_logo|party|business_account|vendor_payment_log|payment_log)_(\d+)_([0-9a-fA-F\-]+)(\.[a-z0-9]+)?$');
      await for (final entity in mediaDir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        if (name.endsWith('.tmp') || referencedFiles.contains(name)) continue;
        final m = pattern.firstMatch(name);
        if (m == null) continue;
        final eType = m.group(1)!;
        final eId = int.tryParse(m.group(2)!) ?? 0;
        final uuid = m.group(3)!;
        if (eId <= 0) continue;

        bool parentExists = false;
        if (eType == 'purchase_order') {
          parentExists = (await db.query('purchase_orders', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'order') {
          parentExists = (await db.query('orders', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'expense') {
          parentExists = (await db.query('expenses', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'party') {
          parentExists = (await db.query('customers', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'payment_log') {
          parentExists = (await db.query('payment_logs', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'vendor_payment_log') {
          await _ensureVendorPaymentLogsTableExists(db);
          parentExists = (await db.query('vendor_payment_logs', columns: ['id'], where: 'id = ?', whereArgs: [eId])).isNotEmpty;
        } else if (eType == 'business_logo' || eType == 'business_account') {
          parentExists = eId == 1;
        }
        if (parentExists) {
          final bytes = await entity.readAsBytes();
          await db.insert('attachments', {
            'entityType': eType,
            'entityId': eId,
            'attachmentUuid': uuid,
            'storedRelPath': name,
            'originalName': name,
            'mimeType': _guessMimeType(name),
            'byteSize': bytes.length,
            'sha256': sha256.convert(bytes).toString(),
            'notes': 'Recovered automatically from media vault',
            'createdAt': DateTime.now().toIso8601String(),
          });
          recoveredOrphans++;
        }
      }
    }

    return {
      'total': rows.length,
      'verified': verifiedCount,
      'corrupted': corruptedCount,
      'missing': missingCount,
      'recovered': recoveredOrphans,
    };
  }

  // ------------------------------------------
  // Tax Configuration & Calculation
  // ------------------------------------------
  static Map<String, dynamic> buildTaxSettings(String typeRaw, String modeRaw, double rateRaw, String regNo, {String countryCode = 'IN'}) {
    final type = {'none','gst','vat','sales','consumption'}.contains(typeRaw.trim().toLowerCase()) ? typeRaw.trim().toLowerCase() : 'none';
    final mode = modeRaw.trim().toLowerCase() == 'inclusive' ? 'inclusive' : 'exclusive';
    final rate = rateRaw.clamp(0.0, 100.0);
    final enabled = type != 'none' && rate > 0;
    return {
      'type': type,
      'mode': mode,
      'rate': rate,
      'enabled': enabled,
      'regNo': regNo.trim(),
      'label': _taxLabel(type),
      'regLabel': _taxRegLabel(type, countryCode: countryCode),
    };
  }


  static String _taxLabel(String type) {
    switch (type) {
      case 'gst': return 'GST';
      case 'vat': return 'VAT';
      case 'sales': return 'Sales Tax';
      case 'consumption': return 'Consumption Tax';
      default: return 'Tax';
    }
  }

  static String _taxRegLabel(String type, {String countryCode = 'IN'}) {
    switch (type) {
      case 'gst':
        if (countryCode == 'AU') return 'ABN';
        if (countryCode == 'CA') return 'GST/HST No.';
        return 'GSTIN';
      case 'vat':
        return countryCode == 'AE' ? 'TRN' : 'VAT No.';
      case 'sales': return countryCode == 'US' ? 'Sales Tax ID / EIN' : 'Sales Tax ID';
      case 'consumption': return countryCode == 'JP' ? 'Invoice Reg. No.' : 'Tax Reg. No.';
      default: return 'Tax Reg. No.';
    }
  }

  static Map<String, double> _taxBreakdown(double subtotal, Map<String, dynamic> tax) {
    // Inclusive tax: subtotal already includes tax.
    // Exclusive tax: tax is added on top of subtotal.
    final enabled = tax['enabled'] == true;
    final mode = (tax['mode'] as String?) ?? 'exclusive';
    final rate = (tax['rate'] as num?)?.toDouble() ?? 0.0;
    if (!enabled || rate <= 0) {
      return {'taxableBase': subtotal, 'taxAmount': 0.0, 'grandTotal': subtotal};
    }
    if (mode == 'inclusive') {
      final taxableBase = subtotal / (1 + (rate / 100.0));
      final taxAmount = subtotal - taxableBase;
      return {'taxableBase': taxableBase, 'taxAmount': taxAmount, 'grandTotal': subtotal};
    }
    final taxAmount = subtotal * (rate / 100.0);
    return {'taxableBase': subtotal, 'taxAmount': taxAmount, 'grandTotal': subtotal + taxAmount};
  }

  static DateTime? _safeParseDate(dynamic s) {
    if (s == null) return null;
    final v = s.toString();
    if (v.isEmpty) return null;
    try { return DateTime.parse(v); } catch (_) { return null; }
  }

  static String _getCurrencyCode(String symbol, {String countryCode = 'IN'}) {
    switch (symbol.trim()) {
      case '\u20B9': return 'INR';
      case '\$':
        if (countryCode == 'AU') return 'AUD';
        if (countryCode == 'CA') return 'CAD';
        return 'USD';
      case 'A\$': return 'AUD';
      case 'C\$': return 'CAD';
      case '\u20AC': return 'EUR';
      case '\u00A3': return 'GBP';
      case '\u00A5': return countryCode == 'CN' ? 'CNY' : 'JPY';
      case '\u0E3F': return 'THB';
      case 'AED': return 'AED';
      case 'CHF': return 'CHF';
      case 'SGD': return 'SGD';
      case 'MYR': return 'MYR';
      case 'SAR': return 'SAR';
      case 'ZAR': return 'ZAR';
      default:
        return (regionMeta(countryCode)['currencyCode'] as String?) ?? 'INR';
    }
  }

  // ------------------------------------------
  // PROFORMA & INVOICE NUMBER SETTING AS PER FY
  // ------------------------------------------

  static String getFiscalYear(DateTime date, int fyStartMonth) {
    if (date.month >= fyStartMonth) {
      return date.year.toString();
    } else {
      return (date.year - 1).toString();
    }
  }

  static Future<String> generateNextSequence(Transaction txn, String docType, String fyPrefix) async {
    final seqKey = '$docType-$fyPrefix';
    final rows = await txn.query('sequences', where: 'seqKey=?', whereArgs: [seqKey]);
    int nextVal = 1;

    if (rows.isEmpty) {
      await txn.insert('sequences', {'seqKey': seqKey, 'seqValue': 1});
    } else {
      nextVal = (rows.first['seqValue'] as int) + 1;
      await txn.update('sequences', {'seqValue': nextVal}, where: 'seqKey=?', whereArgs: [seqKey]);
    }

    return '$docType-$fyPrefix-$nextVal';
  }

  static Future<String> peekNextSequence(String docType, DateTime date) async {
    final db = await getDatabase();
    final bizRows = await db.query('business_info', where: 'id=1');
    final fyStartMonth = bizRows.isNotEmpty ? (bizRows.first['fyStartMonth'] as int? ?? 4) : 4;
    final fyPrefix = getFiscalYear(date, fyStartMonth);
    final seqKey = '$docType-$fyPrefix';

    final rows = await db.query('sequences', where: 'seqKey=?', whereArgs: [seqKey]);
    int nextVal = rows.isEmpty ? 1 : (rows.first['seqValue'] as int) + 1;

    return '$docType-$fyPrefix-$nextVal';
  }

  // ------------------------------------------
  // PDF Generation Optimization
  // ------------------------------------------

  static Future<Map<String, dynamic>> _preparePdfTheme(
    Map<String, dynamic> biz,
    Map<String, dynamic> tax,
    double fs,
    bool is57mm, {
    bool showTaxReg = false,
  }) async {
    final fonts = await _loadPdfFonts();
    final logoBytes = (!is57mm || appSettingsNotifier.showLogoOnThermal)
        ? await getVerifiedBusinessLogoBytes()
        : null;
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final meta = regionMeta(countryCode);
    final supportsUpi = meta['supportsUpi'] == true;
    final upiId = (biz['upiId'] as String? ?? '').trim();
    final upiName = (biz['upiName'] as String? ?? '').trim();
    final paymentLink = (biz['paymentLink'] as String? ?? '').trim();
    final bankName = (biz['bankName'] as String? ?? '').trim();
    final bankAccountName = (biz['bankAccountName'] as String? ?? '').trim();
    final bankAccountNo = (biz['bankAccountNo'] as String? ?? '').trim();
    final bankCode = (biz['bankCode'] as String? ?? '').trim();
    final bankExtra = (biz['bankExtra'] as String? ?? '').trim();
    final bankCodeLabel = (meta['bankCodeLabel'] as String?) ?? 'Bank Code';

    pw.TextStyle ts({num d = 0, bool bold = false, bool italic = false, PdfColor color = PdfColors.black}) =>
        pw.TextStyle(fontSize: fs + d.toDouble(), font: bold ? fonts['bold'] : italic ? fonts['italic'] : fonts['regular'], color: color);

    final bizName = (biz['name'] as String? ?? '').trim();
    final bizPhone1 = (biz['phone'] as String? ?? '').trim();
    final bizPhone2 = (biz['phone2'] as String? ?? '').trim();
    final bizEmail = (biz['email'] as String? ?? '').trim();
    final bizAddress = (biz['address'] as String? ?? '').trim();
    final phoneStr = bizPhone1.isNotEmpty
        ? 'Ph: $bizPhone1${bizPhone2.isNotEmpty ? ' | $bizPhone2' : ''}'
        : (bizPhone2.isNotEmpty ? 'Ph: $bizPhone2' : '');
    final secondaryColor = is57mm ? PdfColors.black : PdfColors.grey700;
    final metaDelta = is57mm ? -0.5 : -1.5;
    final bizTaxType = (biz['taxType'] as String? ?? 'none').trim().toLowerCase();
    final taxRegNo = (tax['regNo'] as String? ?? '').trim();
    final shouldShowTaxReg = taxRegNo.isNotEmpty && (tax['enabled'] == true || tax['type'] != 'none' || bizTaxType != 'none' || showTaxReg);

    final bizTextWidgets = <pw.Widget>[
      if (bizName.isNotEmpty) pw.Text(bizName, style: ts(d: is57mm ? 2.5 : 3.0, bold: true)),
      if (!is57mm && phoneStr.isNotEmpty && bizEmail.isNotEmpty && (phoneStr.length + bizEmail.length <= 52))
        pw.Text('$phoneStr  •  $bizEmail', style: ts(d: metaDelta, color: secondaryColor))
      else ...[
        if (phoneStr.isNotEmpty) pw.Text(phoneStr, style: ts(d: metaDelta, color: secondaryColor)),
        if (bizEmail.isNotEmpty) pw.Text(bizEmail, style: ts(d: metaDelta, color: secondaryColor)),
      ],
      if (bizAddress.isNotEmpty) pw.Text(bizAddress, style: ts(d: metaDelta, color: secondaryColor)),
      if (shouldShowTaxReg) pw.Text('${tax['regLabel']}: $taxRegNo', style: ts(d: metaDelta, bold: true)),
    ];

    final currCode = _getCurrencyCode((biz['currencySymbol'] as String? ?? appSettingsNotifier.currencySymbol), countryCode: countryCode);
    final upiString = 'upi://pay?pa=$upiId&pn=${Uri.encodeComponent(upiName)}&cu=$currCode';
    final qrData = (supportsUpi && upiId.isNotEmpty) ? upiString : paymentLink;
    final hasBank = bankName.isNotEmpty || bankAccountName.isNotEmpty || bankAccountNo.isNotEmpty || bankCode.isNotEmpty || bankExtra.isNotEmpty;
    final hasQr = qrData.isNotEmpty;

    pw.Widget voidBanner57mm() => pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 4),
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black, width: 1)),
      child: pw.Center(child: pw.Text('*** CANCELLED ***', style: ts(d: 1.0, bold: true))),
    );

    List<pw.Widget> buildDocumentHeader({
      required String docTitle,
      required List<String> metaLines,
      required String partyLabel,
      required String partyName,
      String partyTaxLabel = '',
      String partyTaxRegNo = '',
      String partyPhone = '',
      String partyEmail = '',
      String partyAddress = '',
      bool isCancelled = false,
    }) {
      if (is57mm) {
        return [
          if (isCancelled) voidBanner57mm(),
          if (logoBytes != null)
            pw.Center(child: pw.Container(width: 30, height: 30, margin: const pw.EdgeInsets.only(bottom: 3), child: pw.Image(pw.MemoryImage(logoBytes), fit: pw.BoxFit.contain))),
          ...bizTextWidgets,
          pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
          pw.Text(docTitle, style: ts(d: 2.0, bold: true)),
          ...metaLines.asMap().entries.map((e) => pw.Text(e.value, style: ts(d: e.key == 0 ? 0 : -0.5, bold: e.key == 0))),
          pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
          pw.Text('$partyLabel: $partyName', style: ts(bold: true)),
          if (partyTaxRegNo.isNotEmpty) pw.Text('$partyTaxLabel: $partyTaxRegNo', style: ts(d: -0.5)),
          if (partyPhone.isNotEmpty) pw.Text('Ph: $partyPhone', style: ts(d: -0.5)),
          if (partyEmail.isNotEmpty) pw.Text(partyEmail, style: ts(d: -0.5)),
          if (partyAddress.isNotEmpty) pw.Text(partyAddress, style: ts(d: -0.5)),
          pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
        ];
      }

      final pwLogo = logoBytes != null ? pw.MemoryImage(logoBytes) : null;
      final leftHeader = pwLogo != null
          ? pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 44,
                  height: 44,
                  margin: const pw.EdgeInsets.only(right: 10),
                  child: pw.Image(pwLogo, fit: pw.BoxFit.contain),
                ),
                pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: bizTextWidgets)),
              ],
            )
          : pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: bizTextWidgets);

      final rightHeader = pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(docTitle, style: ts(d: 4.0, bold: true)),
          pw.SizedBox(height: 2),
          ...metaLines.asMap().entries.map((e) => pw.Text(
            e.value,
            textAlign: pw.TextAlign.right,
            style: ts(d: e.key == 0 ? -0.5 : -1.5, bold: e.key == 0, color: e.key == 0 ? PdfColors.black : PdfColors.grey700),
          )),
        ],
      );

      return [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(flex: 3, child: leftHeader),
            pw.SizedBox(width: 12),
            pw.Expanded(flex: 2, child: rightHeader),
          ],
        ),
        pw.Divider(height: 8, thickness: 0.6, color: PdfColors.grey400),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            border: pw.Border.all(color: PdfColors.grey300, width: 0.4),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('$partyLabel: $partyName', style: ts(d: -0.5, bold: true)),
                    if (partyTaxRegNo.isNotEmpty) pw.Text('$partyTaxLabel: $partyTaxRegNo', style: ts(d: -1.5, bold: true)),
                    if (partyAddress.isNotEmpty) pw.Text(partyAddress, style: ts(d: -1.5, color: PdfColors.grey700)),
                  ],
                ),
              ),
              if (partyPhone.isNotEmpty || partyEmail.isNotEmpty) ...[
                pw.SizedBox(width: 10),
                pw.Expanded(
                  flex: 2,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      if (partyPhone.isNotEmpty) pw.Text('Ph: $partyPhone', textAlign: pw.TextAlign.right, style: ts(d: -1.5)),
                      if (partyEmail.isNotEmpty) pw.Text(partyEmail, textAlign: pw.TextAlign.right, style: ts(d: -1.5, color: PdfColors.grey700)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        pw.SizedBox(height: 6),
      ];
    }

    pw.Widget buildPaymentFooter({bool compact = false}) {
      if (!hasBank && !hasQr) return pw.SizedBox();
      final bankStyle = ts(d: is57mm ? -0.5 : -2.0);
      final bankLines = <pw.Widget>[
        pw.Text('BANK / PAYMENT DETAILS', style: ts(d: is57mm ? 0 : -1.5, bold: true)),
        pw.SizedBox(height: 2),
        if (bankName.isNotEmpty) pw.Text('Bank: $bankName', style: bankStyle),
        if (bankAccountName.isNotEmpty) pw.Text('A/C Name: $bankAccountName', style: bankStyle),
        if (bankAccountNo.isNotEmpty) pw.Text('A/C No: $bankAccountNo', style: bankStyle),
        if (bankCode.isNotEmpty) pw.Text('$bankCodeLabel: $bankCode', style: bankStyle),
        if (bankExtra.isNotEmpty) pw.Text(bankExtra, style: bankStyle),
      ];
      final qrSize = is57mm ? 54.0 : (compact ? 56.0 : 62.0);
      final qrWidget = !hasQr
          ? null
          : pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: qrData, width: qrSize, height: qrSize),
                pw.SizedBox(height: 2),
                if (supportsUpi && upiId.isNotEmpty) ...[
                  if (upiName.isNotEmpty) pw.Text(upiName, style: ts(d: -2.0, bold: true)),
                  pw.Text('UPI: $upiId', style: ts(d: -2.2)),
                ] else
                  pw.Text('Scan to Pay', style: ts(d: -2.0)),
              ],
            );

      if (is57mm) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
            if (hasBank) ...bankLines,
            if (qrWidget != null) ...[pw.SizedBox(height: 4), pw.Center(child: qrWidget)],
          ],
        );
      }

      return pw.Container(
        margin: compact ? pw.EdgeInsets.zero : const pw.EdgeInsets.only(top: 8),
        padding: const pw.EdgeInsets.all(6),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            if (hasBank)
              pw.Expanded(child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: bankLines))
            else
              pw.Spacer(),
            if (qrWidget != null) pw.Padding(padding: const pw.EdgeInsets.only(left: 8), child: qrWidget),
          ],
        ),
      );
    }

    pw.Widget build57mmItemBlock({
      required String title,
      required List<String> headers,
      required List<String> values,
      required Map<int, pw.Alignment> alignments,
      Map<int, pw.TableColumnWidth>? columnWidths,
    }) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: ts(bold: true)),
          pw.SizedBox(height: 1.5),
          pw.TableHelper.fromTextArray(
            context: null,
            border: pw.TableBorder.all(width: 0.4, color: PdfColors.black),
            cellPadding: const pw.EdgeInsets.symmetric(vertical: 1.2, horizontal: 2),
            headerStyle: ts(d: -0.5, bold: true),
            cellStyle: ts(d: -0.5),
            columnWidths: columnWidths,
            headers: headers,
            data: [values],
            cellAlignments: alignments,
          ),
          pw.SizedBox(height: 3),
        ],
      );
    }

    pw.PageTheme buildPageTheme(bool isCancelled) => pw.PageTheme(
      pageFormat: is57mm
          ? PdfPageFormat.roll57.copyWith(marginLeft: 3 * PdfPageFormat.mm, marginRight: 3 * PdfPageFormat.mm, marginTop: 3 * PdfPageFormat.mm, marginBottom: 3 * PdfPageFormat.mm)
          : PdfPageFormat.a4.copyWith(marginLeft: 24, marginRight: 24, marginTop: 24, marginBottom: 24),
      theme: pw.ThemeData.withFont(base: fonts['regular']!, bold: fonts['bold']!, italic: fonts['italic']!),
      buildBackground: (!is57mm && isCancelled)
          ? (_) => pw.FullPage(ignoreMargins: true, child: pw.Center(child: pw.Transform.rotate(angle: 0.5, child: pw.Text('CANCELLED', style: ts(d: 60, bold: true, color: PdfColors.grey300)))))
          : null,
    );

    return {
      'fonts': fonts,
      'tax': tax,
      'ts': ts,
      'countryCode': countryCode,
      'upiString': upiString,
      'hasBankOrQr': hasBank || hasQr,
      'pageTheme': buildPageTheme,
      'addDocPages': (pw.Document doc, bool isCancelled, List<pw.Widget> children) {
        final pt = buildPageTheme(isCancelled);
        if (is57mm) {
          doc.addPage(pw.Page(
            pageTheme: pt,
            build: (_) => pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: children,
            ),
          ));
        } else {
          doc.addPage(pw.MultiPage(
            pageTheme: pt,
            build: (_) => children,
          ));
        }
      },
      'buildDocumentHeader': buildDocumentHeader,
      'build57mmItemBlock': build57mmItemBlock,
      'sigLine': (String label) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: is57mm ? 75 : 110, height: 0.8, color: PdfColors.black),
          pw.SizedBox(height: 3),
          pw.Text(label, style: ts(d: is57mm ? -0.5 : -1.5)),
        ],
      ),
      'paymentFooter': buildPaymentFooter,
      'finRow': (String l, String v, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Expanded(child: pw.Text(l, style: ts(d: is57mm ? 0 : -0.5, bold: bold))),
            pw.SizedBox(width: 4),
            pw.Text(v, style: ts(d: is57mm ? 0 : -0.5, bold: bold)),
          ],
        ),
      ),
      'balanceBoxA4': (String label, String value) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 4),
        padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        decoration: const pw.BoxDecoration(
          color: PdfColors.grey100,
          border: pw.Border(
            top: pw.BorderSide(color: PdfColors.black, width: 1),
            bottom: pw.BorderSide(color: PdfColors.black, width: 1),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(label, style: ts(bold: true, d: 0.5)), pw.Text(value, style: ts(bold: true, d: 0.5))],
        ),
      ),
    };
  }

  static Future<Uint8List> generatePdfProformaForOrder(int orderId, {String pageSize = 'A4'}) async {
    final db = await getDatabase();
    final order = (await db.query('orders', where: 'id=?', whereArgs: [orderId])).first;
    final rentals = await getRentalsByOrder(orderId);
    final biz = await getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final custId = order['customerId'] as int?;
    var custRows = custId != null
        ? await db.query('customers', where: 'id=?', whereArgs: [custId], limit: 1)
        : <Map<String, dynamic>>[];
    if (custRows.isEmpty) {
      custRows = await db.query('customers', where: 'name=?', whereArgs: [order['customerName']], limit: 1);
    }
    final custTaxRegNo = custRows.firstOrNull?['taxRegNo'] as String? ?? '';
    final custEmail = custRows.firstOrNull?['email'] as String? ?? '';
    final custDisplayName = (custRows.firstOrNull?['name'] as String? ?? '').trim().isNotEmpty
        ? (custRows.firstOrNull!['name'] as String)
        : (order['customerName'] as String? ?? '');

    final is57mm = pageSize == '57mm';
    final isCancelled = rentals.any((r) => (r['isCancelled'] as int? ?? 0) == 1);
    final orderTaxType = order['taxType'] as String? ?? 'none';
    final orderTaxMode = order['taxMode'] as String? ?? 'exclusive';
    final orderTaxRate = (order['taxRate'] as num?)?.toDouble() ?? 0.0;
    final bizTaxRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final orderTaxRegNoRaw = (order['taxRegNo'] as String? ?? '').trim();
    final effectiveBizRegNo = orderTaxRegNoRaw.isNotEmpty ? orderTaxRegNoRaw : bizTaxRegNo;
    final hasAnyLineTax = rentals.any((r) {
      final tType = (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] as String : orderTaxType;
      final tRate = r['taxRate'] != null ? (r['taxRate'] as num).toDouble() : orderTaxRate;
      return tType != 'none' && tRate > 0;
    });
    final effectiveType = orderTaxType != 'none'
        ? orderTaxType
        : (hasAnyLineTax ? (rentals.map((r) => r['taxType'] as String? ?? '').firstWhere((t) => t.isNotEmpty && t != 'none', orElse: () => (biz['taxType'] as String? ?? 'gst'))) : (biz['taxType'] as String? ?? 'none'));
    final tax = buildTaxSettings(effectiveType, orderTaxMode, orderTaxRate, effectiveBizRegNo, countryCode: countryCode);

    final theme = await _preparePdfTheme(biz, tax, is57mm ? 7.5 : 10.0, is57mm, showTaxReg: hasAnyLineTax);
    final pw.TextStyle Function({num d, bool bold, bool italic, PdfColor color}) ts = theme['ts'];
    final buildHeader = theme['buildDocumentHeader'] as List<pw.Widget> Function({
      required String docTitle,
      required List<String> metaLines,
      required String partyLabel,
      required String partyName,
      String partyTaxLabel,
      String partyTaxRegNo,
      String partyPhone,
      String partyEmail,
      String partyAddress,
      bool isCancelled,
    });
    final proformaNo = order['proformaNumber']?.toString().isNotEmpty == true ? order['proformaNumber'] as String : 'ORD-$orderId';
    final partyPhone = rentals.isNotEmpty && ((rentals.first['phone'] as String?) ?? '').isNotEmpty
        ? '${rentals.first['phone']}${rentals.first['phone2']?.toString().isNotEmpty == true ? ' | ${rentals.first['phone2']}' : ''}'
        : '';
    final partyAddress = rentals.isNotEmpty ? ((rentals.first['address'] as String?) ?? '') : '';
    final totalAdvance = rentals.fold(0.0, (s, r) => s + ((r['advanceDeposit'] as num?)?.toDouble() ?? 0.0));

    final isSale = (order['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
    final List<List<String>> tableRows = [];
    for (final r in rentals) {
      final unitSuffix = isSale ? '' : (((r['billingUnit'] as String?) ?? 'day') == 'month' ? '/mo' : '/d');
      final tRate = r['taxRate'] != null ? (r['taxRate'] as num).toDouble() : orderTaxRate;
      final tRateStr = '${tRate == tRate.roundToDouble() ? tRate.toStringAsFixed(0) : tRate.toStringAsFixed(1)}%';
      final tCode = (r['taxCode'] as String? ?? '').trim();
      final nameWithCode = tCode.isNotEmpty ? '${r['itemName']} ($tCode)' : (r['itemName'] ?? '').toString();
      final qtyStr = (r['qty'] ?? 0).toString();
      final rateStr = '${formatMoney(((r['rentalRate'] as num?)?.toDouble() ?? 0.0))}$unitSuffix';

      if (is57mm) {
        final itemLabel57 = hasAnyLineTax && tRate > 0 ? '$nameWithCode ($tRateStr tax)' : nameWithCode;
        tableRows.add([itemLabel57, qtyStr, rateStr]);
      } else {
        tableRows.add([nameWithCode, qtyStr, rateStr, if (hasAnyLineTax) tRateStr]);
      }
    }

    final hasBankOrQr = theme['hasBankOrQr'] == true;
    final doc = pw.Document();
    final addDocPages = theme['addDocPages'] as void Function(pw.Document, bool, List<pw.Widget>);
    addDocPages(doc, isCancelled, [
        ...buildHeader(
          docTitle: isSale ? 'SALES ORDER' : 'PROFORMA',
          metaLines: [
            isSale ? 'Sales Order #: $proformaNo' : 'Proforma #: $proformaNo',
            if ((order['customerRefNo'] as String? ?? '').trim().isNotEmpty)
              'Customer PO / Ref: ${(order['customerRefNo'] as String).trim()}',
            'Date: ${formatDateString(order['createdDate'] as String? ?? '')}',
          ],
          partyLabel: 'BILL TO',
          partyName: custDisplayName,
          partyTaxLabel: theme['tax']['regLabel'] as String,
          partyTaxRegNo: (theme['tax']['enabled'] == true || hasAnyLineTax) ? custTaxRegNo : '',
          partyPhone: partyPhone,
          partyEmail: custEmail,
          partyAddress: partyAddress,
          isCancelled: isCancelled,
        ),
        pw.TableHelper.fromTextArray(
          border: pw.TableBorder.all(width: 0.4, color: is57mm ? PdfColors.black : PdfColors.grey400),
          headerDecoration: is57mm ? null : const pw.BoxDecoration(color: PdfColors.grey200),
          cellPadding: pw.EdgeInsets.symmetric(vertical: is57mm ? 2 : 3.5, horizontal: is57mm ? 2 : 5),
          headerStyle: ts(d: -0.5, bold: true),
          cellStyle: ts(d: -0.5),
          columnWidths: is57mm
              ? const {
                  0: pw.FlexColumnWidth(2.6),
                  1: pw.FixedColumnWidth(24),
                  2: pw.FixedColumnWidth(46),
                }
              : {
                  0: const pw.FlexColumnWidth(3.6),
                  1: const pw.FixedColumnWidth(40),
                  2: const pw.FixedColumnWidth(84),
                  if (hasAnyLineTax) 3: const pw.FixedColumnWidth(50),
                },
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.center,
            2: pw.Alignment.centerRight,
            if (!is57mm && hasAnyLineTax) 3: pw.Alignment.centerRight,
          },
          headers: is57mm
              ? [
                  'Item',
                  'Qty',
                  isSale ? 'Price' : 'Rate',
                ]
              : [
                  'Item',
                  'Qty',
                  isSale ? 'Price' : 'Rate',
                  if (hasAnyLineTax) 'Tax %',
                ],
          data: tableRows,
        ),
        pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (is57mm) ...[
              pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
              if (totalAdvance > 0) (theme['finRow'] as pw.Widget Function(String, String, {bool bold}))(isSale ? 'Advance / Paid:' : 'Advance/Security:', formatMoney(totalAdvance), bold: true),
              pw.Text(isSale ? 'Note: Sales Order (pending delivery).' : 'Note: Proforma (estimated rental summary).', style: ts(d: -0.5, italic: true)),
              pw.SizedBox(height: 4),
              pw.Center(child: pw.Text('Thank you!', style: ts(italic: true))),
              if (appSettingsNotifier.showProformaSignatures) ...[
                pw.SizedBox(height: 16),
                pw.Center(child: theme['sigLine']('Customer Signature')),
                pw.SizedBox(height: 16),
                pw.Center(child: theme['sigLine']('Vendor Signature')),
              ],
              (theme['paymentFooter'] as pw.Widget Function({bool compact}))(),
            ] else ...[
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 11,
                    child: hasBankOrQr
                        ? (theme['paymentFooter'] as pw.Widget Function({bool compact}))(compact: true)
                        : pw.SizedBox(),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 10,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        if (totalAdvance > 0) (theme['finRow'] as pw.Widget Function(String, String, {bool bold}))(isSale ? 'Advance / Paid:' : 'Advance/Security:', formatMoney(totalAdvance), bold: true),
                        pw.Text(isSale ? 'Note: Sales Order (pending delivery).' : 'Note: Proforma (estimated rental summary).', style: ts(d: -1.5, italic: true, color: PdfColors.grey700)),
                        pw.SizedBox(height: 4),
                        pw.Text('Thank you!', style: ts(d: -0.5, italic: true)),
                        if (appSettingsNotifier.showProformaSignatures) ...[
                          pw.SizedBox(height: 22),
                          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [theme['sigLine']('Customer Signature'), theme['sigLine']('Vendor Signature')]),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
    ]);
    return doc.save();
  }

  static Future<Uint8List> generatePdfFinalInvoiceForOrder(int orderId, {String pageSize = 'A4'}) async {
    final db = await getDatabase();
    final order = (await db.query('orders', where: 'id=?', whereArgs: [orderId])).first;
    final rentals = await getRentalsByOrder(orderId);
    final biz = await getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final custId = order['customerId'] as int?;
    var custRows = custId != null
        ? await db.query('customers', where: 'id=?', whereArgs: [custId], limit: 1)
        : <Map<String, dynamic>>[];
    if (custRows.isEmpty) {
      custRows = await db.query('customers', where: 'name=?', whereArgs: [order['customerName']], limit: 1);
    }
    final custTaxRegNo = custRows.firstOrNull?['taxRegNo'] as String? ?? '';
    final custEmail = custRows.firstOrNull?['email'] as String? ?? '';
    final custDisplayName = (custRows.firstOrNull?['name'] as String? ?? '').trim().isNotEmpty
        ? (custRows.firstOrNull!['name'] as String)
        : (order['customerName'] as String? ?? '');
    final group = RentalGroup(orderId: orderId, items: rentals.map((r) => {
      ...r,
      'taxType': (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] : (order['taxType'] ?? 'none'),
      'taxRate': r['taxRate'] ?? (order['taxRate'] ?? 0.0),
      'taxMode': (r['taxMode'] as String?)?.isNotEmpty == true ? r['taxMode'] : (order['taxMode'] ?? 'exclusive'),
      'taxRegNo': (order['taxRegNo'] as String? ?? '').trim().isNotEmpty ? order['taxRegNo'] : (biz['taxRegNo'] ?? ''),
    }).toList());
    final logs = (await getPaymentLogsForGroups([group])).values.firstOrNull ?? [];

    final is57mm = pageSize == '57mm';
    final isSale = (order['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
    final isCancelled = rentals.any((r) => (r['isCancelled'] as int? ?? 0) == 1);
    final orderTaxType = order['taxType'] as String? ?? 'none';
    final orderTaxMode = order['taxMode'] as String? ?? 'exclusive';
    final orderTaxRate = (order['taxRate'] as num?)?.toDouble() ?? 0.0;
    final bizTaxRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final orderTaxRegNoRaw = (order['taxRegNo'] as String? ?? '').trim();
    final effectiveBizRegNo = orderTaxRegNoRaw.isNotEmpty ? orderTaxRegNoRaw : bizTaxRegNo;
    final tax = buildTaxSettings(orderTaxType, orderTaxMode, orderTaxRate, effectiveBizRegNo, countryCode: countryCode);

    final fin = group.calculateFinancialBreakdown();
    final slabs = fin['slabs'] as List<Map<String, dynamic>>;
    final hasAnyLineTax = slabs.isNotEmpty || (fin['taxAmount'] as double) > 0;
    final effectiveHeaderTax = hasAnyLineTax && tax['enabled'] != true
        ? buildTaxSettings(
            slabs.isNotEmpty ? slabs.first['type'] as String : (biz['taxType'] as String? ?? 'gst'),
            slabs.isNotEmpty ? slabs.first['mode'] as String : 'exclusive',
            slabs.isNotEmpty ? (slabs.first['rate'] as num).toDouble() : 0.0,
            effectiveBizRegNo,
            countryCode: countryCode,
          )
        : tax;

    final theme = await _preparePdfTheme(biz, effectiveHeaderTax, is57mm ? 7.5 : 10.0, is57mm, showTaxReg: hasAnyLineTax);
    final pw.TextStyle Function({num d, bool bold, bool italic, PdfColor color}) ts = theme['ts'];
    final pw.Widget Function(String, String, {bool bold}) finRow = theme['finRow'];
    final buildHeader = theme['buildDocumentHeader'] as List<pw.Widget> Function({
      required String docTitle,
      required List<String> metaLines,
      required String partyLabel,
      required String partyName,
      String partyTaxLabel,
      String partyTaxRegNo,
      String partyPhone,
      String partyEmail,
      String partyAddress,
      bool isCancelled,
    });
    final build57mmItemBlock = theme['build57mmItemBlock'] as pw.Widget Function({
      required String title,
      required List<String> headers,
      required List<String> values,
      required Map<int, pw.Alignment> alignments,
      Map<int, pw.TableColumnWidth>? columnWidths,
    });

    double lineSubtotal = 0.0, totalPenalty = 0.0;
    DateTime? finalRet;
    final lineData = <List<String>>[];
    final List<pw.Widget> customLineItems57mm = [];

    for (final r in group.items) {
      final unit = ((r['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
      final dur = RentalUtils.calculateBillingDuration(
        r['checkoutDate'] as String?,
        r['returnDate'] as String?,
        r['returned'] as int? ?? 0,
        unit,
      );
      final lineTotal = RentalUtils.calculateLineRent(r);
      lineSubtotal += lineTotal;
      totalPenalty += (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;

      final tCode = (r['taxCode'] as String? ?? '').trim();
      final itemTitle = tCode.isNotEmpty ? '${r['itemName']} ($tCode)' : '${r['itemName']}';
      final outStr = formatDateString(r['checkoutDate'] as String?);
      final retStr = formatDateString(r['returnDate'] as String?);
      final itemCellA4 = isSale
          ? itemTitle
          : (outStr.isNotEmpty || retStr.isNotEmpty
              ? '$itemTitle\n$outStr - ${retStr.isEmpty ? 'Active' : retStr}'
              : itemTitle);
      final itemTitle57mm = isSale ? itemTitle : '$itemTitle | Ret: $retStr';
      final qtyStr = (r['qty'] ?? 0).toString();
      final unitPrice = (r['rentalRate'] as num?)?.toDouble() ?? 0.0;
      final rateStr = isSale
          ? formatMoney(unitPrice)
          : '${formatMoney(unitPrice)}${unit == 'month' ? '/mo' : '/d'}';
      final durStr = dur.unitLabel;
      final tRate = (r['taxRate'] as num?)?.toDouble() ?? 0.0;
      final tRateStr = '${tRate == tRate.roundToDouble() ? tRate.toStringAsFixed(0) : tRate.toStringAsFixed(1)}%';
      final totalStr = formatMoney(lineTotal);

      if (isSale) {
        lineData.add([
          itemCellA4,
          qtyStr,
          rateStr,
          if (hasAnyLineTax) tRateStr,
          totalStr,
        ]);
      } else {
        lineData.add([
          itemCellA4,
          qtyStr,
          rateStr,
          durStr,
          if (hasAnyLineTax) tRateStr,
          totalStr,
        ]);
      }

      if (is57mm) {
        if (isSale) {
          customLineItems57mm.add(build57mmItemBlock(
            title: hasAnyLineTax ? '$itemTitle57mm  |  Tax: $tRateStr' : itemTitle57mm,
            headers: const ['Qty', 'Price', 'Amount'],
            values: [qtyStr, rateStr, totalStr],
            alignments: const {
              0: pw.Alignment.center,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight,
            },
            columnWidths: const {
              0: pw.FlexColumnWidth(1.0),
              1: pw.FlexColumnWidth(2.2),
              2: pw.FlexColumnWidth(2.4),
            },
          ));
        } else {
          customLineItems57mm.add(build57mmItemBlock(
            title: hasAnyLineTax ? '$itemTitle57mm  |  Tax: $tRateStr' : itemTitle57mm,
            headers: const ['Qty', 'Rate', 'Dur', 'Amount'],
            values: [qtyStr, rateStr, durStr, totalStr],
            alignments: const {
              0: pw.Alignment.center,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.center,
              3: pw.Alignment.centerRight,
            },
            columnWidths: const {
              0: pw.FlexColumnWidth(1.0),
              1: pw.FlexColumnWidth(2.1),
              2: pw.FlexColumnWidth(1.3),
              3: pw.FlexColumnWidth(2.2),
            },
          ));
        }
      }

      final rd = _safeParseDate(r['returnDate']);
      if (rd != null && (finalRet == null || rd.isAfter(finalRet))) finalRet = rd;
    }

    final discount = group.discount;
    final roundOff = group.roundOff;
    final grandTotal = fin['grandTotal'] as double;
    final taxableBase = fin['taxableBase'] as double;
    final totalTaxAmount = fin['taxAmount'] as double;
    final badDebt = group.badDebt;

    double advancePaid = 0.0;
    double laterPayments = 0.0;
    double totalRefunds = 0.0;

    if (logs.isNotEmpty) {
      for (var p in logs) {
        double amt = (p['amount'] as num).toDouble();
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          String pDate = (p['paidAt'] as String).split('T')[0];
          String cDate = (order['createdDate'] as String).split('T')[0];
          if (pDate == cDate && advancePaid == 0.0 && p['id'] == logs.first['id']) {
            advancePaid += amt;
          } else {
            laterPayments += amt;
          }
        }
      }
    } else {
      final rawAdv = group.advance;
      if (rawAdv < 0) {
        totalRefunds = rawAdv.abs();
      } else {
        advancePaid = rawAdv;
      }
    }

    final balance = (grandTotal + roundOff) - advancePaid - laterPayments + totalRefunds - badDebt;

    final List<pw.Widget> taxRows = [];
    if (totalTaxAmount > 0 || slabs.isNotEmpty) {
      taxRows.add(finRow('Taxable Base:', formatMoney(taxableBase)));
      for (final slab in slabs) {
        final sType = slab['type'] as String;
        final sRate = (slab['rate'] as num).toDouble();
        final sTax = (slab['tax'] as num).toDouble();
        final sMode = slab['mode'] as String;
        final modeTag = sMode == 'inclusive' ? ' incl.' : '';
        if (sType == 'gst' && countryCode == 'IN') {
          bool isInterState = false;
          if (effectiveBizRegNo.length >= 2 && custTaxRegNo.length >= 2) {
            if (effectiveBizRegNo.substring(0, 2) != custTaxRegNo.substring(0, 2)) {
              isInterState = true;
            }
          }
          if (isInterState) {
            taxRows.add(finRow('IGST (${sRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(sTax)}'));
          } else {
            final halfRate = sRate / 2;
            final halfTax = sTax / 2;
            taxRows.add(finRow('CGST (${halfRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(halfTax)}'));
            taxRows.add(finRow('SGST (${halfRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(halfTax)}'));
          }
        } else {
          taxRows.add(finRow('${_taxLabel(sType)} (${sRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(sTax)}'));
        }
      }
    }

    final bool isRefundDue = balance < -0.001;
    final balanceLabel = balance > 0.001 ? 'BALANCE DUE:' : (isRefundDue ? 'REFUND DUE:' : 'BALANCE DUE:');
    final balanceValue = formatMoney(balance.abs());
    final String statusStr = isCancelled
        ? '*** VOIDED / CANCELLED ***'
        : (isRefundDue
            ? '*** REFUND PENDING ***'
            : (rentals.every((r) => (r['isSettled'] as int? ?? 0) == 1) ? '*** SETTLED ***' : '*** PENDING ***'));
    final invNo = order['invoiceNumber']?.toString().isNotEmpty == true ? order['invoiceNumber'] as String : 'INV-$orderId';
    final termDays = order['paymentTermDays'] as int?;
    final dueDateStr = (order['dueDate'] as String? ?? '').trim();
    final bool showTerms = (termDays != null && termDays >= 0) || dueDateStr.isNotEmpty;
    final partyPhone = rentals.isNotEmpty && ((rentals.first['phone'] as String?) ?? '').isNotEmpty
        ? '${rentals.first['phone']}${rentals.first['phone2']?.toString().isNotEmpty == true ? ' | ${rentals.first['phone2']}' : ''}'
        : '';
    final partyAddress = rentals.isNotEmpty ? ((rentals.first['address'] as String?) ?? '') : '';
    final hasBankOrQr = theme['hasBankOrQr'] == true;

    final totalsList = <pw.Widget>[
      finRow(isSale ? 'Items Subtotal:' : 'Rentals Subtotal:', formatMoney(lineSubtotal)),
      if (totalPenalty > 0) finRow('Damage Penalties:', '+ ${formatMoney(totalPenalty)}'),
      ...taxRows,
      if (discount > 0) finRow('Settlement Discount:', '- ${formatMoney(discount)}'),
      pw.Divider(height: 6, thickness: 0.5, borderStyle: is57mm ? pw.BorderStyle.dashed : pw.BorderStyle.solid),
      finRow('TOTAL BILLED:', formatMoney(grandTotal, absolute: true), bold: true),
      if (roundOff < -0.005) finRow('Underpayment Adj.:', '- ${formatMoney(-roundOff)}'),
      if (roundOff > 0.005) finRow('Overpayment Adj.:', '+ ${formatMoney(roundOff)}'),
      if (advancePaid > 0) finRow(isSale ? 'Paid at Sale:' : 'Advance/Security:', '- ${formatMoney(advancePaid)}'),
      if (laterPayments > 0) finRow('Payment(s) Rcvd:', '- ${formatMoney(laterPayments)}'),
      if (totalRefunds > 0) finRow('Refund(s) Issued:', '+ ${formatMoney(totalRefunds)}'),
      if (badDebt > 0) finRow('Written Off (Bad Debt):', '- ${formatMoney(badDebt)}'),
    ];

    final doc = pw.Document();
    final addDocPages = theme['addDocPages'] as void Function(pw.Document, bool, List<pw.Widget>);
    addDocPages(doc, isCancelled, [
        ...buildHeader(
          docTitle: isSale ? 'SALES INVOICE' : 'FINAL INVOICE',
          metaLines: [
            'Invoice #: $invNo',
            if (order['proformaNumber']?.toString().isNotEmpty == true)
              '${isSale ? 'Ref Order' : 'Ref Proforma'}: ${order['proformaNumber']}',
            if ((order['customerRefNo'] as String? ?? '').trim().isNotEmpty)
              'Customer PO / Ref: ${(order['customerRefNo'] as String).trim()}',
            if (isSale) ...[
              'Order Date: ${formatDateString(order['createdDate'] as String? ?? '')}',
              'Delivery Date: ${finalRet == null ? 'Pending' : formatDateFromDt(finalRet)}',
            ] else ...[
              'Order Date: ${formatDateString(order['createdDate'] as String? ?? '')}',
              'Invoice Date: ${finalRet == null ? 'Pending' : formatDateFromDt(finalRet)}',
            ],
            if (showTerms && termDays != null && termDays >= 0) 'Payment Terms: ${formatPaymentTerms(termDays)}',
            if (showTerms && dueDateStr.isNotEmpty) 'Due Date: ${formatDateString(dueDateStr)}',
          ],
          partyLabel: 'BILL TO',
          partyName: custDisplayName,
          partyTaxLabel: effectiveHeaderTax['regLabel'] as String,
          partyTaxRegNo: (effectiveHeaderTax['enabled'] == true || hasAnyLineTax) ? custTaxRegNo : '',
          partyPhone: partyPhone,
          partyEmail: custEmail,
          partyAddress: partyAddress,
          isCancelled: isCancelled,
        ),
        if (is57mm)
          ...customLineItems57mm
        else
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(width: 0.4, color: PdfColors.grey400),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellPadding: const pw.EdgeInsets.symmetric(vertical: 3.5, horizontal: 5),
            headerStyle: ts(d: -0.5, bold: true),
            cellStyle: ts(d: -0.5),
            columnWidths: isSale
                ? {
                    0: const pw.FlexColumnWidth(3.5),
                    1: const pw.FixedColumnWidth(36),
                    2: const pw.FixedColumnWidth(76),
                    if (hasAnyLineTax) 3: const pw.FixedColumnWidth(46),
                    if (hasAnyLineTax) 4: const pw.FixedColumnWidth(76) else 3: const pw.FixedColumnWidth(76),
                  }
                : {
                    0: const pw.FlexColumnWidth(3.2),
                    1: const pw.FixedColumnWidth(34),
                    2: const pw.FixedColumnWidth(68),
                    3: const pw.FixedColumnWidth(58),
                    if (hasAnyLineTax) 4: const pw.FixedColumnWidth(44),
                    if (hasAnyLineTax) 5: const pw.FixedColumnWidth(72) else 4: const pw.FixedColumnWidth(72),
                  },
            cellAlignments: isSale
                ? {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.center,
                    2: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 3: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 4: pw.Alignment.centerRight else 3: pw.Alignment.centerRight,
                  }
                : {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.center,
                    2: pw.Alignment.centerRight,
                    3: pw.Alignment.center,
                    if (hasAnyLineTax) 4: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 5: pw.Alignment.centerRight else 4: pw.Alignment.centerRight,
                  },
            headers: isSale
                ? ['Item', 'Qty', 'Price', if (hasAnyLineTax) 'Tax %', 'Line Total']
                : ['Item', 'Qty', 'Rate', 'Duration', if (hasAnyLineTax) 'Tax %', 'Line Total'],
            data: lineData,
          ),
        pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (is57mm) ...[
              pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
              ...totalsList,
              pw.Divider(height: 6, thickness: 0.8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: pw.Text(balanceLabel, style: ts(bold: true, d: 1.0))),
                  pw.SizedBox(width: 4),
                  pw.Text(balanceValue, style: ts(bold: true, d: 1.0)),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Center(child: pw.Text(statusStr, style: ts(bold: true))),
              if (appSettingsNotifier.showInvoiceSignatures) ...[pw.SizedBox(height: 16), pw.Center(child: theme['sigLine']('Authorized Signature'))],
              (theme['paymentFooter'] as pw.Widget Function({bool compact}))(),
            ] else ...[
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 11,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        if (hasBankOrQr) (theme['paymentFooter'] as pw.Widget Function({bool compact}))(compact: true),
                        pw.SizedBox(height: hasBankOrQr ? 8 : 2),
                        pw.Text(statusStr, style: ts(d: -0.5, bold: true)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 10,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        ...totalsList,
                        (theme['balanceBoxA4'] as pw.Widget Function(String, String))(balanceLabel, balanceValue),
                        if (appSettingsNotifier.showInvoiceSignatures) ...[
                          pw.SizedBox(height: 22),
                          pw.Align(alignment: pw.Alignment.centerRight, child: theme['sigLine']('Authorized Signature')),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
    ]);
    return doc.save();
  }

  static Future<Uint8List> generatePdfPurchaseOrder(int poId, {String pageSize = 'A4', bool? isVendorBill}) async {
    final db = await getDatabase();
    final poList = await db.query('purchase_orders', where: 'id=?', whereArgs: [poId]);
    if (poList.isEmpty) throw Exception('Purchase Order #$poId not found.');
    final po = poList.first;

    final poItems = await db.rawQuery('''
      SELECT poi.*, i.name as itemName
      FROM purchase_order_items poi
      LEFT JOIN items i ON poi.itemId = i.id
      WHERE poi.poId = ?
    ''', [poId]);

    final supplierRows = await db.query('customers', where: 'id=?', whereArgs: [po['supplierId']], limit: 1);
    final supplier = supplierRows.firstOrNull ?? <String, dynamic>{};
    final biz = await getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();

    final is57mm = pageSize == '57mm';
    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final isVendorRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    final showAsBill = isVendorBill ?? isReceived;
    final poTaxType = po['taxType'] as String? ?? 'none';
    final poTaxMode = po['taxMode'] as String? ?? 'exclusive';
    final bizTaxType = (biz['taxType'] as String? ?? 'none').trim().toLowerCase();
    final bizTaxRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final effectiveTaxType = poTaxType != 'none' ? poTaxType : bizTaxType;
    final tax = buildTaxSettings(effectiveTaxType, poTaxMode, 0.0, bizTaxRegNo, countryCode: countryCode);

    final eff = effectivePOFinancials(po, explicitItems: poItems);
    final grandTotal = eff.grandTotal;
    final roundOff = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
    final subtotal = eff.subtotal;
    final taxAmount = eff.taxAmount;
    final discount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
    final amountPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final balance = eff.balance;

    await _ensureVendorPaymentLogsTableExists(db);
    final paymentLogs = await db.query('vendor_payment_logs', where: 'poId = ?', whereArgs: [poId], orderBy: 'id ASC');
    double initialAdvance = 0.0;
    double laterPayments = 0.0;
    double totalRefunds = 0.0;
    final orderDatePrefix = (po['orderDate'] as String? ?? '').split('T').first;
    if (paymentLogs.isNotEmpty) {
      for (final p in paymentLogs) {
        final amt = (p['amount'] as num).toDouble();
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          final pDate = (p['paidAt'] as String? ?? '').split('T').first;
          if (pDate == orderDatePrefix && initialAdvance == 0.0 && p['id'] == paymentLogs.first['id']) {
            initialAdvance += amt;
          } else {
            laterPayments += amt;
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

    // Group per-item tax slabs for A/R <-> A/P symmetry (also live-prorated for active vendor rentals)
    final Map<double, double> slabMap = {};
    bool hasAnyLineTax = false;
    final List<({
      String nameWithCode,
      String title57mm,
      String qtyStr,
      String costStr,
      String durStr,
      String rateStr,
      double rate,
      String totalStr,
    })> computedRows = [];

    for (final item in poItems) {
      final tCode = (item['taxCode'] as String? ?? '').trim();
      final baseName = tCode.isNotEmpty ? '${item['itemName']} ($tCode)' : (item['itemName'] ?? '').toString();
      final qty = item['qty'] as int? ?? 0;
      final unitCost = (item['unitCost'] as num?)?.toDouble() ?? 0.0;
      final rate = (item['taxRate'] as num?)?.toDouble() ?? 0.0;
      final unit = ((item['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
      final lineRecDate = (item['receivedDate'] as String? ?? '').trim();
      final effRecDate = lineRecDate.isNotEmpty ? lineRecDate : (po['receivedDate'] as String? ?? '').trim();

      double lineTotal = (item['lineTotal'] as num?)?.toDouble() ?? 0.0;
      double lineTax = (item['taxAmount'] as num?)?.toDouble() ?? 0.0;
      String durStr = '';

      if (isVendorRental) {
        final dur = RentalUtils.calculateBillingDuration(
          po['orderDate'] as String?,
          isReceived ? effRecDate : null,
          isReceived ? 1 : 0,
          unit,
        );
        durStr = (!isReceived && !isCancelled && eff.isDayZero) ? '0d' : dur.unitLabel;
        if (!isReceived && !isCancelled) {
          lineTotal = eff.isDayZero
              ? 0.0
              : RentalUtils.calculateLineRent({
                  'qty': qty,
                  'rentalRate': unitCost,
                  'billingUnit': unit,
                  'checkoutDate': po['orderDate'],
                  'returnDate': null,
                  'returned': 0,
                });
          lineTax = rate <= 0
              ? 0.0
              : (poTaxMode == 'inclusive' ? lineTotal - (lineTotal / (1.0 + rate / 100.0)) : lineTotal * (rate / 100.0));
        }
      }

      if (rate > 0 || lineTax > 0) {
        hasAnyLineTax = true;
        slabMap[rate] = (slabMap[rate] ?? 0.0) + lineTax;
      }

      final recQty = item['receivedQty'] as int? ?? 0;
      final dmgQty = item['damagedQty'] as int? ?? 0;
      final hasPartialSplit = !isVendorRental && !isReceived && poItems.any((it) {
        final q = it['qty'] as int? ?? 0;
        final r = it['receivedQty'] as int? ?? 0;
        final d = it['damagedQty'] as int? ?? 0;
        return (r + d) >= q && q > 0;
      });
      final isLineDone = !isVendorRental && (isReceived || (recQty + dmgQty) >= qty);
      final statusNote = isVendorRental
          ? ''
          : (isLineDone
              ? [
                  if (hasPartialSplit && effRecDate.isNotEmpty) 'Rec: ${formatDateString(effRecDate)}' else if (hasPartialSplit) 'Received',
                  if (dmgQty > 0) '$dmgQty Rej',
                ].join(', ')
              : (hasPartialSplit ? 'Pending' : ''));
      final nameWithCode = statusNote.isNotEmpty ? '$baseName\n($statusNote)' : baseName;
      final title57mm = statusNote.isNotEmpty ? '$baseName [$statusNote]' : baseName;
      final qtyStr = qty.toString();
      final costStr = isVendorRental
          ? '${formatMoney(unitCost)}${unit == 'month' ? '/mo' : '/d'}'
          : formatMoney(unitCost);
      final totalStr = formatMoney(lineTotal);
      final rateStr = '${rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toStringAsFixed(1)}%';

      computedRows.add((
        nameWithCode: nameWithCode,
        title57mm: title57mm,
        qtyStr: qtyStr,
        costStr: costStr,
        durStr: durStr,
        rateStr: rateStr,
        rate: rate,
        totalStr: totalStr,
      ));
    }

    final theme = await _preparePdfTheme(biz, tax, is57mm ? 7.5 : 10.0, is57mm, showTaxReg: hasAnyLineTax || taxAmount > 0);
    final pw.TextStyle Function({num d, bool bold, bool italic, PdfColor color}) ts = theme['ts'];
    final pw.Widget Function(String, String, {bool bold}) finRow = theme['finRow'];
    final buildHeader = theme['buildDocumentHeader'] as List<pw.Widget> Function({
      required String docTitle,
      required List<String> metaLines,
      required String partyLabel,
      required String partyName,
      String partyTaxLabel,
      String partyTaxRegNo,
      String partyPhone,
      String partyEmail,
      String partyAddress,
      bool isCancelled,
    });
    final build57mmItemBlock = theme['build57mmItemBlock'] as pw.Widget Function({
      required String title,
      required List<String> headers,
      required List<String> values,
      required Map<int, pw.Alignment> alignments,
      Map<int, pw.TableColumnWidth>? columnWidths,
    });

    final poNum = po['poNumber'] as String? ?? 'PO-$poId';
    final billNum = po['billNumber'] as String? ?? '';
    final partyTaxLabel = effectiveTaxType != 'none' ? _taxRegLabel(effectiveTaxType, countryCode: countryCode) : 'Tax ID';
    final supplierTaxRegNo = (supplier['taxRegNo'] as String? ?? '').trim();
    final supplierPhone = (supplier['phone'] as String? ?? '').trim();
    final supplierEmail = (supplier['email'] as String? ?? '').trim();
    final supplierAddress = (supplier['address'] as String? ?? '').trim();

    final List<pw.Widget> items57mm = [];
    final List<List<String>> tableRowsA4 = [];
    for (final row in computedRows) {
      if (is57mm) {
        if (isVendorRental) {
          items57mm.add(build57mmItemBlock(
            title: hasAnyLineTax && row.rate > 0 ? '${row.title57mm}  |  Tax: ${row.rateStr}' : row.title57mm,
            headers: const ['Qty', 'Rate', 'Dur', 'Amount'],
            values: [row.qtyStr, row.costStr, row.durStr, row.totalStr],
            alignments: const {0: pw.Alignment.center, 1: pw.Alignment.centerRight, 2: pw.Alignment.center, 3: pw.Alignment.centerRight},
            columnWidths: const {0: pw.FlexColumnWidth(1.0), 1: pw.FlexColumnWidth(2.1), 2: pw.FlexColumnWidth(1.3), 3: pw.FlexColumnWidth(2.2)},
          ));
        } else {
          items57mm.add(build57mmItemBlock(
            title: hasAnyLineTax && row.rate > 0 ? '${row.title57mm}  |  Tax: ${row.rateStr}' : row.title57mm,
            headers: const ['Qty', 'Cost', 'Total'],
            values: [row.qtyStr, row.costStr, row.totalStr],
            alignments: const {0: pw.Alignment.center, 1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight},
            columnWidths: const {0: pw.FlexColumnWidth(1.0), 1: pw.FlexColumnWidth(2.2), 2: pw.FlexColumnWidth(2.4)},
          ));
        }
      } else {
        if (isVendorRental) {
          tableRowsA4.add([row.nameWithCode, row.qtyStr, row.costStr, row.durStr, if (hasAnyLineTax) row.rateStr, row.totalStr]);
        } else {
          tableRowsA4.add([row.nameWithCode, row.qtyStr, row.costStr, if (hasAnyLineTax) row.rateStr, row.totalStr]);
        }
      }
    }

    final List<pw.Widget> taxRows = [];
    final modeTag = poTaxMode == 'inclusive' ? ' incl.' : '';
    if (slabMap.isNotEmpty) {
      final sortedRates = slabMap.keys.toList()..sort();
      for (final sRate in sortedRates) {
        final sTax = slabMap[sRate] ?? 0.0;
        if (sTax <= 0) continue;
        if (effectiveTaxType == 'gst' && countryCode == 'IN') {
          final isInterState = bizTaxRegNo.length >= 2 && supplierTaxRegNo.length >= 2 &&
              bizTaxRegNo.substring(0, 2) != supplierTaxRegNo.substring(0, 2);
          if (isInterState) {
            taxRows.add(finRow('IGST (${sRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(sTax)}'));
          } else {
            final halfRate = sRate / 2;
            final halfTax = sTax / 2;
            taxRows.add(finRow('CGST (${halfRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(halfTax)}'));
            taxRows.add(finRow('SGST (${halfRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(halfTax)}'));
          }
        } else {
          taxRows.add(finRow('${_taxLabel(effectiveTaxType)} (${sRate.toStringAsFixed(1)}%$modeTag):', '+ ${formatMoney(sTax)}'));
        }
      }
    } else if (taxAmount > 0) {
      taxRows.add(finRow('${_taxLabel(effectiveTaxType)}:', '+ ${formatMoney(taxAmount)}'));
    }

    final bool isRefundDue = balance < -0.001;
    final String balanceLabel = isRefundDue ? 'REFUND DUE:' : 'BALANCE DUE:';
    final String balanceValue = isRefundDue
        ? formatMoney(balance, absolute: true)
        : formatMoney(balance <= 0.001 ? 0.0 : balance);
    final String statusStr = isCancelled
        ? '*** VOIDED / CANCELLED ***'
        : (isRefundDue
            ? '*** REFUND PENDING ***'
            : (balance <= 0.001 ? '*** SETTLED ***' : '*** PENDING ***'));
    final notes = (po['notes'] as String? ?? '').trim();

    final totalsList = <pw.Widget>[
      finRow(isVendorRental ? 'Hire Subtotal:' : 'Taxable Subtotal:', formatMoney(subtotal)),
      if (penalty > 0) finRow('Penalty:', '+ ${formatMoney(penalty)}'),
      if (discount > 0) finRow('Discount:', '- ${formatMoney(discount)}'),
      ...taxRows,
      pw.Divider(height: 6, thickness: 0.5, borderStyle: is57mm ? pw.BorderStyle.dashed : pw.BorderStyle.solid),
      finRow('GRAND TOTAL:', formatMoney(grandTotal), bold: true),
      if (roundOff < -0.005) finRow('Underpayment Adj.:', '- ${formatMoney(-roundOff)}'),
      if (roundOff > 0.005) finRow('Overpayment Adj.:', '+ ${formatMoney(roundOff)}'),
      if (initialAdvance > 0) finRow('Advance/Security:', '- ${formatMoney(initialAdvance)}'),
      if (laterPayments > 0) finRow('Payment(s) Made:', '- ${formatMoney(laterPayments)}'),
      if (totalRefunds > 0) finRow('Refund(s) Rcvd:', '+ ${formatMoney(totalRefunds)}'),
    ];

    final termDays = po['paymentTermDays'] as int?;
    final dueDateStr = (po['dueDate'] as String? ?? '').trim();
    final bool showBillTerms = showAsBill && ((termDays != null && termDays >= 0) || dueDateStr.isNotEmpty);
    final String docTitle = isVendorRental
        ? (showAsBill ? 'VENDOR RENTAL BILL' : 'HIRE-IN ORDER')
        : (showAsBill ? 'VENDOR BILL' : 'PURCHASE ORDER');
    final String footerRecordText = isVendorRental ? 'Equipment Hire Record — Rental Manager' : 'Procurement Record — Rental Manager';

    final doc = pw.Document();
    final addDocPages = theme['addDocPages'] as void Function(pw.Document, bool, List<pw.Widget>);
    addDocPages(doc, isCancelled, [
        ...buildHeader(
          docTitle: docTitle,
          metaLines: [
            '${isVendorRental ? 'Hire Ref #' : 'PO #'}: $poNum',
            if (billNum.isNotEmpty) 'Bill Ref: $billNum',
            '${isVendorRental ? 'Hire Start' : 'Order Date'}: ${formatDateString(po['orderDate'] as String? ?? '')}',
            if (!isReceived && (po['expectedDeliveryDate'] as String? ?? '').isNotEmpty)
              '${isVendorRental ? 'Exp. Return' : 'Exp. Delivery'}: ${formatDateString(po['expectedDeliveryDate'] as String?)}',
            if (isReceived && (po['receivedDate'] as String? ?? '').isNotEmpty)
              '${isVendorRental ? 'Returned' : 'Received'}: ${formatDateString(po['receivedDate'] as String?)}',
            if (showBillTerms && termDays != null && termDays >= 0)
              'Payment Terms: ${formatPaymentTerms(termDays)}',
            if (showBillTerms && dueDateStr.isNotEmpty)
              'Due Date: ${formatDateString(dueDateStr)}',
          ],
          partyLabel: 'VENDOR',
          partyName: supplier['name'] as String? ?? po['supplierName'] as String? ?? 'Unknown Supplier',
          partyTaxLabel: partyTaxLabel,
          partyTaxRegNo: supplierTaxRegNo,
          partyPhone: supplierPhone,
          partyEmail: supplierEmail,
          partyAddress: supplierAddress,
          isCancelled: isCancelled,
        ),
        if (is57mm)
          ...items57mm
        else
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(width: 0.4, color: PdfColors.grey400),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellPadding: const pw.EdgeInsets.symmetric(vertical: 3.5, horizontal: 5),
            headerStyle: ts(d: -0.5, bold: true),
            cellStyle: ts(d: -0.5),
            columnWidths: isVendorRental
                ? {
                    0: const pw.FlexColumnWidth(3.2),
                    1: const pw.FixedColumnWidth(34),
                    2: const pw.FixedColumnWidth(68),
                    3: const pw.FixedColumnWidth(58),
                    if (hasAnyLineTax) 4: const pw.FixedColumnWidth(44),
                    if (hasAnyLineTax) 5: const pw.FixedColumnWidth(72) else 4: const pw.FixedColumnWidth(72),
                  }
                : {
                    0: const pw.FlexColumnWidth(3.2),
                    1: const pw.FixedColumnWidth(38),
                    2: const pw.FixedColumnWidth(76),
                    if (hasAnyLineTax) 3: const pw.FixedColumnWidth(46),
                    if (hasAnyLineTax) 4: const pw.FixedColumnWidth(76) else 3: const pw.FixedColumnWidth(76),
                  },
            cellAlignments: isVendorRental
                ? {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.center,
                    2: pw.Alignment.centerRight,
                    3: pw.Alignment.center,
                    if (hasAnyLineTax) 4: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 5: pw.Alignment.centerRight else 4: pw.Alignment.centerRight,
                  }
                : {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.center,
                    2: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 3: pw.Alignment.centerRight,
                    if (hasAnyLineTax) 4: pw.Alignment.centerRight else 3: pw.Alignment.centerRight,
                  },
            headers: isVendorRental
                ? ['Item', 'Qty', 'Rate', 'Duration', if (hasAnyLineTax) 'Tax %', 'Line Total']
                : ['Item', 'Qty', 'Unit Cost', if (hasAnyLineTax) 'Tax %', 'Line Total'],
            data: tableRowsA4,
          ),
        pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            if (is57mm) ...[
              pw.Divider(height: 6, thickness: 0.5, borderStyle: pw.BorderStyle.dashed),
              ...totalsList,
              pw.Divider(height: 6, thickness: 0.8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: pw.Text(balanceLabel, style: ts(bold: true, d: 1.0))),
                  pw.SizedBox(width: 4),
                  pw.Text(balanceValue, style: ts(bold: true, d: 1.0)),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Center(child: pw.Text(statusStr, style: ts(bold: true))),
              if (notes.isNotEmpty) ...[pw.SizedBox(height: 4), pw.Text('Note: $notes', style: ts(d: -0.5, italic: true))],
              if (appSettingsNotifier.showInvoiceSignatures) ...[pw.SizedBox(height: 16), pw.Center(child: theme['sigLine']('Authorized Signature'))],
              pw.SizedBox(height: 6),
              pw.Center(child: pw.Text(footerRecordText, style: ts(d: -0.5, italic: true))),
            ] else ...[
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    flex: 11,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(statusStr, style: ts(d: -0.5, bold: true)),
                        if (notes.isNotEmpty) ...[pw.SizedBox(height: 4), pw.Text('Note: $notes', style: ts(d: -1.5, italic: true, color: PdfColors.grey700))],
                        pw.SizedBox(height: 6),
                        pw.Text(footerRecordText, style: ts(d: -1.5, italic: true, color: PdfColors.grey700)),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 10,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                      children: [
                        ...totalsList,
                        (theme['balanceBoxA4'] as pw.Widget Function(String, String))(balanceLabel, balanceValue),
                        if (appSettingsNotifier.showInvoiceSignatures) ...[
                          pw.SizedBox(height: 22),
                          pw.Align(alignment: pw.Alignment.centerRight, child: theme['sigLine']('Authorized Signature')),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
    ]);
    return doc.save();
  }

  static Future<({Uint8List bytes, String fileName, int mediaCount})> _buildBackupBundle() async {
    final biz = await getBusinessInfo();
    final bizName = (biz['name'] as String? ?? '').trim().isEmpty
        ? 'Rental_Manager'
        : (biz['name'] as String).trim().replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_');
    final timeStamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final zipFileName = '${bizName}_Backup_$timeStamp.zip';

    final prefs = await SharedPreferences.getInstance();
    final currentDbName = prefs.getString('active_db_file') ?? _activeDbFile;

    // Collect attachment metadata before closing DB
    final db = await getDatabase();
    final attRows = await db.query('attachments');

    // Close DB to flush all SQLite WAL/journal frames before reading raw DB bytes
    await closeDatabase();

    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File('${dir.path}/$currentDbName');
    if (!await dbFile.exists()) {
      throw Exception('Source database not found.');
    }

    final dbBytes = await dbFile.readAsBytes();
    final dbHash = sha256.convert(dbBytes).toString();

    final archive = Archive();
    archive.addFile(ArchiveFile.bytes('database.db', dbBytes));

    final mediaDir = await getBusinessMediaDir(currentDbName);
    final packedFiles = <String>{};
    final manifestMedia = <Map<String, dynamic>>[];

    // Pack all DB-referenced attachment files with checksums
    for (final row in attRows) {
      final rel = (row['storedRelPath'] as String? ?? '').trim();
      if (rel.isEmpty || packedFiles.contains(rel)) continue;
      final file = File('${mediaDir.path}/$rel');
      if (await file.exists()) {
        final fBytes = await file.readAsBytes();
        final fHash = sha256.convert(fBytes).toString();
        archive.addFile(ArchiveFile.bytes('media/$rel', fBytes));
        packedFiles.add(rel);
        manifestMedia.add({
          'relPath': rel,
          'sha256': fHash,
          'byteSize': fBytes.length,
          'entityType': row['entityType'] ?? '',
          'entityId': row['entityId'] ?? 0,
          'originalName': row['originalName'] ?? rel,
        });
      }
    }

    // Also include any unreferenced files in the business media folder for safety
    if (await mediaDir.exists()) {
      await for (final entity in mediaDir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        if (name.endsWith('.tmp') || packedFiles.contains(name)) continue;
        final fBytes = await entity.readAsBytes();
        final fHash = sha256.convert(fBytes).toString();
        archive.addFile(ArchiveFile.bytes('media/$name', fBytes));
        packedFiles.add(name);
        manifestMedia.add({
          'relPath': name,
          'sha256': fHash,
          'byteSize': fBytes.length,
        });
      }
    }

    final manifest = {
      'formatVersion': 1,
      'dbVersion': _dbVersion,
      'dbFile': currentDbName,
      'createdAt': DateTime.now().toIso8601String(),
      'databaseSha256': dbHash,
      'databaseSize': dbBytes.length,
      'media': manifestMedia,
    };
    archive.addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));

    final zipBytes = ZipEncoder().encodeBytes(archive);
    return (bytes: zipBytes, fileName: zipFileName, mediaCount: packedFiles.length);
  }

  static Future<String> exportBackup() async {
    try {
      final bundle = await _buildBackupBundle();
      final path = await FilePicker.platform.saveFile(
          dialogTitle: 'Save Database & Media Backup (.zip)',
          fileName: bundle.fileName,
          type: FileType.any,
          bytes: bundle.bytes,
      );
      return path == null
          ? 'Backup cancelled'
          : 'Backup saved (database + ${bundle.mediaCount} attachment/logo file${bundle.mediaCount == 1 ? '' : 's'})!';
    } catch (e) {
      return 'Backup failed: $e';
    }
  }

  static bool _hasSqliteHeader(List<int> bytes) {
    const header = 'SQLite format 3\x00';
    if (bytes.length < header.length) return false;
    return utf8.decode(bytes.sublist(0, header.length), allowMalformed: true) == header;
  }

  static bool _hasZipHeader(List<int> bytes) {
    return bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 0x03 && bytes[3] == 0x04;
  }

  static Future<void> _deleteDbSidecars(String dbPath) async {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  static Future<String> importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result == null || result.files.single.path == null) return 'No file selected';

      final pickedFile = File(result.files.single.path!);
      final rawBytes = await pickedFile.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      final targetDbName = prefs.getString('active_db_file') ?? _activeDbFile;
      final docsDir = await getApplicationDocumentsDirectory();
      final dbTarget = File('${docsDir.path}/$targetDbName');

      // Case 1: Legacy raw .db backup
      if (_hasSqliteHeader(rawBytes)) {
        await closeDatabase();
        await _deleteDbSidecars(dbTarget.path);
        final tmpDb = File('${dbTarget.path}.restore_tmp');
        await tmpDb.writeAsBytes(rawBytes, flush: true);
        await tmpDb.rename(dbTarget.path);
        _cachedBizInfo = null;
        final restoredBiz = await getBusinessInfo();
        final restoredName = (restoredBiz['name'] as String? ?? '').trim();
        if (restoredName.isNotEmpty) {
          await prefs.setString('display_name_$targetDbName', restoredName);
        }
        return 'Legacy .db backup restored.';
      }

      // Case 2: Self-contained .zip bundle (DB + media + manifest)
      if (!_hasZipHeader(rawBytes)) {
        return 'Restore failed: Selected file is neither a valid .zip backup nor a SQLite .db file.';
      }

      final archive = ZipDecoder().decodeBytes(rawBytes);
      final dbEntry = archive.findFile('database.db');
      if (dbEntry == null) {
        return 'Restore failed: Backup archive is missing database.db.';
      }
      final dbBytes = dbEntry.readBytes();
      if (dbBytes == null || !_hasSqliteHeader(dbBytes)) {
        return 'Restore failed: database.db inside backup is corrupted.';
      }

      // Verify manifest checksums if present
      final manifestEntry = archive.findFile('manifest.json');
      Map<String, String> expectedHashes = {};
      if (manifestEntry != null) {
        final mBytes = manifestEntry.readBytes();
        if (mBytes != null) {
          final mJson = jsonDecode(utf8.decode(mBytes)) as Map<String, dynamic>;
          final expectedDbHash = mJson['databaseSha256'] as String? ?? '';
          if (expectedDbHash.isNotEmpty && sha256.convert(dbBytes).toString() != expectedDbHash) {
            return 'Restore aborted: database.db checksum mismatch (backup may be corrupted).';
          }
          final mediaList = mJson['media'] as List<dynamic>? ?? [];
          for (final item in mediaList) {
            if (item is Map<String, dynamic>) {
              final rel = item['relPath'] as String? ?? '';
              final h = item['sha256'] as String? ?? '';
              if (rel.isNotEmpty && h.isNotEmpty) expectedHashes[rel] = h;
            }
          }
        }
      }

      final mediaDir = await getBusinessMediaDir(targetDbName);
      final stagingDir = Directory('${mediaDir.path}_staging_${DateTime.now().millisecondsSinceEpoch}');
      await stagingDir.create(recursive: true);

      int restoredMedia = 0;
      try {
        for (final entry in archive) {
          if (!entry.isFile) continue;
          final normalized = entry.name.replaceAll('\\', '/');
          if (!normalized.startsWith('media/')) continue;
          final relName = normalized.substring('media/'.length).split('/').last;
          if (relName.isEmpty || relName == '.' || relName == '..') continue;
          final fBytes = entry.readBytes();
          if (fBytes == null) continue;
          final expectedHash = expectedHashes[relName];
          if (expectedHash != null && sha256.convert(fBytes).toString() != expectedHash) {
            throw Exception('Checksum mismatch for attachment $relName');
          }
          await File('${stagingDir.path}/$relName').writeAsBytes(fBytes, flush: true);
          restoredMedia++;
        }

        await closeDatabase();
        await _deleteDbSidecars(dbTarget.path);
        final tmpDb = File('${dbTarget.path}.restore_tmp');
        await tmpDb.writeAsBytes(dbBytes, flush: true);
        await tmpDb.rename(dbTarget.path);

        if (await mediaDir.exists()) {
          await mediaDir.delete(recursive: true);
        }
        await stagingDir.rename(mediaDir.path);
        _cachedBizInfo = null;
        final restoredBiz = await getBusinessInfo();
        final restoredName = (restoredBiz['name'] as String? ?? '').trim();
        if (restoredName.isNotEmpty) {
          await prefs.setString('display_name_$targetDbName', restoredName);
        }
      } catch (e) {
        try { if (await stagingDir.exists()) await stagingDir.delete(recursive: true); } catch (_) {}
        rethrow;
      }

      return 'Restored database + $restoredMedia verified media file${restoredMedia == 1 ? '' : 's'}.';
    } catch (e) {
      return 'Restore failed: $e';
    }
  }

  // ------------------------------------------
  // ADVANCED ACCOUNTING: MAINTENANCE & REPAIRS (OPEX)
  // ------------------------------------------

  /// Safely creates the maintenance table dynamically to avoid
  /// conflicting with your existing v26 schema migration logic.
  static Future<void> _ensureMaintenanceTableExists(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS maintenance_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        itemId INTEGER NOT NULL,
        description TEXT NOT NULL,
        cost REAL NOT NULL,
        logDate TEXT NOT NULL,
        FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');
  }

  /// Logs a repair against an item AND updates the general ledger (expenses)
  static Future<void> logMaintenance(int itemId, String itemName, String description, double cost, String date) async {
    final db = await getDatabase();
    await _ensureMaintenanceTableExists(db);

    // 1. Log against the specific inventory asset
    await db.insert('maintenance_logs', {
      'itemId': itemId,
      'description': description,
      'cost': cost,
      'logDate': date,
    });

    // 2. Fiscal Link: Automatically inject into the general expenses table
    // Note: Assumes your expense table is named 'expenses' with standard columns.
    try {
      await db.insert('expenses', {
        'type': 'Expense',
        'category': 'Repairs & Maintenance',
        'amount': cost,
        'paymentMethod': '',
        'date': date,
        'notes': 'Auto-logged: [$itemName] $description',
      });
    } catch (e) {
      debugPrint('Warning: Expense ledger injection failed. Check expenses table schema. Error: $e');
    }
  }

  /// Retrieves the repair history for a specific asset
  static Future<List<Map<String, dynamic>>> getMaintenanceHistory(int itemId) async {
    final db = await getDatabase();
    await _ensureMaintenanceTableExists(db);
    return await db.query('maintenance_logs', where: 'itemId = ?', whereArgs: [itemId], orderBy: 'logDate DESC');
  }

  static ({DateTime? start, DateTime? end}) _periodDateRange(
    String period, {
    int fyStartMonth = 4,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    switch (period) {
      case 'This Month':
        return (start: DateTime(now.year, now.month, 1), end: DateTime(now.year, now.month + 1, 0));
      case 'Last Month':
        final prev = DateTime(now.year, now.month - 1, 1);
        return (start: prev, end: DateTime(prev.year, prev.month + 1, 0));
      case 'This Financial Year':
        final startYear = now.month >= fyStartMonth ? now.year : now.year - 1;
        return (start: DateTime(startYear, fyStartMonth, 1), end: DateTime(startYear + 1, fyStartMonth, 0));
      case 'This Year':
        return (start: DateTime(now.year, 1, 1), end: DateTime(now.year, 12, 31));
      case 'Custom Range':
        if (customStart != null && customEnd != null) {
          return (
            start: DateTime(customStart.year, customStart.month, customStart.day),
            end: DateTime(customEnd.year, customEnd.month, customEnd.day),
          );
        }
        return (start: null, end: null);
      case 'All Time':
      default:
        return (start: null, end: null);
    }
  }

  static bool _inDateRange(dynamic rawDate, ({DateTime? start, DateTime? end}) range) {
    if (range.start == null || range.end == null) return true;
    final d = _safeParseDate(rawDate);
    if (d == null) return false;
    final pure = DateTime(d.year, d.month, d.day);
    return !pure.isBefore(range.start!) && !pure.isAfter(range.end!);
  }

  static String _groupAccrualDate(RentalGroup g) {
    if (g.isFullyReturned) {
      String latest = '';
      for (final r in g.items) {
        final rd = (r['returnDate'] as String? ?? '').trim();
        if (rd.isNotEmpty && rd.compareTo(latest) > 0) latest = rd;
      }
      if (latest.isNotEmpty) return latest;
    }
    return g.checkoutDate;
  }

  // --- Analytical Reporting Endpoints ---
  static Future<Map<String, dynamic>> getProfitAndLoss(String period, {DateTime? customStart, DateTime? customEnd}) async {
    final db = await getDatabase();
    int fyStartMonth = 4;
    if (period == 'This Financial Year') {
      final bizRows = await db.query('business_info', columns: ['fyStartMonth'], where: 'id=1');
      if (bizRows.isNotEmpty) fyStartMonth = (bizRows.first['fyStartMonth'] as int? ?? 4).clamp(1, 12);
    }
    final range = _periodDateRange(period, fyStartMonth: fyStartMonth, customStart: customStart, customEnd: customEnd);
    final lines = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE COALESCE(rentals.isCancelled, 0) = 0",
    );
    final groups = groupRentalsByInvoice(lines).where((g) => _inDateRange(_groupAccrualDate(g), range));
    double rentalRev = 0.0, salesRev = 0.0, pen = 0.0, otherRev = 0.0, disc = 0.0, bd = 0.0, roundOffNet = 0.0;
    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      final base = (fin['rentalBase'] as num?)?.toDouble() ?? 0.0;
      if (g.isSale) {
        salesRev += base;
      } else {
        rentalRev += base;
      }
      pen += (fin['penaltyBase'] as num?)?.toDouble() ?? 0.0;
      disc += g.discount;
      bd += g.badDebt;
      roundOffNet += g.roundOff;
    }
    final double rev = rentalRev + salesRev;

    // Vendor Equipment Hire (A/P Rentals) is an operating expense (unlike Capital PO purchases).
    final vendorRentalRows = await db.rawQuery('''
      SELECT po.*, $_poItemsSummarySql
      FROM purchase_orders po
      WHERE COALESCE(po.isCancelled, 0) = 0
        AND LOWER(COALESCE(po.orderType, 'purchase')) = 'rental'
    ''');
    double vendorRentalExp = 0.0;
    for (final po in vendorRentalRows) {
      final recStr = (po['receivedDate'] as String? ?? '').trim();
      final accrualDate = recStr.isNotEmpty ? recStr : po['orderDate'];
      if (!_inDateRange(accrualDate, range)) continue;
      final eff = effectivePOFinancials(po);
      final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      final poDisc = (po['discount'] as num?)?.toDouble() ?? 0.0;
      final poRo = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
      vendorRentalExp += ((eff.subtotal + penalty - poDisc) - poRo).clamp(0.0, double.infinity);
    }

    final expRows = await db.query('expenses', where: "category != 'Asset Procurement (PO)'");
    double exp = 0.0;
    for (final e in expRows) {
      if (!_inDateRange(e['date'], range)) continue;
      final amt = (e['amount'] as num?)?.toDouble() ?? 0.0;
      final isRev = (e['type'] as String? ?? 'Expense') == 'Revenue';
      if (isRev) {
        otherRev += amt;
      } else {
        exp += amt;
      }
    }
    return {
      'revenue': rev,
      'rentalRevenue': rentalRev,
      'salesRevenue': salesRev,
      'penalties': pen,
      'otherRevenue': otherRev,
      'discounts': disc,
      'badDebt': bd,
      'roundOff': roundOffNet,
      'expenses': exp,
      'vendorRentals': vendorRentalExp,
      'net': (rev + pen + otherRev + roundOffNet) - disc - exp - vendorRentalExp - bd,
    };
  }

  static void _addAgingBucket(
    Map<String, Map<String, dynamic>> byParty,
    String partyName,
    double bal,
    int days,
    bool hasDueDate,
  ) {
    final entry = byParty.putIfAbsent(partyName, () => {
      'name': partyName,
      'current': 0.0,
      '1_30': 0.0,
      '31_60': 0.0,
      '61_90': 0.0,
      '90_plus': 0.0,
      'total': 0.0,
      'oldest_inv': null as int?,
      'hasDueDate': false,
    });

    if (days <= 0) {
      entry['current'] = (entry['current'] as double) + bal;
    } else if (days <= 30) {
      entry['1_30'] = (entry['1_30'] as double) + bal;
    } else if (days <= 60) {
      entry['31_60'] = (entry['31_60'] as double) + bal;
    } else if (days <= 90) {
      entry['61_90'] = (entry['61_90'] as double) + bal;
    } else {
      entry['90_plus'] = (entry['90_plus'] as double) + bal;
    }
    entry['total'] = (entry['total'] as double) + bal;
    final prevOldest = entry['oldest_inv'] as int?;
    if (prevOldest == null || days > prevOldest) {
      entry['oldest_inv'] = days;
    }
    if (hasDueDate) entry['hasDueDate'] = true;
  }

  static Future<List<Map<String, dynamic>>> getARAging() async {
    final db = await getDatabase();
    final lines = await db.rawQuery(
      "SELECT rentals.*, items.name as itemName, "
          "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
          "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
          "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
          "FROM rentals JOIN items ON rentals.itemId=items.id "
          "LEFT JOIN orders ON orders.id=rentals.orderId "
          "WHERE COALESCE(rentals.isCancelled, 0) = 0",
    );
    final groups = groupRentalsByInvoice(lines)
        .where((g) => g.isFullyReturned && !g.isSettled && g.balance > 0.01)
        .toList();

    final now = DateTime.now();
    final pureNow = DateTime(now.year, now.month, now.day);
    final byCustomer = <String, Map<String, dynamic>>{};

    for (final g in groups) {
      final bal = g.balance;
      final dueParsed = g.dueDate.isNotEmpty ? _safeParseDate(g.dueDate) : null;
      DateTime anchor;
      bool hasDueDate = false;
      if (dueParsed != null) {
        anchor = DateTime(dueParsed.year, dueParsed.month, dueParsed.day);
        hasDueDate = true;
      } else {
        DateTime? latestRet;
        for (final r in g.items) {
          final d = _safeParseDate(r['returnDate']);
          if (d != null) {
            final pd = DateTime(d.year, d.month, d.day);
            if (latestRet == null || pd.isAfter(latestRet)) latestRet = pd;
          }
        }
        anchor = latestRet ?? pureNow;
      }
      final days = pureNow.difference(anchor).inDays;
      _addAgingBucket(byCustomer, g.contractor, bal, days, hasDueDate);
    }

    final result = byCustomer.values.toList();
    result.sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return result;
  }

  static Future<List<Map<String, dynamic>>> getAPAging() async {
    final pos = await getPurchaseOrders(isReceived: true);
    final now = DateTime.now();
    final pureNow = DateTime(now.year, now.month, now.day);
    final bySupplier = <String, Map<String, dynamic>>{};

    for (final po in pos) {
      final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
      if (isCancelled) continue;

      final bal = poBalance(po);
      if (bal <= 0.01) continue;

      final supplierName = po['supplierName'] as String? ?? 'Unknown Supplier';
      final dueStr = (po['dueDate'] as String? ?? '').trim();
      final dueParsed = dueStr.isNotEmpty ? _safeParseDate(dueStr) : null;
      DateTime anchor;
      bool hasDueDate = false;
      if (dueParsed != null) {
        anchor = DateTime(dueParsed.year, dueParsed.month, dueParsed.day);
        hasDueDate = true;
      } else {
        final recStr = (po['receivedDate'] as String? ?? '').trim();
        final ordStr = (po['orderDate'] as String? ?? '').trim();
        final dtStr = recStr.isNotEmpty ? recStr : ordStr;
        final d = _safeParseDate(dtStr) ?? pureNow;
        anchor = DateTime(d.year, d.month, d.day);
      }
      final days = pureNow.difference(anchor).inDays;
      _addAgingBucket(bySupplier, supplierName, bal, days, hasDueDate);
    }

    final res = bySupplier.values.toList()
      ..sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return res;
  }

  static Future<Map<String, dynamic>> getTaxLiability(String period, {DateTime? customStart, DateTime? customEnd}) async {
    final db = await getDatabase();
    int fyStartMonth = 4;
    if (period == 'This Financial Year') {
      final bizRows = await db.query('business_info', columns: ['fyStartMonth'], where: 'id=1');
      if (bizRows.isNotEmpty) fyStartMonth = (bizRows.first['fyStartMonth'] as int? ?? 4).clamp(1, 12);
    }
    final range = _periodDateRange(period, fyStartMonth: fyStartMonth, customStart: customStart, customEnd: customEnd);

    final lines = await db.rawQuery(
        "SELECT rentals.*, items.name as itemName, "
            "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
            "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
            "FROM rentals JOIN items ON rentals.itemId=items.id "
            "LEFT JOIN orders ON orders.id=rentals.orderId "
            "WHERE COALESCE(rentals.isCancelled, 0) = 0"
    );

    final patchedLines = lines.map((r) => {
      ...r,
      'taxType': (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] : (r['orderTaxType'] ?? 'none'),
      'taxRate': r['taxRate'] ?? (r['orderTaxRate'] ?? 0.0),
      'taxMode': (r['taxMode'] as String?)?.isNotEmpty == true ? r['taxMode'] : (r['orderTaxMode'] ?? 'exclusive'),
    }).toList();

    final groups = groupRentalsByInvoice(patchedLines).where((g) => _inDateRange(_groupAccrualDate(g), range));
    double totalBase = 0.0;
    double totalTax = 0.0;
    final slabTotals = <String, Map<String, dynamic>>{};

    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      totalBase += (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
      totalTax += (fin['taxAmount'] as num?)?.toDouble() ?? 0.0;
      for (final s in (fin['slabs'] as List<Map<String, dynamic>>)) {
        final key = '${s['type']}|${(s['rate'] as num).toDouble().toStringAsFixed(2)}';
        final cur = slabTotals.putIfAbsent(key, () => {
          'type': s['type'],
          'rate': s['rate'],
          'base': 0.0,
          'tax': 0.0,
        });
        cur['base'] = (cur['base'] as double) + (s['base'] as num).toDouble();
        cur['tax'] = (cur['tax'] as double) + (s['tax'] as num).toDouble();
      }
    }

    // Input Tax Credit from received, non-cancelled Vendor Bills only (statutory GST/VAT compliance)
    final poRows = await db.rawQuery(
      "SELECT id, subtotal, taxAmount, orderDate, receivedDate, taxType, taxMode FROM purchase_orders WHERE COALESCE(isCancelled, 0) = 0 AND COALESCE(isReceived, 0) = 1",
    );
    double inputTax = 0.0;
    double inputBase = 0.0;
    final Set<int> includedPoIds = {};
    final Map<int, Map<String, dynamic>> poMetaMap = {};
    for (final po in poRows) {
      final dtStr = (po['receivedDate'] as String? ?? '').trim().isNotEmpty
          ? po['receivedDate']
          : po['orderDate'];
      if (!_inDateRange(dtStr, range)) continue;
      final poId = po['id'] as int;
      includedPoIds.add(poId);
      poMetaMap[poId] = po;
      inputTax += (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      inputBase += (po['subtotal'] as num?)?.toDouble() ?? 0.0;
    }

    final inputSlabTotals = <String, Map<String, dynamic>>{};
    if (includedPoIds.isNotEmpty) {
      final placeholders = List.filled(includedPoIds.length, '?').join(',');
      final poItems = await db.rawQuery(
        'SELECT poId, lineTotal, taxRate, taxAmount FROM purchase_order_items WHERE poId IN ($placeholders)',
        includedPoIds.toList(),
      );
      for (final poi in poItems) {
        final rate = (poi['taxRate'] as num?)?.toDouble() ?? 0.0;
        final tAmt = (poi['taxAmount'] as num?)?.toDouble() ?? 0.0;
        if (rate <= 0 && tAmt <= 0) continue;
        final poMeta = poMetaMap[poi['poId'] as int];
        final poType = (poMeta?['taxType'] as String? ?? 'tax').toLowerCase();
        final effectiveType = poType == 'none' ? 'tax' : poType;
        final isIncl = (poMeta?['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
        final rawLine = (poi['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final lineBase = isIncl ? (rawLine - tAmt).clamp(0.0, double.infinity) : rawLine;
        final key = '$effectiveType|${rate.toStringAsFixed(2)}';
        final cur = inputSlabTotals.putIfAbsent(key, () => {
          'type': effectiveType,
          'rate': rate,
          'base': 0.0,
          'tax': 0.0,
        });
        cur['base'] = (cur['base'] as double) + lineBase;
        cur['tax'] = (cur['tax'] as double) + tAmt;
      }
    }

    return {
      'base': totalBase,
      'collected': totalTax,
      'inputBase': inputBase,
      'inputTax': inputTax,
      'netPayable': totalTax - inputTax,
      'slabs': slabTotals.values.toList(),
      'inputSlabs': inputSlabTotals.values.toList(),
    };
  }

  static Future<List<Map<String, dynamic>>> getInventoryValuationReport({String method = 'SLM'}) async {
    final db = await getDatabase();
    final itemRows = await db.query('items');
    final rentalRows = await db.rawQuery(
      "SELECT rentals.*, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE COALESCE(rentals.isCancelled, 0) = 0",
    );
    final groups = groupRentalsByInvoice(rentalRows);
    final revenueMap = <int, double>{};
    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      final totalBase = (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
      final gDisc = g.discount;
      final activeItems = g.items.where((r) => (r['isCancelled'] as int? ?? 0) == 0).toList();
      for (final r in activeItems) {
        final itemId = r['itemId'] as int?;
        if (itemId == null) continue;
        final lineGross = RentalUtils.calculateLineRent(r) + ((r['penaltyFee'] as num?)?.toDouble() ?? 0.0);
        final tType = g._lineTaxType(r);
        final tMode = g._lineTaxMode(r);
        final tRate = g._lineTaxRate(r);
        final taxSettings = buildTaxSettings(tType, tMode, tRate, g.taxRegNo);
        final lineBase = _taxBreakdown(lineGross, taxSettings)['taxableBase'] ?? lineGross;
        final share = totalBase > 0.0001 ? (lineBase / totalBase) : (1.0 / activeItems.length);
        final lineNetRev = (lineBase - (gDisc * share)).clamp(0.0, double.infinity);
        revenueMap[itemId] = (revenueMap[itemId] ?? 0.0) + lineNetRev;
      }
    }

    final now = DateTime.now();
    final List<Map<String, dynamic>> report = [];

    for (final item in itemRows) {
      final unitPrice = (item['purchasePrice'] as num?)?.toDouble() ?? 0.0;
      final totalUnits = (item['total'] as int?) ?? 0;
      final lostUnits = (item['lostQty'] as int?) ?? 0;
      final serviceableUnits = (totalUnits - lostUnits).clamp(0, totalUnits);
      final totalCost = unitPrice * serviceableUnits;
      if (totalCost <= 0) continue;
      final name = item['name'] as String? ?? 'Unnamed Item';
      final lifeMonths = (item['expectedLifeMonths'] as int?) ?? 0;
      final effectiveLife = lifeMonths > 0 ? lifeMonths : 60;
      final pDateStr = item['purchaseDate'] as String? ?? '';
      final pDate = _safeParseDate(pDateStr);
      int months = 0;
      if (pDate != null) {
        months = ((now.year - pDate.year) * 12 + (now.month - pDate.month)).clamp(0, 1200);
      }
      double dep = 0.0;
      if (method == 'WDV') {
        final monthlyRate = 1.0 - pow(0.05, 1.0 / effectiveLife);
        final bookValue = totalCost * pow(1.0 - monthlyRate, months);
        dep = (totalCost - bookValue).clamp(0.0, totalCost);
      } else {
        final monthlyDep = totalCost / effectiveLife;
        dep = (monthlyDep * months).clamp(0.0, totalCost);
      }
      final bookValue = (totalCost - dep).clamp(0.0, totalCost);
      final itemId = item['id'] as int;
      final genRev = revenueMap[itemId] ?? 0.0;
      final roi = totalCost > 0 ? (genRev / totalCost) * 100.0 : 0.0;

      report.add({
        'id': itemId,
        'name': name,
        'units': serviceableUnits,
        'unitCost': unitPrice,
        'initialCost': totalCost,
        'bookValue': bookValue,
        'accumulatedDepreciation': dep,
        'generatedRevenue': genRev,
        'roiPercentage': roi,
      });
    }

    return report;
  }
}

// ========Rental Group & Shared Models========
class RentalGroup {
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

  String _lineTaxType(Map<String, dynamic> r) {
    final lt = (r['taxType'] as String? ?? '').trim();
    if (lt.isNotEmpty) return lt;
    return taxType;
  }

  String _lineTaxMode(Map<String, dynamic> r) {
    final lm = (r['taxMode'] as String? ?? '').trim();
    if (lm.isNotEmpty) return lm;
    return taxMode;
  }

  double _lineTaxRate(Map<String, dynamic> r) {
    if (r['taxRate'] != null) return (r['taxRate'] as num).toDouble();
    return taxRate;
  }

  Map<String, dynamic> calculateFinancialBreakdown() {
    if (isCancelled) {
      return {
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
    }

    double lineCostOnly = 0.0;
    double totalPenalty = 0.0;
    final activeLines = <({Map<String, dynamic> r, double rent, double pen, double gross})>[];

    for (final r in items) {
      if ((r['isCancelled'] as int? ?? 0) == 1) continue;
      final rent = RentalUtils.calculateLineRent(r);
      final pen = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      lineCostOnly += rent;
      totalPenalty += pen;
      activeLines.add((r: r, rent: rent, pen: pen, gross: rent + pen));
    }

    final subtotal = lineCostOnly + totalPenalty;
    final totalDiscount = discount;
    double totalTaxableBase = 0.0;
    double totalRentalBase = 0.0;
    double totalPenaltyBase = 0.0;
    double totalTax = 0.0;
    double preDiscountGrandTotal = 0.0;
    final slabMap = <String, Map<String, dynamic>>{};

    for (final entry in activeLines) {
      // Output tax is assessed on gross taxable supply (Rent + Penalty) before post-invoice settlement discounts/round-off.
      final tType = _lineTaxType(entry.r);
      final tMode = _lineTaxMode(entry.r);
      final tRate = _lineTaxRate(entry.r);
      final taxSettings = DatabaseHelper.buildTaxSettings(tType, tMode, tRate, taxRegNo);
      final tb = DatabaseHelper._taxBreakdown(entry.gross, taxSettings);

      final base = tb['taxableBase'] ?? entry.gross;
      final rentBase = entry.gross > 0.0001 ? base * (entry.rent / entry.gross) : 0.0;
      final penBase = base - rentBase;
      final taxAmt = tb['taxAmount'] ?? 0.0;
      final lineGrand = tb['grandTotal'] ?? entry.gross;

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
        slab['base'] = (slab['base'] as double) + base;
        slab['tax'] = (slab['tax'] as double) + taxAmt;
      }
    }

    final double grandTotal = activeLines.isEmpty
        ? (subtotal - totalDiscount).clamp(0.0, double.infinity)
        : (preDiscountGrandTotal - totalDiscount).clamp(0.0, double.infinity);
    if (activeLines.isEmpty) {
      totalTaxableBase = grandTotal;
    }

    final slabs = slabMap.values.toList()
      ..sort((a, b) => (a['rate'] as double).compareTo(b['rate'] as double));

    return {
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
  }

  double get grandTotal => calculateFinancialBreakdown()['grandTotal'] as double;
  double get totalTaxAmount => calculateFinancialBreakdown()['taxAmount'] as double;

  double get balance => (grandTotal + roundOff) - advance - badDebt;

  double calculateTotalCost() {
    if (isCancelled) return 0.0;
    double total = 0.0;
    for (final r in items) {
      if ((r['isCancelled'] as int? ?? 0) == 1) continue;
      final rent = RentalUtils.calculateLineRent(r);
      final penalty = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      total += rent + penalty;
    }
    return total;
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
            title: 'Rental Manager',
            locale: const Locale('en', 'US'),
            supportedLocales: const [
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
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
    setState(() => _idx = i);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final isCompact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    final screens = [
      DashboardScreen(scrollController: _tabScrolls[0], onSwitchTab: _onTabTap),
      InventoryTab(scrollController: _tabScrolls[1]),
      ActiveCustomerRentalsTab(scrollController: _tabScrolls[2]),
      CustomerHistoryTab(scrollController: _tabScrolls[3]),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rental Manager'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          )
        ],
      ),
      drawer: _buildDrawer(isCompact),
      body: screens[_idx],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: cs.outlineVariant, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: _onTabTap,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2_rounded), label: 'Inventory'),
            NavigationDestination(icon: Icon(Icons.handshake_outlined), selectedIcon: Icon(Icons.handshake_rounded), label: 'Rentals'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history_rounded), label: 'History'),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(bool isCompact) => Drawer(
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
                    _drawerSectionLabel('MANAGEMENT', isCompact),
                    _drawerNavItem(icon: Icons.store_outlined, title: 'Business Info', isCompact: isCompact, onTap: () => _nav(const BusinessInfoScreen())),
                    _drawerNavItem(icon: Icons.group_outlined, title: 'Parties', isCompact: isCompact, onTap: () => _nav(const PartiesManagementScreen())),
                    _drawerSectionLabel('TRANSACTIONS', isCompact),
                    _drawerNavItem(icon: Icons.shopping_cart_checkout_outlined, title: 'POs & Bills', isCompact: isCompact, onTap: () => _nav(const VendorOrdersManagerScreen())),
                    _drawerNavItem(icon: Icons.account_balance_wallet_outlined, title: 'Ledgers', isCompact: isCompact, onTap: () => _nav(const PaymentLedgerScreen())),
                    _drawerNavItem(icon: Icons.receipt_long_outlined, title: 'Document Center', isCompact: isCompact, onTap: () => _nav(const DocumentCenterScreen())),
                    _drawerSectionLabel('ACCOUNTING', isCompact),
                    _drawerNavItem(icon: Icons.bar_chart_rounded, title: 'Financial Reports', isCompact: isCompact, onTap: () => _nav(const FinancialReportsScreen())),
                    _drawerNavItem(icon: Icons.swap_horiz_rounded, title: 'Expense & Revenue', isCompact: isCompact, onTap: () => _nav(const ExpenseRevenueLedgerScreen())),
                    _drawerNavItem(icon: Icons.money_off_outlined, title: 'Losses & Bad Debt', isCompact: isCompact, onTap: () => _nav(const LossesAndBadDebtScreen())),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: isCompact ? 4 : 8),
                      child: const Divider(height: 1),
                    ),
                    _drawerSectionLabel('DATA & SYSTEM', isCompact),
                    _drawerNavItem(
                      icon: Icons.save_alt_rounded,
                      title: 'Export Backup (.zip)',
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
                      title: 'Import Backup (.zip/.db)',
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
                      title: 'Verify Attachments',
                      isCompact: isCompact,
                      onTap: () async {
                        final navCtx = context;
                        Navigator.pop(context);
                        final report = await DatabaseHelper.diagnoseAndRepairAttachments();
                        if (!navCtx.mounted) return;
                        AppUI.showInfoDialog(
                          navCtx,
                          title: 'Media Integrity Check',
                          icon: Icons.verified_user,
                          closeLabel: 'Close',
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total DB Links: ${report['total']}'),
                              const SizedBox(height: 4),
                              Text('Verified (SHA-256 OK): ${report['verified']}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                              Text('Missing Files: ${report['missing']}', style: TextStyle(color: (report['missing'] as int) > 0 ? Colors.redAccent : null)),
                              Text('Corrupted / Mismatched: ${report['corrupted']}', style: TextStyle(color: (report['corrupted'] as int) > 0 ? Colors.redAccent : null)),
                              Text('Orphans Auto-Recovered: ${report['recovered']}', style: TextStyle(color: (report['recovered'] as int) > 0 ? Colors.blue : null)),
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
      final displayBizName = bizName.trim().isEmpty ? 'Rental Manager' : bizName;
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
                          if (isDemo) AppUI.tag('DEMO', Colors.amber, fontSize: 9.5, radius: 4, margin: const EdgeInsets.only(left: 6)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            isDemo ? 'Sandbox Mode  •  Switch A/C' : 'Admin  •  Switch A/C',
                            style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: isCompact ? 11.5 : 12.5, fontWeight: FontWeight.w500),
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
    title: Text(title, style: TextStyle(fontSize: isCompact ? 13.5 : 14.5, fontWeight: FontWeight.w500)),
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
          title: const Text('Switch Business A/C'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tap an account to load its ledgers. Press and hold another account to delete it.',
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
                      subtitle: isActive ? const Text('Active', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)) : null,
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
                        if (isActive || accountFiles.length <= 1) {
                          if (!ctx.mounted) return;
                          await AppUI.showInfoDialog(
                            ctx,
                            title: 'Cannot Delete Account',
                            icon: Icons.block_rounded,
                            iconColor: Colors.orange,
                            content: Text(
                              isActive
                                  ? 'Switch to another business account before deleting "$displayName".'
                                  : 'At least one personal business account must remain.',
                            ),
                          );
                          return;
                        }
                        final ok = await _confirmDialog(
                          ctx,
                          title: 'Delete Business Account',
                          message: 'Permanently delete "$displayName" and all of its local inventory, orders, invoices, ledgers, and attachments? This cannot be undone.',
                          confirmLabel: 'Delete',
                        );
                        if (!ok) return;
                        final deleted = await DatabaseHelper.deleteBusinessAccount(fileName);
                        if (!deleted) return;
                        accountFiles.remove(fileName);
                        if (ctx.mounted) setDialogState(() {});
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Deleted "$displayName"')),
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
                        const Flexible(child: Text('DEMO BUSINESS', overflow: TextOverflow.ellipsis)),
                        AppUI.tag('SANDBOX', Colors.amber, fontSize: 9.5, radius: 4, margin: const EdgeInsets.only(left: 6)),
                      ],
                    ),
                    subtitle: Text(
                      isDemoActive ? 'Active (isolated sandbox)' : 'Explore all app features with sample data',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDemoActive ? Colors.green : Theme.of(ctx).textTheme.bodySmall?.color,
                        fontWeight: isDemoActive ? FontWeight.bold : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.restart_alt_rounded, size: 20),
                      tooltip: 'Reset Demo Data',
                      onPressed: () async {
                        final ok = await _confirmDialog(
                          ctx,
                          title: 'Reset Demo Data',
                          message: 'Restore DEMO BUSINESS back to its fresh sample dataset with up-to-date dates? Your personal business accounts will not be affected.',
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
                    title: const Text('Add New Business'),
                    onTap: () async {
                      final newName = await AppUI.showPromptDialog(
                        context,
                        title: 'New Business Name',
                        label: 'Business Name *',
                        hintText: 'e.g. South Branch',
                        confirmLabel: 'Create',
                      );
                      if (!mounted) return;
                      if (newName != null && newName.isNotEmpty) {
                        final safeStem = newName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
                        final newFile = '${safeStem.isEmpty ? 'business_${DateTime.now().millisecondsSinceEpoch}' : safeStem}.db';
                        if (newFile == DemoBusinessSeeder.dbFileName) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('That name is reserved for the Demo sandbox. Please choose another name.')),
                          );
                        } else if (accountFiles.contains(newFile)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('A business account with that name already exists.')),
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
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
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
  final bool showCustomerName;
  final VoidCallback? onEdit, onReturn, onPdf, onProforma, onCancel, onViewPayments, onReload;

  const UniversalCustomerOrderCard({
    super.key, required this.group, this.paymentLogs, this.attachmentCount = 0, this.showCustomerName = true,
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
                    ? Text.rich(
                        TextSpan(
                          style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700),
                          children: [
                            TextSpan(
                              text: group.invoiceNumber.isNotEmpty
                                  ? group.invoiceNumber
                                  : (group.proformaNumber.isNotEmpty ? group.proformaNumber : 'ORD-${group.orderId}'),
                            ),
                            if (group.invoiceNumber.isNotEmpty && group.proformaNumber.isNotEmpty)
                              TextSpan(
                                text: ' ref ${group.proformaNumber}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 11.5,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                              ),
                            if (group.customerRefNo.isNotEmpty)
                              TextSpan(
                                text: '  •  PO: ${group.customerRefNo}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.italic,
                                  fontSize: 11.5,
                                  color: Theme.of(context).textTheme.bodySmall?.color,
                                ),
                              ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                      )
                    : Text(
                        isSale
                            ? (group.isFullyReturned ? 'Direct Sale' : 'Sales Order')
                            : (group.isFullyReturned ? 'Settled Rental' : 'Active Rental'),
                        style: TextStyle(fontSize: compact ? 14.5 : 15.5, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ))),
            AppUI.tag(isSale ? 'SALE' : 'RENT', isSale ? Colors.teal : Colors.blue, margin: const EdgeInsets.only(left: 6)),
            if (group.isCancelled) AppUI.tag('CANCELLED', Colors.redAccent, margin: const EdgeInsets.only(left: 6))
            else if (group.badDebt > 0) AppUI.tag('BAD DEBT', Colors.redAccent, margin: const EdgeInsets.only(left: 6))
            else if (isSale && isActiveCard) ...[
              if (isOverdue) AppUI.tag('DELIVERY OVERDUE', Colors.orange, margin: const EdgeInsets.only(left: 6))
              else if (isDueToday) AppUI.tag('DELIVERY TODAY', Colors.amber, margin: const EdgeInsets.only(left: 6)),
            ] else if (isDueToday) AppUI.tag('DUE TODAY', Colors.amber, margin: const EdgeInsets.only(left: 6))
            else if (group.isFullyReturned && group.isSettled) AppUI.tag('PAID', Colors.greenAccent, margin: const EdgeInsets.only(left: 6))
            else if (group.isFullyReturned) AppUI.tag(group.balance < 0 ? 'REFUND DUE' : 'RECEIVABLE', group.balance < 0 ? Colors.orange : Colors.green, margin: const EdgeInsets.only(left: 6)),
            SizedBox(width: 32, child: PopupMenuButton<String>(
              tooltip: 'Options',
              onSelected: (val) async {
                if (val == 'call') { await AppUI.callParty(context, phone1: group.phone, phone2: group.phone2, partyName: group.contractor); }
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
              itemBuilder: (_) => [
                if (hasPhone) const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 18, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                if (onEdit != null && !group.isCancelled) const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                if (isActiveCard && onViewPayments != null) AppUI.ledgerMenuItem(context),
                if (group.orderId != null) PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(attachmentCount > 0 ? 'Attachments ($attachmentCount)' : 'Attachments')])),
                if (onProforma != null && group.orderId != null) PopupMenuItem(value: 'proforma', child: Row(children: [const Icon(Icons.description_outlined, size: 18, color: Colors.blueAccent), const SizedBox(width: 8), Text(isSale ? 'Sales Order PDF' : 'Proforma PDF', style: const TextStyle(color: Colors.blueAccent))])),
                if (onPdf != null && group.orderId != null) PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 18, color: cs.primary), const SizedBox(width: 8), Text('Invoice PDF', style: TextStyle(color: cs.primary))])),
                if (onCancel != null && !group.isCancelled) PopupMenuItem(value: 'cancel', child: Row(children: [const Icon(Icons.cancel_outlined, size: 18, color: Colors.orange), const SizedBox(width: 8), Text(isSale ? (group.isFullyReturned ? 'Cancel Sale' : 'Cancel Sales Order') : (group.isFullyReturned ? 'Cancel Invoice' : 'Cancel Order'), style: const TextStyle(color: Colors.orange))])),
              ],
              child: const Align(alignment: Alignment.centerRight, child: Icon(Icons.more_vert, size: 20)),
            )),
          ]),
          if (showCustomerName || group.address.isNotEmpty) Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Text.rich(TextSpan(style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color), children: [
            if (showCustomerName && group.orderId != null) ...[
              TextSpan(text: group.invoiceNumber.isNotEmpty ? group.invoiceNumber : (group.proformaNumber.isNotEmpty ? group.proformaNumber : 'ORD-${group.orderId}'), style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
              if (group.invoiceNumber.isNotEmpty && group.proformaNumber.isNotEmpty) TextSpan(text: ' ref ${group.proformaNumber}', style: const TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5)),
              if (group.customerRefNo.isNotEmpty) TextSpan(text: '  •  PO: ${group.customerRefNo}', style: const TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5)),
              if (group.address.isNotEmpty) const TextSpan(text: '  •  '),
            ],
            if (group.address.isNotEmpty) TextSpan(text: 'Site: ${group.address}'),
          ]))),
          Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Text.rich(TextSpan(style: TextStyle(fontSize: compact ? 13 : 13.5), children: [
            TextSpan(text: isSale ? (group.isFullyReturned ? 'Sale Date: ${DatabaseHelper.formatDateString(group.checkoutDate)}' : 'Order Date: ${DatabaseHelper.formatDateString(group.checkoutDate)}') : 'Checkout: ${DatabaseHelper.formatDateString(group.checkoutDate)}'),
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
                text: '${isSale ? 'Delivery' : 'Due'}: ${DatabaseHelper.formatDateString(group.expectedReturnDate)}',
                style: TextStyle(fontWeight: FontWeight.w600, color: isOverdue ? Colors.orange : (isDueToday ? Colors.amber : Theme.of(context).textTheme.bodySmall?.color)),
              ),
            ] else if (group.isFullyReturned && !group.isCancelled && group.dueDate.isNotEmpty) ...[
              const TextSpan(text: '  •  '),
              () {
                final dDt = DateTime.tryParse(group.dueDate);
                final pureDue = dDt != null ? DateTime(dDt.year, dDt.month, dDt.day) : null;
                final isPastDue = pureDue != null && !group.isSettled && group.balance > 0.01 && pureToday.isAfter(pureDue);
                return TextSpan(
                  text: 'Due: ${DatabaseHelper.formatDateString(group.dueDate)}',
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
            final taxSuffix = lineTaxRate > 0 ? ' (${lineTaxRate == lineTaxRate.roundToDouble() ? lineTaxRate.toStringAsFixed(0) : lineTaxRate.toStringAsFixed(1)}% tax)' : '';
            final isRet = r['returned'] == 1;
            if (isSale) {
              final lineTotal = RentalUtils.calculateLineRent(r);
              return AppUI.transactionItemRow(
                context,
                label: '${r['itemName']} x ${r['qty']} @ ${formatMoney(lineRate)}$taxSuffix',
                isDone: isRet,
                isCancelled: group.isCancelled,
                trailingAmount: formatMoney(lineTotal),
                doneDateText: isRet ? DatabaseHelper.formatDateString(r['returnDate'] as String?) : null,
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
            final durSuffix = unit == 'month'
                ? (isDayZero && !isRet ? ' [0d/${dur.cycleDays}d]' : ' [${dur.unitLabel}]')
                : '';
            return AppUI.transactionItemRow(
              context,
              label: '${r['itemName']} x ${r['qty']} @ ${formatMoney(lineRate)}$unitSuffix$durSuffix$taxSuffix',
              isDone: isRet,
              isCancelled: group.isCancelled,
              doneDateText: isRet ? DatabaseHelper.formatDateString(r['returnDate'] as String?) : null,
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

                if (group.isFullyReturned || group.isCancelled) {
                  final payments = paymentLogs ?? const [];
                  if (payments.isNotEmpty) {
                    for (var p in payments) {
                      double amt = (p['amount'] as num).toDouble();
                      if (amt.abs() <= 0.0001) continue;
                      if (amt < 0) {
                        totalRefunds += amt.abs();
                      } else {
                        String pDate = (p['paidAt'] as String).split('T')[0];
                        String cDate = group.checkoutDate.split('T')[0];
                        if (pDate == cDate && advancePaid == 0.0 && p['id'] == payments.first['id']) {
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
                      : '${isSale ? 'Order Total' : 'Est. Total'}: ${formatMoney(displayGrandTotal)}${taxAmount > 0 ? ' (Tax: ${formatMoney(taxAmount)})' : ''}';
                  final advPart = group.advance > 0
                      ? ' • ${isSale ? 'Paid' : 'Adv'}: ${formatMoney(group.advance)}'
                      : (group.advance < 0 ? ' • Refund: ${formatMoney(group.advance.abs())}' : '');
                  summaryText = '$basePart$advPart';
                } else if (group.isCancelled) {
                  summaryText = 'Voided / Cancelled${totalRefunds > 0 ? ' • Refund: ${formatMoney(totalRefunds)}' : (advancePaid > 0 ? ' • Adv: ${formatMoney(advancePaid)}' : '')}';
                } else {
                  final paidTotal = advancePaid + laterPayments;
                  final parts = <String>[
                    '${isSale ? 'Subtotal' : 'Billed'}: ${formatMoney(lineCostOnly)}',
                    if (penalty > 0) 'Pen: +${formatMoney(penalty)}',
                    if (taxAmount > 0) 'Tax: +${formatMoney(taxAmount)}',
                    if (group.discount > 0) 'Disc: -${formatMoney(group.discount)}',
                    if (group.badDebt > 0) 'W/O: -${formatMoney(group.badDebt)}',
                    if (paidTotal > 0) 'Paid: ${formatMoney(paidTotal)}',
                  ];
                  summaryText = parts.join(' • ');
                }

                return AppUI.orderBreakdownSection(
                  context,
                  expandable: canExpand,
                  isExpanded: _expanded,
                  summaryText: summaryText,
                  notes: group.notes,
                  hasNoteHint: group.notes.isNotEmpty,
                  breakdownChildren: [
                    if (!group.isFullyReturned && !group.isCancelled) ...[
                      AppUI.finRow(isSale ? 'Order Total:' : 'Estimated Total:', formatMoney(displayGrandTotal), bold: true),
                      if (taxAmount > 0) AppUI.finRow(isSale ? 'Includes Tax:' : 'Includes Est. Tax:', formatMoney(taxAmount), color: Theme.of(context).textTheme.bodySmall?.color),
                      if (group.advance > 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [Text(isSale ? 'Advance / Paid:' : 'Adv/Security:', style: const TextStyle(fontSize: 12.5)), _PaymentLabel(group.paymentMethod)]), Text(formatMoney(group.advance), style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500))]),
                      if (group.advance < 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [const Text('Refund Issued:', style: TextStyle(fontSize: 12.5)), _PaymentLabel(group.paymentMethod)]), Text(formatMoney(group.advance.abs()), style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w500))]),
                    ] else ...[
                      AppUI.finRow(isSale ? 'Items Subtotal:' : 'Total Billed:', formatMoney(lineCostOnly), strike: group.isCancelled),
                      if (penalty > 0) AppUI.finRow('Penalty:', '+ ${formatMoney(penalty)}', color: Colors.redAccent),
                      if (taxAmount > 0) AppUI.finRow('Total Tax:', '+ ${formatMoney(taxAmount)}'),
                      if (group.discount > 0) AppUI.finRow('Discount:', '- ${formatMoney(group.discount)}'),
                      if (group.roundOff < -0.005) AppUI.finRow('Underpayment Adj.:', '- ${formatMoney(-group.roundOff)}', color: Colors.orange),
                      if (group.roundOff > 0.005) AppUI.finRow('Overpayment Adj.:', '+ ${formatMoney(group.roundOff)}', color: Colors.teal),
                      if (group.badDebt > 0) AppUI.finRow('Written Off:', '- ${formatMoney(group.badDebt)}', color: Colors.redAccent),
                      if (advancePaid > 0) AppUI.finRow(isSale ? 'Paid at Sale:' : 'Advance/Security:', '- ${formatMoney(advancePaid)}'),
                      if (laterPayments > 0) AppUI.finRow('Payment(s):', '- ${formatMoney(laterPayments)}'),
                      if (totalRefunds > 0) AppUI.finRow('Refund(s):', '+ ${formatMoney(totalRefunds)}'),
                    ],
                  ],
                );
              }
          ),
          SizedBox(height: compact ? 6 : 8),
          Builder(builder: (context) {
            final displayBalance = isDayZero ? (0.0 - group.advance - group.badDebt) : group.balance;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    group.isCancelled
                        ? (group.balance < -0.01 && !group.isSettled
                            ? 'Refund Pending: ${formatMoney(group.balance, absolute: true)}'
                            : 'VOIDED / CANCELLED')
                        : (!group.isFullyReturned
                            ? 'Current Balance: ${formatMoney(displayBalance)}'
                            : (group.isSettled ? 'Settled: Balance Cleared' : 'Final Balance: ${formatMoney(group.balance)}')),
                    style: kTabularStyle.copyWith(
                      color: group.isCancelled
                          ? (group.balance < -0.01 && !group.isSettled ? Colors.orange : Colors.grey)
                          : (group.isSettled ? Colors.grey : (displayBalance > 0 ? Colors.green : Colors.orange)),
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
                    label: isSale ? 'Deliver' : 'Return',
                    color: isSale ? Colors.teal : Colors.blue,
                    onPressed: onReturn,
                  ),
                ] else if (!isActiveCard && onViewPayments != null) ...[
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
  final VoidCallback? onReload;
  final VoidCallback? onViewPayments;

  const UniversalVendorOrderCard({
    super.key,
    required this.po,
    this.paymentLogs,
    this.attachmentCount = 0,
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
    final balance = eff.balance;
    final isSettled = balance.abs() <= 0.01;

    final int poId = po['id'] as int;
    final payments = paymentLogs ?? [];
    double initialAdvance = 0.0;
    double laterPaid = 0.0;
    double totalRefunds = 0.0;

    if (payments.isNotEmpty) {
      for (var p in payments) {
        double amt = (p['amount'] as num).toDouble();
        if (amt.abs() <= 0.0001) continue;
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          String pDate = (p['paidAt'] as String).split('T')[0];
          String cDate = po['orderDate'].toString().split('T')[0];
          if (pDate == cDate && initialAdvance == 0.0 && p['id'] == payments.first['id']) {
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
      final taxSuffix = taxRate > 0 ? ' (+${taxRate == taxRate.roundToDouble() ? taxRate.toStringAsFixed(0) : taxRate.toStringAsFixed(1)}% tax)' : '';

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
        itemWidgets.add(
          AppUI.transactionItemRow(
            context,
            label: '$itemName x $qty @ ${formatMoney(unitCost)}$unitSuffix$durSuffix$taxSuffix',
            isDone: isReceived,
            isCancelled: isCancelled,
            trailingAmount: formatMoney(liveLineTotal),
            doneDateText: (isReceived && !isCancelled && retDateStr.isNotEmpty)
                ? DatabaseHelper.formatDateString(retDateStr)
                : null,
          ),
        );
      } else {
        final isItemDone = isReceived || (recQty + damagedQty) >= qty;
        final itemRecDate = lineRecDate.isNotEmpty
            ? lineRecDate
            : (isItemDone ? (po['receivedDate'] as String? ?? '').trim() : '');
        final rejTag = damagedQty > 0 ? ' (Rej: $damagedQty)' : '';
        itemWidgets.add(
          AppUI.transactionItemRow(
            context,
            label: '$itemName x $qty @ ${formatMoney(unitCost)}$taxSuffix$rejTag',
            isDone: isItemDone,
            isCancelled: isCancelled,
            trailingAmount: formatMoney(storedLineTotal),
            doneDateText: (isItemDone && !isCancelled && itemRecDate.isNotEmpty)
                ? DatabaseHelper.formatDateString(itemRecDate)
                : null,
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
                AppUI.tag(isVendorRental ? 'HIRE-IN' : 'PURCHASE', isVendorRental ? Colors.purple : Colors.amber, margin: const EdgeInsets.only(left: 6)),
                if (isCancelled) AppUI.tag('CANCELLED', Colors.redAccent, margin: const EdgeInsets.only(left: 6))
                else if (!isReceived) ...[
                  if (isOverdueDelivery)
                    AppUI.tag(isVendorRental ? 'RETURN OVERDUE' : 'DELIVERY OVERDUE', Colors.orange, margin: const EdgeInsets.only(left: 6))
                  else if (isDueToday)
                    AppUI.tag(isVendorRental ? 'RETURN TODAY' : 'DUE TODAY', Colors.amber, margin: const EdgeInsets.only(left: 6)),
                ] else if (isSettled) AppUI.tag('PAID', Colors.greenAccent, margin: const EdgeInsets.only(left: 6))
                else AppUI.tag(balance < 0 ? 'REFUND DUE' : 'PAYABLE', balance < 0 ? Colors.green : Colors.redAccent, margin: const EdgeInsets.only(left: 6)),
                SizedBox(
                  width: 32,
                  child: PopupMenuButton<String>(
                    tooltip: 'Options',
                    onSelected: (val) async {
                      if (val == 'call') {
                        await AppUI.callParty(context, phone1: phone, phone2: phone2, partyName: supplierName);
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
                              ? (isReceived ? 'Vendor Rental Bill Preview' : 'Hire-In Order Preview')
                              : (isReceived ? 'Vendor Bill Preview' : 'Purchase Order Preview'),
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
                              ? 'Cancel this vendor rental?'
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
                    itemBuilder: (_) => [
                      if (phone.trim().isNotEmpty || phone2.trim().isNotEmpty)
                        const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.phone_outlined, size: 18, color: Colors.green), SizedBox(width: 8), Text('Call', style: TextStyle(color: Colors.green))])),
                      if (!isCancelled) PopupMenuItem(value: 'edit', child: Row(children: [const Icon(Icons.edit_outlined, size: 18), const SizedBox(width: 8), Text(isVendorRental ? 'Edit Hire-In' : 'Edit PO')])),
                      if (!isReceived && !isCancelled && onViewPayments != null) AppUI.ledgerMenuItem(context),
                      PopupMenuItem(value: 'pdf', child: Row(children: [Icon(Icons.picture_as_pdf_outlined, size: 18, color: cs.primary), const SizedBox(width: 8), Text(isVendorRental ? (isReceived ? 'Rental Bill PDF' : 'Hire-In PDF') : (isReceived ? 'Vendor Bill PDF' : 'PO PDF'), style: TextStyle(color: cs.primary))])),
                      PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(attachmentCount > 0 ? 'Attachments ($attachmentCount)' : 'Attachments')])),
                      if (!isCancelled) PopupMenuItem(value: 'cancel', child: Row(children: [const Icon(Icons.cancel_outlined, size: 18, color: Colors.orange), const SizedBox(width: 8), Text(isVendorRental ? 'Cancel Hire-In' : 'Cancel PO', style: const TextStyle(color: Colors.orange))])),
                    ],
                    child: const Align(alignment: Alignment.centerRight, child: Icon(Icons.more_vert, size: 20)),
                  ),
                ),
              ],
            ),
            Padding(padding: EdgeInsets.only(top: compact ? 1 : 2), child: Text.rich(TextSpan(style: TextStyle(fontSize: 12.5, color: Theme.of(context).textTheme.bodySmall?.color), children: [
              TextSpan(text: poNum, style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
              if (billNum.isNotEmpty) TextSpan(text: ' ref $billNum', style: const TextStyle(fontWeight: FontWeight.w400, fontStyle: FontStyle.italic, fontSize: 11.5)),
            ]))),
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
                    : 'Est. Hire: ${formatMoney(eff.grandTotal)}${taxAmount > 0 ? ' (Tax: ${formatMoney(taxAmount)})' : ''}';
                final paidTotal = initialAdvance + laterPaid;
                final advPart = paidTotal > 0
                    ? ' • Adv: ${formatMoney(paidTotal)}'
                    : (totalRefunds > 0 ? ' • Refund: ${formatMoney(totalRefunds)}' : '');
                summaryText = '$basePart$advPart';
              } else if (isCancelled) {
                final paidTotal = initialAdvance + laterPaid;
                summaryText = 'Voided / Cancelled${totalRefunds > 0 ? ' • Refund: ${formatMoney(totalRefunds)}' : (paidTotal > 0 ? ' • Paid: ${formatMoney(paidTotal)}' : '')}';
              } else {
                final paidTotal = initialAdvance + laterPaid;
                final parts = <String>[
                  '${isVendorRental ? 'Hire' : 'Billed'}: ${formatMoney(subtotal)}',
                  if (penalty > 0) 'Pen: +${formatMoney(penalty)}',
                  if (taxAmount > 0) 'Tax: +${formatMoney(taxAmount)}',
                  if (discount > 0) 'Disc: -${formatMoney(discount)}',
                  if (paidTotal > 0) 'Paid: ${formatMoney(paidTotal)}',
                ];
                summaryText = parts.join(' • ');
              }

              return AppUI.orderBreakdownSection(
                context,
                expandable: canExpand,
                isExpanded: _expanded,
                summaryText: summaryText,
                notes: notes,
                hasNoteHint: notes.isNotEmpty,
                breakdownChildren: [
                  if (isVendorRental && !isReceived && !isCancelled) ...[
                    AppUI.finRow('Estimated Hire:', formatMoney(eff.grandTotal), bold: true),
                    if (taxAmount > 0) AppUI.finRow('Includes Est. Tax:', formatMoney(taxAmount), color: Theme.of(context).textTheme.bodySmall?.color),
                    if (initialAdvance > 0) AppUI.finRow('Advance/Security:', '- ${formatMoney(initialAdvance)}'),
                    if (laterPaid > 0) AppUI.finRow('Payment(s):', '- ${formatMoney(laterPaid)}'),
                    if (totalRefunds > 0) AppUI.finRow('Refund(s) Rcvd:', '+ ${formatMoney(totalRefunds)}', color: Colors.orange),
                  ] else ...[
                    AppUI.finRow(isVendorRental ? 'Hire Subtotal:' : 'Total Billed:', formatMoney(subtotal), strike: isCancelled),
                    if (penalty > 0) AppUI.finRow('Penalty:', '+ ${formatMoney(penalty)}', color: Colors.redAccent),
                    if (taxAmount > 0) AppUI.finRow('Total Tax:', '+ ${formatMoney(taxAmount)}'),
                    if (discount > 0) AppUI.finRow('Deduction / Discount:', '- ${formatMoney(discount)}'),
                    if (roundOff < -0.005) AppUI.finRow('Underpayment Adj.:', '- ${formatMoney(-roundOff)}', color: Colors.orange),
                    if (roundOff > 0.005) AppUI.finRow('Overpayment Adj.:', '+ ${formatMoney(roundOff)}', color: Colors.teal),
                    if (initialAdvance > 0) AppUI.finRow('Advance/Security:', '- ${formatMoney(initialAdvance)}'),
                    if (laterPaid > 0) AppUI.finRow('Payment(s):', '- ${formatMoney(laterPaid)}'),
                    if (totalRefunds > 0) AppUI.finRow('Refund(s) Rcvd:', '+ ${formatMoney(totalRefunds)}', color: Colors.orange),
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
                            ? 'Refund Pending: ${formatMoney(balance, absolute: true)}'
                            : 'VOIDED / CANCELLED')
                        : (!isReceived
                            ? 'Current Balance: ${formatMoney(balance)}'
                            : (isSettled ? 'Settled: Balance Cleared' : 'Final Balance: ${formatMoney(balance)}')),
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
                    Text(o, style: TextStyle(color: cs.onSurface, fontWeight: value == o ? FontWeight.w600 : FontWeight.w400)),
                  ],
                ),
              ))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final hasActions = controller.text.isNotEmpty ||
        (filterOptions != null && filterValue != null && onFilterChanged != null) ||
        (sortOptions != null && sortValue != null && onSortChanged != null);
    return Padding(
      padding: padding ?? EdgeInsets.fromLTRB(s.isCompact ? 10 : 12, s.isCompact ? 8 : 12, s.isCompact ? 10 : 12, 0),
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
                      IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: 'Clear', onPressed: onClear),
                    if (filterOptions != null && filterValue != null && onFilterChanged != null)
                      _menuButton(
                        context: context,
                        icon: Icons.filter_alt,
                        tooltip: 'Filter',
                        value: filterValue!,
                        options: filterOptions!,
                        onSelected: onFilterChanged!,
                      ),
                    if (sortOptions != null && sortValue != null && onSortChanged != null)
                      _menuButton(
                        context: context,
                        icon: Icons.filter_list,
                        tooltip: 'Sort by',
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

    final title = isVendor
        ? (isRefund ? 'Record Vendor Refund' : 'Record Vendor Payment')
        : (isRefund ? 'Record Refund' : 'Record Payment');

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
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Total exceeds balance.')));
        }
        throw Exception('Validation Error');
      }
      if (amt <= 0.0001 && disc <= 0.0001) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount or discount.')));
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
                ? 'Vendor refund recorded'
                : (excessOverpay > 0.01
                    ? 'Overpayment recorded — Refund Due: ${formatMoney(excessOverpay)}'
                    : (isFull ? 'Vendor bill settled fully' : 'Partial vendor payment recorded'));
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
                ? (isVendor ? 'Refund Due from Vendor: ${formatMoney(absBal)}' : 'Refund Due: ${formatMoney(absBal)}')
                : (isVendor ? 'Amount Due to Vendor: ${formatMoney(absBal)}' : 'Total Remaining: ${formatMoney(absBal)}'),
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
              title: const Text('Write off Bad Debt', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Customer defaulted.'),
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
              decoration: AppUI.inputDecoration(isVendor ? 'Vendor Discount / Allowance' : 'Discount'),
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
    final rows = <Map<String, dynamic>>[];
    for (final d in openDocs) {
      if (isVendor) {
        final po = d as Map<String, dynamic>;
        if ((po['isCancelled'] as int? ?? 0) == 1) continue;
        final bal = DatabaseHelper.poBalance(po);
        if (bal <= 0.01) continue;
        rows.add({
          'poId': po['id'] as int,
          'docLabel': (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-#${po['id']}',
          'docDate': po['orderDate'] as String? ?? '',
          'bal': bal,
          'selected': false,
          'ctrl': TextEditingController(text: '0.00'),
        });
      } else {
        final g = d as RentalGroup;
        if (g.isCancelled || g.isSettled || !g.isFullyReturned || g.balance <= 0.01) continue;
        final label = g.invoiceNumber.isNotEmpty
            ? g.invoiceNumber
            : (g.proformaNumber.isNotEmpty ? g.proformaNumber : 'ORD-${g.orderId ?? g.items.first['id']}');
        rows.add({
          'firstId': g.items.first['id'] as int,
          'allIds': g.items.map((i) => i['id'] as int).toList(),
          'docLabel': label,
          'docDate': g.checkoutDate,
          'bal': g.balance,
          'selected': false,
          'ctrl': TextEditingController(text: '0.00'),
        });
      }
    }

    if (rows.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No open payable balances found for this party.')));
      }
      return;
    }

    // Oldest-first FIFO ordering
    rows.sort((a, b) => (a['docDate'] as String).compareTo(b['docDate'] as String));

    final double totalDue = rows.fold(0.0, (s, r) => s + (r['bal'] as double));
    final double tol = appSettingsNotifier.paymentTolerance;
    final lumpC = TextEditingController();
    final refC = TextEditingController();
    final methodOptions = availablePaymentMethods();
    String method = methodOptions.first;
    DateTime payDate = DateTime.now();
    bool autoClearTolerance = true;
    bool lumpManuallyEdited = false;
    final stagedAttachments = <({String name, Uint8List bytes})>[];

    int selectedCount() => rows.where((r) => r['selected'] as bool).length;
    double selectedTotalDue() => rows.where((r) => r['selected'] as bool).fold(0.0, (s, r) => s + (r['bal'] as double));
    double selectedAllocatedSum() => rows.where((r) => r['selected'] as bool).fold(
          0.0,
          (s, r) => s + (double.tryParse((r['ctrl'] as TextEditingController).text.trim()) ?? 0.0),
        );

    void applyFifoToSelected(double lump) {
      double rem = lump < 0 ? 0.0 : lump;
      final selectedIndices = <int>[];
      for (int i = 0; i < rows.length; i++) {
        if (rows[i]['selected'] as bool) {
          selectedIndices.add(i);
        } else {
          (rows[i]['ctrl'] as TextEditingController).text = '0.00';
        }
      }
      for (int k = 0; k < selectedIndices.length; k++) {
        final r = rows[selectedIndices[k]];
        final ctrl = r['ctrl'] as TextEditingController;
        final bal = r['bal'] as double;
        final isLastSelected = k == selectedIndices.length - 1;
        final double alloc = isLastSelected ? rem : (rem >= bal ? bal : rem);
        ctrl.text = alloc > 0.0001 ? alloc.toStringAsFixed(2) : '0.00';
        rem = (rem - alloc).clamp(0.0, double.infinity);
      }
    }

    void toggleRow(int idx, bool checked) {
      rows[idx]['selected'] = checked;
      final ctrl = rows[idx]['ctrl'] as TextEditingController;
      if (!checked) {
        ctrl.text = '0.00';
      }
      if (lumpManuallyEdited) {
        final typed = double.tryParse(lumpC.text.trim()) ?? 0.0;
        applyFifoToSelected(typed);
      } else {
        if (checked) {
          ctrl.text = (rows[idx]['bal'] as double).toStringAsFixed(2);
        }
        final sum = selectedAllocatedSum();
        lumpC.text = selectedCount() == 0 ? '' : sum.toStringAsFixed(2);
      }
    }

    void toggleSelectAll(bool selectAll) {
      for (final r in rows) {
        r['selected'] = selectAll;
        final ctrl = r['ctrl'] as TextEditingController;
        if (!selectAll) {
          ctrl.text = '0.00';
        } else if (!lumpManuallyEdited) {
          ctrl.text = (r['bal'] as double).toStringAsFixed(2);
        }
      }
      if (lumpManuallyEdited) {
        final typed = double.tryParse(lumpC.text.trim()) ?? 0.0;
        applyFifoToSelected(typed);
      } else {
        final sum = selectedAllocatedSum();
        lumpC.text = selectAll ? sum.toStringAsFixed(2) : '';
      }
    }

    ({int? tailIdx, double signedDiff}) findToleranceTarget() {
      if (tol <= 0) return (tailIdx: null, signedDiff: 0.0);
      int? candidateIdx;
      double candidateDiff = 0.0;
      for (int i = 0; i < rows.length; i++) {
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
            final selDue = selectedTotalDue();
            final allSelected = selCount == rows.length;
            final typedLump = double.tryParse(lumpC.text.trim()) ?? 0.0;
            double totalPaid = 0.0;
            double totalExcessOverpay = 0.0;
            int settledCount = 0;
            for (int i = 0; i < rows.length; i++) {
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
            final bool hasMismatch = lumpManuallyEdited && selCount > 0 && allocDiff.abs() > 0.01;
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
                                    isVendor ? 'Bulk Pay Vendor (A/P)' : 'Bulk Settle Customer (A/R)',
                                    style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    partyName,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Theme.of(ctx).textTheme.bodyMedium?.color),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${rows.length} open ${isVendor ? 'POs' : 'invoices'}  •  Total Due: ${formatMoney(totalDue)}',
                                    style: kTabularStyle.copyWith(fontSize: 12.5, color: isVendor ? Colors.redAccent : Colors.green, fontWeight: FontWeight.w700),
                                  ),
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
                                    if (selectedCount() == 0) return 'Tick at least one ${isVendor ? 'PO' : 'invoice'} below';
                                    final val = double.tryParse((v ?? '').trim());
                                    if (val == null || val <= 0) return 'Enter amount > 0';
                                    if (lumpManuallyEdited && (val - selectedAllocatedSum()).abs() > 0.01) {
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
                                            lumpC.text = totalPaid > 0.0001 ? totalPaid.toStringAsFixed(2) : '';
                                            setSt(() {});
                                          },
                                          child: const Text('Sync Lump-Sum', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                    ),
                                  ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Select ${isVendor ? 'POs' : 'Invoices'} ($selCount/${rows.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                    Text('$settledCount/${rows.length} full', style: TextStyle(fontSize: 11.5, color: cs.primary, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                if (selCount == 0)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                                    child: Text(
                                      typedLump > 0.0001
                                          ? 'Tick the ${isVendor ? 'POs' : 'invoices'} below to allocate ${formatMoney(typedLump)}.'
                                          : 'Tick one or more ${isVendor ? 'POs' : 'invoices'} below and adjust amounts if partial/overpaid.',
                                      style: TextStyle(fontSize: 11.5, color: cs.primary, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                for (int i = 0; i < rows.length; i++)
                                  Builder(builder: (_) {
                                    final r = rows[i];
                                    final isSel = r['selected'] as bool;
                                    final bal = r['bal'] as double;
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
                                                    '${DatabaseHelper.formatDateString(r['docDate'] as String)}  •  Due ${formatMoney(bal)}',
                                                    style: kTabularStyle.copyWith(fontSize: 11.5, color: Theme.of(ctx).textTheme.bodySmall?.color),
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
                                                if (!lumpManuallyEdited) {
                                                  final sum = selectedAllocatedSum();
                                                  lumpC.text = selectedCount() == 0 ? '' : sum.toStringAsFixed(2);
                                                }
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
                        if (selCount > 0) AppUI.finRow('Selected Due:', formatMoney(selDue)),
                        AppUI.finRow('Total Allocated:', formatMoney(totalPaid), bold: true, color: cs.primary),
                        if (autoClearTolerance && tolTarget.tailIdx != null)
                          AppUI.finRow(
                            tolTarget.signedDiff > 0 ? 'Overpayment Adj.:' : 'Underpayment Adj.:',
                            tolTarget.signedDiff > 0 ? '+ ${formatMoney(tolTarget.signedDiff)}' : '- ${formatMoney(-tolTarget.signedDiff)}',
                            color: tolTarget.signedDiff > 0 ? Colors.teal : Colors.orange,
                          ),
                        if (totalExcessOverpay > 0.01)
                          AppUI.finRow('Excess (Refund Due):', formatMoney(totalExcessOverpay), color: Colors.orange),
                        SizedBox(height: s.gapSm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                Navigator.pop(bCtx);
                              },
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.check_circle_outline, size: 18),
                              label: const Text('Save'),
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;
                                if (selectedCount() == 0) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tick at least one ${isVendor ? 'PO' : 'invoice'} to settle.')));
                                  }
                                  return;
                                }
                                final allocations = <Map<String, dynamic>>[];
                                double sumCash = 0.0;
                                final tolT = findToleranceTarget();

                                for (int i = 0; i < rows.length; i++) {
                                  final r = rows[i];
                                  if (!(r['selected'] as bool)) continue;
                                  final bal = r['bal'] as double;
                                  final paid = double.tryParse((r['ctrl'] as TextEditingController).text.trim()) ?? 0.0;
                                  if (paid < 0) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Invalid amount for ${r['docLabel']}.')));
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

                                if (sumCash <= 0.0001 || allocations.isEmpty) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a payment amount > 0 on ticked items.')));
                                  }
                                  return;
                                }

                                if (lumpManuallyEdited) {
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

                                final isoDt = DatabaseHelper.isoDate(payDate);
                                final refNo = refC.text.trim();
                                final result = isVendor
                                    ? await DatabaseHelper.recordBulkPOPayment(allocations: allocations, method: method, paidAt: isoDt, referenceNo: refNo)
                                    : await DatabaseHelper.recordBulkOrderPayment(allocations: allocations, paymentMethod: method, paidAt: isoDt, referenceNo: refNo);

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
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Batch ${result.batchId} saved (${allocations.length} ${isVendor ? 'POs' : 'invoices'} updated$attSuffix).')),
                                  );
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
                              Text(isSale ? 'Deliver Sales Order' : 'Equipment Return', style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(g.contractor, style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Close',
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
                        (value: 'Full', label: isSale ? 'Full Delivery' : 'Full Return', icon: Icons.done_all, activeColor: null, tooltip: null),
                        (value: 'Partial', label: isSale ? 'Partial Delivery' : 'Partial Return', icon: Icons.pie_chart_outline, activeColor: null, tooltip: null),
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
                                docLabel: 'Invoice # (Auto)',
                                docPreview: invPreview,
                                refLabel: 'Cust. PO / Ref',
                                refController: custRefC,
                              ),
                              SizedBox(height: s.gapSm),
                            ],
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text('${isSale ? 'Delivery Date' : 'Return Date'}: ${DatabaseHelper.formatDateFromDt(retDt)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                                        if (isSale)
                                          AppUI.buildTextField(
                                            controller: goodC[r['id']]!,
                                            label: 'Deliver Qty',
                                            type: TextInputType.number,
                                          )
                                        else
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: goodC[r['id']]!,
                                                  label: 'Good Qty',
                                                  type: TextInputType.number,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: lostC[r['id']]!,
                                                  label: 'Lost Qty',
                                                  type: TextInputType.number,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: AppUI.buildTextField(
                                                  controller: penC[r['id']]!,
                                                  label: 'Penalty (${appSettingsNotifier.currencySymbol})',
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
                        onPressed: () async {
                          final refText = g.orderId != null ? custRefC.text.trim() : null;
                          if (returnMode == 'Full') {
                            await DatabaseHelper.returnOrderGroup(activeItems, DatabaseHelper.isoDate(retDt), customerRefNo: refText);
                            FocusManager.instance.primaryFocus?.unfocus();
                            if (bCtx.mounted) Navigator.pop(bCtx);
                            onSuccess();
                            messenger.showSnackBar(SnackBar(content: Text(isSale
                                ? (g.balance > 0 ? 'Items delivered & Invoice issued. Balance sent to Ledger.' : 'Items delivered & Invoice issued.')
                                : (g.balance > 0 ? 'Items returned. Balance sent to Ledger.' : 'All items returned successfully.'))));
                          } else {
                            final returns = <Map<String, dynamic>>[];
                            for (final r in activeItems) {
                              final id = r['id'] as int;
                              final goodTxt = goodC[id]!.text.trim();
                              final lostTxt = isSale ? '0' : lostC[id]!.text.trim();
                              final penTxt = isSale ? '0' : penC[id]!.text.trim();
                              final good = goodTxt.isEmpty ? 0 : int.tryParse(goodTxt);
                              final lost = lostTxt.isEmpty ? 0 : int.tryParse(lostTxt);
                              final pen = penTxt.isEmpty ? 0.0 : double.tryParse(penTxt);
                              if (good == null || lost == null || pen == null || good < 0 || lost < 0 || pen < 0) {
                                messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Delivery quantity must be a valid non-negative number.' : 'Quantities and penalty must be valid non-negative numbers.')));
                                return;
                              }
                              if (good + lost > (r['qty'] as int)) {
                                messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Cannot deliver > ordered for ${r['itemName']}' : 'Cannot return > rented for ${r['itemName']}')));
                                return;
                              }
                              if (good + lost > 0) {
                                returns.add({'rental': r, 'goodQty': good, 'damagedQty': lost, 'penalty': pen});
                              } else if (pen > 0) {
                                messenger.showSnackBar(const SnackBar(content: Text('Must return >= 1 item to apply penalty.')));
                                return;
                              }
                            }
                            if (returns.isEmpty) {
                              messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Enter at least 1 quantity to deliver.' : 'Enter at least 1 quantity to return.')));
                              return;
                            }
                            try {
                              await DatabaseHelper.returnMultiplePartial(returns, DatabaseHelper.isoDate(retDt), customerRefNo: refText);
                              FocusManager.instance.primaryFocus?.unfocus();
                              if (bCtx.mounted) Navigator.pop(bCtx);
                              onSuccess();
                              messenger.showSnackBar(SnackBar(content: Text(isSale ? 'Partial delivery recorded successfully.' : 'Partial return recorded successfully.')));
                            } catch (e) {
                              messenger.showSnackBar(SnackBar(content: Text('${isSale ? 'Delivery' : 'Return'} failed: $e')));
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
                              Text('Return to Vendor', style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(po['supplierName'] as String? ?? 'Vendor', style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), tooltip: 'Close', onPressed: () => Navigator.pop(bCtx)),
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
                              docLabel: 'Hire Ref No.',
                              docPreview: (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-${po['id']}',
                              refLabel: 'Vendor Bill No.',
                              refController: billNumC,
                            ),
                            SizedBox(height: s.gapSm),
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text('Return Date: ${DatabaseHelper.formatDateFromDt(retDt)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                                    decoration: AppUI.inputDecoration('Penalty Fee ($curr)', i: Icons.warning_amber_outlined),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (_) => setSt(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: discC,
                                    decoration: AppUI.inputDecoration('Discount ($curr)', i: Icons.discount_outlined),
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
                                AppUI.finRow('Hire Subtotal:', formatMoney(sumBase)),
                                if (sumTax > 0) AppUI.finRow('Tax (${isInclusive ? 'Incl.' : 'Excl.'}):', '+ ${formatMoney(sumTax)}'),
                                if (existingPenalty + newPen > 0) AppUI.finRow('Penalty:', '+ ${formatMoney(existingPenalty + newPen)}', color: Colors.redAccent),
                                if (existingDiscount + newDisc > 0) AppUI.finRow('Discount:', '- ${formatMoney(existingDiscount + newDisc)}'),
                                AppUI.finRow('FINAL TOTAL:', formatMoney(finalTotal), bold: true),
                                if (amountPaid > 0) AppUI.finRow('Advance/Paid:', '- ${formatMoney(amountPaid)}'),
                                AppUI.finRow(balance < 0 ? 'Refund Due:' : 'Balance Due:', formatMoney(balance, absolute: true), bold: true, color: balance > 0 ? Colors.redAccent : Colors.green),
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
                        label: const Text('Confirm Vendor Return'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                        onPressed: () async {
                          final penTxt = penC.text.trim();
                          final discTxt = discC.text.trim();
                          final pen = penTxt.isEmpty ? 0.0 : double.tryParse(penTxt);
                          final disc = discTxt.isEmpty ? 0.0 : double.tryParse(discTxt);
                          if (pen == null || disc == null || pen < 0 || disc < 0) {
                            messenger.showSnackBar(const SnackBar(content: Text('Penalty and discount must be valid non-negative numbers.')));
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
                            messenger.showSnackBar(const SnackBar(content: Text('Vendor rental returned & bill finalized!')));
                          } catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text('Return failed: $e')));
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
                              Text('Equipment Receipt', style: TextStyle(fontSize: s.isCompact ? 16 : 18, fontWeight: FontWeight.bold)),
                              Text(po['supplierName'] as String? ?? 'Vendor', style: TextStyle(fontSize: 12, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                            ],
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.close), tooltip: 'Close', onPressed: () => Navigator.pop(bCtx)),
                      ],
                    ),
                    const Divider(),
                    SizedBox(height: s.gapSm),
                    AppUI.pillToggle<String>(
                      bCtx,
                      selected: receiveMode,
                      expand: true,
                      onChanged: (val) => setSt(() => receiveMode = val),
                      options: const [
                        (value: 'Full', label: 'Full Receipt', icon: Icons.done_all, activeColor: null, tooltip: null),
                        (value: 'Partial', label: 'Partial Receipt', icon: Icons.pie_chart_outline, activeColor: null, tooltip: null),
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
                              docLabel: 'PO Number',
                              docPreview: (po['poNumber'] as String? ?? '').isNotEmpty ? po['poNumber'] as String : 'PO-${po['id']}',
                              refLabel: 'Vendor Bill No.',
                              refController: billNumC,
                            ),
                            SizedBox(height: s.gapSm),
                            Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                dense: true,
                                title: Text('Received Date: ${DatabaseHelper.formatDateFromDt(recDt)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                        label: Text(receiveMode == 'Full' ? 'Confirm Full Receipt' : 'Confirm Partial Receipt'),
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                        onPressed: () async {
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
                                messenger.showSnackBar(const SnackBar(content: Text('Quantities and deduction cannot be negative.')));
                                return;
                              }
                              if (accepted + damaged > rem) {
                                messenger.showSnackBar(SnackBar(content: Text('Cannot accept + reject > $rem for ${item['itemName']}')));
                                return;
                              }
                              if (accepted + damaged > 0) {
                                receipts.add({'item': item, 'acceptedQty': accepted, 'damagedQty': damaged, 'deduction': deduct});
                              } else if (deduct > 0) {
                                messenger.showSnackBar(const SnackBar(content: Text('Must accept or reject >= 1 item to apply deduction.')));
                                return;
                              }
                            }
                          }

                          if (receipts.isEmpty) {
                            messenger.showSnackBar(const SnackBar(content: Text('Enter at least 1 accepted or rejected quantity.')));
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
                            messenger.showSnackBar(const SnackBar(content: Text('Equipment receipt recorded! Stock updated.')));
                          } catch (e) {
                            messenger.showSnackBar(SnackBar(content: Text('Receipt failed: $e')));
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot edit a cancelled/voided order.')));
      return;
    }
    if (g.orderId != null && g.invoiceNumber.isNotEmpty && !appSettingsNotifier.allowFinalInvoiceEditing) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot edit: A final invoice has already been issued. Enable "Allow Invoice Editing" in Settings.')));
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
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
            rethrow;
          }
        }, children: [
          StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, children: [
            if (g.isGroup) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('Editing shared details for ${g.items.length} records.', style: const TextStyle(fontSize: 12, color: Colors.grey))),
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
            AppUI.buildTextField(controller: noteC, label: 'Notes', maxLines: 2),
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot edit a cancelled/voided ${isVendorRental ? 'hire-in' : 'PO'}.')));
      return;
    }
    final isReceivedBill = (po['isReceived'] as int? ?? 1) == 1;
    if (isReceivedBill && !appSettingsNotifier.allowFinalInvoiceEditing) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot edit: ${isVendorRental ? 'Vendor Rental Bill has already been finalized' : 'Vendor Bill has already been received'}. Enable "Allow Invoice Editing" in Settings.')));
      return;
    }

    final poId = po['id'] as int;
    final db = await DatabaseHelper.getDatabase();
    await DatabaseHelper._ensureVendorPaymentLogsTableExists(db);
    final firstVLog = (await db.query('vendor_payment_logs', columns: ['method'], where: 'poId = ?', whereArgs: [poId], orderBy: 'id ASC', limit: 1)).firstOrNull;
    if (!context.mounted) return;

    final initialPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final isNegativePaid = initialPaid < -0.0001;
    final existingTermDays = po['paymentTermDays'] as int?;
    String termPreset = AppUI.paymentTermPresetFor(existingTermDays);
    final customTermC = TextEditingController(text: (termPreset == 'Custom' && existingTermDays != null) ? existingTermDays.toString() : '');
    final billNumC = TextEditingController(text: po['billNumber'] as String? ?? '');
    final advC = TextEditingController(text: initialPaid.abs() > 0.0001 ? initialPaid.toStringAsFixed(2) : '');
    final noteC = TextEditingController(text: po['notes'] as String? ?? '');
    final recordedMeth = firstVLog?['method'] as String?;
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
          final db = await DatabaseHelper.getDatabase();
          final newAmountPaid = isNegativePaid ? initialPaid : (double.tryParse(advC.text.trim()) ?? 0.0);
          final newTermDays = isReceivedBill ? AppUI.resolvePaymentTermDays(termPreset, customTermC) : null;
          await db.transaction((txn) async {
            final freshPo = (await txn.query('purchase_orders', columns: ['isReceived', 'isCancelled', 'receivedDate'], where: 'id = ?', whereArgs: [poId])).firstOrNull;
            if (freshPo != null && (freshPo['isCancelled'] as int? ?? 0) == 1) {
              throw Exception('Cannot edit a cancelled/voided ${isVendorRental ? 'hire-in' : 'PO'}.');
            }
            if (freshPo != null && (freshPo['isReceived'] as int? ?? 1) == 1 && !appSettingsNotifier.allowFinalInvoiceEditing) {
              throw Exception('Cannot edit: Vendor Bill has already been finalized. Change the lock setting in Settings.');
            }

            await DatabaseHelper._ensureVendorPaymentLogsTableExists(txn);
            final logs = await txn.query('vendor_payment_logs', where: 'poId = ?', whereArgs: [poId], orderBy: 'id ASC');
            final laterSum = logs.length > 1
                ? logs.skip(1).fold<double>(0.0, (s, l) => s + ((l['amount'] as num?)?.toDouble() ?? 0.0))
                : 0.0;
            final firstTarget = newAmountPaid - laterSum;
            if (logs.length > 1 && laterSum > 0.0001 && firstTarget < -0.0001) {
              throw Exception('Advance/Paid cannot be less than subsequent recorded payments (${formatMoney(laterSum)}). Delete later payment logs first.');
            }

            final poUpdates = <String, dynamic>{
              'billNumber': billNumC.text.trim(),
              'orderDate': DatabaseHelper.isoDate(dt),
              'expectedDeliveryDate': expDt != null ? DatabaseHelper.isoDate(expDt!) : '',
              'notes': noteC.text.trim(),
              'amountPaid': newAmountPaid,
            };
            if (isReceivedBill) {
              final recDateStr = (freshPo?['receivedDate'] as String? ?? po['receivedDate'] as String? ?? '').trim();
              final baseIso = recDateStr.isNotEmpty ? recDateStr : DatabaseHelper.isoDate(dt);
              poUpdates['paymentTermDays'] = (newTermDays != null && newTermDays >= 0) ? newTermDays : null;
              poUpdates['dueDate'] = DatabaseHelper.computeDueDate(baseIso, newTermDays);
            }
            await txn.update('purchase_orders', poUpdates, where: 'id = ?', whereArgs: [poId]);

            if (logs.isNotEmpty) {
              final firstLogId = logs.first['id'] as int;
              final firstDisc = (logs.first['discount'] as num?)?.toDouble() ?? 0.0;
              if (firstTarget.abs() < 0.0001 && firstDisc <= 0.0001) {
                await txn.delete('vendor_payment_logs', where: 'id = ?', whereArgs: [firstLogId]);
              } else {
                await txn.update('vendor_payment_logs', {'amount': firstTarget, 'method': meth}, where: 'id = ?', whereArgs: [firstLogId]);
              }
            } else if (newAmountPaid.abs() > 0.0001) {
              await txn.insert('vendor_payment_logs', {
                'poId': poId,
                'amount': newAmountPaid,
                'method': meth,
                'paidAt': DatabaseHelper.isoDate(dt),
              });
            }
          });
          onSuccess();
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
          rethrow;
        }
      },
      children: [
        StatefulBuilder(builder: (ctx, setSt) => Column(mainAxisSize: MainAxisSize.min, children: [
          AppUI.buildTextField(controller: billNumC, label: 'Vendor Bill / Invoice #'),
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
          AppUI.buildTextField(controller: noteC, label: 'Notes', maxLines: 2),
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

  const SearchablePickerSheet({super.key, required this.title, required this.items, required this.filter, required this.itemBuilder});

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
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 18), tooltip: 'Clear', onPressed: () { _searchCtrl.clear(); _filter(''); }) : null,
            ),
            onChanged: _filter,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filtered.isEmpty
                ? const Center(child: Text('No results found.'))
                : Scrollbar(
                    child: ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: _filtered.length,
                      itemBuilder: (context, index) {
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

  void dispose() {
    qtyC.dispose();
    priceC.dispose();
    taxRateC.dispose();
  }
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
                            final lostTxt = lost > 0 ? ' (Lost: $lost)' : '';
                            return ListTile(
                              leading: const Icon(Icons.inventory_2_outlined),
                              title: Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('Stock: $total$lostTxt | Avail: $avail | $bu$priceHint$itemTax'),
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
                      decoration: inputDecoration('Qty'),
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
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.75,
        child: SearchablePickerSheet<T>(title: title, items: items, filter: filter, itemBuilder: itemBuilder),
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

  static Widget buildTextField({required TextEditingController controller, required String label, IconData? icon, TextInputType? type, String? prefix, int maxLines = 1, bool readOnly = false, Widget? suffixIcon, String? helperText, String? Function(String?)? validator}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(controller: controller, decoration: inputDecoration(label, i: icon, p: prefix, suffixIcon: suffixIcon, helperText: helperText), keyboardType: type, maxLines: maxLines, readOnly: readOnly, validator: validator),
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
  }) {
    final fdroid = isFdroid ?? kIsFdroidBuild;
    final preferredApk = fdroid ? null : AppUpdateService.pickPreferredApk(latest.apkAssets);
    return showInfoDialog(
      context,
      title: 'Update Available: v${latest.version}',
      icon: Icons.system_update_alt_rounded,
      closeLabel: 'Later',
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
                style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
              ),
              if (preferredApk != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Recommended package: ${preferredApk.name}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
        if (!fdroid)
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await launchUrl(Uri.parse(latest.releaseUrl), mode: LaunchMode.externalApplication);
            },
            child: const Text('View Release'),
          ),
        if (preferredApk != null)
          ElevatedButton.icon(
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text('Download APK'),
            onPressed: () async {
              Navigator.pop(context);
              await launchUrl(Uri.parse(preferredApk.url), mode: LaunchMode.externalApplication);
            },
          ),
      ],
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
        Expanded(child: Text(label, style: TextStyle(fontSize: fontSize, fontWeight: bold ? FontWeight.bold : FontWeight.normal))),
        const SizedBox(width: 8),
        Text(
          value,
          style: kTabularStyle.copyWith(
            fontSize: fontSize,
            color: color,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            decoration: strike ? TextDecoration.lineThrough : null,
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
                    child: Text('Note: $notes', style: TextStyle(color: bodySmallColor, fontSize: 12)),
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
                              'BREAKDOWN',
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
                                  'Tap to hide',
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
                      '$summaryText${hasNoteHint ? ' • Note' : ''}',
                      style: kTabularStyle.copyWith(fontSize: 11.5, color: bodySmallColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Breakdown', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.primary)),
                  Icon(Icons.keyboard_arrow_down, size: 16, color: cs.primary),
                ],
              ),
            ),
    );
  }

  static Widget transactionItemRow(
    BuildContext context, {
    required String label,
    required bool isDone,
    bool isCancelled = false,
    String? trailingAmount,
    String? doneDateText,
  }) {
    final compact = AppProvider.of(context).isCompact;
    final muted = isCancelled || isDone;
    final strike = isCancelled ? TextDecoration.lineThrough : null;
    final mutedColor = Theme.of(context).colorScheme.onSurfaceVariant;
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
          if (trailingAmount != null || (isDone && !isCancelled && doneDateText != null && doneDateText.isNotEmpty))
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
                if (isDone && !isCancelled && doneDateText != null && doneDateText.isNotEmpty)
                  Text(doneDateText, style: const TextStyle(color: Colors.green, fontSize: 11)),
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
    VoidCallback? onDone,
  }) {
    final s = appSettingsNotifier;
    final cs = Theme.of(context).colorScheme;
    final title = isVendor ? 'New Vendor Order' : 'New Customer Order';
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
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCustomerOrderScreen(orderMode: 'rental'))).then((_) => onDone?.call());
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
                    title: const Text('Direct Sale', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Sell items outright (reserves stock until delivered)', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCustomerOrderScreen(orderMode: 'sale'))).then((_) => onDone?.call());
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
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NewVendorOrderScreen(orderMode: 'purchase'))).then((_) => onDone?.call());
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
                    title: const Text('Rent from Vendor (Hire-In)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text('Sub-rent equipment temporarily (tracks return)', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const NewVendorOrderScreen(orderMode: 'rental'))).then((_) => onDone?.call());
                    },
                  ),
                ),
              ],
            ],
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
                        const Text('Transaction Ledger View', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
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
                  title: const Text('Payment History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('View payment receipts & recorded logs', style: TextStyle(fontSize: 11.5)),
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
                  title: const Text('Outstanding Ledger', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Check unpaid balance & line item debits', style: TextStyle(fontSize: 11.5)),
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
              maxPageWidth: is57mm ? 340 : null,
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
    required String dateText,
    required String amountText,
    Color? amountColor,
    Color? statusColor,
    bool isCancelled = false,
    int attachmentCount = 0,
    required VoidCallback onPdf,
    required VoidCallback onShare,
    required VoidCallback onAttachments,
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
                  Text(
                    partyName,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: docNumber,
                                style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary),
                              ),
                              if (refNumber.isNotEmpty)
                                TextSpan(
                                  text: ' ref $refNumber',
                                  style: const TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.normal, fontSize: 11.5),
                                ),
                            ],
                          ),
                          style: TextStyle(color: bodySmallColor, fontSize: 12.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isCancelled)
                        AppUI.tag('CANCELLED', Colors.redAccent, margin: const EdgeInsets.only(left: 6)),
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.picture_as_pdf_outlined, size: 20, color: cs.primary),
                  tooltip: 'Print/View PDF',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: onPdf,
                ),
                IconButton(
                  icon: Icon(Icons.share_outlined, size: 20, color: cs.secondary),
                  tooltip: 'Share PDF',
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  onPressed: onShare,
                ),
                attachmentIconButton(
                  context,
                  count: attachmentCount,
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                  badgeOffset: 2,
                  onPressed: onAttachments,
                ),
              ],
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
          Text('View Ledger', style: TextStyle(color: c)),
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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Proceed Anyway'),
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
        if (isTax) buildTextField(controller: tC, label: '${DatabaseHelper._taxRegLabel(biz['taxType'])} (Optional)', icon: Icons.badge_outlined),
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
        buildTextField(controller: ntC, label: 'Notes', maxLines: 2),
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved & SHA-256 verified $savedCount file${savedCount == 1 ? '' : 's'}.')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Attachment error: $e')));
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
      SnackBar(content: Text('Verified: ${report['verified']} | Missing: ${report['missing']} | Corrupted: ${report['corrupted']} | Recovered: ${report['recovered']}')),
    );
  }

  Future<void> _deleteAttachment(Map<String, dynamic> att) async {
    final name = att['originalName'] as String? ?? 'Attachment';
    final confirmed = await _confirmDialog(
      context,
      title: 'Delete Attachment',
      message: 'Permanently delete "$name" from this record?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await DatabaseHelper.deleteAttachment(att['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Removed "$name".')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
      _load();
    }
  }

  Future<void> _openPreview(Map<String, dynamic> att) async {
    if (att['valid'] != true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot open: integrity status is ${att['status']}')));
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
                leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Close', onPressed: () => Navigator.pop(dCtx)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share),
                    tooltip: 'Share',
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
                      Text('${_items.length} file${_items.length == 1 ? '' : 's'}  |  Scoped & SHA-256 verified', style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Verify & Recover',
                  icon: const Icon(Icons.verified_user_outlined),
                  onPressed: _busy ? null : _verifyAndRepair,
                ),
                ElevatedButton.icon(
                  onPressed: _busy ? null : _addFiles,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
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

  void _editQuickActions() {
    List<String> currentSelected = List.from(appSettingsNotifier.quickActions);
    AppUI.showFormDialog(
      context,
      title: 'Edit Quick Actions',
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
                label: Text(key),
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
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.error_outline, color: Colors.redAccent, size: 48), const SizedBox(height: 16), Text(_error!), const SizedBox(height: 24), ElevatedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Retry'))]));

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
              Expanded(child: _StatCard(label: 'Total Items', value: '${_stats['items'] ?? 0}', icon: Icons.inventory_2_outlined, color: Colors.blue, onTap: () => widget.onSwitchTab?.call(1))),
              SizedBox(width: s.gapSm),
              Expanded(child: _StatCard(label: 'Active Rental Items', value: '${_stats['activeRentals'] ?? 0}', subtitle: '${_stats['activeOrders'] ?? 0} invoices', icon: Icons.handshake_outlined, color: Colors.orange, onTap: () => widget.onSwitchTab?.call(2))),
            ])),
            SizedBox(height: s.gapSm),
            IntrinsicHeight(child: Row(children: [
              Expanded(child: _StatCard(label: 'Customers', value: '${_stats['customers'] ?? 0}', icon: Icons.people_outline, color: Colors.purple, onTap: () => _nav(const PartiesManagementScreen()))),
              SizedBox(width: s.gapSm),
              Expanded(child: _StatCard(label: 'Returned Items', value: '${_stats['returned'] ?? 0}', subtitle: '${_stats['returnedOrders'] ?? 0} invoices', icon: Icons.check_circle_outline, color: Colors.green, onTap: () => widget.onSwitchTab?.call(3))),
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
                        Text('Receivables (A/R)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 12.5 : 13.5)),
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
                        Text('Payables (A/P)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 12.5 : 13.5)),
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
                Text('Quick Actions', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700)),
                IconButton(icon: Icon(Icons.tune_rounded, size: compact ? 18 : 20, color: cs.primary), tooltip: 'Customize', onPressed: _editQuickActions, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
              ],
            ),
            SizedBox(height: s.gapSm + 2),

            GridView.count(
              crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: s.gapSm, mainAxisSpacing: s.gapSm,
              childAspectRatio: compact ? 1.55 : 1.35,
              children: appSettingsNotifier.quickActions.where((k) => _allActions.containsKey(k)).map((k) {
                final action = _allActions[k] as _QuickAction;
                return _QuickAction(icon: action.icon, label: action.label, onTap: () => _handleQuickAction(k));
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
                          Text('Quick Setup', style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 13.5 : 14.5, color: cs.primary)),
                        ]),
                        TextButton(
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          onPressed: _dismissSetup,
                          child: const Text('Dismiss', style: TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final step in [
                      (done: !_bizNameEmpty, label: '1. Set Business Info, Region & Tax', onTap: () => _nav(const BusinessInfoScreen())),
                      (done: (_stats['items'] ?? 0) > 0, label: '2. Add Inventory Materials', onTap: () => widget.onSwitchTab?.call(1)),
                      (done: (_stats['customers'] ?? 0) > 0, label: '3. Add a Customer & First Rental', onTap: () => _nav(const PartiesManagementScreen())),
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
                Text('Overdue Customer Orders (${_overdueRentals.length})', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700, color: Colors.orange)),
              ]),
              SizedBox(height: s.gapSm),
              ..._overdueRentals.map((r) {
                final isSaleOrder = (r['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
                final expStr = (r['expectedReturnDate'] as String? ?? '').trim();
                final expDt = expStr.isNotEmpty ? DateTime.tryParse(expStr) : null;
                final String subText;
                if (expDt != null) {
                  final now = DateTime.now();
                  final lateDays = DateTime(now.year, now.month, now.day).difference(DateTime(expDt.year, expDt.month, expDt.day)).inDays;
                  subText = '${r['itemCount']} items • ${isSaleOrder ? 'Delivery due' : 'Due'} ${DatabaseHelper.formatDateString(expStr)} ($lateDays d late)';
                } else {
                  subText = '${r['itemCount']} items out since: ${DatabaseHelper.formatDateString(r['checkoutDate'])} (${RentalUtils.calculateChargeDays(r['checkoutDate'] as String?, null, 0)} days)';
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
                Text('Overdue PO Deliveries (${_overduePOs.length})', style: TextStyle(fontSize: compact ? 14.5 : 16, fontWeight: FontWeight.w700, color: Colors.redAccent)),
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
                    subtitle: Text('${isVendorRental ? 'Return due' : 'Expected'} ${DatabaseHelper.formatDateString(expStr)} ($lateDays d late)'),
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

    AppUI.showInfoDialog(
      context,
      title: 'Repair History: ${item['name']}',
      closeLabel: 'Close',
      content: SizedBox(
        width: double.maxFinite,
        child: history.isEmpty
            ? const Padding(padding: EdgeInsets.all(20), child: Text('No repair logs found for this item.'))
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
                    trailing: Text(formatMoney(log['cost'] as double), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent)),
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
                    Expanded(child: Text('${item['name']} — Out / Reserved', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                    IconButton(icon: const Icon(Icons.close, size: 20), tooltip: 'Close', onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                Text('Out: $rented  •  Free: $avail  •  Total: $total', style: TextStyle(fontSize: 12.5, color: Theme.of(ctx).textTheme.bodySmall?.color)),
                const Divider(height: 16),
                if (holders.isEmpty)
                  const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('No active rentals or pending deliveries for this item.')))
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

  Future<void> _showItemDialog({Map<String, dynamic>? item}) async {
    final isEdit    = item != null;
    final editData  = item ?? {};
    final nameC     = TextEditingController(text: (editData['name']     ?? '') as String);
    final totalC    = TextEditingController(text: isEdit ? (editData['total'] ?? '').toString() : '');
    final lostC     = TextEditingController(text: (editData['lostQty'] ?? 0).toString());
    final categoryC = TextEditingController(text: (editData['category'] ?? 'General') as String);
    final notesC    = TextEditingController(text: (editData['notes']    ?? '') as String);

    final priceC    = TextEditingController(text: (editData['purchasePrice'] ?? 0.0).toString());
    final lifeC     = TextEditingController(text: (editData['expectedLifeMonths'] ?? 0).toString());
    final taxRateC  = TextEditingController(text: editData['defaultTaxRate'] != null ? (editData['defaultTaxRate'] as num).toString() : '');
    final taxCodeC  = TextEditingController(text: (editData['taxCode'] ?? '') as String);
    final defRateC  = TextEditingController(text: editData['defaultRentalRate'] != null ? (editData['defaultRentalRate'] as num).toString() : '');
    final defSaleRateC = TextEditingController(text: editData['defaultSalePrice'] != null ? (editData['defaultSalePrice'] as num).toString() : '');
    String billingUnit = ((editData['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
    DateTime pDate  = DateTime.tryParse(editData['purchaseDate'] as String? ?? '') ?? DateTime.now();
    final int existingRented = editData['rented'] as int? ?? 0;
    final bool showLostField = isEdit || ((editData['lostQty'] as int? ?? 0) > 0);

    await AppUI.showFormDialog(context,
      title: isEdit ? 'Edit Material' : 'Add Material',
      onSave: () async {
        final cat = categoryC.text.trim().isEmpty ? 'General' : categoryC.text.trim();
        final args = [nameC.text.trim(), int.parse(totalC.text), cat, notesC.text.trim()];
        final rawDefTax = taxRateC.text.trim().isEmpty ? null : double.tryParse(taxRateC.text.trim());
        final defTax = rawDefTax?.clamp(0.0, 100.0).toDouble();
        final defRate = defRateC.text.trim().isEmpty ? null : double.tryParse(defRateC.text.trim());
        final defSaleRate = defSaleRateC.text.trim().isEmpty ? null : double.tryParse(defSaleRateC.text.trim());
        final tCode = taxCodeC.text.trim();
        final parsedLost = showLostField ? (int.tryParse(lostC.text.trim()) ?? 0) : null;
        final kArgs = {'purchasePrice': (double.tryParse(priceC.text) ?? 0.0).clamp(0.0, double.infinity), 'purchaseDate': DatabaseHelper.isoDate(pDate), 'expectedLifeMonths': (int.tryParse(lifeC.text) ?? 0).clamp(0, 1200)};
        isEdit ? await DatabaseHelper.updateItem(editData['id'], args[0] as String, args[1] as int, args[2] as String, args[3] as String, purchasePrice: kArgs['purchasePrice'] as double, purchaseDate: kArgs['purchaseDate'] as String, expectedLifeMonths: kArgs['expectedLifeMonths'] as int, defaultTaxRate: defTax, taxCode: tCode, billingUnit: billingUnit, defaultRentalRate: defRate, defaultSalePrice: defSaleRate, lostQty: parsedLost)
            : await DatabaseHelper.insertItem(args[0] as String, args[1] as int, args[2] as String, args[3] as String, purchasePrice: kArgs['purchasePrice'] as double, purchaseDate: kArgs['purchaseDate'] as String, expectedLifeMonths: kArgs['expectedLifeMonths'] as int, defaultTaxRate: defTax, taxCode: tCode, billingUnit: billingUnit, defaultRentalRate: defRate, defaultSalePrice: defSaleRate);
        _load();
      },
      children: [
        if (!showLostField)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: AppUI.buildTextField(controller: nameC, label: 'Name *', validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null)),
              const SizedBox(width: 8),
              Expanded(flex: 1, child: AppUI.buildTextField(controller: totalC, label: 'Total Stock *', type: TextInputType.number, validator: (v) { final p = int.tryParse(v?.trim() ?? ''); return (p == null || p < 0) ? 'Invalid' : null; })),
            ],
          )
        else ...[
          AppUI.buildTextField(controller: nameC, label: 'Name *', validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppUI.buildTextField(controller: totalC, label: 'Total Stock *', type: TextInputType.number, validator: (v) { final p = int.tryParse(v?.trim() ?? ''); return (p == null || p < 0) ? 'Invalid' : null; })),
              const SizedBox(width: 8),
              Expanded(child: AppUI.buildTextField(
                controller: lostC,
                label: 'Lost / Damaged',
                type: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final p = int.tryParse(v.trim());
                  if (p == null || p < 0) return 'Invalid';
                  final curTotal = int.tryParse(totalC.text.trim()) ?? 0;
                  final maxLost = (curTotal - existingRented).clamp(0, curTotal);
                  if (p > maxLost) return 'Max $maxLost';
                  return null;
                },
              )),
            ],
          ),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: AppUI.buildTextField(controller: categoryC, label: 'Category')),
            const SizedBox(width: 8),
            Expanded(
              child: StatefulBuilder(builder: (ctx, setSt) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<String>(
                  initialValue: billingUnit,
                  isExpanded: true,
                  decoration: AppUI.inputDecoration('Billing Cycle'),
                  items: const [
                    DropdownMenuItem(value: 'day', child: Text('Per Day', overflow: TextOverflow.ellipsis, maxLines: 1)),
                    DropdownMenuItem(value: 'month', child: Text('Per Month', overflow: TextOverflow.ellipsis, maxLines: 1)),
                  ],
                  onChanged: (v) { if (v != null) setSt(() => billingUnit = v); },
                ),
              )),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppUI.buildTextField(
                controller: defRateC,
                label: 'Rental Rate ($curr)',
                type: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final p = double.tryParse(v.trim());
                  if (p == null || p < 0) return 'Invalid';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppUI.buildTextField(
                controller: defSaleRateC,
                label: 'Sale Rate ($curr)',
                type: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final p = double.tryParse(v.trim());
                  if (p == null || p < 0) return 'Invalid';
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
              label: 'Item Tax %',
              type: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed < 0 || parsed > 100) return '0-100%';
                return null;
              },
            )),
            const SizedBox(width: 8),
            Expanded(child: AppUI.buildTextField(controller: taxCodeC, label: 'HSN / Tax Code')),
          ],
        ),
        AppUI.buildTextField(controller: notesC, label: 'Notes', maxLines: 2),
        const SizedBox(height: 4),
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            initiallyExpanded: isEdit && ((double.tryParse(priceC.text) ?? 0) > 0 || (int.tryParse(lifeC.text) ?? 0) > 0),
            title: const Text('Capital Asset Accounting (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blueGrey)),
            subtitle: const Text('Unit purchase price, expected life & depreciation date', style: TextStyle(fontSize: 11, color: Colors.grey)),
            children: [
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: AppUI.buildTextField(controller: priceC, label: 'Unit Purchase Price ($curr)', type: const TextInputType.numberWithOptions(decimal: true), validator: (v) { if (v == null || v.trim().isEmpty) return null; final p = double.tryParse(v.trim()); return (p == null || p < 0) ? 'Invalid' : null; })),
                  const SizedBox(width: 8),
                  Expanded(child: AppUI.buildTextField(controller: lifeC, label: 'Life (Months)', type: TextInputType.number, validator: (v) { if (v == null || v.trim().isEmpty) return null; final p = int.tryParse(v.trim()); return (p == null || p < 0) ? 'Invalid' : null; })),
                ],
              ),
              StatefulBuilder(builder: (ctx, setSt) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Purchase Date: ${DatabaseHelper.formatDateFromDt(pDate)}', style: const TextStyle(fontSize: 13)),
                trailing: const Icon(Icons.calendar_month, size: 20),
                onTap: () async { final d = await AppUI.pickDateWithCurrentTime(ctx, pDate, lastDate: DateTime.now()); if (d != null) setSt(() => pDate = d); },
              )),
            ],
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([nameC, totalC, lostC, categoryC, notesC, priceC, lifeC, taxRateC, taxCodeC, defRateC, defSaleRateC]);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final compact = s.isCompact;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: Navigator.canPop(context) ? AppBar(title: const Text('Inventory')) : null,
      body: Column(children: [
        _SearchBar(controller: _searchCtrl, hint: 'Search items...', onClear: () { _searchCtrl.clear(); _load(); }, onChanged: _onSearch),
        if (_categories.length > 1)
          SizedBox(height: compact ? 38 : 44, child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 4 : 6),
            scrollDirection: Axis.horizontal, itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, i) { final cat = _categories[i]; return FilterChip(label: Text(cat), selected: cat == _selectedCategory, onSelected: (_) { setState(() => _selectedCategory = cat); _load(); }); },
          )),
        Expanded(child: _items.isEmpty
            ? const Center(child: Text('No items found.\nTap + to add materials.', textAlign: TextAlign.center))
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
                    text: 'Rent ${formatMoney(defRate)}/${isMonthly ? 'mo' : 'd'}',
                    style: kTabularStyle.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                  )
                else if (isMonthly)
                  TextSpan(text: 'Monthly billing', style: TextStyle(color: mutedColor)),
                if (defSale != null && defSale > 0)
                  TextSpan(
                    text: 'Sale ${formatMoney(defSale)}',
                    style: kTabularStyle.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
                  ),
                if (taxStr != null)
                  TextSpan(text: 'Tax $taxStr%', style: kTabularStyle.copyWith(color: mutedColor)),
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
                        '$avail Free',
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
                            '$rented Out',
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
                        '$total Total',
                        style: kTabularStyle.copyWith(fontSize: compact ? 12.5 : 13, color: mutedColor),
                      ),
                      if (lost > 0) ...[
                        Text('•', style: TextStyle(fontSize: 12, color: mutedColor)),
                        Text(
                          '$lost Lost',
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
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(fontSize: compact ? 12 : 12.5, color: mutedColor),
                          children: [
                            for (int idx = 0; idx < rateItems.length; idx++) ...[
                              if (idx > 0) TextSpan(text: '  •  ', style: TextStyle(color: mutedColor)),
                              rateItems[idx],
                            ],
                          ],
                        ),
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
                      if (rented > 0) PopupMenuItem(value: 'holders', child: Row(children: [const Icon(Icons.people_outline, size: 18, color: Colors.orange), const SizedBox(width: 8), Text('Active Renters ($rented)')])),
                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit Details')])),
                      const PopupMenuItem(value: 'repair', child: Row(children: [Icon(Icons.build_circle_outlined, size: 18, color: Colors.blueGrey), SizedBox(width: 8), Text('Log Repair')])),
                      const PopupMenuItem(value: 'history', child: Row(children: [Icon(Icons.history, size: 18, color: Colors.blue), SizedBox(width: 8), Text('Repair History')])),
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
        tooltip: 'Add Item',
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
      showCustomerName: true,
      onReload: _load,
      onEdit: () => _editGroup(g),
      onReturn: () => _handleReturn(g),
      onCancel: !g.isCancelled ? () => _cancel(g) : null,
      onProforma: g.orderId != null ? () => _openProformaPdf(g.orderId!, isSale: g.isSale, docNum: docNum) : null,
      onViewPayments: (g.advance.abs() > 0.01 || g.discount > 0.01 || g.roundOff.abs() > 0.01)
          ? () => AppUI.showLedgerViewPicker(
                context,
                orderId: g.orderId,
                fallbackRentalId: g.orderId == null ? (g.fallbackId ?? (g.items.firstOrNull?['id'] as int?)) : null,
                displayDocNumber: docNum,
                onReturn: _load,
              )
          : null,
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

    return Scaffold(
      appBar: canPop ? AppBar(title: Text(_isScoped ? scopedLabel : 'Active Orders & Rentals')) : null,
      body: Column(children: [
        if (_isScoped) AppUI.scopedBanner(context, 'Showing Active Order for $scopedLabel'),
        if (!_isScoped)
          _SearchBar(
            controller: _searchCtrl,
            hint: 'Search active rentals & sales orders...',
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
            ? Center(child: Text(_isScoped ? 'This order has been completed or closed.' : 'No active rentals or pending deliveries.'))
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
        tooltip: 'New Order',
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
    if (!mounted) return;
    setState(() {
      _groups = history;
      _paymentLogsByGroup = paymentMap;
      _attachmentCounts = attCounts;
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
          hint: 'Search history...',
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
            ? const Center(child: Text('No complete history yet.'))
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
      _taxRateC = TextEditingController(), _taxRegNoC = TextEditingController();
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

  String _taxRegLabel(String type) => DatabaseHelper._taxRegLabel(type, countryCode: _countryCode);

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
        title: const Text('Business Info'),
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
            Text('This info appears on your invoices, quotes, and ledgers.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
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
                          const Text('Business Logo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text('Shown in drawer header, Proforma & Final Invoice PDFs.', style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              ElevatedButton.icon(
                                onPressed: _logoBusy ? null : _pickAndSaveLogo,
                                icon: const Icon(Icons.upload, size: 16),
                                label: Text(_logoBytes == null ? 'Upload Logo' : 'Change'),
                                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10)),
                              ),
                              if (_logoBytes != null)
                                TextButton.icon(
                                  onPressed: _logoBusy ? null : _removeLogo,
                                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                  label: const Text('Remove', style: TextStyle(color: Colors.red)),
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
                              const Expanded(
                                child: Text(
                                  'Account Documents & Certificates',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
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
                            'Registration certificates, tax filings, bank letters, or QR files (SHA-256 verified).',
                            style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _openAccountAttachments,
                            icon: const Icon(Icons.attach_file, size: 16),
                            label: Text(_accountAttachmentCount > 0 ? 'Manage Documents ($_accountAttachmentCount)' : 'Attach Document'),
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
            TextFormField(controller: _nameC, decoration: AppUI.inputDecoration('Business Name *', i: Icons.business),
                validator: (v) => v==null||v.trim().isEmpty ? 'Business Name is required' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextFormField(controller: _phoneC,  decoration: AppUI.inputDecoration('Primary Phone', i: Icons.phone), keyboardType: TextInputType.phone)),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _phone2C, decoration: AppUI.inputDecoration('Alternate Phone'), keyboardType: TextInputType.phone)),
            ]),
            const SizedBox(height: 12),
            TextFormField(controller: _emailC,   decoration: AppUI.inputDecoration('Email Address', i: Icons.email), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            TextFormField(controller: _addressC, decoration: AppUI.inputDecoration('Address', i: Icons.location_on), maxLines: 2),

            SizedBox(height: s.gapMd + 10),
            Text('Region & Currency (Per Business)', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('country_$_countryCode'),
              initialValue: _countryCode,
              decoration: AppUI.inputDecoration('Country / Region', i: Icons.public),
              items: kRegionCodes.map((code) => DropdownMenuItem(value: code, child: Text(regionMeta(code)['name'] as String))).toList(),
              onChanged: (v) { if (v != null && v != _countryCode) _applyRegionDefaults(v); },
            ),
            const SizedBox(height: 4),
            Text('Sets bank code labels, tax presets, and payment options for this account.', style: TextStyle(fontSize: 11.5, color: Theme.of(context).textTheme.bodySmall?.color)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: s.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Currency Symbol: $_currencySymbol', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                      decoration: AppUI.inputDecoration('Custom Currency Symbol (max 4 chars)', i: Icons.currency_exchange).copyWith(counterText: ''),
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
            Text('Fiscal & Tax Setup', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              key: ValueKey('fy_$_fyStartMonth'),
              initialValue: _fyStartMonth,
              decoration: AppUI.inputDecoration('Financial Year Start Month', i: Icons.calendar_month),
              items: _months.map((m) => DropdownMenuItem<int>(value: m['val'] as int, child: Text(m['name'] as String))).toList(),
              onChanged: (v) { if (v != null) setState(() => _fyStartMonth = v); },
            ),
            const SizedBox(height: 4),
            Text('Proformas and Invoices will use this to generate numbers (e.g., INV-2025-1).', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              key: ValueKey('taxp_$_taxProfile'),
              initialValue: _taxProfile,
              decoration: AppUI.inputDecoration('Tax Profile', i: Icons.account_balance),
              items: kTaxProfiles.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
              onChanged: (v) { if (v != null) _applyTaxProfile(v); },
            ),
            if (_taxProfile == 'Custom') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('taxt_$_taxType'),
                initialValue: _taxType,
                decoration: AppUI.inputDecoration('Tax Type', i: Icons.receipt_long),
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
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _taxRateC,
                  enabled: _taxType != 'none',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: AppUI.inputDecoration('${_taxTypeLabel(_taxType)} Rate %', i: Icons.percent),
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
                  decoration: AppUI.inputDecoration('Tax Mode'),
                  items: const [
                    DropdownMenuItem(value: 'exclusive', child: Text('Exclusive', overflow: TextOverflow.ellipsis, maxLines: 1)),
                    DropdownMenuItem(value: 'inclusive', child: Text('Inclusive', overflow: TextOverflow.ellipsis, maxLines: 1)),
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
                decoration: AppUI.inputDecoration(_taxRegLabel(_taxType), i: Icons.badge_outlined),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _taxType == 'none'
                  ? 'No tax will be applied in final invoice totals.'
                  : 'Final invoices will use ${_taxTypeLabel(_taxType)} (${_taxMode == 'inclusive' ? 'inclusive' : 'exclusive'}) at saved rate.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),

            SizedBox(height: s.gapMd + 10),
            Text('Bank Account & Payment Details (Invoices)', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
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
              icon: const Icon(Icons.save), label: const Text('Save Business Info'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                final messenger = ScaffoldMessenger.of(context); final nav = Navigator.of(context);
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
                );
                if (!mounted) return;
                messenger.showSnackBar(const SnackBar(content: Text('Business info saved'))); nav.pop();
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
  @override Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Parties'),
        bottom: AppUI.pillTabBar(context, const [Tab(text: 'CUSTOMERS'), Tab(text: 'SUPPLIERS')]),
      ),
      body: const TabBarView(children: [_PartiesListTab(partyType: 'Customer'), _PartiesListTab(partyType: 'Supplier')]),
    ),
  );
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
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: 'Search ${widget.partyType.toLowerCase()}s...',
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: const ['All', 'With Balance', 'Blacklisted'],
          onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
        ),
        SizedBox(height: s.gapSm),
        Expanded(child: _parties.isEmpty ? Center(child: Text('No ${widget.partyType.toLowerCase()}s yet.')) : Scrollbar(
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
                    Row(children: [if (isBl) const Padding(padding: EdgeInsets.only(right: 5), child: Icon(Icons.block, size: 14, color: Colors.red)), Expanded(child: Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: isBl ? Colors.red : null)))]),
                    if (partyNum.isNotEmpty || hasTerms || attCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 2),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (partyNum.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(4)),
                                child: Text(partyNum, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)),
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
                    if ((c['joinedDate'] ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text('Since ${DatabaseHelper.formatDateString(c['joinedDate'])}', style: TextStyle(fontSize: 11, color: Theme.of(context).textTheme.bodySmall?.color))),
                  ])),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    SizedBox(
                      height: 28,
                      child: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        tooltip: 'Options',
                        padding: EdgeInsets.zero,
                        onSelected: (v) async {
                          if (v == 'call') {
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
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'call', child: Row(children: [Icon(Icons.call, size: 18, color: Colors.green), SizedBox(width: 8), Text('Call')])),
                          const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
                          PopupMenuItem(value: 'attachments', child: Row(children: [Icon(Icons.attach_file, size: 18, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Text(attCount > 0 ? 'Documents ($attCount)' : 'Documents')])),
                        ],
                      ),
                    ),
                    if (owed > 0) AppUI.tag('${widget.partyType == 'Supplier' ? 'Payable' : 'Owes'} ${formatMoney(owed, decimals: 0)}', widget.partyType == 'Supplier' ? Colors.redAccent : Colors.green, fontSize: 11, radius: 8, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), margin: const EdgeInsets.only(top: 10)),
                  ])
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
      final updated = (await DatabaseHelper.getCustomers(partyType: widget.partyType)).where((c) => c['id'] == id).firstOrNull;
      if (!mounted) return;
      setState(() {
        if (updated != null) _customer = updated;
        _allHistory = history;
        _paymentLogsByGroup = paymentMap;
        _attachmentCounts = attCounts;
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
      showCustomerName: false,
      onReload: _load,
      onEdit: () => TransactionDialogs.editGroup(context, g, _load),
      onReturn: !g.isFullyReturned ? () => _handleReturn(g) : null,
      onProforma: !g.isFullyReturned && g.orderId != null ? () => _openInvoicePdf(g.orderId!, finalInvoice: false, isSale: g.isSale) : null,
      onPdf: g.isFullyReturned && g.orderId != null ? () => _openInvoicePdf(g.orderId!, finalInvoice: true, isSale: g.isSale) : null,
      onCancel: !g.isCancelled ? () async { final label = g.isSale ? (g.isFullyReturned ? 'Direct Sale' : 'Sales Order') : (g.isFullyReturned ? 'Invoice' : 'Order'); final confirmed = await _confirmDialog(context, title: 'Cancel $label', message: 'Cancel $label?'); if (!mounted) return; if (confirmed) { await DatabaseHelper.cancelRentalGroup(g.items.map((i) => i['id'] as int).toList()); _load(); } } : null,
      onViewPayments: (g.isFullyReturned || g.isCancelled || g.advance.abs() > 0.01 || g.discount > 0.01 || g.roundOff.abs() > 0.01)
          ? () => AppUI.showLedgerViewPicker(
                context,
                orderId: g.orderId,
                fallbackRentalId: g.orderId == null ? (g.fallbackId ?? g.items.firstOrNull?['id']) : null,
                displayDocNumber: docNum,
                onReturn: _load,
              )
          : null,
    );
  }

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isSupplier = widget.partyType == 'Supplier';
    final name = _customer['name'] as String? ?? '', isBl = (_customer['isBlacklisted'] as int? ?? 0) == 1, owed = (_stats['owedBalance'] as double?) ?? 0.0, ref = (_stats['refundBalance'] as double?) ?? 0.0;
    final rMeta = regionMeta(s.activeCountryCode);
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
      body: _loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
        Expanded(child: RefreshIndicator(onRefresh: _load, child: Scrollbar(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(s.pagePadding.left, s.pagePadding.top, s.pagePadding.right, 48 + bottomInset),
            children: [
              Card(child: Padding(padding: s.cardPadding, child: Column(children: [
                Row(children: [CircleAvatar(radius: s.isCompact ? 24 : 28, backgroundColor: isBl ? Colors.red.withValues(alpha: 0.15) : cs.primary.withValues(alpha: 0.18), child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: TextStyle(fontSize: s.isCompact ? 20 : 24, fontWeight: FontWeight.bold, color: isBl ? Colors.red : cs.primary))), const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(name, style: TextStyle(fontSize: s.isCompact ? 18 : 20, fontWeight: FontWeight.bold))), if (isBl) AppUI.tag('FLAGGED / BLACKLISTED', Colors.red, fontSize: 10, radius: 4)]), if ((_customer['joinedDate'] ?? '').isNotEmpty) Text('Since ${DatabaseHelper.formatDateString(_customer['joinedDate'])}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color))]))]),
                if ((_customer['phone']??'').isNotEmpty || (_customer['email']??'').isNotEmpty || (_customer['address']??'').isNotEmpty || (_customer['notes']??'').isNotEmpty || hasTerms) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                if ((_customer['phone']??'').isNotEmpty) _InfoRow(icon: Icons.phone, text: '${_customer['phone']}${(_customer['phone2']??'').isNotEmpty ? ' / ${_customer['phone2']}' : ''}'), if ((_customer['email']??'').isNotEmpty) _InfoRow(icon: Icons.email, text: _customer['email']), if ((_customer['address']??'').isNotEmpty) _InfoRow(icon: Icons.location_on, text: _customer['address']), if ((_customer['notes']??'').isNotEmpty) _InfoRow(icon: Icons.notes, text: _customer['notes']),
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
                  final isRec = (po['isReceived'] as int? ?? 1) == 1;
                  final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
                  final disc = (po['discount'] as num?)?.toDouble() ?? 0.0;
                  final ro = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
                  final poNum = po['poNumber'] as String? ?? '';
                  final isCanc = (po['isCancelled'] as int? ?? 0) == 1;
                  return UniversalVendorOrderCard(
                    po: po,
                    paymentLogs: _paymentLogsByPO[poId],
                    attachmentCount: _attachmentCounts[poId] ?? 0,
                    onReload: _load,
                    onViewPayments: (isRec || isCanc || ap.abs() > 0.01 || disc > 0.01 || ro.abs() > 0.01)
                        ? () => AppUI.showLedgerViewPicker(
                              context,
                              ledgerType: 'Vendor Ledger (A/P)',
                              orderId: poId,
                              displayDocNumber: poNum.isNotEmpty ? poNum : null,
                              onReturn: _load,
                            )
                        : null,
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
  const NewCustomerOrderScreen({super.key, this.orderMode = 'rental'});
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
    final totals = _calculateOrderTotals();
    final String taxModeShort = _taxMode == 'inclusive' ? 'Incl.' : 'Excl.';
    final bool isMixedOpenEnded = !_isSale && !totals.hasPeriod && totals.hasDaily && totals.hasMonthly;
    final String subtotalLabel = _isSale
        ? (_taxMode == 'inclusive' ? 'Taxable Base:' : 'Items Subtotal:')
        : (totals.hasPeriod
            ? (_taxMode == 'inclusive' ? 'Est. Base (${totals.periodLabel}):' : 'Est. Subtotal (${totals.periodLabel}):')
            : (totals.hasMonthly && !totals.hasDaily
                ? (_taxMode == 'inclusive' ? 'Monthly Taxable Base:' : 'Monthly Subtotal:')
                : (_taxMode == 'inclusive' ? 'Daily Taxable Base:' : 'Daily Subtotal:')));
    final String totalLabel = _isSale
        ? 'GRAND TOTAL'
        : (totals.hasPeriod
            ? 'EST. ORDER TOTAL'
            : (isMixedOpenEnded
                ? 'OPEN-ENDED ESTIMATE'
                : (totals.hasMonthly && !totals.hasDaily ? 'EST. MONTHLY RATE' : 'EST. DAILY RATE')));
    final String totalText = _isSale
        ? formatMoney(totals.grandTotal)
        : (totals.hasPeriod
            ? formatMoney(totals.grandTotal)
            : (isMixedOpenEnded
                ? 'Set Return Date'
                : (totals.hasMonthly && !totals.hasDaily ? '${formatMoney(totals.monthlyGrand)}/mo' : '${formatMoney(totals.dailyGrand)}/d')));

    return Scaffold(
      appBar: AppBar(title: Text(_isSale ? 'Create Sales Order' : 'Create Rental Order')),
      body: AppUI.buildOrderEditorBody(
        context: context,
        detailsTitle: 'Customer Details',
        isFormExpanded: _isFormExpanded,
        onToggleFormExpanded: () => setState(() => _isFormExpanded = !_isFormExpanded),
        detailChildren: [
          AppUI.buildPartyDateRow(
            context: context, partyLabel: 'Customer', partyIcon: Icons.person, selectedPartyId: _selectedCustomerId,
            partyList: _customers, filter: (c, q) => (c['name']?.toString().toLowerCase() ?? '').contains(q.toLowerCase()) || (c['phone']?.toString() ?? '').contains(q),
            itemBuilder: (c) => ListTile(leading: const CircleAvatar(child: Icon(Icons.person, size: 20)), title: Text(c['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(c['phone']?.toString().isNotEmpty == true ? c['phone'] : 'No phone'), trailing: const Icon(Icons.chevron_right, size: 16)),
            onPartySelected: (id) => setState(() => _selectedCustomerId = id),
            selectedDate: _selectedDate, dateCtrl: _dateCtrl, dateLabel: _isSale ? 'Order Date' : 'Checkout Date', onDateSelected: (d) { setState(() => _selectedDate = d); _updateOrderPreview(d); },
          ),
          SizedBox(height: s.gapSm),
          Row(children: [ Expanded(child: TextFormField(controller: _advC, decoration: AppUI.inputDecoration(_isSale ? 'Advance / Paid ($curr)' : 'Advance ($curr)', i: Icons.payments), keyboardType: const TextInputType.numberWithOptions(decimal: true))), const SizedBox(width: 8), Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedPaymentMethod, isExpanded: true, decoration: AppUI.inputDecoration('Method', i: Icons.payment), items: availablePaymentMethods(_selectedPaymentMethod).map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(), onChanged: (v) { if (v != null) setState(() => _selectedPaymentMethod = v); })) ]),
          SizedBox(height: s.gapSm),
          AppUI.buildDocAndRefRow(
            context,
            docLabel: 'Order No. (Auto)',
            docPreview: _orderPreviewNo,
            refLabel: 'Cust. PO / Ref',
            refController: _custRefC,
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildExpectedDateAndTaxModeRow(
            context: context,
            dateLabel: _isSale ? 'Delivery Date (Opt.)' : 'Return Date (Opt.)',
            expectedDate: _expectedReturnDate,
            baseDate: _selectedDate,
            onExpectedDateChanged: (d) => setState(() => _expectedReturnDate = d),
            taxMode: _taxMode,
            onTaxModeChanged: (v) => setState(() => _taxMode = v),
          ),
          SizedBox(height: s.gapSm),
          TextFormField(controller: _notesC, decoration: AppUI.inputDecoration('Order Notes', i: Icons.notes)),
          SizedBox(height: s.gapSm),
          AppUI.buildStagedAttachmentsRow(
            context,
            attachments: _stagedAttachments,
            emptyLabel: 'Attach Doc / Photo',
            onAdd: () async {
              final added = await AppUI.pickStagedAttachments();
              if (mounted && added.isNotEmpty) setState(() => _stagedAttachments.addAll(added));
            },
            onRemove: (i) => setState(() => _stagedAttachments.removeAt(i)),
          ),
        ],
        itemsSectionTitle: _isSale ? 'Select Items to Sell' : 'Select Equipment',
        lineItemsList: AppUI.buildLineItemsList(
          context: context, lines: _lines, inventoryItems: _items, priceLabel: _isSale ? 'Price ($curr)' : 'Rate ($curr)',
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
        saveLabel: _isSale ? 'Save Sales Order' : 'Save Rental Order',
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
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;
  late String _filterMode;

  List<String> get _filterOptions {
    if (widget.isReceivedFilter == false) {
      return const ['All POs', 'Purchase Orders', 'Vendor Rentals', 'Awaiting Receipt', 'Cancelled'];
    }
    if (widget.isReceivedFilter == true) {
      return const ['All Bills', 'Purchase Bills', 'Rental Bills', 'Settled / Paid', 'Unsettled / Due', 'Cancelled'];
    }
    return const ['All POs', 'Purchase Orders', 'Vendor Rentals', 'Unpaid / Due', 'Fully Paid', 'Cancelled'];
  }

  bool get _isScoped =>
      widget.initialPoId != null ||
      widget.initialDisplayDocNumber != null;

  @override
  void initState() {
    super.initState();
    _filterMode = _filterOptions.first;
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
          filtered = filtered.where((p) =>
            (p['supplierName']?.toString().toLowerCase() ?? '').contains(q) ||
            (p['poNumber']?.toString().toLowerCase() ?? '').contains(q) ||
            (p['billNumber']?.toString().toLowerCase() ?? '').contains(q),
          ).toList();
        }

        if (_filterMode == 'Purchase Orders' || _filterMode == 'Purchase Bills') {
          filtered = filtered.where((p) => (p['orderType'] as String? ?? 'purchase').toLowerCase() != 'rental').toList();
        } else if (_filterMode == 'Vendor Rentals' || _filterMode == 'Rental Bills') {
          filtered = filtered.where((p) => (p['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental').toList();
        } else if (_filterMode == 'Awaiting Receipt') {
          filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 0 && (p['isReceived'] as int? ?? 1) == 0).toList();
        } else if (_filterMode == 'Unpaid / Due' || _filterMode == 'Unsettled / Due') {
          filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() > 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
        } else if (_filterMode == 'Fully Paid' || _filterMode == 'Settled / Paid') {
          filtered = filtered.where((p) => DatabaseHelper.poBalance(p).abs() <= 0.01 && (p['isCancelled'] as int? ?? 0) == 0).toList();
        } else if (_filterMode == 'Cancelled') {
          filtered = filtered.where((p) => (p['isCancelled'] as int? ?? 0) == 1).toList();
        }
      }

      _applyPOSort(filtered, _sortMode);

      if (!mounted) return;
      setState(() {
        _pos = filtered;
        _paymentLogsByPO = logMap;
        _attachmentCounts = attCounts;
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
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final scopedLabel = widget.initialDisplayDocNumber?.trim().isNotEmpty == true
        ? widget.initialDisplayDocNumber!.trim()
        : 'PO #${widget.initialPoId}';
    final emptyMsg = _isScoped
        ? 'Purchase order is received or no longer pending.'
        : (widget.isReceivedFilter == false
            ? 'No active purchase orders or hire-ins pending.\nTap + to create a new order.'
            : 'No vendor bills recorded yet.\nReceive POs or return vendor rentals to generate bills.');

    return Scaffold(
      appBar: widget.isTab ? null : AppBar(title: Text(_isScoped ? scopedLabel : 'POs & Bills')),
      body: Column(
        children: [
          if (_isScoped) AppUI.scopedBanner(context, 'Showing PO for $scopedLabel'),
          if (!_isScoped)
            _SearchBar(
              controller: _searchCtrl,
              hint: widget.isReceivedFilter == false ? 'Search active POs, hire-ins, vendors...' : 'Search vendor bills, suppliers...',
              onClear: () { _searchCtrl.clear(); _loadData(); },
              onChanged: _onSearch,
              filterValue: _filterMode,
              filterOptions: _filterOptions,
              onFilterChanged: (v) { setState(() => _filterMode = v); _loadData(); },
              sortValue: _sortMode,
              sortOptions: kSortOptions,
              onSortChanged: (v) { setState(() => _sortMode = v); _loadData(); },
            ),
          SizedBox(height: s.gapSm),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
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
                    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
                    final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
                    final disc = (po['discount'] as num?)?.toDouble() ?? 0.0;
                    final ro = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
                    final poNum = po['poNumber'] as String? ?? '';
                    final isCanc = (po['isCancelled'] as int? ?? 0) == 1;
                    return UniversalVendorOrderCard(
                      po: po,
                      paymentLogs: _paymentLogsByPO[poId],
                      attachmentCount: _attachmentCounts[poId] ?? 0,
                      onReload: _loadData,
                      onViewPayments: (isReceived || isCanc || ap.abs() > 0.01 || disc > 0.01 || ro.abs() > 0.01)
                          ? () => AppUI.showLedgerViewPicker(
                                context,
                                ledgerType: 'Vendor Ledger (A/P)',
                                orderId: poId,
                                displayDocNumber: poNum.isNotEmpty ? poNum : null,
                                onReturn: _loadData,
                              )
                          : null,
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
        tooltip: 'New Vendor Order',
        child: const Icon(Icons.add_shopping_cart),
      ),
    );
  }
}

// ========New Vendor Order Screen (A/P)========

class NewVendorOrderScreen extends StatefulWidget {
  final String orderMode;
  const NewVendorOrderScreen({super.key, this.orderMode = 'purchase'});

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
            ? 'Active Vendor Rental saved$attSuffix. Track return under POs & Bills.'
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
    final totals = _calculatePOTotals();
    final String taxModeShort = _taxMode == 'inclusive' ? 'Incl.' : 'Excl.';
    final bool isMixedOpenEnded = _isRental && !totals.hasPeriod && totals.hasDaily && totals.hasMonthly;
    final String subtotalLabel = !_isRental
        ? (_taxMode == 'inclusive' ? 'Taxable Base:' : 'Subtotal:')
        : (totals.hasPeriod
            ? (_taxMode == 'inclusive' ? 'Est. Base (${totals.periodLabel}):' : 'Est. Subtotal (${totals.periodLabel}):')
            : (totals.hasMonthly && !totals.hasDaily
                ? (_taxMode == 'inclusive' ? 'Monthly Taxable Base:' : 'Monthly Subtotal:')
                : (_taxMode == 'inclusive' ? 'Daily Taxable Base:' : 'Daily Subtotal:')));
    final String totalLabel = !_isRental
        ? 'GRAND TOTAL'
        : (totals.hasPeriod
            ? 'EST. HIRE TOTAL'
            : (isMixedOpenEnded
                ? 'OPEN-ENDED ESTIMATE'
                : (totals.hasMonthly && !totals.hasDaily ? 'EST. MONTHLY RATE' : 'EST. DAILY RATE')));
    final String totalText = !_isRental
        ? formatMoney(totals.grandTotal)
        : (totals.hasPeriod
            ? formatMoney(totals.grandTotal)
            : (isMixedOpenEnded
                ? 'Set Return Date'
                : (totals.hasMonthly && !totals.hasDaily ? '${formatMoney(totals.monthlyGrand)}/mo' : '${formatMoney(totals.dailyGrand)}/d')));

    return Scaffold(
      appBar: AppBar(title: Text(_isRental ? 'Create Vendor Rental' : 'Create Purchase Order')),
      body: AppUI.buildOrderEditorBody(
        context: context,
        detailsTitle: 'Vendor Details',
        isFormExpanded: _isFormExpanded,
        onToggleFormExpanded: () => setState(() => _isFormExpanded = !_isFormExpanded),
        detailChildren: [
          AppUI.buildPartyDateRow(
              context: context, partyLabel: 'Vendor', partyIcon: Icons.domain, selectedPartyId: _selectedSupplierId, partyList: _suppliers,
              filter: (s, q) => (s['name']?.toString().toLowerCase() ?? '').contains(q.toLowerCase()),
              itemBuilder: (s) => ListTile(leading: const CircleAvatar(child: Icon(Icons.domain, size: 20)), title: Text(s['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)), trailing: const Icon(Icons.chevron_right, size: 16)),
              onPartySelected: (id) => setState(() => _selectedSupplierId = id),
              selectedDate: _orderDate, dateCtrl: _dateCtrl, dateLabel: _isRental ? 'Hire Start Date' : 'Order Date', onDateSelected: (d) { setState(() { _orderDate = d; }); _updatePoNumber(d); }
          ),
          SizedBox(height: s.gapSm),
          Row(children: [ Expanded(child: TextFormField(controller: _amountPaidC, decoration: AppUI.inputDecoration('Advance ($curr)', i: Icons.payments), keyboardType: const TextInputType.numberWithOptions(decimal: true))), const SizedBox(width: 8), Expanded(child: DropdownButtonFormField<String>(initialValue: _selectedPaymentMethod, isExpanded: true, decoration: AppUI.inputDecoration('Method', i: Icons.payment), items: availablePaymentMethods(_selectedPaymentMethod).map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis, maxLines: 1))).toList(), onChanged: (v) { if (v != null) setState(() => _selectedPaymentMethod = v); })) ]),
          SizedBox(height: s.gapSm),
          AppUI.buildDocAndRefRow(
            context,
            docLabel: _isRental ? 'Hire Ref (Auto)' : 'PO No. (Auto)',
            docPreview: _poPreviewNo,
            refLabel: 'Vendor Bill No.',
            refController: _billNumC,
          ),
          SizedBox(height: s.gapSm),
          AppUI.buildExpectedDateAndTaxModeRow(
            context: context,
            dateLabel: _isRental ? 'Return Date (Opt.)' : 'Delivery Date (Opt.)',
            expectedDate: _expectedDeliveryDate,
            baseDate: _orderDate,
            onExpectedDateChanged: (d) => setState(() => _expectedDeliveryDate = d),
            taxMode: _taxMode,
            onTaxModeChanged: (v) => setState(() => _taxMode = v),
          ),
          SizedBox(height: s.gapSm),
          TextFormField(controller: _notesC, decoration: AppUI.inputDecoration('Order Notes', i: Icons.notes)),
          SizedBox(height: s.gapSm),
          AppUI.buildStagedAttachmentsRow(
            context,
            attachments: _stagedAttachments,
            emptyLabel: 'Attach Bill / PDF',
            onAdd: () async {
              final added = await AppUI.pickStagedAttachments();
              if (mounted && added.isNotEmpty) setState(() => _stagedAttachments.addAll(added));
            },
            onRemove: (i) => setState(() => _stagedAttachments.removeAt(i)),
          ),
        ],
        itemsSectionTitle: _isRental ? 'Equipment to Hire' : 'Acquisition Items',
        lineItemsList: AppUI.buildLineItemsList(
          context: context, lines: _lines, inventoryItems: _inventoryItems, priceLabel: _isRental ? 'Rate ($curr)' : 'Cost ($curr)',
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
        saveLabel: _isRental ? 'Save Vendor Rental' : 'Save Purchase Order',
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
        if (!mounted) return; setState(() { _docAttachmentCounts = docAtts; _totalDue = totals['totalDue'] ?? 0.0; _totalRefund = totals['totalRefund'] ?? 0.0; _totalCount = (totals['count'] ?? 0).toInt(); });
        await _fetchPage();
      } else {
        final pos = await DatabaseHelper.getPurchaseOrders();
        final docAtts = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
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

          if (_displayDocNumber != null && po['poNumber'] != _displayDocNumber) continue;
          if (_displayDocNumber == null && _scopedOrderId != null && po['id'] != _scopedOrderId) continue;

          // If it's cancelled and fully refunded/unpaid (balance is 0), ignore it.
          // We only care if there is an orphaned advance we need to refund.
          if (isCancelled && bal.abs() <= 0.01) continue;

          // Apply Ledger Filters for A/P
          if (_filterMode == 'Amount Due' && bal <= 0.01) continue;
          if (_filterMode == 'Refund Due' && bal >= -0.01) continue;
          if (_filterMode == 'All' && bal.abs() <= 0.01) continue;

          if (s.isNotEmpty &&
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
        setState(() { _vendorLedger = outstanding; _docAttachmentCounts = docAtts; _totalDue = tDue; _totalRefund = tRef; _totalCount = outstanding.length; _hasMore = false; _isLoadingMore = false; });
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
      final groups = await DatabaseHelper._getFilteredLedgerGroups(filterMode: 'Amount Due', search: '');
      for (final g in groups) {
        if (g.balance <= 0.01) continue;
        final name = g.contractor.trim().isEmpty ? 'Walk-in' : g.contractor.trim();
        byParty.putIfAbsent(name, () => []).add(g);
      }
    }

    if (!mounted) return;
    if (byParty.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No open ${isVendor ? 'vendor payables' : 'customer receivables'} to bulk settle.')));
      return;
    }

    final entries = byParty.entries.map((e) {
      final double total = e.value.fold(0.0, (s, d) {
        if (isVendor) {
          return s + DatabaseHelper.poBalance(d as Map<String, dynamic>);
        }
        return s + (d as RentalGroup).balance;
      });
      return {'name': e.key, 'docs': e.value, 'total': total};
    }).toList()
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
      title: isVendor ? 'Bulk Pay — Select Vendor' : 'Bulk Settle — Select Customer',
      items: entries,
      filter: (item, q) => (item['name'] as String).toLowerCase().contains(q.toLowerCase()),
      itemBuilder: (item) {
        final docs = item['docs'] as List<dynamic>;
        final total = item['total'] as double;
        final col = isVendor ? Colors.redAccent : Colors.green;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: col.withValues(alpha: 0.14),
            child: Icon(isVendor ? Icons.domain : Icons.person, color: col, size: 20),
          ),
          title: Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${docs.length} open ${isVendor ? (docs.length == 1 ? 'PO' : 'POs') : (docs.length == 1 ? 'invoice' : 'invoices')}'),
          trailing: Text(formatMoney(total), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col)),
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
    final isScoped = _scopedOrderId != null || _scopedFallbackRentalId != null || _displayDocNumber != null;
    final isVendor = _ledgerType == 'Vendor Ledger (A/P)';
    return DefaultTabController(length: 2, initialIndex: _initialTabIndex, child: Scaffold(
      appBar: AppBar(
        centerTitle: isScoped,
        title: Text(
          isScoped ? _ledgerType : (isVendor ? 'Vendor Ledger' : 'Customer Ledger'),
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
        bottom: AppUI.pillTabBar(context, const [Tab(text: 'OUTSTANDING'), Tab(text: 'HISTORY')]),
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
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Total Due', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(_totalDue), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(!isVendor ? 'Total Refunds' : 'Total Overpaid', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(_totalRefund), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: !isVendor ? Colors.orange : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
                Text('$_totalCount ${!isVendor ? 'inv' : 'pos'}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
        ),
        Expanded(child: (!isVendor ? _ledger.isEmpty : _vendorLedger.isEmpty) && !_isLoadingMore ? Center(child: Text(isScoped ? 'Settled or not found.' : 'All ledgers are settled!', style: const TextStyle(fontSize: 16, color: Colors.green))) : RefreshIndicator(onRefresh: _load, child: ListView.builder(controller: _scrollCtrl, padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, showBulkFab ? 76 + bottomInset : 20), itemCount: (!isVendor ? _ledger.length : _vendorLedger.length) + (_hasMore ? 1 : 0), itemBuilder: (_, i) {
          if (i == (!isVendor ? _ledger.length : _vendorLedger.length)) return const Padding(padding: EdgeInsets.all(16.0), child: Center(child: CircularProgressIndicator()));

          if (isVendor) {
            final g = _vendorLedger[i];
            final poId = g['id'] as int?;
            final attCount = poId != null ? (_docAttachmentCounts[poId] ?? 0) : 0;
            final billNum = (g['billNumber'] as String? ?? '').trim();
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

            return AppUI.accentCard(
              context,
              accentColor: isCancelled ? Colors.redAccent : (isRef ? Colors.green : null),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(g['supplierName'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5), overflow: TextOverflow.ellipsis)), Text(billNum.isNotEmpty ? '$poLabel • $billNum' : poLabel, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w500))]),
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
                if (!isCancelled && ro < -0.005) _txtRow('Underpayment Adj.:', '- ${formatMoney(-ro)}', c: Colors.orange),
                if (!isCancelled && ro > 0.005) _txtRow('Overpayment Adj.:', '+ ${formatMoney(ro)}', c: Colors.teal),
                const SizedBox(height: 4), _txtRow(isRef ? 'Refund Due:' : 'Amount Due:', formatMoney(bal, absolute: true), bld: true, c: col),
                SizedBox(height: s.gapSm),
                Row(children: [
                  if (poId != null) ...[
                    IconButton(
                      tooltip: attCount > 0 ? 'PO Docs ($attCount)' : 'Attach / View PO Docs',
                      onPressed: () async {
                        await AttachmentSheet.show(context, entityType: 'purchase_order', entityId: poId, title: 'PO Docs — $poLabel');
                        _load();
                      },
                      icon: Badge(
                        isLabelVisible: attCount > 0,
                        label: Text('$attCount', style: const TextStyle(fontSize: 10)),
                        child: Icon(Icons.attach_file, size: 20, color: attCount > 0 ? Colors.teal : Theme.of(context).iconTheme.color),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Expanded(child: ElevatedButton.icon(icon: Icon(isRef ? Icons.undo : Icons.payment), label: Text(isRef ? 'Record Refund' : 'Record Payment/Discount'), style: ElevatedButton.styleFrom(backgroundColor: col.withValues(alpha: 0.16), foregroundColor: col), onPressed: () => _settlePO(g))),
                ]),
              ]),
            );
          }

          final g = _ledger[i], isRef = g.balance < 0, col = g.isCancelled ? Colors.redAccent : (isRef ? Colors.orange : Colors.green);
          final orderAttCount = g.orderId != null ? (_docAttachmentCounts[g.orderId!] ?? 0) : 0;
          final orderLabel = g.orderId != null ? (g.invoiceNumber.isNotEmpty ? g.invoiceNumber : (g.proformaNumber.isNotEmpty ? g.proformaNumber : 'ORD-${g.orderId}')) : '';
          final preDiscBilled = g.isCancelled ? 0.0 : (g.grandTotal + g.discount);
          return AppUI.accentCard(
            context,
            accentColor: g.isCancelled ? Colors.redAccent : (isRef ? Colors.orange : null),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(g.contractor, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5), overflow: TextOverflow.ellipsis)), if (g.orderId != null) Text(g.customerRefNo.isNotEmpty ? '$orderLabel • PO: ${g.customerRefNo}' : orderLabel, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w500))]),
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
              if (!g.isCancelled && g.roundOff < -0.005) _txtRow('Underpayment Adj.:', '- ${formatMoney(-g.roundOff)}', c: Colors.orange),
              if (!g.isCancelled && g.roundOff > 0.005) _txtRow('Overpayment Adj.:', '+ ${formatMoney(g.roundOff)}', c: Colors.teal),
              if (!g.isCancelled && g.badDebt > 0) _txtRow('Written Off:', '- ${formatMoney(g.badDebt)}', c: Colors.redAccent),
              const SizedBox(height: 4), _txtRow(isRef ? 'Refund Due:' : 'Amount Due:', formatMoney(g.balance, absolute: true), bld: true, c: col),
              SizedBox(height: s.gapSm),
              Row(children: [
                if (g.orderId != null) ...[
                  IconButton(
                    tooltip: orderAttCount > 0 ? 'Order Docs ($orderAttCount)' : 'Attach / View Order Docs',
                    onPressed: () async {
                      await AttachmentSheet.show(context, entityType: 'order', entityId: g.orderId!, title: 'Attachments — $orderLabel');
                      _load();
                    },
                    icon: Badge(
                      isLabelVisible: orderAttCount > 0,
                      label: Text('$orderAttCount', style: const TextStyle(fontSize: 10)),
                      child: Icon(Icons.attach_file, size: 20, color: orderAttCount > 0 ? Colors.teal : Theme.of(context).iconTheme.color),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(child: ElevatedButton.icon(icon: Icon(isRef ? Icons.undo : Icons.payment), label: Text(isRef ? 'Record Refund/Discount' : 'Record Payment/Discount'), style: ElevatedButton.styleFrom(backgroundColor: col.withValues(alpha: 0.16), foregroundColor: col), onPressed: () => _settleGroup(g))),
              ]),
            ]),
          );
        }))),
      ]),
      floatingActionButton: showBulkFab
          ? FloatingActionButton(
              onPressed: _openBulkSettlePicker,
              tooltip: isVendor ? 'Bulk Pay Vendor' : 'Bulk Settle Customer',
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
  const PaymentHistoryScreen({super.key, this.initialOrderId, this.initialFallbackRentalId, this.initialDisplayDocNumber, this.isTab = false, this.ledgerType = 'Customer Ledger (A/R)', this.onPaymentMutated});
  @override State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final _searchCtrl = TextEditingController(); Timer? _debounce; String _filterMode = 'All';
  bool _loading = true; List<Map<String, dynamic>> _rows = []; double _totalPayments = 0.0, _totalRefunds = 0.0, _totalDiscounts = 0.0, _totalRoundOff = 0.0;
  Map<int, int> _paymentAttCounts = {};
  Map<int, int> _parentDocAttCounts = {};
  late final int? _scopedOrderId, _scopedFallbackRentalId; late final String? _displayDocNumber;

  @override void initState() { super.initState(); _scopedOrderId = widget.initialOrderId; _scopedFallbackRentalId = widget.initialFallbackRentalId; _displayDocNumber = widget.initialDisplayDocNumber; _load(); }
  @override void dispose() { _debounce?.cancel(); _searchCtrl.dispose(); super.dispose(); }

  void _onSearch(String _) { _debounce?.cancel(); _debounce = Timer(const Duration(milliseconds: 300), _load); }

  Future<void> _load() async {
    if (widget.ledgerType == 'Customer Ledger (A/R)') {
      final rows = await DatabaseHelper.getPaymentHistory(search: _searchCtrl.text, type: _filterMode, orderId: _scopedOrderId, fallbackRentalId: _scopedFallbackRentalId);
      final payAtt = await DatabaseHelper.getAttachmentCountsByEntity('payment_log');
      final orderAtt = await DatabaseHelper.getAttachmentCountsByEntity('order');
      double inAmt = 0.0, outAmt = 0.0, discAmt = 0.0, roAmt = 0.0;
      for (final r in rows) {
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
      final vendorLogs = await DatabaseHelper.getVendorPaymentHistory(poNumber: _displayDocNumber, poId: _scopedOrderId);
      final payAtt = await DatabaseHelper.getAttachmentCountsByEntity('vendor_payment_log');
      final poAtt = await DatabaseHelper.getAttachmentCountsByEntity('purchase_order');
      List<Map<String, dynamic>> apLogs = [];
      double outAmt = 0.0;
      double inAmt = 0.0;
      double discAmt = 0.0;
      double roAmt = 0.0;
      final s = _searchCtrl.text.trim().toLowerCase();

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

        if (s.isNotEmpty &&
            !supplierName.toLowerCase().contains(s) &&
            !poNum.toLowerCase().contains(s) &&
            !billNum.toLowerCase().contains(s) &&
            !method.toLowerCase().contains(s) &&
            !batchId.toLowerCase().contains(s) &&
            !referenceNo.toLowerCase().contains(s)) {
          continue;
        }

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
          'firstLogId': v['firstLogId'],
          'batchId': batchId,
          'referenceNo': referenceNo,
        });

        // outAmt = Outbound to Vendor. inAmt = Inbound Refunds from Vendor.
        if (amt >= 0) { outAmt += amt; } else { inAmt += amt.abs(); }
        if (disc > 0) discAmt += disc;
        roAmt += ro;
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

  @override Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final isVendor = widget.ledgerType == 'Vendor Ledger (A/P)';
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
        if (_loading) const Expanded(child: Center(child: CircularProgressIndicator())) else if (_rows.isEmpty) const Expanded(child: Center(child: Text('No payment history found.'))) else Expanded(child: RefreshIndicator(onRefresh: _load, child: ListView(padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 20), children: [
          Card(margin: EdgeInsets.only(bottom: s.gapSm), child: Padding(padding: s.cardPadding, child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isVendor ? 'Payments Sent' : 'Total Payments', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(isVendor ? _totalRefunds : _totalPayments), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 15 : 16))])),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isVendor ? 'Refunds Rcvd' : 'Total Refunds', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)), Text(formatMoney(isVendor ? _totalPayments : _totalRefunds), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: isVendor ? Colors.green : Colors.orange, fontSize: s.isCompact ? 15 : 16))])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${_rows.length} txn', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              if (_totalDiscounts > 0.005)
                Text('Disc: ${formatMoney(_totalDiscounts)}', style: kTabularStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.teal)),
              if (_totalRoundOff.abs() > 0.005)
                Text(
                  'Round: ${_totalRoundOff > 0 ? '+' : '-'}${formatMoney(_totalRoundOff, absolute: true)}',
                  style: kTabularStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: _totalRoundOff > 0 ? Colors.teal : Colors.orange),
                ),
            ]),
          ]))),
          ..._rows.map((r) {
            final int logId = r['id'] as int;
            final amt = (r['amount'] as num?)?.toDouble() ?? 0.0, disc = (r['discount'] as num?)?.toDouble() ?? 0.0, ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
            final isRef = amt < 0, isDiscOnly = amt.abs() <= 0.0001 && disc > 0.0001;
            final cust = (r['customerName'] as String? ?? '').trim(), mth = (r['method'] as String? ?? '').trim(), oId = r['orderId'] as int?, fId = r['fallbackRentalId'] as int?, inv = r['invoiceNumber'] as String? ?? '', prf = r['proformaNumber'] as String? ?? '';
            final billNum = (r['billNumber'] as String? ?? '').trim();
            final custRef = (r['customerRefNo'] as String? ?? '').trim();
            final batchId = (r['batchId'] as String? ?? '').trim();
            final refNo = (r['referenceNo'] as String? ?? '').trim();
            final ref = isVendor ? prf : (oId != null ? (inv.isNotEmpty ? inv : (prf.isNotEmpty ? prf : 'Invoice #$oId')) : (fId != null ? 'Record #$fId' : 'Record'));
            final tm = _fmtTm(r['paidAt'] ?? '', r['baseDate'] ?? ''), dt = _fmtDt(r['paidAt'] ?? '', r['baseDate'] ?? ''), isCan = (r['isCancelled'] as int? ?? 0) == 1;
            final col = isDiscOnly ? Colors.teal : (isVendor ? (isRef ? Colors.green : Colors.redAccent) : (isRef ? Colors.orange : Colors.green));
            final pDate = (r['paidAt'] as String? ?? '').split('T')[0];
            final cDate = (r['baseDate'] as String? ?? '').split('T')[0];
            final isAdv = !isRef && !isDiscOnly && (r['id'] == r['firstLogId']) && (pDate == cDate);
            final int attCount = _paymentAttCounts[logId] ?? 0;
            final int? parentId = isVendor ? (r['poId'] as int?) : oId;
            final int parentAttCount = parentId != null ? (_parentDocAttCounts[parentId] ?? 0) : 0;

            return AppUI.accentCard(
              context,
              accentColor: isCan ? Colors.redAccent : (batchId.isNotEmpty ? cs.primary : null),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(radius: 13.5, backgroundColor: col.withValues(alpha: 0.15), child: Icon(isDiscOnly ? Icons.discount_outlined : (isVendor ? (isRef ? Icons.undo : Icons.payment) : (isRef ? Icons.undo : Icons.payments)), color: col, size: 14.5)), const SizedBox(width: 6),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(cust.isEmpty ? 'Unknown' : cust, style: const TextStyle(fontWeight: FontWeight.w700)), Text(s.showPaymentHistoryTime && tm.isNotEmpty ? '$ref  |  $dt  |  $tm' : '$ref  |  $dt', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: Theme.of(context).textTheme.bodySmall?.color))])),
                  const SizedBox(width: 8),
                  Text(isDiscOnly ? 'Disc ${formatMoney(disc)}' : '${isVendor ? (isRef ? '+' : '-') : (isRef ? '-' : '+')}${formatMoney(amt, absolute: true)}', style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col)),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.more_vert, size: 18),
                      tooltip: 'Options',
                      onSelected: (v) {
                        if (v == 'attachments') _openPaymentAttachments(logId, ref, cust);
                        if (v == 'parent_attachments' && parentId != null) _openParentDocAttachments(parentId, ref);
                        if (v == 'reverse') _reverseLog(r);
                        if (v == 'reverse_batch') _reverseLog(r, wholeBatch: true);
                      },
                      itemBuilder: (_) => [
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
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  AppUI.tag(
                    isDiscOnly
                        ? (isVendor ? 'Vendor Discount' : 'Discount')
                        : (isVendor ? (isRef ? 'Vendor Refund' : (isAdv ? 'Adv/Security' : 'Vendor Payment')) : (isRef ? 'Refund' : (isAdv ? 'Adv/Security' : 'Payment'))),
                    col,
                  ),
                  if (!isDiscOnly || mth.isNotEmpty)
                    AppUI.tag(mth.isEmpty ? 'Method: N/A' : 'Method: $mth', Colors.blueGrey),
                  if (!isDiscOnly && disc > 0.0001)
                    AppUI.tag('Disc: ${formatMoney(disc)}', Colors.teal),
                  if (ro < -0.005)
                    AppUI.tag('Underpayment: -${formatMoney(-ro)}', Colors.orange),
                  if (ro > 0.005)
                    AppUI.tag('Overpayment: +${formatMoney(ro)}', Colors.teal),
                  if (isVendor && billNum.isNotEmpty) AppUI.tag('Vendor Bill: $billNum', Colors.blueGrey),
                  if (!isVendor && custRef.isNotEmpty) AppUI.tag('Cust PO: $custRef', Colors.blueGrey),
                  if (batchId.isNotEmpty) AppUI.tag('Batch: $batchId', cs.primary),
                  if (refNo.isNotEmpty) AppUI.tag('Ref: $refNo', Colors.indigoAccent),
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
                  if (isCan) AppUI.tag(isVendor ? 'Cancelled PO' : 'Cancelled Invoice', Colors.redAccent),
                ]),
              ]),
            );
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
    final bd = (_plData['badDebt'] as num?)?.toDouble() ?? 0.0;
    final ro = (_plData['roundOff'] as num?)?.toDouble() ?? 0.0;
    final net = (rentalRev + salesRev + pen + otherRev + ro) - exp - vendorRentals - disc - bd;
    return ListView(padding: s.pagePadding, children: [
      _customRangeBanner(context),
      Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hdr('Income Statement'), const Divider(),
        _finRow('Rental Revenue', rentalRev),
        if (salesRev > 0) _finRow('Direct Sales Revenue', salesRev),
        _finRow('Damages & Penalties', pen),
        if (otherRev > 0) _finRow('Other Revenue', otherRev),
        if (ro.abs() > 0.005) _finRow('Payment Round-Off (Net)', ro, c: ro >= 0 ? Colors.teal : Colors.orange),
        const Divider(height: 24), _hdr('Deductions & Expenses'),
        _finRow('Discounts Given', -disc),
        _finRow('Bad Debt Written Off', -bd),
        if (vendorRentals > 0) _finRow('Vendor Equipment Hire', -vendorRentals),
        _finRow('Operational Expenses', -exp),
        const Divider(height: 24, thickness: 2), _finRow('NET PROFIT / LOSS', net, bld: true, c: net >= 0 ? Colors.green : Colors.red, fs: 16),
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
            trailing: Text(formatMoney(c['total']), style: TextStyle(fontWeight: FontWeight.bold, color: isAP ? Colors.redAccent : Colors.green, fontSize: s.isCompact ? 14 : 15)),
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

    return ListView(padding: s.pagePadding, children: [
      _customRangeBanner(context),
      Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hdr('Tax Liability Report (Output − Input)'), const Divider(),
        _finRow('Taxable Output Base (Rentals)', outputBase),
        _finRow('Output Tax Collected', outputTax, c: Colors.blue),
        const SizedBox(height: 6),
        _finRow('Taxable Input Base (POs)', inputBase),
        _finRow('Input Tax Credit (POs)', -inputTax, c: Colors.green),
        const Divider(height: 24, thickness: 2),
        _finRow(netPayable >= 0 ? 'NET TAX PAYABLE' : 'NET INPUT TAX CREDIT', netPayable.abs(), bld: true, c: netPayable >= 0 ? Colors.orange : Colors.green, fs: 16),
      ]))),
      if (slabs.isNotEmpty) ...[
        SizedBox(height: s.gapSm),
        Card(child: Padding(padding: s.cardPadding, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _hdr('Output Tax by Rate Slab'), const Divider(),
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
          _hdr('Input Tax Credit by Rate Slab'), const Divider(),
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
    return DefaultTabController(length: 4, child: Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Financial Reports', overflow: TextOverflow.ellipsis),
        bottom: AppUI.pillTabBar(
          context,
          const [Tab(text: 'PROFIT & LOSS'), Tab(text: 'AGING SUMMARY'), Tab(text: 'TAX LIABILITY'), Tab(text: 'ASSET ROI')],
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
          ? const Center(child: CircularProgressIndicator())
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
    if (_loading) return const Center(child: CircularProgressIndicator());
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

  String _sortMode = 'Date (Newest)';
  String _filterMode = 'All';

  final List<String> _sortOptions = ['Date (Newest)', 'Date (Oldest)', 'Highest Amount'];

  final List<String> _expenseCategories = [
    'Fuel & Transport', 'Repairs & Maintenance', 'Warehouse Rent',
    'Utilities', 'Payroll', 'Advertising', 'Office Supplies', 'Other Expense'
  ];
  final List<String> _revenueCategories = [
    'Retired Asset Sale', 'Consulting / Services', 'Sub-leasing',
    'Scrap Material', 'Sponsorship', 'Other Revenue'
  ];

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final rawData = await DatabaseHelper.getExpenses(search: _searchCtrl.text);
    final attCounts = await DatabaseHelper.getAttachmentCountsByEntity('expense');
    List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(rawData);

    if (_filterMode == 'Expenses') {
      data = data.where((e) => (e['type'] as String? ?? 'Expense') == 'Expense').toList();
    } else if (_filterMode == 'Revenues') {
      data = data.where((e) => (e['type'] as String? ?? 'Expense') == 'Revenue').toList();
    }

    if (_sortMode == 'Date (Newest)') {
      data.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    } else if (_sortMode == 'Date (Oldest)') {
      data.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
    } else if (_sortMode == 'Highest Amount') {
      data.sort((a, b) => (b['amount'] as num).compareTo(a['amount'] as num));
    }

    double tRev = 0.0, tExp = 0.0;
    for (var row in data) {
      final isRev = (row['type'] as String? ?? 'Expense') == 'Revenue';
      final amt = (row['amount'] as num).toDouble();
      if (isRev) {
        tRev += amt;
      } else {
        tExp += amt;
      }
    }

    if (!mounted) return;
    setState(() { _entries = data; _attachmentCounts = attCounts; _totalRevenue = tRev; _totalExpense = tExp; });
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _showEntryDialog({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final amtC = TextEditingController(text: isEdit ? ((existing['amount'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2) : '');
    final venC = TextEditingController(text: existing?['vendor'] as String? ?? '');
    final noteC = TextEditingController(text: existing?['notes'] as String? ?? '');
    String entryType = ((existing?['type'] as String?) ?? 'Expense') == 'Revenue' ? 'Revenue' : 'Expense';
    final methodOptions = availablePaymentMethods(existing?['paymentMethod'] as String?);
    String cat = (existing?['category'] as String? ?? '').trim();
    if (cat.isEmpty) {
      cat = entryType == 'Expense' ? _expenseCategories.first : _revenueCategories.first;
    }
    String meth = (existing?['paymentMethod'] as String? ?? '').trim();
    if (!methodOptions.contains(meth)) meth = methodOptions.first;
    DateTime dt = DateTime.tryParse(existing?['date'] as String? ?? '') ?? DateTime.now();
    final stagedFiles = <({String name, Uint8List bytes})>[];
    int existingAttCount = isEdit ? (_attachmentCounts[existing['id'] as int] ?? 0) : 0;
    bool attChanged = false;

    await AppUI.showFormDialog(context,
      title: isEdit ? 'Edit Ledger Entry' : 'Log Ledger Entry',
      onSave: () async {
        final dateIso = DatabaseHelper.isoDate(dt);
        final parsedAmt = double.parse(amtC.text);
        if (isEdit) {
          await DatabaseHelper.updateExpenseRevenue(existing['id'] as int, dateIso, entryType, cat, parsedAmt, meth, venC.text.trim(), noteC.text.trim());
        } else {
          final expId = await DatabaseHelper.insertExpenseRevenue(dateIso, entryType, cat, parsedAmt, meth, venC.text.trim(), noteC.text.trim());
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
          final baseCats = entryType == 'Expense' ? _expenseCategories : _revenueCategories;
          final catItems = baseCats.contains(cat) ? baseCats : [cat, ...baseCats];
          return Column(children: [
            AppUI.pillToggle<String>(
              ctx,
              selected: entryType,
              expand: true,
              onChanged: (val) {
                setSt(() {
                  entryType = val;
                  final targetList = entryType == 'Expense' ? _expenseCategories : _revenueCategories;
                  if (!targetList.contains(cat)) cat = targetList.first;
                });
              },
              options: const [
                (value: 'Expense', label: 'Expense', icon: Icons.outbox, activeColor: Colors.redAccent, tooltip: null),
                (value: 'Revenue', label: 'Revenue', icon: Icons.move_to_inbox, activeColor: Colors.green, tooltip: null),
              ],
            ),
            const SizedBox(height: 16),
            AppUI.buildTextField(controller: amtC, label: 'Amount ($curr) *', type: const TextInputType.numberWithOptions(decimal: true), validator: (v) { final p = double.tryParse(v?.trim() ?? ''); return (p == null || p <= 0) ? 'Enter amount > 0' : null; }),
            DropdownButtonFormField<String>(initialValue: cat, decoration: AppUI.inputDecoration('Category'), items: catItems.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setSt(() => cat = v ?? cat)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(initialValue: meth, decoration: AppUI.inputDecoration('Transaction Method'), items: methodOptions.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) => setSt(() => meth = v ?? meth)),
            const SizedBox(height: 12),
            ListTile(contentPadding: EdgeInsets.zero, title: Text('Date: ${DatabaseHelper.formatDateFromDt(dt)}'), trailing: const Icon(Icons.calendar_month), onTap: () async { final p = await AppUI.pickDateWithCurrentTime(ctx, dt, lastDate: DateTime.now()); if (p != null) setSt(() => dt = p); }),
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
                      title: 'Receipts — $cat',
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
        AppUI.buildTextField(controller: venC, label: 'Vendor / Source'),
        AppUI.buildTextField(controller: noteC, label: 'Notes', maxLines: 2),
      ],
    );
    AppUI.disposeAfterDialog([amtC, venC, noteC]);
    if (attChanged && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Expense & Revenue')),
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: 'Search category, vendor or notes...',
          onClear: () { _searchCtrl.clear(); _load(); },
          onChanged: _onSearch,
          filterValue: _filterMode,
          filterOptions: const ['All', 'Expenses', 'Revenues'],
          onFilterChanged: (v) { setState(() => _filterMode = v); _load(); },
          sortValue: _sortMode,
          sortOptions: _sortOptions,
          onSortChanged: (v) { setState(() => _sortMode = v); _load(); },
        ),
        Card(
          margin: EdgeInsets.fromLTRB(s.pagePadding.left, s.gapMd, s.pagePadding.right, s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Revenues', style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall?.color)),
                      const SizedBox(height: 2),
                      Text(formatMoney(_totalRevenue), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Expenses', style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall?.color)),
                      const SizedBox(height: 2),
                      Text(formatMoney(_totalExpense), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    ],
                  ),
                ),
                Text('${_entries.length} txn', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
        ),
        Expanded(
          child: _entries.isEmpty
              ? const Center(child: Text('No records found.'))
              : ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
            itemCount: _entries.length,
            itemBuilder: (_, i) {
              final e = _entries[i];
              final expId = e['id'] as int;
              final attCount = _attachmentCounts[expId] ?? 0;
              final amount = (e['amount'] as num).toDouble();
              final vendor = (e['vendor'] as String? ?? '').trim();
              final isRev = (e['type'] as String? ?? 'Expense') == 'Revenue';
              final col = isRev ? Colors.green : Colors.redAccent;
              final mth = (e['paymentMethod'] as String? ?? '').trim();

              return Card(
                margin: EdgeInsets.only(bottom: s.gapSm),
                child: Padding(
                  padding: s.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(radius: 13.5, backgroundColor: col.withValues(alpha: 0.15), child: Icon(isRev ? Icons.move_to_inbox : Icons.outbox, color: col, size: 14.5)),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e['category'], style: const TextStyle(fontWeight: FontWeight.w700)),
                                    Text(
                                        'Date: ${DatabaseHelper.formatDateString(e['date'])}${vendor.isNotEmpty ? '  |  $vendor' : ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall?.color)
                                    ),
                                  ]
                              )
                          ),
                          const SizedBox(width: 8),
                          Text('${isRev ? '+' : '-'} ${formatMoney(amount)}', style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: col)),
                          SizedBox(
                            width: 28,
                            child: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 20),
                              padding: EdgeInsets.zero,
                              tooltip: 'Options',
                              onSelected: (val) async {
                                if (val == 'edit') {
                                  await _showEntryDialog(existing: e);
                                } else if (val == 'attachments') {
                                  await AttachmentSheet.show(context, entityType: 'expense', entityId: expId, title: 'Receipts — ${e['category']}');
                                  _load();
                                } else if (val == 'delete') {
                                  final ok = await _confirmDialog(
                                    context,
                                    title: 'Delete Entry',
                                    message: 'Delete this ${isRev ? 'revenue' : 'expense'} entry (${formatMoney(amount)}) and its attached receipts?',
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
                                PopupMenuItem(value: 'attachments', child: Row(children: [const Icon(Icons.attach_file, size: 18, color: Colors.teal), const SizedBox(width: 8), Text(attCount > 0 ? 'Attachments ($attCount)' : 'Attachments')])),
                                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: Colors.redAccent), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.redAccent))])),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (((e['notes'] as String?) ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text('Note: ${e['notes']}', style: TextStyle(fontStyle: FontStyle.italic, color: Theme.of(context).textTheme.bodySmall?.color)),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          AppUI.tag(isRev ? 'Revenue' : 'Expense', col),
                          AppUI.tag(mth.isEmpty ? 'Method: N/A' : 'Method: $mth', Colors.blueGrey),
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
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _sortMode = kSortOptions.first;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _searchCtrl.dispose(); _debounce?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final all = groupRentalsByInvoice(await DatabaseHelper.getAllRentals());
    _allBadDebts = all.where((g) => g.badDebt > 0).toList();
    _applyFilter();
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _applyFilter);
  }

  void _applyFilter() {
    List<RentalGroup> filtered = List.from(_allBadDebts);
    final q = _searchCtrl.text.trim().toLowerCase();

    if (q.isNotEmpty) {
      filtered = filtered.where((g) {
        return g.contractor.toLowerCase().contains(q) ||
            (g.orderId?.toString() ?? '').contains(q) ||
            g.proformaNumber.toLowerCase().contains(q) ||
            g.invoiceNumber.toLowerCase().contains(q) ||
            g.customerRefNo.toLowerCase().contains(q);
      }).toList();
    }
    _applySort(filtered, _sortMode);

    if (!mounted) return;
    setState(() { _badDebts = filtered; });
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
          const Text('Customer is making a payment on a previously written-off invoice.'),
          const SizedBox(height: 12),
          Text('Written off amount: ${formatMoney(group.badDebt)}', style: const TextStyle(fontWeight: FontWeight.w600)),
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

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final double currentTotalLost = _badDebts.fold(0.0, (sum, g) => sum + g.badDebt);

    return Scaffold(
      appBar: AppBar(title: const Text('Losses & Bad Debt')),
      body: Column(children: [
        _SearchBar(
          controller: _searchCtrl,
          hint: 'Search customer or invoice...',
          onClear: () { _searchCtrl.clear(); _applyFilter(); },
          onChanged: _onSearch,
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
                      Text('Total Bad Debt', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                      const SizedBox(height: 2),
                      Text(formatMoney(currentTotalLost), style: kTabularStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    ],
                  ),
                ),
                Text('${_badDebts.length} inv', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
        ),
        Expanded(
          child: _badDebts.isEmpty
              ? const Center(child: Text('No bad debt recorded. Awesome!', style: TextStyle(color: Colors.green, fontSize: 16)))
              : ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left),
            itemCount: _badDebts.length,
            itemBuilder: (_, i) {
              final g = _badDebts[i];
              return AppUI.accentCard(
                context,
                accentColor: Colors.redAccent,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(g.contractor, style: TextStyle(fontWeight: FontWeight.w700, fontSize: s.isCompact ? 14.5 : 15.5))),
                    if (g.orderId != null) Text(g.invoiceNumber.isNotEmpty ? g.invoiceNumber : (g.proformaNumber.isNotEmpty ? g.proformaNumber : 'ORD-${g.orderId}'), style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 12.5, fontWeight: FontWeight.w500)),
                  ]),
                  const SizedBox(height: 4),
                  Text('Out: ${DatabaseHelper.formatDateString(g.checkoutDate)}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
                  Divider(height: s.isCompact ? 12 : 16),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Total Billed:', style: TextStyle(fontSize: 12.5)), Text(formatMoney(g.grandTotal), style: kTabularStyle.copyWith(fontSize: 12.5)),
                  ]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Written Off (Bad Debt):', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.redAccent, fontSize: 12.5)),
                    Text(formatMoney(g.badDebt), style: kTabularStyle.copyWith(fontWeight: FontWeight.w700, color: Colors.redAccent, fontSize: 12.5)),
                  ]),
                  SizedBox(height: s.gapSm),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('Recover Funds'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.withValues(alpha: 0.2),
                        foregroundColor: Colors.green,
                      ),
                      onPressed: () => _recoverFunds(g),
                    ),
                  ),
                ]),
              );
            },
          ),
        ),
      ]),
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
  final isDelete = confirmLabel.toLowerCase().contains('delete') || confirmLabel.toLowerCase().contains('cancel') || title.toLowerCase().contains('delete') || title.toLowerCase().contains('cancel');
  final result = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Row(
        children: [
          Icon(isDelete ? Icons.warning_amber_rounded : Icons.help_outline_rounded, color: isDelete ? Colors.redAccent : Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep / Cancel')),
        ElevatedButton(
          style: isDelete ? ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white) : null,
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
                const Text('Select Paper Format', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                          const Text('A4 Sheet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text('Full Page', style: TextStyle(fontSize: 11, color: Theme.of(ctx).textTheme.bodySmall?.color)),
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
                          const Text('57mm Thermal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 2),
                          Text('Pocket Receipt', style: TextStyle(fontSize: 11, color: Theme.of(ctx).textTheme.bodySmall?.color)),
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
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: initialIndex,
    child: Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 16.0),
          child: Text('POs & Bills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        bottom: AppUI.pillTabBar(
          context,
          const [Tab(text: 'PURCHASE ORDER'), Tab(text: 'VENDOR BILL')],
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
    final dropdownVal = isAP ? 'Purchase Docs (A/P)' : 'Sales Docs (A/R)';

    return DefaultTabController(
      key: ValueKey('doc_mgr_$dropdownVal'),
      length: 2,
      initialIndex: widget.initialIndex,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: Text(isAP ? 'Purchase Docs' : 'Sales Docs', overflow: TextOverflow.ellipsis),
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
                ? const [Tab(text: 'PURCHASE ORDERS'), Tab(text: 'VENDOR BILLS')]
                : const [Tab(text: 'PROFORMAS'), Tab(text: 'FINAL INVOICES')],
          ),
        ),
        body: TabBarView(
          children: isAP
              ? const [
                  UniversalDocumentListScreen(kind: DocumentListKind.purchaseOrder, isTab: true),
                  UniversalDocumentListScreen(kind: DocumentListKind.vendorBill, isTab: true),
                ]
              : const [
                  UniversalDocumentListScreen(kind: DocumentListKind.proforma, isTab: true),
                  UniversalDocumentListScreen(kind: DocumentListKind.finalInvoice, isTab: true),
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
  final String partyName;
  final String docNumber;
  final String refNumber;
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
    required this.partyName,
    required this.docNumber,
    this.refNumber = '',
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
    DocumentListKind.vendorBill => 'Vendor Bills',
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
    DocumentListKind.vendorBill => 'No vendor bill documents found.',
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
          final refText = [
            if (isSaleOrder) 'Sales Order',
            if (custRef.isNotEmpty) 'PO: $custRef',
          ].join(' • ');
          entries.add(_DocEntry(
            id: orderId,
            partyName: name,
            docNumber: docNum,
            refNumber: refText,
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
            if (g.isSale) 'Direct Sale',
            if (!g.isSale && g.proformaNumber.isNotEmpty) g.proformaNumber,
            if (g.customerRefNo.isNotEmpty) 'PO: ${g.customerRefNo}',
          ].join(' • ');
          entries.add(_DocEntry(
            id: orderId,
            partyName: name,
            docNumber: docNum,
            refNumber: invRefs,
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
          final refNum = [
            if (isVendorRental) 'Hire-In',
            if (baseRef.isNotEmpty) baseRef,
          ].join(' • ');
          final eff = DatabaseHelper.effectivePOFinancials(po);
          final gt = eff.grandTotal;
          final bal = eff.balance;
          final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
          final statusColor = isVendorBill ? (bal.abs() > 0.01 ? Colors.orange : Colors.green) : null;
          final rawDate = isVendorBill && (po['receivedDate'] as String? ?? '').isNotEmpty
              ? po['receivedDate'] as String
              : po['orderDate'] as String?;

          entries.add(_DocEntry(
            id: poId,
            partyName: name,
            docNumber: docNum,
            refNumber: refNum,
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
                ? (isVendorBill ? 'Vendor Rental Bill Preview ($docNum)' : 'Hire-In Preview ($docNum)')
                : (isVendorBill ? 'Vendor Bill Preview ($docNum)' : 'PO Preview ($docNum)'),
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
                ? const Center(child: CircularProgressIndicator())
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
                              refNumber: e.refNumber,
                              dateText: e.dateText,
                              amountText: e.amountText,
                              amountColor: e.statusColor,
                              statusColor: e.statusColor,
                              isCancelled: e.isCancelled,
                              attachmentCount: e.attachmentCount,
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
  const SettingsScreen({super.key, this.isFdroid});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _iconChannel = MethodChannel('com.wjust4435.rental_manager/icon');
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

  Future<void> _changeAppIcon(String iconKey) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _iconChannel.invokeMethod('setIcon', {'iconKey': iconKey});
      await appSettingsNotifier.setAppIcon(iconKey);
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(iconKey == 'icon2' ? 'App icon reset to default.' : 'App icon changed successfully.'), duration: const Duration(seconds: 2)));
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text('Failed to change icon: $e')));
    }
  }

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

  void _showPrivacyDialog() => AppUI.showInfoDialog(
    context,
    title: 'Privacy & Terms',
    content: SingleChildScrollView(
      child: Text(
        'Offline-First & Data Handling:\n'
        '• All business records (inventory, orders, ledgers, attachments) are stored locally in SQLite on your device.\n'
        '• No cloud sync, analytics, ads, or background network activity.\n'
        '• ${_isFdroid ? 'This F-Droid build disables in-app update checks; updates are managed directly by F-Droid.' : 'Internet permission is used ONLY when you manually tap "Check for Updates", making a read-only request to public GitHub/GitLab release APIs (no business data is sent).'}\n\n'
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

  String _fontSubtitle(AppSettingsNotifier s) {
    if (s.fontFamily == 'Roboto') return 'Roboto';
    return 'Aptos Narrow (Default)';
  }

  Future<void> _checkForUpdates() async {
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
    final compact = s.isCompact;
    final tm = themeModeNotifier.mode;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Scrollbar(
        child: ListView(
          padding: EdgeInsets.only(bottom: 24 + bottomInset),
          children: [
            _hdr('APPEARANCE', compact),
            _tile(compact: compact, i: tm == ThemeMode.light ? Icons.light_mode : tm == ThemeMode.dark ? Icons.dark_mode : Icons.brightness_auto, t: 'Theme', s: tm == ThemeMode.light ? 'Light' : tm == ThemeMode.dark ? 'Dark' : 'System', onTap: () => themeModeNotifier.setMode(tm == ThemeMode.system ? ThemeMode.light : tm == ThemeMode.light ? ThemeMode.dark : ThemeMode.system)),
            _tile(compact: compact, i: Icons.app_shortcut, t: 'App Icon', s: 'Change home screen icon', onTap: () => AppUI.showSelectionDialog<String>(context, title: 'Choose App Icon', currentValue: s.appIcon, options: const [(value: 'icon1', title: 'Icon Variant 1', subtitle: null, icon: null, iconColor: null), (value: 'icon2', title: 'Icon Variant 2 (Default)', subtitle: null, icon: null, iconColor: null), (value: 'icon3', title: 'Icon Variant 3', subtitle: null, icon: null, iconColor: null)], onSelected: _changeAppIcon)),
            _tile(compact: compact, i: Icons.density_medium, t: 'UI Density', s: s.isCompact ? 'Compact (Default)' : 'Comfortable', onTap: () => AppUI.showSelectionDialog<String>(context, title: 'UI Density', currentValue: s.cardDensity, options: const [(value: 'compact', title: 'Compact (Default)', subtitle: 'High-density layout for menus, dashboard & cards', icon: null, iconColor: null), (value: 'comfortable', title: 'Comfortable', subtitle: 'Relaxed padding & taller controls', icon: null, iconColor: null)], onSelected: s.setCardDensity)),
            _swt(compact: compact, i: Icons.unfold_more_outlined, t: 'Tap-to-Expand Card Breakdown', s: 'Tap order & PO cards to expand or collapse financial details', v: s.expandOrderCardBreakdown, onChange: s.setExpandOrderCardBreakdown),
            _tile(compact: compact, i: Icons.text_fields, t: 'Font Size', s: s.fontSize == 'small' ? 'Small (90%)' : s.fontSize == 'large' ? 'Large (115%)' : 'Medium (100% Default)', onTap: () => AppUI.showSelectionDialog<String>(context, title: 'Font Size', currentValue: s.fontSize, options: const [(value: 'small', title: 'Small', subtitle: '90%', icon: null, iconColor: null), (value: 'medium', title: 'Medium (Default)', subtitle: '100%', icon: null, iconColor: null), (value: 'large', title: 'Large', subtitle: '115%', icon: null, iconColor: null)], onSelected: s.setFontSize)),
            _tile(compact: compact, i: Icons.font_download_outlined, t: 'Font Style', s: _fontSubtitle(s), onTap: () => AppUI.showSelectionDialog<String>(context, title: 'App & PDF Font Style', currentValue: s.fontFamily, options: const [(value: 'IBMPlexSansCondensed', title: 'Aptos Narrow (Default)', subtitle: 'Condensed high-density typography', icon: null, iconColor: null), (value: 'Roboto', title: 'Roboto', subtitle: 'Standard Material typography', icon: null, iconColor: null)], onSelected: s.setFontFamily)),
            const Divider(height: 1),

            _hdr('BUSINESS', compact),
            _tile(
              compact: compact,
              i: Icons.currency_exchange,
              t: 'Region, Currency & Bank',
              s: '${regionMeta(s.activeCountryCode)['name']} (${s.currencySymbol}) — Set per business',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessInfoScreen())),
            ),
            _tile(compact: compact, i: Icons.warning_amber_rounded, t: 'Open Rental Alert', s: 'Flag active rentals (no due date) after ${s.overdueDays} days', onTap: _showOverdueDaysDialog),
            _tile(compact: compact, i: Icons.price_check_outlined, t: 'Payment Tolerance (Round-Off)', s: s.paymentTolerance <= 0 ? 'Disabled (Exact payment required)' : 'Auto-clear ±${formatMoney(s.paymentTolerance)} difference', onTap: _showPaymentToleranceDialog),
            _tile(compact: compact, i: Icons.badge_outlined, t: 'Customer Auto-ID', s: 'Prefix: ${s.customerPrefix} (Next: ${s.customerPrefix}${s.customerSequence.toString().padLeft(4, '0')})', onTap: () => _showPartyPrefixDialog(partyType: 'Customer')),
            _tile(compact: compact, i: Icons.storefront_outlined, t: 'Supplier Auto-ID', s: 'Prefix: ${s.supplierPrefix} (Next: ${s.supplierPrefix}${s.supplierSequence.toString().padLeft(4, '0')})', onTap: () => _showPartyPrefixDialog(partyType: 'Supplier')),
            _swt(compact: compact, i: Icons.draw_outlined, t: 'Proforma Signatures', s: 'Show signature lines on Proforma PDFs', v: s.showProformaSignatures, onChange: s.setShowProformaSignatures),
            _swt(compact: compact, i: Icons.draw, t: 'Invoice Signatures', s: 'Show signature lines on Final Invoices', v: s.showInvoiceSignatures, onChange: s.setShowInvoiceSignatures),
            _swt(compact: compact, i: Icons.image_outlined, t: 'Logo on 57mm Thermal', s: 'Print business logo on 57mm thermal receipts', v: s.showLogoOnThermal, onChange: s.setShowLogoOnThermal),
            _swt(compact: compact, i: Icons.edit_document, t: 'Allow Invoice Editing', s: 'Modify finalized Invoices & received Vendor Bills', v: s.allowFinalInvoiceEditing, onChange: s.setAllowFinalInvoiceEditing),
            const Divider(height: 1),

            _hdr('DASHBOARD', compact),
            _swt(compact: compact, i: Icons.leaderboard_outlined, t: 'Top Customers by Revenue', s: 'Show Top 5 list on dashboard', v: s.showTopCustomersByRevenue, onChange: s.setShowTopCustomersByRevenue),
            _swt(compact: compact, i: Icons.history, t: 'Payment History Time Stamp', s: 'Show time (AM/PM) in Payment History', v: s.showPaymentHistoryTime, onChange: s.setShowPaymentHistoryTime),
            const Divider(height: 1),

            _hdr('NOTIFICATIONS', compact),
            _swt(compact: compact, i: Icons.alarm_on, t: 'Overdue Alert', s: 'Alert for unreturned rentals (> ${s.overdueDays} days) & overdue PO deliveries', v: s.notifyOverdue, onChange: s.setNotifyOverdue),
            _swt(compact: compact, i: Icons.payments_outlined, t: 'Pending Payment Reminder', s: 'Remind about due unpaid invoices & vendor bills', v: s.notifyPendingPayments, onChange: s.setNotifyPendingPayments),
            _hdr('SCHEDULED DIGESTS', compact),
            _swt(compact: compact, i: Icons.summarize_outlined, t: 'Daily Summary', s: 'Snapshot of active orders, A/R & A/P dues', v: s.notifySummary, onChange: s.setNotifySummary),
            _infoBox('Fires once per app open, at most once per day.', compact),
            const Divider(height: 1),

            _hdr('REGIONAL', compact),
            _tile(
              compact: compact,
              i: Icons.pin_outlined,
              t: 'Number Format',
              s: _numberFormatSubtitle(s),
              onTap: () => AppUI.showSelectionDialog<String>(
                context,
                title: 'Number Format',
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
            _tile(compact: compact, i: Icons.date_range_outlined, t: 'Date Format', s: 'Currently: ${s.dateFormat}', onTap: () => AppUI.showSelectionDialog<String>(context, title: 'Date Format', currentValue: s.dateFormat, options: const [(value: 'dd/MMM/yyyy', title: 'dd/MMM/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'dd/MM/yyyy', title: 'dd/MM/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'MM/dd/yyyy', title: 'MM/dd/yyyy', subtitle: null, icon: null, iconColor: null), (value: 'yyyy-MM-dd', title: 'yyyy-MM-dd', subtitle: null, icon: null, iconColor: null)], onSelected: s.setDateFormat)),
            _tile(compact: compact, i: Icons.access_time, t: 'Time Format', s: s.timeFormat == '24h' ? '24-hour' : '12-hour (AM/PM)', onTap: () => AppUI.showSelectionDialog<String>(context, title: 'Time Format', currentValue: s.timeFormat, options: const [(value: '12h', title: '12-hour (AM/PM)', subtitle: null, icon: null, iconColor: null), (value: '24h', title: '24-hour', subtitle: null, icon: null, iconColor: null)], onSelected: s.setTimeFormat)),
            const Divider(height: 1),

            _hdr('ABOUT', compact),
            ListTile(leading: Icon(Icons.construction, color: Theme.of(context).colorScheme.primary), title: const Text('Rental Manager', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('Version $kAppVersion  |  Database v${DatabaseHelper._dbVersion}')),
            if (!_isFdroid)
              _tile(
                compact: compact,
                i: Icons.system_update_alt_rounded,
                t: 'Check for Updates',
                s: _checkingUpdate ? 'Checking GitHub & GitLab...' : 'Check GitHub & GitLab for new releases',
                trail: _checkingUpdate
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.chevron_right, size: 20),
                onTap: _checkingUpdate ? null : _checkForUpdates,
              ),
            _tile(compact: compact, i: Icons.privacy_tip_outlined, t: 'Privacy & Terms', s: _isFdroid ? 'Offline-first policy & terms' : 'Offline-first policy, update notice & terms', onTap: _showPrivacyDialog),
            _tile(compact: compact, i: Icons.share, t: 'Tell a Friend', s: 'Share the app with others', onTap: () => Share.share('Check out Rental Manager, a great offline tool for tracking inventory and invoices: https://rental-manager-ab0a02.gitlab.io/')),
          ],
        ),
      ),
    );
  }
}
