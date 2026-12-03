import 'package:assetly/src/services/update_service.dart';
import 'package:assetly/src/theme/assetly_theme.dart';
import 'package:assetly/src/ui/widgets/update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('更新弹窗正确渲染 Markdown 标题、加粗、行内代码与嵌套列表', (tester) async {
    const release = AppRelease(
      version: '1.6.0',
      tagName: 'v1.6.0',
      notes: '''
## 物语 Assetly v1.6.0

### 核心修复与新特性
- **原生精准服药提醒引擎**：采用 `AlarmManager.setAlarmClock` 准时唤醒。
  - 支持 Android 16 实况通知胶囊。
- 查看 [发布说明](https://github.com/yn-zxj/Assetly/releases/tag/v1.6.0)

### 安装包说明
- **推荐下载**：`Assetly-v1.6.0-android-arm64-v8a.apk`
''',
      releaseUrl: 'https://github.com/yn-zxj/Assetly/releases/tag/v1.6.0',
      publishedAt: null,
      downloadUrl:
          'https://github.com/yn-zxj/Assetly/releases/download/v1.6.0/Assetly-v1.6.0-android-arm64-v8a.apk',
      downloadVariant: 'ARM64 专用安装包',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AssetlyTheme.light(const Color(0xFF00A870)),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => showAppUpdateDialog(
                  context,
                  release: release,
                  currentVersion: '1.5.0',
                ),
                child: const Text('检查更新'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('检查更新'));
    await tester.pumpAndSettle();

    expect(find.text('发现新版本 v1.6.0'), findsOneWidget);
    expect(find.textContaining('核心修复与新特性', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('原生精准服药提醒引擎', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('AlarmManager.setAlarmClock', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Assetly-v1.6.0-android-arm64-v8a.apk',
        findRichText: true,
      ),
      findsOneWidget,
    );

    // Raw Markdown syntax markers should not appear verbatim.
    expect(find.textContaining('###', findRichText: true), findsNothing);
    expect(find.textContaining('**', findRichText: true), findsNothing);
    expect(find.textContaining('`', findRichText: true), findsNothing);
    expect(find.textContaining('[发布说明]', findRichText: true), findsNothing);
  });
}
