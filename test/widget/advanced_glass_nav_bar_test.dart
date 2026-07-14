import 'package:advanced_glass_nav_bar/advanced_glass_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _items = <GlassNavItem>[
  GlassNavItem(icon: Icon(Icons.home), label: 'Home'),
  GlassNavItem(icon: Icon(Icons.search), label: 'Search'),
  GlassNavItem(
    icon: Icon(Icons.person),
    label: 'Profile',
    badge: GlassBadge.count(3),
  ),
];

Widget host(Widget bar, {TextScaler textScaler = TextScaler.noScaling}) {
  return MediaQuery(
    data: MediaQueryData(textScaler: textScaler),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: MaterialApp(home: Scaffold(bottomNavigationBar: bar)),
    ),
  );
}

/// A bar wired to local state, so selection actually changes on tap.
class _Harness extends StatefulWidget {
  const _Harness({
    this.behavior = LabelBehavior.selectedTrailing,
    this.onTap,
    this.onReselect,
  });

  final LabelBehavior behavior;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return host(
      AdvancedGlassNavBar(
        items: _items,
        currentIndex: _index,
        labelBehavior: widget.behavior,
        renderMode: GlassRenderMode.flutterOnly,
        enableHaptics: false,
        onTap: (index) {
          widget.onTap?.call(index);
          setState(() => _index = index);
        },
        onReselect: widget.onReselect,
      ),
    );
  }
}

void main() {
  group('rendering', () {
    testWidgets('renders with no theme at all', (tester) async {
      await tester.pumpWidget(
        host(
          AdvancedGlassNavBar(
            items: _items,
            currentIndex: 0,
            onTap: (_) {},
            renderMode: GlassRenderMode.flutterOnly,
          ),
        ),
      );

      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byType(AdvancedGlassNavBar), findsOneWidget);
    });

    testWidgets(
      'selectedTrailing reveals the selected label and hides others',
      (tester) async {
        await tester.pumpWidget(const _Harness());
        await tester.pumpAndSettle();

        // Every label stays in the tree; an unselected one is clipped to zero
        // width by its Align, which is what lets it open without a relayout.
        double revealOf(String label) {
          final align = tester.widget<Align>(
            find
                .ancestor(of: find.text(label), matching: find.byType(Align))
                .first,
          );
          return align.widthFactor!;
        }

        expect(revealOf('Home'), 1);
        expect(revealOf('Search'), 0);
        expect(revealOf('Profile'), 0);
      },
    );

    testWidgets('iconOnly renders no labels', (tester) async {
      await tester.pumpWidget(const _Harness(behavior: LabelBehavior.iconOnly));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsNothing);
      expect(find.byIcon(Icons.home), findsOneWidget);
    });

    testWidgets('alwaysBelow renders every label', (tester) async {
      await tester.pumpWidget(
        const _Harness(behavior: LabelBehavior.alwaysBelow),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('every label behavior lays out without overflowing', (
      tester,
    ) async {
      for (final behavior in LabelBehavior.values) {
        await tester.pumpWidget(_Harness(behavior: behavior));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'behavior: $behavior');
      }
    });

    testWidgets('renders the badge', (tester) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
    });
  });

  group('interaction', () {
    testWidgets('tapping an item reports its index', (tester) async {
      final taps = <int>[];
      await tester.pumpWidget(_Harness(onTap: taps.add));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expect(taps, <int>[1]);
    });

    testWidgets('tapping the selected item fires onReselect, not onTap', (
      tester,
    ) async {
      final taps = <int>[];
      final reselects = <int>[];
      await tester.pumpWidget(
        _Harness(onTap: taps.add, onReselect: reselects.add),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();

      expect(taps, isEmpty);
      expect(reselects, <int>[0]);
    });

    testWidgets('the selection animation settles', (tester) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Mid-flight, then settled: neither may throw or leave a pending frame.
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('the pill grows as the label reveals, and the old one closes', (
      tester,
    ) async {
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      double revealOf(String label) {
        final align = tester.widget<Align>(
          find
              .ancestor(of: find.text(label), matching: find.byType(Align))
              .first,
        );
        return align.widthFactor!;
      }

      await tester.tap(find.byIcon(Icons.search));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 170));

      // Mid-flight both labels are partly open: the outgoing one is collapsing
      // while the incoming one expands. This is the crossfade that keeps the
      // pill's width continuous.
      expect(revealOf('Search'), greaterThan(0));
      expect(revealOf('Search'), lessThan(1));
      expect(revealOf('Home'), greaterThan(0));
      expect(revealOf('Home'), lessThan(1));

      await tester.pumpAndSettle();

      expect(revealOf('Search'), 1);
      expect(revealOf('Home'), 0);
    });
  });

  group('accessibility', () {
    testWidgets('each item is a selectable semantic button', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(const _Harness());
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byIcon(Icons.home)),
        matchesSemantics(
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          label: 'Home',
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );

      handle.dispose();
    });

    testWidgets('every tap target clears 48x48', (tester) async {
      await tester.pumpWidget(const _Harness(behavior: LabelBehavior.iconOnly));
      await tester.pumpAndSettle();

      for (final icon in <IconData>[Icons.home, Icons.search, Icons.person]) {
        final size = tester.getSize(
          find
              .ancestor(
                of: find.byIcon(icon),
                matching: find.byType(GestureDetector),
              )
              .first,
        );
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('survives 200% text scale without overflowing', (tester) async {
      await tester.pumpWidget(
        host(
          AdvancedGlassNavBar(
            items: _items,
            currentIndex: 0,
            onTap: (_) {},
            renderMode: GlassRenderMode.flutterOnly,
          ),
          textScaler: const TextScaler.linear(2),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('reduced motion', () {
    testWidgets('jumps straight to the end state', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: host(
            AdvancedGlassNavBar(
              items: _items,
              currentIndex: 1,
              onTap: (_) {},
              renderMode: GlassRenderMode.flutterOnly,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(AdvancedGlassNavBar), findsOneWidget);
    });
  });

  group('theming', () {
    testWidgets('inherits from a GlassNavBarTheme ancestor', (tester) async {
      await tester.pumpWidget(
        GlassNavBarTheme(
          data: const GlassNavBarThemeData(accent: Color(0xFF00FF00)),
          child: host(
            AdvancedGlassNavBar(
              items: _items,
              currentIndex: 0,
              onTap: (_) {},
              renderMode: GlassRenderMode.flutterOnly,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final icon = tester.widget<Icon>(find.byIcon(Icons.home));
      expect(icon.color, isNull); // colour comes from the ambient IconTheme

      final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.home)));
      expect(iconTheme.color, const Color(0xFF00FF00));
    });
  });
}
