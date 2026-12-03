---
name: assetly-design-audit
description: "物语 Assetly（及同类 Flutter 移动/跨平台应用）的标准化 UI 视觉走查（UI Audit）、界面重构、动效与 GLSL Shader 选型、统一物品图标体系（IconPark .svg.vec / 自绘 32×32 SVG）、明暗主题对比度打磨与前后截图对比验收技能。当用户提到 UI 走查、界面优化、视觉审计、首页单调、动效/Three.js/Shader、图标不统一/替换 Emoji、暗黑模式对比度、状态栏异常、触摸热区、设计规范或 design audit / UI review / Flutter polish / visual regression 时触发使用。"
---

# Assetly Design & UI Audit Skill（物语 Flutter 视觉设计与走查技能）

本技能沉淀自 **Topinspo**（88 个精选 AI 设计技能的 Flutter 适配矩阵 + 105 项中英双语设计词汇病理诊断库）与 **Assetly（物语）Flutter 实机审计实践**，用于在开发前定调、改版时防“AI 廉价模板感”、发版前做真机/模拟器 **UI 走查（Audit）与前后截图验收**。

> **按需加载参考手册（Progressive Disclosure）**：
> - 做页面诊断、需要精确词汇命名问题或查找 CSS → Flutter 等价 API 时，读取 [`references/design-vocabulary.md`](references/design-vocabulary.md)（完整 105 项设计词汇 + 6 大体感症状索引 + Flutter 检查点）。
> - 需要参考社区设计原则、动效/色彩/无障碍方法论或避免引入 Web-Only 反模式时，读取 [`references/flutter-design-skills.md`](references/flutter-design-skills.md)（完整 88 项 Topinspo Skills 的 Flutter S/A/B/C 分级矩阵与落地模式）。

---

## 1. 适用场景与核心定位

| 触发场景 | 本技能做什么 | 优先参考章节 / 文件 |
|---|---|---|
| **UI 走查 / 视觉体检**（`走查`、`UI audit`、`找问题`） | 按「抓图 → 6 体感初筛 → 105 词精准定位 → P0/P1/P2 分级」输出代码级整改清单 | 第 3 节 SOP + `references/design-vocabulary.md` |
| **首页/列表防单调与视觉升级** | 用非对称 Bento 层级、数据驱动彩带、Impeller GLSL 光场打破纯色静态卡片堆叠 | 第 4 节 + `references/flutter-design-skills.md` |
| **动效 / Three.js / Shader 决策** | 拦截 WebView Three.js 进滚动页陷阱，改用 Flutter 原生 `FragmentProgram` / `Matrix4` / `SpringSimulation` | 第 4 节动效与 Shader 决策树 |
| **物品图标统一 / 替代 Emoji** | 执行 `Lucide`（UI Chrome）+ `IconPark .svg.vec`（Asset Object）双层规范与 3 层无损兼容 | 第 5 节图标与自绘 SVG 规范 |
| **改版后视觉验收** | 在同分辨率/同明暗主题下抓取 AFTER 截图，拼图对比 BEFORE vs AFTER 并按红线卡点 | 第 3.4 节验收准出标准 |

---

## 2. Assetly 设计基线速查与实机走查红线

### 2.1 视觉语言基线（FlClash × Shadcn 极简工具美学）

