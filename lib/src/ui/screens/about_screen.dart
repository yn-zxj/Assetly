import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app.dart';
import '../../data/app_database.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import '../widgets/update_dialog.dart';

class _LogLine {
  const _LogLine(this.time, this.tag, this.message, {this.accent = false});

  final String time;
  final String tag;
  final String message;
  final bool accent;
}

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final String _mountedAt = _formatTime(DateTime.now());
  final List<_LogLine> _sessionLogs = [];
  final ScrollController _logScroll = ScrollController();

  @override
  void dispose() {
    _logScroll.dispose();
    super.dispose();
  }

  static String _formatTime(DateTime dt) => DateFormat('HH:mm:ss').format(dt);

  List<_LogLine> _buildLogs(AppController state) {
    final versionLabel = state.buildNumber.isEmpty
        ? state.displayVersion
        : '${state.displayVersion}+${state.buildNumber}';
    final updateMessage = state.checkingForUpdates
        ? 'Checking GitHub Releases...'
        : state.availableUpdate != null
        ? 'Update available: ${state.availableUpdate!.tagName}'
        : state.updateError != null
        ? 'Check error: ${state.updateError}'
        : state.checkedForUpdates
        ? 'Up to date ($versionLabel)'
        : 'GitHub Releases check idle';
    final updateTime = state.lastUpdateCheck == null
        ? _mountedAt
        : _formatTime(state.lastUpdateCheck!);
    return [
      _LogLine(
        _mountedAt,
        'APP',
        'Assetly $versionLabel · theme=${state.themeMode.name} · heroMotion=${state.heroMotionEnabled ? 'on' : 'off'}',
      ),
      _LogLine(
        _mountedAt,
        'DB',
        'SQLite WAL mounted · schema v${AppDatabase.schemaVersion}',
      ),
      _LogLine(
        _mountedAt,
        'DATA',
        '${state.items.length} items (${state.activeCount} active) · ${state.medicines.length} medicines · ${state.locations.length} spaces · ${state.categories.length} categories',
      ),
      _LogLine(
        _mountedAt,
        'ALARM',
        '${state.takingMedicines.length} active schedules · ${state.takenMedicineIdsToday.length} taken today',
        accent: state.takingMedicines.isNotEmpty,
      ),
      _LogLine(
        _mountedAt,
        'AI',
        'Model mode: ${state.separateAiModels ? 'separate (text/vision)' : 'shared'} · vision 768px JPEG 80%',
      ),
      _LogLine(_mountedAt, 'SYNC', 'WebDAV & JSON v0.3.3 backup ready'),
      _LogLine(
        updateTime,
        'UPD',
        updateMessage,
        accent: state.availableUpdate != null,
      ),
      ..._sessionLogs,
    ];
  }

  String _updateSubtitle(AppController state) {
    if (state.checkingForUpdates) return '正在查询 GitHub Releases…';
    if (state.availableUpdate != null) {
      return '发现 ${state.availableUpdate!.tagName}，点击查看更新';
    }
    if (state.updateError != null) return state.updateError!;
    if (state.checkedForUpdates) return '当前已是最新版本';
    return '自动检查 GitHub 发布的新版本';
  }

  Future<void> _checkForUpdates(
    BuildContext context,
    AppController state,
  ) async {
    setState(() {
      _sessionLogs.add(
        _LogLine(
          _formatTime(DateTime.now()),
          'UPD',
          'Manual update check triggered',
        ),
      );
    });
    final release = await state.checkForUpdates(force: true);
    if (!mounted) return;
    setState(() {
      _sessionLogs.add(
        _LogLine(
          _formatTime(DateTime.now()),
          'UPD',
          release != null
              ? 'Release found: ${release.tagName}'
              : state.updateError != null
              ? 'Update check failed: ${state.updateError}'
              : 'Verified latest (${state.displayVersion})',
          accent: release != null,
        ),
      );
    });
    if (!context.mounted) return;
    if (release != null) {
      await showAppUpdateDialog(
        context,
        release: release,
        currentVersion: state.appVersion,
      );
      return;
    }
    showTopNotice(context, state.updateError ?? '当前已是最新版本');
  }

  Future<void> _copyLogs(BuildContext context, List<_LogLine> logs) async {
    final text = [
      '物语 Assetly 运行日志',
      for (final log in logs) '${log.time} [${log.tag}] ${log.message}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      showTopNotice(context, '运行日志已复制到剪贴板');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final versionLabel = state.buildNumber.isEmpty
        ? state.displayVersion
        : '${state.displayVersion} (+${state.buildNumber})';
    final logs = _buildLogs(state);

    return Scaffold(
      appBar: subPageAppBar(context, title: '关于物语'),
      body: VerticalEdgeFade(
        child: ListView(
          padding: pagePadding,
          children: [
            ShadCard(
              child: Column(
                children: [
                  ClipRRect(
                    // The asset already ships rounded, transparent corners; do not paint a
                    // fills/colour behind it or those transparent corners show as a dark,
                    // ragged ring. Just clip with the same radius and render at high quality.
                    borderRadius: BorderRadius.circular(AppCorner.lg),
                    child: Image.asset(
                      'assets/app-icon.png',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (context, error, stack) => SizedBox(
                        width: 64,
                        height: 64,
                        child: Icon(
                          LucideIcons.packageCheck,
                          color: Theme.of(context).colorScheme.primary,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('物语', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Semantics(
                    button: true,
                    label: '${state.displayVersion}，打开物语开源项目',
                    child: Tooltip(
                      message: '打开 GitHub 开源项目',
                      child: InkWell(
                        onTap: () => _openProject(context),
                        borderRadius: BorderRadius.circular(AppCorner.full),
                        child: AppBadge(
                          '${state.displayVersion} · Stable',
                          icon: LucideIcons.externalLink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '主打极简克制美学、全景家庭物品生命周期与原生精准服药提醒的资产管理工具。',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ShadCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SettingRow(
                    icon: LucideIcons.refreshCw,
                    title: '检查更新',
                    subtitle: _updateSubtitle(state),
                    onTap: state.checkingForUpdates
                        ? null
                        : () => _checkForUpdates(context, state),
                    trailing: state.checkingForUpdates
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : state.availableUpdate != null
                        ? AppBadge(
                            state.availableUpdate!.tagName,
                            color: context.colors.primary,
                          )
                        : null,
                  ),
                  const Hairline(),
                  SettingRow(
                    icon: LucideIcons.scale,
                    title: '开源许可',
                    subtitle: 'MIT License 及第三方开源组件声明',
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: '物语 Assetly',
                      applicationVersion: versionLabel,
                      applicationLegalese: 'MIT License · Local-First',
                    ),
                    chevron: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const SectionTitle('技术架构与数据协议'),
            ShadCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const _AboutRow('兼容桌面端', 'v0.3.3 SQLite / JSON'),
                  const Hairline(),
                  const _AboutRow(
                    '本地引擎',
                    'SQLite WAL · schema v${AppDatabase.schemaVersion}',
                  ),
                  const Hairline(),
                  const _AboutRow('准时提醒', 'Android Exact Alarm'),
                  const Hairline(),
                  const _AboutRow('云端同步', 'WebDAV 自有服务端'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionTitle(
              '运行日志',
              trailing: TextButton.icon(
                onPressed: () => _copyLogs(context, logs),
                icon: const Icon(LucideIcons.copy, size: 14),
                label: const Text('复制'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ),
            ),
            ShadCard(
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: context.isDark
                  ? const Color(0xFF141418)
                  : context.colors.muted,
              child: Scrollbar(
                controller: _logScroll,
                scrollbarOrientation: ScrollbarOrientation.bottom,
                child: SingleChildScrollView(
                  controller: _logScroll,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: logs
                        .map(
                          (log) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  log.time,
                                  softWrap: false,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: TextStyle(
                                    color: context.colors.mutedForeground,
                                    fontSize: 10.5,
                                    fontFamily: 'monospace',
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    '[${log.tag}]',
                                    softWrap: false,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    style: TextStyle(
                                      color: log.accent
                                          ? context.colors.primary
                                          : context.colors.mutedForeground,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                                Text(
                                  log.message,
                                  softWrap: false,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                    fontSize: 10.5,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'MIT License · 数据归用户所有 · Local-First',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 6),
            Text(
              '图标素材：3D Clay（自研 Three.js 渲染）· Lucide Icons（ISC）',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProject(BuildContext context) async {
    try {
      final opened = await launchUrl(
        Uri.parse('https://github.com/yn-zxj/Assetly'),
        mode: LaunchMode.externalApplication,
      );
      if (context.mounted && !opened) {
        showTopNotice(context, '无法打开 GitHub 项目地址');
      }
    } catch (_) {
      if (context.mounted) showTopNotice(context, '无法打开 GitHub 项目地址');
    }
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(13),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}
