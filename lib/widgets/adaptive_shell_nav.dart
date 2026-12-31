//---------------------------------------------------------------------
// Rental ERP — Adaptive Navigation Shell Widgets (Tablet & Desktop)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import 'adaptive_layout.dart';

/// Single-source-of-truth navigation item shared by the Desktop persistent
/// sidebar and Tablet/Mobile drawer menus.
class ShellNavItem {
  final String id;
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final String? shortcut;
  final int badgeCount;
  final VoidCallback onTap;

  const ShellNavItem({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selectedIcon,
    this.shortcut,
    this.badgeCount = 0,
  });
}

/// Section grouping for [AdaptiveDesktopSidebar].
class ShellNavSection {
  final String title;
  final List<ShellNavItem> items;

  const ShellNavSection({
    required this.title,
    required this.items,
  });
}

/// Persistent `248 dp` collapsible left sidebar for Windows / Desktop (`>= 1200 dp`).
/// Strictly uses theme tokens from `Theme.of(context).colorScheme`.
class AdaptiveDesktopSidebar extends StatelessWidget {
  final Widget header;
  final List<ShellNavSection> sections;
  final String activeId;
  final bool isCompact;
  final VoidCallback? onQuickBackup;
  final VoidCallback? onVerifyAttachments;
  final String backupLabel;
  final String verifyLabel;

