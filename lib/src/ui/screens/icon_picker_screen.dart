import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/item_icons.dart';
import '../../theme/assetly_theme.dart';
import '../widgets/common.dart';

/// Full-screen matte 3D icon library. Single unified 3D catalog with search,
/// persisted recently-used strip, slim category pills, and a clean 5-column
/// isometric icon grid.
class IconPickerScreen extends StatefulWidget {
  const IconPickerScreen({
    super.key,
    required this.selected,
    this.title = '选择物品图标',
  });

  final String selected;
  final String title;

  @override
  State<IconPickerScreen> createState() => _IconPickerScreenState();
}

class _IconPickerScreenState extends State<IconPickerScreen> {
  static const _prefsKey = 'recent_item_icons';
  static const _maxRecent = 8;
  static List<String> _recentCache = const [];

  final _search = TextEditingController();
  String _query = '';
  String _category = 'all';
  List<String> _recentSlugs = _recentCache;

  static final _specBySlug = <String, IconSpec>{
    for (final spec in itemIconSpecs) spec.slug: spec,
  };

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_prefsKey) ?? const <String>[];
      final valid = stored
          .map((raw) => itemIconSlug(raw))
          .whereType<String>()
          .where(_specBySlug.containsKey)
          .toList(growable: false);
      _recentCache = valid;
      if (mounted) setState(() => _recentSlugs = valid);
    } catch (_) {
      // Ignore storage failures in ephemeral/test environments.
    }
  }

  Future<void> _select(IconSpec spec) async {
    final next = <String>[
      spec.slug,
      ..._recentSlugs.where((s) => s != spec.slug),
    ].take(_maxRecent).toList(growable: false);
    _recentCache = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsKey, next);
    } catch (_) {
      // Non-fatal; in-memory cache is still updated.
    }
    if (mounted) {
      Navigator.pop(context, itemIconValue(spec.slug));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedSlug = itemIconSlug(widget.selected);
    final icons = searchItemIcons(_query, category: _category);
    final showRecent =
        _query.trim().isEmpty && _category == 'all' && _recentSlugs.isNotEmpty;
    final recentSpecs = _recentSlugs
        .map((slug) => _specBySlug[slug])
        .whereType<IconSpec>()
        .toList(growable: false);

    return Scaffold(
      appBar: subPageAppBar(context, title: widget.title),
      body: VerticalEdgeFade(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(LucideIcons.search, size: 19),
                    hintText: '搜索名称，如 平板、冰箱、眼药水、沙发',
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: '清空搜索',
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(LucideIcons.x, size: 16),
                          ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: PillFilterBar<String>(
                  value: _category,
                  onChanged: (value) => setState(() => _category = value),
                  options: [
                    const PillFilterOption('all', '全部'),
                    ...iconCategoryLabels.entries.map(
                      (e) => PillFilterOption(e.key, e.value),
                    ),
                  ],
                ),
              ),
            ),
            if (showRecent && recentSpecs.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            LucideIcons.clock3,
                            size: 13.5,
                            color: context.colors.mutedForeground,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '最近使用',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentSpecs.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final spec = recentSpecs[index];
                            return SizedBox(
                              width: 66,
                              child: _IconCell(
                                spec: spec,
                                selected: spec.slug == selectedSlug,
                                onTap: () => _select(spec),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (icons.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 80),
                  child: EmptyState(
                    icon: LucideIcons.search,
                    title: '没有匹配的图标',
                    description: '换个关键词，或选择其他分类',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 8,
                    childAspectRatio: .78,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final spec = icons[index];
                    return _IconCell(
                      spec: spec,
                      selected: spec.slug == selectedSlug,
                      onTap: () => _select(spec),
                    );
                  }, childCount: icons.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final IconSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleBg = isDark ? const Color(0xFF1C1C22) : context.colors.muted;
    final idleBorder = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.transparent;
    return ElasticPress(
      maxGrowth: 5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(6),
                decoration: ShapeDecoration(
                  color: selected ? accent.withValues(alpha: .14) : idleBg,
                  shape: AppShape.all(
                    AppCorner.md,
                    border: selected ? accent : idleBorder,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: ItemIconArt(itemIconValue(spec.slug), size: 42),
              ),
            ),
            const SizedBox(height: 5),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10.5,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? accent
                    : Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .72),
              ),
              child: Text(
                spec.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
