import 'package:context_menu_kit/context_menu_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _screen = Size(400, 800);

class _Header implements CustomMenuItem {
  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: 120, height: 40, child: Text('header'));
}

void main() {
  late List<String> events;

  setUp(() => events = []);

  Future<void> pump(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
    List<MenuItem>? items,
    List<CustomMenuItem>? customItems,
  }) async {
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Directionality(
            textDirection: direction,
            child: ContextMenu(
              onMenuShown: () => events.add('shown'),
              onMenuDismissed: () => events.add('dismissed'),
              items: customItems != null
                  ? null
                  : items ??
                        [
                          MenuItem(
                            title: 'Copy',
                            icon: Icons.copy,
                            onTap: () => events.add('copy'),
                          ),
                          MenuItem(
                            title: 'Off',
                            enabled: false,
                            onTap: () => events.add('off'),
                          ),
                        ],
              customItems: customItems,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The full-screen child would otherwise win the tap that opens the menu.
  Future<void> openAt(WidgetTester tester, Offset at) async {
    final gesture = await tester.startGesture(at);
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.up();
    await tester.pump();
    await tester.pump();
  }

  Rect menu(WidgetTester tester) =>
      tester.getRect(find.byType(MenuContent).last);

  testWidgets('a tap outside closes the menu and reaches nothing under it', (
    tester,
  ) async {
    var under = 0;
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                left: 0,
                top: 600,
                child: TextButton(
                  onPressed: () => under++,
                  child: const Text('under'),
                ),
              ),
              ContextMenu(
                onMenuDismissed: () => events.add('dismissed'),
                items: [MenuItem(title: 'Copy', onTap: () {})],
                child: const Text('open'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('under'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(under, 0);
    expect(events, ['dismissed']);
    expect(find.byType(MenuContent), findsNothing);
  });

  testWidgets('nothing under an open menu scrolls or takes a long press', (
    tester,
  ) async {
    var held = 0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ContextMenu(
                items: [MenuItem(title: 'Copy', onTap: () {})],
                child: const Text('open'),
              ),
              Expanded(
                child: ListView(
                  controller: scroll,
                  children: [
                    for (var i = 0; i < 40; i++)
                      ListTile(
                        title: Text('under $i'),
                        onLongPress: () => held++,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(600, 500), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.longPressAt(tester.getCenter(find.text('under 8')));
    await tester.pumpAndSettle();
    expect(held, 0);
    expect(scroll.offset, 0);
  });

  testWidgets('a tap on the menu that no row takes keeps it open', (
    tester,
  ) async {
    await pump(tester);
    await openAt(tester, const Offset(50, 100));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuContent), findsOneWidget);
    expect(events, ['shown']);
  });

  testWidgets('a row closes the menu and runs', (tester) async {
    await pump(tester);
    await openAt(tester, const Offset(50, 100));
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuContent), findsNothing);
    expect(events, ['shown', 'dismissed', 'copy']);
  });

  testWidgets('custom items still paint themselves', (tester) async {
    await pump(tester, customItems: [_Header()]);
    await openAt(tester, const Offset(50, 100));
    expect(find.text('header'), findsOneWidget);
  });

  testWidgets('opens at the touch point toward the end edge', (tester) async {
    await pump(tester);
    await openAt(tester, const Offset(200, 300));
    expect(menu(tester).topLeft, const Offset(200, 300));
  });

  testWidgets('mirrors in right-to-left', (tester) async {
    await pump(tester, direction: TextDirection.rtl);
    await openAt(tester, const Offset(200, 300));
    expect(menu(tester).topRight, const Offset(200, 300));
    expect(
      tester.getCenter(find.byIcon(Icons.copy)).dx,
      greaterThan(tester.getCenter(find.text('Copy')).dx),
    );
  });

  testWidgets('stays above the keyboard', (tester) async {
    await pump(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    await openAt(tester, const Offset(50, 480));
    expect(menu(tester).bottom, lessThanOrEqualTo(800 - 300));
  });

  testWidgets('is clamped on its first frame and shown once', (tester) async {
    await pump(tester);
    await tester.tapAt(const Offset(395, 795));
    await tester.pump();
    expect(menu(tester).right, lessThanOrEqualTo(390));
    expect(menu(tester).bottom, lessThanOrEqualTo(790));
    await tester.pumpAndSettle();
    expect(events, ['shown']);
  });

  testWidgets('a menu taller than the screen scrolls inside it', (
    tester,
  ) async {
    await pump(
      tester,
      items: [
        for (var i = 0; i < 30; i++) MenuItem(title: 'row $i', onTap: () {}),
      ],
    );
    await openAt(tester, const Offset(50, 400));
    expect(menu(tester).top, 10);
    expect(menu(tester).bottom, 790);
    expect(tester.takeException(), isNull);
  });

  for (final direction in TextDirection.values) {
    testWidgets('a submenu opens beside its row and closes too ($direction)', (
      tester,
    ) async {
      await pump(
        tester,
        direction: direction,
        items: [
          MenuItem(
            title: 'Share',
            onTap: () {},
            subItems: [
              MenuItem(title: 'Link', onTap: () => events.add('link')),
            ],
          ),
        ],
      );
      // Far enough from the end edge for both menus to fit side by side.
      final x = direction == TextDirection.ltr ? 100.0 : 300.0;
      await openAt(tester, Offset(x, 300));
      final root = menu(tester);
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      final sub = menu(tester);
      if (direction == TextDirection.ltr) {
        expect(sub.left, root.right);
      } else {
        expect(sub.right, root.left);
      }
      await tester.tap(find.text('Link'));
      await tester.pumpAndSettle();
      expect(events, ['shown', 'link']);

      await tester.tapAt(const Offset(5, 790));
      await tester.pumpAndSettle();
      expect(find.byType(MenuContent), findsNothing);
      expect(events, ['shown', 'link', 'dismissed']);
    });
  }
}