  const AdaptiveDesktopSidebar({
    super.key,
    required this.header,
    required this.sections,
    required this.activeId,
    required this.isCompact,
    this.onQuickBackup,
    this.onVerifyAttachments,
    this.backupLabel = '.zip Backup',
    this.verifyLabel = 'Verify',
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sidebarBg = cs.surface;

    return SizedBox(
      width: 244,
      child: Material(
        color: sidebarBg,
        child: SafeArea(
          right: false,
          child: Column(
            children: [
              header,
              Expanded(
                child: _OwnedScrollbarListView(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 8 : 10,
                    2,
                    isCompact ? 8 : 10,
                    6,
                  ),
                  children: [
                      for (final sec in sections) ...[
                        Padding(
                          padding: EdgeInsets.fromLTRB(10, isCompact ? 5 : 6, 10, 1),
                          child: Text(
                            sec.title.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                              color: cs.primary,
                            ),
                          ),
                        ),
                        for (final item in sec.items)
                          _SidebarItemTile(
                            item: item,
                            isActive: item.id == activeId,
                            isCompact: isCompact,
                          ),
                      ],
                    ],
                ),
              ),
              if (onQuickBackup != null || onVerifyAttachments != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: cs.outlineVariant)),
                  ),
                  child: Row(
                    children: [
                      if (onQuickBackup != null)
                        Expanded(
                          child: _FooterActionBtn(
                            icon: Icons.download_outlined,
                            label: backupLabel,
                            iconColor: cs.primary,
                            onTap: onQuickBackup!,
                          ),
                        ),
                      if (onQuickBackup != null && onVerifyAttachments != null)
                        const SizedBox(width: 6),
                      if (onVerifyAttachments != null)
                        Expanded(
                          child: _FooterActionBtn(
                            icon: Icons.verified_user_outlined,
                            label: verifyLabel,
                            iconColor: isDark ? const Color(0xFF10B981) : const Color(0xFF059669),
                            onTap: onVerifyAttachments!,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItemTile extends StatelessWidget {
  final ShellNavItem item;
  final bool isActive;
  final bool isCompact;

  const _SidebarItemTile({
    required this.item,
    required this.isActive,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = isActive ? cs.primary : cs.onSurface.withValues(alpha: 0.85);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0.5),
      child: Material(
        color: isActive ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: item.onTap,
          hoverColor: cs.onSurface.withValues(alpha: 0.05),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: isCompact ? 4.0 : 5.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isActive ? cs.primary.withValues(alpha: 0.35) : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isActive ? (item.selectedIcon ?? item.icon) : item.icon,
                  size: isCompact ? 16.5 : 18,
                  color: isActive ? cs.primary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isCompact ? 12.5 : 13,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
                if (item.badgeCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  if (item.shortcut != null) const SizedBox(width: 6),
                ],
                if (item.shortcut != null)
                  Text(
                    item.shortcut!,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontFamily: 'monospace',
                      color: cs.onSurfaceVariant.withValues(alpha: 0.72),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;
  final bool iconOnly;

  const _FooterActionBtn({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.onTap,
    this.iconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final btn = Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.65),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: iconOnly ? 38 : null,
          padding: EdgeInsets.symmetric(horizontal: iconOnly ? 0 : 6, vertical: iconOnly ? 0 : 7),
          alignment: iconOnly ? Alignment.center : null,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: iconOnly
              ? Icon(icon, size: 18, color: iconColor)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 15, color: iconColor),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
    return iconOnly ? Tooltip(message: label, child: btn) : btn;
  }
}

/// Slim `64 dp` icon-only navigation rail for Tablet Portrait (`680–899 dp`) and
/// Tablet Landscape (`900–1199 dp`).
/// Renders every destination from [sections] (same single source of truth as
/// [AdaptiveDesktopSidebar]) with tooltips, group dividers, compact account
/// header, and pinned quick-backup / verify footer buttons.
class AdaptiveTabletRail extends StatelessWidget {
  final Widget? header;
  final List<ShellNavSection> sections;
  final String activeId;
  final VoidCallback? onQuickBackup;
  final VoidCallback? onVerifyAttachments;
  final String backupLabel;
  final String verifyLabel;

  const AdaptiveTabletRail({
    super.key,
    required this.sections,
    required this.activeId,
    this.header,
    this.onQuickBackup,
    this.onVerifyAttachments,
    this.backupLabel = '.zip Backup',
    this.verifyLabel = 'Verify',
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final railBg = cs.surface;
    final verifyColor = isDark ? const Color(0xFF10B981) : const Color(0xFF059669);

    // Avoid duplicating footer buttons inside the scrollable icon list.
    final visibleSections = <List<ShellNavItem>>[];
    for (final sec in sections) {
      final filtered = sec.items.where((it) {
        if (onQuickBackup != null && it.id == 'export_zip') return false;
        if (onVerifyAttachments != null && it.id == 'verify_media') return false;
        return true;
      }).toList();
      if (filtered.isNotEmpty) visibleSections.add(filtered);
    }

    return SizedBox(
      width: 64,
      child: Material(
        color: railBg,
        child: SafeArea(
          right: false,
          child: Column(
            children: [
              if (header != null) header!,
              Expanded(
                child: _OwnedScrollbarListView(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  children: [
                    for (int sIdx = 0; sIdx < visibleSections.length; sIdx++) ...[
                      if (sIdx > 0)
                        Divider(
                          height: 12,
                          thickness: 1,
                          indent: 8,
                          endIndent: 8,
                          color: cs.outlineVariant.withValues(alpha: 0.7),
                        ),
                      for (final item in visibleSections[sIdx])
                        _RailIconTile(
                          item: item,
                          isActive: item.id == activeId,
                        ),
                    ],
                  ],
                ),
              ),
              if (onQuickBackup != null || onVerifyAttachments != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: cs.outlineVariant)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onQuickBackup != null)
                        _FooterActionBtn(
                          icon: Icons.download_outlined,
                          label: backupLabel,
                          iconColor: cs.primary,
                          iconOnly: true,
                          onTap: onQuickBackup!,
                        ),
                      if (onQuickBackup != null && onVerifyAttachments != null)
                        const SizedBox(height: 6),
                      if (onVerifyAttachments != null)
                        _FooterActionBtn(
                          icon: Icons.verified_user_outlined,
                          label: verifyLabel,
                          iconColor: verifyColor,
                          iconOnly: true,
                          onTap: onVerifyAttachments!,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnedScrollbarListView extends StatefulWidget {
  final EdgeInsetsGeometry padding;
  final List<Widget> children;

  const _OwnedScrollbarListView({
    required this.padding,
    required this.children,
  });

  @override
  State<_OwnedScrollbarListView> createState() => _OwnedScrollbarListViewState();
}

class _OwnedScrollbarListViewState extends State<_OwnedScrollbarListView> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      child: ListView(
        controller: _controller,
        padding: widget.padding,
        children: widget.children,
      ),
    );
  }
}

class _RailIconTile extends StatelessWidget {
  final ShellNavItem item;
  final bool isActive;

  const _RailIconTile({
    required this.item,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isShort = AdaptiveLayout.of(context).isShortViewport;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isShort ? 1 : 2),
      child: Tooltip(
        message: item.label,
        waitDuration: const Duration(milliseconds: 350),
        child: Material(
          color: isActive ? cs.primary.withValues(alpha: isDark ? 0.16 : 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: item.onTap,
            hoverColor: cs.onSurface.withValues(alpha: 0.05),
            child: Container(
              height: isShort ? 36 : 44,
              width: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive ? cs.primary.withValues(alpha: 0.38) : Colors.transparent,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(
                    isActive ? (item.selectedIcon ?? item.icon) : item.icon,
                    size: 21,
                    color: isActive ? cs.primary : cs.onSurfaceVariant,
                  ),
                  if (item.badgeCount > 0)
                    Positioned(
                      right: -7,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        constraints: const BoxConstraints(minWidth: 15),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          item.badgeCount > 99 ? '99+' : '${item.badgeCount}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Persistent `48 dp` desktop & tablet top chrome bar shared across every screen.
class AdaptiveDesktopTopBar extends StatelessWidget {
  final String title;
  final String versionLabel;
  final bool showSidebarToggle;
  final bool sidebarOpen;
  final VoidCallback? onToggleSidebar;
  final String? sidebarToggleTooltip;
  final VoidCallback onOpenCommandPalette;
  final bool showCommandPalette;
  final bool? showCommandShortcut;
  final VoidCallback onOpenExports;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onOpenSettings;
  final bool showSandboxBadge;

  const AdaptiveDesktopTopBar({
    super.key,
    this.title = 'Rental ERP',
    required this.versionLabel,
    required this.showSidebarToggle,
    required this.sidebarOpen,
    required this.onOpenCommandPalette,
    required this.onOpenExports,
    required this.isDark,
    required this.onToggleTheme,
    required this.onOpenSettings,
    this.onToggleSidebar,
    this.sidebarToggleTooltip,
    this.showCommandPalette = true,
    this.showCommandShortcut,
    this.showSandboxBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final headerBg = cs.surface;
    final isShort = AdaptiveLayout.of(context).isShortViewport;

    return Container(
      height: isShort ? 40 : 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: headerBg,
        border: Border(bottom: BorderSide(color: cs.outlineVariant, width: 1)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final showBadge = w >= 920;
          final showExportLabel = w >= 820;
          final cmdHint = w >= 900
              ? 'Jump to any screen, report, party, or voucher...'
              : 'Search / jump...';
          final trailingActions = <Widget>[
            if (showExportLabel)
              Material(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onOpenExports,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.file_download_outlined, size: 15, color: cs.primary),
                        const SizedBox(width: 5),
                        const Text(
                          'Export',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              IconButton(
                icon: Icon(Icons.file_download_outlined, size: 19, color: cs.primary),
                tooltip: 'Excel & PDF Reports',
                onPressed: onOpenExports,
                visualDensity: VisualDensity.compact,
              ),
            const SizedBox(width: 2),
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
              ),
              tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
              onPressed: onToggleTheme,
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, size: 18),
              tooltip: 'Settings',
              onPressed: onOpenSettings,
              visualDensity: VisualDensity.compact,
            ),
          ];

          final leftCluster = Row(
            children: [
              if (showSidebarToggle && onToggleSidebar != null)
                IconButton(
                  icon: Icon(
                    sidebarOpen ? Icons.menu_open_rounded : Icons.menu_rounded,
                    size: 20,
                  ),
                  tooltip: sidebarToggleTooltip ?? (sidebarOpen ? 'Hide Sidebar (Ctrl+B)' : 'Show Sidebar (Ctrl+B)'),
                  onPressed: onToggleSidebar,
                  visualDensity: VisualDensity.compact,
                ),
              const SizedBox(width: 4),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  'RE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (showSandboxBadge) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.55)),
                  ),
                  child: const Text(
                    'SANDBOX',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
              if (showBadge) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    versionLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                ),
              ],
            ],
          );

          if (!showCommandPalette) {
            return Row(
              children: [
                Expanded(child: leftCluster),
                ...trailingActions,
              ],
            );
          }

          final double cmdWidth = w >= 1200 ? 400 : (w >= 960 ? 300 : 210);
          return Row(
            children: [
              // Equal Expanded wings guarantee left cluster stays flush-left,
              // Command Palette stays centered, and trailing actions stay flush-right
              // (never mixing Flexible(loose) with Expanded(tight) in the same Row).
              Expanded(child: leftCluster),
              const SizedBox(width: 12),
              SizedBox(
                width: cmdWidth,
                child: AdaptiveCommandTrigger(
                  onTap: onOpenCommandPalette,
                  hint: cmdHint,
                  showShortcut: showCommandShortcut,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: trailingActions,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Subtle `Ctrl+K` quick-jump bar rendered in wide-screen top bar.
class AdaptiveCommandTrigger extends StatelessWidget {
  final VoidCallback onTap;
  final String hint;
  final bool? showShortcut;

  const AdaptiveCommandTrigger({
    super.key,
    required this.onTap,
    this.hint = 'Jump to screen, report, backup...',
    this.showShortcut,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final displayShortcut = showShortcut ?? (!Platform.isAndroid && !Platform.isIOS);
    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: 30,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 15, color: cs.onSurfaceVariant),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                ),
              ),
              if (displayShortcut) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: cs.outlineVariant),
                  ),
                  child: Text(
                    'Ctrl K',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
