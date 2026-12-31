//---------------------------------------------------------------------
// Rental Manager — Universal Report & Tax Export Center (XLSX + PDF)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database_helper.dart';
import '../database/db_utils.dart' show dbIsNonCashNoteMethod, dbRoundMoney;
import '../main.dart' show RentalGroup, RentalUtils, formatMoney, groupRentalsByInvoice;
import 'erp_ledger_service.dart';
import 'pdf_service.dart';
import 'tax_report_formatter.dart';
import 'xlsx_writer.dart';

enum ExportFormat { xlsx, pdf }

enum ExportReportType {
  // A/R — Customers
  arOpenInvoices('Open / Unpaid Invoices', 'A/R', defaultPeriod: 'All Time', isSnapshot: true),
  arAllInvoices('All Final Invoices', 'A/R', defaultPeriod: 'This Month'),
  arProformas('Proformas / Active Rentals', 'A/R', defaultPeriod: 'All Time', isSnapshot: true),

  // A/P — Suppliers (Mirror)
  apOpenBills('Open / Unpaid Vendor Bills', 'A/P', defaultPeriod: 'All Time', isSnapshot: true),
  apAllBills('All Vendor Bills', 'A/P', defaultPeriod: 'This Month'),
  apPendingPos('Pending POs / Hire-Ins', 'A/P', defaultPeriod: 'All Time', isSnapshot: true),

  // Parties Directory (A/R <-> A/P Mirror)
  partiesCustomers('Customers Directory & Balances', 'Parties', defaultPeriod: 'All Time', isSnapshot: true),
  partiesSuppliers('Suppliers Directory & Balances', 'Parties', defaultPeriod: 'All Time', isSnapshot: true),

  // Cash & Settlements
  arCollections('Collection Report (A/R Payments)', 'Cash', defaultPeriod: 'This Month'),
  apPayments('Payment Outflow Report (A/P Payments)', 'Cash', defaultPeriod: 'This Month'),
  partyStatement('Party Statement (Running Ledger)', 'Cash', defaultPeriod: 'All Time', isSnapshot: true),

  // Tax & Compliance
  taxFiling('Region-Aware Tax Filing Report', 'Tax', defaultPeriod: 'This Quarter'),
  cnRegister('Credit Notes Register (A/R)', 'Tax', defaultPeriod: 'This Month'),
  dnRegister('Debit Notes Register (A/P)', 'Tax', defaultPeriod: 'This Month'),

  // Accounting & Assets
  profitAndLoss('Profit & Loss (P&L)', 'Assets', defaultPeriod: 'This Month'),
  agingSummary('A/R & A/P Aging Summary', 'Assets', defaultPeriod: 'All Time', isSnapshot: true),
  expenseRevenue('Expense & Revenue Ledger', 'Assets', defaultPeriod: 'This Month'),
  stockList('Inventory Stock List', 'Assets', defaultPeriod: 'All Time', isSnapshot: true),
  inventoryValuation('Inventory Valuation (SLM & WDV)', 'Assets', defaultPeriod: 'All Time', isSnapshot: true),
  lossesBadDebt('Losses & Bad Debt Write-Offs', 'Assets', defaultPeriod: 'All Time', isSnapshot: true),
  trialBalance('Trial Balance (GL)', 'Assets', defaultPeriod: 'All Time', isSnapshot: true),
  balanceSheet('Balance Sheet (GL)', 'Assets', defaultPeriod: 'All Time', isSnapshot: true);

  final String label;
  final String category;
  final String defaultPeriod;
  final bool isSnapshot;
  const ExportReportType(
    this.label,
    this.category, {
    this.defaultPeriod = 'This Month',
    this.isSnapshot = false,
  });
}

class ExportResult {
  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final int rowCount;

  const ExportResult({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    required this.rowCount,
  });
}

class _ReportTableData {
  final String heading;
  final List<String> headers;
  final List<List<Object?>> rows;
  final List<bool> numericCols;
  final List<bool> integerCols;
  final List<bool> plainNumCols;
  final List<bool> percentCols;
  final List<double> widths;
  final List<Object?>? totals;

  const _ReportTableData({
    required this.heading,
    required this.headers,
    required this.rows,
    required this.numericCols,
    this.integerCols = const [],
    this.plainNumCols = const [],
    this.percentCols = const [],
    this.widths = const [],
    this.totals,
  });
}

/// Pure-Dart multi-sheet `.xlsx` & CPA-compliant PDF report exporter covering
/// A/R, A/P, Cash/Settlements, Tax Filing, P&L, Aging, Inventory, and Losses.
class ExportService {
  static String sanitizeFileName(String raw) {
    var cleaned = raw
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F\x7F-\x9F]'), '_')
        .replaceAll(RegExp(r'\.\.+'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .trim();
    if (cleaned.isEmpty) return 'RentalERP_Report';
    final upperBase = cleaned.split('.').first.toUpperCase();
    if (RegExp(r'^(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])$').hasMatch(upperBase)) {
      cleaned = '_$cleaned';
    }
    return cleaned.length > 80 ? cleaned.substring(0, 80) : cleaned;
  }

  static bool isNonCashNoteMethod(String method) => dbIsNonCashNoteMethod(method);

  static double _round2(num v) => dbRoundMoney(v);

  static DateTime? _parseIso(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    final dt = DateTime.tryParse(s) ?? DateTime.tryParse(s.split('T').first);
    return dt?.toLocal();
  }

  static String _fmtDate(dynamic raw) {
    final dt = _parseIso(raw);
    if (dt == null) return (raw?.toString() ?? '').trim();
    return DatabaseHelper.formatDateFromDt(dt);
  }

  static ({DateTime? start, DateTime? end}) _resolveDateRange(
    String period, {
    int fyStartMonth = 4,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    switch (period) {
      case 'Today':
        final d = DateTime(now.year, now.month, now.day);
        return (start: d, end: DateTime(now.year, now.month, now.day, 23, 59, 59, 999, 999));
      case 'This Month':
        return (
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59, 999, 999),
        );
      case 'Last Month':
        return (
          start: DateTime(now.year, now.month - 1, 1),
          end: DateTime(now.year, now.month, 0, 23, 59, 59, 999, 999),
        );
      case 'This Quarter':
        final qStartMonth = ((now.month - 1) ~/ 3) * 3 + 1;
        return (
          start: DateTime(now.year, qStartMonth, 1),
          end: DateTime(now.year, qStartMonth + 3, 0, 23, 59, 59, 999, 999),
        );
      case 'This Year':
        return (
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31, 23, 59, 59, 999, 999),
        );
      case 'This Financial Year':
        final startYear = now.month >= fyStartMonth ? now.year : now.year - 1;
        return (
          start: DateTime(startYear, fyStartMonth, 1),
          end: DateTime(startYear + 1, fyStartMonth, 0, 23, 59, 59, 999, 999),
        );
      case 'Custom Range':
        if (customStart != null && customEnd != null) {
          return (
            start: DateTime(customStart.year, customStart.month, customStart.day),
            end: DateTime(customEnd.year, customEnd.month, customEnd.day, 23, 59, 59, 999, 999),
          );
        }
        return (start: null, end: null);
      case 'All Time':
      default:
        return (start: null, end: null);
    }
  }

