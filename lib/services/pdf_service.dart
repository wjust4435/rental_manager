//---------------------------------------------------------------------
// Rental Manager — CPA PDF Generation Service (A4 & 57mm Thermal)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../database/db_utils.dart';
import '../main.dart';
import 'tax_report_formatter.dart';

/// CPA-compliant A4 and 57mm thermal PDF document generator for A/R (Proformas
/// & Final Invoices) and A/P (Purchase Orders, Vendor Bills & Hire-In Bills).
class PdfService {
  static Map<String, pw.Font>? _cachedFonts;
  static String? _cachedFontKey;

  static void invalidateFontCache() {
    _cachedFonts = null;
    _cachedFontKey = null;
  }

  static double _r2(double v) {
    final r = (v * 100).round() / 100.0;
    return r == 0.0 ? 0.0 : r;
  }

  static String _fmtPct(double rate) =>
      '${rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : rate.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '')}%';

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
    } else if (family == 'IBMPlexSans') {
      regAsset = 'assets/fonts/IBMPlexSans-Regular.ttf';
      boldAsset = 'assets/fonts/IBMPlexSans-Bold.ttf';
      italicAsset = 'assets/fonts/IBMPlexSans-Italic.ttf';
    } else if (family == 'Inter') {
      regAsset = 'assets/fonts/Inter-Regular.ttf';
      boldAsset = 'assets/fonts/Inter-Bold.ttf';
      italicAsset = 'assets/fonts/Inter-Italic.ttf';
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
    final pdfPay = await DatabaseHelper.getPdfPaymentDetails();
    final upiId = (pdfPay['upiId'] ?? (biz['upiId'] as String? ?? '')).trim();
    final upiName = (pdfPay['upiName'] ?? (biz['upiName'] as String? ?? '')).trim();
    final paymentLink = (pdfPay['paymentLink'] ?? (biz['paymentLink'] as String? ?? '')).trim();
    final bankName = (pdfPay['bankName'] ?? (biz['bankName'] as String? ?? '')).trim();
    final bankAccountName = (pdfPay['bankAccountName'] ?? (biz['bankAccountName'] as String? ?? '')).trim();
    final bankAccountNo = (pdfPay['bankAccountNo'] ?? (biz['bankAccountNo'] as String? ?? '')).trim();
    final bankCode = (pdfPay['bankCode'] ?? (biz['bankCode'] as String? ?? '')).trim();
    final bankExtra = (pdfPay['bankExtra'] ?? (biz['bankExtra'] as String? ?? '')).trim();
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
    final upiString = 'upi://pay?pa=${Uri.encodeComponent(upiId)}&pn=${Uri.encodeComponent(upiName)}&cu=$currCode';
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
    final isCancelled = rentals.isNotEmpty && rentals.every((r) => (r['isCancelled'] as int? ?? 0) == 1);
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
    final orderedRentals = [
      ...rentals.where((r) => (r['itemType'] as String? ?? 'goods').toLowerCase() != 'service'),
      ...rentals.where((r) => (r['itemType'] as String? ?? 'goods').toLowerCase() == 'service'),
    ];
    for (final r in orderedRentals) {
      final isService = (r['itemType'] as String? ?? 'goods').toLowerCase() == 'service';
      final unitSuffix = (isSale || isService) ? '' : (((r['billingUnit'] as String?) ?? 'day') == 'month' ? '/mo' : '/d');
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
            if ((order['isReverseCharge'] as num? ?? 0).toInt() == 1)
              'Reverse Charge: YES (Tax payable by recipient)',
            if (((cust?['taxExempt'] as num? ?? 0).toInt() == 1) || (cust?['exemptionCertNo'] as String? ?? '').trim().isNotEmpty)
              'Tax Exempt${(cust?['exemptionCertNo'] as String? ?? '').trim().isNotEmpty ? ' (Cert: ${(cust!['exemptionCertNo'] as String).trim()})' : ''}',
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
    final isCancelled = rentals.isNotEmpty && rentals.every((r) => (r['isCancelled'] as int? ?? 0) == 1);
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

    final orderedItems = [
      ...group.items.where((r) => (r['itemType'] as String? ?? 'goods').toLowerCase() != 'service'),
      ...group.items.where((r) => (r['itemType'] as String? ?? 'goods').toLowerCase() == 'service'),
    ];
    for (final r in orderedItems) {
      if (!isCancelled && (r['isCancelled'] as int? ?? 0) == 1) continue;
      final isService = (r['itemType'] as String? ?? 'goods').toLowerCase() == 'service';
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
      if (!isCancelled) {
        lineSubtotal += lineTotal;
        totalPenalty += penAmt;
      }

      final dmgQty = (r['damagedQty'] as int?) ?? 0;
      final rejSuffix = (isSale && dmgQty > 0) ? ' ($dmgQty Rej)' : '';
      final tCode = (r['taxCode'] as String? ?? '').trim();
      final itemTitle = '${tCode.isNotEmpty ? '${r['itemName']} ($tCode)' : '${r['itemName']}'}$rejSuffix';
      final outStr = DatabaseHelper.formatDateString(r['checkoutDate'] as String?);
      final retStr = DatabaseHelper.formatDateString(r['returnDate'] as String?);
      final itemCellA4 = (isSale || isService)
          ? itemTitle
          : (outStr.isNotEmpty || retStr.isNotEmpty
              ? '$itemTitle\n$outStr - ${retStr.isEmpty ? 'Active' : retStr}'
              : itemTitle);
      final itemTitle57mm = (isSale || isService) ? itemTitle : '$itemTitle | ${retStr.isEmpty ? 'Active' : 'Returned: $retStr'}';
      final uomRaw = (r['unit'] as String? ?? '').trim();
      final qtyStr = uomRaw.isNotEmpty ? '${r['qty'] ?? 0} $uomRaw' : (r['qty'] ?? 0).toString();
      final unitPrice = (r['rentalRate'] as num?)?.toDouble() ?? 0.0;
      final rateStr = (isSale || isService)
          ? formatMoney(unitPrice)
          : '${formatMoney(unitPrice)}${unit == 'month' ? '/mo' : '/d'}';
      final durStr = isService ? 'Flat' : dur.unitLabel;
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

    final noteAllocs = await DatabaseHelper.getNoteAllocationsForTargetDoc('order', orderId);
    final cnApplied = isCancelled
        ? 0.0
        : noteAllocs.fold<double>(0.0, (s, na) => s + ((na['amount'] as num?)?.toDouble() ?? 0.0));

    // Exclude non-cash CN/DN offset rows so they are never misclassified as cash refunds
    final cashLogs = logs.where((p) => !dbIsNonCashNoteMethod(p['method'] as String?)).toList();
    final firstPosCashId = cashLogs
        .where((p) => ((p['amount'] as num?)?.toDouble() ?? 0.0) > 0)
        .map((p) => p['id'])
        .firstOrNull;

    double advancePaid = 0.0;
    double laterPayments = 0.0;
    double totalRefunds = 0.0;

    if (cashLogs.isNotEmpty) {
      for (var p in cashLogs) {
        double amt = (p['amount'] as num).toDouble();
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          String pDate = (p['paidAt'] as String? ?? '').split('T')[0];
          String cDate = (order['createdDate'] as String? ?? '').split('T')[0];
          if (pDate == cDate && advancePaid == 0.0 && p['id'] == firstPosCashId) {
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

    final balance = (grandTotal + roundOff) - advancePaid - laterPayments + totalRefunds - badDebt - cnApplied;

    final List<pw.Widget> taxRows = [];
    if (!isCancelled && (totalTaxAmount > 0 || slabs.isNotEmpty)) {
      taxRows.add(finRow('Taxable Base:', formatMoney(taxableBase)));
      final bizState = TaxReportFormatter.resolveStateCode(
        explicitStateCode: (biz['stateCode'] as String? ?? ''),
        taxRegNo: effectiveBizRegNo,
        countryCode: countryCode,
      );
      final custState = TaxReportFormatter.resolveStateCode(
        explicitStateCode: (cust?['stateCode'] as String? ?? ''),
        taxRegNo: custTaxRegNo,
        countryCode: countryCode,
      );
      final isInterState = bizState.isNotEmpty && custState.isNotEmpty && bizState != custState;
      if (slabs.isNotEmpty) {
        for (final sl in slabs) {
          final slType = (sl['type'] as String? ?? 'gst').toLowerCase();
          final slMode = (sl['mode'] as String? ?? 'exclusive').toLowerCase();
          final slRate = (sl['rate'] as num?)?.toDouble() ?? 0.0;
          final slTax = _r2((sl['tax'] as num?)?.toDouble() ?? 0.0);
          if (slTax <= 0.004) continue;
          final isIncl = slMode == 'inclusive';
          final modeTag = isIncl ? ' incl.' : '';
          final valPrefix = isIncl ? '' : '+ ';
          final pctStr = _fmtPct(slRate);
          if ((slType.contains('gst') || slType == 'cgst_sgst' || slType == 'igst') && countryCode == 'IN') {
            if (isInterState) {
              taxRows.add(finRow('IGST $pctStr$modeTag:', '$valPrefix${formatMoney(slTax)}'));
            } else {
              final halfRateStr = _fmtPct(slRate / 2.0);
              final halfTax = _r2(slTax / 2.0);
              final otherHalfTax = _r2(slTax - halfTax);
              taxRows.add(finRow('CGST $halfRateStr$modeTag:', '$valPrefix${formatMoney(halfTax)}'));
              taxRows.add(finRow('SGST $halfRateStr$modeTag:', '$valPrefix${formatMoney(otherHalfTax)}'));
            }
          } else {
            taxRows.add(finRow('${DatabaseHelper.taxLabel(slType)} $pctStr$modeTag:', '$valPrefix${formatMoney(slTax)}'));
          }
        }
      } else {
        taxRows.add(finRow('${DatabaseHelper.taxLabel(orderTaxType)}:', '+ ${formatMoney(_r2(totalTaxAmount))}'));
      }
    }

    final bool isRefundDue = balance < -0.005;
    final balanceLabel = isRefundDue ? 'REFUND DUE:' : 'BALANCE DUE:';
    final balanceValue = formatMoney(balance.abs() <= 0.005 ? 0.0 : balance.abs());
    final String statusStr = isCancelled
        ? '*** VOIDED / CANCELLED ***'
        : (isRefundDue
            ? '*** REFUND PENDING ***'
            : (balance.abs() <= 0.01 ? '*** SETTLED ***' : '*** PENDING ***'));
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
            if ((order['isReverseCharge'] as num? ?? 0).toInt() == 1)
              'Reverse Charge: YES (Tax payable by recipient)',
            if (((cust?['taxExempt'] as num? ?? 0).toInt() == 1) || (cust?['exemptionCertNo'] as String? ?? '').trim().isNotEmpty)
              'Tax Exempt${(cust?['exemptionCertNo'] as String? ?? '').trim().isNotEmpty ? ' (Cert: ${(cust!['exemptionCertNo'] as String).trim()})' : ''}',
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
    final poTaxType = (po['taxType'] as String? ?? 'none').toLowerCase();
    final poTaxMode = (po['taxMode'] as String? ?? 'exclusive').toLowerCase();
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

    final noteAllocs = await DatabaseHelper.getNoteAllocationsForTargetDoc('purchase_order', poId);
    final dnApplied = isCancelled
        ? 0.0
        : noteAllocs.fold<double>(0.0, (s, na) => s + ((na['amount'] as num?)?.toDouble() ?? 0.0));
    final balance = (isCancelled || eff.balance < 0)
        ? eff.balance
        : (eff.balance - dnApplied).clamp(0.0, double.infinity);

    final paymentLogs = await db.financeDao.getVendorPaymentLogsForPo(poId);
    final cashPoLogs = paymentLogs.where((p) => !dbIsNonCashNoteMethod(p['method'] as String?)).toList();
    final firstPosPoCashId = cashPoLogs
        .where((p) => ((p['amount'] as num?)?.toDouble() ?? 0.0) > 0)
        .map((p) => p['id'])
        .firstOrNull;
    double initialAdvance = 0.0;
    double laterPayments = 0.0;
    double totalRefunds = 0.0;
    final orderDatePrefix = (po['orderDate'] as String? ?? '').split('T').first;
    if (cashPoLogs.isNotEmpty) {
      for (final p in cashPoLogs) {
        final amt = (p['amount'] as num).toDouble();
        if (amt < 0) {
          totalRefunds += amt.abs();
        } else {
          final pDate = (p['paidAt'] as String? ?? '').split('T').first;
          if (pDate == orderDatePrefix && initialAdvance == 0.0 && p['id'] == firstPosPoCashId) {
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

    final orderedPoItems = [
      ...poItems.where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() != 'service'),
      ...poItems.where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() == 'service'),
    ];
    for (final item in orderedPoItems) {
      final isService = (item['itemType'] as String? ?? 'goods').toLowerCase() == 'service';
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
      String durStr = isService ? 'Flat' : '';

      if (isVendorRental) {
        final dur = RentalUtils.calculateBillingDuration(
          po['orderDate'] as String?,
          isReceived ? effRecDate : null,
          isReceived ? 1 : 0,
          unit,
        );
        durStr = isService ? 'Flat' : ((!isReceived && !isCancelled && eff.isDayZero) ? '0d' : dur.unitLabel);
        if (!isReceived && !isCancelled) {
          lineTotal = (eff.isDayZero && !isService)
              ? 0.0
              : RentalUtils.calculateLineRent({
                  'qty': qty,
                  'rentalRate': unitCost,
                  'billingUnit': unit,
                  'itemType': isService ? 'service' : 'goods',
                  'checkoutDate': po['orderDate'],
                  'returnDate': null,
                  'returned': 0,
                });
          lineTax = rate <= 0
              ? 0.0
              : (poTaxMode == 'inclusive' ? lineTotal - (lineTotal / (1.0 + rate / 100.0)) : lineTotal * (rate / 100.0));
        }
      }

      if (!isCancelled && (rate > 0 || lineTax > 0)) {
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
      final statusNote = (isVendorRental || isService)
          ? (isService && isLineDone ? 'Billed' : '')
          : (isLineDone
              ? [
                  if (hasPartialSplit && effRecDate.isNotEmpty) 'Received: ${DatabaseHelper.formatDateString(effRecDate)}' else if (hasPartialSplit) 'Received',
                  if (dmgQty > 0) '$dmgQty Rej',
                ].join(', ')
              : (hasPartialSplit ? 'Pending' : ''));
      final nameWithCode = statusNote.isNotEmpty ? '$baseName\n($statusNote)' : baseName;
      final title57mm = statusNote.isNotEmpty ? '$baseName [$statusNote]' : baseName;
      final uomRaw = (item['unit'] as String? ?? '').trim();
      final qtyStr = uomRaw.isNotEmpty ? '$qty $uomRaw' : qty.toString();
      final costStr = (isVendorRental && !isService)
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
    final isPoIncl = poTaxMode == 'inclusive';
    final modeTag = isPoIncl ? ' incl.' : '';
    final valPrefix = isPoIncl ? '' : '+ ';
    final double effTax = isCancelled ? 0.0 : (slabMap.values.fold(0.0, (s, v) => s + v) > 0.009 ? slabMap.values.fold(0.0, (s, v) => s + v) : taxAmount);

    if (!isCancelled && effTax > 0.009) {
      final bizState = TaxReportFormatter.resolveStateCode(
        explicitStateCode: (biz['stateCode'] as String? ?? ''),
        taxRegNo: bizTaxRegNo,
        countryCode: countryCode,
      );
      final supState = TaxReportFormatter.resolveStateCode(
        explicitStateCode: (supplier['stateCode'] as String? ?? ''),
        taxRegNo: supplierTaxRegNo,
        countryCode: countryCode,
      );
      final isInterState = bizState.isNotEmpty && supState.isNotEmpty && bizState != supState;
      final sortedRates = slabMap.keys.toList()..sort();
      if (sortedRates.isNotEmpty) {
        for (final rate in sortedRates) {
          final slTax = _r2(slabMap[rate] ?? 0.0);
          if (slTax <= 0.004) continue;
          final pctStr = _fmtPct(rate);
          if ((effectiveTaxType.contains('gst') || effectiveTaxType == 'cgst_sgst' || effectiveTaxType == 'igst') && countryCode == 'IN') {
            if (isInterState) {
              taxRows.add(finRow('IGST $pctStr$modeTag:', '$valPrefix${formatMoney(slTax)}'));
            } else {
              final halfRateStr = _fmtPct(rate / 2.0);
              final halfTax = _r2(slTax / 2.0);
              final otherHalfTax = _r2(slTax - halfTax);
              taxRows.add(finRow('CGST $halfRateStr$modeTag:', '$valPrefix${formatMoney(halfTax)}'));
              taxRows.add(finRow('SGST $halfRateStr$modeTag:', '$valPrefix${formatMoney(otherHalfTax)}'));
            }
          } else {
            taxRows.add(finRow('${DatabaseHelper.taxLabel(effectiveTaxType)} $pctStr$modeTag:', '$valPrefix${formatMoney(slTax)}'));
          }
        }
      } else {
        taxRows.add(finRow('${DatabaseHelper.taxLabel(effectiveTaxType)}$modeTag:', '$valPrefix${formatMoney(_r2(effTax))}'));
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

    final totalsList = <pw.Widget>[
      finRow(isVendorRental ? 'Hire Subtotal:' : 'Taxable Subtotal:', formatMoney(subtotal)),
      if (penalty > 0) finRow('Penalty:', '+ ${formatMoney(penalty)}'),
      ...taxRows,
      if (discount > 0) finRow('Discount:', '- ${formatMoney(discount)}'),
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
            if ((po['vendorOrderRef'] as String? ?? '').trim().isNotEmpty)
              'Supplier SO / Ref: ${(po['vendorOrderRef'] as String).trim()}',
            if ((po['isReverseCharge'] as num? ?? 0).toInt() == 1)
              'Reverse Charge: YES (Self-assessed RCM)',
            if (((supplier['taxExempt'] as num? ?? 0).toInt() == 1) || (supplier['exemptionCertNo'] as String? ?? '').trim().isNotEmpty)
              'Tax Exempt${(supplier['exemptionCertNo'] as String? ?? '').trim().isNotEmpty ? ' (Cert: ${(supplier['exemptionCertNo'] as String).trim()})' : ''}',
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
    final countryCode = (biz['countryCode'] as String? ?? appSettingsNotifier.activeCountryCode).trim();
    final srcTaxType = (note['sourceTaxType'] as String? ?? '').trim();
    final effectiveSrcTaxType = srcTaxType.isNotEmpty && srcTaxType.toLowerCase() != 'none'
        ? srcTaxType
        : (biz['taxType'] as String? ?? 'none');
    final Map<String, dynamic> tax = DatabaseHelper.buildTaxSettings(
      effectiveSrcTaxType,
      (biz['taxMode'] as String? ?? 'exclusive'),
      (note['taxRate'] as num?)?.toDouble() ?? 0.0,
      (biz['taxRegNo'] as String? ?? ''),
      countryCode: countryCode,
    );
    final bool is57mm = pageSize == '57mm';
    final bool isAP = note['side'] == 'AP';
    final bool affectsTax = (note['affectsTax'] as int? ?? 1) == 1;
    final String status = (note['status'] as String? ?? 'issued').toLowerCase();
    final bool isVoid = status == 'voided';
    final bool isRejected = status == 'rejected';
    final bool isPending = status == 'pending';

    final String noteNo = (note['noteNumber'] as String? ?? '').trim();
    final String titleLabel = isPending
        ? 'DEDUCTION CLAIM (PENDING)'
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
    final effectiveTaxType = ((tax['type'] as String?) ?? 'none').trim().toLowerCase();
    final bool isGst = effectiveTaxType.contains('gst') || effectiveTaxType == 'cgst_sgst' || effectiveTaxType == 'igst';
    final taxRows = <pw.Widget>[];

    if (affectsTax && taxAmount > 0.009) {
      if (isGst && countryCode == 'IN') {
        final bizState = TaxReportFormatter.resolveStateCode(
          explicitStateCode: (biz['stateCode'] as String? ?? ''),
          taxRegNo: effectiveBizRegNo,
          countryCode: countryCode,
        );
        final partyState = TaxReportFormatter.resolveStateCode(
          explicitStateCode: (note['partyStateCode'] as String? ?? ''),
          taxRegNo: partyTaxRegNo,
          countryCode: countryCode,
        );
        final bool hasBothStates = bizState.isNotEmpty && partyState.isNotEmpty;
        final bool isInterState = hasBothStates && bizState != partyState;
        if (!hasBothStates) {
          final lbl = effectiveTaxType == 'igst' ? 'IGST' : 'GST';
          taxRows.add(finRow('$lbl (${_fmtPct(taxRate)}):', '+ ${formatMoney(_r2(taxAmount))}'));
        } else if (isInterState || effectiveTaxType == 'igst') {
          taxRows.add(finRow('IGST (${_fmtPct(taxRate)}):', '+ ${formatMoney(_r2(taxAmount))}'));
        } else {
          final halfRateStr = _fmtPct(taxRate / 2.0);
          final halfTax = _r2(taxAmount / 2.0);
          final otherHalfTax = _r2(taxAmount - halfTax);
          taxRows.add(finRow('CGST ($halfRateStr):', '+ ${formatMoney(halfTax)}'));
          taxRows.add(finRow('SGST ($halfRateStr):', '+ ${formatMoney(otherHalfTax)}'));
        }
      } else {
        final lbl = effectiveTaxType == 'none' ? 'Tax' : DatabaseHelper.taxLabel(effectiveTaxType);
        taxRows.add(finRow('$lbl Adjustment (${_fmtPct(taxRate)}):', '+ ${formatMoney(_r2(taxAmount))}'));
      }
    }

    final noteTaxLabel = effectiveTaxType == 'none' ? 'Tax' : DatabaseHelper.taxLabel(effectiveTaxType);
    final List<pw.Widget> totalsList = [
      finRow('Taxable / Base Amount', formatMoney(subtotal)),
      ...taxRows,
      if (!affectsTax)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 2),
          child: pw.Text(
            'Non-Tax Deduction — No $noteTaxLabel Adjustment',
            style: ts(d: -1.5, italic: true, color: PdfColors.grey700),
          ),
        ),
      pw.Divider(thickness: 0.6, color: PdfColors.grey600),
      finRow('Total Note Amount', formatMoney(grandTotal.abs() <= 0.005 ? 0.0 : -grandTotal), bold: true),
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
          if (extRef.isNotEmpty) 'External Ref / ${isAP ? "Vendor CN" : "Customer DN"} #: $extRef',
        ],
        partyLabel: partyLabel,
        partyName: partyName.isEmpty ? (isAP ? 'Supplier' : 'Customer') : partyName,
        partyTaxLabel: (affectsTax && partyTaxRegNo.isNotEmpty)
            ? DatabaseHelper.taxRegLabel(effectiveTaxType, countryCode: countryCode)
            : '',
        partyTaxRegNo: affectsTax ? partyTaxRegNo : '',
        partyPhone: partyPhone,
        partyEmail: partyEmail,
        partyAddress: partyAddress,
      ),
      pw.SizedBox(height: is57mm ? 4 : 10),
      ...(() {
          final items = (note['items'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
          if (!is57mm) {
            if (items.isNotEmpty) {
              return <pw.Widget>[
                pw.Table(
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
                    repeat: true,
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
              ),
              ];
            }
            return <pw.Widget>[
              pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
              columnWidths: const {
                0: pw.FlexColumnWidth(4),
                1: pw.FlexColumnWidth(1.5),
                2: pw.FlexColumnWidth(1.5),
                3: pw.FlexColumnWidth(1.8),
              },
              children: [
                pw.TableRow(
                  repeat: true,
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
            ),
            ];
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
                  title: (affectsTax && itTaxRate > 0) ? '$itemTitle  |  Tax: ${_fmtPct(itTaxRate)}' : itemTitle,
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

            return <pw.Widget>[
              ...customLineItems57mm,
              pw.Divider(borderStyle: pw.BorderStyle.dashed, color: PdfColors.black),
            ];
          }
      })(),
      pw.SizedBox(height: is57mm ? 4 : 12),
      pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          if (is57mm) ...[
            ...totalsList,
            pw.Divider(thickness: 0.8, color: PdfColors.black),
            finRow(isAP ? 'AVAILABLE DEBIT' : 'AVAILABLE CREDIT', formatMoney(available.abs() <= 0.005 ? 0.0 : -available), bold: true),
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
                        formatMoney(available.abs() <= 0.005 ? 0.0 : -available),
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

  /// Universal CPA-compliant A4 tabular report PDF generator for the Export
  /// Center (A/R, A/P, Cash/Settlements, Tax Filing, P&L, Aging, Inventory,
  /// Expense/Revenue, and Losses/Bad Debt).
  static Future<Uint8List> generateReportPdf({
    required String title,
    required String subtitle,
    required Map<String, dynamic> biz,
    required List<({String label, String value, bool bold})> summaryMetrics,
    required List<({
      String heading,
      List<String> headers,
      List<List<String>> rows,
      List<bool> rightAlign,
      List<String>? totalsRow,
      List<double> columnWidths,
    })> tables,
    List<String> notes = const [],
    bool landscape = false,
  }) async {
    final fonts = await _loadPdfFonts();
    final logoBytes = await DatabaseHelper.getVerifiedBusinessLogoBytes();
    final bizName = (biz['name'] as String? ?? '').trim();
    final countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
    final taxType = (biz['taxType'] as String? ?? 'none').trim();
    final taxRegNo = (biz['taxRegNo'] as String? ?? '').trim();
    final generatedAt = '${DatabaseHelper.formatDateFromDt(DateTime.now())} ${formatTimeByPreference(DateTime.now())}';
    // Replace narrow/non-breaking spaces (e.g., intl fr_FR U+202F) that bundled PDF fonts lack.
    String safe(String s) => s.replaceAll('\u202F', ' ').replaceAll('\u00A0', ' ');

    pw.TextStyle ts({double size = 8.5, bool bold = false, bool italic = false, PdfColor color = PdfColors.black}) =>
        pw.TextStyle(
          fontSize: size,
          font: bold ? fonts['bold'] : italic ? fonts['italic'] : fonts['regular'],
          color: color,
        );

    final pageFormat = landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 30),
        header: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 10),
          padding: const pw.EdgeInsets.only(bottom: 6),
          decoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.7)),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (logoBytes != null) ...[
                pw.Image(pw.MemoryImage(logoBytes), width: 32, height: 32, fit: pw.BoxFit.contain),
                pw.SizedBox(width: 8),
              ],
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(safe(title), style: ts(size: 13, bold: true)),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          safe([
                            if (bizName.isNotEmpty) bizName,
                            if (taxRegNo.isNotEmpty && taxType.toLowerCase() != 'none')
                              '${DatabaseHelper.taxRegLabel(taxType, countryCode: countryCode)}: $taxRegNo',
                            subtitle,
                          ].join('  •  ')),
                          style: ts(size: 7.5, color: PdfColors.grey700),
                        ),
                      ],
                ),
              ),
              pw.Text(safe(generatedAt), style: ts(size: 7, color: PdfColors.grey600)),
            ],
          ),
        ),
        footer: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 8),
          padding: const pw.EdgeInsets.only(top: 4),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Rental ERP  •  Generated Report', style: ts(size: 7, color: PdfColors.grey600)),
              pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}', style: ts(size: 7, color: PdfColors.grey600)),
            ],
          ),
        ),
        build: (ctx) {
          final widgets = <pw.Widget>[];

          if (summaryMetrics.isNotEmpty) {
            widgets.add(
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                margin: const pw.EdgeInsets.only(bottom: 12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Wrap(
                  spacing: 18,
                  runSpacing: 6,
                  children: summaryMetrics
                      .map((m) => pw.SizedBox(
                            width: landscape ? 170 : 120,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(safe(m.label), style: ts(size: 7, color: PdfColors.grey700)),
                                pw.SizedBox(height: 1),
                                pw.Text(safe(m.value), style: ts(size: 9.5, bold: m.bold)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            );
          }

          for (final table in tables) {
            if (table.heading.isNotEmpty) {
              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 6, bottom: 4),
                  child: pw.Text(table.heading, style: ts(size: 10, bold: true)),
                ),
              );
            }
            if (table.rows.isEmpty) {
              widgets.add(
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  child: pw.Text('No records for the selected period.', style: ts(size: 8, italic: true, color: PdfColors.grey600)),
                ),
              );
              continue;
            }

            final colCount = table.headers.length;
            final flexWidths = table.columnWidths.isNotEmpty
                ? {
                    for (var c = 0; c < colCount; c++)
                      c: pw.FlexColumnWidth(
                        c < table.columnWidths.length && table.columnWidths[c] > 0
                            ? table.columnWidths[c]
                            : 12.0,
                      ),
                  }
                : null;
            pw.Alignment alignAt(int i) => (i < table.rightAlign.length && table.rightAlign[i])
                ? pw.Alignment.centerRight
                : pw.Alignment.centerLeft;

            final allRows = <pw.TableRow>[
              pw.TableRow(
                repeat: true,
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  for (var c = 0; c < colCount; c++)
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 3.5, vertical: 4),
                      alignment: alignAt(c),
                      child: pw.Text(safe(table.headers[c]), style: ts(size: 7.2, bold: true)),
                    ),
                ],
              ),
              for (var r = 0; r < table.rows.length; r++)
                pw.TableRow(
                  decoration: r.isOdd ? const pw.BoxDecoration(color: PdfColors.grey50) : null,
                  children: [
                    for (var c = 0; c < colCount; c++)
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 3.5, vertical: 2.2),
                        alignment: alignAt(c),
                        child: pw.Text(
                          safe(c < table.rows[r].length ? table.rows[r][c] : ''),
                          style: ts(size: 7.0),
                        ),
                      ),
                  ],
                ),
              if (table.totalsRow != null)
                pw.TableRow(
                  decoration: const pw.BoxDecoration(
                    color: PdfColors.grey200,
                    border: pw.Border(
                      top: pw.BorderSide(color: PdfColors.grey600, width: 0.7),
                      bottom: pw.BorderSide(color: PdfColors.grey600, width: 0.7),
                    ),
                  ),
                  children: [
                    for (var c = 0; c < colCount; c++)
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 3.5, vertical: 4),
                        alignment: alignAt(c),
                        child: pw.Text(
                          safe(c < table.totalsRow!.length ? table.totalsRow![c] : ''),
                          style: ts(size: 7.2, bold: true),
                        ),
                      ),
                  ],
                ),
            ];

            widgets.add(
              pw.Table(
                columnWidths: flexWidths,
                border: pw.TableBorder.symmetric(
                  inside: const pw.BorderSide(color: PdfColors.grey300, width: 0.3),
                  outside: const pw.BorderSide(color: PdfColors.grey400, width: 0.5),
                ),
                children: allRows,
              ),
            );
            widgets.add(pw.SizedBox(height: 7));
          }

          if (notes.isNotEmpty) {
            widgets.add(pw.SizedBox(height: 4));
            widgets.add(
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
                ),
                child: pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(
                        text: 'Compliance & Audit Notes\n',
                        style: ts(size: 7.5, bold: true, color: PdfColors.grey800),
                      ),
                      pw.TextSpan(
                        text: notes.map((n) => safe('• $n')).join('\n'),
                        style: ts(size: 7, italic: true, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return widgets;
        },
      ),
    );

    return doc.save();
  }

  /// Universal currency-aware Amount in Words helper for receipts & challans.
  static String _amountInWords(double amount, {String currencyCode = 'INR'}) {
    final absVal = amount.abs();
    final int whole = absVal.floor();
    final int frac = ((absVal - whole) * 100).round();

    const ones = [
      '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
      'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen',
      'Seventeen', 'Eighteen', 'Nineteen',
    ];
    const tens = [
      '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety',
    ];

    String below1000(int n) {
      if (n == 0) return '';
      if (n < 20) return ones[n];
      if (n < 100) return '${tens[n ~/ 10]}${n % 10 != 0 ? ' ${ones[n % 10]}' : ''}';
      return '${ones[n ~/ 100]} Hundred${n % 100 != 0 ? ' ${below1000(n % 100)}' : ''}';
    }

    String intToWords(int n, {required bool indian}) {
      if (n == 0) return 'Zero';
      final parts = <String>[];
      if (indian) {
        final crore = n ~/ 10000000;
        var rem = n % 10000000;
        final lakh = rem ~/ 100000;
        rem %= 100000;
        final thousand = rem ~/ 1000;
        rem %= 1000;
        if (crore > 0) parts.add('${intToWords(crore, indian: true)} Crore');
        if (lakh > 0) parts.add('${below1000(lakh)} Lakh');
        if (thousand > 0) parts.add('${below1000(thousand)} Thousand');
        if (rem > 0) parts.add(below1000(rem));
      } else {
        final billion = n ~/ 1000000000;
        var rem = n % 1000000000;
        final million = rem ~/ 1000000;
        rem %= 1000000;
        final thousand = rem ~/ 1000;
        rem %= 1000;
        if (billion > 0) parts.add('${intToWords(billion, indian: false)} Billion');
        if (million > 0) parts.add('${below1000(million)} Million');
        if (thousand > 0) parts.add('${below1000(thousand)} Thousand');
        if (rem > 0) parts.add(below1000(rem));
      }
      return parts.join(' ');
    }

    final code = currencyCode.trim().toUpperCase();
    final bool isInr = code == 'INR';
    final (String major, String minor) = switch (code) {
      'INR' => ('Rupees', 'Paise'),
      'USD' || 'CAD' || 'AUD' || 'SGD' || 'NZD' || 'HKD' => ('Dollars', 'Cents'),
      'EUR' => ('Euros', 'Cents'),
      'GBP' => ('Pounds', 'Pence'),
      'AED' => ('Dirhams', 'Fils'),
      'SAR' => ('Riyals', 'Halalas'),
      _ => (code.isEmpty ? 'Units' : code, 'Cents'),
    };
    final wStr = intToWords(whole, indian: isInr);
    if (frac > 0) {
      return '$major $wStr and ${intToWords(frac, indian: isInr)} $minor Only';
    }
    return '$major $wStr Only';
  }

  /// CPA-compliant, print-safe mirrored Settlement Voucher PDF across A4 & 57mm thermal:
  /// - A/R `CPAY-`: **PAYMENT RECEIPT** (Received from Customer)
  /// - A/R `CREF-`: **REFUND VOUCHER** (Refunded to Customer)
  /// - A/P `SPAY-`: **REMITTANCE ADVICE** (Paid to Supplier)
  /// - A/P `SREF-`: **REFUND RECEIPT** (Received from Supplier)
  /// Handles `₹0.00` non-cash CN/DN offset vouchers, settlement discounts, and round-off adjustments.
  static Future<Uint8List> generatePdfPaymentVoucher({
    required List<Map<String, dynamic>> rows,
    required bool isVendor,
    String pageSize = 'A4',
  }) async {
    if (rows.isEmpty) throw Exception('No payment rows found for voucher PDF.');

    final biz = await DatabaseHelper.getBusinessInfo();
    final countryCode = (biz['countryCode'] as String? ?? appSettingsNotifier.activeCountryCode).trim();
    final Map<String, dynamic> tax = DatabaseHelper.buildTaxSettings(
      (biz['taxType'] as String? ?? 'none'),
      (biz['taxMode'] as String? ?? 'exclusive'),
      (biz['taxRate'] as num?)?.toDouble() ?? 0.0,
      (biz['taxRegNo'] as String? ?? ''),
      countryCode: countryCode,
    );
    final bool is57mm = pageSize == '57mm';

    final first = rows.first;
    final String batchId = (first['batchId'] as String? ?? '').trim();
    final String partyName = (isVendor
            ? (first['supplierName'] ?? first['customerName'])
            : (first['customerName'] ?? first['supplierName']))
        ?.toString()
        .trim() ?? '';
    final String partyPhone = (first['partyPhone'] as String? ?? '').trim();
    final String partyEmail = (first['partyEmail'] as String? ?? '').trim();
    final String partyAddress = (first['partyAddress'] as String? ?? '').trim();
    final String partyTaxRegNo = (first['partyTaxRegNo'] as String? ?? '').trim();
    final String taxLabel = (tax['label'] as String? ?? 'Tax ID').trim();
    final String paidAtRaw = (first['paidAt'] as String? ?? first['baseDate'] as String? ?? '').trim();
    final String issueDate = paidAtRaw.isNotEmpty ? DatabaseHelper.formatDateString(paidAtRaw) : '-';

    double sumCash = 0.0;
    double sumCredits = 0.0;
    double sumDisc = 0.0;
    double sumRo = 0.0;
    final realMethods = <String>{};
    final refs = <String>{};
    final accountNames = <String>{};
    final voucherNotes = <String>{};

    for (final r in rows) {
      final m = (r['method'] as String? ?? '').trim();
      final a = (r['amount'] as num?)?.toDouble() ?? 0.0;
      final d = (r['discount'] as num?)?.toDouble() ?? 0.0;
      final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
      final rf = (r['referenceNo'] as String? ?? '').trim();
      final acct = (r['cashAccountName'] as String? ?? '').trim();
      final nt = (r['notes'] as String? ?? '').trim();
      final isNote = dbIsNonCashNoteMethod(m);
      if (isNote) {
        sumCredits += a.abs();
      } else {
        sumCash += a;
        if (m.isNotEmpty) realMethods.add(m);
        if (rf.isNotEmpty) refs.add(rf);
        if (acct.isNotEmpty) accountNames.add(acct);
      }
      if (nt.isNotEmpty) voucherNotes.add(nt);
      sumDisc += d;
      sumRo += ro;
    }

    final bool isCreditOnly = sumCash.abs() <= 0.0001 && sumCredits > 0.0001;
    final bool isRef = !isCreditOnly && sumCash < -0.0001;
    final bool isDiscOnly = sumCash.abs() <= 0.0001 && sumCredits <= 0.0001 && sumDisc > 0.0001;
    final bool isMixedNetRefund = isRef && (sumCredits > 0.005 || sumDisc > 0.005);

    final String titleLabel = isVendor
        ? (isRef ? 'REFUND RECEIPT' : 'REMITTANCE ADVICE')
        : (isRef ? 'REFUND VOUCHER' : 'PAYMENT RECEIPT');
    final String partyLabel = isVendor ? 'SUPPLIER' : 'RECEIVED FROM';
    final double signedGross = sumCash + sumCredits + sumDisc - sumRo;
    final double grossApplied = isMixedNetRefund
        ? signedGross.abs()
        : (isRef ? sumCash.abs() - sumRo : (sumCash + sumCredits + sumDisc - sumRo));
    final double netCash = isCreditOnly || isDiscOnly ? 0.0 : sumCash.abs();

    final theme = await _preparePdfTheme(biz, tax, is57mm ? 7.5 : 10.0, is57mm, showTaxReg: false);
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
    final String voucherLabel = batchId.isNotEmpty ? batchId : '#${first['id'] ?? '-'}';
    final String methodStr = isCreditOnly
        ? (isVendor ? 'Debit Note Offset (Non-Cash)' : 'Credit Note Offset (Non-Cash)')
        : (realMethods.isEmpty ? (isDiscOnly ? 'Settlement Discount' : '—') : realMethods.join(' + '));
    final String refStr = refs.join(', ');

    String docKeyForRow(Map<String, dynamic> r) {
      if (isVendor) {
        final poId = r['poId'];
        if (poId != null) return 'po:$poId';
        final bn = (r['billNumber'] as String? ?? '').trim();
        final pn = (r['poNumber'] as String? ?? '').trim();
        return bn.isNotEmpty ? 'b:$bn' : 'p:$pn';
      }
      final oId = r['orderId'];
      if (oId != null) return 'o:$oId';
      final fId = r['fallbackRentalId'];
      if (fId != null) return 'f:$fId';
      final inv = (r['invoiceNumber'] as String? ?? '').trim();
      final pf = (r['proformaNumber'] as String? ?? '').trim();
      return inv.isNotEmpty ? 'i:$inv' : 'pf:$pf';
    }

    String rowDocLabel(Map<String, dynamic> r) {
      final m = (r['method'] as String? ?? '').trim();
      final rf = (r['referenceNo'] as String? ?? '').trim();
      if (dbIsNonCashNoteMethod(m)) {
        return rf.isNotEmpty ? rf : (isVendor ? 'Debit Note' : 'Credit Note');
      }
      if (isVendor) {
        final bill = (r['billNumber'] as String? ?? '').trim();
        final po = (r['poNumber'] as String? ?? '').trim();
        return bill.isNotEmpty ? bill : (po.isNotEmpty ? po : 'PO #${r['poId'] ?? ''}');
      }
      final inv = (r['invoiceNumber'] as String? ?? '').trim();
      final pf = (r['proformaNumber'] as String? ?? '').trim();
      return inv.isNotEmpty ? inv : (pf.isNotEmpty ? pf : 'Order #${r['orderId'] ?? r['fallbackRentalId'] ?? ''}');
    }

    String rowSoLabel(Map<String, dynamic> r) {
      if (isVendor) return (r['vendorOrderRef'] as String? ?? '').trim();
      return (r['proformaNumber'] as String? ?? '').trim();
    }

    String rowPoLabel(Map<String, dynamic> r) {
      if (isVendor) return (r['poNumber'] as String? ?? '').trim();
      return (r['customerRefNo'] as String? ?? '').trim();
    }

    // Group non-cash CN/DN offsets by target document so invoice/bill rows display
    // GROSS settled amounts matching the in-app BREAKOUT card (making the Applied
    // column strictly foot to NET CASH), and so CN/DN rows carry their target PO/SO refs.
    final creditByDocKey = <String, double>{};
    final metaByDocKey = <String, ({String so, String po})>{};
    final cashRows = <Map<String, dynamic>>[];
    final noteRows = <Map<String, dynamic>>[];
    for (final r in rows) {
      final key = docKeyForRow(r);
      final so = rowSoLabel(r);
      final po = rowPoLabel(r);
      if (so.isNotEmpty || po.isNotEmpty) {
        final prev = metaByDocKey[key];
        metaByDocKey[key] = (
          so: (prev?.so.isNotEmpty ?? false) ? prev!.so : so,
          po: (prev?.po.isNotEmpty ?? false) ? prev!.po : po,
        );
      }
      final m = (r['method'] as String? ?? '').trim();
      if (dbIsNonCashNoteMethod(m)) {
        final a = (r['amount'] as num?)?.toDouble() ?? 0.0;
        creditByDocKey[key] = (creditByDocKey[key] ?? 0.0) + a.abs();
        noteRows.add(r);
      } else {
        cashRows.add(r);
      }
    }
    final coveredDocKeys = cashRows.map(docKeyForRow).toSet();
    final syntheticDocRows = <Map<String, dynamic>>[];
    for (final nr in noteRows) {
      final key = docKeyForRow(nr);
      if (coveredDocKeys.add(key)) {
        syntheticDocRows.add({
          ...nr,
          'amount': 0.0,
          'method': '',
          'referenceNo': '',
          'discount': 0.0,
          'roundOff': 0.0,
          '_isSyntheticDoc': true,
        });
      }
    }
    final displayRows = <Map<String, dynamic>>[...cashRows, ...syntheticDocRows, ...noteRows];
    final appliedGrossDocKeys = <String>{};

    String rowDocSubLabel(Map<String, dynamic> r) {
      final m = (r['method'] as String? ?? '').trim();
      if (dbIsCreditNoteMethod(m)) return 'Credit Note • Non-Cash Offset';
      if (dbIsDebitNoteMethod(m)) return 'Debit Note • Non-Cash Offset';
      if (r['_isSyntheticDoc'] == true) return 'Settled via Non-Cash Offset';
      final a = (r['amount'] as num?)?.toDouble() ?? 0.0;
      if (a < -0.0001) return isVendor ? 'Refund Received' : 'Refund Issued';
      return '';
    }

    ({String so, String po}) refsForRow(Map<String, dynamic> r) {
      final key = docKeyForRow(r);
      final ownSo = rowSoLabel(r);
      final ownPo = rowPoLabel(r);
      final fallback = metaByDocKey[key];
      return (
        so: ownSo.isNotEmpty ? ownSo : (fallback?.so ?? ''),
        po: ownPo.isNotEmpty ? ownPo : (fallback?.po ?? ''),
      );
    }

    double displayAppliedForRow(Map<String, dynamic> r) {
      final m = (r['method'] as String? ?? '').trim();
      final isNote = dbIsNonCashNoteMethod(m);
      final amt = (r['amount'] as num?)?.toDouble() ?? 0.0;
      if (isNote) return -amt.abs();
      final key = docKeyForRow(r);
      final addCredit = appliedGrossDocKeys.add(key) ? (creditByDocKey[key] ?? 0.0) : 0.0;
      return amt + addCredit;
    }

    final tableWidgets = <pw.Widget>[];
    if (!is57mm) {
      tableWidgets.add(
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
          columnWidths: const {
            0: pw.FlexColumnWidth(2.1),
            1: pw.FlexColumnWidth(1.5),
            2: pw.FlexColumnWidth(1.5),
            3: pw.FlexColumnWidth(1.3),
            4: pw.FlexColumnWidth(1.1),
            5: pw.FlexColumnWidth(1.1),
            6: pw.FlexColumnWidth(1.5),
          },
          children: [
            pw.TableRow(
              repeat: true,
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('Document #', style: ts(d: -0.6, bold: true))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(isVendor ? 'PO #' : 'SO #', style: ts(d: -0.6, bold: true))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(isVendor ? 'SO / Ref #' : 'PO #', style: ts(d: -0.6, bold: true))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('Date', style: ts(d: -0.6, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Disc.', style: ts(d: -0.6, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Round', style: ts(d: -0.6, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Applied', style: ts(d: -0.6, bold: true)))),
              ],
            ),
            for (final r in displayRows)
              (() {
                final m = (r['method'] as String? ?? '').trim();
                final isNote = dbIsNonCashNoteMethod(m);
                final disc = (r['discount'] as num?)?.toDouble() ?? 0.0;
                final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
                final dtRaw = (r['paidAt'] as String? ?? r['baseDate'] as String? ?? '').trim();
                final dt = dtRaw.isNotEmpty ? DatabaseHelper.formatDateString(dtRaw) : '-';
                final dispAmt = displayAppliedForRow(r);
                final amtTxt = isNote
                    ? '-${formatMoney(dispAmt.abs())}'
                    : (isMixedNetRefund
                        ? formatMoney(dispAmt)
                        : formatMoney(dispAmt.abs()));
                final refs = refsForRow(r);
                final sub = rowDocSubLabel(r);
                final col1 = isVendor ? (refs.po.isEmpty ? '—' : refs.po) : (refs.so.isEmpty ? '—' : refs.so);
                final col2 = isVendor ? (refs.so.isEmpty ? '—' : refs.so) : (refs.po.isEmpty ? '—' : refs.po);
                return pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(5),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(rowDocLabel(r), style: ts(d: -0.6, bold: true)),
                          if (sub.isNotEmpty)
                            pw.Text(sub, style: ts(d: -1.8, italic: true, color: PdfColors.grey700)),
                        ],
                      ),
                    ),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(col1, style: ts(d: -0.8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(col2, style: ts(d: -0.8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(dt, style: ts(d: -0.9)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(disc > 0.005 ? '-${formatMoney(disc)}' : '—', style: ts(d: -0.8)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(ro.abs() > 0.005 ? '${ro > 0 ? '+' : '-'}${formatMoney(ro.abs())}' : '—', style: ts(d: -0.8)))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(amtTxt, style: ts(d: -0.6, bold: true)))),
                  ],
                );
              }()),
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(isCreditOnly ? 'NET CASH (OFFSET)' : (sumCredits > 0.005 ? 'NET CASH' : 'TOTAL'), style: ts(d: -0.6, bold: true))),
                pw.SizedBox(),
                pw.SizedBox(),
                pw.SizedBox(),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(sumDisc > 0.005 ? '-${formatMoney(sumDisc)}' : '—', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(sumRo.abs() > 0.005 ? '${sumRo > 0 ? '+' : '-'}${formatMoney(sumRo.abs())}' : '—', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney(isCreditOnly ? 0.0 : (isMixedNetRefund ? -netCash : netCash)), style: ts(d: -0.5, bold: true)))),
              ],
            ),
          ],
        ),
      );
    } else {
      for (final r in displayRows) {
        final m = (r['method'] as String? ?? '').trim();
        final isNote = dbIsNonCashNoteMethod(m);
        final disc = (r['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (r['roundOff'] as num?)?.toDouble() ?? 0.0;
        final dispAmt = displayAppliedForRow(r);
        final amtTxt = isNote
            ? '-${formatMoney(dispAmt.abs())}'
            : (isMixedNetRefund
                ? formatMoney(dispAmt)
                : formatMoney(dispAmt.abs()));
        final refs = refsForRow(r);
        final sub = rowDocSubLabel(r);
        final refLine = [
          if (refs.so.isNotEmpty) 'SO: ${refs.so}',
          if (refs.po.isNotEmpty) 'PO: ${refs.po}',
          if (sub.isNotEmpty) sub,
        ].join(' | ');
        tableWidgets.add(
          build57mmItemBlock(
            title: refLine.isNotEmpty ? '${rowDocLabel(r)}\n$refLine' : rowDocLabel(r),
            headers: const ['Disc', 'Round', 'Applied'],
            values: [
              disc > 0.005 ? '-${formatMoney(disc)}' : '-',
              ro.abs() > 0.005 ? '${ro > 0 ? '+' : '-'}${formatMoney(ro.abs())}' : '-',
              amtTxt,
            ],
            alignments: const {
              0: pw.Alignment.centerRight,
              1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight,
            },
          ),
        );
      }
    }

    final netLabel = isCreditOnly
        ? 'NET CASH (NON-CASH OFFSET)'
        : (isVendor
            ? (isRef ? 'NET CASH RECEIVED' : 'NET CASH PAID')
            : (isRef ? 'NET CASH REFUNDED' : 'NET CASH RECEIVED'));

    final List<pw.Widget> totalsList = [
      if (isMixedNetRefund) ...[
        finRow('Net Document Position (Refund Due)', formatMoney(grossApplied)),
        if (sumCredits > 0.005)
          finRow(isVendor ? 'Add: Debit Notes on Bills (Non-Cash)' : 'Add: Credit Notes on Invoices (Non-Cash)', '+${formatMoney(sumCredits)}'),
        if (sumDisc > 0.005)
          finRow('Add: Settlement Discounts Allowed', '+${formatMoney(sumDisc)}'),
        if (sumRo.abs() > 0.005)
          finRow('Payment Round-Off / Tolerance', '${(-sumRo) > 0 ? '+' : '-'}${formatMoney(sumRo.abs())}'),
      ] else ...[
        finRow(isRef ? 'Gross Refund Settled' : 'Gross Documents Allocated', formatMoney(isCreditOnly ? sumCredits : grossApplied)),
        if (sumCredits > 0.005)
          finRow(isVendor ? 'Less: Debit Notes (Non-Cash)' : 'Less: Credit Notes (Non-Cash)', '-${formatMoney(sumCredits)}'),
        if (sumDisc > 0.005)
          finRow('Less: Settlement Discounts', '-${formatMoney(sumDisc)}'),
        if (sumRo.abs() > 0.005)
          finRow('Payment Round-Off / Tolerance', '${sumRo > 0 ? '+' : '-'}${formatMoney(sumRo.abs())}'),
      ],
      pw.SizedBox(height: 3),
      pw.Container(
        padding: pw.EdgeInsets.symmetric(vertical: is57mm ? 3 : 5, horizontal: is57mm ? 3 : 6),
        decoration: pw.BoxDecoration(
          color: is57mm ? null : PdfColors.grey100,
          border: const pw.Border(
            top: pw.BorderSide(color: PdfColors.black, width: 1.0),
            bottom: pw.BorderSide(color: PdfColors.black, width: 1.0),
          ),
        ),
        child: finRow(netLabel, formatMoney(netCash), bold: true),
      ),
      if (isCreditOnly)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(
            'Note: Settled strictly via Credit/Debit Note offset. Zero cash/bank movement.',
            style: ts(d: -1.5, italic: true, color: PdfColors.grey700),
          ),
        ),
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 5),
        child: pw.Text(
          'Amount in Words: ${_amountInWords(netCash, currencyCode: ((biz['currencyCode'] as String?) ?? '').trim().isNotEmpty ? (biz['currencyCode'] as String) : ((biz['currencySymbol'] as String? ?? appSettingsNotifier.currencySymbol) == '₹' ? 'INR' : (biz['currencySymbol'] as String? ?? appSettingsNotifier.currencySymbol)))}',
          style: ts(d: is57mm ? -0.8 : -1.2, italic: true, bold: !is57mm),
        ),
      ),
      if (voucherNotes.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: pw.Text(
            'Remarks: ${voucherNotes.join(' | ')}',
            style: ts(d: is57mm ? -0.8 : -1.2, color: PdfColors.grey700),
          ),
        ),
    ];

    addDocPages(doc, false, [
      ...buildDocHeader(
        docTitle: titleLabel,
        isCancelled: false,
        metaLines: [
          'Voucher #: $voucherLabel',
          'Date: $issueDate',
          'Method: $methodStr',
          if (appSettingsNotifier.enableMultiAccounts && accountNames.isNotEmpty)
            'Account: ${accountNames.join(', ')}',
          if (refStr.isNotEmpty) 'Ref / UTR #: $refStr',
        ],
        partyLabel: partyLabel,
        partyName: partyName.isEmpty ? (isVendor ? 'Supplier' : 'Customer') : partyName,
        partyTaxLabel: taxLabel,
        partyTaxRegNo: partyTaxRegNo,
        partyPhone: partyPhone,
        partyEmail: partyEmail,
        partyAddress: partyAddress,
      ),
      pw.SizedBox(height: is57mm ? 6 : 10),
      ...tableWidgets,
      pw.SizedBox(height: is57mm ? 6 : 10),
      pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          ...totalsList,
          pw.SizedBox(height: is57mm ? 8 : 16),
          pw.Center(
            child: pw.Text(
              '*** ${isCreditOnly ? 'NON-CASH OFFSET RECORDED' : 'SETTLEMENT RECORDED'} ***',
              style: ts(d: is57mm ? -0.5 : -1.0, bold: true),
            ),
          ),
          if (!is57mm && appSettingsNotifier.showInvoiceSignatures) ...[
            pw.SizedBox(height: 28),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(children: [
                  pw.Container(width: 120, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
                  pw.SizedBox(height: 3),
                  pw.Text(isVendor ? 'Prepared / Authorised By' : 'Received By', style: ts(d: -1.5)),
                ]),
                pw.Column(children: [
                  pw.Container(width: 120, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
                  pw.SizedBox(height: 3),
                  pw.Text(isVendor ? 'Supplier Acknowledgement' : 'Customer Signature', style: ts(d: -1.5)),
                ]),
              ],
            ),
          ],
          pw.SizedBox(height: 8),
          pw.Center(
            child: pw.Text(
              'Computer-generated ${titleLabel.toLowerCase()} • Rental ERP',
              style: ts(d: -2.0, italic: true, color: PdfColors.grey700),
            ),
          ),
        ],
      ),
    ]);

    return doc.save();
  }

  /// Mirrored Delivery Challan (A/R — Rule 55 CGST Rules compliant) & Goods Receipt Note / GRN (A/P).
  /// Auto-fills all business/party tax IDs, HSN/SAC, UOM, assigned serial #s, and transit value,
  /// with print-ready write-in logistics fields (Transport Mode, Vehicle #, E-Way Bill #, Driver).
  static Future<Uint8List> generatePdfDispatchOrReceiptNote({
    required int docId,
    required bool isVendor,
    String pageSize = 'A4',
  }) async {
    final biz = await DatabaseHelper.getBusinessInfo();
    final db = await DatabaseHelper.getDatabase();
    final bool is57mm = pageSize == '57mm';
    final rawCurrCode = ((biz['currencyCode'] as String?) ?? '').trim();
    final rawCurrSym = (biz['currencySymbol'] as String? ?? appSettingsNotifier.currencySymbol).trim();
    final currencyCode = rawCurrCode.isNotEmpty ? rawCurrCode : (rawCurrSym == '₹' ? 'INR' : rawCurrSym);
    final bizTaxType = (biz['taxType'] as String? ?? 'none').toLowerCase();
    final isGst = bizTaxType == 'gst';
    final bizStateCode = (biz['stateCode'] as String? ?? '').trim();

    final String titleLabel = isVendor ? 'GOODS RECEIPT NOTE (GRN)' : 'DELIVERY CHALLAN';
    final String copyBanner = isVendor
        ? 'ORIGINAL FOR SUPPLIER  |  DUPLICATE FOR STORES'
        : 'ORIGINAL FOR CONSIGNEE  |  DUPLICATE FOR TRANSPORTER  |  TRIPLICATE FOR CONSIGNOR';
    final String partyLabel = isVendor ? 'RECEIVED FROM SUPPLIER' : 'CONSIGNEE / SITE';
    String docNo = '#$docId';
    String refNo = '';
    String extOrderRef = '';
    String docDate = '-';
    String returnOrDueDate = '';
    String partyName = isVendor ? 'Supplier' : 'Customer';
    String partyAddress = '';
    String partyPhone = '';
    String partyEmail = '';
    String partyTaxRegNo = '';
    String partyStateCode = '';
    String notes = '';
    String reasonForMovement = isVendor
        ? 'Goods received against Purchase Order'
        : 'Equipment rental / temporary site use — NOT FOR SALE';
    bool isRentalMovement = true;
    bool isCancelled = false;
    final items = <({
      String name,
      String serials,
      String hsn,
      String unit,
      int qty,
      int secondQty,
      double declaredValue,
      String status,
    })>[];

    if (isVendor) {
      final po = await db.purchaseOrdersDao.getPurchaseOrderById(docId);
      if (po == null) throw Exception('Purchase order not found.');
      docNo = ((po['poNumber'] as String?) ?? '').trim().isNotEmpty
          ? (po['poNumber'] as String).trim()
          : 'PO-$docId';
      refNo = ((po['billNumber'] as String?) ?? '').trim();
      extOrderRef = ((po['vendorOrderRef'] as String?) ?? '').trim();
      final orderType = ((po['orderType'] as String?) ?? 'purchase').toLowerCase();
      isRentalMovement = orderType == 'rental';
      reasonForMovement = isRentalMovement
          ? 'Hire-in equipment received for temporary use — NOT FOR SALE'
          : 'Goods received against Purchase Order';
      final rawDate = ((po['receivedDate'] as String?) ?? '').trim().isNotEmpty
          ? (po['receivedDate'] as String).trim()
          : ((po['orderDate'] as String?) ?? '').trim();
      docDate = rawDate.isNotEmpty ? DatabaseHelper.formatDateString(rawDate) : '-';
      final expRaw = ((po['expectedDeliveryDate'] as String?) ?? '').trim();
      if (expRaw.isNotEmpty) returnOrDueDate = DatabaseHelper.formatDateString(expRaw);
      final supId = po['supplierId'] as int?;
      final supplier = (supId != null ? await db.partiesDao.getPartyById(supId) : null) ?? <String, dynamic>{};
      partyName = ((supplier['name'] as String?) ?? (po['supplierName'] as String?) ?? 'Supplier').trim();
      partyAddress = ((supplier['address'] as String?) ?? (po['supplierAddress'] as String?) ?? '').trim();
      partyPhone = ((supplier['phone'] as String?) ?? (po['supplierPhone'] as String?) ?? '').trim();
      partyEmail = ((supplier['email'] as String?) ?? '').trim();
      partyTaxRegNo = ((supplier['taxRegNo'] as String?) ?? '').trim();
      partyStateCode = ((supplier['stateCode'] as String?) ?? '').trim();
      notes = ((po['notes'] as String?) ?? '').trim();
      isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
      final poItems = await db.purchaseOrdersDao.getPurchaseOrderItemsWithName(docId);
      for (final r in poItems) {
        if ((r['itemType'] as String? ?? 'goods').toLowerCase() == 'service') continue;
        final q = (r['qty'] as num?)?.toInt() ?? 0;
        final rec = (r['receivedQty'] as num?)?.toInt() ?? 0;
        final dmg = (r['damagedQty'] as num?)?.toInt() ?? 0;
        final effRec = (rec == 0 && dmg == 0 && (po['isReceived'] as int? ?? 1) == 1) ? q : rec;
        final unitCost = (r['unitCost'] as num?)?.toDouble() ?? 0.0;
        final rawLt = (r['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final val = rawLt > 0 ? rawLt : (q * unitCost);
        items.add((
          name: (r['itemName'] as String? ?? 'Item').trim(),
          serials: '',
          hsn: (r['taxCode'] as String? ?? '').trim(),
          unit: (r['billingUnit'] as String? ?? 'nos').trim(),
          qty: q,
          secondQty: effRec,
          declaredValue: val,
          status: dmg > 0 ? 'Dmg: $dmg' : (effRec >= q ? 'Received' : 'Pending'),
        ));
      }
    } else {
      final rows = await DatabaseHelper.getRentalsByOrder(docId);
      if (rows.isEmpty) throw Exception('Order not found.');
      final grp = RentalGroup(orderId: docId, items: rows);
      isRentalMovement = !grp.isSale;
      reasonForMovement = grp.isSale
          ? 'Goods dispatched for direct sale / delivery'
          : 'Equipment sent strictly for temporary rental / site use — NOT FOR SALE';
      docNo = grp.proformaNumber.trim().isNotEmpty
          ? grp.proformaNumber.trim()
          : (grp.invoiceNumber.trim().isNotEmpty ? grp.invoiceNumber.trim() : 'ORD-$docId');
      refNo = grp.invoiceNumber.trim() != docNo ? grp.invoiceNumber.trim() : '';
      extOrderRef = grp.customerRefNo.trim();
      docDate = grp.checkoutDate.isNotEmpty ? DatabaseHelper.formatDateString(grp.checkoutDate) : '-';
      final expRaw = (rows.first['expectedReturnDate'] as String? ?? '').trim();
      if (expRaw.isNotEmpty) returnOrDueDate = DatabaseHelper.formatDateString(expRaw);
      final custId = (rows.first['customerId'] as int?);
      final party = (custId != null ? await db.partiesDao.getPartyById(custId) : null) ?? <String, dynamic>{};
      partyName = grp.contractor.trim().isNotEmpty ? grp.contractor.trim() : 'Customer';
      partyAddress = grp.address.trim().isNotEmpty ? grp.address.trim() : ((party['address'] as String?) ?? '').trim();
      partyPhone = grp.phone.trim().isNotEmpty ? grp.phone.trim() : ((party['phone'] as String?) ?? '').trim();
      partyEmail = ((party['email'] as String?) ?? '').trim();
      partyTaxRegNo = ((party['taxRegNo'] as String?) ?? (rows.first['taxRegNo'] as String?) ?? '').trim();
      partyStateCode = ((party['stateCode'] as String?) ?? '').trim();
      notes = grp.notes.trim();
      isCancelled = grp.isCancelled;

      // Map assigned serialized asset numbers per itemId when present
      final serialByItem = <int, List<String>>{};
      try {
        final unitRows = await db.rawQuery(
          'SELECT itemId, serialNo FROM asset_units WHERE currentOrderId = ?',
          [docId],
        );
        for (final u in unitRows) {
          final iId = u['itemId'] as int?;
          final sNo = (u['serialNo'] as String? ?? '').trim();
          if (iId != null && sNo.isNotEmpty) {
            (serialByItem[iId] ??= []).add(sNo);
          }
        }
      } catch (_) {}

      // Map asset purchasePrice for Rule 55 transit declared value on rental goods
      final itemPurchaseById = <int, double>{};
      try {
        final itemRows = await db.rawQuery('SELECT id, purchasePrice FROM items');
        for (final it in itemRows) {
          final id = it['id'] as int?;
          final pp = (it['purchasePrice'] as num?)?.toDouble() ?? 0.0;
          if (id != null && pp > 0) itemPurchaseById[id] = pp;
        }
      } catch (_) {}

      for (final r in rows) {
        if ((r['itemType'] as String? ?? 'goods').toLowerCase() == 'service') continue;
        final q = (r['qty'] as num?)?.toInt() ?? 0;
        final itemId = r['itemId'] as int?;
        final ret = (r['returned'] as int? ?? 0) == 1;
        final dmg = (r['damagedQty'] as num?)?.toInt() ?? 0;
        final unitRate = (r['rentalRate'] as num?)?.toDouble() ?? 0.0;
        final costBasis = (r['costBasis'] as num?)?.toDouble() ?? 0.0;
        final purchasePrice = itemId != null ? (itemPurchaseById[itemId] ?? 0.0) : 0.0;
        final transitVal = grp.isSale
            ? (q * unitRate)
            : (costBasis > 0
                ? (q * costBasis)
                : (purchasePrice > 0 ? (q * purchasePrice) : (q * unitRate)));
        final serialList = itemId != null ? (serialByItem[itemId] ?? const <String>[]) : const <String>[];
        final rawUnit = (r['unit'] as String? ?? '').trim();
        final billingUnit = (r['billingUnit'] as String? ?? '').trim();
        items.add((
          name: (r['itemName'] as String? ?? 'Item').trim(),
          serials: serialList.join(', '),
          hsn: (r['taxCode'] as String? ?? '').trim(),
          unit: rawUnit.isNotEmpty ? rawUnit : (billingUnit.isNotEmpty ? billingUnit : 'nos'),
          qty: q,
          secondQty: ret ? q : 0,
          declaredValue: transitVal,
          status: (r['isCancelled'] as int? ?? 0) == 1
              ? 'Cancelled'
              : (dmg > 0 ? 'Dmg: $dmg' : (ret ? 'Returned' : 'Dispatched')),
        ));
      }
    }

    final countryCode = (biz['countryCode'] as String? ?? appSettingsNotifier.activeCountryCode).trim();
    final tax = DatabaseHelper.buildTaxSettings(
      (biz['taxType'] as String? ?? 'none'),
      (biz['taxMode'] as String? ?? 'exclusive'),
      (biz['taxRate'] as num?)?.toDouble() ?? 0.0,
      (biz['taxRegNo'] as String? ?? ''),
      countryCode: countryCode,
    );
    final taxLabel = (tax['label'] as String? ?? 'Tax ID').trim();
    final doc = pw.Document();
    final theme = await _preparePdfTheme(biz, tax, is57mm ? 7.5 : 9.5, is57mm, showTaxReg: true);
    final ts = theme['ts'] as pw.TextStyle Function({double d, bool bold, bool italic, PdfColor color});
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
      required bool isCancelled,
    });
    final totalUnits = items.fold<int>(0, (s, e) => s + e.qty);
    final totalSecond = items.fold<int>(0, (s, e) => s + e.secondQty);
    final totalDeclaredValue = items.fold<double>(0.0, (s, e) => s + e.declaredValue);
    final hasAnyValue = totalDeclaredValue > 0.005;

    final resolvedPartyState = TaxReportFormatter.resolveStateCode(
      explicitStateCode: partyStateCode,
      taxRegNo: partyTaxRegNo,
      countryCode: countryCode,
    );
    final resolvedBizState = TaxReportFormatter.resolveStateCode(
      explicitStateCode: bizStateCode,
      taxRegNo: (biz['taxRegNo'] as String? ?? ''),
      countryCode: countryCode,
    );
    final effectivePos = resolvedPartyState.isNotEmpty ? resolvedPartyState : resolvedBizState;
    final formattedPos = TaxReportFormatter.formatPlaceOfSupply(effectivePos, countryCode: countryCode);
    final placeOfSupply = formattedPos.isNotEmpty ? 'Place of Supply: $formattedPos' : '';

    addDocPages(doc, isCancelled, [
      if (!is57mm)
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 6),
          margin: const pw.EdgeInsets.only(bottom: 4),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            border: pw.Border.all(color: PdfColors.grey400, width: 0.4),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                (!isVendor && isGst) ? 'RULE 55 CGST RULES, 2017' : (isVendor ? 'GOODS RECEIPT RECORD' : 'DELIVERY / DISPATCH CHALLAN'),
                style: ts(d: -2.0, bold: true, color: PdfColors.grey800),
              ),
              pw.Text(copyBanner, style: ts(d: -2.2, color: PdfColors.grey700)),
            ],
          ),
        ),
      ...buildDocHeader(
        docTitle: titleLabel,
        isCancelled: isCancelled,
        metaLines: [
          '${isVendor ? 'GRN' : 'Challan'} #: $docNo',
          if (refNo.isNotEmpty) '${isVendor ? 'Bill' : 'Invoice'} #: $refNo',
          if (extOrderRef.isNotEmpty) '${isVendor ? 'Vendor SO' : 'PO'} #: $extOrderRef',
          'Date: $docDate',
          if (returnOrDueDate.isNotEmpty) '${isVendor ? 'Expected' : 'Return Due'}: $returnOrDueDate',
          if (placeOfSupply.isNotEmpty) placeOfSupply,
        ],
        partyLabel: partyLabel,
        partyName: partyName,
        partyTaxLabel: taxLabel,
        partyTaxRegNo: partyTaxRegNo,
        partyPhone: partyPhone,
        partyEmail: partyEmail,
        partyAddress: partyAddress,
      ),
      if (!is57mm)
        pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.only(bottom: 6),
          padding: const pw.EdgeInsets.all(5),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400, width: 0.4),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Reason for Movement: $reasonForMovement', style: ts(d: -1.0, bold: true)),
              pw.SizedBox(height: 5),
              pw.Row(
                children: [
                  pw.Expanded(child: pw.Text('Mode: Road / ____________', style: ts(d: -1.3, color: PdfColors.grey800))),
                  pw.Expanded(child: pw.Text('Vehicle #: _______________', style: ts(d: -1.3, color: PdfColors.grey800))),
                  pw.Expanded(child: pw.Text('E-Way Bill #: _____________', style: ts(d: -1.3, color: PdfColors.grey800))),
                  pw.Expanded(child: pw.Text('Driver / LR: ______________', style: ts(d: -1.3, color: PdfColors.grey800))),
                ],
              ),
            ],
          ),
        )
      else ...[
        pw.Text('Reason: $reasonForMovement', style: ts(d: -0.8, bold: true)),
        pw.Text('Veh #: ____________  EWB: ____________', style: ts(d: -0.8, color: PdfColors.grey700)),
        pw.SizedBox(height: 3),
      ],
      if (is57mm) ...[
        pw.Divider(height: 4, borderStyle: pw.BorderStyle.dashed),
        for (final it in items) ...[
          pw.Text(
            '${it.name}${it.hsn.isNotEmpty ? ' (${it.hsn})' : ''}',
            style: ts(d: 0, bold: true),
          ),
          if (it.serials.isNotEmpty)
            pw.Text('S/N: ${it.serials}', style: ts(d: -1.0, italic: true, color: PdfColors.grey700)),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('${it.qty} ${it.unit}', style: ts(d: -0.5)),
              pw.Text('${isVendor ? 'Rec' : 'Ret'}: ${it.secondQty}', style: ts(d: -0.5)),
              pw.Text(it.status, style: ts(d: -0.5, bold: true)),
            ],
          ),
          pw.Divider(height: 4, thickness: 0.3, borderStyle: pw.BorderStyle.dashed),
        ],
      ] else
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.4),
          columnWidths: {
            0: const pw.FixedColumnWidth(22),
            1: const pw.FlexColumnWidth(3.4),
            2: const pw.FlexColumnWidth(1.2),
            3: const pw.FixedColumnWidth(38),
            4: const pw.FixedColumnWidth(34),
            5: const pw.FixedColumnWidth(38),
            if (hasAnyValue) 6: const pw.FlexColumnWidth(1.4),
            hasAnyValue ? 7 : 6: const pw.FlexColumnWidth(1.2),
          },
          children: [
            pw.TableRow(
              repeat: true,
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('#', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Item Description / Serial #', style: ts(d: -0.8, bold: true))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('HSN/SAC', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('UOM', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('Qty', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(isVendor ? 'Rec\'d' : 'Ret\'d', style: ts(d: -0.8, bold: true)))),
                if (hasAnyValue)
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(isRentalMovement ? 'Declared Val*' : 'Value', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('Status', style: ts(d: -0.8, bold: true)))),
              ],
            ),
            for (int i = 0; i < items.length; i++)
              pw.TableRow(
                children: [
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('${i + 1}', style: ts(d: -0.9)))),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(items[i].name, style: ts(d: -0.7, bold: true)),
                        if (items[i].serials.isNotEmpty)
                          pw.Text('S/N: ${items[i].serials}', style: ts(d: -1.8, italic: true, color: PdfColors.grey700)),
                      ],
                    ),
                  ),
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(items[i].hsn.isEmpty ? '—' : items[i].hsn, style: ts(d: -0.9)))),
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(items[i].unit, style: ts(d: -0.9)))),
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('${items[i].qty}', style: ts(d: -0.8, bold: true)))),
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('${items[i].secondQty}', style: ts(d: -0.9)))),
                  if (hasAnyValue)
                    pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(items[i].declaredValue > 0 ? formatMoney(items[i].declaredValue) : '—', style: ts(d: -0.9)))),
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text(items[i].status, style: ts(d: -0.9)))),
                ],
              ),
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey100),
              children: [
                pw.SizedBox(),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('TOTAL', style: ts(d: -0.8, bold: true))),
                pw.SizedBox(),
                pw.SizedBox(),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('$totalUnits', style: ts(d: -0.8, bold: true)))),
                pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.center, child: pw.Text('$totalSecond', style: ts(d: -0.8, bold: true)))),
                if (hasAnyValue)
                  pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(formatMoney(totalDeclaredValue), style: ts(d: -0.8, bold: true)))),
                pw.SizedBox(),
              ],
            ),
          ],
        ),
      pw.SizedBox(height: is57mm ? 5 : 8),
      if (hasAnyValue && !is57mm)
        pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text(
            'Declared Value in Words: ${_amountInWords(totalDeclaredValue, currencyCode: currencyCode)}',
            style: ts(d: -1.3, italic: true),
          ),
        ),
      if (is57mm)
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 3),
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColors.black, width: 0.9),
              bottom: pw.BorderSide(color: PdfColors.black, width: 0.9),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Units: $totalUnits', style: ts(d: 0, bold: true)),
              pw.Text('${isVendor ? 'Rec\'d' : 'Ret\'d'}: $totalSecond', style: ts(d: 0, bold: true)),
            ],
          ),
        ),
      if (notes.isNotEmpty) ...[
        pw.SizedBox(height: 5),
        pw.Text('Notes: $notes', style: ts(d: -1.2, italic: true, color: PdfColors.grey700)),
      ],
      pw.SizedBox(height: 6),
      pw.Container(
        width: double.infinity,
        padding: pw.EdgeInsets.all(is57mm ? 3 : 5),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400, width: 0.4),
        ),
        child: pw.Text(
          isVendor
              ? 'Declaration: Goods received above are subject to physical inspection & verification against Purchase Order terms. Discrepancies/damages are noted under Status.'
              : (isRentalMovement
                  ? 'Declaration: 1. Goods above are moving strictly for temporary rental/site use and do not involve transfer of ownership. 2. *Declared Val is estimated asset value for transit/E-Way Bill under Rule 55 (not rental billing). 3. Tax invoice for rental charges will be raised separately as per agreed terms.'
                  : 'Declaration: Certified that particulars above are true and goods were dispatched in good working condition.'),
          style: ts(d: is57mm ? -1.2 : -1.8, color: PdfColors.grey700),
        ),
      ),
      pw.SizedBox(height: is57mm ? 14 : 28),
      if (is57mm)
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(width: 75, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
            pw.Text(isVendor ? 'Received & Checked By' : 'Dispatched By', style: ts(d: -1.0)),
            pw.SizedBox(height: 16),
            pw.Container(width: 75, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
            pw.Text('Transporter / Driver', style: ts(d: -1.0)),
            pw.SizedBox(height: 16),
            pw.Container(width: 75, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
            pw.Text(isVendor ? 'Supplier Signature' : 'Received in Good Condition', style: ts(d: -1.0)),
          ],
        )
      else
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(children: [
              pw.Container(width: 130, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
              pw.SizedBox(height: 3),
              pw.Text(isVendor ? 'Received & Inspected By' : 'Prepared / Dispatched By', style: ts(d: -1.2, bold: true)),
              pw.Text('Name / Sign / Date', style: ts(d: -2.0, color: PdfColors.grey700)),
            ]),
            pw.Column(children: [
              pw.Container(width: 130, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
              pw.SizedBox(height: 3),
              pw.Text('Transporter / Driver', style: ts(d: -1.2, bold: true)),
              pw.Text('Name / Vehicle / Sign', style: ts(d: -2.0, color: PdfColors.grey700)),
            ]),
            pw.Column(children: [
              pw.Container(width: 135, decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.black, width: 0.6)))),
              pw.SizedBox(height: 3),
              pw.Text(isVendor ? 'Supplier Representative' : 'Receiver (Good Condition)', style: ts(d: -1.2, bold: true)),
              pw.Text('Name / Stamp / Date / Sign', style: ts(d: -2.0, color: PdfColors.grey700)),
            ]),
          ],
        ),
      pw.SizedBox(height: 8),
      pw.Center(
        child: pw.Text(
          'Computer-generated ${isVendor ? 'goods receipt note' : 'delivery challan'} • Rental ERP',
          style: ts(d: -2.0, italic: true, color: PdfColors.grey700),
        ),
      ),
    ]);

    return doc.save();
  }
}
