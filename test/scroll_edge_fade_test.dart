import 'dart:ui' as ui;

import 'package:assetly/src/theme/assetly_theme.dart';
import 'package:assetly/src/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'keeps both fades at rest, while scrolling, and when content fits',
    (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final boundaryKey = GlobalKey();

      Future<void> showContent(double height) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: ScrollEdgeFade(
                    axis: Axis.vertical,
                    child: SingleChildScrollView(
                      controller: controller,
                      child: SizedBox(
                        height: height,
                        child: const ColoredBox(color: Colors.red),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<List<int>> edgeAlphas() async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          try {
            final pixels = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            return [
              for (final y in [1, 13, 86, 98])
                pixels.getUint8((y * image.width + 50) * 4 + 3),
            ];
          } finally {
            image.dispose();
          }
        }))!;
      }

      Future<void> expectBothFades() async {
        final edges = await edgeAlphas();
        expect(edges.first, lessThan(64));
        expect(edges.sublist(1, 3), everyElement(255));
        expect(edges.last, lessThan(64));
      }

      await showContent(300);
      await expectBothFades();

      controller.jumpTo(100);
      await tester.pumpAndSettle();
      await expectBothFades();

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      await expectBothFades();

      await showContent(100);
      expect(controller.position.maxScrollExtent, 0);
      await expectBothFades();
    },
  );

  testWidgets('fades the selected option background at the sheet edge', (
    tester,
  ) async {
    final boundaryKey = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: AssetlyTheme.light(Colors.teal),
        scrollBehavior: const AssetlyScrollBehavior(),
        builder: (context, child) =>
            RepaintBoundary(key: boundaryKey, child: child),
        home: Scaffold(
          body: AppSelectField<int>(
            label: 'Category',
            value: 2,
            options: [
              for (var i = 0; i < 20; i++) SelectOption(i, 'Option $i'),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();

    final viewport = tester.getRect(find.byType(ScrollEdgeFade));
    final selected = tester.getRect(find.widgetWithText(ListTile, 'Option 2'));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    scroll.position.jumpTo(selected.top - viewport.top + 8);
    await tester.pumpAndSettle();

    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final samples = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int redAt(double x, double y) =>
            pixels.getUint8((y.round() * image.width + x.round()) * 4);
        return [
          redAt(viewport.left + 4, viewport.top + 1),
          redAt(viewport.center.dx, viewport.top + 1),
          redAt(viewport.center.dx, viewport.top + 16),
        ];
      } finally {
        image.dispose();
      }
    }))!;
    expect(samples[0] - samples[2], greaterThan(10));
    expect(samples[0] - samples[1], lessThan(5));
  });
}
