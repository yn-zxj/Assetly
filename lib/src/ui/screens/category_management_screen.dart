import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({
    super.key,
    this.initialKind = CategoryKind.asset,
  });

  final CategoryKind initialKind;

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

extension on CategoryKind {
  String get label => this == CategoryKind.asset ? '资产分类' : '药品分类';
  String get recordsLabel => this == CategoryKind.asset ? '物品' : '药品';
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  late CategoryKind _kind = widget.initialKind;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final categories = _kind == CategoryKind.asset
        ? state.categories
        : state.medicineCategories;
    return SubPage(
      title: '分类管理',
      actions: [
        IconButton(
          tooltip: '新增分类',
          icon: const Icon(LucideIcons.plus),
          onPressed: () => _edit(),
        ),
        const SizedBox(width: 8),
      ],
      children: [
        SegmentedButton<CategoryKind>(
          segments: [
            for (final kind in CategoryKind.values)
              ButtonSegment(value: kind, label: Text(kind.label)),
          ],
          selected: {_kind},
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              setState(() => _kind = selection.single),
        ),
        const SizedBox(height: 14),
        if (categories.isEmpty)
          EmptyState(
            icon: LucideIcons.tags,
            title: '暂无${_kind.label}',
            description: '添加分类，方便筛选${_kind.recordsLabel}',
            action: FilledButton.icon(
              onPressed: () => _edit(),
              icon: const Icon(LucideIcons.plus, size: 17),
              label: const Text('新增分类'),
            ),
          )
        else
          ShadCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, category) in categories.indexed) ...[
                  if (index > 0) const Hairline(),
                  SettingRow(
                    title: category.name,
                    subtitle: '${category.count} 条${_kind.recordsLabel}记录',
                    onTap: () => _edit(category),
                    trailing: IconButton(
                      tooltip: '删除${category.name}',
                      icon: const Icon(LucideIcons.trash2, size: 17),
                      onPressed: () => _delete(category),
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _edit([Category? category]) => showAssetlySheet<void>(
    context,
    _CategoryForm(
      controller: AppScope.of(context),
      kind: _kind,
      category: category,
    ),
  );

  Future<void> _delete(Category category) async {
    final state = AppScope.of(context);
    final kind = _kind;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('删除分类？'),
        content: Text('删除「${category.name}」后，所属${kind.recordsLabel}会归到「未分类」。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.scheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await state.deleteCategory(kind, category.id);
    } catch (_) {
      if (mounted) showTopNotice(context, '无法删除分类，请重试');
    }
  }
}

class _CategoryForm extends StatefulWidget {
  const _CategoryForm({
    required this.controller,
    required this.kind,
    this.category,
  });

  final AppController controller;
  final CategoryKind kind;
  final Category? category;

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  late final _name = TextEditingController(text: widget.category?.name);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.saveCategory(
        widget.kind,
        _name.text,
        id: widget.category?.id,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ArgumentError ? error.message.toString() : '保存失败，请重试';
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    padding: sheetPadding,
    children: [
      SheetHeader(
        title: widget.category == null
            ? '新增${widget.kind.label}'
            : '修改${widget.kind.label}',
      ),
      TextField(
        controller: _name,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(labelText: '分类名称', errorText: _error),
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: const Text('保存分类'),
      ),
    ],
  );
}
