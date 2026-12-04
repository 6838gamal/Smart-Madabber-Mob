// ═══════════════════════════════════════════════════════════════
// AppScreen — الشاشات المتاحة في التطبيق
// ملف مستقل لكسر الاعتمادية الدائرية بين AppProvider و SidebarNode
// ═══════════════════════════════════════════════════════════════
enum AppScreen {
  // ── أساسية ──────────────────────────────────────────
  dashboard,
  resources,
  transactions,
  insights,
  reports,
  settings,
  help,

  // ── المحاسبة ─────────────────────────────────────────
  chartOfAccounts,
  journalEntryNew,
  journalEntriesList,
  recurringJournals,
  generalLedger,
  trialBalance,
  profitLoss,
  balanceSheet,
  cashFlow,
  costCenters,
  openingBalances,

  // ── المبيعات ─────────────────────────────────────────
  salesInvoiceNew,
  salesInvoicesList,
  salesReturns,
  quotations,
  salesOrders,
  customersList,
  discounts,

  // ── المشتريات ────────────────────────────────────────
  purchaseInvoiceNew,
  purchaseInvoicesList,
  purchaseReturns,
  purchaseOrders,
  suppliersList,

  // ── المخزون ──────────────────────────────────────────
  itemsList,
  itemGroups,
  units,
  warehousesList,
  stockTransfer,
  stockBalance,
  stockAdjustment,
  stockDamage,

  // ── الخزينة والبنوك ──────────────────────────────────
  receiptVouchers,
  paymentVouchers,
  paymentMethods,
  cashboxes,
  bankAccounts,
  chequesIn,
  chequesOut,
  chequesDue,
  bankReconciliation,
}
