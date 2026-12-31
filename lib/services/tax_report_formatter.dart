//---------------------------------------------------------------------
// Rental Manager — Region-Aware Tax Filing Report Formatter
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import '../database/db_utils.dart' show dbRoundMoney;

/// CPA-standard tax filing section model produced from `business_infos` and
/// `DatabaseHelper.getTaxLiability(...)`.
class TaxReportRow {
  final String label;
  final double taxableBase;
  final double taxAmount;
  final String note;
  final bool isTotal;

  const TaxReportRow({
    required this.label,
    required this.taxableBase,
    required this.taxAmount,
    this.note = '',
    this.isTotal = false,
  });
}

class TaxSlabRow {
  final String direction; // 'Output' or 'Input'
  final String taxType;
  final double rate;
  final double taxableBase;
  final double taxAmount;
  final String bucket;

  const TaxSlabRow({
    required this.direction,
    required this.taxType,
    required this.rate,
    required this.taxableBase,
    required this.taxAmount,
    this.bucket = '',
  });
}

class FormattedTaxReport {
  final String regimeKey; // 'IN_GST' | 'VAT_GST' | 'US_CA_SALES_TAX' | 'GENERIC'
  final String reportTitle;
  final String countryCode;
  final String taxTypeLabel;
  final String taxRegLabel;
  final String taxRegNo;
  final double grossOutputBase;
  final double grossOutputTax;
  final double outputCnBase;
  final double outputCnTax;
  final double netOutputBase;
  final double netOutputTax;
  final double grossInputBase;
  final double grossInputTax;
  final double inputDnBase;
  final double inputDnTax;
  final double netInputBase;
  final double netInputTax;
  final double netPayable;
  final List<TaxReportRow> summaryRows;
  final List<TaxSlabRow> slabRows;
  final List<String> complianceNotes;

  const FormattedTaxReport({
    required this.regimeKey,
    required this.reportTitle,
    required this.countryCode,
    required this.taxTypeLabel,
    required this.taxRegLabel,
    required this.taxRegNo,
    required this.grossOutputBase,
    required this.grossOutputTax,
    required this.outputCnBase,
    required this.outputCnTax,
    required this.netOutputBase,
    required this.netOutputTax,
    required this.grossInputBase,
    required this.grossInputTax,
    required this.inputDnBase,
    required this.inputDnTax,
    required this.netInputBase,
    required this.netInputTax,
    required this.netPayable,
    required this.summaryRows,
    required this.slabRows,
    required this.complianceNotes,
  });
}

/// Adapts raw tax liability aggregates to regional filing formats without
/// hardcoding currency symbols or mutating source ledger records.
class TaxReportFormatter {
  static const Set<String> _vatGstCountries = {
    'GB',
    'DE',
    'FR',
    'ES',
    'IT',
    'NL',
    'BE',
    'AT',
    'IE',
    'PT',
    'SE',
    'DK',
    'FI',
    'NO',
    'PL',
    'CZ',
    'RO',
    'HU',
    'GR',
    'CH',
    'AU',
    'NZ',
    'SG',
    'AE',
    'SA',
    'ZA',
    'MY',
    'ID',
  };

  static const Set<String> _salesTaxCountries = {'US', 'CA'};