| 维度 | Assetly 标准规范 | 关键文件 / 实现锚点 |
|---|---|---|
| **表面与层级** | 浅色底 `#F4F4F6`（混 4% accent）+ 纯白卡片 `#FFFFFF`；深色底 `#0A0A0C`（混 6% accent）+ 卡片 `#151518`；次级底托 `#F1F1F4` / `#212125`；极细描边 `0.5–1dp`（`border`） | `lib/src/theme/assetly_theme.dart` (`AssetlyColors`) |
| **圆角体系** | 全站统一 iOS 连续曲率超椭圆 `RoundedSuperellipseBorder`（`AppCorner`: `xs:8`, `sm:12`, `md:16`, `lg:20`, `xl:24`, `xxl:28`, `full:999`）；嵌套元素严格满足**同心圆角** `inner = max(0, outer - inset)` | `AppCorner` / `ShadCard` |
| **字号与数字** | 强对比编辑层级（`displaySmall 40/w800` → `headlineMedium 25/w800` → `titleMedium 15.5/w700` → `bodyMedium 13.5` → `bodySmall 12`）；正文中文行高 `1.45–1.6` | `AssetlyTheme` `TextTheme` |
| **触感交互** | 禁用沉闷水波纹（`NoSplash.splashFactory`），使用物理弹簧按压 `ElasticPress`（`SpringSimulation`）+ 轻触觉反馈 `HapticFeedback.selectionClick()` | `lib/src/ui/widgets/elastic_press.dart` |
| **导航壳层** | 窄屏（`<760dp`）底部毛玻璃悬浮胶囊 Dock（`BackdropFilter`）；宽屏（`≥760dp`）左侧 `NavigationRail`；二级页统一使用 `subPageAppBar`（圆形胶囊返回键） | `lib/src/ui/app_shell.dart`、`common.dart` |
| **图标双层制** | UI Chrome（导航、按钮、设置项）统一 `lucide_icons`；物品/空间/分类/药箱实物统一离线预编译向量 `.svg.vec`（彻底告别裸 Emoji 与光栅 3D 混排） | `item_icons.dart`、`item_icon.dart` |

### 2.2 不可触碰的 Android / Flutter 实机走查红线（Hard Redlines）

任何新页面或改版只要触发以下任意一条，直接判为 **P0/P1 阻断项**：

1. **状态栏图标不可见红线**：透明 `AppBar` / `subPageAppBar` **必须显式配置 `systemOverlayStyle`**（浅色模式 `SystemUiOverlayStyle.dark`，深色模式 `SystemUiOverlayStyle.light`），严禁出现白底白字状态栏。
2. **深色模式禁止裸用未适配的 `accent` 做前景**：深色卡片（`#151518`）上的徽章、图标、高亮文字必须使用经过亮度适配的 **`context.colors.primary`**（或按暗色明度提亮），禁止直接用原始 `context.colors.accent`（如 Zinc `#52525B`、Slate `#475569`、深蓝 `#2E7CF6` 会跌破 WCAG AA 4.5:1）。
3. **金额与动态数字强制等宽**：所有金额、日均成本、数量角标、倒计时（尤其是 `AnimatedMoney`）必须设置 `fontFeatures: [FontFeature.tabularFigures()]`，消除跳动抖动与列错位。
4. **中文化紧凑数值**：中文界面中严禁调用无 locale 的 `NumberFormat.compact()`（会产出 `¥52.4K`）；必须传 `NumberFormat.compact(locale: 'zh_CN')`（`¥5.24万`），同时严禁在中文详情页混入未翻译的英文全大写标题。
5. **图表节点防裁切**：`fl_chart` 折线图/面积图禁止使用 `FlClipData.all()` 裁掉边界数据圆点；必须使用 `FlClipData.none()` 并配合合理的坐标轴 `minY/maxY` 留白。
6. **移动端触控热区 ≥ 44–48dp**：所有独立可点按钮（如药箱「打卡」、设置「授权」、关闭按钮、筛选清除键）视觉可纤细，但点击热区必须满足 `minWidth: 44–48, minHeight: 44–48`。
7. **语义色严格分级**：药箱/质保等状态必须区分**已过期（`scheme.error` 红色）**与**临期预警（琥珀黄）**；资产状态必须完整区分 `active`（在役）、`idle`（闲置）、`disposed`（已处置），禁止合并误标。
8. **`IndexedStack` 切页休眠红线**：`AppShell` 使用 `IndexedStack` 保活 5 个 Tab，首页任何持续运行的 Shader/动画**必须**外包 `TickerMode(enabled: index == 0)` + `AppLifecycleListener` 退后台暂停，禁止后台空转烧电。
9. **拒绝无效占位与死控件**：上线前核验每个 Switch/ListTile/筛选器均有真实状态联动；删除无操作的静态废话横幅（如「数据存储：仅保存在本机」占满 Hero 指标位）与硬编码假日志。
10. **零裸 Emoji 混排与密钥脱敏**：禁止在表单/模型/空间节点硬编码未映射的裸 Emoji（如 `'💊'`、`'🗄️'`）；AI API Key 与 WebDAV 密码必须采用 `Secret Field` 等宽脱敏 + 框内显隐/复制图标。

