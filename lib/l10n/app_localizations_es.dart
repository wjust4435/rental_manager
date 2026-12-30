// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Rental ERP';

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get tabDashboard => 'Panel';

  @override
  String get tabInventory => 'Inventario';

  @override
  String get tabRentals => 'Pedidos';

  @override
  String get tabHistory => 'Facturas';

  @override
  String get drawerManagement => 'GESTIÓN';

  @override
  String get drawerBusinessInfo => 'Datos del negocio';

  @override
  String get drawerParties => 'Contactos';

  @override
  String get drawerTransactions => 'TRANSACCIONES';

  @override
  String get drawerPosAndBills => 'OC y Facturas';

  @override
  String get drawerLedgers => 'Libros contables (A/R ↔ A/P)';

  @override
  String get drawerCreditDebitNotes => 'Notas de crédito/débito';

  @override
  String get drawerDocumentCenter => 'Centro de documentos';

  @override
  String get drawerAccounting => 'CONTABILIDAD';

  @override
  String get drawerFinancialReports => 'Informes financieros';

  @override
  String get drawerExpenseRevenue => 'Gastos e ingresos';

  @override
  String get drawerLossesBadDebt => 'Pérdidas y deudas incobrables';

  @override
  String get drawerDataSystem => 'DATOS Y SISTEMA';

  @override
  String get drawerExportBackup => 'Exportar copia (.zip)';

  @override
  String get drawerImportBackup => 'Importar copia (.zip/.db)';

  @override
  String get drawerVerifyAttachments => 'Verificar adjuntos';

  @override
  String get dashTotalItems => 'Artículos totales';

  @override
  String get dashActiveRentalItems => 'En alquiler activo';

  @override
  String get dashCustomers => 'Clientes';

  @override
  String get dashReturnedItems => 'Artículos devueltos';

  @override
  String get dashReceivablesAr => 'Por cobrar (A/R)';

  @override
  String get dashPayablesAp => 'Por pagar (A/P)';

  @override
  String get dashQuickActions => 'Acciones rápidas';

  @override
  String get dashEditQuickActions => 'Editar acciones rápidas';

  @override
  String get dashCustomize => 'Personalizar';

  @override
  String get dashQuickSetup => 'Configuración rápida';

  @override
  String get dashSetupStep1 => '1. Configurar negocio, región e impuestos';

  @override
  String get dashSetupStep2 => '2. Agregar materiales al inventario';

  @override
  String get dashSetupStep3 => '3. Agregar cliente y primer alquiler';

  @override
  String get dashOverdueOrders => 'Pedidos vencidos';

  @override
  String get dashOverduePos => 'OC / Devoluciones vencidas';

  @override
  String get dashDismiss => 'Ocultar';

  @override
  String get dashRetry => 'Reintentar';

  @override
  String get qaNewRental => 'Nuevo alquiler';

  @override
  String get qaNewPo => 'Nueva OC';

  @override
  String get qaLedgers => 'Libros';

  @override
  String get qaBizInfo => 'Negocio';

  @override
  String get qaProforma => 'Proforma';

  @override
  String get qaInvoice => 'Factura';

  @override
  String get qaParties => 'Contactos';

  @override
  String get qaInventory => 'Inventario';

  @override
  String get qaReports => 'Informes';

  @override
  String get businessInfoTitle => 'Datos del negocio';

  @override
  String get partiesTitle => 'Contactos';

  @override
  String get tabCustomers => 'CLIENTES';

  @override
  String get tabSuppliers => 'PROVEEDORES';

  @override
  String get posAndBillsTitle => 'OC y Facturas';

  @override
  String get tabPurchaseOrder => 'ORDEN DE COMPRA';

  @override
  String get tabVendorBill => 'FACT. PROVEEDOR';

  @override
  String get ledgerCustomer => 'Libro de clientes';

  @override
  String get ledgerVendor => 'Libro de proveedores';

  @override
  String get tabOutstanding => 'PENDIENTES';

  @override
  String get tabLedgerHistory => 'HISTORIAL';

  @override
  String get ledgerTotalDue => 'Total pendiente';

  @override
  String get ledgerTotalRefunds => 'Reembolsos totales';

  @override
  String get ledgerTotalOverpaid => 'Total sobrepagado';

  @override
  String get ledgerAllSettled => '¡Todos los libros están al día!';

  @override
  String get docsSales => 'Docs. de venta';

  @override
  String get docsPurchase => 'Docs. de compra';

  @override
  String get tabProformas => 'PROFORMAS';

  @override
  String get tabInvoices => 'FACTURAS';

  @override
  String get tabCreditNotes => 'NOTAS CRÉD.';

  @override
  String get tabPos => 'OCs';

  @override
  String get tabVendorBills => 'FACT. PROV.';

  @override
  String get tabDebitNotes => 'NOTAS DÉB.';

  @override
  String get reportsTitle => 'Informes financieros';

  @override
  String get tabProfitLoss => 'PÉRDIDAS Y GAN.';

  @override
  String get tabAgingSummary => 'ANTIGÜEDAD';

  @override
  String get tabTaxLiability => 'IMPUESTOS';

  @override
  String get tabAssetRoi => 'ROI ACTIVOS';

  @override
  String get plIncomeStatement => 'Estado de resultados';

  @override
  String get plRentalRevenue => 'Ingresos por alquiler';

  @override
  String get plDirectSalesRevenue => 'Ingresos por venta directa';

  @override
  String get plDamagesPenalties => 'Daños y penalizaciones';

  @override
  String get plOtherRevenue => 'Otros ingresos';

  @override
  String get plPaymentRoundOff => 'Redondeo de pagos (Neto)';

  @override
  String get plDeductionsExpenses => 'Deducciones y gastos';

  @override
  String get plDiscountsGiven => 'Descuentos otorgados';

  @override
  String get plBadDebtWrittenOff => 'Deudas incobrables';

  @override
  String get plVendorEquipmentHire => 'Alquiler a proveedores';

  @override
  String get plOperationalExpenses => 'Gastos operativos';

  @override
  String get plNetProfitLoss => 'UTILIDAD / PÉRDIDA NETA';

  @override
  String get sectionAppearance => 'APARIENCIA';

  @override
  String get sectionBusiness => 'NEGOCIO';

  @override
  String get sectionDashboard => 'PANEL';

  @override
  String get sectionNotifications => 'NOTIFICACIONES';

  @override
  String get sectionScheduledDigests => 'RESÚMENES PROGRAMADOS';

  @override
  String get sectionRegional => 'REGIONAL';

  @override
  String get sectionAbout => 'ACERCA DE';

  @override
  String get themeLabel => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get uiDensityLabel => 'Densidad de interfaz';

  @override
  String get fontSizeLabel => 'Tamaño de fuente';

  @override
  String get fontStyleLabel => 'Estilo de fuente';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String get languageFollowsAndroid =>
      'Usa el idioma de tu dispositivo Android';

  @override
  String get numberFormatLabel => 'Formato de número';

  @override
  String get dateFormatLabel => 'Formato de fecha';

  @override
  String get timeFormatLabel => 'Formato de hora';

  @override
  String get privacyTermsLabel => 'Privacidad y términos';

  @override
  String get tellAFriendLabel => 'Recomendar a un amigo';

  @override
  String get tellAFriendSubtitle => 'Comparte la app con otros';

  @override
  String get closeLabel => 'Cerrar';

  @override
  String get settRegionCurrencyBank => 'Región, moneda y banco';

  @override
  String get settOpenRentalAlert => 'Alerta de alquiler abierto';

  @override
  String get settPaymentTolerance => 'Tolerancia de pago (Redondeo)';

  @override
  String get settCustomerAutoId => 'ID automático de cliente';

  @override
  String get settSupplierAutoId => 'ID automático de proveedor';

  @override
  String get settProformaSignatures => 'Firmas en proforma';

  @override
  String get settInvoiceSignatures => 'Firmas en factura';

  @override
  String get settLogoOnThermal => 'Logo en ticket 57mm';

  @override
  String get settAllowInvoiceEditing => 'Permitir editar facturas';

  @override
  String get settTopCustomersByRevenue => 'Principales clientes por ingresos';

  @override
  String get settPaymentHistoryTimeStamp => 'Hora en historial de pagos';

  @override
  String get settOverdueAlert => 'Alerta de vencimiento';

  @override
  String get settPendingPaymentReminder => 'Recordatorio de pagos pendientes';

  @override
  String get settDailySummary => 'Resumen diario';

  @override
  String get settCheckForUpdates => 'Buscar actualizaciones';

  @override
  String get settTapToExpand => 'Tocar para expandir desglose';

  @override
  String get biBusinessLogo => 'Logo del negocio';

  @override
  String get biUploadLogo => 'Subir logo';

  @override
  String get biChange => 'Cambiar';

  @override
  String get biRemove => 'Eliminar';

  @override
  String get biAccountDocs => 'Documentos y certificados';

  @override
  String get biAttachDoc => 'Adjuntar documento';

  @override
  String get biBusinessName => 'Nombre del negocio *';

  @override
  String get biPrimaryPhone => 'Teléfono principal';

  @override
  String get biAlternatePhone => 'Teléfono alternativo';

  @override
  String get biEmailAddress => 'Correo electrónico';

  @override
  String get biAddress => 'Dirección';

  @override
  String get biRegionCurrencyHeader => 'Región y moneda (por negocio)';

  @override
  String get biCountryRegion => 'País / Región';

  @override
  String get searchCustomers => 'Buscar clientes...';

  @override
  String get searchSuppliers => 'Buscar proveedores...';

  @override
  String get searchActivePos => 'Buscar OC activas, alquileres, proveedores...';

  @override
  String get searchVendorBills => 'Buscar facturas de proveedor...';

  @override
  String get menuNewOrder => 'Nuevo pedido';

  @override
  String get menuNewPo => 'Nueva OC';

  @override
  String get menuStatementHistory => 'Estado / Historial';

  @override
  String get menuCall => 'Llamar';

  @override
  String get menuEdit => 'Editar';

  @override
  String get menuDocuments => 'Documentos';

  @override
  String get menuFlagBlacklist => 'Marcar / Lista negra';

  @override
  String get menuRemoveFlag => 'Quitar marca';

  @override
  String get menuSharePdf => 'Compartir PDF';

  @override
  String get menuAttachProof => 'Adjuntar comprobante';

  @override
  String get menuOpenPaymentLedger => 'Abrir en libro de pagos';

  @override
  String get menuCustomerProfile => 'Perfil de cliente';

  @override
  String get menuSupplierProfile => 'Perfil de proveedor';

  @override
  String get filterEntries => 'Filtrar movimientos';

  @override
  String get filterReset => 'Restablecer';

  @override
  String get filterEntryType => 'Tipo de movimiento';

  @override
  String get filterAccount => 'Cuenta';

  @override
  String get filterDateRange => 'Rango de fechas';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterExpenses => 'Gastos';

  @override
  String get filterRevenues => 'Ingresos';

  @override
  String get filterTransfers => 'Transferencias';

  @override
  String get filterCash => 'Efectivo';

  @override
  String get filterBank => 'Banco';

  @override
  String get filterAllTime => 'Todo';

  @override
  String get filterThisMonth => 'Este mes';

  @override
  String get filterLastMonth => 'Mes pasado';

  @override
  String get filterThisFy => 'Este ejercicio';

  @override
  String get filterCustom => 'Personalizado';

  @override
  String get filterCategory => 'Categoría';

  @override
  String get filterVendorSource => 'Proveedor / Origen';

  @override
  String get filterApply => 'Aplicar filtros';

  @override
  String get menuViewLedger => 'Ver libro';

  @override
  String get menuAttachments => 'Adjuntos';

  @override
  String get menuEditPo => 'Editar OC';

  @override
  String get menuEditHireIn => 'Editar alquiler';

  @override
  String get menuPoPdf => 'PDF de OC';

  @override
  String get menuVendorBillPdf => 'PDF de factura';

  @override
  String get menuHireInPdf => 'PDF de alquiler';

  @override
  String get menuRentalBillPdf => 'PDF factura alquiler';

  @override
  String get menuProformaPdf => 'PDF proforma';

  @override
  String get menuSalesOrderPdf => 'PDF pedido de venta';

  @override
  String get menuInvoicePdf => 'PDF de factura';

  @override
  String get menuCancelOrder => 'Cancelar pedido';

  @override
  String get menuCancelInvoice => 'Cancelar factura';

  @override
  String get menuCancelSale => 'Cancelar venta';

  @override
  String get menuCancelSalesOrder => 'Cancelar pedido venta';

  @override
  String get menuCancelPo => 'Cancelar OC';

  @override
  String get menuCancelHireIn => 'Cancelar alquiler';

  @override
  String get finBreakdown => 'Desglose';

  @override
  String get finBreakdownUpper => 'DESGLOSE';

  @override
  String get finTapToHide => 'Tocar para ocultar';

  @override
  String get finNote => 'Nota';

  @override
  String get finTotal => 'Total';

  @override
  String get finPaid => 'Pagado';

  @override
  String get finOrderTotal => 'Total del pedido:';

  @override
  String get finEstimatedTotal => 'Total estimado:';

  @override
  String get finEstimatedHire => 'Alquiler estimado:';

  @override
  String get finIncludesTax => 'Incluye impuesto:';

  @override
  String get finIncludesEstTax => 'Incl. impuesto est.:';

  @override
  String get finItemsSubtotal => 'Subtotal artículos:';

  @override
  String get finHireSubtotal => 'Subtotal alquiler:';

  @override
  String get finTotalBilled => 'Total facturado:';

  @override
  String get finPenalty => 'Penalización:';

  @override
  String get finTotalTax => 'Impuesto total:';

  @override
  String get finDeductionDiscount => 'Deducción / Descuento:';

  @override
  String get finShortAdj => 'Ajuste menor:';

  @override
  String get finOverAdj => 'Ajuste mayor:';

  @override
  String get finWrittenOff => 'Incobrable:';

  @override
  String get finAdvanceSecurity => 'Anticipo / Garantía:';

  @override
  String get finAdvSecurity => 'Ant./Garantía:';

  @override
  String get finAdvancePaid => 'Anticipo / Pagado:';

  @override
  String get finPaidAtSale => 'Pagado en venta:';

  @override
  String get finPayments => 'Pago(s):';

  @override
  String get finRefunds => 'Reembolso(s):';

  @override
  String get finRefundsRcvd => 'Reembolso(s) rec.:';

  @override
  String get finRefundIssued => 'Reembolso emitido:';

  @override
  String get finCurrentBalance => 'Saldo actual:';

  @override
  String get finFinalBalance => 'Saldo final:';

  @override
  String get finBalanceCleared => 'Liquidado: Saldo en cero';

  @override
  String get finRefundPending => 'Reembolso pendiente:';

  @override
  String get finVoidedCancelled => 'ANULADO / CANCELADO';

  @override
  String get tagSale => 'VENTA';

  @override
  String get tagRental => 'ALQUILER';

  @override
  String get tagBuy => 'COMPRA';

  @override
  String get tagHireIn => 'ALQ. PROV.';

  @override
  String get tagCancelled => 'CANCELADO';

  @override
  String get tagBadDebt => 'INCOBRABLE';

  @override
  String get tagPaid => 'PAGADO';

  @override
  String get tagRefundDue => 'REEMB. PEND.';

  @override
  String get tagReceivable => 'POR COBRAR';

  @override
  String get tagPayable => 'POR PAGAR';

  @override
  String get actionDeliver => 'Entregar';

  @override
  String get actionReturn => 'Devolver';

  @override
  String get labelSaleDate => 'Fecha venta:';

  @override
  String get labelOrderDate => 'Fecha pedido:';

  @override
  String get labelCheckout => 'Salida:';

  @override
  String get labelDelivery => 'Entrega:';

  @override
  String get labelDue => 'Vence:';

  @override
  String get searchItems => 'Buscar artículos...';

  @override
  String get invEmpty => 'No se encontraron artículos.\\nToca + para agregar.';

  @override
  String get invFree => 'Libre';

  @override
  String get invOut => 'Fuera';

  @override
  String get invTotal => 'Total';

  @override
  String get invLost => 'Perdido';

  @override
  String get invRentLabel => 'Alquiler';

  @override
  String get invSaleLabel => 'Venta';

  @override
  String get invTaxLabel => 'Imp.';

  @override
  String get invMonthlyBilling => 'Cobro mensual';

  @override
  String get invActiveRenters => 'Inquilinos activos';

  @override
  String get invEditDetails => 'Editar detalles';

  @override
  String get invLogRepair => 'Registrar reparación';

  @override
  String get invRepairHistory => 'Historial de reparaciones';

  @override
  String get invAddItem => 'Agregar artículo';

  @override
  String get activeOrdersTitle => 'Pedidos y alquileres activos';

  @override
  String get searchActiveOrders => 'Buscar alquileres y pedidos activos...';

  @override
  String get activeOrdersEmpty =>
      'Sin alquileres activos ni entregas pendientes.';

  @override
  String get searchHistory => 'Buscar en historial...';

  @override
  String get historyEmpty => 'Aún no hay historial completo.';

  @override
  String get drawerSandboxMode => 'Modo prueba  •  Cambiar cuenta';

  @override
  String get drawerAdminMode => 'Admin  •  Cambiar cuenta';

  @override
  String get mediaCheckTitle => 'Verificación de archivos';

  @override
  String get mediaCheckTotalLinks => 'Enlaces totales en BD:';

  @override
  String get mediaCheckVerified => 'Verificados (SHA-256 OK):';

  @override
  String get mediaCheckMissing => 'Archivos faltantes:';

  @override
  String get mediaCheckCorrupted => 'Dañados / Sin coincidencia:';

  @override
  String get mediaCheckRecovered => 'Huérfanos recuperados:';

  @override
  String get acctSwitchTitle => 'Cambiar cuenta de negocio';

  @override
  String get acctSwitchHint =>
      'Toca una cuenta para cargar sus libros. Mantén presionada otra para eliminarla.';

  @override
  String get acctActive => 'Activa';

  @override
  String get acctDemoSubtitleActive => 'Activa (entorno aislado)';

  @override
  String get acctDemoSubtitleIdle =>
      'Explora todas las funciones con datos de ejemplo';

  @override
  String get acctAddNew => 'Agregar nuevo negocio';

  @override
  String get acctResetDemo => 'Restablecer datos demo';

  @override
  String get biIntroCaption =>
      'Esta información aparece en tus facturas, presupuestos y libros.';

  @override
  String get biLogoCaption =>
      'Se muestra en el menú lateral, proformas y facturas finales.';

  @override
  String get biDocsCaption =>
      'Certificados, declaraciones fiscales, cartas bancarias o QR (verificado SHA-256).';

  @override
  String get biRegionCaption =>
      'Define códigos bancarios, impuestos y opciones de pago para esta cuenta.';

  @override
  String get biCurrencySymbolLabel => 'Símbolo de moneda:';

  @override
  String get biCustomCurrencyLabel =>
      'Símbolo personalizado (máx. 4 caracteres)';

  @override
  String get biFiscalTaxSetup => 'Configuración fiscal y de impuestos';

  @override
  String get biFyStartMonth => 'Mes de inicio del ejercicio';

  @override
  String get biFyCaption =>
      'Las proformas y facturas usarán esto para numerar (ej., INV-2025-1).';

  @override
  String get biTaxProfile => 'Perfil fiscal';

  @override
  String get biTaxType => 'Tipo de impuesto';

  @override
  String get biTaxMode => 'Modo de impuesto';

  @override
  String get biTaxExclusive => 'Exclusivo';

  @override
  String get biTaxInclusive => 'Inclusivo';

  @override
  String get biNoTaxApplied =>
      'No se aplicará impuesto en los totales de facturas.';

  @override
  String get biOpeningBalances => 'Saldos iniciales (Efectivo y Banco)';

  @override
  String get biOpeningBalancesCaption =>
      'Saldos iniciales opcionales. Los totales cuentan pagos, gastos, ingresos y transferencias desde la fecha elegida.';

  @override
  String get biOpeningCash => 'Efectivo inicial';

  @override
  String get biOpeningBank => 'Banco inicial';

  @override
  String get biAsOfDateAllHistory =>
      'Fecha de corte: Todo el historial (tocar)';

  @override
  String get biAsOfDatePrefix => 'Fecha de corte:';

  @override
  String get biBankPaymentDetails => 'Datos bancarios y de pago (Facturas)';

  @override
  String get biSaveBusinessInfo => 'Guardar datos del negocio';

  @override
  String get biSavedToast => 'Datos del negocio guardados';

  @override
  String get cndnDebitNotesTitle => 'Notas de débito (A/P)';

  @override
  String get cndnCreditNotesTitle => 'Notas de crédito (A/R)';

  @override
  String get cndnNewVendorDebit => 'Nuevo débito proveedor';

  @override
  String get cndnNewCustomerCredit => 'Nuevo crédito cliente';

  @override
  String get cndnDebitNote => 'Nota de débito';

  @override
  String get cndnCreditNote => 'Nota de crédito';

  @override
  String get cndnDeductionClaim => 'Reclamo de deducción';

  @override
  String get cndnTabPending => 'Pendientes';

  @override
  String get cndnTabIssued => 'Emitidas';

  @override
  String get cndnTabVoidRej => 'Anul./Rech.';

  @override
  String get taxReportTitle => 'Informe de impuestos (Débito − Crédito)';

  @override
  String get taxOutputBase => 'Base imponible salida (Alquileres)';

  @override
  String get taxOutputCollected => 'Impuesto cobrado (Salida)';

  @override
  String get taxInputBase => 'Base imponible entrada (OCs)';

  @override
  String get taxInputCredit => 'Crédito fiscal (OCs)';

  @override
  String get taxNetPayable => 'IMPUESTO NETO A PAGAR';

  @override
  String get taxNetCredit => 'CRÉDITO FISCAL NETO';

  @override
  String get taxOutputBySlab => 'Impuesto de salida por tasa';

  @override
  String get taxInputBySlab => 'Crédito fiscal por tasa';

  @override
  String get acctCannotDeleteTitle => 'No se puede eliminar la cuenta';

  @override
  String acctCannotDeleteActive(Object name) {
    return 'Cambia a otra cuenta de negocio antes de eliminar \"$name\".';
  }

  @override
  String get acctCannotDeleteLast =>
      'Debe permanecer al menos una cuenta de negocio personal.';

  @override
  String get acctDeleteConfirmTitle => 'Eliminar cuenta de negocio';

  @override
  String acctDeleteConfirmMsg(Object name) {
    return '¿Eliminar permanentemente \"$name\" y todo su inventario local, pedidos, facturas, libros y adjuntos? Esto no se puede deshacer.';
  }

  @override
  String acctDeletedToast(Object name) {
    return '\"$name\" eliminada';
  }

  @override
  String get acctDemoName => 'NEGOCIO DEMO';

  @override
  String get acctSandboxTag => 'ENTORNO PRUEBA';

  @override
  String get acctResetDemoConfirmMsg =>
      '¿Restablecer Negocio Demo a sus datos de ejemplo originales? Tus cuentas personales no se verán afectadas.';

  @override
  String get acctNewBusinessPromptTitle => 'Nombre del nuevo negocio';

  @override
  String get acctBusinessNameLabel => 'Nombre del negocio *';

  @override
  String get acctBusinessNameHint => 'ej. Sucursal Sur';

  @override
  String get acctCreateButton => 'Crear';

  @override
  String get acctReservedNameToast =>
      'Ese nombre está reservado para el entorno Demo. Elige otro nombre.';

  @override
  String get acctExistsToast => 'Ya existe una cuenta con ese nombre.';

  @override
  String get invAddItemTitle => 'Agregar material / inventario';

  @override
  String get invEditItemTitle => 'Editar material';

  @override
  String get invNameLabel => 'Nombre del material / artículo *';

  @override
  String get invTotalStockLabel => 'Stock total *';

  @override
  String get invLostDamagedLabel => 'Perdido / Dañado';

  @override
  String get invCategoryLabel => 'Categoría';

  @override
  String get invBillingCycleLabel => 'Ciclo de facturación';

  @override
  String invRateLabel(Object currency) {
    return 'Tarifa de alquiler ($currency)';
  }

  @override
  String invSaleRateLabel(Object currency) {
    return 'Precio de venta ($currency)';
  }

  @override
  String get invTaxPercentLabel => '% Impuesto del artículo';

  @override
  String get invHsnTaxCodeLabel => 'Código HSN / Impuesto';

  @override
  String get invNotesLabel => 'Notas';

  @override
  String get invCapitalAssetTitle =>
      'Contabilidad de activos de capital (Opcional)';

  @override
  String get invCapitalAssetSubtitle =>
      'Precio de compra, vida útil esperada y fecha de depreciación';

  @override
  String invUnitPurchasePriceLabel(Object currency) {
    return 'Precio de compra unitario ($currency)';
  }

  @override
  String get invLifeMonthsLabel => 'Vida útil (Meses)';

  @override
  String get invPurchaseDatePrefix => 'Fecha de compra:';

  @override
  String get invPerDay => 'Por día';

  @override
  String get invPerMonth => 'Por mes';

  @override
  String get invNameRequired => 'El nombre es obligatorio';

  @override
  String get invValidQtyRequired => 'Ingresa una cantidad válida';

  @override
  String get invInvalidVal => 'No válido';

  @override
  String get invLogMaintenanceTitle => 'Registrar mantenimiento';

  @override
  String invRepairCostLabel(Object currency) {
    return 'Costo de reparación ($currency)';
  }

  @override
  String get invMaintenanceNotesLabel => 'Notas de mantenimiento';

  @override
  String invRepairHistoryTitle(Object name) {
    return 'Historial de reparaciones — $name';
  }

  @override
  String get invNoRepairLogs =>
      'No se encontraron registros de reparación para este artículo.';

  @override
  String invHoldersSummary(Object avail, Object rented, Object total) {
    return 'Fuera: $rented  •  Libre: $avail  •  Total: $total';
  }

  @override
  String get invNoHolders => 'Sin inquilinos activos para este artículo.';

  @override
  String get invRenameCategoryTitle => 'Renombrar categoría';

  @override
  String get invCategoryNameLabel => 'Nombre de la categoría';

  @override
  String get invRenameButton => 'Renombrar';

  @override
  String get rentalsFilterAllActive => 'Todos los activos';

  @override
  String get rentalsFilterRentalsOnly => 'Solo alquileres';

  @override
  String get rentalsFilterPendingDelivery => 'Pendientes de entrega';

  @override
  String rentalsScopedBanner(Object label) {
    return 'Mostrando pedido activo para $label';
  }

  @override
  String get rentalsScopedEmpty => 'Este pedido ha sido completado o cerrado.';

  @override
  String get historyFilterAll => 'Todos';

  @override
  String get historyFilterRentalsOnly => 'Solo alquileres';

  @override
  String get historyFilterSalesOnly => 'Solo ventas directas';

  @override
  String get historyFilterSettledClosed => 'Liquidados / Cerrados';

  @override
  String get historyFilterOutstandingOpen => 'Pendientes / Abiertos';

  @override
  String get historyFilterCancelled => 'Cancelados';

  @override
  String historyCancelTitle(Object label) {
    return 'Cancelar $label';
  }

  @override
  String get historyCancelDirectSaleMsg =>
      '¿Estás seguro de que deseas cancelar esta venta directa? El stock vendido se restaurará al inventario.';

  @override
  String get historyCancelInvoiceMsg =>
      '¿Estás seguro de que deseas cancelar esta factura? Se marcará como CANCELADA.';

  @override
  String historyCancelSuccessToast(Object label) {
    return '$label cancelado correctamente.';
  }

  @override
  String get partiesFilterAll => 'Todos';

  @override
  String get partiesFilterWithBalance => 'Con saldo';

  @override
  String get partiesFilterBlacklisted => 'En lista negra';

  @override
  String get partiesAddCustomer => 'Agregar cliente';

  @override
  String get partiesAddSupplier => 'Agregar proveedor';

  @override
  String get partiesEditCustomer => 'Editar cliente';

  @override
  String get partiesEditSupplier => 'Editar proveedor';

  @override
  String get partiesNameLabel => 'Nombre de negocio / cliente *';

  @override
  String get partiesPrimaryPhoneLabel => 'Teléfono principal *';

  @override
  String get partiesAltPhoneLabel => 'Teléfono secundario';

  @override
  String get partiesEmailLabel => 'Correo electrónico';

  @override
  String get partiesBillingAddressLabel => 'Dirección de facturación';

  @override
  String get partiesTaxRegNoLabel => 'NIF / RUC / RUT / CUIT';

  @override
  String get partiesPaymentTermsLabel => 'Términos de pago';

  @override
  String partiesCreditLimitLabel(Object currency) {
    return 'Límite de crédito ($currency)';
  }

  @override
  String get partiesBlacklistFlagLabel => 'Marca de lista negra / alto riesgo';

  @override
  String partiesCopyNoTooltip(Object partyType) {
    return 'Toca para copiar el N.º de $partyType';
  }

  @override
  String partiesSince(Object date) {
    return 'Desde $date';
  }

  @override
  String partiesPayableTag(Object amount) {
    return 'Por pagar $amount';
  }

  @override
  String partiesOwesTag(Object amount) {
    return 'Debe $amount';
  }

  @override
  String get partiesNoCustomers => 'Aún no hay clientes.';

  @override
  String get partiesNoSuppliers => 'Aún no hay proveedores.';

  @override
  String get partiesFlagTitle => 'Lista negra';

  @override
  String get partiesRemoveFlagTitle => 'Quitar marca';

  @override
  String partiesFlagMsg(Object name) {
    return '¿Marcar a $name en lista negra / alto riesgo?';
  }

  @override
  String partiesRemoveFlagMsg(Object name) {
    return '¿Quitar marca de lista negra a $name?';
  }

  @override
  String get partiesFlagButton => 'Marcar';

  @override
  String get partiesRemoveButton => 'Quitar';

  @override
  String get profileLifetimeBilled => 'Total facturado';

  @override
  String get profileLifetimePaid => 'Total pagado';

  @override
  String get profileOwedBalance => 'Saldo adeudado';

  @override
  String get profileRefundBalance => 'Saldo a favor';

  @override
  String get profileTabOrders => 'Pedidos';

  @override
  String get profileTabLedger => 'Pagos / Libro';

  @override
  String get profileTabItemsOut => 'En alquiler';

  @override
  String get profileBankSectionTitle => 'Datos bancarios y de pago';

  @override
  String get profileBankName => 'Banco';

  @override
  String get profileAccountName => 'Titular de la cuenta';

  @override
  String get profileAccountNo => 'N.º de cuenta / IBAN';

  @override
  String get profileBankCode => 'Código bancario / CBU';

  @override
  String get orderSectionCustomerDetails => 'Detalles del cliente';

  @override
  String get orderSectionSupplierDetails => 'Detalles del proveedor';

  @override
  String get orderSectionSelectItemsSell => 'Seleccionar artículos para vender';

  @override
  String get orderSectionSelectEquipment => 'Seleccionar equipo';

  @override
  String get orderSectionSelectMaterials => 'Seleccionar materiales';

  @override
  String get orderSectionOrderDetails => 'Detalles del pedido';

  @override
  String get orderTitleCreateRental => 'Crear pedido de alquiler';

  @override
  String get orderTitleCreateSales => 'Crear pedido de venta';

  @override
  String get orderTitleCreatePurchase => 'Crear orden de compra';

  @override
  String get orderTitleCreateHireIn => 'Crear subalquiler';

  @override
  String get orderLabelCustomer => 'Cliente';

  @override
  String get orderLabelSupplier => 'Proveedor';

  @override
  String get orderLabelOrderDate => 'Fecha del pedido';

  @override
  String get orderLabelCheckoutDate => 'Fecha de salida';

  @override
  String orderLabelAdvancePaid(Object currency) {
    return 'Anticipo / Pagado ($currency)';
  }

  @override
  String orderLabelAdvance(Object currency) {
    return 'Anticipo ($currency)';
  }

  @override
  String get orderLabelMethod => 'Método de pago';

  @override
  String get orderLabelOrderNoAuto => 'N.º de pedido (Auto)';

  @override
  String get orderLabelPoNoAuto => 'N.º de OC (Auto)';

  @override
  String get orderLabelCustPoRef => 'OC cliente / Ref';

  @override
  String get orderLabelSupplierPoRef => 'Ref proveedor';

  @override
  String get orderLabelDeliveryDateOpt => 'Fecha de entrega (Opc.)';

  @override
  String get orderLabelReturnDateOpt => 'Fecha de devolución (Opc.)';

  @override
  String get orderLabelExpectedDeliveryOpt => 'Entrega esperada (Opc.)';

  @override
  String get orderLabelNotes => 'Notas del pedido';

  @override
  String get orderLabelAttachDocPhoto => 'Adjuntar doc / foto';

  @override
  String orderLabelPrice(Object currency) {
    return 'Precio ($currency)';
  }

  @override
  String orderLabelRate(Object currency) {
    return 'Tarifa ($currency)';
  }

  @override
  String orderLabelUnitCost(Object currency) {
    return 'Costo unitario ($currency)';
  }

  @override
  String get orderTaxableBase => 'Base imponible:';

  @override
  String get orderItemsSubtotal => 'Subtotal artículos:';

  @override
  String orderEstBase(Object period) {
    return 'Base estimada ($period):';
  }

  @override
  String orderEstSubtotal(Object period) {
    return 'Subtotal estimado ($period):';
  }

  @override
  String get orderMonthlySubtotal => 'Subtotal mensual:';

  @override
  String get orderDailySubtotal => 'Subtotal diario:';

  @override
  String get orderGrandTotal => 'TOTAL GENERAL';

  @override
  String get orderEstOrderTotal => 'TOTAL ESTIMADO DEL PEDIDO';

  @override
  String get orderOpenEndedEstimate => 'ESTIMACIÓN ABIERTA';

  @override
  String get orderEstMonthlyRate => 'TARIFA MENSUAL ESTIMADA';

  @override
  String get orderEstDailyRate => 'TARIFA DIARIA ESTIMADA';

  @override
  String get orderSaveSales => 'Guardar pedido de venta';

  @override
  String get orderSaveRental => 'Guardar pedido de alquiler';

  @override
  String get orderSavePurchase => 'Guardar orden de compra';

  @override
  String get orderSaveHireIn => 'Guardar subalquiler';

  @override
  String get orderSelectCustomerToast => 'Por favor selecciona un cliente.';

  @override
  String get orderSelectSupplierToast => 'Por favor selecciona un proveedor.';

  @override
  String get orderAddOneItemToast => 'Agrega al menos un artículo.';

  @override
  String get orderAddOneValidLineToast =>
      'Por favor agrega al menos una línea válida.';

  @override
  String get poEmptyScoped => 'Orden de compra recibida o ya no pendiente.';

  @override
  String get poEmptyActive =>
      'Sin órdenes de compra ni subalquileres pendientes.\\nToca + para crear una.';

  @override
  String get poEmptyBills => 'Aún no hay facturas de proveedor registradas.';

  @override
  String get poTooltipNewOrder => 'Nueva orden de compra';

  @override
  String get poFilterAllPos => 'Todas las OCs';

  @override
  String get poFilterPurchaseOrders => 'Órdenes de compra';

  @override
  String get poFilterVendorRentals => 'Subalquileres';

  @override
  String get poFilterAwaitingReceipt => 'Esperando recepción';

  @override
  String get poFilterCancelled => 'Canceladas';

  @override
  String get poFilterAllBills => 'Todas las facturas';

  @override
  String get poFilterPurchaseBills => 'Facturas de compra';

  @override
  String get poFilterRentalBills => 'Facturas de alquiler';

  @override
  String get poFilterSettledPaid => 'Pagadas';

  @override
  String get poFilterUnsettledDue => 'Pendientes';

  @override
  String get bulkPayTitle => 'Pago masivo — Seleccionar proveedor';

  @override
  String get bulkSettleTitle => 'Liquidación masiva — Seleccionar cliente';

  @override
  String get bulkNoOpenVendorPayables =>
      'Sin cuentas por pagar pendientes para liquidación masiva.';

  @override
  String get bulkNoOpenCustomerReceivables =>
      'Sin cuentas por cobrar pendientes para liquidación masiva.';

  @override
  String get settleRecordPaymentDiscount => 'Registrar pago / descuento';

  @override
  String get settleRecordSupplierPayment => 'Registrar pago a proveedor';

  @override
  String get settleRecordRefund => 'Registrar reembolso';

  @override
  String get settleDateLabel => 'Fecha de pago';

  @override
  String settleAmountLabel(Object currency) {
    return 'Monto del pago ($currency)';
  }

  @override
  String get settleModeLabel => 'Modo de pago';

  @override
  String get settleAccountLabel => 'Cuenta';

  @override
  String get settleRefLabel => 'Ref / N.º cheque';

  @override
  String get settleDiscountWriteOff => 'Descuento / Condonación';

  @override
  String get settleNotesLabel => 'Notas';

  @override
  String get settleFullSelected => 'Total seleccionado';

  @override
  String get settleHalfSelected => '50%';

  @override
  String get settleRoundCash => 'Redondear efectivo';

  @override
  String get settleWriteOffBadDebt => 'Condonar deuda incobrable';

  @override
  String get cndnFilterAllStatuses => 'Todos los estados';

  @override
  String get cndnFilterOpenDebitOnly => 'Solo débitos abiertos';

  @override
  String get cndnFilterOpenCreditOnly => 'Solo créditos abiertos';

  @override
  String get cndnFilterFullyAppliedOnly => 'Totalmente aplicados';

  @override
  String get cndnSortNewestFirst => 'Fecha: Más recientes primero';

  @override
  String get cndnSortOldestFirst => 'Fecha: Más antiguas primero';

  @override
  String get cndnSortHighToLow => 'Monto: Mayor a Menor';

  @override
  String get cndnSortLowToHigh => 'Monto: Menor a Mayor';

  @override
  String get cndnSortPartyName => 'Nombre';

  @override
  String get cndnEmptyDebit => 'Sin notas de débito en esta pestaña.';

  @override
  String get cndnEmptyCredit => 'Sin notas de crédito en esta pestaña.';

  @override
  String get cndnLabelVendor => 'Proveedor';

  @override
  String get cndnLabelCustomer => 'Cliente';

  @override
  String get cndnLabelDebitNoteDate => 'Fecha nota de débito';

  @override
  String get cndnLabelCreditNoteDate => 'Fecha nota de crédito';

  @override
  String get cndnLabelDebitNoteNoAuto => 'N.º nota débito (Auto)';

  @override
  String get cndnLabelCreditNoteNoAuto => 'N.º nota crédito (Auto)';

  @override
  String get cndnLabelSupplierCnRef => 'NC proveedor / Ref';

  @override
  String get cndnLabelCustomerDnRef => 'ND cliente / Ref';

  @override
  String get cndnLabelSourceBill => 'Factura de proveedor origen *';

  @override
  String get cndnLabelSourceInvoice => 'Factura de origen *';

  @override
  String get cndnLabelAttachDnProof => 'Adjuntar ND / Comprobante';

  @override
  String get cndnLabelAttachCustomerDnProof =>
      'Adjuntar comprobante del cliente';

  @override
  String get cndnLabelItemDesc => 'Artículo / Descripción';

  @override
  String get cndnLabelQty => 'Cant.';

  @override
  String cndnLabelCost(Object currency) {
    return 'Costo ($currency)';
  }

  @override
  String cndnLabelRate(Object currency) {
    return 'Tarifa ($currency)';
  }

  @override
  String get cndnLabelTaxRate => '% Impuesto';

  @override
  String get cndnLabelSubtotal => 'Subtotal:';

  @override
  String get cndnLabelTaxIncl => 'Impuesto (incl.):';

  @override
  String get cndnLabelTaxAdj => 'Ajuste de impuesto:';

  @override
  String get cndnLabelNonTax => 'Sin impuesto:';

  @override
  String get cndnLabelClaimTotal => 'Total reclamo:';

  @override
  String get cndnLabelDebitNoteTotal => 'Total nota débito:';

  @override
  String get cndnLabelCreditNoteTotal => 'Total nota crédito:';

  @override
  String get cndnSaveClaim => 'Guardar reclamo de deducción';

  @override
  String get cndnIssueDebitNote => 'Emitir nota de débito (Abierta)';

  @override
  String get cndnIssueCreditNote => 'Emitir nota de crédito (Abierta)';

  @override
  String get cndnClaimSavedToast => 'Reclamo guardado (pendiente de revisión).';

  @override
  String get cndnDebitIssuedToast =>
      'Nota de débito emitida (abierta). Aplícala en Liquidación masiva.';

  @override
  String get cndnCreditIssuedToast =>
      'Nota de crédito emitida (abierta). Aplícala en Liquidación masiva.';

  @override
  String get cndnSelectSourceBillToast =>
      'Primero selecciona una factura de proveedor de origen.';

  @override
  String get cndnSelectSourceInvoiceToast =>
      'Primero selecciona una factura de origen.';

  @override
  String get cndnAddOneItemToast => 'Agrega al menos una línea con monto > 0.';

  @override
  String get cndnApproveDnTitle => 'Aprobar reclamo → Emitir ND';

  @override
  String get cndnApproveCnTitle => 'Aprobar reclamo → Emitir NC';

  @override
  String get cndnRecordSupplierRefundTitle =>
      'Registrar reembolso del proveedor';

  @override
  String get cndnRefundCreditTitle => 'Reembolsar crédito disponible';

  @override
  String cndnClaimedLabel(Object amount) {
    return 'Reclamado: $amount (ingresa un monto menor para aprobación parcial).';
  }

  @override
  String cndnApprovedAmountLabel(Object currency) {
    return 'Monto aprobado ($currency) *';
  }

  @override
  String get cndnApprovalNoteLabel => 'Nota de aprobación (Opc.)';

  @override
  String get docFilterAllOrders => 'Todos los pedidos';

  @override
  String get docFilterInvoicesOnly => 'Solo facturas';

  @override
  String get docFilterProformasSales => 'Proformas / Ventas';

  @override
  String get docFilterVoidedCancelled => 'Anulados / Cancelados';

  @override
  String get docFilterAllInvoices => 'Todas las facturas';

  @override
  String get docFilterSettledPaid => 'Pagadas';

  @override
  String get docFilterUnsettledDue => 'Pendientes';

  @override
  String get docFilterAllPos => 'Todas las OCs';

  @override
  String get docFilterPendingReceipt => 'Pendientes de recepción';

  @override
  String get docFilterAllBills => 'Todas las facturas';

  @override
  String get docEmptyProformas =>
      'No se encontraron proformas ni pedidos de venta.';

  @override
  String get docEmptyInvoices => 'No se encontraron facturas finales.';

  @override
  String get docEmptyPos => 'No se encontraron órdenes de compra.';

  @override
  String get docEmptyBills => 'No se encontraron facturas de proveedor.';

  @override
  String get expFilterTitle => 'Filtrar entradas';

  @override
  String get expFilterType => 'Tipo de entrada';

  @override
  String get expFilterAccount => 'Cuenta';

  @override
  String get expFilterDateRange => 'Rango de fechas';

  @override
  String get expFilterCategory => 'Categoría';

  @override
  String get expFilterVendor => 'Proveedor / Fuente';

  @override
  String get expFilterLogTitle => 'Registrar movimiento';

  @override
  String get expFilterEditTitle => 'Editar movimiento';

  @override
  String get expTypeExpense => 'Gasto';

  @override
  String get expTypeRevenue => 'Ingreso';

  @override
  String get expTypeTransfer => 'Transferencia';

  @override
  String expLabelAmount(Object currency) {
    return 'Monto ($currency) *';
  }

  @override
  String get expTransferDirection => 'Dirección de transferencia';

  @override
  String get expCashToBank => 'Efectivo → Banco';

  @override
  String get expBankToCash => 'Banco → Efectivo';

  @override
  String get expTransferCaption =>
      'Mueve dinero entre Efectivo y Banco sin afectar Pérdidas y Ganancias.';

  @override
  String expSelectCategoryTitle(Object type) {
    return 'Seleccionar o crear categoría de $type';
  }

  @override
  String get expSelectVendorTitle => 'Seleccionar o agregar proveedor / fuente';

  @override
  String get expAttachProof => 'Adjuntar comprobante / PDF';

  @override
  String get badDebtTitle => 'Pérdidas y deudas incobrables';

  @override
  String get badDebtTabWrittenOff => 'Condonadas';

  @override
  String get badDebtTabRecovered => 'Recuperadas';

  @override
  String get badDebtStatWrittenOff => 'Condonado';

  @override
  String get badDebtStatRecovered => 'Recuperado';

  @override
  String get badDebtStatNetLoss => 'Pérdida neta';

  @override
  String get badDebtStatRemainingLoss => 'Pérdida restante';

  @override
  String get badDebtActionRecover => 'Recuperar fondos';

  @override
  String get badDebtOriginalBill => 'Factura original:';

  @override
  String get badDebtPaidBefore => 'Pagado antes de condonar:';

  @override
  String get badDebtTotalWrittenOff => 'Total condonado:';

  @override
  String get badDebtRecoveredToDate => 'Recuperado a la fecha:';

  @override
  String get badDebtDialogTitle => 'Recuperar deuda incobrable';

  @override
  String get badDebtDialogCaption =>
      'El cliente está realizando un pago de una factura previamente condonada.';

  @override
  String badDebtRemainingWrittenOff(Object amount) {
    return 'Restante condonado: $amount';
  }

  @override
  String badDebtAmountLabel(Object currency) {
    return 'Monto recuperado ($currency)';
  }

  @override
  String get badDebtAttachProof => 'Adjuntar comprobante de pago';

  @override
  String get badDebtSuccessToast => 'Deuda incobrable recuperada con éxito.';

  @override
  String get badDebtReverseTitle => 'Revertir recuperación';

  @override
  String badDebtReverseMsg(Object amount) {
    return '¿Revertir esta recuperación ($amount) y restaurarla al saldo condonado?';
  }

  @override
  String get badDebtReverseButton => 'Revertir';

  @override
  String get pdfSelectPaperFormat => 'Seleccionar formato de papel';

  @override
  String get pdfA4Sheet => 'Hoja A4';

  @override
  String get pdfFullPage => 'Página completa';

  @override
  String get pdf57mmThermal => 'Térmico 57mm';

  @override
  String get pdfPocketReceipt => 'Recibo de bolsillo';

  @override
  String get phoneNoNumbersSaved => 'No hay números de teléfono guardados.';

  @override
  String get phonePrimary => 'Principal';

  @override
  String get phoneAlternate => 'Secundario';

  @override
  String get formRequired => 'Obligatorio';

  @override
  String copyCopiedToast(Object label, Object value) {
    return '$label copiado: $value';
  }

  @override
  String copyCopiedClipboardToast(Object value) {
    return 'Copiado al portapapeles: $value';
  }

  @override
  String get optAll => 'Todos';

  @override
  String get optAllActive => 'Todos los activos';

  @override
  String get optRentalsOnly => 'Solo alquileres';

  @override
  String get optPendingDelivery => 'Entrega pendiente';

  @override
  String get optDirectSalesOnly => 'Solo ventas directas';

  @override
  String get optSettledClosed => 'Liquidado / Cerrado';

  @override
  String get optOutstandingOpen => 'Pendiente / Abierto';

  @override
  String get optCancelled => 'Cancelado';

  @override
  String get optAmountDue => 'Importe adeudado';

  @override
  String get optRefundDue => 'Reembolso pendiente';

  @override
  String get optPayment => 'Pago';

  @override
  String get optRefund => 'Reembolso';

  @override
  String get optRental => 'Alquiler';

  @override
  String get optSale => 'Venta';

  @override
  String get optDateNewest => 'Fecha (más reciente)';

  @override
  String get optDateOldest => 'Fecha (más antigua)';

  @override
  String get optHighestBalance => 'Saldo más alto';

  @override
  String get searchTooltipClear => 'Limpiar';

  @override
  String get searchTooltipFilter => 'Filtrar';

  @override
  String get searchTooltipSort => 'Ordenar por';

  @override
  String get dlgReturnToSupplier => 'Devolver al proveedor';

  @override
  String get dlgSupplierFallback => 'Proveedor';

  @override
  String get dlgHireRefNo => 'Ref. de alquiler';

  @override
  String get dlgSupplierBillNo => 'N.° factura proveedor';

  @override
  String dlgReturnDateLabel(Object date) {
    return 'Fecha devolución: $date';
  }

  @override
  String dlgPenaltyFeeLabel(Object currency) {
    return 'Penalización ($currency)';
  }

  @override
  String dlgDiscountLabel(Object currency) {
    return 'Descuento ($currency)';
  }

  @override
  String get dlgTaxInclLabel => 'Impuesto (incl.):';

  @override
  String get dlgTaxExclLabel => 'Impuesto (excl.):';

  @override
  String get dlgFinalTotalLabel => 'TOTAL FINAL:';

  @override
  String get dlgAdvancePaidLabel => 'Anticipo/Pagado:';

  @override
  String get dlgRefundDueLabel => 'Reembolso pendiente:';

  @override
  String get dlgBalanceDueLabel => 'Saldo pendiente:';

  @override
  String get dlgConfirmSupplierReturn => 'Confirmar devolución';

  @override
  String get dlgPenaltyDiscountInvalidToast =>
      'La penalización y el descuento deben ser números no negativos válidos.';

  @override
  String get dlgSupplierRentalReturnedToast =>
      '¡Alquiler devuelto y factura finalizada!';

  @override
  String dlgReturnFailedToast(Object error) {
    return 'Error al devolver: $error';
  }

  @override
  String get dlgEquipmentReceipt => 'Recepción de equipo';

  @override
  String get dlgFullReceipt => 'Recepción total';

  @override
  String get dlgPartialReceipt => 'Recepción parcial';

  @override
  String get dlgPoNumberLabel => 'N.° de OC';

  @override
  String dlgReceivedDateLabel(Object date) {
    return 'Fecha recepción: $date';
  }

  @override
  String get dlgConfirmFullReceipt => 'Confirmar recepción total';

  @override
  String get dlgConfirmPartialReceipt => 'Confirmar recepción parcial';

  @override
  String get dlgQtyDeductNonNegToast =>
      'Las cantidades y la deducción no pueden ser negativas.';

  @override
  String dlgCannotAcceptRejectOverToast(Object item, Object rem) {
    return 'No se puede aceptar + rechazar > $rem para $item';
  }

  @override
  String get dlgMustAcceptOrRejectDeductToast =>
      'Debe aceptar o rechazar >= 1 artículo para aplicar deducción.';

  @override
  String get dlgEnterAtLeastOneQtyToast =>
      'Ingrese al menos 1 cantidad aceptada o rechazada.';

  @override
  String get dlgReceiptRecordedToast =>
      '¡Recepción registrada! Stock actualizado.';

  @override
  String dlgReceiptFailedToast(Object error) {
    return 'Error en recepción: $error';
  }

  @override
  String get dlgCannotEditCancelledOrder =>
      'No se puede editar un pedido cancelado/anulado.';

  @override
  String get dlgCannotEditIssuedInvoice =>
      'No se puede editar: ya se emitió una factura final. Active \'Permitir edición de facturas\' en Ajustes.';

  @override
  String dlgCannotEditCancelledPo(Object type) {
    return 'No se puede editar un/a $type cancelado/anulado.';
  }

  @override
  String dlgCannotEditFinalizedBill(Object reason) {
    return 'No se puede editar: $reason. Active \'Permitir edición de facturas\' en Ajustes.';
  }

  @override
  String dlgSaveFailedToast(Object error) {
    return 'Error al guardar: $error';
  }

  @override
  String dlgEditingSharedDetails(Object count) {
    return 'Editando detalles compartidos de $count registros.';
  }

  @override
  String get payRecordSupplierRefund => 'Registrar reembolso de proveedor';

  @override
  String get payRecordSupplierPayment => 'Registrar pago a proveedor';

  @override
  String get payRecordRefund => 'Registrar reembolso';

  @override
  String get payRecordPayment => 'Registrar pago';

  @override
  String get payTotalExceedsBalance => 'El total supera el saldo.';

  @override
  String get payEnterValidAmountOrDisc =>
      'Ingrese un importe o descuento válido.';

  @override
  String get payCancelBtn => 'Cancelar';

  @override
  String get paySaveBtn => 'Guardar';

  @override
  String get payTickAtLeastOneDoc =>
      'Marque al menos un documento para liquidar.';

  @override
  String payInvalidAmountForDoc(Object doc) {
    return 'Importe inválido para $doc.';
  }

  @override
  String get payEnterAmountOrCredit =>
      'Ingrese un pago > 0 o seleccione un crédito NC/ND abierto.';

  @override
  String get payExcessRefundDue => 'Excedente (reembolso):';

  @override
  String attSavedVerifiedToast(Object count) {
    return 'Guardados y verificados (SHA-256): $count archivo(s).';
  }

  @override
  String attErrorToast(Object error) {
    return 'Error de adjunto: $error';
  }

  @override
  String attVerifySummaryToast(
      Object corrupted, Object missing, Object recovered, Object verified) {
    return 'Verificados: $verified | Faltantes: $missing | Dañados: $corrupted | Recuperados: $recovered';
  }

  @override
  String get attDeleteTitle => 'Eliminar adjunto';

  @override
  String attDeleteConfirm(Object name) {
    return '¿Eliminar permanentemente \'$name\' de este registro?';
  }

  @override
  String get attDeleteBtn => 'Eliminar';

  @override
  String attRemovedToast(Object name) {
    return 'Se eliminó \'$name\'.';
  }

  @override
  String attDeleteFailedToast(Object error) {
    return 'Error al eliminar: $error';
  }

  @override
  String attCannotOpenToast(Object status) {
    return 'No se puede abrir: estado de integridad $status';
  }

  @override
  String attScopedSubtitle(Object count) {
    return '$count archivo(s)  |  Verificado SHA-256';
  }

  @override
  String get attVerifyRecoverTooltip => 'Verificar y recuperar';

  @override
  String get attAddBtn => 'Añadir';

  @override
  String get attShareTooltip => 'Compartir';

  @override
  String get retDeliverSalesOrder => 'Entregar pedido de venta';

  @override
  String get retEquipmentReturn => 'Devolución de equipo';

  @override
  String get retFullDelivery => 'Entrega total';

  @override
  String get retFullReturn => 'Devolución total';

  @override
  String get retPartialDelivery => 'Entrega parcial';

  @override
  String get retPartialReturn => 'Devolución parcial';

  @override
  String get retInvoiceAutoLabel => 'Factura # (Auto)';

  @override
  String get retCustPoRefLabel => 'OC / Ref. cliente';

  @override
  String retDeliveryDateLabel(Object date) {
    return 'Fecha entrega: $date';
  }

  @override
  String get retPartialDeliveryOk =>
      'Entrega parcial registrada correctamente.';

  @override
  String get retPartialReturnOk =>
      'Devolución parcial registrada correctamente.';

  @override
  String retActionFailed(Object action, Object error) {
    return '$action falló: $error';
  }

  @override
  String get updPlayTitle => 'Actualizaciones vía Google Play';

  @override
  String get updPlayBody =>
      'Esta compilación de Google Play no incluye el actualizador interno. Abra Google Play para buscar e instalar actualizaciones de Rental ERP.';

  @override
  String get updFdroidTitle => 'Actualizaciones vía F-Droid';

  @override
  String get updFdroidBody =>
      'Esta compilación de F-Droid no incluye el actualizador interno. Abra F-Droid para buscar e instalar actualizaciones de Rental ERP.';

  @override
  String get updFdroidSubtitle => 'Actualice Rental ERP desde la app F-Droid';

  @override
  String updAvailableTitle(Object version) {
    return 'Actualización disponible: v$version';
  }

  @override
  String get updLaterBtn => 'Más tarde';

  @override
  String get payWriteOffBadDebt => 'Dar de baja deuda incobrable';

  @override
  String get payCustomerDefaulted => 'El cliente incurrió en impago.';

  @override
  String get paySyncLumpSum => 'Sincronizar suma';

  @override
  String get pickerNoResults => 'Sin resultados.';

  @override
  String get modeDirectSaleTitle => 'Venta directa';

  @override
  String get modeDirectSaleSubtitle =>
      'Vender artículos (reserva stock hasta entrega)';

  @override
  String get modeHireInTitle => 'Alquilar a proveedor';

  @override
  String get modeHireInSubtitle =>
      'Subalquilar equipo temporalmente (controla devolución)';

  @override
  String get ledgerViewPickerTitle => 'Vista de libro mayor';

  @override
  String get ledgerViewHistoryTitle => 'Historial de pagos';

  @override
  String get ledgerViewHistorySubtitle => 'Ver recibos y registros de pagos';

  @override
  String get ledgerViewOutstandingTitle => 'Saldo pendiente';

  @override
  String get ledgerViewOutstandingSubtitle =>
      'Consultar saldo impago y débitos';

  @override
  String get riskProceedAnyway => 'Continuar de todos modos';

  @override
  String get expNoRecordsFound => 'No se encontraron registros.';

  @override
  String get expClearFilters => 'Limpiar filtros';

  @override
  String get cndnAddAnotherItem => 'Añadir otro artículo';

  @override
  String get cndnItemDetailsUnavailable => 'Detalles no disponibles.';

  @override
  String biDefaultTaxRateLabel(Object taxType) {
    return '$taxType pred. %';
  }

  @override
  String get biDefaultTaxRateHelper => 'Si el artículo no tiene % de impuesto';

  @override
  String get invTaxPercentHelper =>
      'Ingrese 0 sin impuesto • Deje vacío para tasa de la empresa';

  @override
  String get modeCustomerOrderTitle => 'Nuevo pedido de cliente';

  @override
  String get modeSupplierOrderTitle => 'Nuevo pedido a proveedor';

  @override
  String get modeArSubtitle => 'Cuentas por cobrar (A/R)';

  @override
  String get modeApSubtitle => 'Cuentas por pagar (A/P)';

  @override
  String get modeRentalOrderTitle => 'Orden de alquiler';

  @override
  String get modeRentalOrderSubtitle =>
      'Alquilar artículos (diario/mensual, controla devolución)';

  @override
  String get modePurchaseOrderTitle => 'Orden de compra';

  @override
  String get modePurchaseOrderSubtitle =>
      'Comprar stock permanentemente (suma al inventario)';

  @override
  String get tabTrialBalance => 'Balance de comprobación';

  @override
  String get tabBalanceSheet => 'Balance general';

  @override
  String get expRevTitle => 'Gastos e ingresos';
}
