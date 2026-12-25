//---------------------------------------------------------------------
// Rental Manager — CPA PDF Generation Service (A4 & 57mm Thermal)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../main.dart';

/// CPA-compliant A4 and 57mm thermal PDF document generator for A/R (Proformas
/// & Final Invoices) and A/P (Purchase Orders, Vendor Bills & Hire-In Bills).
class PdfService {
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

  static Future<Map<String, dynamic>> _preparePdfTheme(
    Map<String, dynamic> biz,
    Map<String, dynamic> tax,
    double fs,
    bool is57mm, {
    bool showTaxReg = false,
  }) async {
    final fonts = await _loadPdfFonts();
    final logoBytes = (!is57mm || appSettingsNotifier.showLogoOnThermal)
        ? await DatabaseHelper.getVerifiedBusinessLogoBytes()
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

    final currCode = DatabaseHelper.getCurrencyCode(
      (biz['currencySymbol'] as String? ?? appSettingsNotifier.currencySymbol),
      countryCode: countryCode,
    );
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
    final db = await DatabaseHelper.getDatabase();
    final order = await db.ordersDao.getOrderById(orderId);
    if (order == null) throw Exception('Order #$orderId not found.');
    final rentals = await DatabaseHelper.getRentalsByOrder(orderId);
    final biz = await DatabaseHelper.getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final custId = order['customerId'] as int?;
    var cust = custId != null ? await db.partiesDao.getPartyById(custId) : null;
    cust ??= await db.partiesDao.getPartyByName((order['customerName'] as String?) ?? '');
    final custTaxRegNo = cust?['taxRegNo'] as String? ?? '';
    final custEmail = cust?['email'] as String? ?? '';
    final custDisplayName = (cust?['name'] as String? ?? '').trim().isNotEmpty
        ? (cust!['name'] as String)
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
    final tax = DatabaseHelper.buildTaxSettings(effectiveType, orderTaxMode, orderTaxRate, effectiveBizRegNo, countryCode: countryCode);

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
      final uomRaw = (r['unit'] as String? ?? '').trim();
      final qtyStr = uomRaw.isNotEmpty ? '${r['qty'] ?? 0} $uomRaw' : (r['qty'] ?? 0).toString();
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
            'Date: ${DatabaseHelper.formatDateString(order['createdDate'] as String? ?? '')}',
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
    final db = await DatabaseHelper.getDatabase();
    final order = await db.ordersDao.getOrderById(orderId);
    if (order == null) throw Exception('Order #$orderId not found.');
    final rentals = await DatabaseHelper.getRentalsByOrder(orderId);
    final biz = await DatabaseHelper.getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final custId = order['customerId'] as int?;
    var cust = custId != null ? await db.partiesDao.getPartyById(custId) : null;
    cust ??= await db.partiesDao.getPartyByName((order['customerName'] as String?) ?? '');
    final custTaxRegNo = cust?['taxRegNo'] as String? ?? '';
    final custEmail = cust?['email'] as String? ?? '';
    final custDisplayName = (cust?['name'] as String? ?? '').trim().isNotEmpty
        ? (cust!['name'] as String)
        : (order['customerName'] as String? ?? '');
    final group = RentalGroup(orderId: orderId, items: rentals.map((r) => {
      ...r,
      'taxType': (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] : (order['taxType'] ?? 'none'),
      'taxRate': r['taxRate'] ?? (order['taxRate'] ?? 0.0),
      'taxMode': (r['taxMode'] as String?)?.isNotEmpty == true ? r['taxMode'] : (order['taxMode'] ?? 'exclusive'),
      'taxRegNo': (order['taxRegNo'] as String? ?? '').trim().isNotEmpty ? order['taxRegNo'] : (biz['taxRegNo'] ?? ''),
    }).toList());
    final logs = (await DatabaseHelper.getPaymentLogsForGroups([group])).values.firstOrNull ?? [];

    final is57mm = pageSize == '57mm';
    final isSale = (order['orderType'] as String? ?? 'rental').toLowerCase() == 'sale';
    final isCancelled = rentals.any((r) => (r['isCancelled'] as int? ?? 0) == 1);
    final orderTaxType = order['taxType'] as String? ?? 'none';
    final orderTaxMode = order['taxMode'] as String? ?? 'exclusive';
    final orderTaxRate = (order['taxRate'] as num?)?.toDouble() ?? 0.0;
    final bizTaxRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final orderTaxRegNoRaw = (order['taxRegNo'] as String? ?? '').trim();
    final effectiveBizRegNo = orderTaxRegNoRaw.isNotEmpty ? orderTaxRegNoRaw : bizTaxRegNo;
    final tax = DatabaseHelper.buildTaxSettings(orderTaxType, orderTaxMode, orderTaxRate, effectiveBizRegNo, countryCode: countryCode);

    final fin = group.calculateFinancialBreakdown();
    final slabs = fin['slabs'] as List<Map<String, dynamic>>;
    final hasAnyLineTax = slabs.isNotEmpty || (fin['taxAmount'] as double) > 0;
    final effectiveHeaderTax = hasAnyLineTax && tax['enabled'] != true
        ? DatabaseHelper.buildTaxSettings(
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
      final rawLineTotal = RentalUtils.calculateLineRent(r);
      final penAmt = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
      final lineTaxSettings = DatabaseHelper.buildTaxSettings(
        group.lineTaxType(r),
        group.lineTaxMode(r),
        group.lineTaxRate(r),
        group.taxRegNo,
      );
      final ded = RentalGroup.lineDeductionBreakdown(r, rawLineTotal + penAmt, lineTaxSettings);
      final isLineInclusive = (lineTaxSettings['mode'] as String? ?? 'exclusive') == 'inclusive';
      final lineTotal = (rawLineTotal - (isLineInclusive ? ded.grossDrop : ded.baseRev)).clamp(0.0, double.infinity);
      lineSubtotal += lineTotal;
      totalPenalty += penAmt;

      final dmgQty = (r['damagedQty'] as int?) ?? 0;
      final rejSuffix = (isSale && dmgQty > 0) ? ' ($dmgQty Rej)' : '';
      final tCode = (r['taxCode'] as String? ?? '').trim();
      final itemTitle = '${tCode.isNotEmpty ? '${r['itemName']} ($tCode)' : '${r['itemName']}'}$rejSuffix';
      final outStr = DatabaseHelper.formatDateString(r['checkoutDate'] as String?);
      final retStr = DatabaseHelper.formatDateString(r['returnDate'] as String?);
      final itemCellA4 = isSale
          ? itemTitle
          : (outStr.isNotEmpty || retStr.isNotEmpty
              ? '$itemTitle\n$outStr - ${retStr.isEmpty ? 'Active' : retStr}'
              : itemTitle);
      final itemTitle57mm = isSale ? itemTitle : '$itemTitle | Ret: $retStr';
      final uomRaw = (r['unit'] as String? ?? '').trim();
      final qtyStr = uomRaw.isNotEmpty ? '${r['qty'] ?? 0} $uomRaw' : (r['qty'] ?? 0).toString();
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

      final rd = DatabaseHelper.safeParseDate(r['returnDate']);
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
      final double totalSlabTax = slabs.isNotEmpty
          ? slabs.fold(0.0, (s, sl) => s + (sl['tax'] as num).toDouble())
          : totalTaxAmount;
      final firstType = slabs.isNotEmpty ? (slabs.first['type'] as String) : 'gst';
      final firstMode = slabs.isNotEmpty ? (slabs.first['mode'] as String) : 'exclusive';
      final modeTag = firstMode == 'inclusive' ? ' incl.' : '';

      if (firstType == 'gst' && countryCode == 'IN') {
        bool isInterState = false;
        if (effectiveBizRegNo.length >= 2 && custTaxRegNo.length >= 2) {
          if (effectiveBizRegNo.substring(0, 2) != custTaxRegNo.substring(0, 2)) {
            isInterState = true;
          }
        }
        if (isInterState) {
          taxRows.add(finRow('IGST$modeTag:', '+ ${formatMoney(totalSlabTax)}'));
        } else {
          final halfTax = totalSlabTax / 2;
          taxRows.add(finRow('CGST$modeTag:', '+ ${formatMoney(halfTax)}'));
          taxRows.add(finRow('SGST$modeTag:', '+ ${formatMoney(halfTax)}'));
        }
      } else {
        taxRows.add(finRow('${DatabaseHelper.taxLabel(firstType)}$modeTag:', '+ ${formatMoney(totalSlabTax)}'));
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

    final noteAllocs = await DatabaseHelper.getNoteAllocationsForTargetDoc('order', orderId);

    final totalsList = <pw.Widget>[
      finRow(isSale ? 'Items Subtotal:' : 'Rentals Subtotal:', formatMoney(lineSubtotal)),
      if (totalPenalty > 0) finRow('Damage Penalties:', '+ ${formatMoney(totalPenalty)}'),
      ...taxRows,
      if (discount > 0) finRow(isSale ? 'Deduction / Discount:' : 'Settlement Discount:', '- ${formatMoney(discount)}'),
      pw.Divider(height: 6, thickness: 0.5, borderStyle: is57mm ? pw.BorderStyle.dashed : pw.BorderStyle.solid),
      finRow('TOTAL BILLED:', formatMoney(grandTotal, absolute: true), bold: true),
      if (roundOff < -0.005) finRow('Underpayment Adj.:', '- ${formatMoney(-roundOff)}'),
      if (roundOff > 0.005) finRow('Overpayment Adj.:', '+ ${formatMoney(roundOff)}'),
      if (noteAllocs.isNotEmpty) ...[
        for (final na in noteAllocs) ...[
          if (((na['amount'] as num?)?.toDouble() ?? 0.0) > 0.009)
            finRow(
              ((na['noteNumber'] as String? ?? '').trim()).isNotEmpty
                  ? 'CN(s) Applied (${(na['noteNumber'] as String).trim()}):'
                  : 'CN(s) Applied:',
              '- ${formatMoney((na['amount'] as num).toDouble())}',
            ),
        ]
      ],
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
              'Order Date: ${DatabaseHelper.formatDateString(order['createdDate'] as String? ?? '')}',
              'Delivery Date: ${finalRet == null ? 'Pending' : DatabaseHelper.formatDateFromDt(finalRet)}',
            ] else ...[
              'Order Date: ${DatabaseHelper.formatDateString(order['createdDate'] as String? ?? '')}',
              'Invoice Date: ${finalRet == null ? 'Pending' : DatabaseHelper.formatDateFromDt(finalRet)}',
            ],
            if (showTerms && termDays != null && termDays >= 0) 'Payment Terms: ${DatabaseHelper.formatPaymentTerms(termDays)}',
            if (showTerms && dueDateStr.isNotEmpty) 'Due Date: ${DatabaseHelper.formatDateString(dueDateStr)}',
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
    final db = await DatabaseHelper.getDatabase();
    final po = await db.purchaseOrdersDao.getPurchaseOrderById(poId);
    if (po == null) throw Exception('Purchase Order #$poId not found.');

    final poItems = await db.purchaseOrdersDao.getPurchaseOrderItemsWithName(poId);

    final supId = po['supplierId'] as int?;
    final supplier = (supId != null ? await db.partiesDao.getPartyById(supId) : null) ?? <String, dynamic>{};
    final biz = await DatabaseHelper.getBusinessInfo();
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
    final tax = DatabaseHelper.buildTaxSettings(effectiveTaxType, poTaxMode, 0.0, bizTaxRegNo, countryCode: countryCode);

    final eff = DatabaseHelper.effectivePOFinancials(po, explicitItems: poItems);
    final grandTotal = eff.grandTotal;
    final roundOff = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
    final subtotal = eff.subtotal;
    final taxAmount = eff.taxAmount;
    final discount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
    final amountPaid = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final balance = eff.balance;

    final paymentLogs = await db.financeDao.getVendorPaymentLogsForPo(poId);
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
                  if (hasPartialSplit && effRecDate.isNotEmpty) 'Rec: ${DatabaseHelper.formatDateString(effRecDate)}' else if (hasPartialSplit) 'Received',
                  if (dmgQty > 0) '$dmgQty Rej',
                ].join(', ')
              : (hasPartialSplit ? 'Pending' : ''));
      final nameWithCode = statusNote.isNotEmpty ? '$baseName\n($statusNote)' : baseName;
      final title57mm = statusNote.isNotEmpty ? '$baseName [$statusNote]' : baseName;
      final uomRaw = (item['unit'] as String? ?? '').trim();
      final qtyStr = uomRaw.isNotEmpty ? '$qty $uomRaw' : qty.toString();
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
    final partyTaxLabel = effectiveTaxType != 'none' ? DatabaseHelper.taxRegLabel(effectiveTaxType, countryCode: countryCode) : 'Tax ID';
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
    final double totalSlabTax = slabMap.values.fold(0.0, (s, v) => s + v);
    final double effTax = totalSlabTax > 0.009 ? totalSlabTax : taxAmount;

    if (effTax > 0.009) {
      if (effectiveTaxType == 'gst' && countryCode == 'IN') {
        final isInterState = bizTaxRegNo.length >= 2 && supplierTaxRegNo.length >= 2 &&
            bizTaxRegNo.substring(0, 2) != supplierTaxRegNo.substring(0, 2);
        if (isInterState) {
          taxRows.add(finRow('IGST$modeTag:', '+ ${formatMoney(effTax)}'));
        } else {
          final halfTax = effTax / 2;
          taxRows.add(finRow('CGST$modeTag:', '+ ${formatMoney(halfTax)}'));
          taxRows.add(finRow('SGST$modeTag:', '+ ${formatMoney(halfTax)}'));
        }
      } else {
        taxRows.add(finRow('${DatabaseHelper.taxLabel(effectiveTaxType)}$modeTag:', '+ ${formatMoney(effTax)}'));
      }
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

    final noteAllocs = await DatabaseHelper.getNoteAllocationsForTargetDoc('purchase_order', poId);

    final totalsList = <pw.Widget>[
      finRow(isVendorRental ? 'Hire Subtotal:' : 'Taxable Subtotal:', formatMoney(subtotal)),
      if (penalty > 0) finRow('Penalty:', '+ ${formatMoney(penalty)}'),
      if (discount > 0) finRow('Discount:', '- ${formatMoney(discount)}'),
      ...taxRows,
      pw.Divider(height: 6, thickness: 0.5, borderStyle: is57mm ? pw.BorderStyle.dashed : pw.BorderStyle.solid),
      finRow('GRAND TOTAL:', formatMoney(grandTotal), bold: true),
      if (roundOff < -0.005) finRow('Underpayment Adj.:', '- ${formatMoney(-roundOff)}'),
      if (roundOff > 0.005) finRow('Overpayment Adj.:', '+ ${formatMoney(roundOff)}'),
      if (noteAllocs.isNotEmpty) ...[
        for (final na in noteAllocs) ...[
          if (((na['amount'] as num?)?.toDouble() ?? 0.0) > 0.009)
            finRow(
              ((na['noteNumber'] as String? ?? '').trim()).isNotEmpty
                  ? 'DN(s) Applied (${(na['noteNumber'] as String).trim()}):'
                  : 'DN(s) Applied:',
              '- ${formatMoney((na['amount'] as num).toDouble())}',
            ),
        ]
      ],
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
    final String footerRecordText = isVendorRental ? 'Equipment Hire Record — Rental ERP' : 'Procurement Record — Rental ERP';

    final doc = pw.Document();
    final addDocPages = theme['addDocPages'] as void Function(pw.Document, bool, List<pw.Widget>);
    addDocPages(doc, isCancelled, [
        ...buildHeader(
          docTitle: docTitle,
          metaLines: [
            '${isVendorRental ? 'Hire Ref #' : 'PO #'}: $poNum',
            if (billNum.isNotEmpty) 'Bill Ref: $billNum',
            '${isVendorRental ? 'Hire Start' : 'Order Date'}: ${DatabaseHelper.formatDateString(po['orderDate'] as String? ?? '')}',
            if (!isReceived && (po['expectedDeliveryDate'] as String? ?? '').isNotEmpty)
              '${isVendorRental ? 'Exp. Return' : 'Exp. Delivery'}: ${DatabaseHelper.formatDateString(po['expectedDeliveryDate'] as String?)}',
            if (isReceived && (po['receivedDate'] as String? ?? '').isNotEmpty)
              '${isVendorRental ? 'Returned' : 'Received'}: ${DatabaseHelper.formatDateString(po['receivedDate'] as String?)}',
            if (showBillTerms && termDays != null && termDays >= 0)
              'Payment Terms: ${DatabaseHelper.formatPaymentTerms(termDays)}',
            if (showBillTerms && dueDateStr.isNotEmpty)
              'Due Date: ${DatabaseHelper.formatDateString(dueDateStr)}',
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

  /// CPA-compliant Credit Note (A/R) / Debit Note (A/P) PDF across A4 & 57mm thermal.
  static Future<Uint8List> generatePdfCreditDebitNote(
    int noteId, {
    String pageSize = 'A4',
  }) async {
    final note = await DatabaseHelper.getCreditDebitNoteById(noteId);
    if (note == null) throw Exception('Credit/Debit Note not found.');

    final biz = await DatabaseHelper.getBusinessInfo();
    final Map<String, dynamic> tax = {
      'taxType': biz['taxType'] ?? 'none',
      'taxRate': biz['taxRate'] ?? 0.0,
      'taxMode': biz['taxMode'] ?? 'exclusive',
      'taxRegNo': biz['taxRegNo'] ?? '',
    };
    final bool is57mm = pageSize == '57mm';
    final bool isAP = note['side'] == 'AP';
    final bool affectsTax = (note['affectsTax'] as int? ?? 1) == 1;
    final String status = (note['status'] as String? ?? 'issued').toLowerCase();
    final bool isVoid = status == 'voided';
    final bool isRejected = status == 'rejected';
    final bool isPending = status == 'pending';

    final String noteNo = (note['noteNumber'] as String? ?? '').trim();
    final String titleLabel = isPending
        ? (isAP ? 'DEDUCTION CLAIM (PENDING)' : 'DEDUCTION CLAIM (PENDING)')
        : (isAP ? 'DEBIT NOTE' : 'CREDIT NOTE');
    final String partyLabel = isAP ? 'VENDOR' : 'BILL TO';
    final String partyName = (note['partyName'] as String? ?? '').trim();
    final String partyTaxRegNo = (note['partyTaxRegNo'] as String? ?? '').trim();
    final String partyPhone = (note['partyPhone'] as String? ?? '').trim();
    final String partyEmail = (note['partyEmail'] as String? ?? '').trim();
    final String partyAddress = (note['partyAddress'] as String? ?? '').trim();
    final String srcLabel = (note['sourceDocLabel'] as String? ?? '').trim();
    final String srcDateRaw = (note['sourceDocDate'] as String? ?? '').trim();
    final String srcDate = srcDateRaw.isNotEmpty ? DatabaseHelper.formatDateString(srcDateRaw) : '-';
    final String issueDate = DatabaseHelper.formatDateString((note['issueDate'] as String?) ?? '');
    final String extRef = (note['externalRefNo'] as String? ?? '').trim();
    final String notes = (note['notes'] as String? ?? '').trim();
    final double subtotal = (note['subtotal'] as num?)?.toDouble() ?? 0.0;
    final double taxRate = (note['taxRate'] as num?)?.toDouble() ?? 0.0;
    final double taxAmount = (note['taxAmount'] as num?)?.toDouble() ?? 0.0;
    final double grandTotal = (note['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final double allocated = (note['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
    final double refunded = (note['refundedAmount'] as num?)?.toDouble() ?? 0.0;
    final double available = (note['availableCredit'] as num?)?.toDouble() ?? 0.0;

    final theme = await _preparePdfTheme(biz, tax, is57mm ? 7.5 : 10.0, is57mm, showTaxReg: affectsTax && taxAmount > 0);
    final ts = theme['ts'] as pw.TextStyle Function({double d, bool bold, bool italic, PdfColor color});
    final finRow = theme['finRow'] as pw.Widget Function(String, String, {bool bold});
    final build57mmItemBlock = theme['build57mmItemBlock'] as pw.Widget Function({
      required String title,
      required List<String> headers,
      required List<String> values,
      required Map<int, pw.Alignment> alignments,
      Map<int, pw.TableColumnWidth>? columnWidths,
    });
    final addDocPages = theme['addDocPages'] as void Function(pw.Document, bool, List<pw.Widget>);
    final buildDocHeader = theme['buildDocumentHeader'] as List<pw.Widget> Function({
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
    final doc = pw.Document();

    final String statusBanner = isVoid
        ? '*** VOIDED ***'
        : (isRejected ? '*** REJECTED ***' : (isPending ? '*** PENDING REVIEW ***' : (available > 0.01 ? '*** OPEN CREDIT ***' : '*** FULLY APPLIED ***')));

    final effectiveBizRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final countryCode = (biz['countryCode'] as String? ?? appSettingsNotifier.activeCountryCode).trim();
    final effectiveTaxType = ((tax['type'] as String?) ?? 'none').trim().toLowerCase();
    final bool isGst = effectiveTaxType == 'gst';
    final taxRows = <pw.Widget>[];

    if (affectsTax && taxAmount > 0.009) {
      if (isGst && countryCode == 'IN') {
        bool isInterState = false;
        if (effectiveBizRegNo.length >= 2 && partyTaxRegNo.length >= 2) {
          if (effectiveBizRegNo.substring(0, 2) != partyTaxRegNo.substring(0, 2)) {
            isInterState = true;
          }
        }
        if (isInterState) {
          taxRows.add(finRow('IGST (${taxRate.toStringAsFixed(taxRate == taxRate.roundToDouble() ? 0 : 1)}%):', '+ ${formatMoney(taxAmount)}'));
        } else {
          final halfRate = taxRate / 2;
          final halfTax = taxAmount / 2;
          taxRows.add(finRow('CGST (${halfRate.toStringAsFixed(halfRate == halfRate.roundToDouble() ? 0 : 1)}%):', '+ ${formatMoney(halfTax)}'));
          taxRows.add(finRow('SGST (${halfRate.toStringAsFixed(halfRate == halfRate.roundToDouble() ? 0 : 1)}%):', '+ ${formatMoney(halfTax)}'));
        }
      } else {
        final lbl = effectiveTaxType == 'none' ? 'Tax' : DatabaseHelper.taxLabel(effectiveTaxType);
        taxRows.add(finRow('$lbl Adjustment (${taxRate.toStringAsFixed(taxRate == taxRate.roundToDouble() ? 0 : 1)}%):', '+ ${formatMoney(taxAmount)}'));
      }
    }

    final List<pw.Widget> totalsList = [
      finRow('Taxable / Base Amount', formatMoney(subtotal)),
      ...taxRows,
      if (!affectsTax)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Text(
            'Non-Tax Deduction — No GST/Tax Adjustment',
            style: ts(d: -1.5, italic: true, color: PdfColors.grey700),
          ),
        ),
      pw.Divider(thickness: 0.6, color: PdfColors.grey600),
      finRow('Total Note Amount', '- ${formatMoney(grandTotal)}', bold: true),
      if (!isPending && !isVoid && !isRejected) ...[
        if (allocated > 0.009) finRow('Applied to Invoice/Bill', formatMoney(allocated)),
        if (refunded > 0.009) finRow('Refunded (Cash/Bank)', formatMoney(refunded)),
      ],
    ];

    addDocPages(doc, isVoid || isRejected, [
      ...buildDocHeader(
        docTitle: titleLabel,
        isCancelled: isVoid || isRejected,
        metaLines: [
          'No: ${noteNo.isNotEmpty ? noteNo : "PENDING"}',
          'Date: $issueDate',
          'Against ${isAP ? "Bill/PO" : "Invoice"}: $srcLabel ($srcDate)',
          if (extRef.isNotEmpty) 'External Ref / DN #: $extRef',
        ],
        partyLabel: partyLabel,
        partyName: partyName.isEmpty ? (isAP ? 'Supplier' : 'Customer') : partyName,
        partyTaxLabel: (affectsTax && partyTaxRegNo.isNotEmpty)
            ? DatabaseHelper.taxRegLabel(effectiveTaxType, countryCode: countryCode)
            : '',
        partyTaxRegNo: partyTaxRegNo,
        partyPhone: partyPhone,
        partyEmail: partyEmail,
        partyAddress: partyAddress,
      ),
      pw.SizedBox(height: is57mm ? 4 : 10),
      pw.Builder(
        builder: (_) {
          final items = (note['items'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
          if (!is57mm) {
            if (items.isNotEmpty) {
              return pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
                columnWidths: const {
                  0: pw.FlexColumnWidth(3.6),
                  1: pw.FlexColumnWidth(0.9),
                  2: pw.FlexColumnWidth(1.3),
                  3: pw.FlexColumnWidth(1.1),
                  4: pw.FlexColumnWidth(1.5),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(countryCode == 'IN' ? 'Item / HSN' : 'Item / Tax Code', style: ts(d: -0.5, bold: true))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('Qty', style: ts(d: -0.5, bold: true)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Rate', style: ts(d: -0.5, bold: true)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Tax', style: ts(d: -0.5, bold: true)))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Total', style: ts(d: -0.5, bold: true)))),
                    ],
                  ),
                  for (final it in items)
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                            '${it['itemName'] ?? 'Item'}${((it['taxCode'] as String?) ?? '').trim().isNotEmpty ? ' (${it['taxCode']})' : ''}',
                            style: ts(d: -0.5),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Align(
                            alignment: pw.Alignment.center,
                            child: pw.Text(
                              '${((it['qty'] as num?)?.toDouble() ?? 1.0).toStringAsFixed(((it['qty'] as num?)?.toDouble() ?? 1.0) == ((it['qty'] as num?)?.toDouble() ?? 1.0).roundToDouble() ? 0 : 2)}${(it['unit'] as String? ?? '').trim().isNotEmpty ? ' ${(it['unit'] as String).trim()}' : ''}',
                              style: ts(d: -0.5),
                            ),
                          ),
                        ),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney((it['unitRate'] as num?)?.toDouble() ?? 0.0), style: ts(d: -0.5)))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(affectsTax ? formatMoney((it['taxAmount'] as num?)?.toDouble() ?? 0.0) : '-', style: ts(d: -0.5)))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney((it['lineTotal'] as num?)?.toDouble() ?? 0.0), style: ts(d: -0.5, bold: true)))),
                      ],
                    ),
                ],
              );
            }
            return pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
              columnWidths: const {
                0: pw.FlexColumnWidth(4),
                1: pw.FlexColumnWidth(1.5),
                2: pw.FlexColumnWidth(1.5),
                3: pw.FlexColumnWidth(1.8),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('Description', style: ts(d: -0.5, bold: true))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Base', style: ts(d: -0.5, bold: true)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Tax', style: ts(d: -0.5, bold: true)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Total', style: ts(d: -0.5, bold: true)))),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Text(
                        'Against $srcLabel${extRef.isNotEmpty ? " (Ref: $extRef)" : ""}',
                        style: ts(d: -0.5),
                      ),
                    ),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney(subtotal), style: ts(d: -0.5)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(affectsTax ? formatMoney(taxAmount) : '-', style: ts(d: -0.5)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney(grandTotal), style: ts(d: -0.5, bold: true)))),
                  ],
                ),
              ],
            );
          } else {
            final customLineItems57mm = <pw.Widget>[];
            if (items.isNotEmpty) {
              for (final it in items) {
                final qty = (it['qty'] as num?)?.toDouble() ?? 1.0;
                final unitRate = (it['unitRate'] as num?)?.toDouble() ?? 0.0;
                final lineBaseTotal = (it['lineTotal'] as num?)?.toDouble() ?? (qty * unitRate);
                final uomRaw = (it['unit'] as String? ?? '').trim();
                final uomSuffix = uomRaw.isNotEmpty ? ' $uomRaw' : '';
                final qtyStr = '${qty == qty.roundToDouble() ? qty.toStringAsFixed(0) : qty.toStringAsFixed(2)}$uomSuffix';
                final name = (it['itemName'] as String? ?? 'Item').trim();
                final taxCode = ((it['taxCode'] as String?) ?? '').trim();
                final itTaxRate = (it['taxRate'] as num?)?.toDouble() ?? 0.0;
                final itemTitle = '$name${taxCode.isNotEmpty ? " ($taxCode)" : ""}';

                customLineItems57mm.add(build57mmItemBlock(
                  title: (affectsTax && itTaxRate > 0) ? '$itemTitle  |  Tax: ${itTaxRate.toStringAsFixed(itTaxRate == itTaxRate.roundToDouble() ? 0 : 1)}%' : itemTitle,
                  headers: const ['Qty', 'Price', 'Amount'],
                  values: [qtyStr, formatMoney(unitRate), formatMoney(lineBaseTotal)],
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
              }
            } else {
              customLineItems57mm.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Text('Against $srcLabel', style: ts(d: -0.5, bold: true)),
                ),
              );
            }

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                ...customLineItems57mm,
                pw.Divider(borderStyle: pw.BorderStyle.dashed, color: PdfColors.black),
              ],
            );
          }
        },
      ),
      pw.SizedBox(height: is57mm ? 4 : 12),
      pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          if (is57mm) ...[
            ...totalsList,
            pw.Divider(thickness: 0.8, color: PdfColors.black),
            finRow(isAP ? 'AVAILABLE DEBIT' : 'AVAILABLE CREDIT', '- ${formatMoney(available)}', bold: true),
            pw.SizedBox(height: 4),
            pw.Center(child: pw.Text(statusBanner, style: ts(d: -0.5, bold: true))),
            if (notes.isNotEmpty) ...[pw.SizedBox(height: 3), pw.Text('Note: $notes', style: ts(d: -1.0, italic: true))],
            if (appSettingsNotifier.showInvoiceSignatures) ...[
              pw.SizedBox(height: 16),
              pw.Center(child: theme['sigLine']('Authorized Signature')),
            ],
          ] else ...[
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 10,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(statusBanner, style: ts(d: -0.5, bold: true)),
                      if (notes.isNotEmpty) ...[pw.SizedBox(height: 4), pw.Text('Note: $notes', style: ts(d: -1.5, italic: true, color: PdfColors.grey700))],
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Original finalized ${isAP ? "Bill" : "Invoice"} remains immutable. Adjustment recorded via this ${isAP ? "Debit Note" : "Credit Note"}.',
                        style: ts(d: -1.5, italic: true, color: PdfColors.grey700),
                      ),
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
                      (theme['balanceBoxA4'] as pw.Widget Function(String, String))(
                        isAP ? 'AVAILABLE DEBIT' : 'AVAILABLE CREDIT',
                        '- ${formatMoney(available)}',
                      ),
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
}
