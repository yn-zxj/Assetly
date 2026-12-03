import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app.dart';
import '../../data/app_database.dart';
import '../../services/notification_service.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'ai_settings_screen.dart';
import 'category_management_screen.dart';
import 'theme_screen.dart';
import 'webdav_screen.dart';

/// Settings laid out like FlClash's 工具 page: quiet labels with thin line
/// icons above white cards, one 56dp row per entry, hairlines inset to the
/// text and a chevron on anything that opens another page.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListView(
      padding: pagePadding,
      children: [
        BigPageHeader(
          title: '设置',
          caption:
              '物语 ${state.displayVersion} · 本地优先 · SQLite v${AppDatabase.schemaVersion}',
        ),
        StaggeredEntry(
          index: 0,
          child: SettingSection(
            icon: LucideIcons.slidersHorizontal,
            label: '常规与外观',
            children: [
              SettingRow(
                icon: LucideIcons.palette,
                title: '主题与外观',
                subtitle: '深浅模式、主题色彩与首页动态光影',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ThemeScreen()),
                ),
                trailing: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: state.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.tags,
                title: '分类管理',
                subtitle: '管理资产分类和药品分类',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CategoryManagementScreen(),
                  ),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.cloud,
                title: 'WebDAV 云同步',
                subtitle: '坚果云等兼容服务 · 账号存于系统安全区',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const WebDavScreen()),
                ),
                chevron: true,
              ),
              SettingRow(
                icon: LucideIcons.archiveRestore,
                title: '备份与恢复',
                subtitle: '导入或导出 JSON 备份文件',
                onTap: () => _backupSheet(context),
                chevron: true,
              ),
            ],
          ),
        ),
        StaggeredEntry(
          index: 1,
          child: SettingSection(
            icon: LucideIcons.sparkles,
            label: 'AI 智能网关',
            children: [
              SettingRow(
                icon: LucideIcons.gitBranch,
                title: '双模型分离',
                subtitle: state.separateAiModels
                    ? '已开启：文本模型与图文模型分别配置'
                    : '关闭时文本与图片识别共用一套模型',
                trailing: Switch(
                  value: state.separateAiModels,
                  onChanged: state.setAiModelMode,
                ),
              ),
              SettingRow(
                icon: LucideIcons.bot,
                title: state.separateAiModels ? '配置文本与图文模型' : '配置大模型',
                subtitle: 'OpenAI 兼容协议 · 保存前可测试连接',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AiSettingsScreen(separate: state.separateAiModels),
                  ),
                ),
                chevron: true,
              ),
            ],
          ),
        ),
        StaggeredEntry(
          index: 2,
          child: SettingSection(
            icon: LucideIcons.bellRing,
            label: '服药提醒',
            children: [
              SettingRow(
                icon: LucideIcons.alarmClock,
                title: '精确闹钟与通知权限',
                subtitle: '后台与锁屏状态下准时唤醒',
                trailing: FilledButton(
                  onPressed: () async {
                    final ok = await state.enableReminders();
                    if (context.mounted) {
                      showTopNotice(
                        context,
                        ok ? '精准提醒已开启' : '未获得完整权限，请在系统设置中开启',
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(50, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('授权', style: TextStyle(fontSize: 11)),
                ),
              ),
              if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                _BackgroundBatteryRow(notifications: state.notifications),
              SettingRow(
                icon: LucideIcons.lock,
                title: '锁屏快捷打卡',
                subtitle: '通知中心直接完成服药记录',
                trailing: const AppBadge('支持', color: Color(0xFF10B981)),
              ),
            ],
          ),
        ),
        StaggeredEntry(
          index: 3,
          child: SettingSection(
            icon: LucideIcons.info,
            label: '应用信息',
            children: [
              SettingRow(
                icon: LucideIcons.packageCheck,
                title: '关于物语',
                subtitle: state.availableUpdate != null
                    ? '${state.displayVersion} · 发现新版本 ${state.availableUpdate!.tagName}'
                    : '${state.displayVersion} · 检查更新与运行日志',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
                trailing: state.availableUpdate != null
                    ? AppBadge(
                        state.availableUpdate!.tagName,
                        color: context.colors.primary,
                      )
                    : null,
                chevron: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _backupSheet(BuildContext context) async {
    await showAssetlySheet(
      context,
      ListView(
        padding: sheetPadding,
        shrinkWrap: true,
        children: [
          const SheetHeader(
            title: '备份与恢复',
            subtitle: 'JSON 备份兼容旧版 /assetly-backup.json',
          ),
          SettingSection(
            icon: LucideIcons.hardDrive,
            label: '本地文件',
            children: [
              SettingRow(
                icon: LucideIcons.fileDown,
                title: '导入 JSON 备份',
                subtitle: '按 ID 合并，相同记录以文件为准',
                onTap: () {
                  Navigator.pop(context);
                  _import(context);
                },
              ),
              SettingRow(
                icon: LucideIcons.share2,
                title: '导出备份文件',
                subtitle: '生成并分享 assetly-backup.json',
                onTap: () {
                  Navigator.pop(context);
                  _export(context);
                },
              ),
            ],
          ),
        ],
      ),
      maxHeight: .62,
    );
  }

  Future<void> _export(BuildContext context) async {
    try {
      final state = AppScope.of(context);
      final json = await state.database.exportJson(
        appVersion: state.appVersion,
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/assetly-backup.json');
      await file.writeAsString(json);
      await Share.shareXFiles([XFile(file.path)], text: '物语本地数据备份');
    } catch (e) {
      if (context.mounted) {
        showTopNotice(context, '导出失败：$e');
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final state = AppScope.of(context);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null) return;
      final selected = result.files.single;
      final bytes = selected.bytes ?? await File(selected.path!).readAsBytes();
      final counts = await state.database.importJson(utf8.decode(bytes));
      await state.refresh();
      if (context.mounted) {
        showTopNotice(context, '导入完成：成功 ${counts.$1}，失败 ${counts.$2}');
      }
    } catch (e) {
      if (context.mounted) {
        showTopNotice(context, '导入失败：$e');
      }
    }
  }
}

class _BackgroundBatteryRow extends StatefulWidget {
  const _BackgroundBatteryRow({required this.notifications});

  final NotificationService notifications;

  @override
  State<_BackgroundBatteryRow> createState() => _BackgroundBatteryRowState();
}

class _BackgroundBatteryRowState extends State<_BackgroundBatteryRow> {
  late final AppLifecycleListener _lifecycle;
  BackgroundBatteryStatus _status = BackgroundBatteryStatus.unknown;
  bool _openingSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshStatus);
    _refreshStatus();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    final status = await widget.notifications.getBackgroundBatteryStatus();
    if (mounted && status != _status) setState(() => _status = status);
  }

  Future<void> _openSettings() async {
    if (_openingSettings) return;
    _openingSettings = true;
    final opened = await widget.notifications.openBackgroundBatterySettings();
    _openingSettings = false;
    if (mounted && !opened) {
      showTopNotice(context, '请手动打开系统设置，在物语的应用信息中查找耗电行为控制');
    }
  }

  @override
  Widget build(BuildContext context) => SettingRow(
    icon: LucideIcons.batteryCharging,
    title: '后台运行与电池优化',
    subtitle: switch (_status) {
      BackgroundBatteryStatus.restricted => '系统已限制后台运行，点击调整',
      BackgroundBatteryStatus.exempt => '已排除系统电池优化',
      BackgroundBatteryStatus.optimized ||
      BackgroundBatteryStatus.unknown => '在耗电行为控制里选择不受限制',
    },
    onTap: _openSettings,
    chevron: true,
  );
}
