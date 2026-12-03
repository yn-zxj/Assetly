import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../data/item_icons.dart';

/// Renders an item, medicine, category, or space icon from the unified offline
/// warm matte isometric 3D clay icon catalog (`assets/icons_3d/*.webp`).
///
/// Automatically resolves `asset:<slug>`, legacy `fluent:<slug>`, and raw
/// Unicode emojis via [itemIconSlug], with defringed transparent cutouts that
/// read cleanly on both Light and Dark surfaces.
class ItemIconArt extends StatelessWidget {
  const ItemIconArt(this.icon, {super.key, this.size = 24});

  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final slug = itemIconSlug(icon);
    if (slug == null) {
      return Text(icon, style: TextStyle(fontSize: size * .8, height: 1.1));
    }
    return Image.asset(
      itemIconAsset(slug),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      cacheWidth: (size * 3).round(),
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) => Icon(
        LucideIcons.package,
        size: size * .8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
