---
trigger: always_on
description: Remind the user to update website screenshots (Light + Dark) whenever Flutter UI, theme, shader, icon, or version layers change.
---

# Website Screenshot Sync Reminder

Whenever you modify Assetly's UI, theme, shaders, icons, or user-facing feature layers (`lib/src/ui/**`, `lib/src/theme/**`, `shaders/**`, `assets/icons_3d/**`, or `pubspec.yaml` version):

1. **Always include a clear reminder** in your final response prompting the user to re-capture and replace the website screenshots in `docs/screenshots/light/` and `docs/screenshots/dark/` (and sync bilingual copy/version in `docs/`) so the live site (`https://yn-zxj.github.io/Assetly/`) stays consistent with the actual app UI.
2. If a real device is connected (`adb devices`), offer to capture and encode all 8 Light + 8 Dark full-frame screenshots (`900×2000` WebP, zero crop) automatically.
