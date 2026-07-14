import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show PlatformViewHitTestBehavior;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../enums/label_behavior.dart';
import '../models/glass_nav_item.dart';
import 'glass_method_channel.dart';

/// Hosts the iOS 26 native Liquid Glass bar in a `UiKitView`.
///
/// The native side is handed the same resolved metrics the Flutter fallback
/// uses, so switching render modes does not move a single pixel.
class NativeGlassBarView extends StatefulWidget {
  /// Creates a native bar host.
  const NativeGlassBarView({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.accent,
    required this.behavior,
    required this.itemWidths,
    required this.cornerRadius,
    this.onFailed,
    super.key,
  });

  /// The destinations to render.
  final List<GlassNavItem> items;

  /// The selected destination.
  final int currentIndex;

  /// Called with the index the user tapped.
  final ValueChanged<int> onTap;

  /// The tint for the selected item, passed through as an ARGB int.
  final Color accent;

  /// How labels are laid out. The native bar mirrors the Dart enum by name.
  final LabelBehavior behavior;

  /// Per-item widths from the layout engine, so native matches the fallback.
  final List<double> itemWidths;

  /// The panel's corner radius.
  final double cornerRadius;

  /// Called if the platform view cannot be created, so the caller can fall
  /// back to Flutter rendering rather than showing a blank hole.
  final VoidCallback? onFailed;

  @override
  State<NativeGlassBarView> createState() => _NativeGlassBarViewState();
}

class _NativeGlassBarViewState extends State<NativeGlassBarView> {
  MethodChannel? _channel;

  @override
  void didUpdateWidget(NativeGlassBarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex ||
        !listEquals(widget.items, oldWidget.items) ||
        widget.accent != oldWidget.accent ||
        widget.behavior != oldWidget.behavior ||
        !listEquals(widget.itemWidths, oldWidget.itemWidths)) {
      _push();
    }
  }

  Map<String, Object?> get _params => <String, Object?>{
    'items': <Map<String, Object?>>[
      for (final item in widget.items)
        <String, Object?>{
          'label': item.label,
          'symbolName': item.nativeSymbolName,
          'semanticLabel': item.effectiveSemanticLabel,
          'badge': item.badge?.count,
        },
    ],
    'currentIndex': widget.currentIndex,
    'accent': widget.accent.toARGB32(),
    'behavior': widget.behavior.name,
    'itemWidths': widget.itemWidths,
    'cornerRadius': widget.cornerRadius,
  };

  void _onPlatformViewCreated(int id) {
    final channel = GlassChannels.barChannel(id)
      ..setMethodCallHandler(_handleCall);
    _channel = channel;
  }

  Future<void> _push() async {
    try {
      await _channel?.invokeMethod<void>(GlassChannels.update, _params);
    } on PlatformException {
      widget.onFailed?.call();
    } on MissingPluginException {
      widget.onFailed?.call();
    }
  }

  Future<void> _handleCall(MethodCall call) async {
    if (call.method == GlassChannels.tap) {
      final index = call.arguments;
      if (index is int && index >= 0 && index < widget.items.length) {
        widget.onTap(index);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return UiKitView(
      viewType: GlassChannels.barViewType,
      creationParams: _params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _onPlatformViewCreated,
      hitTestBehavior: PlatformViewHitTestBehavior.opaque,
    );
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }
}