---

## 3. 四步标准化 UI 走查流程（SOP）

### Step 1：实机/模拟器全量抓图（Capture）

- **设备与基线**：优先使用本地 Android 模拟器（如 `emulator-5554` / `1080×2400`）或真机，通过 `adb exec-out screencap -p > <path>.png` 抓取**完整设备帧**（不裁剪状态栏与导航栏）。
- **覆盖矩阵**（保持一致分辨率与真实数据密度，至少覆盖 10–12 帧）：
  1. 首页顶部（Light）+ 首页滚动底部（Light）+ 首页顶部（Dark）
  2. 完整统计弹窗 / 趋势视图
  3. 物品库列表 + 物品详情页 + 新增/编辑物品表单 + 图标选择器
  4. 家庭药箱（含进度环 + 临期/过期态）
  5. 空间与收纳透视（含子空间层级）
  6. 设置页 + 主题与外观页（验证色块网格与实时预览）
  7. AI 拍照/识别与扫码入口页
- **`break-ui` 极限压测场景**（合入前必测 4 组边界）：
  - **零数据**：0 物品 / 0 药品 → 检查 `Empty State` 是否具备「图标 + 一句说明 + 主引导按钮」。
  - **高密度**：100+ 物品 / 20+ 空间 / 单项多标签 → 检查 `Tag Overflow`、`Sticky Header`、`Edge Fade`、滚动帧率。
  - **极限文案**：35 字超长中文名、`¥9,999,999.99`、超长 WebDAV URL → 检查 `Line Clamp`、`Middle Truncation`、零黄色 `RenderFlex overflowed` 溢出条纹。
  - **无障碍极限**：系统字体放大 `1.3x` + 深色模式切换全部 7 套主题色（含低饱和 Zinc/Slate）→ 验证 WCAG AA 对比度与自动换行。

### Step 2：6 大“体感症状”透镜初筛（Symptom Triage）

逐张审视截图，先凭直觉勾选「哪里不对劲」，再顺藤摸瓜查对应设计词汇（完整 105 词映射见 `references/design-vocabulary.md`）：

| 体感症状（ZH / EN） | 一句话判断标准 | Assetly 高频命中词汇（优先核查） |
|---|---|---|
| **1. 看着挤 (`Cramped`)** | 贴边、太满、选项难点、行距打架 | `Padding`、`Gap`、`Proximity`、`Whitespace`、`Touch Target`、`Line Height`、`Proportional Inputs`、`Tag Overflow`、`Edge Fade` |
| **2. 没重点 (`No focus`)** | 全屏同权、白卡叠白卡、找不到主角 | `Hierarchy`、`Accent`、`Button Hierarchy`、`Bento Grid`、`Muted Text`、`Visual Emphasis`、`Progressive Disclosure`、`Key-Value Alignment`、`Divider vs. Space` |
| **3. 发飘发脏 (`Muddy`)** | 描边粗脏、圆角不齐、阴影糊、图标割裂、数字晃动 | `Concentric Radius`、`Border Radius`、`Nested Cards`、`Hairline Border`、`Layered Shadow`、`Contrast`、`Tint & Shade`、`Icon Container`、`Tabular Numbers`、`Baseline Alignment`、`Status Dot` |
| **4. 动效生硬 (`Stiff`)** | 0ms 硬切、无按压感、匀速呆板、列表整块闪现 | `Easing`、`Spring`、`Press State`、`Stagger`、`Shared Element` (`Hero`)、`Directional Motion`、`Exit Motion`、`Loading Button`、`Number Ticker`、`Undo Toast` |
| **5. 常见组件 (`UI patterns`)** | 控件用反、深层迷路、缺少空态/骨架/防误触 | `Modal vs. Drawer` (BottomSheet)、`Tabs vs. Segmented`、`Switch vs. Checkbox`、`Empty State`、`Inline Validation`、`Skeleton`、`Combobox`、`Input Affix`、`Breadcrumb`、`Selection Card`、`Secret Field` |
| **6. AI 界面 (`AI UI`)** | AI 识别等待黑盒、输出散乱、高危写入无确认 | `Prompt Composer`、`Suggested Prompts`、`Tool Call Steps`、`Structured Output`、`Approval Gate`、`Context Chips`、`Diff View`、`Undo Toast` |

