import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/item_icons.dart';
import '../../data/models.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';
import 'category_management_screen.dart';
import 'item_detail_screen.dart';

enum _ItemSort { recent, dailyCostDesc, priceDesc }

({String label, String dotLabel, Color color}) itemStatusMeta(
  BuildContext context,
  String status,
) {
  final amber = context.isDark
      ? const Color(0xFFF59E0B)
      : const Color(0xFFD97706);
  return switch (status) {
    'active' => (
      label: '服役中',
      dotLabel: '● 服役中',
      color: context.colors.primary,
    ),
    'idle' => (label: '闲置待售', dotLabel: '● 闲置待售', color: amber),
    'disposed' => (
      label: '已处置',
      dotLabel: '● 已处置',
      color: context.colors.mutedForeground,
    ),
    _ => (
      label: status,
      dotLabel: '● $status',
      color: context.colors.mutedForeground,
    ),
  };
}

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});
  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  String search = '', statusFilter = 'all';
  String? category;
  _ItemSort sortBy = _ItemSort.recent;

  bool get _hasActiveFilter =>
      statusFilter != 'all' || sortBy != _ItemSort.recent;

  String get _statusLabel => switch (statusFilter) {
    'active' => '仅服役中',
    'idle' => '闲置待售',
    'disposed' => '已处置',
    _ => '全部',
  };

  String get _sortLabel => switch (sortBy) {
    _ItemSort.recent => '最近更新',
    _ItemSort.dailyCostDesc => '日均成本',
    _ItemSort.priceDesc => '购买价格',
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final amber = context.isDark
        ? const Color(0xFFF59E0B)
        : const Color(0xFFD97706);
    final selectedCategory = state.categories
        .where((c) => c.id == category)
        .firstOrNull;
    final activeCategory = category == '' ? '' : selectedCategory?.name;
    final visible = state.items
        .where(
          (x) =>
              (activeCategory == null || x.categoryName == activeCategory) &&
              (statusFilter == 'all' || x.status == statusFilter) &&
              (search.isEmpty ||
                  '${x.name}${x.barcode}${x.locationPath}${x.description}'
                      .toLowerCase()
                      .contains(search.toLowerCase())),
        )
        .toList();
    if (sortBy == _ItemSort.dailyCostDesc) {
      visible.sort((a, b) => b.dailyCost.compareTo(a.dailyCost));
    } else if (sortBy == _ItemSort.priceDesc) {
      visible.sort((a, b) => b.purchasePrice.compareTo(a.purchasePrice));
    }
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: '物品资产库',
              actions: [
                IconAction(
                  icon: LucideIcons.slidersHorizontal,
                  badge: _hasActiveFilter,
                  tooltip: '筛选与排序',
                  onPressed: () => _filterSheet(context),
                ),
                const SizedBox(width: 8),
                IconAction(
                  icon: LucideIcons.tags,
                  tooltip: '管理资产分类',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CategoryManagementScreen(
                        initialKind: CategoryKind.asset,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconAction(
                  icon: LucideIcons.plus,
                  onPressed: () => showItemForm(context),
                  tooltip: '添加物品',
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(
              children: [
                TextField(
                  onChanged: (v) => setState(() => search = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(LucideIcons.search, size: 19),
                    hintText: '搜索物品、条码、型号、空间备注...',
                  ),
                ),
                const SizedBox(height: 10),
                PillFilterBar<String?>(
                  value: category == '' ? '' : selectedCategory?.id,
                  onChanged: (value) => setState(() => category = value),
                  options: [
                    PillFilterOption(null, '全部 (${state.items.length})'),
                    for (final category in state.categories)
                      PillFilterOption(category.id, category.name),
                    const PillFilterOption('', '未分类'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        label: '在役资产估值',
                        value:
                            '¥ ${NumberFormat.compact(locale: 'zh_CN').format(state.totalValue)}',
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: MetricCard(
                        label: '闲置物品',
                        value:
                            '${state.items.where((e) => e.status == 'idle').length} 件',
                        valueColor: amber,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: MetricCard(
                        label: '日均综合消耗',
                        value:
                            '¥ ${state.totalDailyCost.toStringAsFixed(1)} / 天',
                        valueColor: context.colors.primary,
                      ),
                    ),
                  ],
                ),
                if (_hasActiveFilter) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (statusFilter != 'all')
                              AppBadge(
                                '状态：$_statusLabel',
                                icon: LucideIcons.filter,
                                color: context.colors.primary,
                              ),
                            if (sortBy != _ItemSort.recent)
                              AppBadge(
                                '排序：$_sortLabel',
                                icon: LucideIcons.arrowDownUp,
                                color: context.colors.primary,
                              ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          statusFilter = 'all';
                          sortBy = _ItemSort.recent;
                        }),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: const Text('重置'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (visible.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                title: '没有找到物品',
                description: _hasActiveFilter
                    ? '当前筛选条件下暂无匹配物品，可重置筛选查看全部'
                    : '尝试更换关键词或添加一件新物品',
                action: _hasActiveFilter
                    ? OutlinedButton.icon(
                        onPressed: () => setState(() {
                          statusFilter = 'all';
                          sortBy = _ItemSort.recent;
                        }),
                        icon: const Icon(LucideIcons.rotateCcw, size: 16),
                        label: const Text('重置筛选'),
                      )
                    : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
              sliver: SliverList.separated(
                itemCount: visible.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) => _ItemTile(item: visible[i]),
              ),
            ),
        ],
      ),
    );
  }

  void _filterSheet(BuildContext context) {
    const statusOptions = [
      ('all', '全部'),
      ('active', '仅服役中'),
      ('idle', '闲置待售'),
      ('disposed', '已处置'),
    ];
    const sortOptions = [
      (_ItemSort.recent, '最近更新', LucideIcons.clock3),
      (_ItemSort.dailyCostDesc, '日均成本（从高到低）', LucideIcons.trendingUp),
      (_ItemSort.priceDesc, '购买价格（从高到低）', LucideIcons.walletCards),
    ];

    showAssetlySheet(
      context,
      StatefulBuilder(
        builder: (sheetContext, setLocal) => SingleChildScrollView(
          padding: sheetPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHeader(title: '筛选与排序', subtitle: '按资产状态筛选或切换排序方式'),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  '资产状态',
                  style: Theme.of(sheetContext).textTheme.labelMedium,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in statusOptions)
                    ChoiceChip(
                      label: Text(option.$2),
                      selected: statusFilter == option.$1,
                      onSelected: (_) {
                        setState(() => statusFilter = option.$1);
                        setLocal(() {});
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 6),
                child: Text(
                  '排序方式',
                  style: Theme.of(sheetContext).textTheme.labelMedium,
                ),
              ),
              for (final option in sortOptions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      shape: AppShape.all(AppCorner.md),
                      tileColor: sortBy == option.$1
                          ? sheetContext.colors.primary.withValues(alpha: .08)
                          : null,
                      leading: Icon(
                        option.$3,
                        size: 19,
                        color: sortBy == option.$1
                            ? sheetContext.colors.primary
                            : null,
                      ),
                      title: Text(option.$2),
                      trailing: sortBy == option.$1
                          ? Icon(
                              LucideIcons.check,
                              size: 18,
                              color: sheetContext.colors.primary,
                            )
                          : null,
                      onTap: () {
                        setState(() => sortBy = option.$1);
                        setLocal(() {});
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (_hasActiveFilter) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            statusFilter = 'all';
                            sortBy = _ItemSort.recent;
                          });
                          setLocal(() {});
                        },
                        child: const Text('重置'),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('完成'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});
  final AssetItem item;
  @override
  Widget build(BuildContext context) {
    final status = itemStatusMeta(context, item.status);
    final metaParts = [
      if (item.locationPath.isNotEmpty) item.locationPath,
      if (item.barcode.isNotEmpty) item.barcode,
    ];
    final priceStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ShadCard(
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: context.colors.muted,
              shape: AppShape.all(AppCorner.md),
            ),
            child: ItemIconArt(item.icon, size: 26),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    metaParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  '¥ ${NumberFormat('#,##0.00').format(item.purchasePrice)} · ${item.status == 'disposed' ? '服役' : '在役'} ${item.daysInService} 天',
                  style: priceStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppBadge(
                '¥ ${item.dailyCost.toStringAsFixed(1)} / 天',
                color: item.status == 'active' ? null : status.color,
              ),
              const SizedBox(height: 6),
              Text(
                status.dotLabel,
                style: TextStyle(
                  fontSize: 10.5,
                  color: status.color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<bool> showItemForm(
  BuildContext context, {
  AssetItem? item,
  Map<String, String>? preset,
}) async {
  final state = AppScope.of(context);
  final name = TextEditingController(text: preset?['name'] ?? item?.name ?? '');
  final description = TextEditingController(
    text: preset?['description'] ?? item?.description ?? '',
  );
  final price = TextEditingController(
    text: item?.purchasePrice.toString() ?? '',
  );
  final date = TextEditingController(
    text: item?.purchaseDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  final barcode = TextEditingController(
    text: preset?['barcode'] ?? item?.barcode ?? '',
  );
  final warranty = TextEditingController(text: item?.warrantyExpiry ?? '');
  final retiredDate = TextEditingController(text: item?.retiredDate ?? '');
  final resaleAmount = TextEditingController(
    text: item == null || item.resaleAmount == 0
        ? ''
        : item.resaleAmount.toString(),
  );
  var icon = item?.icon ?? itemIconValue('package');
  final presetCategory = state.categories
      .where((x) => x.name == preset?['category']?.toString().trim())
      .firstOrNull;
  final itemCategory = state.categories
      .where((x) => x.id == item?.categoryId || x.name == item?.categoryName)
      .firstOrNull;
  var categoryId =
      itemCategory?.id ??
      presetCategory?.id ??
      (item == null ? state.categories.firstOrNull?.id : null) ??
      '';
  var locationId = state.locations.any((x) => x.id == item?.locationId)
      ? item!.locationId
      : '';
  var status = item?.status ?? 'active';
  final saved = await showAssetlySheet<bool>(
    context,
    StatefulBuilder(
      builder: (context, setLocal) => ListView(
        padding: const EdgeInsets.fromLTRB(16, edgeFadeExtent, 16, 20),
        shrinkWrap: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SheetHeader(
            title: item == null ? '添加新物品' : '编辑资产属性',
            subtitle: '数据将保存在本机 SQLite 数据库',
          ),
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: '物品名称 *'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: description,
            maxLines: 2,
            decoration: const InputDecoration(labelText: '描述 / 规格'),
          ),
          const SizedBox(height: 10),
          AssetIconPicker(
            value: icon,
            onChanged: (value) => setLocal(() => icon = value),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppSelectField<String>(
                  label: '资产分类',
                  value: categoryId,
                  options: [
                    const SelectOption('', '未分类'),
                    for (final category in state.categories)
                      SelectOption(category.id, category.name),
                  ],
                  onChanged: (v) => setLocal(() => categoryId = v),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppSelectField<String>(
                  label: '存放空间',
                  value: locationId,
                  options: [
                    const SelectOption('', '暂不设置'),
                    ...state.locations.map(
                      (x) => SelectOption(x.id, x.fullPath),
                    ),
                  ],
                  onChanged: (v) => setLocal(() => locationId = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '购买价格',
                    prefixText: '¥ ',
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppDateField(label: '购买日期', controller: date),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: barcode,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '商品条码',
              prefixIcon: Icon(LucideIcons.scanLine, size: 18),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: AppDateField(label: '质保到期', controller: warranty),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: AppSelectField<String>(
                  label: '状态',
                  value: status,
                  options: const [
                    SelectOption('active', '服役中'),
                    SelectOption('idle', '闲置待售'),
                    SelectOption('disposed', '已处置'),
                  ],
                  onChanged: (v) => setLocal(() => status = v),
                ),
              ),
            ],
          ),
          if (status == 'disposed') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppDateField(label: '退役日期', controller: retiredDate),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: resaleAmount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: '转售金额',
                      prefixText: '¥ ',
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              await state.saveItem({
                'name': name.text.trim(),
                'description': description.text.trim(),
                'category_id': item != null && categoryId == itemCategory?.id
                    ? item.categoryId
                    : categoryId,
                'location_id': locationId,
                'purchase_date': date.text.trim(),
                'purchase_price': double.tryParse(price.text) ?? 0,
                'quantity': 1,
                'image_path': '',
                'icon': icon,
                'status': status,
                'barcode': barcode.text.trim(),
                'warranty_expiry': warranty.text.trim(),
                'shelf_life_expiry': '',
                'retired_date': status == 'disposed'
                    ? retiredDate.text.trim()
                    : '',
                'resale_amount': status == 'disposed'
                    ? double.tryParse(resaleAmount.text) ?? 0
                    : 0,
              }, id: item?.id);
              if (context.mounted) Navigator.pop(context, true);
            },
            icon: const Icon(LucideIcons.check, size: 18),
            label: Text(item == null ? '保存到资产库' : '保存更改'),
          ),
        ],
      ),
    ),
  );
  return saved ?? false;
}