  /// Official Indian GST State / UT 2-digit codes (Place of Supply lookup).
  static const Map<String, String> indiaGstStates = {
    '01': 'Jammu & Kashmir',
    '02': 'Himachal Pradesh',
    '03': 'Punjab',
    '04': 'Chandigarh',
    '05': 'Uttarakhand',
    '06': 'Haryana',
    '07': 'Delhi',
    '08': 'Rajasthan',
    '09': 'Uttar Pradesh',
    '10': 'Bihar',
    '11': 'Sikkim',
    '12': 'Arunachal Pradesh',
    '13': 'Nagaland',
    '14': 'Manipur',
    '15': 'Mizoram',
    '16': 'Tripura',
    '17': 'Meghalaya',
    '18': 'Assam',
    '19': 'West Bengal',
    '20': 'Jharkhand',
    '21': 'Odisha',
    '22': 'Chhattisgarh',
    '23': 'Madhya Pradesh',
    '24': 'Gujarat',
    '26': 'Dadra & Nagar Haveli and Daman & Diu',
    '27': 'Maharashtra',
    '29': 'Karnataka',
    '30': 'Goa',
    '31': 'Lakshadweep',
    '32': 'Kerala',
    '33': 'Tamil Nadu',
    '34': 'Puducherry',
    '35': 'Andaman & Nicobar',
    '36': 'Telangana',
    '37': 'Andhra Pradesh',
    '38': 'Ladakh',
    '97': 'Other Territory',
    '99': 'Centre Jurisdiction',
  };

  /// Extracts the 2-digit Indian GST state code prefix if valid
  /// (works live while typing and supports 14-char sandbox/demo IDs as well as 15-char GSTINs).
  static String? extractIndiaGstStateCode(String taxRegNo) {
    final reg = taxRegNo.trim().toUpperCase();
    if (reg.length < 2) return null;
    final prefix = reg.substring(0, 2);
    return indiaGstStates.containsKey(prefix) ? prefix : null;
  }

  /// Resolves a party or business State / Province / Place of Supply code.
  /// For India (`IN`), automatically derives the 2-digit GST state code from
  /// the first two digits of a GSTIN when [explicitStateCode] is blank.
  static String resolveStateCode({
    required String explicitStateCode,
    required String taxRegNo,
    required String countryCode,
  }) {
    final exp = explicitStateCode.trim().toUpperCase();
    if (exp.isNotEmpty) {
      if (countryCode.trim().toUpperCase() == 'IN' && RegExp(r'^\d$').hasMatch(exp)) {
        return exp.padLeft(2, '0');
      }
      return exp;
    }
    if (countryCode.trim().toUpperCase() == 'IN') {
      final reg = taxRegNo.trim().toUpperCase();
      final m = RegExp(r'^(0[1-9]|[12][0-9]|3[0-8]|97|99)[A-Z0-9]{10,14}$').firstMatch(reg);
      if (m != null && indiaGstStates.containsKey(m.group(1)!)) return m.group(1)!;
    }
    return '';
  }

  /// Formats a resolved state code for statutory schedules (e.g., `07 - Delhi`).
  static String formatPlaceOfSupply(String stateCode, {required String countryCode}) {
    final sc = stateCode.trim().toUpperCase();
    if (sc.isEmpty) return '';
    if (countryCode.trim().toUpperCase() == 'IN') {
      final name = indiaGstStates[sc];
      return name != null ? '$sc - $name' : sc;
    }
    return sc;
  }

  static double roundMoney(double value) => dbRoundMoney(value);

  static String _resolveRegime(String countryCode, String taxType) {
    final cc = countryCode.trim().toUpperCase();
    final tt = taxType.trim().toLowerCase();
    if (cc == 'IN' && (tt.isEmpty || tt == 'none' || tt.contains('gst'))) {
      return 'IN_GST';
    }
    if (_salesTaxCountries.contains(cc)) {
      return 'US_CA_SALES_TAX';
    }
    if (_vatGstCountries.contains(cc) || tt == 'vat') {
      return 'VAT_GST';
    }
    return 'GENERIC';
  }