### Step 3：精确词汇定位与 P0/P1/P2 分级（Diagnose & Prioritize）

每条缺陷必须按以下四元组记录，拒绝“不好看/有点怪”等模糊描述：

```markdown
- **[P0/P1/P2] 问题描述** — 词汇标签：`#<slug1>`, `#<slug2>`
  - **截图证据**：`<filename>.png`（指出具体区域）
  - **代码定位**：`lib/src/.../file.dart:L123-L145`
  - **修复指令**：可直接落地的 Flutter Widget / Token 修改方案
```

**优先级定义**：
- **P0（致命阻断）**：状态栏不可见、暗黑模式对比度跌破 4.5:1、死按钮/无效开关、业务状态误标（如已处置标成闲置、已过期标成琥珀黄）、布局溢出或崩溃。
- **P1（体验与一致性）**：导航栏样式割裂、图标风格混排（Emoji/3D/Lucide 冲突）、图表裁切、缺 `tabularFigures()`、英文缩写混入中文、触控热区 `<44dp`、冗余噪音文案与视觉孤儿布局（如 `7+1` 色块）。
- **P2（质感与动效跃升）**：首页静态单调缺乏视觉焦点、缺少 `StaggeredEntry` / `Hero` 过渡、单色分类进度条、缺少 `Number Ticker` / `Undo Toast` / 渐进式披露等旗舰打磨。

### Step 4：代码修复与 BEFORE vs AFTER 验收（Fix & Verify）

1. **只修不漂移**：改动必须遵守 Assetly 现有 FlClash × Shadcn 视觉基因（超椭圆、极简克制），禁止引入花哨渐变或违和 Material 默认水波纹。
2. **静检与单测**：运行 `flutter analyze`（必须 0 error）与 `flutter test`（全绿）。
3. **保留数据覆盖安装**：在模拟器用 `adb install -r` 覆盖安装，保留用户真实 SQLite 数据。
4. **同条件重抓 + 拼图验收**：在完全一致的分辨率（`1080×2400`）、同明暗模式、同滚动位置重新抓取 AFTER 截图，生成左右并排 BEFORE vs AFTER 对比图，逐条勾选 P0/P1/P2 准出项；任何红线未过立即打回返工。

### 3.5 Assetly 核心页面专项走查清单（Per-Screen Quick Checklist）

| 页面 / 路由 | 核心走查焦点（每次改版必核） | 典型缺陷预警 |
|---|---|---|
| **首页 (`home_screen.dart`)** | Hero 视觉层次是否非单调；`AnimatedMoney` 是否启用 `tabularFigures()`；资产占比分布是否替代静态废话文案；趋势图是否无点裁切（`FlClipData.none()`）；中文紧凑数（`¥5.24万`）；底部毛玻璃 Dock 滚动遮挡余量；切 Tab 后 Shader 是否 0 FPS | 静态白卡堆叠、数字跳动抖动、`FlClipData.all()` 切半圆点、英式 `K` 单位、后台 GPU 空转 |
| **物品库 (`items_screen.dart`)** | 搜索框与分类胶囊是否带 `Edge Fade`；筛选/排序弹窗所有开关与列表项是否真实生效；`active`/`idle`/`disposed` 三态是否准确区分；无条码项是否隐藏「无条码」噪音；所有物品图标是否统一向量且底托对齐 | 死开关/无响应排序、`disposed` 误标闲置、每行重复「无条码」、缺失现代数码/家电图标 |
| **物品详情 (`item_detail_screen.dart`)** | 是否统一使用 `subPageAppBar`（圆形胶囊返回 + 正确 `systemOverlayStyle`）；元数据是否采用 `Key-Value Alignment` 两列对齐；删除按钮是否通过留白/红字与其他操作隔离；无未翻译英文全大写标题 | 白底白字状态栏、裸 Material 返回箭头、硬编码英文标题、36 个月折旧一刀切 |
| **家庭药箱 (`pharmacy_screen.dart`)** | 过期药品（`days < 0`）是否强制 `scheme.error` 红色，临期（`≤30d`）用琥珀黄；「打卡」按钮热区是否 `≥44dp`；药箱图标是否与全站向量图标体系统一并按剂型区分 | 过期与临期同色混淆、打卡热区 `35dp` 过小、硬编码 `'💊'` 与 Lucide 割裂 |
| **空间收纳 (`spaces_screen.dart`)** | 根空间与子空间图标是否全部走统一向量（零系统 Emoji 混排）；无无效静态聚焦横幅；空间归属统计使用精准路径/ID 匹配而非脆弱 `startsWith` 前缀 | 裸 Emoji（`🗄️`）混排 3D 图标、静态占高横幅、同名空间前缀误统计 |
| **设置与主题 (`settings_screen.dart` / `theme_screen.dart`)** | 无重复「设置」标题；副标题承诺功能与实际一致；主题色块是否对称网格（如 `4×2`）无孤儿 `+` 钮；「授权」按钮热区 `≥44dp`；API Key / WebDAV 密码是否 `Secret Field` 脱敏；关于页日志为真实日志 | `7+1` 孤儿色块、白底白字状态栏、假静态运行日志、明文密钥 |
| **AI 识别 (`smart_entry_screen.dart`)** | 空白态提供 `Suggested Prompts` 示例芯片；识别过程用 `Tool Call Steps` 或 `ai-lights` 光环替代干转圈；结果用 `Structured Output` 卡片 + `Approval Gate` 确认填入并自动建议 `icon_slug` | 长时间干转圈、识别后图标仍回退默认包裹、无确认直接覆盖字段 |

### 3.6 标准验收准出门槛（Acceptance Gate）

交付任何 UI 优化或重构前，必须全部满足以下 6 条硬性门槛：
1. **静态与测试**：`flutter analyze` 0 error，`flutter test` 全部通过。
2. **红线零违例**：第 2.2 节 10 条 Android/Flutter 实机红线 100% 清零（重点复核状态栏、暗黑 `primary` 对比度、`tabularFigures()`、热区 `≥44dp`）。
3. **真实数据完整性**：模拟器 `adb install -r` 升级后，原有 SQLite 物品/药品/空间数据 100% 保留，历史 `fluent:<slug>` 与旧 Emoji 无白块、无报错。
4. **多模式覆盖**：Light + Dark 双模式 + 至少 2 个高/低饱和主题色（如 Blue `#2E7CF6` 与 Zinc `#52525B`）均通过可读性核验。
5. **视觉回归实证**：提供同分辨率（如 `1080×2400`）的 BEFORE vs AFTER 左右对比拼图，逐项勾销报告中的 P0/P1/P2 清单。
6. **性能与省电实证**：切离首页 Tab 或退后台后，无后台 Shader/动画空转；快速滑动列表无明显掉帧或 `RenderFlex overflowed`。

