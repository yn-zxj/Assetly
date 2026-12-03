import 'package:assetly/src/ui/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons/lucide_icons.dart';

void main() {
  testWidgets('提示信息显示在状态栏下方、带有倒计时细线并自动消失', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 30);
    addTearDown(() => tester.view.resetPadding());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => showTopNotice(context, '操作完成'),
                  child: const Text('显示提示'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('显示提示'));
    await tester.pump(const Duration(milliseconds: 260));

    final positioned = tester.widget<Positioned>(
      find.byKey(const ValueKey('top-notice')),
    );
    final logicalSafeTop =
        tester.view.padding.top / tester.view.devicePixelRatio;
    expect(positioned.top, logicalSafeTop + 10);
    expect(find.text('操作完成'), findsOneWidget);
    expect(find.byKey(const ValueKey('top-notice-countdown')), findsOneWidget);
    expect(find.byIcon(LucideIcons.check), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('操作完成'), findsNothing);
  });

  testWidgets('提示信息支持上滑提前关闭并自动识别语义图标', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => showTopNotice(context, '云同步失败，请检查配置'),
                child: const Text('触发错误提示'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('触发错误提示'));
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.byIcon(LucideIcons.xCircle), findsOneWidget);

    await tester.fling(find.text('云同步失败，请检查配置'), const Offset(0, -120), 600);
    await tester.pumpAndSettle();
    expect(find.text('云同步失败，请检查配置'), findsNothing);
  });
}
