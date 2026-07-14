import UIKit

/// One destination, decoded from `creationParams`.
struct GlassBarItemParams {
  let label: String
  let symbolName: String
  let semanticLabel: String
  let badge: Int?

  init(_ raw: [String: Any]) {
    label = raw["label"] as? String ?? ""
    symbolName = raw["symbolName"] as? String ?? "circle"
    semanticLabel = raw["semanticLabel"] as? String ?? label
    badge = raw["badge"] as? Int
  }
}

/// How labels are laid out. Mirrors the Dart `LabelBehavior` enum by name.
enum GlassLabelBehavior: String {
  case alwaysBelow
  case selectedBelow
  case alwaysTrailing
  case selectedTrailing
  case iconOnly

  var showsLabel: Bool { self != .iconOnly }

  var isTrailing: Bool { self == .alwaysTrailing || self == .selectedTrailing }

  /// Whether the label only appears once the item is selected.
  var revealsOnSelection: Bool {
    self == .selectedBelow || self == .selectedTrailing
  }

  /// Whether `item` should show its label given the current selection.
  func showsLabel(selected: Bool) -> Bool {
    guard showsLabel else { return false }
    return revealsOnSelection ? selected : true
  }
}

/// The whole bar's parameters, decoded from `creationParams` or an `update`.
struct GlassBarParams {
  var items: [GlassBarItemParams] = []
  var currentIndex: Int = 0
  var accent: UIColor = .systemBlue
  var behavior: GlassLabelBehavior = .selectedTrailing
  var itemWidths: [CGFloat] = []
  var cornerRadius: CGFloat = 28

  init() {}

  init?(_ arguments: Any?) {
    guard let raw = arguments as? [String: Any] else { return nil }
    self.init()
    apply(raw)
  }

  /// Merges an incoming payload, leaving absent keys untouched.
  mutating func apply(_ raw: [String: Any]) {
    if let items = raw["items"] as? [[String: Any]] {
      self.items = items.map(GlassBarItemParams.init)
    }
    if let index = raw["currentIndex"] as? Int {
      currentIndex = index
    }
    if let argb = raw["accent"] as? Int {
      accent = UIColor(argb: argb)
    }
    if let name = raw["behavior"] as? String,
       let parsed = GlassLabelBehavior(rawValue: name) {
      behavior = parsed
    }
    if let widths = raw["itemWidths"] as? [NSNumber] {
      itemWidths = widths.map { CGFloat($0.doubleValue) }
    }
    if let radius = raw["cornerRadius"] as? NSNumber {
      cornerRadius = CGFloat(radius.doubleValue)
    }
  }
}

extension UIColor {
  /// Decodes the 32-bit ARGB integer Flutter sends over the channel.
  convenience init(argb: Int) {
    let alpha = CGFloat((argb >> 24) & 0xff) / 255.0
    let red = CGFloat((argb >> 16) & 0xff) / 255.0
    let green = CGFloat((argb >> 8) & 0xff) / 255.0
    let blue = CGFloat(argb & 0xff) / 255.0
    self.init(red: red, green: green, blue: blue, alpha: alpha)
  }
}
