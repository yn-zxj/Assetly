import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/update_service.dart';
import '../../theme/assetly_theme.dart';
import 'common.dart';

Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppRelease release,
  required String currentVersion,
}) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      final isDark = dialogContext.isDark;
      return AlertDialog(
        icon: const Icon(LucideIcons.downloadCloud),
        title: Text('发现新版本 ${release.tagName}'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: edgeFadeExtent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: ShapeDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : scheme.primary.withValues(alpha: 0.06),
                    shape: AppShape.all(
                      AppCorner.sm,
                      border: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : scheme.primary.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '当前版本：v$currentVersion',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (release.downloadVariant != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          '将下载：${release.downloadVariant}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: adaptiveForegroundColor(
                              dialogContext,
                              scheme.primary,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (release.notes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ReleaseNotesMarkdown(notes: release.notes),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('稍后再说'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final url = Uri.parse(release.downloadUrl ?? release.releaseUrl);
              try {
                final opened = await launchUrl(
                  url,
                  mode: LaunchMode.externalApplication,
                );
                if (dialogContext.mounted && opened) {
                  Navigator.pop(dialogContext);
                } else if (dialogContext.mounted) {
                  showTopNotice(dialogContext, '无法打开更新下载页');
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  showTopNotice(dialogContext, '无法打开更新下载页');
                }
              }
            },
            style: AppButtonStyles.dialogFilled,
            icon: const Icon(LucideIcons.download, size: 16),
            label: const Text('下载更新'),
          ),
        ],
      );
    },
  );
}

/// Lightweight GitHub Release Markdown renderer tailored for Assetly's typography.
/// Supports headings, nested bullet/numbered lists, blockquotes, dividers,
/// bold, italic, inline code pills, strikethrough, and clickable links.
class ReleaseNotesMarkdown extends StatefulWidget {
  const ReleaseNotesMarkdown({super.key, required this.notes});

  final String notes;

  @override
  State<ReleaseNotesMarkdown> createState() => _ReleaseNotesMarkdownState();
}

