import 'package:flutter/widgets.dart';

import '../models/glass_nav_item.dart';
import '../models/nav_item_state.dart';

/// Builds the contents of one navigation item.
///
/// Supplying a builder replaces the package's item rendering entirely, while
/// the package keeps ownership of the glass surface, the selection indicator,
/// gestures, semantics and animation. Drive your own visuals from
/// [GlassNavItemState.selectionProgress] to stay in sync with the indicator.
///
/// {@tool snippet}
/// ```dart
/// AdvancedGlassNavBar(
///   items: items,
///   currentIndex: index,
///   onTap: (i) => setState(() => index = i),
///   itemBuilder: (context, item, state) => Opacity(
///     opacity: 0.5 + 0.5 * state.selectionProgress,
///     child: item.iconFor(selected: state.selected),
///   ),
/// )
/// ```
/// {@end-tool}
typedef GlassNavItemBuilder =
    Widget Function(
      BuildContext context,
      GlassNavItem item,
      GlassNavItemState state,
    );