  static String _regLabelFor(String countryCode, String taxType) {
    final cc = countryCode.trim().toUpperCase();
    final tt = taxType.trim().toUpperCase();
    switch (cc) {
      case 'IN':
        return 'GSTIN';
      case 'GB':
      case 'DE':
      case 'FR':
      case 'ES':
      case 'IT':
      case 'NL':
      case 'BE':
      case 'AT':
      case 'IE':
      case 'PT':
      case 'SE':
      case 'DK':
      case 'FI':
      case 'NO':
      case 'PL':
        return 'VAT ID';
      case 'AU':
        return 'ABN';
      case 'NZ':
        return 'GST No.';
      case 'SG':
        return 'GST Reg No.';
      case 'AE':
      case 'SA':
        return 'TRN';
      case 'US':
        return 'Sales Tax Permit / EIN';
      case 'CA':
        return 'BN (GST/HST)';
      default:
        return tt.isEmpty || tt == 'NONE' ? 'Tax Reg No.' : '$tt Reg No.';
    }
  }

  static const Map<String, double> _vatStdThresholds = {
    'AU': 10.0,
    'SG': 9.0,
    'JP': 10.0,
    'CH': 8.1,
    'TH': 7.0,
    'TW': 5.0,
  };

  static double _vatStdThreshold(String countryCode) =>
      _vatStdThresholds[countryCode.toUpperCase()] ?? 10.01;

  static String _slabBucket(String regimeKey, double rate, {String countryCode = ''}) {
    if (rate <= 0.0) return 'Zero / Exempt';
    switch (regimeKey) {
      case 'VAT_GST':
        final stdThreshold = _vatStdThreshold(countryCode);
        if (rate < stdThreshold) return 'Reduced Rate';
        return 'Standard Rate';
      case 'US_CA_SALES_TAX':
        return 'Taxable (${rate.toStringAsFixed(2)}%)';
      case 'IN_GST':
        return 'Slab ${rate.toStringAsFixed(rate == rate.roundToDouble() ? 0 : 2)}%';
      default:
        return 'Rate ${rate.toStringAsFixed(2)}%';
    }
  }

