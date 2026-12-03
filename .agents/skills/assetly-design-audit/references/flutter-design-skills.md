# Topinspo 88 项设计技能 Flutter 适配矩阵

> **来源**：`https://www.topinspo.design/skills`（100% 完整提取，8 大分类共 88 项社区技能，GitHub Stars 快照 `2026-11-18`）  
> **目标技术栈**：Flutter 移动/跨平台应用（Material 3 + Cupertino + Impeller + GLSL `FragmentProgram` + `vector_graphics`），以 **Assetly（物语）** 为核心落地蓝本。  
> **分级统计**：**31 项 Tier-S**（核心必采）· **27 项 Tier-A**（高价值，CSS/React 概念转译 Flutter）· **12 项 Tier-B**（按需参考）· **18 项 Tier-C**（明确排除 Web-Only / 营销向技能）。

---

## 1.1 Category Overview & Flutter Transferability

| Category | Total Skills | Tier S | Tier A | Tier B | Tier C | Flutter Transferability Summary |
|---|---:|---:|---:|---:|---:|---|
| **Taste** | 13 | 6 | 4 | 3 | 0 | Very High — aesthetic restraint, dense product UI craft, and anti-slop rules are 100% framework-agnostic. |
| **Review** | 14 | 9 | 3 | 1 | 1 | Very High — 走查 workflows, worst-case `break-ui` stress testing, and UX heuristics apply directly to Flutter emulator audits. |
| **Typography** | 6 | 0 | 3 | 1 | 2 | High — tabular figures, modular scale, hierarchy, and CJK+Latin rhythm map cleanly to Flutter `TextTheme` & `FontFeature`. |
| **Color** | 7 | 2 | 3 | 0 | 2 | High — tonal scales, Light/Dark elevation, and WCAG contrast align naturally with Flutter Material 3 `ColorScheme` (HCT). |
| **Layout** | 7 | 3 | 3 | 0 | 1 | Very High — mobile touch targets, overflow safety, optical alignment, and responsive reflow map to Flutter `LayoutBuilder` & `SafeArea`. |
| **Motion** | 18 | 7 | 3 | 2 | 6 | Mixed (High Principles / Skip GSAP & Web View Transitions) — Apple spring/gesture physics & Impeller perf rules are gold; skip JS libraries. |
| **Effects** | 16 | 2 | 5 | 3 | 6 | High for Shaders & Icons / Skip Mouse Trails — GLSL shader skills map to Flutter `FragmentProgram` (Impeller); icon generators map to `flutter_svg`. |
| **Accessibility** | 7 | 2 | 3 | 2 | 0 | High — WCAG 2.2 checks map to Flutter `Semantics`, TalkBack/VoiceOver, and `MediaQuery.textScaler`. |

## 1.2 Top Recommended Skills for Assetly (Flutter) by Craft Dimension

To build a **lean, high-signal reusable Flutter Design & Audit Skill** for Assetly without bloating context, synthesize these top picks across 6 core dimensions:

