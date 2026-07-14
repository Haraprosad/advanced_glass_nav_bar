import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
import 'package:flutter/material.dart';

void main() => runApp(const GalleryApp());

/// The example gallery.
class GalleryApp extends StatefulWidget {
  /// Creates the gallery app.
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Glass Nav Bar',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0A84FF)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF0A84FF),
        brightness: Brightness.dark,
      ),
      home: GalleryPage(
        themeMode: _themeMode,
        onToggleTheme: () => setState(
          () => _themeMode =
              _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
        ),
      ),
    );
  }
}

/// The live gallery: every label behavior, indicator shape and sizing mode.
class GalleryPage extends StatefulWidget {
  /// Creates the gallery page.
  const GalleryPage({
    required this.themeMode,
    required this.onToggleTheme,
    super.key,
  });

  /// The app's current theme mode.
  final ThemeMode themeMode;

  /// Flips between light and dark.
  final VoidCallback onToggleTheme;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  static const List<GlassNavItem> _allItems = <GlassNavItem>[
    GlassNavItem(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
      nativeSymbolName: 'house.fill',
    ),
    GlassNavItem(
      icon: Icon(Icons.search_rounded),
      label: 'Search',
      nativeSymbolName: 'magnifyingglass',
    ),
    GlassNavItem(
      icon: Icon(Icons.chat_bubble_outline_rounded),
      selectedIcon: Icon(Icons.chat_bubble_rounded),
      label: 'Chat',
      nativeSymbolName: 'bubble.left.fill',
      badge: GlassBadge.count(3),
    ),
    GlassNavItem(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
      nativeSymbolName: 'person.fill',
    ),
  ];

  static const List<Color> _accents = <Color>[
    Color(0xFF0A84FF),
    Color(0xFF00E5A0),
    Color(0xFFFF375F),
    Color(0xFFFFD60A),
    Color(0xFFBF5AF2),
  ];

  int _index = 0;
  int _itemCount = 4;
  LabelBehavior _behavior = LabelBehavior.selectedTrailing;
  SelectionShape _shape = SelectionShape.pill;
  NavBarSizing _sizing = NavBarSizing.floating;
  Color _accent = const Color(0xFF0A84FF);
  bool _showActions = false;

  List<GlassNavItem> get _items => _allItems.take(_itemCount).toList();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = GlassNavBarThemeData.fromColorScheme(scheme).copyWith(
      accent: _accent,
      selection: GlassSelectionStyle(
        shape: _shape,
        fill: _accent.withValues(alpha: 0.22),
        borderColor: _accent.withValues(alpha: 0.35),
      ),
    );

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: <Widget>[
          const _Backdrop(),
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Liquid Glass',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: widget.onToggleTheme,
                      icon: Icon(
                        widget.themeMode == ThemeMode.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _Section(
                  title: 'Label behavior',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final behavior in LabelBehavior.values)
                        ChoiceChip(
                          label: Text(behavior.name),
                          selected: _behavior == behavior,
                          onSelected: (_) =>
                              setState(() => _behavior = behavior),
                        ),
                    ],
                  ),
                ),
                _Section(
                  title: 'Indicator shape',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final shape in <SelectionShape>[
                        SelectionShape.pill,
                        SelectionShape.circle,
                        SelectionShape.underline,
                        SelectionShape.none,
                      ])
                        ChoiceChip(
                          label: Text(shape.name),
                          selected: _shape == shape,
                          onSelected: (_) => setState(() => _shape = shape),
                        ),
                    ],
                  ),
                ),
                _Section(
                  title: 'Sizing',
                  child: Wrap(
                    spacing: 8,
                    children: <Widget>[
                      for (final sizing in <NavBarSizing>[
                        NavBarSizing.floating,
                        NavBarSizing.fullWidth,
                      ])
                        ChoiceChip(
                          label: Text(sizing.name),
                          selected: _sizing == sizing,
                          onSelected: (_) => setState(() => _sizing = sizing),
                        ),
                    ],
                  ),
                ),
                _Section(
                  title: 'Items: $_itemCount',
                  child: Slider(
                    value: _itemCount.toDouble(),
                    min: 2,
                    max: 4,
                    divisions: 2,
                    label: '$_itemCount',
                    onChanged: (value) => setState(() {
                      _itemCount = value.round();
                      if (_index >= _itemCount) _index = _itemCount - 1;
                    }),
                  ),
                ),
                _Section(
                  title: 'Accent',
                  child: Row(
                    children: <Widget>[
                      for (final color in _accents)
                        GestureDetector(
                          onTap: () => setState(() => _accent = color),
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _accent == color
                                    ? scheme.onSurface
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show action buttons'),
                  value: _showActions,
                  onChanged: (value) => setState(() => _showActions = value),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected: ${_items[_index].label}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: AdvancedGlassNavBar(
        items: _items,
        currentIndex: _index,
        onTap: (index) => setState(() => _index = index),
        onReselect: (index) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reselected ${_items[index].label}'),
            duration: const Duration(milliseconds: 900),
          ),
        ),
        theme: theme,
        labelBehavior: _behavior,
        sizing: _sizing,
        leadingActions: _showActions
            ? <GlassActionButton>[
                GlassActionButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  semanticLabel: 'Back',
                  nativeSymbolName: 'chevron.backward',
                  size: 56,
                  onPressed: () {},
                ),
              ]
            : const <GlassActionButton>[],
      ),
    );
  }
}

/// A colourful backdrop, so the blur has something worth blurring.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF7B2FF7),
            Color(0xFFF107A3),
            Color(0xFFFFB86C),
          ],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
