//---------------------------------------------------------------------
// Rental ERP — Adaptive Layout Primitives (Tablet & Windows Desktop)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Window-width breakpoints driven strictly by available space
/// (`MediaQuery.sizeOf(context).width` / `LayoutBuilder`), never by
/// orientation locks or hardware device checks.
///
/// Android phones (`< 680 dp`) remain 100% untouched.
enum DeviceClass { mobile, tabletPortrait, tabletLandscape, desktop }

class AdaptiveLayout {
  static const double tabletPortraitMin = 680.0;
  static const double tabletLandscapeMin = 900.0;
  static const double desktopMin = 1200.0;
  static const double shortViewportMaxHeight = 520.0;

  final DeviceClass deviceClass;
  final double width;
  final double height;

  const AdaptiveLayout._(this.deviceClass, this.width, this.height);

  factory AdaptiveLayout.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AdaptiveLayout.fromWidth(size.width, height: size.height);
  }

  factory AdaptiveLayout.fromWidth(double width, {double height = 900.0}) {
    if (width >= desktopMin) return AdaptiveLayout._(DeviceClass.desktop, width, height);
    if (width >= tabletLandscapeMin) return AdaptiveLayout._(DeviceClass.tabletLandscape, width, height);
    if (width >= tabletPortraitMin) return AdaptiveLayout._(DeviceClass.tabletPortrait, width, height);
    return AdaptiveLayout._(DeviceClass.mobile, width, height);
  }

  bool get isMobile => deviceClass == DeviceClass.mobile;
  bool get isTabletPortrait => deviceClass == DeviceClass.tabletPortrait;
  bool get isTabletLandscape => deviceClass == DeviceClass.tabletLandscape;
  bool get isDesktop => deviceClass == DeviceClass.desktop;

  /// `true` on Tablet Portrait, Tablet Landscape, and Windows/Desktop (`>= 680 dp`).
  bool get isLargeShell => !isMobile;

  /// `true` on Tablet Landscape and Windows/Desktop (`>= 900 dp`).
  bool get isWide => isTabletLandscape || isDesktop;

  /// `true` on rotated phones and very short windows (`height < 520 dp`).
  bool get isShortViewport => height < shortViewportMaxHeight;

  /// `true` on landscape phones using the tablet shell (`width >= 680 dp && height < 520 dp`).
  bool get isPhoneLandscape => isLargeShell && isShortViewport;

  /// Slim 64 dp icon-only rail on tablets (`680–1199 dp`).
  bool get showRail => isTabletPortrait || isTabletLandscape;

  /// Collapsible persistent 244 dp sidebar on desktop (`>= 1200 dp`).
  bool get showPersistentSidebar => isDesktop;
}

/// Centers content with a sensible `maxWidth` on Tablet/Desktop while passing
/// through unchanged on Android phones (`< 680 dp`).
class AdaptivePageFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  const AdaptivePageFrame({
    super.key,
    required this.child,
    this.maxWidth = 1120.0,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    if (AdaptiveLayout.of(context).isMobile) return child;
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Switches cleanly between a single stacked layout (`< breakpoint`) and a
/// side-by-side split pane (`>= breakpoint`) based on parent constraints.
class AdaptiveTwoPane extends StatelessWidget {
  final Widget left;
  final Widget right;
  final Widget? narrowChild;
  final int leftFlex;
  final int rightFlex;
  final double breakpoint;
  final bool showDivider;
  final double gap;

  const AdaptiveTwoPane({
    super.key,
    required this.left,
    required this.right,
    this.narrowChild,
    this.leftFlex = 8,
    this.rightFlex = 4,
    this.breakpoint = AdaptiveLayout.tabletLandscapeMin,
    this.showDivider = true,
    this.gap = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return narrowChild ?? left;
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: leftFlex, child: left),
            if (gap > 0) SizedBox(width: gap),
            if (showDivider) const VerticalDivider(width: 1, thickness: 1),
            if (gap > 0) SizedBox(width: gap),
            Expanded(flex: rightFlex, child: right),
          ],
        );
      },
    );
  }
}

