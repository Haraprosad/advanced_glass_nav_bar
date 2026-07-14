import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';

import '../animation/selection_transition.dart';
import '../builders/item_builder.dart';
import '../enums/glass_render_mode.dart';
import '../enums/label_behavior.dart';
import '../enums/nav_bar_sizing.dart';
import '../layout/item_metrics.dart';
import '../layout/nav_bar_layout.dart';
import '../models/glass_action_button.dart';
import '../models/glass_nav_item.dart';
import '../models/nav_item_state.dart';
import '../platform/liquid_glass_support.dart';
import '../platform/native_glass_bar_view.dart';
import '../rendering/glass_surface.dart';
import '../theme/glass_nav_bar_theme.dart';
import '../theme/glass_nav_bar_theme_data.dart';
import '../utils/color_utils.dart';
import 'glass_action_button_view.dart';
import 'nav_bar_item_view.dart';
import 'selection_indicator.dart';

/// A Liquid Glass bottom navigation bar.
///
/// Zero configuration gets you a good-looking bar; everything about it is
/// overridable through [GlassNavBarThemeData].
///
/// {@tool snippet}
/// ```dart
/// AdvancedGlassNavBar(
///   items: const [
///     GlassNavItem(icon: Icon(Icons.home_rounded), label: 'Home'),
///     GlassNavItem(icon: Icon(Icons.search_rounded), label: 'Search'),
///     GlassNavItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
///   ],
///   currentIndex: _index,
///   onTap: (i) => setState(() => _index = i),
/// )
/// ```
/// {@end-tool}
///
/// The headline behaviour, [LabelBehavior.selectedTrailing], shows unselected
/// items as bare icons and grows a glass pill around the selected one to reveal
/// its label:
///
/// {@tool snippet}
/// ```dart
/// AdvancedGlassNavBar(
///   items: items,
///   currentIndex: _index,
///   onTap: (i) => setState(() => _index = i),
///   labelBehavior: LabelBehavior.selectedTrailing,
/// )
/// ```
/// {@end-tool}
class AdvancedGlassNavBar extends StatefulWidget {
  /// Creates a glass navigation bar.
  const AdvancedGlassNavBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.theme,
    this.labelBehavior,
    this.alignment = Alignment.center,
    this.sizing = NavBarSizing.floating,
    this.width,
    this.height,
    this.margin,
    this.safeArea = true,
    this.leadingActions = const <GlassActionButton>[],
    this.trailingActions = const <GlassActionButton>[],
    this.renderMode = GlassRenderMode.adaptive,
    this.enableHaptics = true,
    this.onReselect,
    this.itemBuilder,
    this.debugContrastBackdrop,
    super.key,
  }) : assert(items.length > 0, 'a nav bar needs at least one item'),
       assert(
         currentIndex >= 0 && currentIndex < items.length,
         'currentIndex is out of range for items',
       ),
       assert(
         sizing != NavBarSizing.fixedWidth || width != null,
         'NavBarSizing.fixedWidth requires a width',
       );

  /// The destinations. One to six items render comfortably.
  final List<GlassNavItem> items;

  /// The index of the selected destination.
  final int currentIndex;

  /// Called with the index of the item the user tapped.
  ///
  /// This is not called when the already-selected item is tapped; that fires
  /// [onReselect] instead.
  final ValueChanged<int> onTap;

  /// Overrides the theme for this bar only. Falls back to the nearest
  /// [GlassNavBarTheme], then to the built-in defaults.
  final GlassNavBarThemeData? theme;

  /// A shortcut for `theme.label.behavior`, which it overrides when set.
  final LabelBehavior? labelBehavior;

  /// Where the bar sits within the space it is given. Only the horizontal axis
  /// is honoured for [NavBarSizing.fullWidth].
  final Alignment alignment;

  /// How the bar sizes itself.
  final NavBarSizing sizing;

  /// The bar's width. Required for [NavBarSizing.fixedWidth], ignored for the
  /// other sizings.
  final double? width;

  /// Overrides the theme's bar height.
  final double? height;

  /// The inset from the surrounding box. Defaults to 16 logical pixels on each
  /// side plus 12 at the bottom for [NavBarSizing.floating], and nothing for
  /// [NavBarSizing.fullWidth].
  final EdgeInsets? margin;

  /// Whether to inset the bar past the system's bottom safe area.
  final bool safeArea;

  /// Glass action buttons placed before the items.
  final List<GlassActionButton> leadingActions;

  /// Glass action buttons placed after the items.
  final List<GlassActionButton> trailingActions;

  /// Which backend draws the glass.
  final GlassRenderMode renderMode;

  /// Whether tapping an item fires a selection click.
  final bool enableHaptics;

  /// Called when the already-selected item is tapped again, e.g. to pop a nav
  /// stack to its root.
  final ValueChanged<int>? onReselect;

  /// Replaces the built-in item rendering. The bar still owns the glass
  /// surface, the indicator, gestures, semantics and animation.
  final GlassNavItemBuilder? itemBuilder;

  /// The opaque colour sitting behind the bar in your app.
  ///
  /// Supplying it turns on a debug-only WCAG-AA contrast check: the resolved
  /// label colours are composited over the glass over this backdrop, and a
  /// warning is logged for any that fall below a 4.5:1 ratio. It is off by
  /// default because the bar is translucent — without knowing what the app puts
  /// behind it, the check could only guess, and would flag good themes.
  ///
  /// Has no effect in release builds.
  final Color? debugContrastBackdrop;

  @override
  State<AdvancedGlassNavBar> createState() => _AdvancedGlassNavBarState();
}

