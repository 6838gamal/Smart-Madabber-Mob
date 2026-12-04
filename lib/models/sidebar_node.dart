import 'package:flutter/material.dart';
import 'app_screen.dart';   // ✅ AppScreen من مصدره الصحيح

enum SidebarNodeType { group, item }

class SidebarNode {
  final String id;
  final String title;
  final IconData icon;
  final SidebarNodeType type;
  final List<SidebarNode> children;

  /// الشاشة المرتبطة (للعناصر النهائية فقط) — نوع آمن الآن
  final AppScreen? screen;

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
