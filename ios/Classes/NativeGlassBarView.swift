import Flutter
import SwiftUI
import UIKit

/// Hosts the SwiftUI bar and bridges taps back to Dart.
///
/// The reference implementation this package replaces used a `UITabBar`, which
/// cannot express an icon-plus-trailing-label pill. This is a custom SwiftUI
/// bar instead, so every `LabelBehavior` the Flutter fallback supports is also
/// expressible natively.
final class NativeGlassBarView: NSObject, FlutterPlatformView {
  private let channel: FlutterMethodChannel
  private let model: GlassBarModel
  private let host: UIHostingController<GlassBarRootView>

  init(
    frame: CGRect,
    viewId: Int64,
    arguments: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    channel = FlutterMethodChannel(
      name: "advanced_glass_nav_bar/native_bar_\(viewId)",
      binaryMessenger: messenger
    )
    model = GlassBarModel(params: GlassBarParams(arguments) ?? GlassBarParams())

    let channelRef = channel
    let root = GlassBarRootView(model: model) { index in
      channelRef.invokeMethod("tap", arguments: index)
    }
    host = UIHostingController(rootView: root)
    super.init()

    host.view.backgroundColor = .clear
    host.view.frame = frame
    // Without this the screen's safe-area insets get applied to this small
    // embedded view, which shifts and shrinks its content.
    if #available(iOS 16.4, *) {
      host.safeAreaRegions = []
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(nil)
        return
      }
      switch call.method {
      case "update":
        if let raw = call.arguments as? [String: Any] {
          self.model.params.apply(raw)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func view() -> UIView {
    host.view
  }
}

/// Drives SwiftUI updates when Dart pushes new params.
final class GlassBarModel: ObservableObject {
  @Published var params: GlassBarParams

  init(params: GlassBarParams) {
    self.params = params
  }
}

struct GlassBarRootView: View {
  @ObservedObject var model: GlassBarModel
  let onTap: (Int) -> Void

  var body: some View {
    let params = model.params

    HStack(spacing: 4) {
      ForEach(Array(params.items.enumerated()), id: \.offset) { index, item in
        GlassBarItemView(
          item: item,
          selected: index == params.currentIndex,
          behavior: params.behavior,
          accent: Color(params.accent),
          onTap: { onTap(index) }
        )
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .padding(.horizontal, 8)
    .glassBarBackground(cornerRadius: params.cornerRadius)
    .animation(.spring(response: 0.34, dampingFraction: 0.82),
               value: params.currentIndex)
  }
}

struct GlassBarItemView: View {
  let item: GlassBarItemParams
  let selected: Bool
  let behavior: GlassLabelBehavior
  let accent: Color
  let onTap: () -> Void

  private var showsLabel: Bool {
    behavior.showsLabel(selected: selected)
  }

  var body: some View {
    Button(action: onTap) {
      content
        .padding(.horizontal, 14)
        .frame(minWidth: 48, minHeight: 48)
        .contentShape(Capsule())
    }
    .buttonStyle(.plain)
    .background(selectionBackground)
  }

  @ViewBuilder
  private var content: some View {
    if behavior.isTrailing {
      HStack(spacing: 8) {
        icon
        if showsLabel {
          label.transition(.opacity.combined(with: .scale(scale: 0.8,
                                                          anchor: .leading)))
        }
      }
    } else {
      VStack(spacing: 4) {
        icon
        if showsLabel {
          label.transition(.opacity)
        }
      }
    }
  }

  private var icon: some View {
    Image(systemName: item.symbolName)
      .font(.system(size: 20, weight: selected ? .semibold : .regular))
      .foregroundStyle(selected ? accent : Color.primary.opacity(0.7))
      .badgeOverlay(count: item.badge, tint: accent)
      .accessibilityLabel(item.semanticLabel)
  }

  private var label: some View {
    Text(item.label)
      .font(.system(size: 13, weight: .semibold))
      .foregroundStyle(selected ? accent : Color.primary.opacity(0.7))
      .lineLimit(1)
      .fixedSize()
  }

  @ViewBuilder
  private var selectionBackground: some View {
    if selected {
      Capsule().fill(accent.opacity(0.22))
    }
  }
}

private extension View {
  /// Applies the real Liquid Glass material on iOS 26, and a hand-rolled
  /// frosted material everywhere older so the bar never renders bare.
  @ViewBuilder
  func glassBarBackground(cornerRadius: CGFloat) -> some View {
    if #available(iOS 26.0, *) {
      glassEffect(
        .regular.interactive(),
        in: .rect(cornerRadius: cornerRadius)
      )
    } else {
      background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius,
                                    style: .continuous))
        .overlay(
          RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(Color.white.opacity(0.2), lineWidth: 0.8)
        )
    }
  }

  @ViewBuilder
  func badgeOverlay(count: Int?, tint: Color) -> some View {
    if let count {
      overlay(alignment: .topTrailing) {
        Text(count > 99 ? "99+" : "\(count)")
          .font(.system(size: 10, weight: .bold))
          .foregroundStyle(.white)
          .padding(.horizontal, 4)
          .frame(minWidth: 16, minHeight: 16)
          .background(Capsule().fill(tint))
          .offset(x: 8, y: -8)
      }
    } else {
      self
    }
  }
}