class _AdvancedGlassNavBarState extends State<AdvancedGlassNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    value: 1,
  );

  late int _previousIndex = widget.currentIndex;
  int? _pressedIndex;
  bool _nativeFailed = false;

  @override
  void didUpdateWidget(AdvancedGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      _controller
        ..stop()
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(int index) {
    if (widget.enableHaptics) {
      unawaited(HapticFeedback.selectionClick());
    }
    if (index == widget.currentIndex) {
      widget.onReselect?.call(index);
      return;
    }
    widget.onTap(index);
  }

  /// Measures each label at its widest (selected) style, so the pill's target
  /// width is known before the animation starts and the text never pops.
  List<double> _measureLabels(
    GlassNavBarThemeData theme,
    TextScaler textScaler,
    TextDirection direction,
  ) {
    if (!theme.label.behavior.showsLabel) {
      return List<double>.filled(widget.items.length, 0);
    }

    final style = theme.label.effectiveSelectedTextStyle(theme.accent);
    return <double>[
      for (final item in widget.items)
        (TextPainter(
          text: TextSpan(text: item.label, style: style),
          textDirection: direction,
          textScaler: textScaler,
          maxLines: theme.label.maxLines,
        )..layout()).width,
    ];
  }

  double _measureLabelHeight(
    GlassNavBarThemeData theme,
    TextScaler textScaler,
    TextDirection direction,
  ) {
    if (!theme.label.behavior.showsLabel) return 0;
    final style = theme.label.effectiveSelectedTextStyle(theme.accent);
    return (TextPainter(
      text: TextSpan(text: 'Ag', style: style),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: theme.label.maxLines,
    )..layout()).height;
  }

  GlassNavBarThemeData _resolveTheme(BuildContext context) {
    final base = widget.theme ?? GlassNavBarTheme.of(context);
    final behavior = widget.labelBehavior;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return base.copyWith(
      label: behavior == null
          ? base.label
          : base.label.copyWith(behavior: behavior),
      motion: base.motion.resolve(disableAnimations: disableAnimations),
      height: widget.height ?? base.height,
    );
  }

  EdgeInsets _resolveMargin(GlassNavBarThemeData theme) {
    final margin = widget.margin;
    if (margin != null) return margin;
    return switch (widget.sizing) {
      NavBarSizing.fullWidth => EdgeInsets.zero,
      NavBarSizing.floating ||
      NavBarSizing.fixedWidth => const EdgeInsets.fromLTRB(16, 0, 16, 12),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = _resolveTheme(context);
    _controller.duration = theme.motion.selectionDuration;

    assert(_debugCheckContrast(theme), 'contrast check');

    final direction = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final labelWidths = _measureLabels(theme, textScaler, direction);
    final labelHeight = _measureLabelHeight(theme, textScaler, direction);

    final bar = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          _buildBar(context, theme, labelWidths, labelHeight),
    );

    final withActions =
        widget.leadingActions.isEmpty && widget.trailingActions.isEmpty
        ? bar
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (final action in widget.leadingActions) ...<Widget>[
                GlassActionButtonView(
                  action: action,
                  theme: theme,
                  enableHaptics: widget.enableHaptics,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(child: bar),
              for (final action in widget.trailingActions) ...<Widget>[
                const SizedBox(width: 8),
                GlassActionButtonView(
                  action: action,
                  theme: theme,
                  enableHaptics: widget.enableHaptics,
                ),
              ],
            ],
          );

    final padded = Padding(padding: _resolveMargin(theme), child: withActions);

    if (!widget.safeArea) return padded;
    return SafeArea(top: false, child: padded);
  }

  Widget _buildBar(
    BuildContext context,
    GlassNavBarThemeData theme,
    List<double> labelWidths,
    double labelHeight,
  ) {
    final transition = SelectionTransition(
      previousIndex: _previousIndex,
      currentIndex: widget.currentIndex,
      t: theme.motion.selectionCurve.transform(_controller.value),
    );
    final progress = transition.progressList(widget.items.length);

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : theme.height * widget.items.length * 2,
          theme.height,
        );

        final metrics = NavBarLayout.resolve(
          available: available,
          itemCount: widget.items.length,
          sizing: widget.sizing,
          alignment: widget.alignment,
          behavior: theme.label.behavior,
          labelWidths: labelWidths,
          revealFactors: progress,
          labelHeight: labelHeight,
          height: theme.height,
          iconSize: theme.icon.size,
          labelGap: theme.label.gap,
          itemSpacing: theme.itemSpacing,
          padding: theme.padding,
          selectionPadding: theme.selection.padding,
          selectionInset: theme.selection.inset,
          shape: theme.selection.shape,
          underlineThickness: theme.selection.underlineThickness,
          selectedIndex: widget.currentIndex,
          previousIndex: _previousIndex,
          transition: transition.t,
          fixedWidth: widget.width,
        );

        return Align(
          alignment: Alignment(widget.alignment.x, 0),
          child: SizedBox(
            width: metrics.barRect.width,
            height: metrics.barRect.height,
            child: _buildSurface(context, theme, metrics, progress),
          ),
        );
      },
    );
  }

  Widget _buildSurface(
    BuildContext context,
    GlassNavBarThemeData theme,
    NavBarMetrics metrics,
    List<double> progress,
  ) {
    final useNative =
        !_nativeFailed && widget.renderMode != GlassRenderMode.flutterOnly;

    if (!useNative) {
      return _buildFlutterBar(context, theme, metrics, progress);
    }

    return FutureBuilder<bool>(
      future: LiquidGlassSupport.isSupported(),
      builder: (context, snapshot) {
        final supported = snapshot.data ?? false;
        final wantsNative =
            widget.renderMode == GlassRenderMode.nativeOnly ||
            (widget.renderMode == GlassRenderMode.adaptive && supported);

        if (!wantsNative) {
          return _buildFlutterBar(context, theme, metrics, progress);
        }

        return NativeGlassBarView(
          items: widget.items,
          currentIndex: widget.currentIndex,
          onTap: _handleTap,
          accent: theme.accent,
          behavior: theme.label.behavior,
          itemWidths: <double>[
            for (final item in metrics.items) item.rect.width,
          ],
          cornerRadius: theme.surface.borderRadius.topLeft.x,
          onFailed: () {
            if (mounted) setState(() => _nativeFailed = true);
          },
        );
      },
    );
  }

  Widget _buildFlutterBar(
    BuildContext context,
    GlassNavBarThemeData theme,
    NavBarMetrics metrics,
    List<double> progress,
  ) {
    return GlassSurface(
      style: theme.surface,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          SelectionIndicator(
            rect: metrics.indicatorRect,
            style: theme.selection,
            accent: theme.accent,
            progress: _controller.value,
          ),
          for (final item in metrics.items)
            _buildItem(context, theme, item, progress[item.index]),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    GlassNavBarThemeData theme,
    ItemMetrics metrics,
    double progress,
  ) {
    final index = metrics.index;
    final item = widget.items[index];
    final selected = index == widget.currentIndex;
    final pressed = _pressedIndex == index;

    final state = GlassNavItemState(
      index: index,
      selected: selected,
      selectionProgress: progress,
      pressed: pressed,
    );

    final content =
        widget.itemBuilder?.call(context, item, state) ??
        NavBarItemView(item: item, theme: theme, progress: progress);

    final tooltip =
        item.tooltip ??
        (theme.label.behavior == LabelBehavior.iconOnly ? item.label : null);

    // Ordering here is load-bearing. The focus detector must sit *outside* the
    // Semantics, because excludeSemantics drops everything below it — nested the
    // other way it would swallow the detector's own focusability, leaving an
    // item that keyboard users cannot reach. The tap action is likewise declared
    // on the Semantics rather than inherited from the GestureDetector below it.
    // MergeSemantics then folds focus, button, selection and label into the one
    // node a screen reader reads out.
    Widget gesture = MergeSemantics(
      child: FocusableActionDetector(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleTap(index);
              return null;
            },
          ),
        },
        child: Semantics(
          button: true,
          selected: selected,
          label: item.effectiveSemanticLabel,
          tooltip: tooltip,
          excludeSemantics: true,
          onTap: () => _handleTap(index),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressedIndex = index),
            onTapUp: (_) => setState(() => _pressedIndex = null),
            onTapCancel: () => setState(() => _pressedIndex = null),
            onTap: () => _handleTap(index),
            child: AnimatedScale(
              scale: pressed ? theme.motion.pressScale : 1.0,
              duration: theme.motion.pressDuration,
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      gesture = Tooltip(message: tooltip, child: gesture);
    }

    return Positioned.fromRect(rect: metrics.rect, child: gesture);
  }

  /// Warns in debug builds when a label will not clear WCAG-AA against the
  /// glass as it actually renders over [AdvancedGlassNavBar.debugContrastBackdrop].
  ///
  /// This cannot be checked without the caller's help: the bar is translucent,
  /// so the colour a label is really read against depends on whatever the app
  /// happens to put behind it. Guessing a backdrop would flag perfectly good
  /// themes, so the check stays off until a real backdrop is supplied.
  bool _debugCheckContrast(GlassNavBarThemeData theme) {
    final backdrop = widget.debugContrastBackdrop;
    if (!kDebugMode || backdrop == null) return true;

    final surface = ColorUtils.composite(theme.surface.tint, backdrop);
    final selected = theme.label.effectiveSelectedTextStyle(theme.accent).color;
    final unselected = theme.label
        .effectiveUnselectedTextStyle(theme.unselectedForeground)
        .color;

    for (final entry in <(String, Color?)>[
      ('selected', selected),
      ('unselected', unselected),
    ]) {
      final color = entry.$2;
      if (color == null) continue;
      final composited = ColorUtils.composite(color, surface);
      if (!ColorUtils.meetsContrastAA(composited, surface)) {
        debugPrint(
          'AdvancedGlassNavBar: the ${entry.$1} label colour '
          '(${color.toARGB32().toRadixString(16)}) has a contrast ratio of '
          '${ColorUtils.contrastRatio(composited, surface).toStringAsFixed(2)}'
          ':1 against the resolved glass, below the WCAG-AA minimum of 4.5:1.',
        );
      }
    }
    return true;
  }
}
