//---------------------------------------------------------------------
// Rental Manager — Pure-Dart OOXML (.xlsx) Multi-Sheet Workbook Writer
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Cell style indices mapped in `xl/styles.xml`.
class XlsxStyle {
  static const int normal = 0;
  static const int header = 1;
  static const int title = 2;
  static const int money = 3;
  static const int moneyBold = 4;
  static const int integer = 5;
  static const int integerBold = 6;
  static const int textBold = 7;
  static const int note = 8;
  static const int percent = 9;
  static const int percentBold = 10;
}

class XlsxCell {
  final Object? value;
  final int style;

  const XlsxCell(this.value, {this.style = XlsxStyle.normal});
  const XlsxCell.text(String text, {bool bold = false, int? style})
      : value = text,
        style = style ?? (bold ? XlsxStyle.textBold : XlsxStyle.normal);
  const XlsxCell.header(String text)
      : value = text,
        style = XlsxStyle.header;
  const XlsxCell.title(String text)
      : value = text,
        style = XlsxStyle.title;
  const XlsxCell.money(num amount, {bool bold = false})
      : value = amount,
        style = bold ? XlsxStyle.moneyBold : XlsxStyle.money;
  const XlsxCell.integer(int count, {bool bold = false})
      : value = count,
        style = bold ? XlsxStyle.integerBold : XlsxStyle.integer;
  const XlsxCell.percent(num rate, {bool bold = false})
      : value = rate,
        style = bold ? XlsxStyle.percentBold : XlsxStyle.percent;
}

class XlsxSheet {
  final String name;
  final List<List<XlsxCell>> rows;
  final List<double> columnWidths;
  final bool freezeHeaderRow;

  const XlsxSheet({
    required this.name,
    required this.rows,
    this.columnWidths = const [],
    this.freezeHeaderRow = false,
  });
}