### 1) Visual Polish, Taste & Anti-Monotony
- **`interface-design`** (*Oyindamola Akinleye*, ★6.0k) — Specifically targets **dashboards, settings, and dense product UI** (Assetly's exact domain: asset vault, medicine box, analytics, settings).
- **`emil-design-eng`** (*Emil Kowalski*, ★57.9k) & **`make-interfaces-feel-better`** (*Jakub Krehel*, ★4.1k) — High-craft micro-details (tactile press, concentric radii, restraint, zero visual noise).
- **`impeccable`** (*Paul Bakaus*, ★112k) — Unified workflow covering shaping -> critiquing -> polishing -> animating.
- **`antislop-ui`** (*Miqdad Badjuber*, ★9.5k) & **`brand-visual-language`** (*Dembrandt*, ★195) — Eliminates generic AI card stacks and unifies corner radii, icon geometry, and surface language.

### 2) UI Audit & Walkthrough (走查) & Stress Testing
- **`improve-ui`** (*Julien Thibeaut*, ★11.2k) & **`ui-review`** (*Arlan Marat*, ★502) — Audits live product screens and produces prioritized, style-preserving fix plans.
- **`break-ui`** (*Emil Kowalski*, ★57.9k) — **Must-have stress protocol**: tests 0 items, 100+ items, ultra-long CJK titles, `¥9,999,999.99`, broken/missing photos, and large Android system font scaling.
- **`ux-audit`** (*Jeremy Dawes*, ★1.1k) & **`ux-heuristics`** (*wondelai*, ★2.7k) — End-to-end live walkthrough (走查) like a real user + severity ranking.
- **`refactoring-ui`** (*wondelai*, ★2.7k) & **`visual-emphasis-and-hierarchy`** (*Dembrandt*, ★195) — Turns monotonous flat cards into unmistakable reading hierarchies.
- **`interface-review`** (*Jakub Krehel*, ★12.3k) & **`userinterface-wiki`** (*Raphael Salaja*, ★955) — Regression-focused BEFORE/AFTER review & deep UI detail checklist.

### 3) Layout, Hierarchy & Mobile Ergonomics (Android/iOS)
- **`antislop-layoutmobile`** (*Miqdad Badjuber*, ★9.5k) — Mobile-first audit for grids, horizontal overflow, safe areas, and `≥48dp` touch targets.
- **`alignment`** (*Raphael Salaja*, ★67) — Hunts subtle optical, baseline, and vertical-rail misalignments across list rows and icon tiles.
- **`visual-design-foundations`** (*Seth Hobson*, ★42.6k), **`responsive-design`** (*Seth Hobson*, ★42.6k), **`better-layout`** (*Jakub Krehel*, ★12.3k), **`viewports`** (*Raphael Salaja*, ★67) — Cohesive 4/8dp spacing scale and multi-viewport / `textScaler` resilience.

### 4) Motion, Gestures & Flutter Impeller Performance
- **`animate`** (*Emil Kowalski*, ★57.9k) & **`ui-animation`** (*Matthew Blode*, ★210) — Decides *when* motion adds meaning, enforces duration/curve discipline (`200–280ms`, `Curves.easeOutCubic`, `MediaQuery.disableAnimations`).
- **`apple-design`** (*Emil Kowalski*, ★57.9k) & **`gestures`** (*Emil Kowalski*, ★57.9k) — Interruptible spring physics & finger-attached swipe/drag -> translate to Flutter `SpringSimulation`, `BouncingScrollPhysics`, `DraggableScrollableSheet`.
- **`interaction-design`** (*Seth Hobson*, ★42.6k) & **`micro-interaction`** (*iart-ai*, ★96) — Press scale (`0.97`), haptic ticks (`HapticFeedback.selectionClick`), toggle physics, undo snackbars.
- **`fixing-motion-performance`** (*Julien Thibeaut*, ★11.2k) — Translates to Flutter 60/120fps hygiene: `RepaintBoundary`, `const` subtrees, avoiding heavy `BackdropFilter` inside scrolling lists, avoiding `Opacity` animations over complex trees.

### 5) Unified Icons, Shaders & Home Visual Effects (Flutter-Native)
- **`icon-set-generator`** (*Jeremy Dawes*, ★1.1k) & **`kubai-icons`** (*Kubai087*, ★985) — Directly solves Assetly's emoji inconsistency by generating/curating a single-style custom SVG icon system (`flutter_svg` bundled offline in `assets/`).
- **`shader-dev`** (*MiniMax*, ★13.9k) & **`threejs-shaders`** (*CloudAI-X*, ★4.3k, *GLSL math only*) — GLSL fragment shader craft translates directly into **Flutter `FragmentProgram` (`.frag` Impeller shaders)** for buttery 60/120fps ambient hero backdrops without WebView memory/startup overhead.
- **`holo`** (*Arlan Marat*, ★502) & **`ambient-section-particles`** (*Meng To*, ★7.7k) — Great inspiration for Assetly's Home Hero Asset Card (subtle tilt iridescent foil / ambient floating particles via `FragmentProgram` or `CustomPainter`).
- **`ai-lights`** (*Arlan Marat*, ★502) — Ideal visual cue for Assetly's **AI Item Recognition** scanning/processing state (animated glowing rim shader).

### 6) Color, Typography & Accessibility
- **`better-colors`** (*Jakub Krehel*, ★12.3k) & **`color-palette`** (*Jeremy Dawes*, ★1.1k) — Generates accessible Light/Dark tonal scales for all 8 Assetly theme presets (aligns with Flutter Material 3 `ColorScheme.fromSeed`).
- **`better-typography`** (*Jakub Krehel*, ★12.3k) & **`modular-scale-typography`** (*Dembrandt*, ★195) — Enforces `FontFeature.tabularFigures()` on all prices/daily costs, clean CJK line heights, and consistent `TextTheme` hierarchy.
- **`accessibility-compliance`** & **`wcag-audit-patterns`** (*Seth Hobson*, ★42.6k) — WCAG 2.2 contrast + `Semantics` + `48×48dp` target audits.

## 1.3 Complete Catalog of All 88 Skills on `topinspo.design/skills`

> **Tier Legend**: **S** = Core / Must-Adopt for Assetly Flutter · **A** = High Value (adapt Web/CSS -> Flutter) · **B** = Situational · **C** = Low Relevance / Web-Only / Marketing-Only

### Category: Taste (13 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`frontend-design`](https://github.com/anthropics/skills/tree/main/skills/frontend-design) | Anthropic | ★197k | **A** | Sets a clear look before any code, so screens stop feeling templated. | **Principles -> Flutter** — Strong aesthetic direction-setting (anti-template philosophy); adapt web CSS examples to Flutter `ThemeData`, custom typography, and intentional surface hierarchy. |
| 2 | [`ui-ux-pro-max`](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Next Level Builder | ★151k | **B** | A large library of styles, palettes and font pairs to start from. | **Reference Library** — Broad style/palette/font-pair catalog; useful for inspiration when refreshing Assetly's visual direction, though web-centric. |
| 3 | [`design-taste-frontend`](https://github.com/Leonxlnx/taste-skill) | Leon Lin | ★118k | **A** | Steers a site away from generic AI looks, down to the copy and spacing. | **Principles -> Flutter** — Directly combats generic AI-generated layouts, copy, and spacing; principles transfer cleanly to Flutter card density and microcopy. |
| 4 | [`impeccable`](https://github.com/pbakaus/impeccable) | Paul Bakaus | ★112k | **S** | One skill for shaping, critiquing, polishing and animating an interface. | **Framework-Agnostic Craft** — All-in-one shaping, critiquing, polishing, and motion framework—ideal template for Assetly's unified design + audit skill. |
| 5 | [`emil-design-eng`](https://github.com/emilkowalski/skills/tree/main/skills/emil-design-eng) | Emil Kowalski | ★57.9k | **S** | Emil Kowalski's way of judging polish, from component details to motion. | **Principles -> Flutter** — Gold-standard design-engineering polish (optical alignment, micro-motion, tactile feel, restraint); maps directly to Flutter `Curves`, `SpringSimulation`, and widget craft. |
| 6 | [`hallmark`](https://github.com/Nutlope/hallmark) | Hassan El Mghari | ★57.1k | **B** | Gives new pages a deliberate look, so they read as designed. | **Web/Page Bias** — Focused on giving new web pages a deliberate editorial look; partially relevant to Assetly's Home hero, less so for dense utility screens. |
| 7 | [`baseline-ui`](https://github.com/ibelick/ui-skills/tree/main/skills/baseline-ui) | Julien Thibeaut | ★11.2k | **A** | A quick cleanup pass for spacing, hierarchy and type in rough UI code. | **Principles -> Flutter** — Fast cleanup checklist for spacing, visual hierarchy, and type in rough UI code; easy to translate to Flutter `EdgeInsets`, `TextTheme`, and `SizedBox` rhythm. |
| 8 | [`antislop-ui`](https://github.com/miqdadbadjuber/anti-slop/tree/main/skills/antislop-ui) | Miqdad Badjuber | ★9.5k | **S** | Keeps color, layout, components and motion clear of common AI habits. | **Principles -> Flutter** — Targets generic AI UI habits across color, layout, components, and motion—high value for auditing Assetly screens for visual monotony. |
| 9 | [`no-ai-design-slop`](https://github.com/MengTo/Skills/tree/main/agent-skills/ui/no-ai-design-slop) | Meng To | ★7.7k | **A** | Spots and strips the default choices that make a design look generated. | **Principles -> Flutter** — Spots generated visual clichés (default gradients, generic card stacks, uniform spacing); useful companion during visual audits. |
| 10 | [`interface-design`](https://github.com/Dammyjay93/interface-design) | Oyindamola Akinleye | ★6.0k | **S** | Careful design for dashboards, settings and other dense product UI. | **Directly Applicable** — Specifically focused on dashboards, settings, and dense product UI—an exact domain match for Assetly's asset list, medicine box, stats, and settings. |
| 11 | [`make-interfaces-feel-better`](https://github.com/jakubkrehel/make-interfaces-feel-better) | Jakub Krehel | ★4.1k | **S** | Small engineering details that make an interface feel finished. | **Principles -> Flutter** — High-leverage small engineering details (press feedback, alignment, smooth state transitions) that separate polished native apps from rough prototypes. |
| 12 | [`hue`](https://github.com/dominikmartn/hue) | Dominik Martin | ★920 | **B** | Writes a new design-language skill from a brand or a reference you love. | **Brand Extraction** — Synthesizes a design-language skill from a reference brand; handy if Assetly adopts a bespoke aesthetic reference (e.g. Braun / Things 3 / Apple Wallet). |
| 13 | [`brand-visual-language`](https://github.com/dembrandt/dembrandt-skills/tree/main/skills/brand-visual-language) | Dembrandt | ★195 | **S** | Picks shapes, corners and icon style that match the brand’s character. | **Directly Applicable** — Aligns shapes, corner radii, and icon style with brand character—directly supports Assetly's icon unification (replacing inconsistent emojis) and card geometry. |

### Category: Review (14 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`break-ui`](https://github.com/emilkowalski/skills/tree/main/skills/break-ui) | Emil Kowalski | ★57.9k | **S** | Feeds a component worst-case data, from long names to empty lists. | **Directly Applicable** — Essential stress-test 走查 protocol: worst-case data (0 items, 100+ items, long CJK names, ¥9,999,999.99, missing photos, 1.3x font scale) in Flutter. |
| 2 | [`web-design-guidelines`](https://github.com/vercel-labs/agent-skills/tree/main/skills/web-design-guidelines) | Vercel Labs | ★34.4k | **A** | Checks UI code against a long list of interface rules, line by line. | **Rules -> Flutter** — Comprehensive line-by-line UI rulebook; filter out DOM/HTML rules and retain interaction, focus, layout, and feedback rules for Flutter. |
| 3 | [`interface-review`](https://github.com/jakubkrehel/skills/tree/main/skills/interface-review) | Jakub Krehel | ★12.3k | **S** | Catches the UI regressions a code change sneaks in before you merge. | **Directly Applicable** — Regression-focused pre-merge UI review methodology—perfect for comparing BEFORE vs AFTER emulator screenshots in Assetly. |
| 4 | [`improve-ui`](https://github.com/ibelick/ui-skills/tree/main/skills/improve-ui) | Julien Thibeaut | ★11.2k | **S** | Audits a live product screen and writes fix plans that keep its style. | **Directly Applicable** — Audits a live product screen and writes concrete fix plans while preserving brand identity—core workflow for Assetly's UI walkthrough. |
| 5 | [`audit-ai-design-slop`](https://github.com/MengTo/Skills/tree/main/agent-skills/ui/audit-ai-design-slop) | Meng To | ★7.7k | **A** | Audits a site or mockup for generated clichés and known UI defects. | **Principles -> Flutter** — Checklist for spotting AI clichés and common UI defects; useful as a secondary lens on Assetly's Home & Stats cards. |
| 6 | [`web-quality-audit`](https://github.com/addyosmani/web-quality-skills/tree/main/skills/web-quality-audit) | Addy Osmani | ★3.1k | **C** | Audits a site for speed, accessibility, SEO and overall web quality. | **Web/SEO-Specific** — Focuses on Lighthouse, Core Web Vitals, and web SEO—mostly irrelevant to a local-first Flutter Android/iOS app (keep only general accessibility/perf spirit). |
| 7 | [`refactoring-ui`](https://github.com/wondelai/skills/tree/main/refactoring-ui) | wondelai | ★2.7k | **S** | Turns a UI that feels amateur into one with clear structure and polish. | **Directly Applicable** — Classic visual-hierarchy & polish transformation playbook (visual weight, de-emphasizing borders, spacing scale, color restraint)—100% framework-agnostic. |
| 8 | [`ux-audit`](https://github.com/jezweb/claude-skills/tree/main/plugins/dev-tools/skills/ux-audit) | Jeremy Dawes | ★1.1k | **S** | Clicks through a live app like a real user to catch what reviews miss. | **Directly Applicable** — Walks through a live app like a real user (走查) to uncover flow friction, dead ends, and state gaps—maps directly to ADB/emulator walkthroughs. |
| 9 | [`ux-heuristics`](https://github.com/wondelai/skills/tree/main/ux-heuristics) | wondelai | ★2.7k | **S** | Runs a usability check against classic heuristics and ranks the issues. | **Directly Applicable** — Nielsen's usability heuristics + severity ranking (P0–P3)—gives Assetly's audit reports objective prioritization. |
| 10 | [`userinterface-wiki`](https://github.com/raphaelsalaja/userinterface-wiki) | Raphael Salaja | ★955 | **S** | A deep checklist of web UI practice, from motion to icons and sound. | **Principles -> Flutter** — Deep encyclopedia of UI craft covering motion, icons, haptics/sound, and component details—rich source of audit checkpoints for Flutter. |
| 11 | [`design-everyday-things`](https://github.com/wondelai/skills/tree/main/design-everyday-things) | wondelai | ★2.7k | **A** | Uses affordances, signifiers and feedback to explain confusing UI. | **Directly Applicable** — Affordances, signifiers, conceptual models, and feedback—helps diagnose confusing icons, hidden gestures, or unclear asset/medicine status controls. |
| 12 | [`ui-review`](https://github.com/arla6ka/design.how/tree/main/skills/ui-review) | Arlan Marat | ★502 | **S** | Critiques a screen or flow before shipping and ranks what is broken. | **Directly Applicable** — Pre-ship screen & flow critique with prioritized defect ranking—ideal structure for Assetly's UI audit deliverable. |
| 13 | [`visual-emphasis-and-hierarchy`](https://github.com/dembrandt/dembrandt-skills/tree/main/skills/visual-emphasis-and-hierarchy) | Dembrandt | ★195 | **S** | Uses size, color, weight and position to make the main action obvious. | **Directly Applicable** — Uses size, weight, color, and position to make primary metrics/actions unmistakable—directly fixes monotonous Home dashboard cards. |
| 14 | [`anti-slop`](https://github.com/Gesso-Build/skills) | Gesso Build | ★94 | **B** | Runs dozens of fixed design checks on HTML and CSS, no guesswork. | **HTML/CSS-Bound** — Automated fixed checks on HTML and CSS; rules are useful inspiration, but implementation is tightly coupled to web markup. |

### Category: Typography (6 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`better-typography`](https://github.com/jakubkrehel/skills/tree/main/skills/better-typography) | Jakub Krehel | ★12.3k | **A** | Gets the small text details right, from line breaks to quote marks. | **Principles -> Flutter** — Micro-typography polish (line breaks, punctuation, CJK/Latin rhythm, tabular figures); translate to Flutter `TextStyle`, `FontFeature.tabularFigures()`, and `TextHeightBehavior`. |
| 2 | [`web-typography`](https://github.com/wondelai/skills/tree/main/web-typography) | wondelai | ★2.7k | **B** | Choosing and pairing web fonts, then setting them for easy reading. | **Web Font Focus** — Web font pairing and loading; partially useful if Assetly bundles a custom display/numeric font (e.g. Inter / DIN / PingFang + tabular nums), otherwise system fonts suffice. |
| 3 | [`make-font`](https://github.com/arla6ka/design.how/tree/main/skills/make-font) | Arlan Marat | ★502 | **C** | Builds your own typeface from a few fonts you like. | **Not Needed** — Building a custom typeface from scratch is unnecessary overhead for a personal asset management app. |
| 4 | [`typography-audit`](https://github.com/mblode/agent-skills/tree/main/skills/typography-audit) | Matthew Blode | ★210 | **A** | Checks font loading, scale, measure and punctuation, rule by rule. | **Principles -> Flutter** — Systematic rule-by-rule check of scale, line-height, measure, and alignment; adapt to Flutter `TextTheme` and `MediaQuery.textScaler` audit. |
| 5 | [`kinetic-typography`](https://github.com/arla6ka/design.how/tree/main/vault/kinetic-typography/skill) | Arlan Marat | ★502 | **C** | A big serif glyph cut into tiles that slide apart as it moves. | **Marketing/Web Effect** — Tiled serif headline motion effect for hero marketing sites; does not fit a dense utility mobile app. |
| 6 | [`modular-scale-typography`](https://github.com/dembrandt/dembrandt-skills/tree/main/skills/modular-scale-typography) | Dembrandt | ★195 | **A** | Sets font sizes from a single ratio so they all feel related. | **Directly Applicable** — Establishes harmonious type scale ratios across Hero KPI, section titles, card titles, body, and captions in Flutter `TextTheme`. |

### Category: Color (7 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`theme-factory`](https://github.com/anthropics/skills/tree/main/skills/theme-factory) | Anthropic | ★197k | **C** | Ten ready themes to style slides, docs and pages in one consistent look. | **Slides/Docs Focus** — Ten preset themes for slides and docs; Assetly already has dynamic theme seeds + Dark/Light mode. |
| 2 | [`better-colors`](https://github.com/jakubkrehel/skills/tree/main/skills/better-colors) | Jakub Krehel | ★12.3k | **S** | A full color workflow: generate palettes, name tokens, test contrast. | **Principles -> Flutter** — End-to-end color workflow (tonal scales, semantic tokens, WCAG contrast testing)—maps cleanly to Flutter Material 3 `ColorScheme` and custom `ThemeExtension`. |
| 3 | [`color-palette`](https://github.com/jezweb/claude-skills/tree/main/plugins/design-assets/skills/color-palette) | Jeremy Dawes | ★1.1k | **S** | Grows one brand color into a full, accessible palette with dark mode. | **Directly Applicable** — Expands one brand/seed color into an accessible Light + Dark palette—directly improves Assetly's multi-theme-color selector and Dark mode contrast. |
| 4 | [`color-expert`](https://github.com/meodai/skill.color-expert) | David Aerne | ★664 | **A** | A deep color reference for palettes, color spaces, contrast and naming. | **Reference** — Deep reference on perceptual color spaces (OKLCH/HCT) and contrast—aligns well with Flutter Material 3's HCT tonal palette engine. |
| 5 | [`algorithmic-color-palette`](https://github.com/dembrandt/dembrandt-skills/tree/main/skills/algorithmic-color-palette) | Dembrandt | ★195 | **A** | Grows one brand color into a complete UI palette, greys included. | **Directly Applicable** — Generates complete UI palettes including tinted neutrals/greys from a single brand color—great for replacing raw `#1E1E1E`/`#F5F5F5` neutrals with cohesive surfaces. |
| 6 | [`tailwind-theme-builder`](https://github.com/jezweb/claude-skills/tree/main/plugins/frontend/skills/tailwind-theme-builder) | Jeremy Dawes | ★1.1k | **C** | Sets up a themed Tailwind and shadcn/ui base with dark mode. | **Tailwind/shadcn-Only** — Specific to Tailwind CSS and shadcn/ui token files; not applicable after confirming Assetly is Flutter. |
| 7 | [`color-mode-and-theme`](https://github.com/dembrandt/dembrandt-skills/tree/main/skills/color-mode-and-theme) | Dembrandt | ★195 | **A** | Helps you choose dark mode, light mode, or a toggle between them. | **Directly Applicable** — Guides Light/Dark mode surface elevation, contrast, and semantic consistency—directly relevant to Assetly's Light/Dark/System theme toggle. |

### Category: Layout (7 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`responsive-design`](https://github.com/wshobson/agents/tree/main/plugins/ui-design/skills/responsive-design) | Seth Hobson | ★42.6k | **A** | Makes components reflow cleanly on any screen, phone to wide desktop. | **Principles -> Flutter** — Clean reflow across phone widths (360dp–430dp), foldables, tablets, and desktop—maps to Flutter `LayoutBuilder`, `MediaQuery`, and adaptive breakpoints. |
| 2 | [`better-layout`](https://github.com/jakubkrehel/skills/tree/main/skills/better-layout) | Jakub Krehel | ★12.3k | **A** | Keeps grouping and alignment intact when a layout is resized. | **Principles -> Flutter** — Preserves visual grouping and alignment across sizes and text scales—vital when CJK text wraps or user increases Android font size. |
| 3 | [`visual-design-foundations`](https://github.com/wshobson/agents/tree/main/plugins/ui-design/skills/visual-design-foundations) | Seth Hobson | ★42.6k | **S** | Type, color, spacing and icon basics for a visual system that holds. | **Directly Applicable** — Cohesive spacing scale, grid, color, type, and icon fundamentals—backbone for Assetly's Design System. |
| 4 | [`antislop-layoutmobile`](https://github.com/miqdadbadjuber/anti-slop/tree/main/skills/antislop-layoutmobile) | Miqdad Badjuber | ★9.5k | **S** | Keeps grids, overflow and tap targets sound from phone to desktop. | **Directly Applicable** — Mobile-first audit of grids, horizontal overflow, safe areas, and touch targets (≥44–48dp)—one of the highest-value skills for Assetly Android/iOS. |
| 5 | [`alignment`](https://github.com/raphaelsalaja/skills/tree/main/skills/alignment) | Raphael Salaja | ★67 | **S** | Finds the tiny misalignments the eye feels but can’t quite name. | **Directly Applicable** — Detects subtle optical/baseline/edge misalignments across rows, icons, and cards—huge polish multiplier on Flutter list & dashboard cards. |
| 6 | [`agency-grid-layout-minimal`](https://github.com/MengTo/Skills/tree/main/agent-skills/web-design/agency-grid-layout-minimal) | Meng To | ★7.7k | **C** | A strict editorial grid with big type and quiet labels, studio style. | **Editorial/Web Marketing** — Studio/agency website editorial grid; wrong layout paradigm for a mobile personal asset tracker. |
| 7 | [`viewports`](https://github.com/raphaelsalaja/skills/tree/main/skills/viewports) | Raphael Salaja | ★67 | **A** | Tests a page across widths and zoom levels, then lists what breaks. | **Principles -> Flutter** — Multi-width and zoom-level stress audit—translate to testing Flutter across 360×800, 412×915, tablet, and `textScaler` 0.85x–1.5x. |

### Category: Motion (18 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`animate`](https://github.com/emilkowalski/skills/tree/main/skills/animate) | Emil Kowalski | ★57.9k | **S** | Decides if something should move, then picks the curve and writes it. | **Principles -> Flutter** — First decides *whether* something should move, then picks exact curves/durations—translates directly to Flutter `Curves` and `Animated*` widgets. |
| 2 | [`interaction-design`](https://github.com/wshobson/agents/tree/main/plugins/ui-design/skills/interaction-design) | Seth Hobson | ★42.6k | **S** | Microinteractions, transitions and feedback that add polish to UI. | **Directly Applicable** — Micro-interactions, tactile press/toggle feedback, and state transitions—maps directly to Flutter `InkWell`, `HapticFeedback`, and implicit animations. |
| 3 | [`apple-design`](https://github.com/emilkowalski/skills/tree/main/skills/apple-design) | Emil Kowalski | ★57.9k | **S** | Apple's fluid, physical motion and gesture thinking, brought to the web. | **Directly Applicable** — Fluid, interruptible, physical motion & gesture philosophy (springs, velocity inheritance, rubber-banding)—gold standard for Flutter `SpringSimulation` & `BouncingScrollPhysics`. |
| 4 | [`vercel-react-view-transitions`](https://github.com/vercel-labs/agent-skills/tree/main/skills/react-view-transitions) | Vercel Labs | ★34.4k | **C** | Native-feeling transitions in React with the View Transition API. | **React/Web API-Only** — Specific to React + browser View Transition API (`document.startViewTransition`); Flutter uses `Hero`, `PageRouteBuilder`, and `animations` package instead. |
| 5 | [`gestures`](https://github.com/emilkowalski/skills/tree/main/skills/gestures) | Emil Kowalski | ★57.9k | **S** | Drag and swipe interactions that feel attached to your finger. | **Principles -> Flutter** — Direct-manipulation drag/swipe physics that stay attached to the finger—translates directly to Flutter `GestureDetector`, `Dismissible`, `DraggableScrollableSheet`, and `SpringSimulation`. |
| 6 | [`gsap-scrolltrigger`](https://github.com/greensock/gsap-skills/tree/main/skills/gsap-scrolltrigger) | GreenSock | ★18.7k | **C** | The official guide to scroll-linked motion, pinning and scrubbing. | **GSAP/Web-Only** — Web GSAP ScrollTrigger pinning/scrubbing library; Flutter uses `CustomScrollView` + `SliverPersistentHeader` + `ScrollController`. |
| 7 | [`fixing-motion-performance`](https://github.com/ibelick/ui-skills/tree/main/skills/fixing-motion-performance) | Julien Thibeaut | ★11.2k | **S** | Finds and fixes animation jank, from layout thrash to heavy blurs. | **Principles -> Flutter** — Eliminates jank, layout thrash, and expensive blurs—translates directly to Flutter Impeller best practices (`RepaintBoundary`, avoiding `Opacity` over large subtrees, capping `BackdropFilter` sigma, `const` widgets). |
| 8 | [`gsap-core`](https://github.com/greensock/gsap-skills/tree/main/skills/gsap-core) | GreenSock | ★18.7k | **C** | The official guide to tweens, easing, staggers and reduced motion. | **GSAP/Web-Only** — GSAP JS API specifics; general tween/stagger/reduced-motion concepts are already covered better by `animate` and `ui-animation`. |
| 9 | [`scroll-craft`](https://github.com/nateherkai/scroll-craft) | Nate Herk | ★5.2k | **C** | Builds a scroll-led landing page around one standout moment. | **Web Marketing-Only** — Scroll-choreographed SaaS landing page storytelling; not suited for a mobile asset management app. |
| 10 | [`animation-principles`](https://github.com/iart-ai/motion-design-skills/tree/main/skills/animation-principles) | iart-ai | ★242 | **A** | Uses classic animation fundamentals to make stiff motion feel alive. | **Directly Applicable** — Disney/classic animation fundamentals (anticipation, follow-through, arcs, timing) to replace robotic linear transitions in Flutter. |
| 11 | [`gsap-plugins`](https://github.com/greensock/gsap-skills/tree/main/skills/gsap-plugins) | GreenSock | ★18.7k | **C** | The official guide to Flip, Draggable, SplitText and other plugins. | **GSAP/Web-Only** — GSAP Flip/Draggable/SplitText JS plugins; irrelevant to Flutter. |
| 12 | [`motion-art-direction`](https://github.com/iart-ai/motion-design-skills/tree/main/skills/motion-art-direction) | iart-ai | ★242 | **B** | Sets a motion language and art direction for a motion graphics piece. | **Motion Graphics Bias** — Art direction for motion-graphics videos/pieces; minor inspiration for Assetly's hero ambient mood. |
| 13 | [`motion-design`](https://github.com/LottieFiles/motion-design-skill) | LottieFiles | ★3.3k | **A** | Timing, easing and choreography rules for animation with feeling. | **Directly Applicable** — Timing, easing, and choreography rules from LottieFiles; useful both for Flutter animations and if Assetly ever adds Lottie/Rive micro-animations. |
| 14 | [`micro-interaction`](https://github.com/iart-ai/web-animation-skills/tree/main/skills/micro-interaction) | iart-ai | ★96 | **S** | Hover, press, toggle and toast feedback that feels responsive. | **Principles -> Flutter** — Press, toggle, chip selection, and toast feedback—directly upgrades Assetly's daily interactions (adding items, checking off medicine doses, switching filters). |
| 15 | [`make-motion`](https://github.com/arla6ka/design.how/tree/main/skills/make-motion) | Arlan Marat | ★502 | **C** | Turns your product into a launch or feature video. | **Marketing Video** — Creates product launch/feature videos; irrelevant to in-app UI design and audit. |
| 16 | [`svg-animation`](https://github.com/iart-ai/web-animation-skills/tree/main/skills/svg-animation) | iart-ai | ★96 | **A** | Line draw-ons, path morphs and animated icons in SVG. | **Adaptable to Flutter** — Path morphing and animated icon principles—can inspire Flutter `CustomPainter` path metrics (`PathMetric.extractPath`) or Rive animated icons. |
| 17 | [`ui-animation`](https://github.com/mblode/agent-skills/tree/main/skills/ui-animation) | Matthew Blode | ★210 | **S** | One toolkit for designing, auditing and timing interface motion. | **Directly Applicable** — Unified toolkit for designing, auditing, and timing interface motion (duration budgets, reduced motion, choreography)—excellent for Assetly's audit skill. |
| 18 | [`page-transition-animation`](https://github.com/iart-ai/web-animation-skills/tree/main/skills/page-transition-animation) | iart-ai | ★96 | **B** | Smooth transitions between pages and routes, with View Transitions. | **Concept -> Flutter** — Web View Transitions implementation is web-only, though its directional/shared-element route transition principles map to Flutter `Hero` & `CupertinoPageRoute`. |

### Category: Effects (16 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`algorithmic-art`](https://github.com/anthropics/skills/tree/main/skills/algorithmic-art) | Anthropic | ★197k | **B** | Code-made generative art you can tweak and rerun with the same seed. | **Creative Reference** — Seeded generative art patterns; could inspire subtle procedural card backgrounds in Flutter `CustomPainter`, though secondary. |
| 2 | [`kubai-icons`](https://github.com/kubai087/kubai-icons) | Kubai087 | ★985 | **A** | Draws a matching set of icons that move like the real object on hover. | **Icon Inspiration** — Cohesive icon sets with playful object-authentic motion—great inspiration for Assetly's unified item icons (adapted from hover to tap/selection states on mobile). |
| 3 | [`anatomy`](https://github.com/wheresryan22/anatomy) | Ryan | ★28.0k | **B** | Draws a technical concept as an intricate isometric object in SVG. | **Illustration Style** — Intricate isometric SVG objects; potentially inspiring for an empty-state or hero asset illustration, though too detailed for small 24–32dp list icons. |
| 4 | [`canvas-design`](https://github.com/anthropics/skills/tree/main/skills/canvas-design) | Anthropic | ★197k | **C** | Posters and visual pieces exported as PNG or PDF, led by a design idea. | **Print/Poster Export** — Static PNG/PDF posters; not for interactive mobile UI. |
| 5 | [`shader-dev`](https://github.com/MiniMax-AI/skills/tree/main/skills/shader-dev) | MiniMax | ★13.9k | **S** | Shader techniques from ray marching to fluids and particles. | **GLSL -> Flutter Impeller** — GLSL shader techniques (noise, fluids, subtle lighting, particles)—translates directly to Flutter's native `FragmentProgram` (`.frag` GLSL shaders running natively on Impeller at 60/120fps)! |
| 6 | [`add-shader-cursor-trail`](https://github.com/MengTo/Skills/tree/main/agent-skills/web-design/add-shader-cursor-trail) | Meng To | ★7.7k | **C** | A twinkling halftone trail that follows the cursor across a hero. | **Desktop Mouse-Only** — Cursor-following trail effect; meaningless on touch-first Android/iOS mobile devices. |
| 7 | [`threejs-shaders`](https://github.com/CloudAI-X/threejs-skills/tree/main/skills/threejs-shaders) | CloudAI-X | ★4.3k | **A** | Custom GLSL shaders for Three.js, from uniforms to extended materials. | **GLSL Concepts -> Flutter** — Three.js API is web-only, EXCEPT the custom GLSL uniform/fragment shader math translates directly to Flutter `FragmentProgram` shaders (or if embedding a local Three.js canvas). |
| 8 | [`build-threejs-scroll-worlds`](https://github.com/MengTo/Skills/tree/main/agent-skills/web-design/build-threejs-scroll-worlds) | Meng To | ★7.7k | **C** | A single 3D scene the visitor flies through as they scroll. | **Web 3D Marketing** — Full-page scroll-through 3D web worlds; way too heavy and off-domain for Assetly's mobile Home screen. |
| 9 | [`threejs-postprocessing`](https://github.com/CloudAI-X/threejs-skills/tree/main/skills/threejs-postprocessing) | CloudAI-X | ★4.3k | **C** | Adds glow, blur and other screen effects to Three.js scenes. | **Web Three.js Heavy** — Bloom/blur post-processing passes are battery/GPU killers on mid-range Android devices and overkill for Assetly. |
| 10 | [`shaders-cursor-ripples`](https://github.com/MengTo/Skills/tree/main/agent-skills/web-design/shaders-cursor-ripples) | Meng To | ★7.7k | **C** | A fluid ripple that follows the cursor across an image. | **Desktop Mouse-Only** — Cursor-driven image ripple; desktop pointer effect (though touch-ripple shader math could be adapted if ever needed). |
| 11 | [`pixel2motion`](https://github.com/nolangz/pixel2motion) | NolanLai | ★2.7k | **C** | Turns a bitmap logo into crisp SVG, then into a logo animation. | **Logo Video/Web** — Bitmap logo vectorization + animation; one-off branding utility, not ongoing app UI craft. |
| 12 | [`holo`](https://github.com/arla6ka/design.how/tree/main/vault/holo/skill) | Arlan Marat | ★502 | **A** | A holographic card that tilts to the pointer with shifting rainbow foil. | **Shader/Tilt -> Flutter** — Tilting holographic/iridescent card foil effect—can be adapted cleanly to Flutter via gyroscope (`sensors_plus`) or drag tilt + `FragmentProgram` shader for Assetly's Home Hero Asset Vault Card! |
| 13 | [`ambient-section-particles`](https://github.com/MengTo/Skills/tree/main/agent-skills/web-design/ambient-section-particles) | Meng To | ★7.7k | **A** | A light layer of petals, snow or sparks drifting through one section. | **Concept -> Flutter** — Subtle drifting ambient particles—maps cleanly to a lightweight Flutter `CustomPainter` or Impeller shader layer behind Assetly's Home Hero card (with `MediaQuery.disableAnimations` fallback). |
| 14 | [`liquid-metal`](https://github.com/arla6ka/design.how/tree/main/vault/liquid-metal/skill) | Arlan Marat | ★502 | **B** | A WebGL shader that turns a single word into molten chrome. | **Shader Reference** — Molten chrome WebGL shader; too loud for utility text, but specular/metallic GLSL math is useful reference for subtle glass/metal sheen. |
| 15 | [`icon-set-generator`](https://github.com/jezweb/claude-skills/tree/main/plugins/design-assets/skills/icon-set-generator) | Jeremy Dawes | ★1.1k | **S** | Draws a consistent set of custom SVG icons for a project. | **Directly Applicable** — Systematically designs a visually consistent custom SVG icon set—directly solves Assetly's inconsistent emoji item icons (bundle as `flutter_svg` assets!). |
| 16 | [`ai-lights`](https://github.com/arla6ka/design.how/tree/main/vault/ai-lights/skill) | Arlan Marat | ★502 | **A** | A glowing rim that shifts shape to show what an AI agent is doing. | **Concept -> Flutter** — Ambient animated glowing rim indicating AI processing—fits Assetly's **AI Item Recognition** dialog/scanner beautifully using a Flutter `FragmentProgram` or `SweepGradient` border shader! |

### Category: Accessibility (7 skills)

| # | Skill | Author | Stars | Tier | Description (Topinspo) | Flutter Applicability & Adaptation |
|---:|---|---|---:|:---:|---|---|
| 1 | [`accessibility-compliance`](https://github.com/wshobson/agents/tree/main/plugins/ui-design/skills/accessibility-compliance) | Seth Hobson | ★42.6k | **S** | Builds WCAG 2.2 interfaces that work with assistive technology. | **Principles -> Flutter** — WCAG 2.2 compliance rules (contrast, target size, focus, labels)—maps directly to Flutter `Semantics`, `ExcludeSemantics`, and TalkBack/VoiceOver. |
| 2 | [`fixing-accessibility`](https://github.com/ibelick/ui-skills/tree/main/skills/fixing-accessibility) | Julien Thibeaut | ★11.2k | **B** | Patches the HTML gaps that block keyboard and screen readers. | **HTML/ARIA-Specific** — Patches HTML/ARIA markup; principles are good, but code fixes are DOM-specific. |
| 3 | [`wcag-audit-patterns`](https://github.com/wshobson/agents/tree/main/plugins/accessibility-compliance/skills/wcag-audit-patterns) | Seth Hobson | ★42.6k | **S** | A WCAG 2.2 audit with automated and manual checks, plus fixes. | **Directly Applicable** — Structured automated + manual WCAG 2.2 audit checklists—ideal for checking Assetly's 8 theme color presets in both Light and Dark mode. |
| 4 | [`accessibility`](https://github.com/addyosmani/web-quality-skills/tree/main/skills/accessibility) | Addy Osmani | ★3.1k | **A** | Audits a page against WCAG 2.2, then fixes what it finds. | **Principles -> Flutter** — WCAG 2.2 audit-and-fix workflow; translate DOM checks to Flutter `SemanticsDebugger` and Android Accessibility Scanner. |
| 5 | [`accessibility-lead`](https://github.com/Community-Access/accessibility-agents/tree/main/skills/accessibility-lead) | Community Access | ★449 | **A** | Brings in the right accessibility checks before UI code is written. | **Process** — Shifts accessibility checks left before coding; good habit to bake into Assetly's pre-code Design Skill. |
| 6 | [`keyboard`](https://github.com/raphaelsalaja/skills/tree/main/skills/keyboard) | Raphael Salaja | ★67 | **B** | Tabs through a live page and reports controls the keyboard can't use. | **Desktop/External KB** — Keyboard tab-order testing; low priority on Android touch, useful if Assetly also ships Windows/macOS desktop builds. |
| 7 | [`alt-text-headings`](https://github.com/Community-Access/accessibility-agents/tree/main/skills/alt-text-headings) | Community Access | ★449 | **A** | Alt text, heading order, titles and landmarks done properly. | **Principles -> Flutter** — Clear labels, semantic headings, and landmarks—translates to Flutter `Semantics(header: true, label: ...)` especially when replacing emojis with custom SVGs. |

## 1.4 Less Relevant Skills (Tier C — Exclude from Assetly's Flutter Skill) & Why

To keep Assetly's reusable Design Skill focused and prevent web/marketing anti-patterns from leaking into Flutter code, explicitly **exclude** these **18 Tier-C skills**:

1. **Web-API / JS-Framework Locked (6 skills)**:
   - `tailwind-theme-builder` (Tailwind CSS + shadcn/ui config only)
   - `vercel-react-view-transitions` (React + browser `document.startViewTransition` API; Flutter uses `Hero` & `PageRouteBuilder`)
   - `gsap-core`, `gsap-scrolltrigger`, `gsap-plugins` (GreenSock JS web animation library; Flutter uses `AnimationController`, `CustomScrollView`/`Slivers`, `SpringSimulation`)
   - `web-quality-audit` (Web Lighthouse / Core Web Vitals / SEO; irrelevant to native local-first Flutter APK)
2. **Desktop Mouse-Pointer Effects (2 skills)**:
   - `add-shader-cursor-trail`, `shaders-cursor-ripples` (Hover/cursor trails assume a desktop mouse pointer, which does not exist on touch-first Android/iOS phones)
3. **Heavy 3D Web Marketing / Scroll-Jacking (4 skills)**:
   - `build-threejs-scroll-worlds`, `threejs-postprocessing`, `scroll-craft`, `agency-grid-layout-minimal` (Scroll-led marketing landing pages and heavy GPU bloom post-processing hurt battery, readability, and utility efficiency on mobile)
4. **Non-App-UI Media / Branding One-Offs (6 skills)**:
   - `make-font` (building a custom font), `kinetic-typography` (tiled display marketing glyph), `canvas-design` (static PNG/PDF posters), `theme-factory` (slide/doc presets), `make-motion` (launch promo videos), `pixel2motion` (logo animation utility).

---

## Flutter 工程落地转译模式（Skill Patterns → Dart/Flutter）

| 精选 Skill 组合 | 核心设计方法论 | Assetly / Flutter 工程落地模式 |
|---|---|---|
| `interface-design` + `refactoring-ui` + `visual-emphasis-and-hierarchy` | 密集型工具页信息分层、去多余边框、建立主次焦点 | 用 Bento 非对称首页卡片替代同宽纯色卡堆叠；3 阶灰度文字层级；去冗余分割线改用 `8/12/16dp` 留白节奏 |
| `improve-ui` + `ui-review` + `ux-audit` + `ux-heuristics` | 真机走查、保风格整改计划、P0–P3 缺陷分级 | 遵循 `SKILL.md` 四步 SOP：抓图 → 6 症状初筛 → 词汇定位 → BEFORE/AFTER 对比拼图验收 |
| `break-ui` + `viewports` + `antislop-layoutmobile` | 极端数据压测、多屏宽/字号缩放、移动端热区 | 压测 0 项 / 100 项 / 35 字中文 / `¥9,999,999.99` / `textScaler 1.3x`；全站强制 `≥44–48dp` 触控热区 |
| `emil-design-eng` + `apple-design` + `animate` + `gestures` + `fixing-motion-performance` | 物理弹簧、可打断手势、克制时长、零掉帧性能 | `SpringSimulation` + `Curves.easeOutCubic` (200–280ms) + `Hero` 共享元素 + `RepaintBoundary` + `TickerMode` 切页冻结 |
| `shader-dev` + `threejs-shaders` (GLSL) + `holo` + `ai-lights` | GLSL 流体/玻璃/光环着色器数学 | 编译期 `shaders/*.frag` + `dart:ui` `FragmentProgram` 运行于 Impeller Vulkan/Metal（拒绝 WebView Three.js 进滚动页） |
| `icon-set-generator` + `kubai-icons` + `brand-visual-language` | 统一几何语言、一致圆角与离线矢量资产 | `lucide_icons`（UI Chrome）+ IconPark `.svg.vec` 预编译向量（Asset Object）+ 3 层 SQLite/WebDAV 无损兼容 |
| `better-colors` + `color-palette` + `better-typography` + `wcag-audit-patterns` | 明暗色阶、等宽数字、WCAG 2.2 对比度 | Material 3 `ColorScheme.fromSeed` + 深色强制用 `primary` 替代原始 `accent` + `FontFeature.tabularFigures()` + `Semantics` |
