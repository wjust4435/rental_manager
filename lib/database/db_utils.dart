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
