//---------------------------------------------------------------------
// Rental Manager — Pure Database Date, Sequence & Fiscal Utilities
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

String dbIsoDate(DateTime dt) => dt.toIso8601String();

String dbIsoNow() => DateTime.now().toIso8601String();

DateTime? dbSafeParseDate(dynamic s) {
  if (s == null) return null;
  final v = s.toString();
  if (v.isEmpty) return null;
  try {
    return DateTime.parse(v);
  } catch (_) {
    return null;
  }
}

String dbGetFiscalYear(DateTime date, int fyStartMonth) {
  if (date.month >= fyStartMonth) {
    return date.year.toString();
  }
  return (date.year - 1).toString();
}

String dbComputeDueDate(String baseIso, int? termDays) {
  if (termDays == null || termDays < 0) return '';
  final dt = dbSafeParseDate(baseIso) ?? DateTime.now();
  return DateTime(dt.year, dt.month, dt.day + termDays).toIso8601String();
}

/// Case-insensitive check for non-cash Credit/Debit Note settlement methods.
bool dbIsNonCashNoteMethod(String? method) {
  final m = (method ?? '').trim().toLowerCase();
  return m == 'credit note' || m == 'debit note';
}

/// Case-insensitive check for Credit Note settlement method.
bool dbIsCreditNoteMethod(String? method) =>
    (method ?? '').trim().toLowerCase() == 'credit note';

/// Case-insensitive check for Debit Note settlement method.
bool dbIsDebitNoteMethod(String? method) =>
    (method ?? '').trim().toLowerCase() == 'debit note';

/// Canonical note method string stored in payment_logs / vendor_payment_logs.
String dbNoteMethodLabel({required bool isVendor}) =>
    isVendor ? 'Debit Note' : 'Credit Note';

/// Decimal-safe half-away-from-zero rounding to 2 decimal places (currency minor units).
/// Guards against IEEE-754 drift (e.g. `1.005 * 100 == 100.49999999999999`) and suppresses `-0.00`.
double dbRoundMoney(num value) {
  final d = value.toDouble();
  if (!d.isFinite || d == 0.0) return 0.0;
  final sign = d < 0 ? -1.0 : 1.0;
  final scaled = (d.abs() * 100.0) + 0.5 + 1e-9;
  final rounded = (scaled.floorToDouble() / 100.0) * sign;
  return rounded == 0.0 ? 0.0 : rounded;
}