---

## 4. 动效与 Shader 选型准则（Impeller vs Three.js）

### 4.1 视觉动效技术决策树（严禁盲目塞 WebView！）

```text
需要在 Flutter 页面增加“高级 3D / 流光 / 类似 Three.js 的动效”？
 ├─ 放在主滚动流内（如 HomeScreen Hero、仪表盘卡片、列表）？
 │   ├─ 需要流体极光 / 琉璃折射 / 倾斜反光 / AI 扫描光环？
 │   │   └─ ✅ 首选：Flutter 原生 GLSL Fragment Shader (`shaders/*.frag` + `FragmentProgram`)
 │   │        • 与 Three.js ShaderMaterial 同源 GLSL 数学，0 新增依赖，Impeller AOT Vulkan SPIR-V，120fps，单帧 <1ms
 │   ├─ 需要数据驱动的 3D 交互旋转节点（如资产分类星环）？
 │   │   └─ ✅ 首选：原生 `Matrix4` 3D 透视投影 `CustomPainter` + GLSL 核心 + `SpringSimulation`
 │   ├─ 需要精致 2.5D 状态机微动效（AI 徽章、空状态插画、打卡礼花）？
 │   │   └─ ✅ 可选：Rive (`.riv`)，离屏必须释放纹理
 │   └─ ❌ 严禁在滚动页内嵌入 `webview_flutter` + `three.min.js`、`model_viewer_plus` 或 `three_js` Dart 移植版
 │        • 原因：WebView 额外吃 60–120 MB 内存、冷启动白/黑屏 300–800ms、HybridComposition 滑动掉帧与手势冲突
 └─ 独立全屏二级沉浸页（如单独点开的“3D 资产展厅”，退出即销毁）？
     └─ ⚠️ 仅此边界场景允许使用离线打包的 `webview_flutter` + 本地 `three.min.js`，退出页面立即 dispose 释放进程
```

### 4.2 动效参数与 Android 省电/性能护栏

| 维度 | 强制规范 | Flutter 落地写法 |
|---|---|---|
| **曲线与时长** | 严禁 `Curves.linear`；进场 `200–280ms` 快启慢收，退场 `150–200ms`；弹簧阻尼自然可打断 | `const Cubic(0.32, 0.72, 0, 1)` / `Curves.easeOutCubic` / `SpringSimulation(mass: 1, stiffness: 400, damping: 30)` |
| **切 Tab 零耗电** | 非活跃 Tab **必须 0 FPS** | 在 `AppShell` `IndexedStack` 中为动态页包裹 `TickerMode(enabled: index == 0, child: ...)` |
| **退后台/滚出视口** | 退后台或 Hero 滑出屏幕即暂停 `Ticker` | `AppLifecycleListener(onHide/onPause/onResume)` + `ScrollNotification` 判断 `offset > heroHeight` |
| **零 Widget 重建** | 60/120fps 渲染循环严禁调用 `setState` | `RepaintBoundary` 包裹 `CustomPaint`，传入 `CustomPainter(repaint: _controller)` 纯 GPU 刷新 |
| **Shader 复杂度** | 顶部声明 `precision mediump float;`；FBM 循环 ≤ 3 层；不采样外部大图 | `shaders/asset_hero_silk.frag` 单帧 GPU 预算 `< 1.5ms` |
| **无障碍与省电开关** | 尊重系统减弱动画并提供应用内降级开关 | `MediaQuery.disableAnimationsOf(context)` 为 `true` 时冻结静态首帧（`uTime = 0`） |

---

## 5. 统一物品图标一致性规范（IconPark `.svg.vec` + 自绘 SVG）

### 5.1 双层图标架构与技术管线

- **UI Chrome 层**（Dock、AppBar、按钮、设置项、表单图标）：固定使用 `lucide_icons`，保持极简线条。
- **Asset Object 层**（物品、空间、分类、药箱剂型）：
  - **主推库**：**ByteDance IconPark**（`two-tone` / `multi-color` 精选 160–180 枚，Apache 2.0），天然覆盖中国家庭高频实物（冰箱、洗衣机、空调、电饭煲、扫地机、吹风机、路由器、平板、无线耳机、护肤品、眼药水等），且与 FlClash 超椭圆卡片风格一致、彻底去除 Emoji 塑料玩具感。
  - **备选库**：若偏好全彩具象插画，用 **Microsoft Fluent Emoji Flat**（MIT，扁平 SVG）+ 18 枚家电补缺 SVG。
  - **编译与渲染管线**：使用 `vector_graphics` + `vector_graphics_compiler` 的 Flutter Asset Transformer 在构建期将 `.svg` 预编译为二进制 `.svg.vec`（比 206 张 1.3 MB WebP 暴瘦 ~80% 至 `~180–240 KB`，零运行时 XML 解析卡顿，Impeller 任意倍率锐利）。

### 5.2 三层零破坏数据兼容规范（SQLite & WebDAV）

严禁修改 `items.icon` / `categories.icon` / `locations.icon` 的 `TEXT` 字段结构或破坏历史备份：
1. **新值命名空间**：统一存 `asset:<slug>`（如 `asset:air_conditioner`、`asset:earbuds`、`asset:eye_drops`）。
2. **三层无损解析器**（`item_icons.dart`）：
   - `asset:<slug>` → 直接加载 `assets/icons_vec/<slug>.svg.vec`
   - `fluent:<slug>`（v1.3.9 旧值）→ 全量 206 项别名表映射至对应 `<slug>`
   - 原始 Unicode Emoji（如 `💻`/`💊`/`🗄️`）→ `_legacyEmoji` 映射至对应 `<slug>`；未知生僻字符安全回退原字符；空串按分类默认图标回退至 `package`
3. **全链路统一**：`medicine_form.dart` 按 6 种药品剂型自动联动图标；`categories` 默认 5 分类补齐图标；`ai_service.dart` 视觉识别 Prompt 返回建议 `icon_slug`；`itemIconGlyph()` 保留供 QR 贴纸纯文本兜底。

### 5.3 自绘补缺 SVG 规范（32×32 网格标准）

补绘缺失实物图标（单个 SVG 体积 `< 1 KB`）须严格遵守：
- **画布与安全区**：`viewBox="0 0 32 32"`，四周 `2px` 安全边距，有效绘制区 `28×28`（对接 IconPark 源文件则用 `48×48` 留 `4px` 边距）。
- **光学关键线（Keylines）**：圆形直径 `24px`；正方形 `22×22`（`rx="4"`）；竖向 `18×25`；横向 `26×18`；细长物统一 `45°` 右上-左下倾斜。
- **线条与色彩 3 层 Token**：
  1. **主轮廓**：均匀 `stroke-width="1.75"`（48px 网格为 `2px`），`stroke-linecap="round"`、`stroke-linejoin="round"`；明暗自适应中性墨色（浅色 `#27272A` / 深色 `#E4E4E7`）。
  2. **辅面填充**：分类语义色或 `accent` 柔和浅填充（浅色 `18–28%` / 深色 `26–38%`）。
  3. **高光点缀**：仅允许 1 处 `≥1.5px` 极简几何点缀；**严禁复杂渐变、高斯模糊和 SVG `<filter>`**。
- **深色底托保护**：`ItemIconArt` 所在 `RoundedSuperellipseBorder` 底托在深色模式下加 `0.5–1dp` `Colors.white.withValues(alpha: 0.06)` 内描边，防止深色图标边缘融进 `#151518` 背景。

---

## 6. 高频 Flutter 落地速写片段（Quick Snippets）

### 6.1 修复二级页状态栏白底白字（`assetly_theme.dart`）
```dart
appBarTheme: AppBarTheme(
  backgroundColor: Colors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  systemOverlayStyle: isDark
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark,
),
```

### 6.2 等宽数字 + 中文化紧凑金额（`common.dart` / `home_screen.dart`）
```dart
Text(
  formattedMoney,
  style: theme.textTheme.displaySmall?.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
);
// 中文紧凑金额（输出 ¥5.24万 而非 ¥52.4K）
final compact = NumberFormat.compact(locale: 'zh_CN').format(totalValue);
```

### 6.3 `IndexedStack` 首页 Shader 切页零耗电护栏（`app_shell.dart`）
```dart
IndexedStack(
  index: index,
  children: [
    TickerMode(enabled: index == 0, child: const HomeScreen()),
    const ItemsScreen(),
    const PharmacyScreen(),
    const SpacesScreen(),
    const SettingsScreen(),
  ],
)
```

### 6.4 预编译 `.svg.vec` 资产管线（`pubspec.yaml`）
```yaml
flutter:
  assets:
    - path: assets/icons_vec/
      transformers:
        - package: vector_graphics_compiler
  shaders:
    - shaders/asset_hero_silk.frag
```

---

## 7. 参考资料索引（按需读取）

- [`references/design-vocabulary.md`](references/design-vocabulary.md)：Topinspo **完整 105 项设计词汇手册**（8 大分类 + 6 大体感诊断矩阵 + 中英双语释义 + 正反对比参数 + Flutter 走查检查点 + "Say to AI" 话术 + CSS → Flutter API 速查表）。
- [`references/flutter-design-skills.md`](references/flutter-design-skills.md)：Topinspo **完整 88 项社区设计技能 Flutter 评估矩阵**（Tier S/A/B/C 分级 + GitHub 链接 + Star 数 + 6 大维度核心推荐栈 + 18 项明确排除的 Web-Only 反模式说明）。
