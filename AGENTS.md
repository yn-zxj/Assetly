# Assetly Workspace Rules

## Website & Real-Device Screenshot Sync (Mandatory Reminder)

Whenever a task modifies UI / visual / feature code layers in Assetly — including:
- `lib/src/ui/**` (screens, widgets, navigation dock, cards, dialogs)
- `lib/src/theme/**` (colors, dark/light contrast, typography, corner radii)
- `shaders/**` or `assets/icons_3d/**`
- New user-facing features or version bumps in `pubspec.yaml`

You **MUST** explicitly remind the user at the end of your response to update the official website (`docs/`) and re-capture matching **Light + Dark** full-frame real-device screenshots (`docs/screenshots/light/*.webp` and `docs/screenshots/dark/*.webp`, exact `9:20` / `900×2000` ratio, zero cropping) so the live website (`https://yn-zxj.github.io/Assetly/`) does not diverge visually from the shipped app.

### Screenshot Capture & Sync Checklist
1. Capture full-frame `1080×2400` PNGs via `adb exec-out screencap -p` (never crop status bar or bottom Dock) in **both Light and Dark modes** for all 11 screens:
   - `01_home`, `02_items`, `03_detail`, `04_pharmacy`, `05_spaces`, `06_theme`, `07_settings`, `08_ai`, `09_stats`, `10_icons`, `11_reminder_card`
2. Downscale proportionally (`900×2000`, Lanczos, WebP quality 90) into `docs/screenshots/light/` and `docs/screenshots/dark/` (and refresh top-level `docs/screenshots/01_home.webp` for `og:image`).
3. Keep bilingual (`zh` & `en`) copy and fallback version tags in `docs/index.html`, `docs/en/index.html`, and `docs/app.js` synchronized with `pubspec.yaml`.
4. Strictly follow the design redlines in `skills-publish/flutter-ui-audit-zh/` (WCAG 2.2 AA dual-mode contrast, concentric radii, tabular numerals, natural easing curves, `prefers-reduced-motion`, symmetric 4×2 gallery).