/// Variable-height safe responsive list/grid for financial cards.
/// Uses standard `ListView.builder` below [twoColBreakpoint], and paired rows
/// inside `ListView.builder` at `>= twoColBreakpoint` so tall cards never clip
/// or trigger overflow at `font_scale 1.3`.
class AdaptiveCardGrid extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final double gap;
  final double twoColBreakpoint;
  final double threeColBreakpoint;
  final Widget? header;
  final Widget? footer;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;
  final ScrollPhysics? physics;

  const AdaptiveCardGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.padding,
    this.gap = 10.0,
    this.twoColBreakpoint = AdaptiveLayout.tabletLandscapeMin,
    this.threeColBreakpoint = 1520.0,
    this.header,
    this.footer,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.onDrag,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= threeColBreakpoint
            ? 3
            : (constraints.maxWidth >= twoColBreakpoint ? 2 : 1);
        if (cols == 1 && header == null && footer == null) {
          return ListView.builder(
            controller: controller,
            padding: padding,
            physics: physics,
            keyboardDismissBehavior: keyboardDismissBehavior,
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          );
        }
        final rowCount = (itemCount / cols).ceil();
        final extraTop = header != null ? 1 : 0;
        final extraBottom = footer != null ? 1 : 0;
        return ListView.builder(
          controller: controller,
          padding: padding,
          physics: physics,
          keyboardDismissBehavior: keyboardDismissBehavior,
          itemCount: extraTop + rowCount + extraBottom,
          itemBuilder: (ctx, index) {
            if (header != null && index == 0) return header!;
            if (footer != null && index == extraTop + rowCount) return footer!;
            final r = index - extraTop;
            if (cols == 1) return itemBuilder(ctx, r);
            final start = r * cols;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int c = 0; c < cols; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  Expanded(
                    child: start + c < itemCount
                        ? itemBuilder(ctx, start + c)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

/// Column definition for [AdaptiveMasterDetail] compact wide-screen tables.
class AdaptiveTableColumn {
  final String label;
  final int flex;
  final Alignment alignment;
  final double? minWidth;

  const AdaptiveTableColumn(
    this.label, {
    this.flex = 2,
    this.alignment = Alignment.centerLeft,
    this.minWidth,
  });
}

/// Reusable full-width dense desktop data table (`>= 900 dp`) with sticky
/// header, hover highlight, tabular alignment, and optional row tap.
class AdaptiveDataTable<T> extends StatelessWidget {
  final List<T> items;
  final List<AdaptiveTableColumn> columns;
  final List<Widget> Function(T item, int index) rowBuilder;
  final void Function(T item, int index)? onRowTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final Widget? emptyWidget;

  const AdaptiveDataTable({
    super.key,
    required this.items,
    required this.columns,
    required this.rowBuilder,
    this.onRowTap,
    this.margin = EdgeInsets.zero,
    this.padding = const EdgeInsets.only(bottom: 84),
    this.emptyWidget,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = cs.surfaceContainerHighest.withValues(alpha: isDark ? 0.65 : 0.75);

    if (items.isEmpty) {
      return emptyWidget ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('No records found.', style: TextStyle(color: cs.onSurfaceVariant)),
            ),
          );
    }

    return Padding(
      padding: margin,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              color: headerBg,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  for (int c = 0; c < columns.length; c++)
                    Expanded(
                      flex: columns[c].flex,
                      child: Padding(
                        padding: EdgeInsets.only(right: c == columns.length - 1 ? 0 : 12),
                        child: Align(
                          alignment: columns[c].alignment,
                          child: Text(
                            columns[c].label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: cs.outlineVariant),
            Expanded(
              child: Scrollbar(
                child: ListView.separated(
                  padding: padding,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.65)),
                  itemBuilder: (ctx, i) {
                    final cells = rowBuilder(items[i], i);
                    final row = Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          for (int c = 0; c < columns.length && c < cells.length; c++)
                            Expanded(
                              flex: columns[c].flex,
                              child: Padding(
                                padding: EdgeInsets.only(right: c == columns.length - 1 ? 0 : 12),
                                child: Align(
                                  alignment: columns[c].alignment,
                                  child: cells[c],
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                    if (onRowTap == null) return row;
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onRowTap!(items[i], i),
                        hoverColor: cs.onSurface.withValues(alpha: 0.04),
                        child: row,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable **8-col compact table (left) + 4-col phone-authentic inspector
/// card (right)** pattern shared across **Orders**, **Invoices**, **POs & Bills**,
/// and **Credit & Debit Notes** on Tablet Landscape & Windows (`>= 900 dp`).
class AdaptiveMasterDetail<T> extends StatefulWidget {
  final List<T> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<AdaptiveTableColumn> columns;
  final List<Widget> Function(BuildContext context, T item, bool isSelected) rowCellsBuilder;
  final Widget Function(BuildContext context, T selectedItem) inspectorBuilder;
  final Widget? emptyState;
  final Widget? topBar;
  final Widget? bottomFooter;
  final ScrollController? scrollController;
  final bool Function(T a, T b)? rowKeyEquals;

  const AdaptiveMasterDetail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.columns,
    required this.rowCellsBuilder,
    required this.inspectorBuilder,
    this.emptyState,
    this.topBar,
    this.bottomFooter,
    this.scrollController,
    this.rowKeyEquals,
  });

  @override
  State<AdaptiveMasterDetail<T>> createState() => _AdaptiveMasterDetailState<T>();
}

class _AdaptiveMasterDetailState<T> extends State<AdaptiveMasterDetail<T>> {
  T? _trackedItem;
  bool _hasTracked = false;

  bool _sameItem(T a, T b) {
    final fn = widget.rowKeyEquals;
    if (fn != null) return fn(a, b);
    if (a is Map && b is Map) {
      final ai = a['id'];
      final bi = b['id'];
      if (ai != null && bi != null) return ai == bi;
    }
    return a == b;
  }

  @override
  void didUpdateWidget(covariant AdaptiveMasterDetail<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isEmpty) {
      _hasTracked = false;
      _trackedItem = null;
    } else if (widget.selectedIndex != oldWidget.selectedIndex) {
      final safe = widget.selectedIndex.clamp(0, widget.items.length - 1);
      _trackedItem = widget.items[safe];
      _hasTracked = true;
    }
  }

  int _resolveSafeIndex() {
    final items = widget.items;
    if (items.isEmpty) {
      _hasTracked = false;
      _trackedItem = null;
      return -1;
    }
    final clamped = widget.selectedIndex.clamp(0, items.length - 1);
    if (_hasTracked && _trackedItem != null) {
      if (_sameItem(items[clamped], _trackedItem as T)) {
        _trackedItem = items[clamped];
        return clamped;
      }
      final foundIdx = items.indexWhere((it) => _sameItem(it, _trackedItem as T));
      if (foundIdx >= 0) {
        _trackedItem = items[foundIdx];
        if (foundIdx != widget.selectedIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && foundIdx < widget.items.length) {
              widget.onSelect(foundIdx);
            }
          });
        }
        return foundIdx;
      }
      // Tracked entity was filtered out or deleted — reset cleanly to row 0.
      _trackedItem = items.first;
      if (widget.selectedIndex != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.items.isNotEmpty) {
            widget.onSelect(0);
          }
        });
      }
      return 0;
    }
    _trackedItem = items[clamped];
    _hasTracked = true;
    return clamped;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = widget.items;
    final columns = widget.columns;
    final emptyState = widget.emptyState;
    final topBar = widget.topBar;
    final bottomFooter = widget.bottomFooter;
    final scrollController = widget.scrollController;
    final rowCellsBuilder = widget.rowCellsBuilder;
    final inspectorBuilder = widget.inspectorBuilder;
    final safeIdx = _resolveSafeIndex();

    final tablePane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (topBar != null) topBar,
        if (items.isEmpty)
          Expanded(child: emptyState ?? const Center(child: Text('No records found.')))
        else ...[
          // Crisp sticky table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.65),
              border: Border(
                top: BorderSide(color: cs.outlineVariant, width: 1),
                bottom: BorderSide(color: cs.outlineVariant, width: 1),
              ),
            ),
            child: Row(
              children: [
                for (int i = 0; i < columns.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: columns[i].flex,
                    child: Align(
                      alignment: columns[i].alignment,
                      child: Text(
                        columns[i].label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: scrollController,
              child: ListView.separated(
                controller: scrollController,
                itemCount: items.length,
                separatorBuilder: (_, __) => Divider(height: 1, thickness: 1, color: cs.outlineVariant.withValues(alpha: 0.65)),
                itemBuilder: (ctx, idx) {
                  final item = items[idx];
                  final isSel = idx == safeIdx;
                  final cells = rowCellsBuilder(ctx, item, isSel);
                  return Material(
                    color: isSel
                        ? cs.primary.withValues(alpha: 0.12)
                        : Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _trackedItem = item;
                        _hasTracked = true;
                        widget.onSelect(idx);
                      },
                      hoverColor: cs.onSurface.withValues(alpha: 0.04),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 50),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              width: 3,
                              color: isSel ? cs.primary : Colors.transparent,
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            for (int i = 0; i < columns.length; i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              Expanded(
                                flex: columns[i].flex,
                                child: Align(
                                  alignment: columns[i].alignment,
                                  child: i < cells.length ? cells[i] : const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (bottomFooter != null) bottomFooter,
        ],
      ],
    );

    final inspectorPane = Container(
      color: cs.surface.withValues(alpha: 0.55),
      child: safeIdx >= 0
          ? Scrollbar(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: inspectorBuilder(context, items[safeIdx]),
              ),
            )
          : Center(
              child: Text(
                'Select a row to inspect details',
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
    );

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final adaptive = AdaptiveLayout.of(ctx);
        // Use centered pop-up on Tablet Portrait and short Phone Landscape;
        // reserve side-by-side right inspector for Tablet Landscape & Windows.
        final split = adaptive.isWide && !adaptive.isPhoneLandscape && constraints.maxWidth >= 780;
        if (split) {
          return AdaptiveTwoPane(
            breakpoint: 780,
            leftFlex: 8,
            rightFlex: 4,
            left: tablePane,
            right: inspectorPane,
            showDivider: true,
          );
        }

        // Tablet Portrait (680–899 dp): crisp full-width compact table with
        // tap-to-inspect centered card dialog (no stretched 720px phone cards!).
        Widget buildPortraitTable() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (topBar != null) topBar,
            if (items.isEmpty)
              Expanded(
                child: emptyState ??
                    Center(
                      child: Text(
                        'No records found.',
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                    ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.72),
                  border: Border(
                    top: BorderSide(color: cs.outlineVariant),
                    bottom: BorderSide(color: cs.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    for (int i = 0; i < columns.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        flex: columns[i].flex,
                        child: Align(
                          alignment: columns[i].alignment,
                          child: Text(
                            columns[i].label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Scrollbar(
                  controller: scrollController,
                  child: ListView.separated(
                    controller: scrollController,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      thickness: 1,
                      color: cs.outlineVariant.withValues(alpha: 0.65),
                    ),
                    itemBuilder: (rowCtx, idx) {
                      final item = items[idx];
                      final isSel = idx == safeIdx;
                      final cells = rowCellsBuilder(rowCtx, item, isSel);
                      return Material(
                        color: isSel ? cs.primary.withValues(alpha: 0.08) : Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            _trackedItem = item;
                            _hasTracked = true;
                            widget.onSelect(idx);
                            showDialog<void>(
                              context: rowCtx,
                              builder: (dCtx) => Dialog(
                                insetPadding: const EdgeInsets.all(20),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 520),
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: IconButton(
                                            icon: const Icon(Icons.close, size: 19),
                                            tooltip: 'Close',
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => Navigator.pop(dCtx),
                                          ),
                                        ),
                                        inspectorBuilder(dCtx, item),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                          hoverColor: cs.onSurface.withValues(alpha: 0.04),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 50),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                for (int i = 0; i < columns.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 12),
                                  Expanded(
                                    flex: columns[i].flex,
                                    child: Align(
                                      alignment: columns[i].alignment,
                                      child: i < cells.length ? cells[i] : const SizedBox.shrink(),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (bottomFooter != null) bottomFooter,
            ],
          ],
        );

        return buildPortraitTable();
      },
    );
  }
}

/// Action entry used by [showCommandPaletteDialog] (`Ctrl+K` / `⌘+K`).
class CommandPaletteItem {
  final String label;
  final String? group;
  final String? shortcut;
  final IconData icon;
  final VoidCallback onSelected;

  const CommandPaletteItem({
    required this.label,
    required this.icon,
    required this.onSelected,
    this.group,
    this.shortcut,
  });
}

/// Lightweight keyboard-navigable quick-jump dialog for Tablet/Desktop.
Future<void> showCommandPaletteDialog(
  BuildContext context, {
  required List<CommandPaletteItem> items,
}) async {
  final ctrl = TextEditingController();
  int highlighted = 0;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDlg) {
        final cs = Theme.of(ctx).colorScheme;
        final q = ctrl.text.trim().toLowerCase();
        final filtered = q.isEmpty
            ? items
            : items.where((it) {
                return it.label.toLowerCase().contains(q) ||
                    (it.group?.toLowerCase().contains(q) ?? false);
              }).toList();
        if (highlighted >= filtered.length) highlighted = 0;

        void runSelected(int idx) {
          if (idx < 0 || idx >= filtered.length) return;
          final item = filtered[idx];
          Navigator.of(ctx).pop();
          item.onSelected();
        }

        return Dialog(
          alignment: Alignment.topCenter,
          insetPadding: const EdgeInsets.only(top: 72, left: 24, right: 24, bottom: 24),
          backgroundColor: Theme.of(ctx).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: cs.outlineVariant),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540, maxHeight: 460),
            child: Focus(
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent) return KeyEventResult.ignored;
                if (event.logicalKey == LogicalKeyboardKey.arrowDown && filtered.isNotEmpty) {
                  setDlg(() => highlighted = (highlighted + 1) % filtered.length);
                  return KeyEventResult.handled;
                }
                if (event.logicalKey == LogicalKeyboardKey.arrowUp && filtered.isNotEmpty) {
                  setDlg(() => highlighted = (highlighted - 1 + filtered.length) % filtered.length);
                  return KeyEventResult.handled;
                }
                if (event.logicalKey == LogicalKeyboardKey.enter && filtered.isNotEmpty) {
                  runSelected(highlighted);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.search, size: 20, color: cs.onSurfaceVariant),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            autofocus: true,
                            onChanged: (_) => setDlg(() => highlighted = 0),
                            onSubmitted: (_) => runSelected(highlighted),
                            decoration: const InputDecoration(
                              hintText: 'Jump to screen, report, backup, or settings...',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 6),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Text('ESC', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Flexible(
                    child: filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text('No matching screens or actions.', style: TextStyle(color: cs.onSurfaceVariant)),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: filtered.length,
                            itemBuilder: (_, idx) {
                              final it = filtered[idx];
                              final active = idx == highlighted;
                              return InkWell(
                                onTap: () => runSelected(idx),
                                onHover: (h) {
                                  if (h && highlighted != idx) setDlg(() => highlighted = idx);
                                },
                                child: Container(
                                  color: active ? cs.primary.withValues(alpha: 0.14) : Colors.transparent,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  child: Row(
                                    children: [
                                      Icon(it.icon, size: 19, color: cs.primary),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(it.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                                            if (it.group != null && it.group!.isNotEmpty)
                                              Text(it.group!, style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
                                          ],
                                        ),
                                      ),
                                      if (it.shortcut != null)
                                        Text(
                                          it.shortcut!,
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontFamily: 'monospace',
                                            color: cs.onSurfaceVariant,
                                          ),
                                        )
                                      else
                                        Icon(Icons.keyboard_return_rounded, size: 15, color: cs.onSurfaceVariant),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
  // Dispose after route pop frame finishes.
  WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.dispose());
}
