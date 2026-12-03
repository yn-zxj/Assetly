import 'dart:ui' as ui;

import 'package:assetly/src/app.dart';
import 'package:assetly/src/data/app_database.dart';
import 'package:assetly/src/services/notification_service.dart';
import 'package:assetly/src/state/app_controller.dart';
import 'package:assetly/src/ui/screens/theme_screen.dart';
import 'package:assetly/src/ui/widgets/common.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Db extends AppDatabase {
  @override
  Future<String?> getSetting(String key) async => null;
}

void main() {
  testWidgets(
    'theme page fades the preview while Android stretches it',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      tester.view.devicePixelRatio = 2.625;
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.padding = const FakeViewPadding(top: 63, bottom: 63);
      addTearDown(() {
        tester.view.resetDevicePixelRatio();
        tester.view.resetPhysicalSize();
        tester.view.resetPadding();
      });
      final controller = AppController(_Db(), NotificationService());
      controller.loading = false;
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: AssetlyApp(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('设置').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('主题与外观'));
      await tester.pumpAndSettle();
      final list = find.descendant(
        of: find.byType(ThemeScreen),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(list).position;
      final fade = find.descendant(
        of: find.byType(ThemeScreen),
        matching: find.byType(ScrollEdgeFade),
      );
      expect(fade, findsOneWidget);
      expect(position.maxScrollExtent, 0);
      final gesture = await tester.startGesture(tester.getCenter(list));
      await gesture.moveBy(const Offset(0, -30));
      await gesture.moveBy(const Offset(0, -340));
      await tester.pump();
      expect(position.extentBefore, 0);
      expect(
        tester
            .widget<StretchEffect>(find.byType(StretchEffect))
            .stretchStrength,
        lessThan(0),
      );
      final viewport = tester.getRect(fade);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final samples = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          final pixels = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          int redAt(double x, double y) =>
              pixels.getUint8((y.round() * image.width + x.round()) * 4);
          return [
            redAt(viewport.left + 5, viewport.top + 2),
            redAt(viewport.left + 24, viewport.top + 2),
            redAt(viewport.left + 24, viewport.top + 16),
          ];
        } finally {
          image.dispose();
        }
      }))!;
      expect(samples[2] - samples[0], greaterThan(10));
      expect(samples[1] - samples[0], inInclusiveRange(1, 7));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('深色'), findsOneWidget);
      await tester.tap(find.text('深色'));
      await tester.pumpAndSettle();
      expect(controller.themeMode, ThemeMode.dark);
      expect(find.text('主题与外观'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
