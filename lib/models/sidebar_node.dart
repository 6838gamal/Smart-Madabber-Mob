import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// AppScreen — الشاشات المتاحة في التطبيق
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

// ═══════════════════════════════════════════════════════════════
// SidebarNode — عقدة في القائمة الجانبية
// ═══════════════════════════════════════════════════════════════
enum SidebarNodeType { group, item }

class SidebarNode {
  final String id;
  final String title;
  final IconData icon;
  final SidebarNodeType type;
  final List<SidebarNode> children;

  /// الشاشة المرتبطة (للعناصر النهائية فقط)
  final dynamic screen; // استخدم dynamic لتجنب circular import مع AppScreen

  /// إن كانت null والعنصر نهائي -> يظهر كـ "قريباً" (disabled)
  final bool enabled;

  const SidebarNode({
    required this.id,
    required this.title,
    required this.icon,
    this.type = SidebarNodeType.item,
    this.children = const [],
    this.screen,
    this.enabled = true,
  });

  bool get isGroup => type == SidebarNodeType.group && children.isNotEmpty;
}