/// Generates standards-compliant multi-sheet `.xlsx` files using the
/// project's existing `archive` (`^4.0.9`) dependency — avoiding conflicts
/// with `package:excel` (which caps `archive` to `<4.0.0`).
class XlsxWriter {
  static String sanitizeSheetName(String raw, {Set<String>? used}) {
    var cleaned = raw
        .replaceAll(RegExp(r'[:\\/?*\[\]]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) cleaned = 'Sheet';
    if (cleaned.length > 31) cleaned = cleaned.substring(0, 31).trim();
    if (used != null) {
      var candidate = cleaned;
      var suffix = 2;
      while (used.contains(candidate.toLowerCase())) {
        final tail = ' ($suffix)';
        final maxBase = 31 - tail.length;
        candidate = '${cleaned.length > maxBase ? cleaned.substring(0, maxBase).trim() : cleaned}$tail';
        suffix++;
      }
      used.add(candidate.toLowerCase());
      return candidate;
    }
    return cleaned;
  }

  /// Neutralizes Excel/Sheets formula injection on untrusted text values.
  static String _safeText(String input) {
    final cleaned = input.replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '');
    if (cleaned.isEmpty) return '';
    final trimmed = cleaned.trimLeft();
    if (trimmed.isEmpty) return cleaned;
    final first = trimmed[0];
    if (first == '=' || first == '+' || first == '@' || cleaned[0] == '\t' || cleaned[0] == '\r') {
      return "'$cleaned";
    }
    if (first == '-' && trimmed.length > 1 && RegExp(r'[A-Za-z(+@=0-9]').hasMatch(trimmed[1])) {
      // Allow plain negative numbers (e.g. -12.50) while neutralizing formula expressions (e.g. -1+1, -=cmd)
      final isPlainNumber = RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(trimmed);
      if (!isPlainNumber) return "'$cleaned";
    }
    return cleaned;
  }

  static String _xmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String _colRef(int colIndexZeroBased) {
    var n = colIndexZeroBased + 1;
    final buf = StringBuffer();
    while (n > 0) {
      final rem = (n - 1) % 26;
      buf.writeCharCode(65 + rem);
      n = (n - 1) ~/ 26;
    }
    return buf.toString().split('').reversed.join();
  }

  static Uint8List encode(List<XlsxSheet> rawSheets) {
    final sheets = rawSheets.isEmpty
        ? [const XlsxSheet(name: 'Report', rows: [])]
        : rawSheets;

    final usedNames = <String>{};
    final sheetNames = sheets
        .map((s) => sanitizeSheetName(s.name, used: usedNames))
        .toList();

    final archive = Archive();
    void addXml(String path, String xml) {
      final bytes = utf8.encode(xml);
      archive.addFile(ArchiveFile.bytes(path, bytes));
    }

    // 1. [Content_Types].xml
    final ctBuf = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">')
      ..write('<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>')
      ..write('<Default Extension="xml" ContentType="application/xml"/>')
      ..write('<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>')
      ..write('<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>');
    for (var i = 0; i < sheets.length; i++) {
      ctBuf.write('<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>');
    }
    ctBuf.write('</Types>');
    addXml('[Content_Types].xml', ctBuf.toString());

    // 2. _rels/.rels
    addXml(
      '_rels/.rels',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>',
    );

    // 3. xl/workbook.xml
    final wbBuf = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" ')
      ..write('xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">')
      ..write('<sheets>');
    for (var i = 0; i < sheetNames.length; i++) {
      wbBuf.write('<sheet name="${_xmlEscape(sheetNames[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    }
    wbBuf.write('</sheets></workbook>');
    addXml('xl/workbook.xml', wbBuf.toString());

    // 4. xl/_rels/workbook.xml.rels
    final relBuf = StringBuffer()
      ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
      ..write('<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');
    for (var i = 0; i < sheets.length; i++) {
      relBuf.write('<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>');
    }
    relBuf
      ..write('<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
      ..write('</Relationships>');
    addXml('xl/_rels/workbook.xml.rels', relBuf.toString());

    // 5. xl/styles.xml (clean neutral CPA palette, right-aligned tabular numbers)
    addXml(
      'xl/styles.xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<numFmts count="3">'
      '<numFmt numFmtId="164" formatCode="#,##0.00;-#,##0.00;0.00"/>'
      '<numFmt numFmtId="165" formatCode="#,##0;-#,##0;0"/>'
      '<numFmt numFmtId="166" formatCode="0.00&quot;%&quot;"/>'
      '</numFmts>'
      '<fonts count="4">'
      '<font><sz val="10"/><name val="Calibri"/><color rgb="FF111827"/></font>'
      '<font><b/><sz val="10"/><name val="Calibri"/><color rgb="FF111827"/></font>'
      '<font><b/><sz val="13"/><name val="Calibri"/><color rgb="FF111827"/></font>'
      '<font><i/><sz val="9"/><name val="Calibri"/><color rgb="FF4B5563"/></font>'
      '</fonts>'
      '<fills count="3">'
      '<fill><patternFill patternType="none"/></fill>'
      '<fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFE5E7EB"/><bgColor indexed="64"/></patternFill></fill>'
      '</fills>'
      '<borders count="2">'
      '<border><left/><right/><top/><bottom/><diagonal/></border>'
      '<border><left/><right/><top style="thin"><color rgb="FF9CA3AF"/></top><bottom style="thin"><color rgb="FF9CA3AF"/></bottom><diagonal/></border>'
      '</borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="11">'
      // 0: normal
      '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
      // 1: header
      '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment vertical="center" wrapText="1"/></xf>'
      // 2: title
      '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      // 3: money
      '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      // 4: moneyBold
      '<xf numFmtId="164" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      // 5: integer
      '<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      // 6: integerBold
      '<xf numFmtId="165" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      // 7: textBold
      '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      // 8: note
      '<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
      // 9: percent
      '<xf numFmtId="166" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      // 10: percentBold
      '<xf numFmtId="166" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyNumberFormat="1" applyAlignment="1"><alignment horizontal="right"/></xf>'
      '</cellXfs>'
      '</styleSheet>',
    );

    // 6. xl/worksheets/sheetN.xml
    for (var i = 0; i < sheets.length; i++) {
      final sheet = sheets[i];
      final buf = StringBuffer()
        ..write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>')
        ..write('<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">');

      if (sheet.freezeHeaderRow) {
        buf.write('<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>');
      }

      if (sheet.columnWidths.isNotEmpty) {
        buf.write('<cols>');
        for (var c = 0; c < sheet.columnWidths.length; c++) {
          final w = sheet.columnWidths[c].clamp(6.0, 64.0).toStringAsFixed(1);
          buf.write('<col min="${c + 1}" max="${c + 1}" width="$w" customWidth="1"/>');
        }
        buf.write('</cols>');
      }

      buf.write('<sheetData>');
      for (var r = 0; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        buf.write('<row r="${r + 1}">');
        for (var c = 0; c < row.length; c++) {
          final cell = row[c];
          final ref = '${_colRef(c)}${r + 1}';
          final v = cell.value;
          if (v == null) {
            continue;
          } else if (v is num && v.isFinite) {
            final cleaned = v == 0 ? 0 : v;
            buf.write('<c r="$ref" s="${cell.style}"><v>$cleaned</v></c>');
          } else {
            final escaped = _xmlEscape(_safeText(v.toString()));
            buf.write('<c r="$ref" t="inlineStr" s="${cell.style}"><is><t xml:space="preserve">$escaped</t></is></c>');
          }
        }
        buf.write('</row>');
      }
      buf.write('</sheetData></worksheet>');
      addXml('xl/worksheets/sheet${i + 1}.xml', buf.toString());
    }

    return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
  }
}