class _ReleaseNotesMarkdownState extends State<ReleaseNotesMarkdown> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    _clearRecognizers();
    super.dispose();
  }

  void _clearRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _clearRecognizers();
    final blocks = _parseBlocks(widget.notes);
    if (blocks.isEmpty) return const SizedBox.shrink();

    final children = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      final block = blocks[i];
      if (i > 0) {
        final topGap = switch (block) {
          _HeadingBlock(:final level) => level <= 2 ? 14.0 : 12.0,
          _DividerBlock() => 10.0,
          _BulletBlock(:final indent) => indent > 0 ? 4.0 : 6.0,
          _OrderedBlock() => 6.0,
          _QuoteBlock() => 8.0,
          _ParagraphBlock() => 8.0,
        };
        children.add(SizedBox(height: topGap));
      }
      children.add(_buildBlock(context, block));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildBlock(BuildContext context, _MdBlock block) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = context.isDark;
    final bodyStyle =
        (theme.textTheme.bodySmall ?? const TextStyle(fontSize: 13)).copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 13,
          height: 1.55,
        );
    final accent = adaptiveForegroundColor(context, scheme.primary);

    return switch (block) {
      _HeadingBlock(:final level, :final text) => Text.rich(
        TextSpan(
          children: _parseInline(
            context,
            text,
            bodyStyle.copyWith(
              color: level <= 2 ? scheme.onSurface : accent,
              fontSize: level <= 2 ? 14.5 : 13.5,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
      ),
      _DividerBlock() => Divider(
        height: 1,
        thickness: 0.8,
        color: isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.black.withValues(alpha: 0.08),
      ),
      _QuoteBlock(:final text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: accent.withValues(alpha: 0.65), width: 2.5),
          ),
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
        ),
        child: Text.rich(TextSpan(children: _parseInline(context, text, bodyStyle))),
      ),
      _BulletBlock(:final indent, :final text) => Padding(
        padding: EdgeInsets.only(left: indent * 14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 7.5, right: 8),
              child: Container(
                width: indent == 0 ? 5 : 4.5,
                height: indent == 0 ? 5 : 4.5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: indent == 0 ? accent : Colors.transparent,
                  border: indent == 0
                      ? null
                      : Border.all(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                          width: 1.2,
                        ),
                ),
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(children: _parseInline(context, text, bodyStyle)),
              ),
            ),
          ],
        ),
      ),
      _OrderedBlock(:final indent, :final marker, :final text) => Padding(
        padding: EdgeInsets.only(left: indent * 14.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                marker,
                style: bodyStyle.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(children: _parseInline(context, text, bodyStyle)),
              ),
            ),
          ],
        ),
      ),
      _ParagraphBlock(:final text) => Text.rich(
        TextSpan(children: _parseInline(context, text, bodyStyle)),
      ),
    };
  }

  List<InlineSpan> _parseInline(
    BuildContext context,
    String text,
    TextStyle baseStyle,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = context.isDark;
    final accent = adaptiveForegroundColor(context, scheme.primary);
    final pattern = RegExp(
      r'`([^`]+)`'
      r'|\*\*(.+?)\*\*'
      r'|__(.+?)__'
      r'|~~(.+?)~~'
      r'|\[([^\]]+)\]\(([^)]+)\)'
      r'|\*([^*]+)\*',
    );

    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: text.substring(cursor, match.start),
            style: baseStyle,
          ),
        );
      }

      if (match.group(1) != null) {
        final code = match.group(1)!;
        spans.add(
          TextSpan(
            text: '\u2009$code\u2009',
            style: baseStyle.copyWith(
              fontFamily: 'monospace',
              fontSize: (baseStyle.fontSize ?? 13) - 1.0,
              color: scheme.onSurface,
              fontWeight: FontWeight.w500,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.11)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
        );
      } else if (match.group(2) != null || match.group(3) != null) {
        final boldText = match.group(2) ?? match.group(3)!;
        spans.add(
          TextSpan(
            children: _parseInline(
              context,
              boldText,
              baseStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
        );
      } else if (match.group(4) != null) {
        spans.add(
          TextSpan(
            text: match.group(4),
            style: baseStyle.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
        );
      } else if (match.group(5) != null && match.group(6) != null) {
        final label = match.group(5)!;
        final href = match.group(6)!.trim();
        final uri = Uri.tryParse(href);
        TapGestureRecognizer? recognizer;
        if (uri != null &&
            (uri.scheme == 'http' || uri.scheme == 'https')) {
          recognizer = TapGestureRecognizer()
            ..onTap = () {
              launchUrl(uri, mode: LaunchMode.externalApplication);
            };
          _recognizers.add(recognizer);
        }
        spans.add(
          TextSpan(
            text: label,
            recognizer: recognizer,
            style: baseStyle.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: accent.withValues(alpha: 0.5),
            ),
          ),
        );
      } else if (match.group(7) != null) {
        spans.add(
          TextSpan(
            text: match.group(7),
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      }

      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: baseStyle));
    }

    return spans;
  }

  List<_MdBlock> _parseBlocks(String raw) {
    final normalized = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = normalized.split('\n');
    final blocks = <_MdBlock>[];
    final paragraphBuffer = <String>[];

    void flushParagraph() {
      if (paragraphBuffer.isEmpty) return;
      blocks.add(_ParagraphBlock(paragraphBuffer.join('\n')));
      paragraphBuffer.clear();
    }

    final headingRe = RegExp(r'^(#{1,6})\s+(.*)$');
    final dividerRe = RegExp(r'^(-{3,}|\*{3,}|_{3,})$');
    final bulletRe = RegExp(r'^(\s*)[-*+]\s+(.*)$');
    final orderedRe = RegExp(r'^(\s*)(\d+\.)\s+(.*)$');
    final quoteRe = RegExp(r'^>\s?(.*)$');

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        flushParagraph();
        continue;
      }

      final heading = headingRe.firstMatch(trimmed);
      if (heading != null) {
        flushParagraph();
        blocks.add(
          _HeadingBlock(
            level: heading.group(1)!.length,
            text: heading.group(2)!.trim(),
          ),
        );
        continue;
      }

      if (dividerRe.hasMatch(trimmed)) {
        flushParagraph();
        blocks.add(const _DividerBlock());
        continue;
      }

      final bullet = bulletRe.firstMatch(line);
      if (bullet != null) {
        flushParagraph();
        final leadingSpaces = bullet.group(1)!.replaceAll('\t', '  ').length;
        blocks.add(
          _BulletBlock(
            indent: (leadingSpaces ~/ 2).clamp(0, 3),
            text: bullet.group(2)!.trim(),
          ),
        );
        continue;
      }

      final ordered = orderedRe.firstMatch(line);
      if (ordered != null) {
        flushParagraph();
        final leadingSpaces = ordered.group(1)!.replaceAll('\t', '  ').length;
        blocks.add(
          _OrderedBlock(
            indent: (leadingSpaces ~/ 2).clamp(0, 3),
            marker: ordered.group(2)!,
            text: ordered.group(3)!.trim(),
          ),
        );
        continue;
      }

      final quote = quoteRe.firstMatch(trimmed);
      if (quote != null) {
        flushParagraph();
        blocks.add(_QuoteBlock(quote.group(1)!.trim()));
        continue;
      }

      paragraphBuffer.add(trimmed);
    }

    flushParagraph();
    return blocks;
  }
}

sealed class _MdBlock {
  const _MdBlock();
}

final class _HeadingBlock extends _MdBlock {
  const _HeadingBlock({required this.level, required this.text});
  final int level;
  final String text;
}

final class _DividerBlock extends _MdBlock {
  const _DividerBlock();
}

final class _QuoteBlock extends _MdBlock {
  const _QuoteBlock(this.text);
  final String text;
}

final class _BulletBlock extends _MdBlock {
  const _BulletBlock({required this.indent, required this.text});
  final int indent;
  final String text;
}

final class _OrderedBlock extends _MdBlock {
  const _OrderedBlock({
    required this.indent,
    required this.marker,
    required this.text,
  });
  final int indent;
  final String marker;
  final String text;
}

final class _ParagraphBlock extends _MdBlock {
  const _ParagraphBlock(this.text);
  final String text;
}