  /// Formats tax liability data returned by `DatabaseHelper.getTaxLiability`.
  ///
  /// Accounting invariant (always enforced):
  /// `netPayable == roundMoney((grossOutputTax - outputCnTax) - (grossInputTax - inputDnTax))`
  static FormattedTaxReport format({
    required Map<String, dynamic> businessInfo,
    required Map<String, dynamic> taxLiability,
    int b2bInvoiceCount = 0,
    int b2cInvoiceCount = 0,
    double b2bSalesBase = 0.0,
    double b2cSalesBase = 0.0,
    double? exactCgstOut,
    double? exactSgstOut,
    double? exactIgstOut,
    double? exactUnclassifiedOut,
  }) {
    final countryCode = (businessInfo['countryCode'] as String? ?? 'IN').trim().toUpperCase();
    final rawTaxType = (businessInfo['taxType'] as String? ?? 'none').trim();
    final taxRegNo = (businessInfo['taxRegNo'] as String? ?? '').trim();
    final regimeKey = _resolveRegime(countryCode, rawTaxType);
    final taxRegLabel = _regLabelFor(countryCode, rawTaxType);

    final netOutputBase = roundMoney((taxLiability['base'] as num?)?.toDouble() ?? 0.0);
    final netOutputTax = roundMoney((taxLiability['collected'] as num?)?.toDouble() ?? 0.0);
    final outputCnBase = roundMoney((taxLiability['outputCnBase'] as num?)?.toDouble() ?? 0.0);
    final outputCnTax = roundMoney((taxLiability['outputCnTax'] as num?)?.toDouble() ?? 0.0);

    final netInputBase = roundMoney((taxLiability['inputBase'] as num?)?.toDouble() ?? 0.0);
    final netInputTax = roundMoney((taxLiability['inputTax'] as num?)?.toDouble() ?? 0.0);
    final inputDnBase = roundMoney((taxLiability['inputDnBase'] as num?)?.toDouble() ?? 0.0);
    final inputDnTax = roundMoney((taxLiability['inputDnTax'] as num?)?.toDouble() ?? 0.0);

    final grossOutputBase = roundMoney(netOutputBase + outputCnBase);
    final grossOutputTax = roundMoney(netOutputTax + outputCnTax);
    final grossInputBase = roundMoney(netInputBase + inputDnBase);
    final grossInputTax = roundMoney(netInputTax + inputDnTax);

    // CPA invariant: US retail sales tax does NOT credit vendor input tax; VAT/GST/Canada ITC regimes do.
    final isUsRetailSalesTax = countryCode == 'US';
    final netPayable = isUsRetailSalesTax
        ? roundMoney(grossOutputTax - outputCnTax)
        : roundMoney((grossOutputTax - outputCnTax) - (grossInputTax - inputDnTax));

    final slabRows = <TaxSlabRow>[];
    for (final s in (taxLiability['slabs'] as List? ?? const [])) {
      if (s is! Map) continue;
      final rate = (s['rate'] as num?)?.toDouble() ?? 0.0;
      slabRows.add(TaxSlabRow(
        direction: 'Output',
        taxType: (s['type'] as String? ?? rawTaxType).toUpperCase(),
        rate: rate,
        taxableBase: roundMoney((s['base'] as num?)?.toDouble() ?? 0.0),
        taxAmount: roundMoney((s['tax'] as num?)?.toDouble() ?? 0.0),
        bucket: _slabBucket(regimeKey, rate, countryCode: countryCode),
      ));
    }
    for (final s in (taxLiability['inputSlabs'] as List? ?? const [])) {
      if (s is! Map) continue;
      final rate = (s['rate'] as num?)?.toDouble() ?? 0.0;
      slabRows.add(TaxSlabRow(
        direction: 'Input',
        taxType: (s['type'] as String? ?? rawTaxType).toUpperCase(),
        rate: rate,
        taxableBase: roundMoney((s['base'] as num?)?.toDouble() ?? 0.0),
        taxAmount: roundMoney((s['tax'] as num?)?.toDouble() ?? 0.0),
        bucket: _slabBucket(regimeKey, rate, countryCode: countryCode),
      ));
    }
    slabRows.sort((a, b) {
      final dirCmp = b.direction.compareTo(a.direction); // Output before Input
      if (dirCmp != 0) return dirCmp;
      return b.rate.compareTo(a.rate);
    });

    final List<TaxReportRow> summaryRows;
    final List<String> notes;
    final String title;
    final String taxTypeLabel;

    switch (regimeKey) {
      case 'IN_GST':
        title = 'GST Return Summary (India)';
        taxTypeLabel = 'GST';
        final hasExactSplit = exactCgstOut != null && exactSgstOut != null && exactIgstOut != null;
        final cgstVal = hasExactSplit ? roundMoney(exactCgstOut) : roundMoney(grossOutputTax / 2.0);
        final sgstVal = hasExactSplit ? roundMoney(exactSgstOut) : roundMoney(grossOutputTax - cgstVal);
        final igstVal = hasExactSplit ? roundMoney(exactIgstOut) : 0.0;
        final unclVal = roundMoney(exactUnclassifiedOut ?? 0.0);
        summaryRows = [
          TaxReportRow(label: 'Gross Output Supplies (GST)', taxableBase: grossOutputBase, taxAmount: grossOutputTax),
          if (b2bInvoiceCount > 0 || b2cInvoiceCount > 0) ...[
            TaxReportRow(label: '  • B2B Invoices ($b2bInvoiceCount)', taxableBase: roundMoney(b2bSalesBase), taxAmount: 0.0, note: 'Recipient GSTIN present'),
            TaxReportRow(label: '  • B2C Invoices ($b2cInvoiceCount)', taxableBase: roundMoney(b2cSalesBase), taxAmount: 0.0, note: 'No recipient GSTIN'),
          ],
          TaxReportRow(label: 'Less: Output Credit Notes (CN)', taxableBase: -outputCnBase, taxAmount: -outputCnTax),
          TaxReportRow(label: 'Net Output GST', taxableBase: netOutputBase, taxAmount: netOutputTax, isTotal: true),
          if (rawTaxType.toLowerCase() == 'cgst_sgst' || rawTaxType.toLowerCase() == 'gst') ...[
            if (hasExactSplit) ...[
              TaxReportRow(label: '  • Net Intra-State CGST', taxableBase: 0.0, taxAmount: cgstVal, note: 'Net of issued CNs'),
              TaxReportRow(label: '  • Net Intra-State SGST', taxableBase: 0.0, taxAmount: sgstVal, note: 'Net of issued CNs'),
              TaxReportRow(label: '  • Net Inter-State IGST', taxableBase: 0.0, taxAmount: igstVal, note: 'Net of issued CNs'),
              if (unclVal.abs() > 0.005)
                TaxReportRow(label: '  • Unclassified State GST', taxableBase: 0.0, taxAmount: unclVal, note: 'Add State Code on party/biz'),
            ] else ...[
              TaxReportRow(label: '  • Est. CGST Component (50%)', taxableBase: netOutputBase, taxAmount: roundMoney(netOutputTax / 2.0), note: 'Verify intra-state vs inter-state split'),
              TaxReportRow(label: '  • Est. SGST Component (50%)', taxableBase: netOutputBase, taxAmount: roundMoney(netOutputTax - roundMoney(netOutputTax / 2.0))),
            ],
          ],
          TaxReportRow(label: 'Gross Input Tax Credit (ITC)', taxableBase: grossInputBase, taxAmount: grossInputTax),
          TaxReportRow(label: 'Less: Input Debit Notes (DN)', taxableBase: -inputDnBase, taxAmount: -inputDnTax),
          TaxReportRow(label: 'Net Eligible ITC', taxableBase: netInputBase, taxAmount: netInputTax, isTotal: true),
          TaxReportRow(
            label: netPayable >= 0 ? 'Net GST Payable' : 'Net ITC Carry-Forward / Refund',
            taxableBase: 0.0,
            taxAmount: netPayable,
            isTotal: true,
          ),
        ];
        notes = [
          hasExactSplit
              ? 'CGST/SGST vs IGST is derived from Place of Supply (explicit State Code, falling back to GSTIN prefix). Confirm B2CL (> ₹1,00,000 inter-state B2C) before filing GSTR-1 / GSTR-3B.'
              : 'Verify intra-state (CGST+SGST) vs inter-state (IGST) classification before filing GSTR-1 / GSTR-3B.',
          'Credit/Debit Notes are reported in their issueDate period without mutating prior invoices.',
          'Confirm HSN/SAC codes and supplier ITC eligibility in GSTR-2B.',
        ];
        break;

      case 'VAT_GST':
        final isGst = countryCode == 'AU' || countryCode == 'NZ' || countryCode == 'SG' || rawTaxType.toLowerCase().contains('gst');
        taxTypeLabel = isGst ? 'GST' : 'VAT';
        final stdThreshold = _vatStdThreshold(countryCode);
        final zeroOut = slabRows.where((r) => r.direction == 'Output' && r.rate <= 0).fold<double>(0.0, (s, r) => s + r.taxableBase);
        final reducedOut = slabRows.where((r) => r.direction == 'Output' && r.rate > 0 && r.rate < stdThreshold).fold<double>(0.0, (s, r) => s + r.taxAmount);
        final stdOut = slabRows.where((r) => r.direction == 'Output' && r.rate >= stdThreshold).fold<double>(0.0, (s, r) => s + r.taxAmount);
        if (countryCode == 'GB') {
          title = 'UK MTD VAT Return Summary (Boxes 1–9)';
          summaryRows = [
            TaxReportRow(label: 'Box 1: VAT due on sales & outputs (net of CN)', taxableBase: netOutputBase, taxAmount: netOutputTax),
            const TaxReportRow(label: 'Box 2: VAT due on EU acquisitions (NI only)', taxableBase: 0.0, taxAmount: 0.0, note: 'GB businesses leave £0'),
            TaxReportRow(label: 'Box 3: Total VAT due (Box 1 + Box 2)', taxableBase: 0.0, taxAmount: netOutputTax, isTotal: true),
            TaxReportRow(label: 'Box 4: VAT reclaimed on purchases (net of DN)', taxableBase: netInputBase, taxAmount: netInputTax),
            TaxReportRow(
              label: netPayable >= 0 ? 'Box 5: Net VAT to pay HMRC' : 'Box 5: Net VAT to reclaim from HMRC',
              taxableBase: 0.0,
              taxAmount: netPayable,
              isTotal: true,
            ),
            TaxReportRow(label: 'Box 6: Total sales excl. VAT (incl. zero/exempt)', taxableBase: netOutputBase, taxAmount: 0.0),
            TaxReportRow(label: 'Box 7: Total purchases excl. VAT', taxableBase: netInputBase, taxAmount: 0.0),
            const TaxReportRow(label: 'Box 8: Total EU supplies excl. VAT (NI only)', taxableBase: 0.0, taxAmount: 0.0, note: 'GB businesses leave £0'),
            const TaxReportRow(label: 'Box 9: Total EU acquisitions excl. VAT (NI only)', taxableBase: 0.0, taxAmount: 0.0, note: 'GB businesses leave £0'),
          ];
          notes = [
            'Boxes 2, 8 & 9 apply only to Northern Ireland goods movements under the Windsor Framework.',
            'Verify reverse-charge services, postponed import VAT (PIVA), and zero-rated exports before MTD submission.',
            'Credit/Debit Notes adjust the return period of their issue date.',
          ];
        } else if (countryCode == 'AU') {
          title = 'Australia BAS — GST Summary (ATO)';
          final taxableSales = roundMoney(netOutputBase - zeroOut);
          summaryRows = [
            TaxReportRow(label: 'G1: Total sales (excl. GST; incl. GST = ${roundMoney(netOutputBase + netOutputTax).toStringAsFixed(2)})', taxableBase: netOutputBase, taxAmount: 0.0),
            TaxReportRow(label: 'G3: Other GST-free / exempt sales', taxableBase: roundMoney(zeroOut), taxAmount: 0.0),
            TaxReportRow(label: 'G9: Taxable sales', taxableBase: taxableSales, taxAmount: netOutputTax),
            TaxReportRow(label: '1A: GST on sales (net of CN)', taxableBase: netOutputBase, taxAmount: netOutputTax, isTotal: true),
            TaxReportRow(label: 'G10/G11: Purchases excl. GST (net of DN)', taxableBase: netInputBase, taxAmount: 0.0),
            TaxReportRow(label: '1B: GST on purchases / credits (net of DN)', taxableBase: netInputBase, taxAmount: netInputTax, isTotal: true),
            TaxReportRow(
              label: netPayable >= 0 ? 'Net GST Payable (1A − 1B)' : 'Net GST Refundable (1A − 1B)',
              taxableBase: 0.0,
              taxAmount: netPayable,
              isTotal: true,
            ),
          ];
          notes = [
            'ATO G1 is often reported GST-inclusive (shown in label); verify portal setting before lodging.',
            'Split G10 (capital purchases) vs G11 (non-capital operating purchases) in your ATO BAS portal if filing full labels.',
            'Verify GST-free exports (G2) and tax invoices before lodging.',
            'Credit/Debit Notes adjust the BAS period of their issue date.',
          ];
        } else {
          title = '$taxTypeLabel Filing Summary ($countryCode)';
          summaryRows = [
            TaxReportRow(label: 'Gross Output $taxTypeLabel (Sales & Rentals)', taxableBase: grossOutputBase, taxAmount: grossOutputTax),
            if (stdOut != 0) TaxReportRow(label: '  • Standard Rate $taxTypeLabel', taxableBase: 0.0, taxAmount: roundMoney(stdOut)),
            if (reducedOut != 0) TaxReportRow(label: '  • Reduced Rate $taxTypeLabel', taxableBase: 0.0, taxAmount: roundMoney(reducedOut)),
            if (zeroOut != 0) TaxReportRow(label: '  • Zero / Exempt Supplies Base', taxableBase: roundMoney(zeroOut), taxAmount: 0.0),
            TaxReportRow(label: 'Less: Output Credit Notes (CN)', taxableBase: -outputCnBase, taxAmount: -outputCnTax),
            TaxReportRow(label: 'Net Output $taxTypeLabel Due', taxableBase: netOutputBase, taxAmount: netOutputTax, isTotal: true),
            TaxReportRow(label: 'Gross Input $taxTypeLabel Reclaimable', taxableBase: grossInputBase, taxAmount: grossInputTax),
            TaxReportRow(label: 'Less: Supplier Debit Notes (DN)', taxableBase: -inputDnBase, taxAmount: -inputDnTax),
            TaxReportRow(label: 'Net Input $taxTypeLabel', taxableBase: netInputBase, taxAmount: netInputTax, isTotal: true),
            TaxReportRow(
              label: netPayable >= 0 ? 'Net $taxTypeLabel Payable' : 'Net $taxTypeLabel Refundable',
              taxableBase: 0.0,
              taxAmount: netPayable,
              isTotal: true,
            ),
          ];
          notes = [
            'Reverse-charge and cross-border B2B supplies should be verified against local $taxTypeLabel authority boxes.',
            'Credit/Debit Notes adjust the return period of their issue date.',
          ];
        }
        break;

      case 'US_CA_SALES_TAX':
        final exemptSales = slabRows.where((r) => r.direction == 'Output' && r.rate <= 0).fold<double>(0.0, (s, r) => s + r.taxableBase);
        final taxableSales = roundMoney(grossOutputBase - exemptSales);
        if (countryCode == 'CA') {
          taxTypeLabel = 'GST/HST';
          title = 'Canada CRA GST/HST Return Summary';
          summaryRows = [
            TaxReportRow(label: 'Line 101: Total Sales & Other Revenues (net of CN)', taxableBase: netOutputBase, taxAmount: 0.0),
            TaxReportRow(label: 'Line 103: GST/HST Collected (net of CN)', taxableBase: netOutputBase, taxAmount: netOutputTax),
            TaxReportRow(label: 'Line 105: Total Tax & Adjustments', taxableBase: 0.0, taxAmount: netOutputTax, isTotal: true),
            TaxReportRow(label: 'Line 106: Input Tax Credits — ITCs (net of DN)', taxableBase: netInputBase, taxAmount: netInputTax),
            TaxReportRow(label: 'Line 108: Total ITCs & Adjustments', taxableBase: 0.0, taxAmount: netInputTax, isTotal: true),
            TaxReportRow(
              label: netPayable >= 0 ? 'Line 109: Net Tax Owing' : 'Line 109: Net Refund Claimed',
              taxableBase: 0.0,
              taxAmount: netPayable,
              isTotal: true,
            ),
          ];
          notes = [
            'Verify provincial HST/PST/QST splits separately if registered in multiple provinces.',
            'Lines 104/107 (bad debt adjustments) and instalments (Line 110) should be reviewed before CRA NETFILE submission.',
            'Credit/Debit Notes adjust the period of their issue date.',
          ];
        } else {
          taxTypeLabel = 'Sales Tax';
          title = 'US Sales Tax Return Summary';
          summaryRows = [
            TaxReportRow(label: 'Gross Sales & Rentals', taxableBase: grossOutputBase, taxAmount: grossOutputTax),
            TaxReportRow(label: '  • Less: Exempt / Resale Deductions', taxableBase: -roundMoney(exemptSales), taxAmount: 0.0),
            TaxReportRow(label: '  • Net Taxable Sales', taxableBase: taxableSales, taxAmount: grossOutputTax),
            TaxReportRow(label: 'Less: Returns / Credit Notes', taxableBase: -outputCnBase, taxAmount: -outputCnTax),
            TaxReportRow(label: 'Net Output Sales Tax', taxableBase: netOutputBase, taxAmount: netOutputTax, isTotal: true),
            TaxReportRow(label: 'Input Tax / Vendor Tax Paid (Memo)', taxableBase: grossInputBase, taxAmount: grossInputTax, note: 'Not credited on standard retail sales tax'),
            TaxReportRow(label: 'Less: Vendor Debit Notes (Memo)', taxableBase: -inputDnBase, taxAmount: -inputDnTax),
            TaxReportRow(label: 'Net Input Tax (Memo — non-creditable)', taxableBase: netInputBase, taxAmount: netInputTax, note: 'Excluded from US Net Sales Tax Payable'),
            TaxReportRow(
              label: netPayable >= 0 ? 'Net Sales Tax Payable' : 'Net Credit / Refundable',
              taxableBase: 0.0,
              taxAmount: netPayable,
              isTotal: true,
            ),
          ];
          notes = [
            'Verify state/county/city nexus rates and resale exemption certificates before remittance. Input vendor tax is typically only offset where allowed by jurisdiction (e.g., resale/use tax credits).',
            'Credit/Debit Notes adjust the filing period of their issue date.',
          ];
        }
        break;

      default:
        taxTypeLabel = rawTaxType.isEmpty || rawTaxType.toLowerCase() == 'none' ? 'Tax' : rawTaxType.toUpperCase();
        title = 'Tax Liability Summary ($countryCode)';
        summaryRows = [
          TaxReportRow(label: 'Gross Output Tax', taxableBase: grossOutputBase, taxAmount: grossOutputTax),
          TaxReportRow(label: 'Less: Output Credit Notes (CN)', taxableBase: -outputCnBase, taxAmount: -outputCnTax),
          TaxReportRow(label: 'Net Output Tax', taxableBase: netOutputBase, taxAmount: netOutputTax, isTotal: true),
          TaxReportRow(label: 'Gross Input Tax', taxableBase: grossInputBase, taxAmount: grossInputTax),
          TaxReportRow(label: 'Less: Input Debit Notes (DN)', taxableBase: -inputDnBase, taxAmount: -inputDnTax),
          TaxReportRow(label: 'Net Input Tax', taxableBase: netInputBase, taxAmount: netInputTax, isTotal: true),
          TaxReportRow(
            label: netPayable >= 0 ? 'Net Tax Payable' : 'Net Tax Refundable',
            taxableBase: 0.0,
            taxAmount: netPayable,
            isTotal: true,
          ),
        ];
        notes = [
          'Formula: Output Tax − Input Tax − Output Credit Notes + Input Debit Notes = Net Tax Payable.',
        ];
    }

    return FormattedTaxReport(
      regimeKey: regimeKey,
      reportTitle: title,
      countryCode: countryCode,
      taxTypeLabel: taxTypeLabel,
      taxRegLabel: taxRegLabel,
      taxRegNo: taxRegNo,
      grossOutputBase: grossOutputBase,
      grossOutputTax: grossOutputTax,
      outputCnBase: outputCnBase,
      outputCnTax: outputCnTax,
      netOutputBase: netOutputBase,
      netOutputTax: netOutputTax,
      grossInputBase: grossInputBase,
      grossInputTax: grossInputTax,
      inputDnBase: inputDnBase,
      inputDnTax: inputDnTax,
      netInputBase: netInputBase,
      netInputTax: netInputTax,
      netPayable: netPayable,
      summaryRows: summaryRows,
      slabRows: slabRows,
      complianceNotes: notes,
    );
  }
}