  static bool _inRange(dynamic rawDate, ({DateTime? start, DateTime? end}) range) {
    if (range.start == null && range.end == null) return true;
    final dt = _parseIso(rawDate);
    if (dt == null) return false;
    if (range.start != null && dt.isBefore(range.start!)) return false;
    if (range.end != null && dt.isAfter(range.end!)) return false;
    return true;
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

  /// Formats the mirrored A/R & A/P "Type / Status" column so type (Sale vs
  /// Rental / Purchase vs Hire-In) and payment status stay clear at a glance.
  static String formatOrderTypeStatus({
    required String typeLabel,
    required bool isCompleted,
    required double paid,
    required double balance,
    required String openLabel,
  }) {
    if (!isCompleted) return '$typeLabel - $openLabel';
    final String payState;
    if (balance < -0.009) {
      payState = 'Refund Due';
    } else if (balance <= 0.009) {
      payState = 'Paid';
    } else if (paid > 0.009) {
      payState = 'Partial';
    } else {
      payState = 'Unpaid';
    }
    return '$typeLabel - $payState';
  }

  static String _buildFileName({
    required Map<String, dynamic> biz,
    required ExportReportType reportType,
    required String period,
    required ExportFormat format,
  }) {
    final bizName = (biz['name'] as String? ?? '').trim().isEmpty ? 'RentalERP' : (biz['name'] as String).trim();
    final ts = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final ext = format == ExportFormat.xlsx ? 'xlsx' : 'pdf';
    final base = sanitizeFileName('${bizName}_${reportType.name}_${period}_$ts');
    return '$base.$ext';
  }

  /// Generates an `.xlsx` or `.pdf` report in memory.
  static Future<ExportResult> generateReport({
    required ExportReportType reportType,
    required ExportFormat format,
    required String period,
    DateTime? customStart,
    DateTime? customEnd,
    int? partyId,
    String? partyType,
    String? partyName,
  }) async {
    final biz = await DatabaseHelper.getBusinessInfo();
    final db = await DatabaseHelper.getDatabase();
    final fyStartMonth = await db.reportsDao.getFyStartMonth();
    final range = _resolveDateRange(
      period,
      fyStartMonth: fyStartMonth,
      customStart: customStart,
      customEnd: customEnd,
    );
    final periodLabel = (period == 'Custom Range' && customStart != null && customEnd != null)
        ? '${DatabaseHelper.formatDateFromDt(customStart)} – ${DatabaseHelper.formatDateFromDt(customEnd)}'
        : period;

    final metrics = <({String label, String value, bool bold})>[];
    final tables = <_ReportTableData>[];
    final notes = <String>[];
    var title = reportType.label;
    var landscape = false;

    switch (reportType) {
      case ExportReportType.arOpenInvoices:
      case ExportReportType.arAllInvoices:
      case ExportReportType.arProformas:
        final rows = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true, includeDueTerms: true);
        final partyMetaMap = await db.reportsDao.getPartyMetaMap();
        final arAllocMap = await db.financeDao.getAllocatedCreditByTarget('order');
        final groups = groupRentalsByInvoice(rows).where((g) {
          final hasFinal = g.invoiceNumber.trim().isNotEmpty;
          final cn = g.orderId != null ? (arAllocMap[g.orderId!] ?? 0.0) : 0.0;
          final netBal = g.balance - cn;
          switch (reportType) {
            case ExportReportType.arOpenInvoices:
              return hasFinal && netBal > 0.009 && _inRange(g.checkoutDate, range);
            case ExportReportType.arAllInvoices:
              return hasFinal && _inRange(g.checkoutDate, range);
            case ExportReportType.arProformas:
              return !hasFinal && _inRange(g.checkoutDate, range);
            default:
              return false;
          }
        }).toList()
          ..sort((a, b) => b.checkoutDate.compareTo(a.checkoutDate));

        double sumTotal = 0, sumPaid = 0, sumBal = 0, sumBadDebt = 0;
        final dataRows = <List<Object?>>[];
        final lineItemRows = <List<Object?>>[];

        for (final g in groups) {
          final cn = g.orderId != null ? (arAllocMap[g.orderId!] ?? 0.0) : 0.0;
          final tot = _round2(g.grandTotal);
          final paid = _round2(g.advance + cn);
          final bal = _round2(g.balance - cn);
          sumTotal += tot;
          sumPaid += paid;
          sumBal += bal;
          sumBadDebt += _round2(g.badDebt);
          final invNo = g.invoiceNumber.trim();
          final orderSo = (g.items.first['orderProformaNumber'] as String? ?? '').trim();
          final salesOrder = orderSo.isNotEmpty
              ? orderSo
              : (g.proformaNumber.trim().isNotEmpty ? g.proformaNumber.trim() : '#${g.orderId ?? g.fallbackId}');
          final custPo = g.customerRefNo.trim();
          final lineDocNo = invNo.isNotEmpty ? invNo : salesOrder;
          final meta = g.customerId != null ? partyMetaMap[g.customerId!] : null;
          final status = formatOrderTypeStatus(
            typeLabel: g.isSale ? 'Sale' : 'Rental',
            isCompleted: g.isSale ? invNo.isNotEmpty : (invNo.isNotEmpty && g.isFullyReturned),
            paid: paid,
            balance: bal,
            openLabel: g.isSale ? 'Pending' : 'Active',
          );
          dataRows.add([
            meta?.accountNo ?? '',
            g.contractor,
            invNo,
            salesOrder,
            custPo,
            _fmtDate(g.checkoutDate),
            g.dueDate.trim().isNotEmpty ? _fmtDate(g.dueDate) : '',
            status,
            tot,
            paid,
            bal,
          ]);
          for (final item in g.items) {
            if ((item['isCancelled'] as int? ?? 0) == 1) continue;
            lineItemRows.add([
              lineDocNo,
              (item['itemName'] as String? ?? 'Item').trim(),
              (item['qty'] as num?)?.toInt() ?? 0,
              _round2((item['rentalRate'] as num?)?.toDouble() ?? 0.0),
              (item['billingUnit'] as String? ?? 'day'),
              (item['taxCode'] as String? ?? '').trim(),
              _round2((item['taxRate'] as num?)?.toDouble() ?? 0.0),
            ]);
          }
        }

        metrics.addAll([
          (label: 'Documents', value: '${groups.length}', bold: true),
          (label: 'Total Value', value: formatMoney(_round2(sumTotal)), bold: true),
          (label: 'Paid / Advance', value: formatMoney(_round2(sumPaid)), bold: false),
          (label: 'Balance Due', value: formatMoney(_round2(sumBal)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Summary',
          headers: const ['Acct #', 'Customer', 'Doc #', 'Sales Order', 'Customer PO', 'Date', 'Due Date', 'Type / Status', 'Total', 'Paid', 'Balance'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, false, false, true, true, true],
          widths: const [9, 20, 14, 14, 13, 11, 11, 18, 12, 12, 12],
          totals: ['Total (${groups.length})', '', '', '', '', '', '', '', _round2(sumTotal), _round2(sumPaid), _round2(sumBal)],
        ));
        if (format == ExportFormat.xlsx && lineItemRows.isNotEmpty) {
          tables.add(_ReportTableData(
            heading: 'Line Items',
            headers: const ['Doc #', 'Item', 'Qty', 'Rate', 'Unit', 'Tax Code', 'Tax %'],
            rows: lineItemRows,
            numericCols: const [false, false, false, true, false, false, false],
            integerCols: const [false, false, true, false, false, false, false],
            percentCols: const [false, false, false, false, false, false, true],
            widths: const [16, 28, 8, 12, 9, 12, 9],
          ));
        }
        if (sumBadDebt > 0.009) {
          notes.add('Bad debt write-offs of ${formatMoney(_round2(sumBadDebt))} are already deducted from Balance Due.');
        }
        landscape = true;
        break;

      case ExportReportType.apOpenBills:
      case ExportReportType.apAllBills:
      case ExportReportType.apPendingPos:
        final poRows = await db.reportsDao.getExportPurchaseOrders();
        final apAllocMap = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
        final filtered = poRows.where((po) {
          if ((po['isCancelled'] as int? ?? 0) == 1) return false;
          final eff = DatabaseHelper.effectivePOFinancials(po);
          final poId = po['id'] as int?;
          final dn = poId != null ? (apAllocMap[poId] ?? 0.0) : 0.0;
          final netBal = eff.balance - dn;
          final isReceived = (po['isReceived'] as int? ?? 1) == 1;
          final dt = (po['receivedDate'] as String? ?? '').trim().isNotEmpty ? po['receivedDate'] : po['orderDate'];
          switch (reportType) {
            case ExportReportType.apOpenBills:
              return isReceived && netBal > 0.009 && _inRange(dt, range);
            case ExportReportType.apPendingPos:
              return !isReceived && _inRange(po['orderDate'], range);
            case ExportReportType.apAllBills:
            default:
              return isReceived && _inRange(dt, range);
          }
        }).toList();

        double sumTotal = 0, sumPaid = 0, sumBal = 0;
        final dataRows = <List<Object?>>[];
        final lineItemRows = <List<Object?>>[];
        for (final po in filtered) {
          final eff = DatabaseHelper.effectivePOFinancials(po);
          final poId = po['id'] as int?;
          final dn = poId != null ? (apAllocMap[poId] ?? 0.0) : 0.0;
          final billNo = (po['billNumber'] as String? ?? '').trim();
          final poNo = (po['poNumber'] as String? ?? '').trim().isNotEmpty
              ? (po['poNumber'] as String).trim()
              : '#${po['id']}';
          final lineDocNo = billNo.isNotEmpty ? billNo : poNo;
          final tot = _round2(eff.grandTotal);
          final paid = _round2(((po['amountPaid'] as num?)?.toDouble() ?? 0.0) + dn);
          final bal = _round2(eff.balance - dn);
          sumTotal += tot;
          sumPaid += paid;
          sumBal += bal;
          final isRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
          final isReceived = (po['isReceived'] as int? ?? 1) == 1;
          final typeStatus = formatOrderTypeStatus(
            typeLabel: isRental ? 'Hire-In' : 'Purchase',
            isCompleted: isReceived,
            paid: paid,
            balance: bal,
            openLabel: 'Pending',
          );
          final dueRaw = (po['dueDate'] as String? ?? '').trim();
          final vendorSo = (po['vendorOrderRef'] as String? ?? '').trim();
          dataRows.add([
            (po['supplierNumber'] as String? ?? '').trim(),
            (po['supplierName'] as String? ?? 'Supplier').trim(),
            billNo,
            poNo,
            vendorSo,
            _fmtDate(po['orderDate']),
            dueRaw.isNotEmpty ? _fmtDate(dueRaw) : '',
            typeStatus,
            tot,
            paid,
            bal,
          ]);

          // Mirror A/R's XLSX Line Items sheet by parsing itemsSummary
          final rawSummary = (po['itemsSummary'] as String? ?? '').trim();
          if (rawSummary.isNotEmpty) {
            for (final chunk in rawSummary.split('^')) {
              final parts = chunk.split('|');
              if (parts.length < 5) continue;
              final itemName = parts[0].trim();
              final qty = int.tryParse(parts[1]) ?? 0;
              final unitCost = _round2(double.tryParse(parts[2]) ?? 0.0);
              final taxRate = _round2(double.tryParse(parts[4]) ?? 0.0);
              final taxCode = parts.length > 6 ? parts[6].trim() : '';
              final billingUnit = parts.length > 12 && parts[12].trim().isNotEmpty ? parts[12].trim() : 'unit';
              final isServiceLine = parts.length > 14 && parts[14].trim().toLowerCase() == 'service';
              lineItemRows.add([
                lineDocNo,
                itemName,
                qty,
                unitCost,
                isServiceLine
                    ? 'flat'
                    : (isRental ? billingUnit : (parts.length > 13 && parts[13].trim().isNotEmpty ? parts[13].trim() : 'unit')),
                taxCode,
                taxRate,
              ]);
            }
          }
        }
        metrics.addAll([
          (label: 'Documents', value: '${filtered.length}', bold: true),
          (label: 'Total Value', value: formatMoney(_round2(sumTotal)), bold: true),
          (label: 'Paid', value: formatMoney(_round2(sumPaid)), bold: false),
          (label: 'Balance Payable', value: formatMoney(_round2(sumBal)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Summary',
          headers: const ['Acct #', 'Supplier', 'Bill #', 'PO #', 'Supplier SO', 'Date', 'Due Date', 'Type / Status', 'Total', 'Paid', 'Balance'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, false, false, true, true, true],
          widths: const [9, 20, 14, 14, 13, 11, 11, 18, 12, 12, 12],
          totals: ['Total (${filtered.length})', '', '', '', '', '', '', '', _round2(sumTotal), _round2(sumPaid), _round2(sumBal)],
        ));
        if (format == ExportFormat.xlsx && lineItemRows.isNotEmpty) {
          tables.add(_ReportTableData(
            heading: 'Line Items',
            headers: const ['Doc #', 'Item', 'Qty', 'Unit Cost', 'Unit', 'Tax Code', 'Tax %'],
            rows: lineItemRows,
            numericCols: const [false, false, false, true, false, false, false],
            integerCols: const [false, false, true, false, false, false, false],
            percentCols: const [false, false, false, false, false, false, true],
            widths: const [16, 28, 8, 12, 9, 12, 9],
          ));
        }
        landscape = true;
        break;

      case ExportReportType.arCollections:
      case ExportReportType.apPayments:
        final isAP = reportType == ExportReportType.apPayments;
        final rawRows = await db.reportsDao.getExportPaymentRows(isAP: isAP);
        final rows = rawRows.where((r) => _inRange(r['paidAt'], range)).toList();

        double cashTotal = 0.0, nonCashNoteTotal = 0.0, discTotal = 0.0, roTotal = 0.0;
        final dataRows = <List<Object?>>[];
        for (final r in rows) {
          final amt = _round2((r['amount'] as num?)?.toDouble() ?? 0.0);
          final disc = _round2((r['discount'] as num?)?.toDouble() ?? 0.0);
          final ro = _round2((r['roundOff'] as num?)?.toDouble() ?? 0.0);
          final method = (r['method'] as String? ?? '').trim();
          final isNonCash = isNonCashNoteMethod(method);
          if (isNonCash) {
            nonCashNoteTotal += amt;
          } else {
            cashTotal += amt;
          }
          discTotal += disc;
          roTotal += ro;
          final docNo = isAP
              ? ((r['billNumber'] as String? ?? '').trim().isNotEmpty ? r['billNumber'] : r['poNumber'])
              : ((r['invoiceNumber'] as String? ?? '').trim().isNotEmpty ? r['invoiceNumber'] : r['proformaNumber']);
          dataRows.add([
            (r['partyNumber'] as String? ?? '').trim(),
            (r['partyName'] as String? ?? '').trim(),
            _fmtDate(r['paidAt']),
            (r['batchId'] as String? ?? '').trim(),
            (docNo?.toString() ?? '').trim(),
            (r['extRef'] as String? ?? '').trim(),
            method,
            (r['cashAccountName'] as String? ?? '').trim(),
            (r['referenceNo'] as String? ?? '').trim(),
            amt,
            disc,
            ro,
            (r['notes'] as String? ?? '').trim(),
          ]);
        }

        metrics.addAll([
          (label: 'Entries', value: '${rows.length}', bold: false),
          (label: isAP ? 'Net Cash/Bank Paid' : 'Net Cash/Bank Collected', value: formatMoney(_round2(cashTotal)), bold: true),
          (label: isAP ? 'Non-Cash DN Offsets' : 'Non-Cash CN Offsets', value: formatMoney(_round2(nonCashNoteTotal)), bold: false),
          (label: 'Discounts', value: formatMoney(_round2(discTotal)), bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: isAP ? 'A/P Payment Outflows' : 'A/R Collections',
          headers: const ['Acct #', 'Party', 'Date', 'Voucher', 'Doc #', 'PO/SO Ref', 'Method', 'Account', 'Ref #', 'Amount', 'Disc.', 'Round-Off', 'Notes'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, false, false, false, true, true, true, false],
          widths: const [9, 19, 11, 13, 12, 12, 11, 14, 12, 12, 10, 10, 18],
          totals: ['Cash Total (excl. CN/DN)', '', '', '', '', '', '', '', '', _round2(cashTotal), _round2(discTotal), _round2(roTotal), ''],
        ));
        notes.add(isAP
            ? 'Non-cash Debit Note offset rows are shown for audit traceability and excluded from Net Cash/Bank Paid.'
            : 'Non-cash Credit Note offset rows are shown for audit traceability and excluded from Net Cash/Bank Collected.');
        landscape = true;
        break;

      case ExportReportType.partyStatement:
        final isSupplier = (partyType ?? 'Customer').toLowerCase() == 'supplier';
        title = '${partyName ?? (isSupplier ? 'Supplier' : 'Customer')} Statement';
        final partyMetaMap = await db.reportsDao.getPartyMetaMap();
        final partyAcctNo = partyId != null ? (partyMetaMap[partyId]?.accountNo ?? '') : '';
        final ledgerEntries = <({DateTime date, String acctNo, String docNo, String type, double debit, double credit, String note})>[];
        double openingBalance = 0.0;

        bool isBeforeRange(dynamic rawDate) {
          if (range.start == null) return false;
          final dt = _parseIso(rawDate);
          return dt != null && dt.isBefore(range.start!);
        }

        void addEntry({
          required DateTime date,
          required String acctNo,
          required dynamic rawDate,
          required String docNo,
          required String type,
          required double debit,
          required double credit,
          required String note,
        }) {
          final delta = isSupplier ? (credit - debit) : (debit - credit);
          if (isBeforeRange(rawDate)) {
            openingBalance += delta;
            return;
          }
          if (!_inRange(rawDate, range)) return;
          ledgerEntries.add((
            date: date,
            acctNo: acctNo,
            docNo: docNo,
            type: type,
            debit: _round2(debit),
            credit: _round2(credit),
            note: note,
          ));
        }

        if (isSupplier) {
          final pos = await db.reportsDao.getExportPurchaseOrders();
          final pays = await db.reportsDao.getExportPaymentRows(isAP: true);
          final activePoIds = <int>{};
          for (final po in pos) {
            if (partyId != null && po['supplierId'] != partyId) continue;
            if ((po['isCancelled'] as int? ?? 0) == 1) continue;
            // Match A/P Open Bills, A/P All Bills, and GL 2000 A/P: only recognize received bills.
            if ((po['isReceived'] as int? ?? 1) != 1) continue;
            final pid = po['id'] as int?;
            if (pid != null) activePoIds.add(pid);
            final dtRaw = (po['receivedDate'] as String? ?? '').trim().isNotEmpty ? po['receivedDate'] : po['orderDate'];
            final eff = DatabaseHelper.effectivePOFinancials(po);
            final docNo = (po['billNumber'] as String? ?? '').trim().isNotEmpty ? po['billNumber'] : po['poNumber'];
            final dt = _parseIso(dtRaw) ?? DateTime(2000);
            final ro = _round2((po['roundOff'] as num?)?.toDouble() ?? 0.0);
            addEntry(
              date: dt,
              acctNo: (po['supplierNumber'] as String? ?? partyAcctNo).trim(),
              rawDate: dtRaw,
              docNo: (docNo?.toString() ?? '#${po['id']}'),
              type: 'Vendor Bill / PO',
              debit: 0.0,
              credit: _round2(eff.grandTotal + ro),
              note: (po['supplierName'] as String? ?? '').trim(),
            );
          }
          for (final p in pays) {
            if (partyId != null && !activePoIds.contains(p['docId'])) continue;
            final method = (p['method'] as String? ?? 'Payment').trim();
            final rawAmt = _round2((p['amount'] as num?)?.toDouble() ?? 0.0);
            final isNote = isNonCashNoteMethod(method);
            // Non-cash DN offsets are stored as negative amounts in vendor_payment_logs,
            // yet they reduce payable balance just like a payment.
            final amt = isNote ? rawAmt.abs() : rawAmt;
            final pNote = (p['notes'] as String? ?? '').trim();
            addEntry(
              date: _parseIso(p['paidAt']) ?? DateTime(2000),
              acctNo: (p['partyNumber'] as String? ?? partyAcctNo).trim(),
              rawDate: p['paidAt'],
              docNo: (p['batchId'] as String? ?? '').trim(),
              type: isNote ? 'Debit Note (Offset)' : method,
              debit: amt,
              credit: 0.0,
              note: pNote.isNotEmpty ? pNote : (p['partyName'] as String? ?? '').trim(),
            );
            final setDisc = _round2((p['discount'] as num?)?.toDouble() ?? 0.0);
            if (!isNote && setDisc > 0.005) {
              addEntry(
                date: _parseIso(p['paidAt']) ?? DateTime(2000),
                acctNo: (p['partyNumber'] as String? ?? partyAcctNo).trim(),
                rawDate: p['paidAt'],
                docNo: (p['batchId'] as String? ?? '').trim(),
                type: 'Settlement Discount',
                debit: setDisc,
                credit: 0.0,
                note: pNote.isNotEmpty ? pNote : (p['partyName'] as String? ?? '').trim(),
              );
            }
          }
        } else {
          final lines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: false);
          final allCustGroups = groupRentalsByInvoice(lines).where((g) {
            return partyId == null || g.customerId == partyId;
          }).toList();
          final orderIds = allCustGroups.map((g) => g.orderId).whereType<int>().toSet();
          final fallbackIds = allCustGroups.where((g) => g.orderId == null).map((g) => g.fallbackId).whereType<int>().toSet();
          final pays = await db.reportsDao.getExportPaymentRows(isAP: false);
          for (final g in allCustGroups) {
            final docNo = g.invoiceNumber.trim().isNotEmpty ? g.invoiceNumber.trim() : g.proformaNumber.trim();
            final dt = _parseIso(g.checkoutDate) ?? DateTime(2000);
            final gAcct = g.customerId != null ? (partyMetaMap[g.customerId!]?.accountNo ?? partyAcctNo) : partyAcctNo;
            addEntry(
              date: dt,
              acctNo: gAcct,
              rawDate: g.checkoutDate,
              docNo: docNo.isNotEmpty ? docNo : '#${g.orderId ?? g.fallbackId}',
              type: g.isSale ? 'Sale Invoice' : 'Rental Order',
              debit: _round2(g.grandTotal + g.roundOff),
              credit: 0.0,
              note: g.contractor,
            );
            if (g.badDebt > 0.009) {
              addEntry(
                date: dt,
                acctNo: gAcct,
                rawDate: g.checkoutDate,
                docNo: docNo.isNotEmpty ? docNo : '#${g.orderId ?? g.fallbackId}',
                type: 'Bad Debt Write-Off',
                debit: 0.0,
                credit: _round2(g.badDebt),
                note: g.contractor,
              );
            }
          }
          for (final p in pays) {
            final pOrderId = p['docId'];
            final pFallbackId = p['fallbackRentalId'];
            if (partyId != null && !orderIds.contains(pOrderId) && !fallbackIds.contains(pFallbackId)) continue;
            final method = (p['method'] as String? ?? 'Payment').trim();
            final rawAmt = _round2((p['amount'] as num?)?.toDouble() ?? 0.0);
            final isNote = isNonCashNoteMethod(method);
            // Non-cash CN offsets are stored as negative amounts in payment_logs,
            // yet they reduce receivable balance just like a payment.
            final amt = isNote ? rawAmt.abs() : rawAmt;
            final pNote = (p['notes'] as String? ?? '').trim();
            addEntry(
              date: _parseIso(p['paidAt']) ?? DateTime(2000),
              acctNo: (p['partyNumber'] as String? ?? partyAcctNo).trim(),
              rawDate: p['paidAt'],
              docNo: (p['batchId'] as String? ?? '').trim(),
              type: isNote ? 'Credit Note (Offset)' : method,
              debit: 0.0,
              credit: amt,
              note: pNote.isNotEmpty ? pNote : (p['partyName'] as String? ?? '').trim(),
            );
            final setDisc = _round2((p['discount'] as num?)?.toDouble() ?? 0.0);
            if (!isNote && setDisc > 0.005) {
              addEntry(
                date: _parseIso(p['paidAt']) ?? DateTime(2000),
                acctNo: (p['partyNumber'] as String? ?? partyAcctNo).trim(),
                rawDate: p['paidAt'],
                docNo: (p['batchId'] as String? ?? '').trim(),
                type: 'Settlement Discount',
                debit: 0.0,
                credit: setDisc,
                note: pNote.isNotEmpty ? pNote : (p['partyName'] as String? ?? '').trim(),
              );
            }
          }
        }

        ledgerEntries.sort((a, b) => a.date.compareTo(b.date));
        double running = _round2(openingBalance), totDr = 0.0, totCr = 0.0;
        final dataRows = <List<Object?>>[];
        if (range.start != null && openingBalance.abs() > 0.009) {
          dataRows.add([
            partyAcctNo,
            partyName ?? '',
            DatabaseHelper.formatDateFromDt(range.start!),
            '',
            'Opening Balance',
            '',
            '',
            running,
          ]);
        }
        for (final e in ledgerEntries) {
          totDr += e.debit;
          totCr += e.credit;
          running += isSupplier ? (e.credit - e.debit) : (e.debit - e.credit);
          dataRows.add([
            e.acctNo,
            e.note,
            DatabaseHelper.formatDateFromDt(e.date),
            e.docNo,
            e.type,
            _round2(e.debit),
            _round2(e.credit),
            _round2(running),
          ]);
        }
        metrics.addAll([
          (label: 'Transactions', value: '${ledgerEntries.length}', bold: false),
          if (range.start != null) (label: 'Opening Balance', value: formatMoney(_round2(openingBalance)), bold: false),
          (label: 'Total Debit', value: formatMoney(_round2(totDr)), bold: false),
          (label: 'Total Credit', value: formatMoney(_round2(totCr)), bold: false),
          (label: 'Closing Balance', value: formatMoney(_round2(running)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Running Ledger',
          headers: const ['Acct #', 'Party', 'Date', 'Doc / Voucher', 'Type', 'Debit', 'Credit', 'Balance'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, true, true, true],
          widths: const [9, 20, 12, 15, 18, 12, 12, 13],
          totals: ['Closing', '', '', '', '', _round2(totDr), _round2(totCr), _round2(running)],
        ));
        notes.add('Non-cash Credit/Debit Note offsets reduce the running balance and do not represent cash movement.');
        break;

      case ExportReportType.taxFiling:
        final tax = await DatabaseHelper.getTaxLiability(period, customStart: customStart, customEnd: customEnd);
        final partyMetaMap = await db.reportsDao.getPartyMetaMap();
        final bizCountry = (biz['countryCode'] as String? ?? 'IN').trim().toUpperCase();
        final bizTaxType = (biz['taxType'] as String? ?? 'none').trim().toLowerCase();
        final isIndiaGst = bizCountry == 'IN' && (bizTaxType.isEmpty || bizTaxType == 'none' || bizTaxType.contains('gst'));
        final bizState = TaxReportFormatter.resolveStateCode(
          explicitStateCode: (biz['stateCode'] as String? ?? ''),
          taxRegNo: (biz['taxRegNo'] as String? ?? ''),
          countryCode: bizCountry,
        );
        final rawLines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true);
        final patchedLines = rawLines.map((r) => {
          ...r,
          'taxType': (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] : (r['orderTaxType'] ?? 'none'),
          'taxRate': r['taxRate'] ?? (r['orderTaxRate'] ?? 0.0),
          'taxMode': (r['taxMode'] as String?)?.isNotEmpty == true ? r['taxMode'] : (r['orderTaxMode'] ?? 'exclusive'),
        }).toList();
        final groups = groupRentalsByInvoice(patchedLines).where((g) => _inRange(_groupAccrualDate(g), range));

        final hsnMap = <String, ({String direction, String code, double rate, double qty, double base, double tax})>{};
        void addHsn(String direction, String rawCode, double rate, double qty, double base, double taxAmt) {
          final code = rawCode.trim().isEmpty ? 'Unclassified' : rawCode.trim().toUpperCase();
          final key = '$direction|$code|${rate.toStringAsFixed(2)}';
          final prev = hsnMap[key];
          hsnMap[key] = (
            direction: direction,
            code: code,
            rate: rate,
            qty: (prev?.qty ?? 0.0) + qty,
            base: (prev?.base ?? 0.0) + base,
            tax: (prev?.tax ?? 0.0) + taxAmt,
          );
        }

        var b2bCount = 0, b2cCount = 0;
        var b2bBase = 0.0, b2cBase = 0.0;
        double uninvoicedAccrualBase = 0.0, uninvoicedAccrualTax = 0.0;
        double exactCgstOut = 0.0, exactSgstOut = 0.0, exactIgstOut = 0.0, exactUnclOut = 0.0;
        final b2clLimit = ((biz['b2clThreshold'] as num?)?.toDouble() ?? 100000.0).clamp(0.0, double.infinity);
        // B2B Invoice Schedule: 1 row per (invoiceNumber, taxRate)
        final b2bLinesMap = <String, ({String taxId, String customer, String pos, String invoiceNo, String date, double rate, double base, double cgst, double sgst, double igst, double tax})>{};
        // B2CL (India GSTR-1 Table 5: unregistered inter-state > ₹1,00,000)
        final b2clLinesMap = <String, ({String pos, String invoiceNo, String date, double rate, double base, double igst, double gross})>{};
        // B2CS Consolidated Summary: grouped by (pos, taxRate) on India IN, or taxRate elsewhere
        final b2cSlabsMap = <String, ({String pos, double rate, Set<String> invoiceKeys, double base, double cgst, double sgst, double igst, double tax})>{};

        for (final g in groups) {
          if (g.isSale && !g.isFullyReturned) continue;
          // Exclude A/R Reverse Charge (RCM) supplies from regular output tax schedules
          // to match DatabaseHelper.getTaxLiability (tax is remitted directly by the buyer).
          if ((g.items.first['orderIsReverseCharge'] as num? ?? 0).toInt() == 1) continue;
          final fin = g.calculateFinancialBreakdown();
          final invNo = g.invoiceNumber.trim();
          final pMeta = g.customerId != null ? partyMetaMap[g.customerId!] : null;
          final custTaxReg = (pMeta?.taxRegNo ?? '').trim();
          final recState = TaxReportFormatter.resolveStateCode(
            explicitStateCode: pMeta?.stateCode ?? '',
            taxRegNo: custTaxReg,
            countryCode: bizCountry,
          );
          final posLabel = TaxReportFormatter.formatPlaceOfSupply(recState, countryCode: bizCountry);
          final bool isInterState = isIndiaGst && bizState.isNotEmpty && recState.isNotEmpty && bizState != recState;
          final bool isIntraState = isIndiaGst && bizState.isNotEmpty && recState.isNotEmpty && bizState == recState;
          final isB2B = custTaxReg.isNotEmpty;
          final invGrand = (fin['grandTotal'] as num?)?.toDouble() ?? 0.0;
          final isB2CL = isIndiaGst && !isB2B && isInterState && invGrand > b2clLimit;
          if (invNo.isEmpty) {
            uninvoicedAccrualBase += (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
            uninvoicedAccrualTax += (fin['taxAmount'] as num?)?.toDouble() ?? 0.0;
            continue;
          }
          final base = (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
          if (isB2B) {
            b2bCount++;
            b2bBase += base;
          } else {
            b2cCount++;
            b2cBase += base;
          }
          final invDateStr = _fmtDate(_groupAccrualDate(g));
          final invKey = invNo;
          for (final r in g.items) {
            if ((r['isCancelled'] as int? ?? 0) == 1) continue;
            final rent = RentalUtils.calculateLineRent(r);
            final pen = (r['penaltyFee'] as num?)?.toDouble() ?? 0.0;
            final gross = rent + pen;
            final tType = g.lineTaxType(r);
            final tMode = g.lineTaxMode(r);
            final tRate = g.lineTaxRate(r);
            final taxSettings = DatabaseHelper.buildTaxSettings(tType, tMode, tRate, g.taxRegNo);
            final tb = DatabaseHelper.taxBreakdown(gross, taxSettings);
            final ded = RentalGroup.lineDeductionBreakdown(r, gross, taxSettings);
            final rawBase = tb['taxableBase'] ?? gross;
            final rawTaxAmt = tb['taxAmount'] ?? 0.0;
            final lineBase = (rawBase - ded.baseRev).clamp(0.0, double.infinity);
            final lineTax = (rawTaxAmt - ded.taxRev).clamp(0.0, double.infinity);
            double lineCgst = 0.0, lineSgst = 0.0, lineIgst = 0.0;
            if (isIndiaGst && lineTax > 0.0001) {
              if (isInterState) {
                lineIgst = _round2(lineTax);
                exactIgstOut += lineIgst;
              } else if (isIntraState) {
                lineCgst = _round2(lineTax / 2.0);
                lineSgst = _round2(lineTax - lineCgst);
                exactCgstOut += lineCgst;
                exactSgstOut += lineSgst;
              } else {
                exactUnclOut += _round2(lineTax);
              }
            }
            final damaged = (r['damagedQty'] as num?)?.toDouble() ?? 0.0;
            final qty = ((r['qty'] as num?)?.toDouble() ?? 0.0) - damaged;
            final effectiveQty = qty > 0 ? qty : 0.0;
            final effectiveRate = taxSettings['enabled'] == true ? tRate : 0.0;
            if (lineBase > 0.0001 || lineTax > 0.0001 || effectiveQty > 0) {
              addHsn('Output', (r['taxCode'] as String? ?? ''), effectiveRate, effectiveQty, lineBase, lineTax);
            }
            if (lineBase > 0.0001 || lineTax > 0.0001) {
              final rKey = effectiveRate.toStringAsFixed(2);
              if (isB2B) {
                final k = '$invNo|$rKey';
                final prev = b2bLinesMap[k];
                b2bLinesMap[k] = (
                  taxId: custTaxReg,
                  customer: g.contractor,
                  pos: posLabel,
                  invoiceNo: invNo,
                  date: invDateStr,
                  rate: effectiveRate,
                  base: (prev?.base ?? 0.0) + lineBase,
                  cgst: (prev?.cgst ?? 0.0) + lineCgst,
                  sgst: (prev?.sgst ?? 0.0) + lineSgst,
                  igst: (prev?.igst ?? 0.0) + lineIgst,
                  tax: (prev?.tax ?? 0.0) + lineTax,
                );
              } else if (isB2CL) {
                final k = '$invNo|$rKey';
                final prev = b2clLinesMap[k];
                b2clLinesMap[k] = (
                  pos: posLabel,
                  invoiceNo: invNo,
                  date: invDateStr,
                  rate: effectiveRate,
                  base: (prev?.base ?? 0.0) + lineBase,
                  igst: (prev?.igst ?? 0.0) + lineIgst,
                  gross: (prev?.gross ?? 0.0) + lineBase + lineTax,
                );
              } else {
                final b2cKey = isIndiaGst ? '${posLabel.isEmpty ? 'Unspecified' : posLabel}|$rKey' : rKey;
                final prev = b2cSlabsMap[b2cKey];
                final keys = prev?.invoiceKeys ?? <String>{};
                keys.add(invKey);
                b2cSlabsMap[b2cKey] = (
                  pos: posLabel,
                  rate: effectiveRate,
                  invoiceKeys: keys,
                  base: (prev?.base ?? 0.0) + lineBase,
                  cgst: (prev?.cgst ?? 0.0) + lineCgst,
                  sgst: (prev?.sgst ?? 0.0) + lineSgst,
                  igst: (prev?.igst ?? 0.0) + lineIgst,
                  tax: (prev?.tax ?? 0.0) + lineTax,
                );
              }
            }
          }
        }

        // Input lines from received non-cancelled POs matching DatabaseHelper.getTaxLiability
        // Also builds GSTR-2 / GSTR-2B Inward Supplies (ITC Register) schedule!
        final poRows = await db.reportsDao.getReceivedPoTaxRows();
        final poMetaMap = <int, Map<String, dynamic>>{};
        for (final po in poRows) {
          final dtStr = (po['receivedDate'] as String? ?? '').trim().isNotEmpty
              ? po['receivedDate']
              : po['orderDate'];
          if (!_inRange(dtStr, range)) continue;
          poMetaMap[po['id'] as int] = po;
        }
        final gstr2LinesMap = <String, ({String taxId, String supplier, String pos, String billNo, String date, String type, bool isRcm, double rate, double base, double cgst, double sgst, double igst, double tax})>{};
        double rcmInwardBase = 0.0, rcmInwardTax = 0.0;
        if (poMetaMap.isNotEmpty) {
          final poItems = await db.reportsDao.getPoItemsByPoIds(poMetaMap.keys.toList());
          for (final poi in poItems) {
            final poMeta = poMetaMap[poi['poId'] as int];
            final rate = (poi['taxRate'] as num?)?.toDouble() ?? 0.0;
            final tAmt = (poi['taxAmount'] as num?)?.toDouble() ?? 0.0;
            final isIncl = (poMeta?['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
            final rawLine = (poi['lineTotal'] as num?)?.toDouble() ?? 0.0;
            final lineBase = isIncl ? (rawLine - tAmt).clamp(0.0, double.infinity) : rawLine;
            final qty = (poi['receivedQty'] as num?)?.toDouble() ?? (poi['qty'] as num?)?.toDouble() ?? 0.0;
            final isRcm = ((poMeta?['isReverseCharge'] as num?)?.toInt() ?? 0) == 1;
            if (isRcm) {
              rcmInwardBase += lineBase;
              rcmInwardTax += tAmt;
            }
            if (lineBase > 0.0001 || tAmt > 0.0001 || qty > 0) {
              addHsn('Input', (poi['taxCode'] as String? ?? ''), rate, qty, lineBase, tAmt);
            }
            if (poMeta != null && (lineBase > 0.0001 || tAmt > 0.0001)) {
              final sid = poMeta['supplierId'] as int?;
              final sMeta = sid != null ? partyMetaMap[sid] : null;
              final supTaxId = (sMeta?.taxRegNo ?? '').trim();
              final supName = (poMeta['supplierName'] as String? ?? '').trim();
              final supState = TaxReportFormatter.resolveStateCode(
                explicitStateCode: sMeta?.stateCode ?? '',
                taxRegNo: supTaxId,
                countryCode: bizCountry,
              );
              final supPos = TaxReportFormatter.formatPlaceOfSupply(supState, countryCode: bizCountry);
              final bool isInter = isIndiaGst && bizState.isNotEmpty && supState.isNotEmpty && bizState != supState;
              double cAmt = 0.0, sAmt = 0.0, iAmt = 0.0;
              if (isIndiaGst && tAmt > 0.0001) {
                if (isInter) {
                  iAmt = _round2(tAmt);
                } else {
                  cAmt = _round2(tAmt / 2.0);
                  sAmt = _round2(tAmt - cAmt);
                }
              }
              final billNo = (poMeta['billNumber'] as String? ?? '').trim().isNotEmpty
                  ? (poMeta['billNumber'] as String).trim()
                  : (poMeta['poNumber'] as String? ?? '#${poMeta['id']}').trim();
              final bDate = _fmtDate((poMeta['receivedDate'] as String? ?? '').trim().isNotEmpty ? poMeta['receivedDate'] : poMeta['orderDate']);
              final pType = (poMeta['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental' ? 'Hire-In' : 'Purchase';
              final k = '$billNo|${rate.toStringAsFixed(2)}';
              final prev = gstr2LinesMap[k];
              gstr2LinesMap[k] = (
                taxId: supTaxId,
                supplier: supName,
                pos: supPos,
                billNo: billNo,
                date: bDate,
                type: pType,
                isRcm: isRcm,
                rate: rate,
                base: (prev?.base ?? 0.0) + lineBase,
                cgst: (prev?.cgst ?? 0.0) + cAmt,
                sgst: (prev?.sgst ?? 0.0) + sAmt,
                igst: (prev?.igst ?? 0.0) + iAmt,
                tax: (prev?.tax ?? 0.0) + tAmt,
              );
            }
          }
        }

        // Reverse issued Credit Notes (Output) & Debit Notes (Input) by issueDate
        final issuedNotes = await db.financeDao.getCreditDebitNotes(status: 'issued');
        final cndnScheduleRows = <List<Object?>>[];
        double cdnrBaseSum = 0.0, cdnrTaxSum = 0.0, cdnrTotSum = 0.0;
        double b2csNettedCnBase = 0.0, b2csNettedCnTax = 0.0;
        for (final n in issuedNotes) {
          if ((n['affectsTax'] as int? ?? 1) != 1) continue;
          if (!_inRange(n['issueDate'], range)) continue;
          final isAp = n['side'] == 'AP';
          final dir = isAp ? 'Input' : 'Output';
          final partyTaxReg = (partyMetaMap[n['partyId']]?.taxRegNo ?? '').trim();
          final recState = TaxReportFormatter.resolveStateCode(
            explicitStateCode: partyMetaMap[n['partyId']]?.stateCode ?? '',
            taxRegNo: partyTaxReg,
            countryCode: bizCountry,
          );
          final bool cnInter = bizState.isNotEmpty && recState.isNotEmpty && bizState != recState;
          final bool cnIntra = bizState.isNotEmpty && recState.isNotEmpty && bizState == recState;
          final nBase = _round2((n['subtotal'] as num?)?.toDouble() ?? 0.0);
          final nRate = _round2((n['taxRate'] as num?)?.toDouble() ?? 0.0);
          final nTax = _round2((n['taxAmount'] as num?)?.toDouble() ?? 0.0);
          final nTot = _round2((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
          // India GSTR-1 Table 9B: CDNUR is strictly unregistered inter-state B2CL (> threshold);
          // ordinary unregistered B2C credit notes net directly into B2CS (Table 7).
          final isCdnur = isIndiaGst && partyTaxReg.isEmpty && !isAp && cnInter && nTot > b2clLimit;
          final isSmallB2cCn = isIndiaGst && partyTaxReg.isEmpty && !isAp && !isCdnur;
          final noteClass = partyTaxReg.isNotEmpty
              ? 'B2B (CDNR)'
              : (isCdnur ? 'B2CL (CDNUR)' : (isSmallB2cCn ? 'B2CS (Netted)' : 'B2C (CDNUR)'));
          double cnCgst = 0.0, cnSgst = 0.0, cnIgst = 0.0;
          if (!isAp && isIndiaGst && nTax > 0.0001) {
            if (cnInter) {
              cnIgst = nTax;
              exactIgstOut -= nTax;
            } else if (cnIntra) {
              cnCgst = _round2(nTax / 2.0);
              cnSgst = _round2(nTax - cnCgst);
              exactCgstOut -= cnCgst;
              exactSgstOut -= cnSgst;
            } else {
              exactUnclOut -= nTax;
            }
          }
          if (isSmallB2cCn) {
            b2csNettedCnBase += nBase;
            b2csNettedCnTax += nTax;
            final posLabel = TaxReportFormatter.formatPlaceOfSupply(recState, countryCode: bizCountry);
            final b2cKey = '${posLabel.isEmpty ? 'Unspecified' : posLabel}|${nRate.toStringAsFixed(2)}';
            final prev = b2cSlabsMap[b2cKey];
            b2cSlabsMap[b2cKey] = (
              pos: posLabel,
              rate: nRate,
              invoiceKeys: prev?.invoiceKeys ?? <String>{},
              base: (prev?.base ?? 0.0) - nBase,
              cgst: (prev?.cgst ?? 0.0) - cnCgst,
              sgst: (prev?.sgst ?? 0.0) - cnSgst,
              igst: (prev?.igst ?? 0.0) - cnIgst,
              tax: (prev?.tax ?? 0.0) - nTax,
            );
          } else {
            cdnrBaseSum += nBase;
            cdnrTaxSum += nTax;
            cdnrTotSum += nTot;
            cndnScheduleRows.add([
              isAp ? 'A/P DN' : 'A/R CN',
              noteClass,
              partyTaxReg,
              (n['partyName'] as String? ?? '').trim(),
              (n['noteNumber'] as String? ?? '#${n['id']}').trim(),
              _fmtDate(n['issueDate']),
              nRate,
              nBase,
              nTax,
              nTot,
            ]);
          }

          final noteItems = await db.financeDao.getCreditDebitNoteItems(n['id'] as int);
          if (noteItems.isNotEmpty) {
            for (final it in noteItems) {
              final rate = (it['taxRate'] as num?)?.toDouble() ?? 0.0;
              final tAmt = (it['taxAmount'] as num?)?.toDouble() ?? 0.0;
              final lineGross = (it['lineTotal'] as num?)?.toDouble() ?? 0.0;
              final lineBase = (lineGross - tAmt).clamp(0.0, double.infinity);
              final qty = (it['qty'] as num?)?.toDouble() ?? 0.0;
              addHsn(dir, (it['taxCode'] as String? ?? ''), rate, -qty, -lineBase, -tAmt);
            }
          } else {
            final base = (n['subtotal'] as num?)?.toDouble() ?? 0.0;
            final rate = (n['taxRate'] as num?)?.toDouble() ?? 0.0;
            final tAmt = (n['taxAmount'] as num?)?.toDouble() ?? 0.0;
            addHsn(dir, '', rate, 0.0, -base, -tAmt);
          }
        }

        // Document Summary (GSTR-1 Table 13 style — includes cancelled/voided counts!)
        final docSummaryRaw = await db.reportsDao.getExportDocumentSummaryRows();
        List<Object?> buildDocCountRow(String label, List<String> allNos, int cancelledCount) {
          final cleanNos = allNos.where((s) => s.trim().isNotEmpty).toList()..sort();
          final rangeLabel = cleanNos.isEmpty
              ? ''
              : (cleanNos.length == 1 ? cleanNos.first : '${cleanNos.first} → ${cleanNos.last}');
          final total = allNos.length;
          final netActive = (total - cancelledCount).clamp(0, total);
          return [label, total, cancelledCount, netActive, rangeLabel];
        }
        final periodOrders = (docSummaryRaw['orders'] ?? const []).where((o) => _inRange(o['createdDate'], range)).toList();
        final invOrders = periodOrders.where((o) => (o['invoiceNumber'] as String? ?? '').trim().isNotEmpty).toList();
        final proOrders = periodOrders.where((o) => (o['invoiceNumber'] as String? ?? '').trim().isEmpty).toList();
        final periodPos = (docSummaryRaw['purchaseOrders'] ?? const []).where((p) => _inRange(p['orderDate'], range)).toList();
        final periodNotes = (docSummaryRaw['notes'] ?? const []).where((n) => _inRange(n['issueDate'], range)).toList();
        final periodCns = periodNotes.where((n) => (n['side'] as String? ?? 'AR') == 'AR').toList();
        final periodDns = periodNotes.where((n) => (n['side'] as String? ?? 'AR') == 'AP').toList();
        final docSummaryRows = <List<Object?>>[
          buildDocCountRow(
            'Customer Final Invoices (INV)',
            invOrders.map((o) => (o['invoiceNumber'] as String? ?? '').trim()).toList(),
            invOrders.where((o) => (o['isCancelled'] as int? ?? 0) == 1).length,
          ),
          buildDocCountRow(
            'Customer Orders / Proformas (ORD)',
            proOrders.map((o) => (o['proformaNumber'] as String? ?? '').trim()).toList(),
            proOrders.where((o) => (o['isCancelled'] as int? ?? 0) == 1).length,
          ),
          buildDocCountRow(
            'A/R Credit Notes (CN)',
            periodCns.map((n) => (n['noteNumber'] as String? ?? '').trim()).toList(),
            periodCns.where((n) {
              final st = (n['status'] as String? ?? '').toLowerCase();
              return st == 'voided' || st == 'rejected';
            }).length,
          ),
          buildDocCountRow(
            'A/P Debit Notes (DN)',
            periodDns.map((n) => (n['noteNumber'] as String? ?? '').trim()).toList(),
            periodDns.where((n) {
              final st = (n['status'] as String? ?? '').toLowerCase();
              return st == 'voided' || st == 'rejected';
            }).length,
          ),
          buildDocCountRow(
            'Supplier POs / Bills',
            periodPos.map((p) {
              final bn = (p['billNumber'] as String? ?? '').trim();
              return bn.isNotEmpty ? bn : (p['poNumber'] as String? ?? '').trim();
            }).toList(),
            periodPos.where((p) => (p['isCancelled'] as int? ?? 0) == 1).length,
          ),
        ];

        final b2bRowsSorted = b2bLinesMap.values.toList()
          ..sort((a, b) {
            final invCmp = a.invoiceNo.compareTo(b.invoiceNo);
            if (invCmp != 0) return invCmp;
            return b.rate.compareTo(a.rate);
          });
        double b2bBaseSum = 0.0, b2bCgstSum = 0.0, b2bSgstSum = 0.0, b2bIgstSum = 0.0, b2bTaxSum = 0.0, b2bGrossSum = 0.0;
        final b2bTableRows = <List<Object?>>[];
        for (final r in b2bRowsSorted) {
          final b = _round2(r.base);
          final c = _round2(r.cgst);
          final s = _round2(r.sgst);
          final ig = _round2(r.igst);
          final t = _round2(r.tax);
          final g = _round2(b + t);
          b2bBaseSum += b;
          b2bCgstSum += c;
          b2bSgstSum += s;
          b2bIgstSum += ig;
          b2bTaxSum += t;
          b2bGrossSum += g;
          if (isIndiaGst) {
            b2bTableRows.add([r.taxId, r.customer, r.pos, r.invoiceNo, r.date, _round2(r.rate), b, c, s, ig, g]);
          } else {
            b2bTableRows.add([r.taxId, r.customer, r.invoiceNo, r.date, _round2(r.rate), b, t, g]);
          }
        }

        final b2clRowsSorted = b2clLinesMap.values.toList()
          ..sort((a, b) => a.invoiceNo.compareTo(b.invoiceNo));
        double b2clBaseSum = 0.0, b2clIgstSum = 0.0, b2clGrossSum = 0.0;
        final b2clTableRows = <List<Object?>>[];
        for (final r in b2clRowsSorted) {
          final b = _round2(r.base);
          final ig = _round2(r.igst);
          final g = _round2(r.gross);
          b2clBaseSum += b;
          b2clIgstSum += ig;
          b2clGrossSum += g;
          b2clTableRows.add([r.pos, r.invoiceNo, r.date, _round2(r.rate), b, ig, g]);
        }

        final b2cRowsSorted = b2cSlabsMap.values.toList()
          ..sort((a, b) {
            final pCmp = a.pos.compareTo(b.pos);
            if (pCmp != 0) return pCmp;
            return b.rate.compareTo(a.rate);
          });
        double b2cBaseSum = 0.0, b2cCgstSum = 0.0, b2cSgstSum = 0.0, b2cIgstSum = 0.0, b2cTaxSum = 0.0, b2cGrossSum = 0.0;
        int b2cInvCountSum = 0;
        final b2cTableRows = <List<Object?>>[];
        for (final r in b2cRowsSorted) {
          final b = _round2(r.base);
          final c = _round2(r.cgst);
          final s = _round2(r.sgst);
          final ig = _round2(r.igst);
          final t = _round2(r.tax);
          final g = _round2(b + t);
          b2cBaseSum += b;
          b2cCgstSum += c;
          b2cSgstSum += s;
          b2cIgstSum += ig;
          b2cTaxSum += t;
          b2cGrossSum += g;
          b2cInvCountSum += r.invoiceKeys.length;
          if (isIndiaGst) {
            b2cTableRows.add([r.pos.isEmpty ? 'Unspecified' : r.pos, _round2(r.rate), r.invoiceKeys.length, b, c, s, ig, g]);
          } else {
            b2cTableRows.add([r.rate <= 0 ? 'Exempt / Zero-Rated' : 'Taxable Retail (B2C)', _round2(r.rate), r.invoiceKeys.length, b, t, g]);
          }
        }

        final hsnRows = hsnMap.values
            .where((h) => h.base.abs() >= 0.005 || h.tax.abs() >= 0.005 || h.qty.abs() >= 0.005)
            .toList()
          ..sort((a, b) {
            final dirCmp = b.direction.compareTo(a.direction); // Output before Input
            if (dirCmp != 0) return dirCmp;
            final aUnc = a.code == 'Unclassified' ? 1 : 0;
            final bUnc = b.code == 'Unclassified' ? 1 : 0;
            if (aUnc != bUnc) return aUnc.compareTo(bUnc);
            final codeCmp = a.code.compareTo(b.code);
            if (codeCmp != 0) return codeCmp;
            return b.rate.compareTo(a.rate);
          });

        final formatted = TaxReportFormatter.format(
          businessInfo: biz,
          taxLiability: tax,
          b2bInvoiceCount: b2bCount,
          b2cInvoiceCount: b2cCount,
          b2bSalesBase: b2bBase,
          b2cSalesBase: b2cBase,
          exactCgstOut: isIndiaGst && bizState.isNotEmpty ? exactCgstOut : null,
          exactSgstOut: isIndiaGst && bizState.isNotEmpty ? exactSgstOut : null,
          exactIgstOut: isIndiaGst && bizState.isNotEmpty ? exactIgstOut : null,
          exactUnclassifiedOut: isIndiaGst && bizState.isNotEmpty ? exactUnclOut : null,
        );
        title = formatted.reportTitle;
        metrics.addAll([
          (label: 'Regime', value: '${formatted.taxTypeLabel} (${formatted.countryCode})', bold: false),
          if (formatted.taxRegNo.isNotEmpty) (label: formatted.taxRegLabel, value: formatted.taxRegNo, bold: false),
          (label: 'Net Output ${formatted.taxTypeLabel}', value: formatMoney(formatted.netOutputTax), bold: false),
          (label: 'Net Input ${formatted.taxTypeLabel}', value: formatMoney(formatted.netInputTax), bold: false),
          (label: formatted.netPayable >= 0 ? 'Net Payable' : 'Net Refundable', value: formatMoney(formatted.netPayable), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Tax Filing Summary',
          headers: const ['Line Item', 'Taxable Base', 'Tax Amount', 'Notes'],
          rows: formatted.summaryRows.map((r) {
            final isCountOrZeroTaxRow = r.label.contains('B2B Invoices') ||
                r.label.contains('B2C Invoices') ||
                r.label.contains('Zero / Exempt') ||
                r.label.contains('Exempt / Non-Taxable') ||
                r.label.contains('Exempt / Resale') ||
                r.label.startsWith('Box 6:') ||
                r.label.startsWith('Box 7:') ||
                r.label.startsWith('Box 8:') ||
                r.label.startsWith('Box 9:') ||
                r.label.startsWith('G1:') ||
                r.label.startsWith('G3:') ||
                r.label.startsWith('G10/G11:') ||
                r.label.startsWith('Line 101:');
            final isTaxOnlyRow = r.taxableBase == 0.0 &&
                (r.label.contains('Standard Rate') ||
                    r.label.contains('Reduced Rate') ||
                    r.label.contains('Intra-State CGST') ||
                    r.label.contains('Intra-State SGST') ||
                    r.label.contains('Inter-State IGST') ||
                    r.label.contains('Unclassified State GST') ||
                    r.label.startsWith('Box 2:') ||
                    r.label.startsWith('Box 3:') ||
                    r.label.startsWith('Box 5:') ||
                    r.label.startsWith('Line 105:') ||
                    r.label.startsWith('Line 108:') ||
                    r.label.startsWith('Line 109:') ||
                    (r.label.startsWith('Net ') &&
                        (r.label.contains('Payable') ||
                            r.label.contains('Refund') ||
                            r.label.contains('Carry') ||
                            r.label.contains('Credit'))));
            return <Object?>[
              r.label,
              isTaxOnlyRow ? '' : r.taxableBase,
              isCountOrZeroTaxRow ? '' : r.taxAmount,
              r.note,
            ];
          }).toList(),
          numericCols: const [false, true, true, false],
          widths: const [40, 16, 16, 30],
        ));
        tables.add(isIndiaGst
            ? _ReportTableData(
                heading: 'B2B Invoices (Table 4 — Split by Tax Rate)',
                headers: const ['Tax ID', 'Customer', 'Place of Supply', 'Invoice #', 'Date', 'Rate %', 'Taxable', 'CGST', 'SGST', 'IGST', 'Gross'],
                rows: b2bTableRows,
                numericCols: const [false, false, false, false, false, false, true, true, true, true, true],
                percentCols: const [false, false, false, false, false, true, false, false, false, false, false],
                widths: const [15, 17, 15, 11, 10, 7, 10, 9, 9, 9, 10],
                totals: ['Total (${b2bTableRows.length} lines)', '', '', '', '', '', _round2(b2bBaseSum), _round2(b2bCgstSum), _round2(b2bSgstSum), _round2(b2bIgstSum), _round2(b2bGrossSum)],
              )
            : _ReportTableData(
                heading: 'B2B Invoices (Split by Tax Rate)',
                headers: const ['Tax ID', 'Customer', 'Invoice #', 'Date', 'Rate %', 'Taxable Value', 'Tax Amount', 'Gross Value'],
                rows: b2bTableRows,
                numericCols: const [false, false, false, false, false, true, true, true],
                percentCols: const [false, false, false, false, true, false, false, false],
                widths: const [16, 20, 13, 11, 9, 13, 12, 13],
                totals: ['Total (${b2bTableRows.length} lines)', '', '', '', '', _round2(b2bBaseSum), _round2(b2bTaxSum), _round2(b2bGrossSum)],
              ));
        if (b2clTableRows.isNotEmpty) {
          final b2clDisplayThreshold = ((biz['b2clThreshold'] as num?)?.toDouble() ?? 100000.0).clamp(0.0, double.infinity);
          tables.add(_ReportTableData(
            heading: 'B2C Large (Table 5 — Inter-State > ${formatMoney(b2clDisplayThreshold)})',
            headers: const ['Place of Supply', 'Invoice #', 'Date', 'Rate %', 'Taxable', 'IGST', 'Gross'],
            rows: b2clTableRows,
            numericCols: const [false, false, false, false, true, true, true],
            percentCols: const [false, false, false, true, false, false, false],
            widths: const [22, 14, 12, 9, 14, 13, 14],
            totals: ['Total (${b2clTableRows.length})', '', '', '', _round2(b2clBaseSum), _round2(b2clIgstSum), _round2(b2clGrossSum)],
          ));
        }
        tables.add(isIndiaGst
            ? _ReportTableData(
                heading: 'B2CS Consolidated Summary (Table 7 — by Place of Supply & Rate)',
                headers: const ['Place of Supply', 'Rate %', 'Invoices', 'Taxable', 'CGST', 'SGST', 'IGST', 'Gross'],
                rows: b2cTableRows,
                numericCols: const [false, false, false, true, true, true, true, true],
                integerCols: const [false, false, true, false, false, false, false, false],
                percentCols: const [false, true, false, false, false, false, false, false],
                widths: const [20, 8, 9, 12, 11, 11, 11, 12],
                totals: ['Total', '', b2cInvCountSum, _round2(b2cBaseSum), _round2(b2cCgstSum), _round2(b2cSgstSum), _round2(b2cIgstSum), _round2(b2cGrossSum)],
              )
            : _ReportTableData(
                heading: 'B2C Consolidated Summary (by Rate)',
                headers: const ['Supply Type', 'Rate %', 'Invoices', 'Taxable Value', 'Tax Amount', 'Gross Value'],
                rows: b2cTableRows,
                numericCols: const [false, false, false, true, true, true],
                integerCols: const [false, false, true, false, false, false],
                percentCols: const [false, true, false, false, false, false],
                widths: const [24, 10, 10, 16, 15, 16],
                totals: ['Total', '', b2cInvCountSum, _round2(b2cBaseSum), _round2(b2cTaxSum), _round2(b2cGrossSum)],
              ));
        if (cndnScheduleRows.isNotEmpty) {
          tables.add(_ReportTableData(
            heading: 'Credit & Debit Notes (CDNR / CDNUR)',
            headers: const ['Side', 'Class', 'Tax ID', 'Party', 'Note #', 'Date', 'Rate %', 'Taxable Adj.', 'Tax Adj.', 'Total'],
            rows: cndnScheduleRows,
            numericCols: const [false, false, false, false, false, false, false, true, true, true],
            percentCols: const [false, false, false, false, false, false, true, false, false, false],
            widths: const [9, 12, 15, 18, 12, 10, 8, 12, 11, 12],
            totals: ['Total (${cndnScheduleRows.length})', '', '', '', '', '', '', _round2(cdnrBaseSum), _round2(cdnrTaxSum), _round2(cdnrTotSum)],
          ));
        }

        // GSTR-2 / GSTR-2B Inward Supplies (Purchases & Hire-In Bills ITC Register)
        final gstr2RowsSorted = gstr2LinesMap.values.toList()
          ..sort((a, b) => a.billNo.compareTo(b.billNo));
        double g2BaseSum = 0.0, g2CgstSum = 0.0, g2SgstSum = 0.0, g2IgstSum = 0.0, g2TaxSum = 0.0, g2GrossSum = 0.0;
        final gstr2TableRows = <List<Object?>>[];
        for (final r in gstr2RowsSorted) {
          final b = _round2(r.base);
          final c = _round2(r.cgst);
          final s = _round2(r.sgst);
          final ig = _round2(r.igst);
          final t = _round2(r.tax);
          final g = _round2(b + t);
          g2BaseSum += b;
          g2CgstSum += c;
          g2SgstSum += s;
          g2IgstSum += ig;
          g2TaxSum += t;
          g2GrossSum += g;
          if (isIndiaGst) {
            gstr2TableRows.add([r.taxId, r.supplier, r.pos, r.billNo, r.date, r.type, r.isRcm ? 'YES' : 'NO', _round2(r.rate), b, c, s, ig, g]);
          } else {
            gstr2TableRows.add([r.taxId, r.supplier, r.billNo, r.date, r.type, r.isRcm ? 'YES' : 'NO', _round2(r.rate), b, t, g]);
          }
        }
        tables.add(isIndiaGst
            ? _ReportTableData(
                heading: 'GSTR-2 / GSTR-2B Inward Supplies (ITC Register)',
                headers: const ['Supplier GSTIN', 'Supplier', 'Place of Supply', 'Bill / PO #', 'Date', 'Type', 'RCM', 'Rate %', 'Taxable', 'CGST', 'SGST', 'IGST', 'Gross'],
                rows: gstr2TableRows,
                numericCols: const [false, false, false, false, false, false, false, false, true, true, true, true, true],
                percentCols: const [false, false, false, false, false, false, false, true, false, false, false, false, false],
                widths: const [15, 16, 14, 11, 10, 9, 6, 7, 10, 9, 9, 9, 10],
                totals: ['Total (${gstr2TableRows.length} lines)', '', '', '', '', '', '', '', _round2(g2BaseSum), _round2(g2CgstSum), _round2(g2SgstSum), _round2(g2IgstSum), _round2(g2GrossSum)],
              )
            : _ReportTableData(
                heading: 'Inward Supplies / Input Tax Register',
                headers: const ['Supplier Tax ID', 'Supplier', 'Bill / PO #', 'Date', 'Type', 'RCM', 'Rate %', 'Taxable Value', 'Input Tax', 'Gross Value'],
                rows: gstr2TableRows,
                numericCols: const [false, false, false, false, false, false, false, true, true, true],
                percentCols: const [false, false, false, false, false, false, true, false, false, false],
                widths: const [15, 18, 12, 11, 9, 6, 8, 13, 12, 13],
                totals: ['Total (${gstr2TableRows.length} lines)', '', '', '', '', '', '', _round2(g2BaseSum), _round2(g2TaxSum), _round2(g2GrossSum)],
              ));

        // GSTR-9 Annual Return Consolidated Summary (India GST)
        if (isIndiaGst) {
          final hsnOutBase = hsnRows.where((h) => h.direction == 'Output').fold<double>(0.0, (s, h) => s + h.base);
          final hsnOutTax = hsnRows.where((h) => h.direction == 'Output').fold<double>(0.0, (s, h) => s + h.tax);
          final hsnInBase = hsnRows.where((h) => h.direction == 'Input').fold<double>(0.0, (s, h) => s + h.base);
          final hsnInTax = hsnRows.where((h) => h.direction == 'Input').fold<double>(0.0, (s, h) => s + h.tax);
          tables.add(_ReportTableData(
            heading: 'GSTR-9 Annual Summary (Consolidated — $periodLabel)',
            headers: const ['Table Ref', 'Description', 'Taxable Value', 'Tax Amount', 'Notes'],
            rows: [
              ['Table 4A/4B', 'Outward Taxable Supplies (Gross, B2B + B2CL + B2CS)', _round2(b2bBaseSum + b2clBaseSum + b2cBaseSum + b2csNettedCnBase), _round2(b2bTaxSum + b2clIgstSum + b2cTaxSum + b2csNettedCnTax), 'Invoiced supplies (pre-CN)'],
              ['Table 4G', 'Inward Supplies liable to Reverse Charge (RCM)', _round2(rcmInwardBase), _round2(rcmInwardTax), 'Buyer self-assessed tax'],
              ['Table 4I', 'Less: Outward Credit Notes (CDNR / CDNUR)', -formatted.outputCnBase, -formatted.outputCnTax, 'By issueDate in period'],
              ['Table 4N', 'Net Outward Tax Liability (Accrual Basis)', formatted.netOutputBase, formatted.netOutputTax, 'Reconciled with GSTR-3B'],
              ['Table 6A/6B', 'Gross ITC Availed (Purchases & Hire-In)', formatted.grossInputBase, formatted.grossInputTax, 'Match against GSTR-2B'],
              ['Table 6/7', 'Less: Input Debit Notes (A/P DNs)', -formatted.inputDnBase, -formatted.inputDnTax, 'By issueDate in period'],
              ['Table 6O', 'Total Net Eligible ITC', formatted.netInputBase, formatted.netInputTax, 'Net of DNs'],
              ['Table 9', 'Net Tax Payable / (ITC Carry-Forward)', 0.0, formatted.netPayable, formatted.netPayable >= 0 ? 'Payable' : 'Carry-Forward'],
              ['Table 17', 'HSN Summary — Outward Supplies', _round2(hsnOutBase), _round2(hsnOutTax), 'Invoiced net of CNs'],
              ['Table 18', 'HSN Summary — Inward Supplies', _round2(hsnInBase), _round2(hsnInTax), 'Received net of DNs'],
            ],
            numericCols: const [false, false, true, true, false],
            widths: const [12, 34, 15, 14, 24],
          ));
        }

        tables.add(_ReportTableData(
          heading: 'Tax Slab Breakdown',
          headers: const ['Direction', 'Bucket', 'Type', 'Rate %', 'Taxable Base', 'Tax Amount'],
          rows: formatted.slabRows
              .map((s) => [s.direction, s.bucket, s.taxType, _round2(s.rate), s.taxableBase, s.taxAmount])
              .toList(),
          numericCols: const [false, false, false, false, true, true],
          percentCols: const [false, false, false, true, false, false],
          widths: const [12, 20, 12, 10, 16, 16],
        ));
        tables.add(_ReportTableData(
          heading: 'Tax Code / HSN Summary',
          headers: const ['Direction', 'Tax Code / HSN-SAC', 'Rate %', 'Qty', 'Taxable Base', 'Tax Amount'],
          rows: hsnRows
              .map((h) => [h.direction, h.code, _round2(h.rate), _round2(h.qty), _round2(h.base), _round2(h.tax)])
              .toList(),
          numericCols: const [false, false, false, false, true, true],
          plainNumCols: const [false, false, false, true, false, false],
          percentCols: const [false, false, true, false, false, false],
          widths: const [12, 24, 10, 10, 16, 16],
        ));
        tables.add(_ReportTableData(
          heading: 'Document Summary (incl. Cancelled)',
          headers: const ['Document Type', 'Total', 'Cancelled / Voided', 'Net Active', 'Serial Range'],
          rows: docSummaryRows,
          numericCols: const [false, false, false, false, false],
          integerCols: const [false, true, true, true, false],
          widths: const [28, 10, 14, 12, 32],
        ));
        notes.addAll(formatted.complianceNotes);
        notes.add('B2B Invoices are split into one line per Tax Rate % (e.g., an invoice with 18% and 12% items appears as 2 lines).');
        notes.add('Tax Code / HSN Summary is net of issued Credit Notes (Output) and Debit Notes (Input) within the selected period.');
        if (uninvoicedAccrualBase.abs() > 0.01 || uninvoicedAccrualTax.abs() > 0.01) {
          notes.add(
            'Un-invoiced active accruals excluded from GSTR-1/HSN schedules: '
            'Base ${formatMoney(_round2(uninvoicedAccrualBase))}, Tax ${formatMoney(_round2(uninvoicedAccrualTax))}.',
          );
        }
        landscape = true;
        break;

      case ExportReportType.cnRegister:
      case ExportReportType.dnRegister:
        final isDn = reportType == ExportReportType.dnRegister;
        final rawNotes = await db.reportsDao.getExportCreditDebitNotes();
        final filtered = rawNotes.where((n) {
          if (!_inRange(n['issueDate'], range)) return false;
          final side = (n['side'] as String? ?? 'AR').toUpperCase();
          return isDn ? side == 'AP' : side == 'AR';
        }).toList();
        double sumSub = 0, sumTax = 0, sumTotal = 0, sumRefund = 0;
        final dataRows = <List<Object?>>[];
        for (final n in filtered) {
          final sub = _round2((n['subtotal'] as num?)?.toDouble() ?? 0.0);
          final tax = _round2((n['taxAmount'] as num?)?.toDouble() ?? 0.0);
          final tot = _round2((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
          final ref = _round2((n['refundedAmount'] as num?)?.toDouble() ?? 0.0);
          if ((n['status'] as String? ?? '').toLowerCase() == 'issued') {
            sumSub += sub;
            sumTax += tax;
            sumTotal += tot;
            sumRefund += ref;
          }
          dataRows.add([
            (n['noteNumber'] as String? ?? '#${n['id']}').trim(),
            (n['side'] as String? ?? 'AR') == 'AP' ? 'A/P (DN)' : 'A/R (CN)',
            _fmtDate(n['issueDate']),
            (n['partyName'] as String? ?? '').trim(),
            (n['status'] as String? ?? '').trim(),
            (n['reasonCode'] as String? ?? '').trim(),
            sub,
            tax,
            tot,
            ref,
          ]);
        }
        metrics.addAll([
          (label: 'Total Notes', value: '${filtered.length}', bold: false),
          (label: 'Issued Value', value: formatMoney(_round2(sumTotal)), bold: true),
          (label: 'Issued Tax Adj.', value: formatMoney(_round2(sumTax)), bold: false),
          (label: 'Refunded Cash', value: formatMoney(_round2(sumRefund)), bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: isDn ? 'Debit Notes Register (A/P)' : 'Credit Notes Register (A/R)',
          headers: const ['Note #', 'Side', 'Issue Date', 'Party', 'Status', 'Reason', 'Subtotal', 'Tax', 'Total', 'Refunded'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, true, true, true, true],
          widths: const [14, 10, 12, 22, 10, 15, 12, 11, 12, 12],
          totals: ['Total (issued only)', '', '', '', '', '', _round2(sumSub), _round2(sumTax), _round2(sumTotal), _round2(sumRefund)],
        ));
        landscape = true;
        break;

      case ExportReportType.profitAndLoss:
        final pl = await DatabaseHelper.getProfitAndLoss(period, customStart: customStart, customEnd: customEnd);
        double d(String k) => _round2((pl[k] as num?)?.toDouble() ?? 0.0);
        final net = d('net');
        metrics.addAll([
          (label: 'Period', value: periodLabel, bold: false),
          (label: 'Rental Revenue', value: formatMoney(d('rentalRevenue')), bold: false),
          (label: 'Sales Revenue', value: formatMoney(d('salesRevenue')), bold: false),
          (label: 'Net Profit', value: formatMoney(net), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Statement of Profit & Loss',
          headers: const ['Category', 'Account Line', 'Amount'],
          rows: [
            ['Income', 'Rental Revenue', d('rentalRevenue')],
            ['Income', 'Direct Sales Revenue', d('salesRevenue')],
            ['Income', 'Late / Damage Penalties', d('penalties')],
            ['Income', 'Other Non-Operating Revenue', d('otherRevenue')],
            ['Income', 'Supplier Debit Notes (AP)', d('debitNotes')],
            ['Adjustment', 'Round-Off', d('roundOff')],
            ['Expense', 'Cost of Goods Sold (COGS)', -d('cogs')],
            ['Expense', 'Operating Expenses', -d('expenses')],
            ['Expense', 'Hire-In / Vendor Rentals', -d('vendorRentals')],
            ['Expense', 'Discounts Allowed', -d('discounts')],
            ['Expense', 'Customer Credit Notes (AR)', -d('creditNotes')],
            ['Expense', 'Bad Debt Write-Offs', -d('badDebt')],
          ],
          numericCols: const [false, false, true],
          widths: const [16, 36, 18],
          totals: ['Net Profit / (Loss)', '', net],
        ));
        break;

      case ExportReportType.agingSummary:
        final arAging = await DatabaseHelper.getARAging();
        final apAging = await DatabaseHelper.getAPAging();
        double sumBucket(List<Map<String, dynamic>> list, String key) =>
            _round2(list.fold<double>(0.0, (s, r) => s + ((r[key] as num?)?.toDouble() ?? 0.0)));
        List<List<Object?>> mapAging(List<Map<String, dynamic>> list) => list
            .map((r) => [
                  (r['name'] as String? ?? '').trim(),
                  _round2((r['current'] as num?)?.toDouble() ?? 0.0),
                  _round2((r['1_30'] as num?)?.toDouble() ?? 0.0),
                  _round2((r['31_60'] as num?)?.toDouble() ?? 0.0),
                  _round2((r['61_90'] as num?)?.toDouble() ?? 0.0),
                  _round2((r['90_plus'] as num?)?.toDouble() ?? 0.0),
                  _round2((r['total'] as num?)?.toDouble() ?? 0.0),
                ])
            .toList();
        final arTotal = sumBucket(arAging, 'total');
        final apTotal = sumBucket(apAging, 'total');
        metrics.addAll([
          (label: 'Total A/R Receivable', value: formatMoney(arTotal), bold: true),
          (label: 'Total A/P Payable', value: formatMoney(apTotal), bold: true),
          (label: 'Net Working Position', value: formatMoney(_round2(arTotal - apTotal)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'A/R Aging (Customers)',
          headers: const ['Customer', 'Current', '1–30 Days', '31–60 Days', '61–90 Days', '90+ Days', 'Total Due'],
          rows: mapAging(arAging),
          numericCols: const [false, true, true, true, true, true, true],
          widths: const [26, 12, 12, 12, 12, 12, 14],
          totals: [
            'Total A/R',
            sumBucket(arAging, 'current'),
            sumBucket(arAging, '1_30'),
            sumBucket(arAging, '31_60'),
            sumBucket(arAging, '61_90'),
            sumBucket(arAging, '90_plus'),
            arTotal,
          ],
        ));
        tables.add(_ReportTableData(
          heading: 'A/P Aging (Suppliers)',
          headers: const ['Supplier', 'Current', '1–30 Days', '31–60 Days', '61–90 Days', '90+ Days', 'Total Payable'],
          rows: mapAging(apAging),
          numericCols: const [false, true, true, true, true, true, true],
          widths: const [26, 12, 12, 12, 12, 12, 14],
          totals: [
            'Total A/P',
            sumBucket(apAging, 'current'),
            sumBucket(apAging, '1_30'),
            sumBucket(apAging, '31_60'),
            sumBucket(apAging, '61_90'),
            sumBucket(apAging, '90_plus'),
            apTotal,
          ],
        ));
        landscape = true;
        break;

      case ExportReportType.expenseRevenue:
        final rawRows = await db.reportsDao.getExportExpenses();
        final rows = rawRows.where((r) => _inRange(r['date'], range)).toList();
        double totalExp = 0, totalRev = 0, totalTrf = 0;
        final dataRows = <List<Object?>>[];
        for (final r in rows) {
          final t = (r['type'] as String? ?? 'Expense').trim();
          final amt = _round2((r['amount'] as num?)?.toDouble() ?? 0.0);
          final bool isReimb = t == 'Expense' && (r['isReimbursement'] as int? ?? 0) == 1;
          if (t == 'Revenue') {
            totalRev += amt;
          } else if (t == 'Transfer') {
            totalTrf += amt;
          } else {
            totalExp += isReimb ? -amt : amt;
          }
          dataRows.add([
            _fmtDate(r['date']),
            (r['voucherNo'] as String? ?? '').trim(),
            isReimb ? 'Expense (Reimb.)' : t,
            (r['category'] as String? ?? '').trim(),
            (r['subcategory'] as String? ?? '').trim(),
            (r['vendor'] as String? ?? '').trim(),
            (r['paymentMethod'] as String? ?? '').trim(),
            isReimb ? -amt : amt,
            (r['notes'] as String? ?? '').trim(),
          ]);
        }
        metrics.addAll([
          (label: 'Entries', value: '${rows.length}', bold: false),
          (label: 'Total Expenses', value: formatMoney(_round2(totalExp)), bold: true),
          (label: 'Other Revenue', value: formatMoney(_round2(totalRev)), bold: true),
          (label: 'Transfers', value: formatMoney(_round2(totalTrf)), bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: 'Expense, Revenue & Transfer Ledger',
          headers: const ['Date', 'Voucher', 'Type', 'Category', 'Subcategory', 'Party', 'Method', 'Amount', 'Notes'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, false, true, false],
          widths: const [11, 13, 10, 17, 14, 17, 11, 12, 22],
        ));
        landscape = true;
        break;

      case ExportReportType.inventoryValuation:
        final slmRows = await DatabaseHelper.getInventoryValuationReport(method: 'SLM');
        final wdvRows = await DatabaseHelper.getInventoryValuationReport(method: 'WDV');

        ({_ReportTableData table, double totalCost, double totalBook, double totalRev}) buildValuationTable(
          String heading,
          List<Map<String, dynamic>> rows,
        ) {
          double totalCost = 0, totalDep = 0, totalBook = 0, totalRev = 0;
          int totalUnits = 0;
          final dataRows = <List<Object?>>[];
          for (final r in rows) {
            final units = (r['units'] as num?)?.toInt() ?? 0;
            final unitCost = _round2((r['unitCost'] as num?)?.toDouble() ?? 0.0);
            final cost = _round2((r['initialCost'] as num?)?.toDouble() ?? 0.0);
            final dep = _round2((r['accumulatedDepreciation'] as num?)?.toDouble() ?? 0.0);
            final book = _round2((r['bookValue'] as num?)?.toDouble() ?? 0.0);
            final rev = _round2((r['generatedRevenue'] as num?)?.toDouble() ?? 0.0);
            final roi = _round2((r['roiPercentage'] as num?)?.toDouble() ?? 0.0);
            totalUnits += units;
            totalCost += cost;
            totalDep += dep;
            totalBook += book;
            totalRev += rev;
            dataRows.add([
              (r['name'] as String? ?? '').trim(),
              units,
              unitCost,
              cost,
              dep,
              book,
              rev,
              roi,
            ]);
          }
          final totalRoi = totalCost > 0 ? _round2((totalRev / totalCost) * 100.0) : 0.0;
          return (
            table: _ReportTableData(
              heading: heading,
              headers: const ['Item', 'Units', 'Unit Cost', 'Original Cost', 'Depreciation', 'Book Value', 'Revenue', 'ROI %'],
              rows: dataRows,
              numericCols: const [false, false, true, true, true, true, true, false],
              integerCols: const [false, true, false, false, false, false, false, false],
              percentCols: const [false, false, false, false, false, false, false, true],
              widths: const [26, 8, 13, 14, 14, 14, 14, 10],
              totals: ['Total', totalUnits, '', _round2(totalCost), _round2(totalDep), _round2(totalBook), _round2(totalRev), totalRoi],
            ),
            totalCost: _round2(totalCost),
            totalBook: _round2(totalBook),
            totalRev: _round2(totalRev),
          );
        }

        final slm = buildValuationTable('SLM Valuation (Book)', slmRows);
        final wdv = buildValuationTable('WDV Valuation (Tax)', wdvRows);
        title = 'Inventory Valuation (SLM & WDV)';
        metrics.addAll([
          (label: 'Items', value: '${slmRows.length}', bold: false),
          (label: 'Original Cost', value: formatMoney(slm.totalCost), bold: false),
          (label: 'SLM Book Value', value: formatMoney(slm.totalBook), bold: true),
          (label: 'WDV Book Value', value: formatMoney(wdv.totalBook), bold: true),
          (label: 'SLM − WDV Diff', value: formatMoney(_round2(slm.totalBook - wdv.totalBook)), bold: false),
        ]);
        tables.add(slm.table);
        tables.add(wdv.table);
        notes.add('Straight-Line (SLM) reflects book depreciation for financial statements; Written-Down Value (WDV) reflects accelerated depreciation for tax schedules.');
        landscape = true;
        break;

      case ExportReportType.partiesCustomers:
      case ExportReportType.partiesSuppliers:
        final isSupplier = reportType == ExportReportType.partiesSuppliers;
        final partyTypeLabel = isSupplier ? 'Supplier' : 'Customer';
        final partyRows = await db.partiesDao.getCustomers(partyType: partyTypeLabel);
        final balMap = <int, double>{};
        if (isSupplier) {
          final pos = await db.reportsDao.getExportPurchaseOrders();
          final apAlloc = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
          for (final po in pos) {
            if ((po['isCancelled'] as int? ?? 0) == 1) continue;
            // Match A/P Open Bills, A/P All Bills, and GL 2000 A/P: only recognize received bills.
            if ((po['isReceived'] as int? ?? 1) != 1) continue;
            final sid = po['supplierId'] as int?;
            if (sid == null) continue;
            final pid = po['id'] as int?;
            final dn = pid != null ? (apAlloc[pid] ?? 0.0) : 0.0;
            balMap[sid] = (balMap[sid] ?? 0.0) + (DatabaseHelper.effectivePOFinancials(po).balance - dn);
          }
        } else {
          final lines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: false);
          final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
          for (final g in groupRentalsByInvoice(lines)) {
            final cid = g.customerId;
            if (cid == null) continue;
            final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
            balMap[cid] = (balMap[cid] ?? 0.0) + (g.balance - cn);
          }
        }
        double totalBal = 0.0;
        final dataRows = <List<Object?>>[];
        final bizCc = (biz['countryCode'] as String? ?? 'IN').trim().toUpperCase();
        for (final p in partyRows) {
          final pid = p['id'] as int?;
          final bal = _round2(pid == null ? 0.0 : (balMap[pid] ?? 0.0));
          totalBal += bal;
          final taxReg = (p['taxRegNo'] as String? ?? '').trim();
          final resolvedSc = TaxReportFormatter.resolveStateCode(
            explicitStateCode: (p['stateCode'] as String? ?? ''),
            taxRegNo: taxReg,
            countryCode: bizCc,
          );
          final stateStr = TaxReportFormatter.formatPlaceOfSupply(resolvedSc, countryCode: bizCc);
          final isEx = (p['taxExempt'] as int? ?? 0) == 1;
          final exCert = (p['exemptionCertNo'] as String? ?? '').trim();
          final exemptStr = isEx ? (exCert.isNotEmpty ? 'Yes ($exCert)' : 'Yes') : '';
          dataRows.add([
            (p['customerNumber'] as String? ?? '').trim(),
            (p['name'] as String? ?? '').trim(),
            (p['phone'] as String? ?? '').trim(),
            (p['email'] as String? ?? '').trim(),
            taxReg,
            stateStr,
            exemptStr,
            (p['isBlacklisted'] as int? ?? 0) == 1 ? 'Flagged' : 'Active',
            bal,
          ]);
        }
        metrics.addAll([
          (label: '${partyTypeLabel}s', value: '${partyRows.length}', bold: false),
          (label: isSupplier ? 'Total Payable (A/P)' : 'Total Receivable (A/R)', value: formatMoney(_round2(totalBal)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: '${partyTypeLabel}s Directory',
          headers: ['ID', 'Name', 'Phone', 'Email', 'Tax ID', 'State', 'Tax Exempt', 'Status', isSupplier ? 'Balance Payable' : 'Balance Due'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, false, false, true],
          widths: const [11, 22, 14, 20, 15, 16, 13, 10, 14],
          totals: ['Total (${partyRows.length})', '', '', '', '', '', '', '', _round2(totalBal)],
        ));
        landscape = true;
        break;

      case ExportReportType.stockList:
        final itemRows = (await db.reportsDao.getAllItemsRows())
            .where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() != 'service')
            .toList();
        int totalQty = 0, totalOut = 0, totalLost = 0, totalAvail = 0;
        final dataRows = <List<Object?>>[];
        for (final it in itemRows) {
          final total = (it['total'] as num?)?.toInt() ?? 0;
          final rented = (it['rented'] as num?)?.toInt() ?? 0;
          final lost = (it['lostQty'] as num?)?.toInt() ?? 0;
          final repair = (it['underRepairQty'] as num?)?.toInt() ?? 0;
          final avail = (total - rented - lost - repair).clamp(0, total);
          totalQty += total;
          totalOut += rented;
          totalLost += lost;
          totalAvail += avail;
          dataRows.add([
            (it['name'] as String? ?? '').trim(),
            (it['category'] as String? ?? '').trim(),
            total,
            rented,
            avail,
            lost,
            _round2((it['defaultRentalRate'] as num?)?.toDouble() ?? 0.0),
            _round2((it['defaultSalePrice'] as num?)?.toDouble() ?? 0.0),
            (it['taxCode'] as String? ?? '').trim(),
          ]);
        }
        metrics.addAll([
          (label: 'SKU Count', value: '${itemRows.length}', bold: false),
          (label: 'Total Units', value: '$totalQty', bold: true),
          (label: 'Available', value: '$totalAvail', bold: true),
          (label: 'Rented Out', value: '$totalOut', bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: 'Inventory Stock List',
          headers: const ['Item', 'Category', 'Total', 'Out', 'Available', 'Lost', 'Rent Rate', 'Sale Price', 'Tax Code'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, true, true, false],
          integerCols: const [false, false, true, true, true, true, false, false, false],
          widths: const [26, 16, 8, 8, 10, 8, 12, 12, 12],
          totals: ['Total', '', totalQty, totalOut, totalAvail, totalLost, '', '', ''],
        ));
        landscape = true;
        break;

      case ExportReportType.lossesBadDebt:
        final lines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true);
        final partyMetaMap = await db.reportsDao.getPartyMetaMap();
        final groups = groupRentalsByInvoice(lines)
            .where((g) => g.badDebt > 0.009 && _inRange(g.checkoutDate, range))
            .toList();
        double sumTotal = 0, sumPaid = 0, sumLoss = 0;
        final dataRows = <List<Object?>>[];
        for (final g in groups) {
          final tot = _round2(g.grandTotal);
          final paid = _round2(g.advance);
          final bd = _round2(g.badDebt);
          sumTotal += tot;
          sumPaid += paid;
          sumLoss += bd;
          final invNo = g.invoiceNumber.trim();
          final orderSo = (g.items.first['orderProformaNumber'] as String? ?? '').trim();
          final salesOrder = orderSo.isNotEmpty
              ? orderSo
              : (g.proformaNumber.trim().isNotEmpty ? g.proformaNumber.trim() : '#${g.orderId ?? g.fallbackId}');
          final custPo = g.customerRefNo.trim();
          final meta = g.customerId != null ? partyMetaMap[g.customerId!] : null;
          dataRows.add([
            meta?.accountNo ?? '',
            g.contractor,
            invNo,
            salesOrder,
            custPo,
            _fmtDate(g.checkoutDate),
            tot,
            paid,
            bd,
          ]);
        }
        metrics.addAll([
          (label: 'Write-Off Orders', value: '${groups.length}', bold: false),
          (label: 'Order Value', value: formatMoney(_round2(sumTotal)), bold: false),
          (label: 'Collected', value: formatMoney(_round2(sumPaid)), bold: false),
          (label: 'Total Bad Debt Write-Off', value: formatMoney(_round2(sumLoss)), bold: true),
        ]);
        tables.add(_ReportTableData(
          heading: 'Bad Debt & Write-Off Register',
          headers: const ['Acct #', 'Customer', 'Doc #', 'Sales Order', 'Customer PO', 'Date', 'Order Total', 'Collected', 'Bad Debt'],
          rows: dataRows,
          numericCols: const [false, false, false, false, false, false, true, true, true],
          widths: const [10, 22, 13, 13, 13, 11, 13, 12, 12],
          totals: ['Total Write-Off', '', '', '', '', '', _round2(sumTotal), _round2(sumPaid), _round2(sumLoss)],
        ));
        // Lost Inventory Asset Write-Offs (items.lostQty * purchasePrice)
        final lostItems = (await db.reportsDao.getAllItemsRows())
            .where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() != 'service')
            .where((it) => ((it['lostQty'] as num?)?.toInt() ?? 0) > 0)
            .toList();
        if (lostItems.isNotEmpty) {
          int sumLostQty = 0;
          double sumLostVal = 0.0;
          final lostRows = <List<Object?>>[];
          for (final it in lostItems) {
            final lQty = (it['lostQty'] as num?)?.toInt() ?? 0;
            final uCost = _round2((it['purchasePrice'] as num?)?.toDouble() ?? 0.0);
            final lVal = _round2(lQty * uCost);
            sumLostQty += lQty;
            sumLostVal += lVal;
            lostRows.add([
              (it['name'] as String? ?? '').trim(),
              (it['category'] as String? ?? '').trim(),
              lQty,
              uCost,
              lVal,
            ]);
          }
          metrics.add((label: 'Lost Asset Value', value: formatMoney(_round2(sumLostVal)), bold: true));
          tables.add(_ReportTableData(
            heading: 'Lost Inventory Asset Write-Offs',
            headers: const ['Item', 'Category', 'Lost Qty', 'Unit Cost', 'Write-Off Value'],
            rows: lostRows,
            numericCols: const [false, false, false, true, true],
            integerCols: const [false, false, true, false, false],
            widths: const [30, 20, 10, 14, 16],
            totals: ['Total Lost Assets', '', sumLostQty, '', _round2(sumLostVal)],
          ));
        }
        landscape = true;
        break;

      case ExportReportType.trialBalance:
        final glAsOf = period == 'All Time' ? null : range.end;
        final tb = await ErpLedgerService.rebuildGeneralLedger(asOfDate: glAsOf);
        title = 'Trial Balance';
        metrics.addAll([
          (label: 'Status', value: tb.isBalanced ? 'Balanced (DR = CR)' : 'Variance Detected', bold: true),
          (label: 'Total Debits', value: formatMoney(tb.totalDebits), bold: true),
          (label: 'Total Credits', value: formatMoney(tb.totalCredits), bold: true),
          (label: 'As Of', value: DatabaseHelper.formatDateFromDt(tb.generatedAt), bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: 'Trial Balance',
          headers: const ['Code', 'Account', 'Type', 'Debit', 'Credit'],
          rows: [
            for (final r in tb.rows)
              [r.code, r.name, r.type.toUpperCase(), _round2(r.debit), _round2(r.credit)],
          ],
          numericCols: const [false, false, false, true, true],
          widths: const [10, 34, 14, 16, 16],
          totals: ['TOTAL', '', '', _round2(tb.totalDebits), _round2(tb.totalCredits)],
        ));
        notes.add('Cumulative General Ledger snapshot derived from authoritative sub-ledgers as of ${DatabaseHelper.formatDateFromDt(tb.generatedAt)}.');
        break;

      case ExportReportType.balanceSheet:
        final bsAsOf = period == 'All Time' ? null : range.end;
        final bs = await ErpLedgerService.getBalanceSheet(asOfDate: bsAsOf);
        title = 'Balance Sheet';
        final liabEqTotal = _round2(bs.totalLiabilities + bs.totalEquity);
        metrics.addAll([
          (label: 'Status', value: bs.isBalanced ? 'Balanced (A = L + E)' : 'Variance Detected', bold: true),
          (label: 'Total Assets', value: formatMoney(bs.totalAssets), bold: true),
          (label: 'Liabilities + Equity', value: formatMoney(liabEqTotal), bold: true),
          (label: 'As Of', value: DatabaseHelper.formatDateFromDt(bs.generatedAt), bold: false),
        ]);
        tables.add(_ReportTableData(
          heading: 'Assets',
          headers: const ['Code', 'Account', 'Amount'],
          rows: [
            for (final r in bs.assets)
              [r.code, r.name, _round2(r.debit - r.credit)],
          ],
          numericCols: const [false, false, true],
          widths: const [12, 46, 20],
          totals: ['TOTAL ASSETS', '', _round2(bs.totalAssets)],
        ));
        tables.add(_ReportTableData(
          heading: 'Liabilities & Equity',
          headers: const ['Code', 'Account', 'Amount'],
          rows: [
            for (final r in bs.liabilities)
              [r.code, r.name, _round2(r.credit - r.debit)],
            for (final r in bs.equity)
              [r.code, r.name, _round2(r.credit - r.debit)],
          ],
          numericCols: const [false, false, true],
          widths: const [12, 46, 20],
          totals: ['TOTAL L + E', '', liabEqTotal],
        ));
        notes.add('Cumulative Balance Sheet snapshot as of ${DatabaseHelper.formatDateFromDt(bs.generatedAt)}. Owner\'s Equity reflects opening balance + retained/current net income.');
        break;
    }

    final fileName = _buildFileName(biz: biz, reportType: reportType, period: period, format: format);
    final totalRows = tables.fold<int>(0, (s, t) => s + t.rows.length);

    if (format == ExportFormat.xlsx) {
      final sheets = <XlsxSheet>[];
      for (var i = 0; i < tables.length; i++) {
        final t = tables[i];
        final sheetRows = <List<XlsxCell>>[];
        if (i == 0) {
          sheetRows.add([XlsxCell.title(title)]);
          sheetRows.add([XlsxCell.text('${(biz['name'] as String? ?? 'Rental ERP').trim()}  •  Period: $periodLabel', style: XlsxStyle.note)]);
          sheetRows.add([]);
          if (metrics.isNotEmpty) {
            for (final m in metrics) {
              sheetRows.add([XlsxCell.text(m.label, bold: true), XlsxCell.text(m.value, bold: m.bold)]);
            }
            sheetRows.add([]);
          }
        }
        sheetRows.add([for (final h in t.headers) XlsxCell.header(h)]);
        for (final row in t.rows) {
          sheetRows.add([
            for (var c = 0; c < t.headers.length; c++)
              _toXlsxCell(
                c < row.length ? row[c] : '',
                isMoney: c < t.numericCols.length && t.numericCols[c],
                isInt: c < t.integerCols.length && t.integerCols[c],
                isPlainNum: c < t.plainNumCols.length && t.plainNumCols[c],
                isPercent: c < t.percentCols.length && t.percentCols[c],
              ),
          ]);
        }
        if (t.totals != null) {
          sheetRows.add([
            for (var c = 0; c < t.headers.length; c++)
              _toXlsxCell(
                c < t.totals!.length ? t.totals![c] : '',
                isMoney: c < t.numericCols.length && t.numericCols[c],
                isInt: c < t.integerCols.length && t.integerCols[c],
                isPlainNum: c < t.plainNumCols.length && t.plainNumCols[c],
                isPercent: c < t.percentCols.length && t.percentCols[c],
                bold: true,
              ),
          ]);
        }
        if (i == tables.length - 1 && notes.isNotEmpty) {
          sheetRows.add([]);
          for (final n in notes) {
            sheetRows.add([XlsxCell.text('Note: $n', style: XlsxStyle.note)]);
          }
        }
        sheets.add(XlsxSheet(
          name: t.heading.isNotEmpty ? t.heading : 'Report',
          rows: sheetRows,
          columnWidths: t.widths,
        ));
      }

      final bytes = XlsxWriter.encode(sheets);
      return ExportResult(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        rowCount: totalRows,
      );
    }

    // PDF format
    final pdfTables = tables
        .map((t) => (
              heading: t.heading,
              headers: t.headers,
              rows: t.rows
                  .map((r) => [
                        for (var c = 0; c < t.headers.length; c++)
                          _toPdfCell(
                            c < r.length ? r[c] : '',
                            isMoney: c < t.numericCols.length && t.numericCols[c],
                            isPlainNum: c < t.plainNumCols.length && t.plainNumCols[c],
                            isPercent: c < t.percentCols.length && t.percentCols[c],
                          ),
                      ])
                  .toList(),
              rightAlign: [
                for (var c = 0; c < t.headers.length; c++)
                  (c < t.numericCols.length && t.numericCols[c]) ||
                      (c < t.integerCols.length && t.integerCols[c]) ||
                      (c < t.plainNumCols.length && t.plainNumCols[c]) ||
                      (c < t.percentCols.length && t.percentCols[c]),
              ],
              totalsRow: t.totals == null
                  ? null
                  : [
                      for (var c = 0; c < t.headers.length; c++)
                        _toPdfCell(
                          c < t.totals!.length ? t.totals![c] : '',
                          isMoney: c < t.numericCols.length && t.numericCols[c],
                          isPlainNum: c < t.plainNumCols.length && t.plainNumCols[c],
                          isPercent: c < t.percentCols.length && t.percentCols[c],
                        ),
                    ],
              columnWidths: t.widths,
            ))
        .toList();

    final pdfBytes = await PdfService.generateReportPdf(
      title: title,
      subtitle: 'Period: $periodLabel',
      biz: biz,
      summaryMetrics: metrics,
      tables: pdfTables,
      notes: notes,
      landscape: landscape,
    );
    return ExportResult(
      bytes: pdfBytes,
      fileName: fileName,
      mimeType: 'application/pdf',
      rowCount: totalRows,
    );
  }

  static String _fmtPlainNum(num val) {
    final d = val.toDouble();
    final norm = d.abs() < 0.005 ? 0.0 : d;
    if (norm == norm.roundToDouble()) return norm.toInt().toString();
    return norm.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  static XlsxCell _toXlsxCell(
    Object? val, {
    required bool isMoney,
    required bool isInt,
    bool isPlainNum = false,
    bool isPercent = false,
    bool bold = false,
  }) {
    if (val is num) {
      if (isInt) return XlsxCell.integer(val.toInt(), bold: bold);
      if (isPlainNum) {
        final d = val.toDouble();
        return d == d.roundToDouble()
            ? XlsxCell.integer(d.toInt(), bold: bold)
            : XlsxCell.money(d, bold: bold);
      }
      if (isPercent) return XlsxCell.percent(val, bold: bold);
      if (isMoney) return XlsxCell.money(val, bold: bold);
      return XlsxCell(val, style: bold ? XlsxStyle.textBold : XlsxStyle.normal);
    }
    return XlsxCell.text(val?.toString() ?? '', bold: bold);
  }

  static String _toPdfCell(
    Object? val, {
    required bool isMoney,
    bool isPlainNum = false,
    bool isPercent = false,
  }) {
    if (val is num) {
      if (isPercent) return '${_fmtPlainNum(val)}%';
      if (isPlainNum) return _fmtPlainNum(val);
      if (isMoney) return formatMoney(val.toDouble());
    }
    return val?.toString() ?? '';
  }

  static Future<String> saveExport(ExportResult result) async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save ${result.fileName}',
      fileName: result.fileName,
      type: FileType.any,
      bytes: result.bytes,
    );
    if (path == null) return 'Export cancelled';
    return 'Saved ${result.fileName}';
  }

  static Future<void> shareExport(ExportResult result) async {
    final tempDir = await getTemporaryDirectory();
    final safeName = sanitizeFileName(result.fileName);
    final file = File('${tempDir.path}/$safeName');
    await file.writeAsBytes(result.bytes, flush: true);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: result.mimeType, name: safeName)],
      subject: safeName,
    );
  }
}
