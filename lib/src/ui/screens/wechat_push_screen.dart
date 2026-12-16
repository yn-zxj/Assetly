import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../services/cloud_push_service.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';

/// Configures optional Cloudflare Worker + WeChat scheduled medication push so
/// reminders still arrive on time even when the phone kills the app process.
class WechatPushScreen extends StatefulWidget {
  const WechatPushScreen({super.key});

  @override
  State<WechatPushScreen> createState() => _WechatPushScreenState();
}

class _WechatPushScreenState extends State<WechatPushScreen> {
  final _workerUrl = TextEditingController();
  final _syncSecret = TextEditingController();
  final _webhookUrl = TextEditingController();
  final _token = TextEditingController();
  final _uid = TextEditingController();
  final _corpId = TextEditingController();
  final _agentId = TextEditingController();
  final _toUser = TextEditingController();
  final _apiBase = TextEditingController();

  bool _loaded = false;
  bool _enabled = false;
  WechatPushProvider _provider = WechatPushProvider.wecom;
  bool _notifyMedication = true;
  bool _notifyMedicineExpiry = true;
  bool _notifyMedicineLowStock = true;
  bool _notifyItemShelfLife = true;
  bool _notifyItemWarranty = true;
  String _digestTime = '09:00';
  int _lowStockThreshold = 5;
  bool _secretVisible = false;
  bool _tokenVisible = false;
  bool _busy = false;
  String? _statusMessage;
  bool? _statusOk;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final cfg = AppScope.of(context).cloudPushConfig;
    _enabled = cfg.enabled;
    _provider = cfg.provider;
    _notifyMedication = cfg.notifyMedication;
    _notifyMedicineExpiry = cfg.notifyMedicineExpiry;
    _notifyMedicineLowStock = cfg.notifyMedicineLowStock;
    _notifyItemShelfLife = cfg.notifyItemShelfLife;
    _notifyItemWarranty = cfg.notifyItemWarranty;
    _digestTime = cfg.digestTime.isEmpty ? '09:00' : cfg.digestTime;
    _lowStockThreshold = cfg.lowStockThreshold < 1 ? 5 : cfg.lowStockThreshold;
    _workerUrl.text = cfg.workerUrl;
    _syncSecret.text = cfg.syncSecret;
    _webhookUrl.text = cfg.webhookUrl;
    _token.text = cfg.token;
    _uid.text = cfg.uid;
    _corpId.text = cfg.corpId;
    _agentId.text = cfg.agentId;
    _toUser.text = cfg.toUser.isEmpty ? '@all' : cfg.toUser;
    _apiBase.text = cfg.apiBase;
  }

  @override
  void dispose() {
    _workerUrl.dispose();
    _syncSecret.dispose();
    _webhookUrl.dispose();
    _token.dispose();
    _uid.dispose();
    _corpId.dispose();
    _agentId.dispose();
    _toUser.dispose();
    _apiBase.dispose();
    super.dispose();
  }

  CloudPushConfig _draftConfig() => CloudPushConfig(
    enabled: _enabled,
    workerUrl: _workerUrl.text.trim(),
    syncSecret: _syncSecret.text.trim(),
    provider: _provider,
    webhookUrl: _webhookUrl.text.trim(),
    token: _token.text.trim(),
    uid: _uid.text.trim(),
    corpId: _corpId.text.trim(),
    agentId: _agentId.text.trim(),
    toUser: _toUser.text.trim().isEmpty ? '@all' : _toUser.text.trim(),
    apiBase: _apiBase.text.trim(),
    notifyMedication: _notifyMedication,
    notifyMedicineExpiry: _notifyMedicineExpiry,
    notifyMedicineLowStock: _notifyMedicineLowStock,
    notifyItemShelfLife: _notifyItemShelfLife,
    notifyItemWarranty: _notifyItemWarranty,
    digestTime: _digestTime,
    lowStockThreshold: _lowStockThreshold,
  );

  Future<void> _pickDigestTime() async {
    final parts = _digestTime.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.firstOrNull ?? '') ?? 9,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _digestTime =
          '${picked.hour.toString().padLeft(2, '0')}:'
          '${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  String? _validateChannel(CloudPushConfig config) {
    return switch (config.provider) {
      WechatPushProvider.workerEnv => null,
      WechatPushProvider.wecom || WechatPushProvider.customWebhook =>
        config.webhookUrl.isEmpty ? '请填写 Webhook 地址' : null,
      WechatPushProvider.wecomApp =>
        config.corpId.isEmpty ||
                config.agentId.isEmpty ||
                config.token.isEmpty
            ? '请完整填写企业 ID (CorpID)、应用 ID (AgentId) 与应用 Secret'
            : (int.tryParse(config.agentId) == null
                  ? '应用 ID (AgentId) 应为纯数字'
                  : null),
      WechatPushProvider.pushplus =>
        config.token.isEmpty ? '请填写 PushPlus Token' : null,
      WechatPushProvider.serverchan =>
        config.token.isEmpty ? '请填写 Server酱 SendKey' : null,
      WechatPushProvider.wxpusher =>
        config.token.isEmpty || config.uid.isEmpty
            ? '请填写 WxPusher 的 AppToken 和 UID'
            : null,
    };
  }

  void _setResult(bool ok, String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusOk = ok;
      _statusMessage = message;
    });
  }

  Future<void> _testHealth() async {
    final config = _draftConfig();
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final res = await AppScope.of(
        context,
      ).cloudPushService.checkHealth(config);
      _setResult(true, res.message);
    } catch (error) {
      _setResult(false, friendlyCloudPushError(error));
    }
  }

  Future<void> _save({bool syncNow = true}) async {
    final config = _draftConfig();
    if (config.enabled) {
      if (config.workerUrl.isEmpty) {
        _setResult(false, '请先填写 Cloudflare Worker 地址');
        return;
      }
      if (config.syncSecret.isEmpty) {
        _setResult(false, '请先填写同步密钥 (SYNC_SECRET)');
        return;
      }
      final channelErr = _validateChannel(config);
      if (channelErr != null) {
        _setResult(false, channelErr);
        return;
      }
    }

    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final state = AppScope.of(context);
    await state.saveCloudPushConfig(config);

    if (!config.enabled || !syncNow) {
      if (!mounted) return;
      setState(() => _busy = false);
      showTopNotice(
        context,
        config.enabled ? '微信定时推送配置已保存' : '已关闭微信定时推送',
      );
      return;
    }

    try {
      final res = await state.syncCloudPush(throwOnError: true);
      if (!mounted) return;
      final message = res?.message ?? '配置已保存并同步到云端';
      _setResult(true, message);
      showTopNotice(context, message);
    } catch (error) {
      _setResult(false, '配置已保存，但同步失败：${friendlyCloudPushError(error)}');
    }
  }

  Future<void> _syncNow() async {
    final config = _draftConfig().copyWith(enabled: true);
    if (!config.hasEndpoint) {
      _setResult(false, '请先填写 Worker 地址与同步密钥');
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final state = AppScope.of(context);
    try {
      final res = await state.cloudPushService.syncSchedule(
        config: config,
        medicines: state.medicines,
        todayLogs: state.todayMedicationLogs,
        items: state.items,
      );
      _setResult(true, res.message);
      if (mounted) showTopNotice(context, res.message);
    } catch (error) {
      _setResult(false, friendlyCloudPushError(error));
    }
  }

  Future<void> _sendTestWechat() async {
    final config = _draftConfig();
    if (!config.hasEndpoint) {
      _setResult(false, '请先填写 Worker 地址与同步密钥');
      return;
    }
    final channelErr = _validateChannel(config);
    if (channelErr != null) {
      _setResult(false, channelErr);
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    final state = AppScope.of(context);
    try {
      final res = await state.cloudPushService.sendTestPush(
        config,
        sample: state.takingMedicines.firstOrNull,
      );
      _setResult(true, res.message);
      if (mounted) showTopNotice(context, res.message);
    } catch (error) {
      _setResult(false, friendlyCloudPushError(error));
    }
  }

  Future<void> _showDeployGuide() async {
    await showAssetlySheet<void>(
      context,
      ListView(
        padding: sheetPadding,
        shrinkWrap: true,
        children: [
          const SheetHeader(
            title: '5 分钟免费部署指南',
            subtitle: '使用 Cloudflare Workers 免费套餐（每日 10 万次额度）',
          ),
          ShadCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GuideStep(
                  step: '1',
                  title: '部署仓库内置的 Worker',
                  detail:
                      '打开项目根目录 cloudflare-worker/，创建 KV 命名空间 ASSETLY_KV，并设置环境变量 SYNC_SECRET（自定义随机密码）。',
                ),
                const SizedBox(height: 12),
                _GuideStep(
                  step: '2',
                  title: '开启每分钟 Cron 触发器',
                  detail:
                      'wrangler.toml 已默认配置 crons = ["* * * * *"]，部署后云端每分钟自动核对用药时间，无需任何服务器或保活。',
                ),
                const SizedBox(height: 12),
                _GuideStep(
                  step: '3',
                  title: '选择微信推送通道',
                  detail:
                      '推荐「企业微信群机器人」（免费不限条数，微信内关注企业微信「微信插件」直接收消息）或「PushPlus」（个人免费每天 200 条）。',
                ),
                const SizedBox(height: 12),
                _GuideStep(
                  step: '4',
                  title: '填入地址并测试',
                  detail:
                      '把 Worker 域名和 SYNC_SECRET 填到本页，点击「保存并同步」即可。之后每次打开物语、改计划或打卡都会自动同步，已打卡的时段不会重复打扰。',
                ),
              ],
            ),
          ),
        ],
      ),
      maxHeight: .78,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final activeCount = state.takingMedicines
        .where((m) => m.slots.isNotEmpty && m.frequencyType != 'as_needed')
        .length;
    return SubPage(
      title: '微信定时推送',
      children: [
        ShadCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TintedIcon(
                icon: LucideIcons.messageCircle,
                size: 40,
                iconSize: 20,
                radius: AppCorner.md,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '关闭应用也能到点收微信',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '打开应用、改计划、录入物品或打卡时，自动将 $activeCount 项用药计划及药品/物品到期预警同步到 Cloudflare Worker，关闭应用也能按时推微信。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SettingSection(
          icon: LucideIcons.cloud,
          label: '云端调度服务',
          children: [
            SettingRow(
              icon: LucideIcons.power,
              title: '开启微信定时推送',
              subtitle: _enabled
                  ? '已开启 · 应用启动、切回前台与打卡时自动同步'
                  : '关闭后仅使用本机闹钟与日历提醒',
              trailing: Switch(
                value: _enabled,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _enabled = value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _workerUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Worker 地址',
                      hintText: 'https://assetly-reminder.your-name.workers.dev',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _syncSecret,
                    obscureText: !_secretVisible,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: '同步密钥 (SYNC_SECRET)',
                      hintText: '与 Worker 环境变量一致',
                      suffixIcon: IconButton(
                        tooltip: _secretVisible ? '隐藏密钥' : '显示密钥',
                        onPressed: () =>
                            setState(() => _secretVisible = !_secretVisible),
                        icon: Icon(
                          _secretVisible ? LucideIcons.eyeOff : LucideIcons.eye,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingSection(
          icon: LucideIcons.bellRing,
          label: '推送提醒范围',
          children: [
            SettingRow(
              icon: LucideIcons.pill,
              title: '定时用药提醒',
              subtitle: '按用药时段准点推送，已打卡自动跳过',
              trailing: Switch(
                value: _notifyMedication,
                onChanged: _busy
                    ? null
                    : (v) => setState(() => _notifyMedication = v),
              ),
            ),
            SettingRow(
              icon: LucideIcons.calendarX2,
              title: '药品临期与过期',
              subtitle: '提前 30/14/7/3/1 天与到期当天汇总推送',
              trailing: Switch(
                value: _notifyMedicineExpiry,
                onChanged: _busy
                    ? null
                    : (v) => setState(() => _notifyMedicineExpiry = v),
              ),
            ),
            SettingRow(
              icon: LucideIcons.packageMinus,
              title: '在服药品低库存',
              subtitle: '余量 ≤ $_lowStockThreshold 时提醒补货，同库存不重复打扰',
              trailing: Switch(
                value: _notifyMedicineLowStock,
                onChanged: _busy
                    ? null
                    : (v) => setState(() => _notifyMedicineLowStock = v),
              ),
            ),
            SettingRow(
              icon: LucideIcons.calendarClock,
              title: '物品保质期到期',
              subtitle: '食品/护肤/消耗品提前 30/14/7/3/1 天与当天提醒',
              trailing: Switch(
                value: _notifyItemShelfLife,
                onChanged: _busy
                    ? null
                    : (v) => setState(() => _notifyItemShelfLife = v),
              ),
            ),
            SettingRow(
              icon: LucideIcons.shieldAlert,
              title: '物品保修期到期',
              subtitle: '质保到期前 30/14/7/3/1 天与当天提醒排查售后',
              trailing: Switch(
                value: _notifyItemWarranty,
                onChanged: _busy
                    ? null
                    : (v) => setState(() => _notifyItemWarranty = v),
              ),
            ),
            if (_notifyMedicineExpiry ||
                _notifyMedicineLowStock ||
                _notifyItemShelfLife ||
                _notifyItemWarranty)
              SettingRow(
                icon: LucideIcons.clock3,
                title: '每日预警汇总时间',
                subtitle: '上述临期、保修与低库存合并为 1 条微信消息发送',
                onTap: _busy ? null : _pickDigestTime,
                trailing: AppBadge(_digestTime, icon: LucideIcons.clock3),
                chevron: true,
              ),
          ],
        ),
        SettingSection(
          icon: LucideIcons.send,
          label: '微信推送通道',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSelectField<WechatPushProvider>(
                    label: '推送服务',
                    value: _provider,
                    options: [
                      for (final p in WechatPushProvider.values)
                        SelectOption(p, p.label),
                    ],
                    onChanged: (value) => setState(() => _provider = value),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _provider.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (_provider == WechatPushProvider.wecom ||
                      _provider == WechatPushProvider.customWebhook) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _webhookUrl,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: _provider == WechatPushProvider.wecom
                            ? '企业微信机器人 Webhook URL'
                            : '自定义 Webhook URL',
                        hintText: _provider == WechatPushProvider.wecom
                            ? 'https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=...'
                            : 'https://example.com/webhook',
                      ),
                    ),
                  ],
                  if (_provider == WechatPushProvider.wecomApp) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _corpId,
                      decoration: const InputDecoration(
                        labelText: '企业 ID (CorpID)',
                        hintText: 'wwxxxxxxxxxxxxxxxx',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _agentId,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '应用 ID (AgentId)',
                        hintText: '如：1000002',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _token,
                      obscureText: !_tokenVisible,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: '应用 Secret (CorpSecret)',
                        suffixIcon: IconButton(
                          tooltip: _tokenVisible ? '隐藏' : '显示',
                          onPressed: () =>
                              setState(() => _tokenVisible = !_tokenVisible),
                          icon: Icon(
                            _tokenVisible
                                ? LucideIcons.eyeOff
                                : LucideIcons.eye,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _toUser,
                      decoration: const InputDecoration(
                        labelText: '接收成员 (ToUser，默认 @all)',
                        hintText: '@all 或指定成员 UserID',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _apiBase,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'API 反代地址（可选）',
                        hintText: '留空直连 https://qyapi.weixin.qq.com',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '提示：新版企业微信自建应用会校验「企业可信 IP」。若测试返回 60020 错误，可填入固定出口 IP 反代地址，或改用免可信 IP 的「企业微信群机器人」。',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (_provider == WechatPushProvider.pushplus ||
                      _provider == WechatPushProvider.serverchan ||
                      _provider == WechatPushProvider.wxpusher) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _token,
                      obscureText: !_tokenVisible,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: switch (_provider) {
                          WechatPushProvider.pushplus => 'PushPlus Token',
                          WechatPushProvider.serverchan => 'Server酱 SendKey',
                          WechatPushProvider.wxpusher => 'WxPusher AppToken',
                          _ => 'Token',
                        },
                        suffixIcon: IconButton(
                          tooltip: _tokenVisible ? '隐藏' : '显示',
                          onPressed: () =>
                              setState(() => _tokenVisible = !_tokenVisible),
                          icon: Icon(
                            _tokenVisible
                                ? LucideIcons.eyeOff
                                : LucideIcons.eye,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_provider == WechatPushProvider.wxpusher) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: _uid,
                      decoration: const InputDecoration(
                        labelText: 'WxPusher UID',
                        hintText: 'UID_xxxxxx',
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '密钥与推送凭据使用系统安全区加密保存，不会写入本地 JSON 备份。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (_statusMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 0),
            child: _StatusBanner(
              message: _statusMessage!,
              ok: _statusOk == true,
            ),
          )
        else if (state.lastCloudPushError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 0),
            child: _StatusBanner(
              message: '上次自动同步失败：${state.lastCloudPushError}',
              ok: false,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 14, 2, 0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : _testHealth,
                  child: Text(_busy ? '处理中…' : '测试连接'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _save(syncNow: true),
                  child: const Text('保存并同步'),
                ),
              ),
            ],
          ),
        ),
        SettingSection(
          icon: LucideIcons.wrench,
          label: '调试与部署',
          children: [
            SettingRow(
              icon: LucideIcons.refreshCw,
              title: '立即同步全部提醒计划',
              subtitle: state.lastCloudPushSync != null
                  ? '最近已同步 ${state.lastCloudPushSync!.syncedPlanCount} 项用药计划与预警数据'
                  : '立即将 $activeCount 项用药计划及药品/物品到期预警上传',
              onTap: _busy ? null : _syncNow,
            ),
            SettingRow(
              icon: LucideIcons.bellRing,
              title: '发送测试微信提醒',
              subtitle: '立即通过云端向微信发一条测试消息验证通道',
              onTap: _busy ? null : _sendTestWechat,
            ),
            SettingRow(
              icon: LucideIcons.bookOpen,
              title: '查看 Cloudflare Worker 部署步骤',
              subtitle: '零成本免费套餐 · 仓库内置 cloudflare-worker/ 代码',
              onTap: _showDeployGuide,
              chevron: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message, required this.ok});
  final String message;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok
        ? adaptiveForegroundColor(context, const Color(0xFF10B981))
        : Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: ShapeDecoration(
        color: color.withValues(alpha: .08),
        shape: AppShape.all(AppCorner.sm, border: color.withValues(alpha: .3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            ok ? LucideIcons.checkCircle2 : LucideIcons.alertCircle,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.step,
    required this.title,
    required this.detail,
  });
  final String step, title, detail;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.primary.withValues(alpha: .14),
          shape: BoxShape.circle,
        ),
        child: Text(
          step,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: context.colors.primary,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 2),
            Text(detail, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ],
  );
}
