/// A widely-customizable Liquid Glass bottom navigation bar.
///
/// Import this file and nothing else:
///
/// ```dart
/// import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
/// ```
///
/// The entry point is [AdvancedGlassNavBar]. Its look is described by
/// [GlassNavBarThemeData], which can be supplied per-bar or shared across a
/// subtree with [GlassNavBarTheme].
library;

export 'src/animation/nav_bar_curves.dart';
export 'src/animation/selection_transition.dart';
export 'src/builders/item_builder.dart';
export 'src/enums/glass_render_mode.dart';
export 'src/enums/label_behavior.dart';
export 'src/enums/nav_bar_sizing.dart';
export 'src/enums/selection_shape.dart';
export 'src/layout/item_metrics.dart';
export 'src/layout/nav_bar_layout.dart';
export 'src/models/glass_action_button.dart';
export 'src/models/glass_badge.dart';
export 'src/models/glass_nav_item.dart';
export 'src/models/nav_item_state.dart';
export 'src/platform/fallback_registrant.dart';
export 'src/platform/liquid_glass_support.dart';
export 'src/theme/glass_icon_style.dart';
export 'src/theme/glass_label_style.dart';
export 'src/theme/glass_motion.dart';
export 'src/theme/glass_nav_bar_theme.dart';
export 'src/theme/glass_nav_bar_theme_data.dart';
export 'src/theme/glass_selection_style.dart';
export 'src/theme/glass_surface_style.dart';
export 'src/widgets/advanced_glass_nav_bar.dart';
