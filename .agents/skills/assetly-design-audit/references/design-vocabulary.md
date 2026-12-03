# Assetly Flutter 设计词汇走查手册（Topinspo 完整 105 词）

> **来源**：`https://www.topinspo.design/vocabulary`（100% 完整提取，8 大分类 × 105 项中英双语词汇 × 6 大体感症状透镜）  
> **用途**：配合 `SKILL.md` 执行 Flutter 实机 UI 走查（Audit）。从截图「体感症状」定位到精确设计词汇、对照正反参数与 Flutter 检查点，直接生成精确到像素/曲线/Widget 的修改指令。

---

## 目录

1. [6 大“体感症状”诊断矩阵（Symptom-to-Term）](#21-symptom-to-term-diagnostic-matrix-the-6-feel-lenses)
2. [完整 105 项设计词汇百科（按 8 大分类）](#22-complete-systematic-reference-of-all-105-terms-grouped-by-8-categories)
   - Spacing 间距 (10) · Typography 排版 (12) · Color 颜色 (8) · Shape 形状 (12)
   - Depth 层次 (9) · Motion 动效 (13) · Layout & UI 布局与组件 (25) · AI Patterns AI 界面 (16)
3. [Web/CSS 词汇 → Flutter 原生 API 速查对照表](#webcss-词汇--flutter-原生-api-速查对照表)

---

## 2.1 Symptom-to-Term Diagnostic Matrix (The 6 "Feel" Lenses)

Topinspo Vocabulary's biggest superpower for **UI Walkthrough (走查)** is that it indexes all **105 terms** by **6 human gut-feel symptoms**. When inspecting an Assetly emulator screenshot, start from the symptom you feel and jump straight to the matching checklist terms:

| Symptom Lens (EN / ZH) | Diagnostic Hint | Term Count | Exact Terms to Audit |
|---|---|---:|---|
| **Cramped** (`看着挤`) | Tight, crowded, or touching the edges | 40 | `Padding` (内边距), `Gap` (条目间距), `Line Height` (行高), `Proximity` (亲密性), `Whitespace` (留白), `Key-Value Alignment` (键值对齐), `Bottom-Aligned CTA` (卡片底对齐), `Hanging Indent` (列表悬挂对齐), `Proportional Inputs` (按内容配框宽), `Font Weight` (字重), `Line Clamp` (多行截断), `Middle Truncation` (中间截断), `Relative Time` (相对时间), `Digit Grouping` (长数字分段), `Nested Cards` (卡片套娃), `Avatar Stack` (叠加头像组), `Badge Counter` (数字角标), `Aspect Ratio` (画幅比例), `Segmented Bar` (分段占比条), `Sparkline` (迷你趋势线), `Tag Overflow` (标签折叠 +N), `Edge Fade` (边缘渐隐), `Floating Bar` (悬浮操作栏), `Card Stack` (层叠堆叠), `Viewport Flip` (浮层贴边翻转), `Hover Reveal` (悬停显现), `Loading Button` (加载态按钮), `Touch Target` (点击热区), `Progressive Disclosure` (渐进式披露), `Combobox` (可搜下拉框), `Input Affix` (输入框前后缀), `Split Button` (组合按钮), `OTP Input` (分格验证码), `Inline Edit` (就地编辑), `Dropzone` (文件投放区), `Thinking Disclosure` (折叠思考过程), `Context Chips` (上下文标签), `Ghost Text` (幽灵补全), `Response Versions` (生成版本切换), `Selection Toolbar` (划词操作条) |
| **No focus** (`没重点`) | Everything has the same weight | 40 | `Proximity` (亲密性), `Whitespace` (留白), `Divider vs. Space` (分割线与留白), `Key-Value Alignment` (键值对齐), `Bottom-Aligned CTA` (卡片底对齐), `Hanging Indent` (列表悬挂对齐), `Proportional Inputs` (按内容配框宽), `Hierarchy` (视觉层级), `Font Weight` (字重), `Baseline Alignment` (基线对齐), `Shortcut Hint` (快捷键徽标), `Middle Truncation` (中间截断), `Inline Code` (行内代码), `Relative Time` (相对时间), `Accent` (强调色), `Muted Text` (弱化文字), `Semantic Color` (语义色), `Tint & Shade` (同色明暗阶), `Disabled State` (禁用态), `Destructive Action` (危险操作), `Status Dot` (状态指示点), `Icon Container` (图标容器), `Segmented Bar` (分段占比条), `Sparkline` (迷你趋势线), `Tag Overflow` (标签折叠 +N), `Scrim` (遮罩层), `Sticky Column` (冻结首列), `Button Hierarchy` (按钮主次), `Tabs vs. Segmented` (标签页与分段器), `Bento Grid` (便当盒布局), `Progressive Disclosure` (渐进式披露), `Split Button` (组合按钮), `Breadcrumb` (面包屑导航), `Step Indicator` (步骤条), `Selection Card` (选项卡片), `Range Slider` (区间滑块), `Character Counter` (字数限制提示), `Diff View` (行内对比), `Approval Gate` (人工确认节点), `Structured Output` (结构化输出) |
| **Muddy** (`发飘发脏`) | Dirty edges, floaty cards, or effects stacked up | 33 | `Divider vs. Space` (分割线与留白), `Tracking` (字距), `Tabular Numbers` (等宽数字), `Text Balance` (标题平衡断行), `Line Clamp` (多行截断), `Baseline Alignment` (基线对齐), `Shortcut Hint` (快捷键徽标), `Digit Grouping` (长数字分段), `Accent` (强调色), `Contrast` (对比度), `Muted Text` (弱化文字), `Tint & Shade` (同色明暗阶), `Disabled State` (禁用态), `Status Dot` (状态指示点), `Border Radius` (圆角), `Concentric Radius` (同心圆角), `Nested Cards` (卡片套娃), `Hairline Border` (极细描边), `Optical Alignment` (视觉对齐), `Icon Container` (图标容器), `Badge Counter` (数字角标), `Aspect Ratio` (画幅比例), `Layered Shadow` (多层阴影), `Scrim` (遮罩层), `Edge Fade` (边缘渐隐), `Sticky Header` (吸顶层级), `Card Stack` (层叠堆叠), `Drag Lift` (拖拽浮起), `Scroll Snap` (滚动吸附), `Inline Edit` (就地编辑), `Secret Field` (密钥脱敏框), `Split Pane` (分栏拖拽条), `Citation Pill` (引用标注) |
| **Stiff** (`动效生硬`) | Robotic, abrupt, or sluggish motion | 17 | `Drag Lift` (拖拽浮起), `Easing` (缓动曲线), `Directional Motion` (方向过渡), `Spring` (弹簧动效), `Stagger` (错峰出场), `Press State` (按压反馈), `Shared Element` (共享元素过渡), `Origin-Aware Motion` (原点缩放), `Hover Reveal` (悬停显现), `Loading Button` (加载态按钮), `Exit Motion` (退场动效), `Scroll Snap` (滚动吸附), `Number Ticker` (数字滚动), `Hold to Confirm` (长按确认), `Streaming Text` (流式输出), `Undo Toast` (可撤销提示), `Voice Input` (语音输入波形) |
| **UI patterns** (`常见组件`) | Common UI patterns like skeletons, drawers, and command palettes | 33 | `Inline Code` (行内代码), `Avatar Stack` (叠加头像组), `Sticky Header` (吸顶层级), `Floating Bar` (悬浮操作栏), `Sticky Column` (冻结首列), `Viewport Flip` (浮层贴边翻转), `Hold to Confirm` (长按确认), `Touch Target` (点击热区), `Empty State` (空状态), `Inline Validation` (即时校验), `Skeleton` (骨架屏), `Popover vs. Tooltip` (浮层与提示), `Modal vs. Drawer` (弹窗与抽屉), `Tabs vs. Segmented` (标签页与分段器), `Switch vs. Checkbox` (开关与复选框), `Command Palette` (命令面板), `Bento Grid` (便当盒布局), `Combobox` (可搜下拉框), `Input Affix` (输入框前后缀), `Split Button` (组合按钮), `Breadcrumb` (面包屑导航), `Selection Card` (选项卡片), `OTP Input` (分格验证码), `Inline Edit` (就地编辑), `Secret Field` (密钥脱敏框), `Range Slider` (区间滑块), `Dropzone` (文件投放区), `Split Pane` (分栏拖拽条), `Character Counter` (字数限制提示), `Prompt Composer` (AI 输入框), `Slash Command` (斜杠指令), `Suggested Prompts` (推荐提问), `Tool Call Steps` (工具调用步骤) |
| **AI UI** (`AI 界面`) | Patterns for prompts, streaming, and agents | 23 | `Key-Value Alignment` (键值对齐), `Destructive Action` (危险操作), `Exit Motion` (退场动效), `Scroll Snap` (滚动吸附), `Step Indicator` (步骤条), `Selection Card` (选项卡片), `OTP Input` (分格验证码), `Prompt Composer` (AI 输入框), `Streaming Text` (流式输出), `Thinking Disclosure` (折叠思考过程), `Citation Pill` (引用标注), `Slash Command` (斜杠指令), `Diff View` (行内对比), `Undo Toast` (可撤销提示), `Suggested Prompts` (推荐提问), `Tool Call Steps` (工具调用步骤), `Context Chips` (上下文标签), `Approval Gate` (人工确认节点), `Structured Output` (结构化输出), `Ghost Text` (幽灵补全), `Response Versions` (生成版本切换), `Voice Input` (语音输入波形), `Selection Toolbar` (划词操作条) |

## 2.2 Complete Systematic Reference of All 105 Terms (Grouped by 8 Categories)

Every entry below contains: **English & Chinese Term**, **Symptom Tags**, **Meaning (EN + ZH)**, **Bad vs. Good Contrast Spec**, **Concrete Flutter UI Audit Checkpoint**, **"Say to AI" Action Prompt**, and **Distinction (`Confused With`)**.

### 2.2.1 Spacing — 间距 (10 terms)

#### 1.1 Padding（内边距） `#padding`
- **Symptom Tags**: 看着挤/Cramped
- **Meaning**: The space between a container's edge and the content inside it. — *内容到容器边缘的距离，太小文字就会贴着边*
- **Contrast Spec**: ❌ *Tight* (`padding: 6px`) → ✅ *Balanced* (`padding: 20px`)
- **Flutter UI Audit Checkpoint**: Audit `EdgeInsets` inside every Card/Container (target 16–20dp on cards, ≥16dp screen horizontal margin). Flag text/icons sitting ≤8dp from a card edge.
- **Say to AI (ZH / EN)**:
  - ZH: 「把卡片四边内边距加大到 20px，让标题、说明和按钮都离开边缘，卡片里面各元素之间的间距保持不变」
  - EN: "Increase the card inner padding to 20px on all sides so text and button breathe, keeping inner gaps unchanged."
- **Don't Confuse With**: `gap`: Gap sits between sibling items, not between content and the edge. | `line-height`: Line height is the space between lines inside one paragraph.

#### 1.2 Gap（条目间距） `#gap`
- **Symptom Tags**: 看着挤/Cramped
- **Meaning**: The even space between items in a list, row, or grid. — *列表、横排或网格里，相邻两项之间的距离*
- **Contrast Spec**: ❌ *Bunched* (`gap: 0`) → ✅ *Clear* (`gap: 12px`)
- **Flutter UI Audit Checkpoint**: Check `SizedBox` / `Wrap(spacing, runSpacing)` / `ListView.separated` consistency (8dp tight, 12dp standard, 16dp relaxed). Flag inconsistent or 0dp gaps between sibling chips/rows.
- **Say to AI (ZH / EN)**:
  - ZH: 「把标签横向和纵向的间距都设成 12px，让每颗选项清清楚楚分开，卡片四边原本的内边距保持不变」
  - EN: "Set a 12px gap between the chips horizontally and vertically so each option separates cleanly without shifting padding."
- **Don't Confuse With**: `padding`: Padding is the space between content and the container's edge. | `proximity`: Proximity uses different gaps to show which items belong together.

#### 1.3 Line Height（行高） `#line-height`
- **Symptom Tags**: 看着挤/Cramped
- **Meaning**: The vertical distance between lines in the same paragraph. — *同一段文字里，行与行之间的距离，决定读着累不累*
- **Contrast Spec**: ❌ *Dense* (`line-height: 1.15`) → ✅ *Readable* (`line-height: 1.7`)
- **Flutter UI Audit Checkpoint**: Inspect `TextStyle(height: ...)` on CJK + Latin body copy (target `1.45–1.6` for multi-line Chinese descriptions/notes, `1.15–1.25` for display headings/KPIs). Flag cramped wrapped notes.
- **Say to AI (ZH / EN)**:
  - ZH: 「把正文行高调到 1.7，让换行文字之间留出呼吸感、长段读着不串行，标题行高继续保持紧凑的 1.2」
  - EN: "Set body copy line-height to 1.7 so wrapped lines never crowd each other, while keeping headings tight at 1.2."
- **Don't Confuse With**: `gap`: Gap separates whole items, not the lines inside one paragraph. | `padding`: Padding keeps content off the container's edge.

#### 1.4 Proximity（亲密性） `#proximity`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Things placed close together are read as one group. — *离得近的东西会被当成一组，间距要分出主次*
- **Contrast Spec**: ❌ *Equal* (`12px everywhere`) → ✅ *Grouped* (`6px inside · 18px between`)
- **Flutter UI Audit Checkpoint**: Verify intra-group spacing is strictly smaller than inter-group spacing (e.g., 6–8dp between label & value/input; 16–24dp between distinct form groups or dashboard sections).
- **Say to AI (ZH / EN)**:
  - ZH: 「把每个表单标签贴近自己的输入框留 6px，不同字段组之间拉开到 18px，别让标签夹在两个框中间」
  - EN: "Place each label 6px above its input and leave 18px between field groups so labels clearly belong to one field."
- **Don't Confuse With**: `gap`: Gap is one even spacing; proximity varies it to show groups. | `whitespace`: Whitespace is the breathing room around whole sections.

#### 1.5 Whitespace（留白） `#whitespace`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Empty space used on purpose so the important things can stand out. — *有意留出的空白，让重要的东西被看见*
- **Contrast Spec**: ❌ *Packed* (`4px gaps, top-heavy`) → ✅ *Airy* (`24 · 8 · 12 rhythm`)
- **Flutter UI Audit Checkpoint**: Audit Home/Dashboard vertical rhythm (AppBar -> Hero -> KPI -> List). Flag screens packed wall-to-wall with <12dp section breathing room or redundant wrapper boxes.
- **Say to AI (ZH / EN)**:
  - ZH: 「给首屏留出呼吸感：导航到标题留 24px，标题到副标题留 8px，按钮上方留 12px，不增删任何元素」
  - EN: "Give the hero breathing room: 24px below the nav, 8px under the title, and 12px above the CTA—no extra boxes."
- **Don't Confuse With**: `padding`: Padding is space inside one container; whitespace shapes the whole layout. | `proximity`: Proximity uses spacing to group; whitespace uses it to give focus.

#### 1.6 Divider vs. Space（分割线与留白） `#divider-vs-space`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Separate groups with space first; reach for lines only when space isn't enough. — *分组先用留白，留白不够时才用线*
- **Contrast Spec**: ❌ *Lines* (`a line under every row`) → ✅ *Space* (`space in groups · 1 hairline between`)
- **Flutter UI Audit Checkpoint**: Count `Divider` widgets inside lists and cards. Flag screens with a divider under every single row; prefer 8–12dp vertical space inside groups and a single `0.5dp` hairline (`outlineVariant`) between groups.
- **Say to AI (ZH / EN)**:
  - ZH: 「去掉同类行之间多余的分割线，组内靠留白自然分开，只在跨分组的地方留一条 0.5px 极淡细线」
  - EN: "Remove dividers between sibling rows; separate items with space inside a group and keep one faint hairline between."
- **Don't Confuse With**: `hairline-border`: A hairline outlines a container; a divider splits its contents. | `proximity`: Proximity is the principle; space between groups is how you apply it.

#### 1.7 Key-Value Alignment（键值对齐） `#key-value-alignment`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus, AI 界面/AI UI
- **Meaning**: Aligning labels and values into two clean columns instead of gluing them together with inline colons. — *把标签和值分成固定两列对齐，别用冒号紧贴混排*
- **Contrast Spec**: ❌ *Inline colons* (`inline colons · jagged value start`) → ✅ *Aligned columns* (`fixed key column · aligned values`)
- **Flutter UI Audit Checkpoint**: Check Item Detail & Medicine Detail metadata rows (purchase date, warranty, price, location). Flag inline `标签：数值` jagged text; enforce two-column `Row` with fixed-width muted label and flush value (or right-aligned value).
- **Say to AI (ZH / EN)**:
  - ZH: 「详情元数据改成左右两列键值排布，去掉冒号，左侧标签固定宽度用浅灰弱化，右侧值对齐到同一纵轴」
  - EN: "Align metadata into two columns: fixed-width muted labels on the left and flush values on the right, no colons."
- **Don't Confuse With**: `tabular-numbers`: Tabular numbers align digits vertically; key-value alignment separates text labels from values on a shared column axis. | `proximity`: Proximity groups related blocks by vertical space; key-value alignment creates a clean horizontal scan axis across rows.

#### 1.8 Bottom-Aligned CTA（卡片底对齐） `#bottom-aligned-cta`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Pinning action buttons to the same baseline across side-by-side cards of varying text length. — *并排卡片文字长短不一时，把底部按钮锁在同一水平线上*
- **Contrast Spec**: ❌ *Jagged buttons* (`varying copy · uneven buttons`) → ✅ *Bottom aligned* (`margin-top: auto · level baseline`)
- **Flutter UI Audit Checkpoint**: Check 2-column grid cards (e.g., Item cards / Category cards / Summary tiles) with varying title lengths. Use `Column(mainAxisAlignment: MainAxisAlignment.spaceBetween)` or `Spacer()` so footer metadata/actions lock on one horizontal baseline.
- **Say to AI (ZH / EN)**:
  - ZH: 「把并排卡片设为等高纵向 flex，给底部按钮加 margin-top: auto 锁齐同一条底边线」
  - EN: "Make sibling cards equal height with flex-direction: column and margin-top: auto on each CTA to lock one baseline."
- **Don't Confuse With**: `gap`: Gap sets uniform space between items; bottom-aligned CTA absorbs extra vertical slack so card footers lock level. | `baseline-alignment`: Baseline alignment lines up inline text of different sizes on one row; bottom-aligned CTA aligns footers across sibling cards.

#### 1.9 Hanging Indent（列表悬挂对齐） `#hanging-indent`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Keeping bullets or icons in a fixed left gutter so wrapped lines align along one clean vertical edge. — *把项目符号挂进固定左侧槽位，折行文字齐平对齐到同一纵轴*
- **Contrast Spec**: ❌ *Wraps under marker* (`wrapped lines fall under markers`) → ✅ *Hanging indent* (`20px gutter · clean left rail`)
- **Flutter UI Audit Checkpoint**: Check multi-line bulleted notes, instructions, or icon+text rows. Use `Row(crossAxisAlignment: CrossAxisAlignment.start)` with a fixed-width leading slot (20–24dp) so wrapped lines never flow underneath the icon.
- **Say to AI (ZH / EN)**:
  - ZH: 「把多行列表改为左右两列弹性布局，序号或图标固定占 20px 左侧槽位，让第二行折行文字与首行左边缘对齐」
  - EN: "Give list items a fixed 20px left gutter for icons or bullets so wrapped lines align flush with the first line."
- **Don't Confuse With**: `key-value-alignment`: Key-value alignment lines up two separate metadata columns; hanging indent aligns wrapped lines of one list item past its leading marker. | `line-height`: Line height controls vertical breathing room between lines; hanging indent fixes the horizontal left edge of wrapped bullet items.

#### 1.10 Proportional Inputs（按内容配框宽） `#proportional-inputs`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Sizing form fields to match expected input length so short values pair cleanly instead of stretching full width. — *按预期输入长度分配输入框宽度，短字段同行并排不拉满整行*
- **Contrast Spec**: ❌ *All full width* (`full-width boxes · bloated height`) → ✅ *Proportional* (`sized to content · 1 compact row`)
- **Flutter UI Audit Checkpoint**: Audit Add Item & Add Medicine forms: short paired fields (e.g., Quantity + Unit, Price + Currency, Dosage + Frequency) should share a `Row` proportionally instead of stretching full-width one per line.
- **Say to AI (ZH / EN)**:
  - ZH: 「别把所有表单项一律拉满整行，像州代码和邮编这类短字段按预期位数配宽并横向拼成一行，表单更利落」
  - EN: "Size short inputs like State and ZIP to match expected length and pair them on one row instead of full width."
- **Don't Confuse With**: `proximity`: Proximity pairs each label tightly with its own field; proportional inputs size each field width to match its expected characters. | `key-value-alignment`: Key-value alignment organizes read-only metadata pairs; proportional inputs prevent short editable fields from stretching across the form.

### 2.2.2 Typography — 排版 (12 terms)

#### 2.1 Hierarchy（视觉层级） `#hierarchy`
- **Symptom Tags**: 没重点/No focus
- **Meaning**: Size, weight, and color tell the eye what to read first, second, and third. — *用字号、字重、颜色排出先看什么、后看什么*
- **Contrast Spec**: ❌ *Flat* (`all 13px, all black`) → ✅ *Clear order* (`28 · 12 · 11, three tones`)
- **Flutter UI Audit Checkpoint**: Verify every card & screen has 3 clear visual tiers (Hero/Title -> Primary Meta -> Secondary/Timestamp) differentiated by size, weight, and opacity/color. Flag flat cards where all text is 14sp regular.
- **Say to AI (ZH / EN)**:
  - ZH: 「让核心数字用 28px 半粗当主角，标签降到 12px 中灰，更新时间降到 11px 浅灰，立刻排出阅读顺序」
  - EN: "Make the figure 28px semibold as the hero, drop the label to 12px gray, and set the timestamp to 11px light gray."
- **Don't Confuse With**: `font-weight`: Weight is one of the levers hierarchy uses, alongside size and color. | `muted-text`: Muted text is how the lowest level steps back.

#### 2.2 Font Weight（字重） `#font-weight`
- **Symptom Tags**: 没重点/No focus, 看着挤/Cramped
- **Meaning**: How thick the letters are. In tight spaces, add weight instead of size. — *字的粗细，空间紧的时候，加粗比放大更合适*
- **Contrast Spec**: ❌ *Bigger* (`17px · 400`) → ✅ *Bolder* (`13px · 600`)
- **Flutter UI Audit Checkpoint**: In dense item rows and compact tiles, differentiate titles via `FontWeight.w600` (SemiBold) at 14–15sp rather than inflating font size to 18sp+ and causing wrap overflow.
- **Say to AI (ZH / EN)**:
  - ZH: 「列表空间比较紧，文件名不要放大到 17px，保持 13px 把字重加到半粗（600），层次更稳还不占地方」
  - EN: "The list is tight, so keep the file names at 13px and make them semibold (600) instead of enlarging them to 17px."
- **Don't Confuse With**: `hierarchy`: Hierarchy is the overall reading order; weight is one way to set it. | `tracking`: Tracking changes letter spacing, not stroke thickness.

#### 2.3 Tracking（字距） `#tracking`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: The overall spacing between letters. Big type wants less, tiny caps want more. — *字母之间的整体间距，大字要收，小号大写要放*
- **Contrast Spec**: ❌ *Default* (`letter-spacing: 0`) → ✅ *Tuned* (`-0.045em · +0.12em`)
- **Flutter UI Audit Checkpoint**: Check `letterSpacing`: tighten large display KPI numbers (`-0.5` to `-1.0` on 28–36sp Latin digits) and slightly open small uppercase micro-labels (`+0.8` to `+1.2` on 10–11sp); keep CJK body at `0`.
- **Say to AI (ZH / EN)**:
  - ZH: 「把大标题字距微收到 -0.045em 让字形更紧致，小号大写标签放宽到 +0.12em，正文保持默认字距」
  - EN: "Tighten the display headline to -0.045em and open the small uppercase label to +0.12em, leaving body copy at default."
- **Don't Confuse With**: `font-weight`: Weight changes stroke thickness; tracking changes the space between letters. | `line-height`: Line height is vertical space between lines; tracking is horizontal.

#### 2.4 Tabular Numbers（等宽数字） `#tabular-numbers`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: Digits that all share one width, so columns line up and live numbers don't jitter. — *每个数字一样宽，列能对齐，跳动的数字不抖*
- **Contrast Spec**: ❌ *Proportional* (`proportional digits`) → ✅ *Tabular* (`font-variant-numeric: tabular-nums`)
- **Flutter UI Audit Checkpoint**: MANDATORY for Assetly! Every currency figure (¥52,387.11), daily cost (¥12.40/天), quantity, expiry countdown, and chart axis MUST set `fontFeatures: [FontFeature.tabularFigures()]` so columns align and animated numbers don't jitter.
- **Say to AI (ZH / EN)**:
  - ZH: 「给金额列和实时合计开启 tabular-nums 等宽数字，让小数点上下严丝对齐、数字跳动时不左右晃」
  - EN: "Enable font-variant-numeric: tabular-nums on price columns and live totals so decimals align without jitter."
- **Don't Confuse With**: `tracking`: Tracking adds space between all letters; tabular figures fix digit widths. | `line-clamp`: Line clamp limits lines of text; it doesn't touch digit widths.

#### 2.5 Text Balance（标题平衡断行） `#text-balance`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: Breaking a short title into lines of similar length, so no single word is left alone. — *让短标题每行差不多长，最后一行不剩一个孤字*
- **Contrast Spec**: ❌ *Orphan* (`default wrap · 1 word alone`) → ✅ *Balanced* (`text-wrap: balance`)
- **Flutter UI Audit Checkpoint**: Audit 2-line headlines, dialog titles, and empty-state copy on 360dp–412dp widths so no awkward single-character CJK orphan sits alone on line 2 (`textAlign`, concise copy, or `ConstrainedBox` maxWidth).
- **Say to AI (ZH / EN)**:
  - ZH: 「给短标题加上 text-wrap: balance，让多行文字自动断成长度相近的两行，最后一行不落单」
  - EN: "Add text-wrap: balance to the headline so it wraps into two even lines instead of leaving one orphan word."
- **Don't Confuse With**: `line-clamp`: Line clamp cuts text after N lines; balance only changes where lines break. | `tracking`: Tracking changes letter spacing; balance changes line breaks.

#### 2.6 Line Clamp（多行截断） `#line-clamp`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: Cutting text after a set number of lines and ending it with an ellipsis. — *文字超过几行就截断，结尾显示省略号*
- **Contrast Spec**: ❌ *Uneven* (`full text, ragged bottoms`) → ✅ *Clamped* (`line-clamp: 2`)
- **Flutter UI Audit Checkpoint**: Every list/grid item title & note preview MUST declare `maxLines` (1 or 2) + `overflow: TextOverflow.ellipsis` so long user-entered names never blow up card heights.
- **Say to AI (ZH / EN)**:
  - ZH: 「给卡片简介加上 2 行截断与省略号（line-clamp: 2），超出部分收起，保证同一排卡片底边齐平」
  - EN: "Clamp card copy to 2 lines with an ellipsis (line-clamp: 2) so every card in the row ends at the same height."
- **Don't Confuse With**: `text-balance`: Balance changes where a title breaks; clamp hides lines past a limit. | `line-height`: Line height spaces the lines; clamp decides how many are shown.

#### 2.7 Baseline Alignment（基线对齐） `#baseline-alignment`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Lining up mixed-size numbers and units along one shared text baseline so small labels never float. — *大数字和小单位对齐到同一文字基线，别做垂直居中*
- **Contrast Spec**: ❌ *Centered* (`vertical center · units float`) → ✅ *Baseline* (`shared baseline · grounded`)
- **Flutter UI Audit Checkpoint**: On Hero KPI displays (`¥` + `52,387.11` + `/年`, or `17` + `件物品`), use `Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic)` instead of `CrossAxisAlignment.center` so units don't float.
- **Say to AI (ZH / EN)**:
  - ZH: 「把 $29 / month、128 ms 这类大数字配小单位的行改成 align-items: baseline，不要垂直居中，让单位稳稳落在同一条文字基线上」
  - EN: "Use align-items: baseline instead of align-items: center on big numbers paired with smaller units like $29 / month or 128 ms so every word rests on one reading line."
- **Don't Confuse With**: `optical-alignment`: Optical alignment nudges icons to look centered; baseline alignment grounds mixed text sizes on one reading line. | `tabular-numbers`: Tabular numbers lock horizontal digit widths; baseline alignment locks vertical text resting lines.

#### 2.8 Shortcut Hint（快捷键徽标） `#shortcut-hint`
- **Symptom Tags**: 没重点/No focus, 发飘发脏/Muddy
- **Meaning**: Aligning keyboard shortcuts as quiet monospace keycaps on the right instead of mixing them into labels. — *菜单右侧用等宽键帽标出快捷键，比行内括号更易扫读*
- **Contrast Spec**: ❌ *Inline text* (`inline parentheses · uneven`) → ✅ *Keycaps* (`right-aligned keycaps · scannable`)
- **Flutter UI Audit Checkpoint**: Mainly relevant for desktop builds (Windows/macOS Assetly) or external keyboard menus; keep mobile clean without fake keyboard badges.
- **Say to AI (ZH / EN)**:
  - ZH: 「把菜单文字后面的括号快捷键拆出来，统一右对齐放到每行末尾，做成带极细描边的等宽小键帽（⌘ K、⌘ E），扫读更利落」
  - EN: "Move inline shortcuts like (Cmd+K) out of the menu labels and right-align them as subtle monospace keycaps (⌘ K, ⌘ E, ⌘ S) with a soft hairline border."
- **Don't Confuse With**: `command-palette`: Command palette is the quick-search overlay itself; shortcut hints sit inside menus to teach direct keys. | `muted-text`: Muted text softens secondary copy; shortcut hints add crisp right-aligned keycap structure.

#### 2.9 Middle Truncation（中间截断） `#middle-truncation`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Ellipsizing the middle of long filenames or IDs so both the start and the distinguishing suffix stay readable. — *长文件名从中间省略，保留开头和关键后缀方便分辨*
- **Contrast Spec**: ❌ *End clip* (`end ellipsis · extensions lost`) → ✅ *Middle clip* (`middle clip · suffixes clear`)
- **Flutter UI Audit Checkpoint**: Check long WebDAV URLs, backup filenames (`assetly_backup_2026-12-02.db`), or serial numbers: preserve prefix + meaningful suffix instead of blindly clipping the extension/last 4 digits.
- **Say to AI (ZH / EN)**:
  - ZH: 「把长文件名改成中间省略（如 design-sy…light.css），保留开头和后缀版本号，别把末尾砍光」
  - EN: "Use middle truncation instead of end ellipsis on long filenames and paths (e.g. design-sy…light.css) so users can still read the extension and version."
- **Don't Confuse With**: `line-clamp`: Line clamp trims multi-line paragraphs to equal heights; middle truncation preserves the end of a single-line filename or ID. | `tabular-numbers`: Tabular numbers align digit columns vertically; middle truncation keeps distinguishing file extensions and versions visible.

#### 2.10 Inline Code（行内代码） `#inline-code`
- **Symptom Tags**: 没重点/No focus, 常见组件/UI patterns
- **Meaning**: Styling commands, paths, and identifiers as crisp monospace tinted pills so technical tokens stand out in prose. — *正文里的命令和路径做成浅灰等宽小块，扫读一眼锁定*
- **Contrast Spec**: ❌ *Plain prose* (`plain prose · commands blend in`) → ✅ *Mono pill* (`mono pill · scannable tokens`)
- **Flutter UI Audit Checkpoint**: In Settings (WebDAV path, API endpoint, log entries, version tags), style technical strings in monospace (`fontFamily: 'monospace'`) inside a subtle tinted pill so they separate cleanly from Chinese instructions.
- **Say to AI (ZH / EN)**:
  - ZH: 「把正文里的命令、文件名和路径改成等宽字体并加浅灰底（#f3f4f6）与 0.5px 极细边，别混在普通正文里」
  - EN: "Style inline commands, file paths, and tokens in monospace with a soft gray pill (#f3f4f6) and 0.5px hairline border instead of plain text."
- **Don't Confuse With**: `shortcut-hint`: Shortcut hint displays right-aligned menu keycaps; inline code styles commands and file paths inside running text. | `font-weight`: Font weight adds emphasis within the same typeface; inline code switches to monospace with a subtle surface container.

#### 2.11 Relative Time（相对时间） `#relative-time`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Formatting recent feed timestamps as human-scannable relative labels while keeping the exact time on hover. — *用几分钟前等相对时间替代整串机器时间戳，悬停再看精确时刻*
- **Contrast Spec**: ❌ *Full timestamps* (`full ISO timestamps · noisy right edge`) → ✅ *Relative time* (`relative time · exact on hover`)
- **Flutter UI Audit Checkpoint**: Check item purchase age, last sync time, and medicine log timestamps: show scannable relative labels (`3天前`, `已服役 420 天`, `7天后过期`) with exact date on tap/detail rather than raw `2026-12-02 14:20:05`.
- **Say to AI (ZH / EN)**:
  - ZH: 「动态流右侧用 3m ago、Yesterday 等相对时间替代完整时间戳，悬停时间文字再浮出精确时刻」
  - EN: "Replace full machine timestamps in feeds with scannable relative time labels, revealing the exact timestamp on hover."
- **Don't Confuse With**: `tabular-numbers`: Tabular numbers equalize digit widths so figures align vertically; relative time replaces verbose date strings with scannable intervals. | `muted-text`: Muted text lowers contrast for metadata; relative time shortens the timestamp copy itself so the event title stays dominant.

#### 2.12 Digit Grouping（长数字分段） `#digit-grouping`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: Splitting long account numbers or IDs into rhythmic 4-digit chunks so people can verify them without losing place. — *将长串账号和卡号拆成每 4 位一组，扫读核对不再眼花串行*
- **Contrast Spec**: ❌ *Unbroken string* (`unbroken digits · hard to verify`) → ✅ *Grouped digits* (`4-digit chunks · instant scan`)
- **Flutter UI Audit Checkpoint**: Format long asset serial numbers, warranty IDs, or invoice numbers in 4-char monospace chunks (`SN-8492 1039 4821`) and always apply thousands separators (`52,387.11`) on currency.
- **Say to AI (ZH / EN)**:
  - ZH: 「账号、卡号和流水号这类长数字用等宽字体按每 4 位留空分段展示，别把十几位数字挤成一堵难以核对的墙」
  - EN: "Format long account IDs in tabular monospace split into 4-digit chunks with subtle gaps for fast scanning."
- **Don't Confuse With**: `tabular-numbers`: Tabular numbers align digit columns vertically; digit grouping breaks long horizontal strings into scannable 4-digit chunks. | `otp-input`: OTP input splits a 6-digit verification entry into individual boxes; digit grouping formats long read-only numbers for quick verification.

### 2.2.3 Color — 颜色 (8 terms)

#### 3.1 Accent（强调色） `#accent`
- **Symptom Tags**: 没重点/No focus, 发飘发脏/Muddy
- **Meaning**: One color saved for the single most important action. — *把颜色只留给最重要的那一个操作*
- **Contrast Spec**: ❌ *Scattered* (`4 colors competing`) → ✅ *Focused* (`color only on the main action`)
- **Flutter UI Audit Checkpoint**: Verify each screen reserves the user's chosen theme accent (`colorScheme.primary`) for the single primary CTA/active indicator—flag screens where 3+ badges, headers, and buttons all shout in full saturation.
- **Say to AI (ZH / EN)**:
  - ZH: 「把筛选、排序等次要按钮退成中性白底细描边，强调色只留给唯一的主按钮 Publish，一眼锁定重点」
  - EN: "Turn secondary actions into neutral white controls and save your one accent color solely for the Publish CTA."
- **Don't Confuse With**: `semantic-color`: Semantic color carries status meaning; accent marks the main action. | `contrast`: Contrast is about legibility; accent is about where the eye goes first.

#### 3.2 Contrast（对比度） `#contrast`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: How clearly text stands out from its background, measured as a ratio. — *文字和背景能分得多清楚，用比值来衡量*
- **Contrast Spec**: ❌ *Washed out* (`contrast 1.7:1`) → ✅ *Crisp* (`18:1 title · 4.7:1 meta`)
- **Flutter UI Audit Checkpoint**: Audit ALL 8 Assetly theme presets in BOTH Light and Dark mode against WCAG AA (≥4.5:1 normal text, ≥3:1 large text/icons). Pay special attention to green/amber/cyan accents on white and muted grey on `#121212`/`#1E1E1E`.
- **Say to AI (ZH / EN)**:
  - ZH: 「提高白底对比度：标题用 #171717（18:1），次要文字用 #737373（4.7:1，过 4.5:1 底线）」
  - EN: "Raise text contrast on white: set titles to #171717 (18:1) and secondary meta to #737373 (4.7:1, above 4.5:1)."
- **Don't Confuse With**: `muted-text`: Muted text lowers emphasis on purpose but still passes contrast. | `accent`: Accent decides what stands out; contrast decides what can be read.

#### 3.3 Muted Text（弱化文字） `#muted-text`
- **Symptom Tags**: 没重点/No focus, 发飘发脏/Muddy
- **Meaning**: Secondary text in a softer gray, so the main content leads. — *次要信息用更浅的灰，让主要内容先被读到*
- **Contrast Spec**: ❌ *All black* (`everything #171717`) → ✅ *Stepped* (`#171717 · #737373 · #a3a3a3`)
- **Flutter UI Audit Checkpoint**: Verify a 3-step ink ladder (`onSurface` primary, `onSurfaceVariant` secondary, 50–60% tertiary for timestamps) that still clears contrast—never make metadata pure black/white equal to the title.
- **Say to AI (ZH / EN)**:
  - ZH: 「评论正文保持 #171717，作者与操作降到 #737373，时间和回复数退到 #a3a3a3，让正文先跳出来」
  - EN: "Keep comment body #171717, step names and Reply down to #737373, and mute timestamps and counts to #a3a3a3."
- **Don't Confuse With**: `contrast`: Contrast is a legibility floor; muted text still has to clear it. | `hierarchy`: Hierarchy is the whole reading order; muted text is its quietest level.

#### 3.4 Semantic Color（语义色） `#semantic-color`
- **Symptom Tags**: 没重点/No focus
- **Meaning**: Colors that carry meaning: green for success, amber for warning, red for errors. — *带含义的颜色：绿是成功，黄是警告，红是出错*
- **Contrast Spec**: ❌ *All gray* (`gray status hides risk`) → ✅ *Meaningful* (`green · amber · red for status only`)
- **Flutter UI Audit Checkpoint**: Lock semantic meanings consistently across Assetly: Green = In Service / Normal / Safe, Amber = Expiring Soon / Low Stock / Idle, Red = Expired / Overdue / Destructive. Never use random rainbow colors for status.
- **Say to AI (ZH / EN)**:
  - ZH: 「状态标签按语义上色：通过用绿、90% 额度用琥珀黄、失败用红，卡片其余文字和结构一律保持中性灰」
  - EN: "Color status pills by meaning: green for Passed, amber for 90% used, red for Failed; keep the rest neutral."
- **Don't Confuse With**: `accent`: Accent marks the main action; semantic color reports state. | `contrast`: Status text still needs enough contrast against its tint.

#### 3.5 Tint & Shade（同色明暗阶） `#tint-and-shade`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Pairing a light tinted surface with a deep shade of the same hue instead of shouting with raw solid fills. — *用同一色相的浅底配深字，替代刺眼的纯色块*
- **Contrast Spec**: ❌ *Raw solid* (`raw solid fill · loud`) → ✅ *Tint & shade* (`tint bg · base icon · shade ink`)
- **Flutter UI Audit Checkpoint**: Replace harsh 100% solid saturated badges/pills (expiry tags, category chips, status pills) with a soft 8–12% hue tint background, subtle 15–20% hairline border, and high-contrast deep shade ink (or light tint ink in Dark mode).
- **Say to AI (ZH / EN)**:
  - ZH: 「把状态标签、提示条和选中态的高饱和纯色底换成同色相的浅底、极细同色描边和深色文字，去掉刺眼色块，保证清晰好读」
  - EN: "Replace heavy 100% solid fills on status pills, banners, and active tags with a light tint background (~8% hue), a faint matching hairline border, and deep shade text from the same hue."
- **Don't Confuse With**: `accent`: Accent decides where one color appears; tint and shade calm that hue down into readable surfaces and text. | `semantic-color`: Semantic color maps hue to meaning; tint and shade control how softly each status surface sits.

#### 3.6 Disabled State（禁用态） `#disabled-state`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Flattening inactive controls into matte muted surfaces with zero elevation so they never look clickable. — *禁用按钮退为浅灰平底并去掉投影，不让人误以为能点*
- **Contrast Spec**: ❌ *Faded dark* (`dimmed dark · still looks clickable`) → ✅ *Flat muted* (`flat matte · clearly inactive`)
- **Flutter UI Audit Checkpoint**: Audit disabled buttons and unavailable settings: use flat matte neutral surface with zero elevation and clearly muted label rather than just slapping `Opacity(0.5)` over a dark elevated button.
- **Say to AI (ZH / EN)**:
  - ZH: 「把禁用控件改成哑光浅灰底（#f2f2f2）、弱化文字并去掉投影，不要只把深色按钮降半透明，让不可点状态与旁边可点控件一眼区分」
  - EN: "Style disabled controls as a flat matte light-gray surface (#f2f2f2) with muted text and zero shadow instead of dimming dark buttons with opacity."
- **Don't Confuse With**: `muted-text`: Muted text softens readable secondary copy; disabled state flattens an entire control to signal it cannot be activated. | `button-hierarchy`: Button hierarchy ranks active choices; disabled state removes elevation and contrast to mark an unavailable action.

#### 3.7 Destructive Action（危险操作） `#destructive-action`
- **Symptom Tags**: 没重点/No focus, AI 界面/AI UI
- **Meaning**: Isolating irreversible actions like Delete behind a divider with restrained crimson styling so users never click them by slip. — *把删除等不可逆项用细线隔开并转克制警示红，防止手滑误点*
- **Contrast Spec**: ❌ *Blends in* (`flush & neutral · easy misclick`) → ✅ *Isolated red* (`isolated · crimson warning`)
- **Flutter UI Audit Checkpoint**: Check Delete Item / Clear Data / Reset actions in menus & detail sheets: isolate at bottom below a hairline divider or spacing gap with restrained crimson text/icon (and confirmation/undo), never flush next to Edit.
- **Say to AI (ZH / EN)**:
  - ZH: 「把操作菜单里的删除项放到底部并用细线留白隔开，文字和图标改用克制警示红，别和常规操作黑字紧挨混排」
  - EN: "Isolate destructive menu items like Delete at the bottom below a hairline divider with restrained crimson text and icon instead of blending them in."
- **Don't Confuse With**: `semantic-color`: Semantic color communicates passive system statuses; destructive action combines spatial isolation with crimson cues to prevent accidental clicks. | `button-hierarchy`: Button hierarchy ranks primary vs. secondary choices; destructive action separates and warns about permanent consequences.

#### 3.8 Status Dot（状态指示点） `#status-dot`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Pairing a crisp 6px semantic dot with calm neutral text instead of loud full-color status pills. — *用 6px 语义小圆点配中性文字，替代满屏喧闹的彩色状态胶囊*
- **Contrast Spec**: ❌ *Noisy pills* (`heavy badges · visual noise`) → ✅ *Status dot* (`6px semantic dot · neutral text`)
- **Flutter UI Audit Checkpoint**: In dense Item/Medicine lists, test replacing bulky colored status pills with a crisp 6–8dp semantic dot + calm neutral label (`● 服役中`, `● 即将过期`) to reduce visual noise and let item names lead.
- **Say to AI (ZH / EN)**:
  - ZH: 「把大块彩色状态标签换成统一的 6px 语义小圆点配淡色外晕与中性深字，让主标题更清晰」
  - EN: "Replace loud colored status pills with uniform 6px semantic dots, a subtle matching halo, and calm neutral text."
- **Don't Confuse With**: `semantic-color`: Semantic color maps hue to meaning; status dot shrinks that color down to a 6px pinpoint so labels stay quiet. | `tint-and-shade`: Tint & shade softens solid pills into pastel badges; status dot removes the pill container entirely in dense status rows.

### 2.2.4 Shape — 形状 (12 terms)

#### 4.1 Border Radius（圆角） `#border-radius`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: How rounded the corners are. Smaller, consistent radii look more precise. — *边角有多圆，小一点、统一一点会更利落*
- **Contrast Spec**: ❌ *Bubbly* (`24px card · pill controls`) → ✅ *Precise* (`12px card · 8px controls`)
- **Flutter UI Audit Checkpoint**: Standardize a tight Flutter radius token scale (e.g., Card 16dp, Inner tile/Input 10–12dp, Chip/Button 8–10dp, Full pill only for small tags). Flag mixing bubbly 28dp pills with sharp 4dp inputs on the same screen.
- **Say to AI (ZH / EN)**:
  - ZH: 「把圆角收到同一套克制体系：卡片统一用 12px，输入框和按钮用 8px，去掉 24px 大圆角与胶囊」
  - EN: "Unify corners to one crisp system: 12px on the card and 8px on inputs and buttons instead of 24px and pills."
- **Don't Confuse With**: `concentric-radius`: Concentric radius is how nested corners relate, not how round they are. | `nested-cards`: Big rounded boxes inside rounded boxes is the nesting problem.

#### 4.2 Concentric Radius（同心圆角） `#concentric-radius`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: A nested corner's radius equals the outer radius minus the padding between them. — *内层圆角等于外层圆角减去两者之间的间距*
- **Contrast Spec**: ❌ *Same radius* (`outer 20 · inner 20`) → ✅ *Concentric* (`inner = 20 − 10 = 10`)
- **Flutter UI Audit Checkpoint**: CRITICAL polish check! Whenever an image/thumbnail/icon tile sits inside a padded card, verify `innerRadius = max(0, outerRadius - padding)` (e.g., 16dp card with 8dp inset -> 8dp inner radius). Flag equal outer & inner radii.
- **Say to AI (ZH / EN)**:
  - ZH: 「把内图圆角设成外卡片圆角减去内边距（20 − 10 = 10px），让四角缝隙与直边一样匀称」
  - EN: "Set the inner cover radius to outer radius minus padding (20 − 10 = 10px) so the corner gap stays uniform."
- **Don't Confuse With**: `border-radius`: Border radius sets one shape; concentric radius relates two nested ones. | `padding`: The padding between the shapes is what you subtract.

#### 4.3 Nested Cards（卡片套娃） `#nested-cards`
- **Symptom Tags**: 发飘发脏/Muddy, 看着挤/Cramped
- **Meaning**: Cards inside cards inside cards. Each layer adds a border, a shadow, and lost space. — *卡片里套卡片，每多一层就多一圈边框、阴影和浪费的空间*
- **Contrast Spec**: ❌ *Nested* (`3 levels of cards`) → ✅ *Flat* (`1 card, grouped by space`)
- **Flutter UI Audit Checkpoint**: Audit Dashboard, Statistics, and Settings for 'card-inside-card' nesting (border inside border + stacked shadows). Flatten to a single card surface grouped internally by whitespace or a single 0.5dp hairline.
- **Say to AI (ZH / EN)**:
  - ZH: 「压平成单层卡片，去掉里面多余的嵌套边框与阴影，用留白和一条 0.5px 细线自然分开各组信息」
  - EN: "Flatten to one card: remove the nested borders and shadows, and group the rows with space and one hairline."
- **Don't Confuse With**: `hairline-border`: One subtle hairline beats three stacked card borders. | `divider-vs-space`: Inside one card, group with space before adding lines.

#### 4.4 Hairline Border（极细描边） `#hairline-border`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: A very thin, low-contrast border that outlines without weighing anything down. — *很细、很淡的边框，勾出轮廓又不显得重*
- **Contrast Spec**: ❌ *Heavy* (`1.5px solid #a3a3a3`) → ✅ *Hairline* (`0.5px rgb(0 0 0 / 10%)`)
- **Flutter UI Audit Checkpoint**: Use crisp `0.5–1.0dp` low-opacity borders (`colorScheme.outlineVariant.withValues(alpha: 0.5)` / 8–12% black in Light, 8–12% white in Dark) instead of heavy 1.5–2dp high-contrast gray boxes.
- **Say to AI (ZH / EN)**:
  - ZH: 「把 1.5px 的 #a3a3a3 粗边框换成 0.5px、10% 黑的极细描边，不额外加阴影，轮廓更轻巧」
  - EN: "Replace the heavy 1.5px #a3a3a3 border with a crisp 0.5px rgb(0 0 0 / 10%) hairline without adding shadow."
- **Don't Confuse With**: `layered-shadow`: Layered shadow lifts floating surfaces; a hairline outlines a flat edge. | `divider-vs-space`: A divider splits content inside; a hairline outlines the container.

#### 4.5 Optical Alignment（视觉对齐） `#optical-alignment`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: Nudging a shape so it looks centered, even if the math says it already is. — *把图形挪一点点，让它看起来居中，而不只是数值上居中*
- **Contrast Spec**: ❌ *Geometric* (`centered by bounding box`) → ✅ *Optical* (`nudged 3px to look centered`)
- **Flutter UI Audit Checkpoint**: Inspect play/arrow/chevron icons and asymmetric custom SVGs inside circles/squares; nudge optically (1–2dp) when geometric bounding-box centering looks off-balance.
- **Say to AI (ZH / EN)**:
  - ZH: 「圆按钮里的播放三角看着偏左，向右微调 3px，让视觉重心而不是外框几何中心落在圆心正中」
  - EN: "The play icon looks left-heavy in its circle; nudge it 3px right so its visual weight sits dead center."
- **Don't Confuse With**: `concentric-radius`: Both are about what looks right, but this is about position, not corners. | `padding`: Equal padding can still look unequal; optical alignment fixes the look.

#### 4.6 Avatar Stack（叠加头像组） `#avatar-stack`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns
- **Meaning**: Overlapping collaborator avatars with a crisp white cutout ring and overflow counter to save horizontal space. — *多人头像负间距叠放并加白边切割，省空间又不粘连*
- **Contrast Spec**: ❌ *Spaced* (`8px gap · crowds the row`) → ✅ *Stacked* (`-8px overlap · 2px white ring`)
- **Flutter UI Audit Checkpoint**: Applicable if Assetly shows overlapping category/item icon previews (e.g., inside Location/Room summary cards: 3 overlapping item thumbnails with a 2dp surface cutout ring + `+12` badge).
- **Say to AI (ZH / EN)**:
  - ZH: 「把平铺的成员头像收拢成负间距（-8px）叠加头像组，每颗外圈加 2px 白色切割边避免粘连，多余人数用末尾 +3 胶囊收口」
  - EN: "Group the collaborator avatars into an overlapping stack (-8px margin) with a crisp 2px white ring around each circle and a compact +3 overflow badge at the end."
- **Don't Confuse With**: `gap`: Gap spaces sibling items apart; an avatar stack intentionally uses negative overlap with a cutout ring. | `border-radius`: Border radius shapes one element; an avatar stack layers circles cleanly without visual clutter.

#### 4.7 Icon Container（图标容器） `#icon-container`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: Placing varied icons inside uniform soft-tinted square tiles so list rows share a steady, grounded left edge. — *把形状各异的图标装进统一圆角底托，左侧纵轴整齐稳重*
- **Contrast Spec**: ❌ *Bare icons* (`varied silhouettes · floaty edge`) → ✅ *Framed tiles* (`30×30 tiles · steady anchor`)
- **Flutter UI Audit Checkpoint**: HIGH PRIORITY for Assetly! Place every item/category/setting icon inside a uniform rounded-square tile (e.g., 40×40dp or 44×44dp, 12dp radius, subtle tinted fill + 0.5dp inner hairline) so heterogeneous item silhouettes share a rock-solid vertical rail.
- **Say to AI (ZH / EN)**:
  - ZH: 「把列表里裸放的图标装进统一 30×30 浅灰圆角底托（8px 圆角 + 极细内描边），让不同形状图标视觉重量统一」
  - EN: "Place each list icon inside a uniform 30×30 rounded tile (8px radius, soft gray fill, hairline inner border) so varied silhouettes align cleanly down the column."
- **Don't Confuse With**: `optical-alignment`: Optical alignment nudges a single asymmetric glyph inside its frame; icon containers unify varied icons across a whole list. | `avatar-stack`: Avatar stack overlaps circular portraits; icon containers frame individual feature or settings icons in crisp tiles.

#### 4.8 Badge Counter（数字角标） `#badge-counter`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: Capping large counts at 99+ in an adaptive pill and hiding zero badges so navigation stays crisp and scannable. — *数字角标超 99 封顶且自适应撑开，数量为 0 直接隐藏*
- **Contrast Spec**: ❌ *Raw numbers* (`148 overflows · 0 adds noise`) → ✅ *Capped & clean* (`99+ pill · hides zero count`)
- **Flutter UI Audit Checkpoint**: Audit unread/expiring/item count badges: cap at `99+`, use height-locked adaptive pill with `tabularFigures`, and HIDE completely when count == `0` (never show noisy red `0` badges).
- **Say to AI (ZH / EN)**:
  - ZH: 「把数字角标改成定高自适应胶囊（等宽数字），超 99 封顶为 99+，数量为 0 直接隐藏不占噪点」
  - EN: "Cap notification counters at 99+ inside a height-locked adaptive pill (tabular-nums), use calm neutral tones for secondary counts, and hide the badge completely when count is 0."
- **Don't Confuse With**: `tabular-numbers`: Tabular numbers align digit columns in tables; badge counters manage overflow caps (99+), pill padding, and hiding zero. | `avatar-stack`: Avatar stack caps overflowing people with +N; badge counters cap unread counts in navigation lists.

#### 4.9 Aspect Ratio（画幅比例） `#aspect-ratio`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: Locking media frames to a consistent ratio with cover cropping so artwork never stretches and card grids stay flush. — *统一卡片图片长宽比并居中无损裁切，画面不变形且底边齐平*
- **Contrast Spec**: ❌ *Stretched* (`stretched frames · ragged heights`) → ✅ *4:3 cover* (`4:3 cover · aligned baselines`)
- **Flutter UI Audit Checkpoint**: All user-uploaded item photos and thumbnails MUST be locked via `AspectRatio(aspectRatio: 1)` or `4/3` with `BoxFit.cover` and `ClipRRect`—flag stretched photos or jagged grid heights.
- **Say to AI (ZH / EN)**:
  - ZH: 「给卡片图片统一锁死 4:3 比例并加 object-fit: cover 居中裁切，别硬拉宽高导致变形与参差不齐」
  - EN: "Lock media cards to a uniform 4:3 aspect-ratio with object-fit: cover so images never stretch and adjacent card baselines align flush."
- **Don't Confuse With**: `line-clamp`: Line clamp caps text height across sibling cards; aspect ratio locks image proportions and prevents stretching. | `border-radius`: Border radius shapes corners; aspect ratio constrains width-to-height proportions of media frames.

#### 4.10 Segmented Bar（分段占比条） `#segmented-bar`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Combining multiple category proportions into one segmented capsule track with crisp gaps and a compact legend. — *把多项占比合进单条分段胶囊，留 2px 间隙并配一行紧凑图例*
- **Contrast Spec**: ❌ *Stacked bars* (`3 stacked bars · tall & redundant`) → ✅ *Segmented bar* (`1 bar · 2px gaps · outer/inner radii`)
- **Flutter UI Audit Checkpoint**: Great upgrade for Assetly's Dashboard / Stats category breakdown! Combine top asset category shares into one crisp 8–10dp horizontal segmented capsule bar (`2dp` gaps, pill outer ends, compact legend) instead of stacking redundant progress bars.
- **Say to AI (ZH / EN)**:
  - ZH: 「把多条独立进度条合进单条 8px 分段胶囊，段间留 2px 间隙并配外大内小圆角与底部一行紧凑图例」
  - EN: "Merge stacked bars into one 8px segmented capsule with 2px gaps, pill outer caps, 2px inner radii, and one legend row."
- **Don't Confuse With**: `step-indicator`: Step indicators track linear progress across ordered stages; a segmented bar compares proportional shares of one total. | `status-dot`: Status dots signal discrete live states next to labels; a segmented bar visualizes numeric capacity or breakdown.

#### 4.11 Sparkline（迷你趋势线） `#sparkline`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Stripping axes and gridlines from small metric cards so one clean inline curve communicates the trend at a glance. — *去掉小卡片里的坐标轴与网格线，用一条迷你曲线直观呈现走势*
- **Contrast Spec**: ❌ *Full chart axes* (`axes & gridlines · crowds card`) → ✅ *Sparkline* (`pure trend curve · hover to inspect`)
- **Flutter UI Audit Checkpoint**: In Dashboard KPI tiles (e.g., monthly spending or asset value trend), strip noisy `fl_chart` axes/gridlines into a clean 1.5–2dp sparkline with soft gradient fill and end-dot.
- **Say to AI (ZH / EN)**:
  - ZH: 「紧凑指标卡里去掉纵横坐标轴、刻度和网格线，只保留 1.5px 单色迷你趋势线、淡灰底部渐变和末端当前点」
  - EN: "Strip axes, ticks, and gridlines inside compact KPI cards, leaving a clean 1.5px monochrome sparkline with an end dot."
- **Don't Confuse With**: `segmented-bar`: A segmented bar compares part-to-whole proportions at one snapshot; a sparkline shows directional change over time. | `bento-grid`: Bento grid sizes dashboard tiles by importance; a sparkline removes chart chrome inside an individual metric card.

#### 4.12 Tag Overflow（标签折叠 +N） `#tag-overflow`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Capping inline tags to one tidy row with a subtle +N overflow pill so multi-tag items never break list rhythm. — *把过多行内标签锁在单行并折叠为 +N 胶囊，不把列表撑高变形*
- **Contrast Spec**: ❌ *Unbounded wrap* (`5 tags wrap · breaks row height`) → ✅ *Collapsed +N* (`2 tags +3 pill · hover for rest`)
- **Flutter UI Audit Checkpoint**: On Item Cards with multiple tags/locations/attributes, cap to 1 tidy row (max 2–3 chips + subtle `+N` pill) so multi-tag items never expand card height unevenly.
- **Say to AI (ZH / EN)**:
  - ZH: 「列表行内的多个标签锁死单行展示，只留前 2 个核心标签并把多余项收进冷静的 +N 胶囊，悬停再预览其余标签」
  - EN: "Cap multi-tag rows to one line with the top 2 tags plus a subtle +N overflow pill that previews hidden tags on hover."
- **Don't Confuse With**: `avatar-stack`: Avatar stack overlaps circular portraits with a +N badge; tag overflow caps text pills to a single clean row with hover preview. | `badge-counter`: Badge counter shows unread counts on an icon; tag overflow summarizes hidden metadata tags to preserve equal row heights.

### 2.2.5 Depth — 层次 (9 terms)

#### 5.1 Layered Shadow（多层阴影） `#layered-shadow`
- **Symptom Tags**: 发飘发脏/Muddy
- **Meaning**: Several faint shadows stacked together, so a lifted card looks soft instead of smudged. — *几层很淡的阴影叠在一起，浮起来但不发脏*
- **Contrast Spec**: ❌ *One smudge* (`0 16px 32px rgb(0 0 0 / 24%)`) → ✅ *Layered* (`4 faint layers + 1px ring`)
- **Flutter UI Audit Checkpoint**: Replace harsh single-layer `BoxShadow(blurRadius: 16, color: Colors.black26)` smudges with subtle 2–3 layer soft shadows (or clean tonal surface elevation + hairline in Dark mode where shadows disappear).
- **Say to AI (ZH / EN)**:
  - ZH: 「把单层黑影换成 4 层极淡投影（1/3/6/12px，5% 透明）加细描边，浮起更通透」
  - EN: "Replace the single dark smudge with 4 faint shadow layers (1, 3, 6, 12px at 5%) plus a soft hairline ring."
- **Don't Confuse With**: `hairline-border`: Hairline defines flat edges cleanly; layered shadow lifts floating surfaces. | `scrim`: Shadow lifts a card locally; a scrim dims the whole page behind a dialog.

#### 5.2 Scrim（遮罩层） `#scrim`
- **Symptom Tags**: 发飘发脏/Muddy, 没重点/No focus
- **Meaning**: A translucent dark veil behind a dialog that dims the page so focus stays in front. — *弹窗背后盖一层半透明深色遮罩，压暗页面让视线聚焦*
- **Contrast Spec**: ❌ *No scrim* (`no scrim · background competes`) → ✅ *Dimmed* (`26% dark scrim · focus locked`)
- **Flutter UI Audit Checkpoint**: Ensure every `showDialog` and `showModalBottomSheet` uses a balanced translucent scrim (`Colors.black.withValues(alpha: 0.35–0.45)`) so the underlying list clearly recedes.
- **Say to AI (ZH / EN)**:
  - ZH: 「给弹窗背后加一层 26% 透明度的深色遮罩，压暗底层列表，让视线一眼锁定在弹窗上」
  - EN: "Add a 26% dark scrim behind the open modal so the page recedes and focus locks onto the dialog."
- **Don't Confuse With**: `layered-shadow`: Shadow lifts one card; a scrim dims the entire background behind a modal. | `modal-vs-drawer`: Modal picks the dialog pattern; scrim dims the page sitting underneath it.

#### 5.3 Edge Fade（边缘渐隐） `#edge-fade`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: A soft gradient mask on scrollable edges that prevents harsh text cuts and hints at more content. — *用渐隐遮罩柔化滚动边缘，既不截断文字又提示可滑动*
- **Contrast Spec**: ❌ *Hard clip* (`hard clip · cuts text mid-word`) → ✅ *Edge fade* (`56px fade mask · invites scroll`)
- **Flutter UI Audit Checkpoint**: On horizontal scrollable filter chips (categories/rooms/tags) in Assetly, apply `ShaderMask` edge fade (24–40dp on trailing edge) so overflowing chips never slice abruptly mid-character.
- **Say to AI (ZH / EN)**:
  - ZH: 「给横向标签栏右侧加 56px 的 mask-image 渐隐遮罩，避免文字在边缘被生硬截断，同时暗示可以滑动」
  - EN: "Fade the right 56px of the horizontal chip bar with a CSS mask-image gradient so overflowing tags never clip mid-word."
- **Don't Confuse With**: `line-clamp`: Line clamp trims text with an ellipsis; edge fade softens a scrollable overflow. | `scrim`: Scrim dims a whole page behind a dialog; edge fade softens just the scroll edge.

#### 5.4 Sticky Header（吸顶层级） `#sticky-header`
- **Symptom Tags**: 发飘发脏/Muddy, 常见组件/UI patterns
- **Meaning**: Adding a subtle hairline and soft downward shadow to a pinned header once content scrolls underneath. — *列表滚动时顶栏固定在顶部，用细边和轻投影压住内容*
- **Contrast Spec**: ❌ *Scrolls away* (`scrolls out of view`) → ✅ *Sticky header* (`pinned · 0.5px seam + shadow`)
- **Flutter UI Audit Checkpoint**: Use `SliverAppBar` / `SliverPersistentHeader` with opaque/frosted surface + scroll-triggered `0.5dp` bottom hairline (`scrolledUnderElevation` tuned cleanly) so scrolling items tuck neatly beneath without visual collision.
- **Say to AI (ZH / EN)**:
  - ZH: 「给列表顶栏加上 position: sticky 与不透明背景，在内容向下滚动时浮出 0.5px 底边线和轻柔下投影，让顶栏稳稳压住下方内容」
  - EN: "Give the pinned sticky header an opaque background, a 0.5px bottom hairline, and a soft downward shadow once scrolled so passing rows visibly tuck underneath instead of colliding."
- **Don't Confuse With**: `layered-shadow`: Layered shadow lifts floating cards; sticky header adds a subtle bottom seam only when scrolled content tucks beneath. | `edge-fade`: Edge fade softens a scrolling edge with a gradient; sticky header anchors a pinned bar cleanly above scrolling rows.

#### 5.5 Floating Bar（悬浮操作栏） `#floating-bar`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns
- **Meaning**: An elevated action pill that rises at the bottom on multi-select so bulk tools stay close without crowding the header. — *多选时在底部浮起操作胶囊，就近批处理又不挤占顶栏*
- **Contrast Spec**: ❌ *In header* (`crowds header · far from rows`) → ✅ *Floating bar* (`floating layer · near selection`)
- **Flutter UI Audit Checkpoint**: For multi-select batch operations (batch move location, batch archive, batch delete), float a compact elevated bottom action pill rather than cramming bulk icons into the top AppBar.
- **Say to AI (ZH / EN)**:
  - ZH: 「多选条目时不在顶栏硬塞按钮，改为在底部浮起一层带柔和投影的深色悬浮操作胶囊（计数 + 批量操作）」
  - EN: "Keep the header clean and reveal a floating dark action bar (2 selected · Archive · Delete) with a soft elevated shadow at the bottom when items are checked."
- **Don't Confuse With**: `sticky-header`: Sticky header pins a permanent top title bar; a floating bar rises only when items are selected for bulk actions. | `layered-shadow`: Layered shadow defines how a surface lifts; a floating bar uses that lift to keep contextual bulk actions near the selection.

#### 5.6 Card Stack（层叠堆叠） `#card-stack`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy
- **Meaning**: Tucking queued cards behind the front item with stepped scale and offset instead of flat vertical piles. — *多条卡片按逐级缩小收叠在后方，既省空间又有前后景深*
- **Contrast Spec**: ❌ *Flat pile* (`3 full rows · hogs screen`) → ✅ *Layered stack* (`stepped scale · compact depth`)
- **Flutter UI Audit Checkpoint**: For stacked expiring-medicine alerts or upcoming reminders on Home, consider a compact 2–3 layer stacked alert deck (`Transform.scale` 0.95 / 0.90 + vertical offset) that expands on tap instead of pushing the whole Home screen down.
- **Say to AI (ZH / EN)**:
  - ZH: 「把多条通知收叠成前后 3 层卡片，后两张逐级缩小到 0.94 和 0.88 并微露顶边，别平铺占满」
  - EN: "Stack queued alerts into a 3-layer deck scaling back cards to 0.94 and 0.88 with slight offset instead of a flat pile."
- **Don't Confuse With**: `layered-shadow`: Layered shadow refines one card shadow; card stack arranges multiple queued items along the z-axis with stepped scale. | `floating-bar`: Floating bar lifts one contextual action toolbar; card stack collapses several stacked alerts into one compact deck.

#### 5.7 Drag Lift（拖拽浮起） `#drag-lift`
- **Symptom Tags**: 发飘发脏/Muddy, 动效生硬/Stiff
- **Meaning**: Elevating a grabbed row off the surface with layered shadow while exposing a recessed dashed slot underneath. — *拖动条目时微微放大浮起，原位露出虚线凹槽并让邻项轻退拉开景深*
- **Contrast Spec**: ❌ *Flat drag* (`flat drag · no depth or origin slot`) → ✅ *Drag lift* (`lifted shadow · dashed slot · dimmed peers`)
- **Flutter UI Audit Checkpoint**: In `ReorderableListView` (e.g., reordering categories or pinned items), customize `proxyDecorator` to lift the dragged item (`scale: 1.03`, layered shadow, haptic tick) and show a recessed dashed target slot.
- **Say to AI (ZH / EN)**:
  - ZH: 「拖拽列表行时让当前项微放大并加多层浮起阴影，原位露出浅灰虚线凹槽，其余邻项轻微降透明度拉开前后景深」
  - EN: "Lift dragged items with 1.03x scale and layered shadow, expose a dashed origin slot beneath, and dim sibling rows."
- **Don't Confuse With**: `layered-shadow`: Layered shadow defines static card elevation; drag lift pairs active Z-lift with a recessed origin slot and dimmed peers. | `card-stack`: Card stack tucks passive items behind a front card; drag lift pulls one active item forward above sibling rows.

#### 5.8 Sticky Column（冻结首列） `#sticky-column`
- **Symptom Tags**: 没重点/No focus, 常见组件/UI patterns
- **Meaning**: Pinning the leftmost identifier column during horizontal table scroll so metrics never lose their row context. — *宽表横向滚动时固定首列名称并加细缝投影，数值始终有归属*
- **Contrast Spec**: ❌ *Scrolls away* (`first column scrolls off-screen`) → ✅ *Sticky column* (`pinned col · 0.5px seam + shadow`)
- **Flutter UI Audit Checkpoint**: Only needed if Statistics/Export adds wide horizontal comparison tables; pin the item/category name column on the left with a subtle right seam shadow.
- **Say to AI (ZH / EN)**:
  - ZH: 「宽表首列设为 sticky 固定在左侧，横向滚动时浮出 0.5px 细缝与轻柔右投影，防止名称滚出视野」
  - EN: "Pin the first table column with position: sticky; left: 0 and reveal a 0.5px seam and soft shadow while scrolled."
- **Don't Confuse With**: `sticky-header`: A sticky header pins the top bar during vertical scroll; a sticky column pins the first identifier column during horizontal table scroll. | `edge-fade`: Edge fade hints that more items sit off-screen; a sticky column keeps row names anchored with a seam and shadow as metrics slide beneath.

#### 5.9 Viewport Flip（浮层贴边翻转） `#viewport-flip`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns
- **Meaning**: Detecting container edges so dropdowns and popovers flip inward instead of getting sliced off by the viewport. — *浮层靠近容器边缘时自动向内翻转对齐，防止菜单被边界裁断*
- **Contrast Spec**: ❌ *Clips at edge* (`opens right · clipped by edge`) → ✅ *Flips inward* (`flips inward · aligned to trigger`)
- **Flutter UI Audit Checkpoint**: Verify `PopupMenuButton` / custom anchored popovers near screen edges or bottom navigation bar automatically flip upward/inward so menu items never clip off-screen.
- **Say to AI (ZH / EN)**:
  - ZH: 「下拉菜单和浮层开启边缘碰撞检测，靠近右缘或底缘时自动向内翻转并与触发按钮对齐，绝不被视口裁掉一半」
  - EN: "Detect container edges on dropdowns so menus flip inward and align to their trigger instead of clipping."
- **Don't Confuse With**: `origin-aware-motion`: Origin-aware motion sets the scale anchor corner of an opening menu; viewport flip switches placement inward when space runs out. | `popover-vs-tooltip`: Popover vs. tooltip chooses the right overlay type; viewport flip keeps any floating menu from clipping past the viewport edge.

### 2.2.6 Motion — 动效 (13 terms)

#### 6.1 Easing（缓动曲线） `#easing`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: The speed curve of a motion. Things entering should start fast and settle gently. — *动画速度怎么变化，进场要快起步、慢收尾*
- **Contrast Spec**: ❌ *Linear* (`linear`) → ✅ *Ease-out* (`ease-out · cubic-bezier(0.32, 0.72, 0, 1)`)
- **Flutter UI Audit Checkpoint**: Ban `Curves.linear` on UI transitions! Use fast-out, gentle-settle curves (`Curves.easeOutCubic` or `Cubic(0.32, 0.72, 0, 1)`) at 200–280ms for entrances and faster 150–200ms ease-in for exits.
- **Say to AI (ZH / EN)**:
  - ZH: 「面板进场改用 ease-out（0.32, 0.72, 0, 1）和 240ms，取代匀速让收尾更顺滑」
  - EN: "Animate the panel with ease-out, cubic-bezier(0.32, 0.72, 0, 1), over 240ms instead of linear for a soft stop."
- **Don't Confuse With**: `shared-element`: Shared element carries one object between views; easing sets how any move slows down. | `spring`: A spring is physics-based easing that can overshoot slightly.

#### 6.2 Directional Motion（方向过渡） `#directional-motion`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Sliding views along the direction of navigation—forward from the right, back from the left. — *进子页从右滑入、返回向右滑出，让页面层级一目了然*
- **Contrast Spec**: ❌ *Fade only* (`fade in place · flat`) → ✅ *Directional* (`enter ← from right · back → out`)
- **Flutter UI Audit Checkpoint**: Ensure parent->child navigation (Home -> Item Detail -> Edit) slides directionally along the hierarchy axis (`CupertinoPageRoute` / lateral slide) rather than flat cross-fading; peer bottom-tab switches stay in place or subtle cross-fade.
- **Say to AI (ZH / EN)**:
  - ZH: 「进入子页面时从右侧完整推入并让父页微微左退，点击返回时再向右滑出，代替原地淡入淡出」
  - EN: "Push sub-pages in from the right while shifting the parent left, and slide back out right on Back instead of fading."
- **Don't Confuse With**: `shared-element`: Shared element morphs one object across screens; directional motion aligns whole-step travel. | `easing`: Easing controls how fast a slide slows down; directional motion picks which way it enters.

#### 6.3 Spring（弹簧动效） `#spring`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Motion driven by physics, with a tiny overshoot that makes it feel alive. — *按物理规律运动，落点带一点回弹，更有生气*
- **Contrast Spec**: ❌ *Plain ease* (`ease, no settle`) → ✅ *Spring* (`spring · stiffness 400, damping 30`)
- **Flutter UI Audit Checkpoint**: Use Flutter `SpringSimulation` (e.g., `SpringDescription(mass: 1, stiffness: 400, damping: 30)`) on segmented control indicators, bottom sheet snap-backs, and interactive Hero/card releases so motion feels alive and interruptible.
- **Say to AI (ZH / EN)**:
  - ZH: 「选中滑块的位移改用弹簧物理动效（刚度 400、阻尼 30），取代普通缓动，让落位带轻微回弹感」
  - EN: "Animate the active pill with a snappy spring (stiffness 400, damping 30) instead of plain ease for a settle."
- **Don't Confuse With**: `easing`: Easing is a fixed curve; a spring is computed from physics. | `press-state`: Press feedback is often a spring, but it's about responding to touch.

#### 6.4 Stagger（错峰出场） `#stagger`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Starting each item's animation a few milliseconds after the previous one. — *列表每项依次错开几十毫秒出场，更有呼吸节奏*
- **Contrast Spec**: ❌ *All at once* (`0ms delay on every row`) → ✅ *Staggered* (`50ms between rows`)
- **Flutter UI Audit Checkpoint**: On initial Dashboard/Item list load, stagger card entrances subtly (30–45ms per visible card, capped at first 6–8 items so lower rows aren't delayed) instead of popping the whole page in at once.
- **Say to AI (ZH / EN)**:
  - ZH: 「列表进场时给每行叠加 50ms 错峰延迟（0 / 50 / 100ms），依次轻盈出现而不是整块同时闪现」
  - EN: "Stagger list item entrances by 50ms per row (0, 50, 100ms) instead of fading every row in at the same time."
- **Don't Confuse With**: `spring`: Spring gives each row bounce; stagger offsets when each row begins. | `easing`: Easing shapes each item's motion; stagger orders them.

#### 6.5 Press State（按压反馈） `#press-state`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Visual feedback the moment you press, so the interface feels like it heard you. — *按下去的瞬间给出反应，让人知道点到了*
- **Contrast Spec**: ❌ *No feedback* (`no change on press`) → ✅ *Pressed* (`scale(0.97) on press`)
- **Flutter UI Audit Checkpoint**: Add immediate tactile scale-down (`scale: 0.97` over 100–120ms + subtle `HapticFeedback.selectionClick()`) on primary cards, hero tiles, and action buttons—beyond default muddy Material splash ripples.
- **Say to AI (ZH / EN)**:
  - ZH: 「按下按钮时用 120ms ease-out 缩到 0.97，松手平滑弹回，让点击立刻有手感」
  - EN: "Scale buttons to 0.97 on press with a 120ms ease-out and spring cleanly back to 1 on release for tactile feel."
- **Don't Confuse With**: `spring`: The release can use a spring; the press itself should be instant. | `directional-motion`: Press state responds to a tap; directional motion guides stepping between views.

#### 6.6 Shared Element（共享元素过渡） `#shared-element`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: The same element moves and grows from one view into the next, so you never lose track of it. — *同一个元素从上一页变到下一页，视线不会断*
- **Contrast Spec**: ❌ *Hard cut* (`hard cut · 0ms`) → ✅ *Shared* (`same image grows · 520ms`)
- **Flutter UI Audit Checkpoint**: Connect Item Card icon/photo -> Item Detail header via Flutter `Hero` widget (300–420ms curved flight) so users never lose spatial continuity when opening an asset.
- **Say to AI (ZH / EN)**:
  - ZH: 「点开缩略图时，让同一张图用 520ms 的 ease-out 放大成详情视图，不要直接硬切到新页面」
  - EN: "Grow the same thumbnail into the detail view over 520ms with ease-out instead of hard-cutting to a new screen."
- **Don't Confuse With**: `easing`: The grow still needs a good curve to feel right. | `modal-vs-drawer`: Both open detail; a shared element keeps the link to where you clicked.

#### 6.7 Origin-Aware Motion（原点缩放） `#origin-aware-motion`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Scaling a popover or menu out from its trigger button corner so movement feels connected to your click. — *浮层从触发按钮的角落展开，别从屏幕正中硬弹*
- **Contrast Spec**: ❌ *Center pop* (`origin: center · detached`) → ✅ *Trigger origin* (`origin: top right · from trigger`)
- **Flutter UI Audit Checkpoint**: Scale anchored popovers, FAB menus, and filter menus from their trigger corner (`Transform.scale` with matching `Alignment.topRight`/`bottomRight`, 0.92 -> 1.0 over 200–240ms) rather than popping from screen center.
- **Say to AI (ZH / EN)**:
  - ZH: 「把下拉菜单的 transform-origin 设在触发按钮对应的角落（比如右上角），配合轻微缩放（0.92 到 1）顺势展开，不要从浮层正中间生硬弹出来」
  - EN: "Set transform-origin on the dropdown menu to match its trigger button corner (e.g. top right) and animate gently from scale(0.92) + -4px over 280ms ease-out instead of popping from center."
- **Don't Confuse With**: `shared-element`: Shared element morphs one existing item into a new view; origin-aware motion anchors a new popover to the trigger that opened it. | `directional-motion`: Directional motion shows parent-to-child navigation along an axis; origin-aware motion scales a floating layer from its trigger point.

#### 6.8 Hover Reveal（悬停显现） `#hover-reveal`
- **Symptom Tags**: 看着挤/Cramped, 动效生硬/Stiff
- **Meaning**: Keeping row action buttons hidden at rest and revealing them smoothly only on the active hovered row. — *列表操作按钮平时隐藏，悬停到当前行再轻柔浮现*
- **Contrast Spec**: ❌ *Always shown* (`repeated icons on every row`) → ✅ *Hover reveal* (`actions on active row only`)
- **Flutter UI Audit Checkpoint**: Mobile touch has NO hover! Audit for any desktop-only hover-hidden actions that become undiscoverable on Android/iOS; replace with visible subtle affordance, swipe actions (`Dismissible`), or long-press context menu.
- **Say to AI (ZH / EN)**:
  - ZH: 「默认隐藏列表每行的复制和删除图标，只在鼠标悬停到当前行时平滑浮现操作按钮并替换时间戳，减少满屏重复图标噪音」
  - EN: "Hide the row copy and delete icons by default so the list stays calm, and smoothly fade them in on the hovered row while keeping other rows clean."
- **Don't Confuse With**: `press-state`: Press state confirms a click on one button; hover reveal hides secondary row actions until needed. | `progressive-disclosure`: Progressive disclosure tucks settings behind a click; hover reveal surfaces row tools on pointer focus.

#### 6.9 Loading Button（加载态按钮） `#loading-button`
- **Symptom Tags**: 动效生硬/Stiff, 看着挤/Cramped
- **Meaning**: Locking a button's width during async submission and swapping its label for a centered spinner so sibling buttons never jump. — *提交加载时锁死按钮宽度并原地切加载环，不顶歪旁边按钮*
- **Contrast Spec**: ❌ *Width jump* (`label grows · shoves Cancel`) → ✅ *Locked width* (`fixed width · zero layout shift`)
- **Flutter UI Audit Checkpoint**: On async actions (AI Recognize, WebDAV Sync, Backup Export, Save), lock button width/height and cross-fade label -> centered `CircularProgressIndicator(strokeWidth: 2)` so sibling controls never jump.
- **Say to AI (ZH / EN)**:
  - ZH: 「按钮进入加载态时锁死原宽度，文字平滑上滑淡出、原地居中显示旋转加载环，防止文案变长把旁边按钮顶歪抖动」
  - EN: "Lock the submit button's width while loading, fade the label up into a centered spinner, and keep sibling buttons motionless so the toolbar never jumps."
- **Don't Confuse With**: `press-state`: Press state gives instant tactile feedback on pointer down; loading button holds steady geometry during async work. | `skeleton`: Skeleton holds space for incoming page content; loading button gives in-place progress feedback on a triggered action.

#### 6.10 Exit Motion（退场动效） `#exit-motion`
- **Symptom Tags**: 动效生硬/Stiff, AI 界面/AI UI
- **Meaning**: Fading and gliding dismissed items out before neighboring rows smoothly move up, avoiding jarring instant layout jumps. — *移除条目时先轻滑淡出再让下方平滑上移，不凭空闪没硬跳*
- **Contrast Spec**: ❌ *Instant pop* (`0ms pop · rows snap harshly`) → ✅ *Smooth exit* (`fade out · stack glides up`)
- **Flutter UI Audit Checkpoint**: When deleting/archiving an item or checking off a medicine dose, animate the card out (slide + fade + `AnimatedSize` collapse over ~220ms) instead of 0ms instant disappearance.
- **Say to AI (ZH / EN)**:
  - ZH: 「删除或关闭列表卡片时别 0ms 瞬删，先让该项轻滑微缩淡出，再让下方条目用缓动曲线平滑上移接管空间」
  - EN: "Animate dismissed list cards out with a brief slide-and-fade before smoothly translating remaining cards upward, instead of snapping instantly."
- **Don't Confuse With**: `stagger`: Stagger paces items entering a view; exit motion choreographs a removed item fading out while siblings refill the gap. | `undo-toast`: Undo toast offers recovery after removal; exit motion makes the removal itself visually continuous.

#### 6.11 Scroll Snap（滚动吸附） `#scroll-snap`
- **Symptom Tags**: 动效生硬/Stiff, 发飘发脏/Muddy, AI 界面/AI UI
- **Meaning**: Magnetically settling horizontal carousels onto clean card alignments instead of stopping mid-card. — *横向轮播松手后自动磁吸居中，不把卡片停在半截位置*
- **Contrast Spec**: ❌ *Free drift* (`free-scroll drift · awkward half-cut`) → ✅ *Center snap* (`magnetic center snap · balanced peek`)
- **Flutter UI Audit Checkpoint**: On horizontal carousels (e.g., Home featured assets or category highlights), use `PageView(viewportFraction: 0.88)` or `SnapScrollPhysics` so cards settle cleanly centered instead of stopping half-clipped.
- **Say to AI (ZH / EN)**:
  - ZH: 「横向卡片轮播加上 scroll-snap 居中磁吸回弹，松手后稳稳锁在完整卡片正中并左右对称露出邻卡边缘」
  - EN: "Add scroll-snap-type: x mandatory and scroll-snap-align: center so card rails settle dead-center with even peek."
- **Don't Confuse With**: `edge-fade`: Edge fade feathers the clip boundary visually; scroll snap controls where momentum settles so cards never stop half-cut. | `spring`: Spring defines deceleration physics; scroll snap locks scroll positions onto discrete card alignment points.

#### 6.12 Number Ticker（数字滚动） `#number-ticker`
- **Symptom Tags**: 动效生硬/Stiff
- **Meaning**: Rolling only the changed tabular digits vertically through a soft masked window instead of snapping the whole string. — *数值变化时锁住不变位，只让变化的数位沿垂直遮罩顺滑滚轮切入*
- **Contrast Spec**: ❌ *Instant swap* (`instant text swap · whole string`) → ✅ *Number ticker* (`masked digit roll · prefix fixed`)
- **Flutter UI Audit Checkpoint**: HIGH-CRAFT UPGRADE for Assetly Home Hero! Animate Total Asset Value (`¥52,387.11`) and Daily Cost using per-digit vertical reel transitions (`AnimatedSwitcher` + `tabularFigures` + vertical `ShaderMask`) when switching filters or adding items.
- **Say to AI (ZH / EN)**:
  - ZH: 「数值更新时用等宽数字做逐位垂直滚轮过渡，外层加轻微上下渐隐遮罩，未变化的数位保持原地不动」
  - EN: "Animate metric updates as per-digit tabular-nums vertical reels in a soft edge mask, keeping unchanged digits fixed."
- **Don't Confuse With**: `tabular-numbers`: Tabular numbers lock static digit widths so text will not shift horizontally; number ticker animates vertical digit changes. | `stagger`: Stagger offsets independent sibling items entering a list; number ticker cascades individual digit columns in one metric.

#### 6.13 Hold to Confirm（长按确认） `#hold-to-confirm`
- **Symptom Tags**: 动效生硬/Stiff, 常见组件/UI patterns
- **Meaning**: Guarding irreversible buttons with a continuous press-and-hold fill sweep so accidental taps never fire. — *高危按钮用长按填充进度替代误触即发，松手取消、按满再执行*
- **Contrast Spec**: ❌ *Instant click* (`single tap · fires immediately`) → ✅ *Hold to confirm* (`1s hold-to-fill · release cancels`)
- **Flutter UI Audit Checkpoint**: Consider a 0.8–1.0s press-and-hold progress fill button (with haptic finish) for ultra-destructive actions like 'Clear All Data' or 'Overwrite Local DB from WebDAV' to prevent accidental taps cleanly.
- **Say to AI (ZH / EN)**:
  - ZH: 「高危按钮改为约 1 秒长按确认，按住时按钮内横向平滑铺满进度条并反白文字，中途松手自动回退取消」
  - EN: "Guard destructive buttons with a 1s press-and-hold fill sweep and crisp text inversion, resetting if released early."
- **Don't Confuse With**: `destructive-action`: Destructive action separates risky items visually in red; hold to confirm adds temporal friction without popping an extra modal. | `press-state`: Press state gives instant tactile feedback on a normal tap; hold to confirm requires sustained hold progress to commit.

### 2.2.7 Layout & UI — 布局与组件 (25 terms)

#### 7.1 Button Hierarchy（按钮主次） `#button-hierarchy`
- **Symptom Tags**: 没重点/No focus
- **Meaning**: One primary button per area; secondary actions step down to outline or text. — *一个区域只有一个主按钮，次要操作退成描边或文字链接*
- **Contrast Spec**: ❌ *Two equals* (`2 solid buttons · equal weight`) → ✅ *Primary first* (`1 primary · 1 text link`)
- **Flutter UI Audit Checkpoint**: Enforce strictly ONE solid filled primary CTA per viewport/sheet; demote secondary actions to tonal/outlined buttons and tertiary actions to text buttons.
- **Say to AI (ZH / EN)**:
  - ZH: 「开始试用保留为唯一的实心主按钮，预约演示改成旁边的一行文字链接，让下一步只有一个明显选择」
  - EN: "Keep Start free trial as the one solid button and turn Book a demo into a plain text link right beside it."
- **Don't Confuse With**: `accent`: Accent color usually lands on the primary button. | `hierarchy`: Button hierarchy is the same idea as text hierarchy, applied to actions.

#### 7.2 Touch Target（点击热区） `#touch-target`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns
- **Meaning**: Keeping an icon visually small while giving its clickable hitbox at least 40×40px. — *保持图标纤细，但把周围的可点击区域扩大到至少 40px*
- **Contrast Spec**: ❌ *Icon size* (`20 × 20px · easy to mis-tap`) → ✅ *40px target* (`15px icon · 40 × 40px target`)
- **Flutter UI Audit Checkpoint**: MANDATORY MOBILE AUDIT! Every interactive icon, close button, filter chip, and checkbox MUST have a minimum `48×48dp` (Android Material) / `44×44pt` (iOS HIG) hit target (`constraints: BoxConstraints(minWidth: 48, minHeight: 48)`), even if the visual icon is 18–20dp.
- **Say to AI (ZH / EN)**:
  - ZH: 「顶部图标保持 15px 纤细视觉，但把每个按钮的可点击热区扩大到 40×40px，点按更顺手不容易误触」
  - EN: "Keep the toolbar icons crisp at 15px, but expand each icon button's hit area to 40×40px so tapping never feels cramped."
- **Don't Confuse With**: `padding`: Padding gives a container breathing room; touch target makes small controls easy to tap. | `gap`: Gap separates siblings; touch target expands the clickable area around each icon.

#### 7.3 Empty State（空状态） `#empty-state`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: What a screen shows before there's any data: what this is, and how to start. — *还没有数据时的页面，说清这是什么、怎么开始*
- **Contrast Spec**: ❌ *Blank* (`bare text · no next step`) → ✅ *Guided* (`icon · one line · one action`)
- **Flutter UI Audit Checkpoint**: Audit empty states across Items, Medicine Box, Categories, Locations, and Search Results: each needs a cohesive vector icon/illustration, 1 clear sentence explaining what belongs here, and 1 primary CTA button (never bare '暂无数据').
- **Say to AI (ZH / EN)**:
  - ZH: 「把光秃秃的一行空提示补成小图标、一句说明这里放什么，再加一个“新建收藏夹”按钮引导下一步」
  - EN: "Replace the bare empty text with a small icon, one line explaining what goes here, and a New collection button."
- **Don't Confuse With**: `skeleton`: A skeleton shows while data loads; an empty state shows when there is none. | `inline-validation`: Errors explain what went wrong; empty states explain how to begin.

#### 7.4 Inline Validation（即时校验） `#inline-validation`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: Showing an error right under the field it belongs to, as soon as it's clear. — *报错直接出现在对应输入框下面，不用回头找*
- **Contrast Spec**: ❌ *Top summary* (`error far from its field`) → ✅ *Inline* (`message under the field`)
- **Flutter UI Audit Checkpoint**: In Add/Edit Item, Medicine Form, and WebDAV Settings, display validation errors directly beneath the offending `TextFormField` with red outline immediately on blur/submit—never only a generic top snackbar.
- **Say to AI (ZH / EN)**:
  - ZH: 「把“两次密码不一致”的报错直接放到确认密码框下方，并把这个输入框描红，不要只在卡片顶部提示」
  - EN: "Show the mismatch error right under the Confirm field and outline that field in red, not at the top of the card."
- **Don't Confuse With**: `empty-state`: Both are states, but this one explains a mistake. | `proximity`: The message sits close to its field for the same reason labels do.

#### 7.5 Skeleton（骨架屏） `#skeleton`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: Gray placeholders in the shape of the content while it loads. — *加载时先按内容的形状显示灰色占位*
- **Contrast Spec**: ❌ *Spinner* (`spinner · blank card`) → ✅ *Skeleton* (`placeholders in the final layout`)
- **Flutter UI Audit Checkpoint**: During SQLite/WebDAV/AI loading states, render layout-matched shimmer/pulse skeleton placeholders (card silhouette + lines) instead of a blank screen with a centered spinner.
- **Say to AI (ZH / EN)**:
  - ZH: 「内容加载时按最终布局显示灰色占位（头像、名字、两行正文），不要在空卡片里转圈，加载完原位替换」
  - EN: "While the post loads, show placeholders in its final layout (avatar, name, two lines) instead of a spinner."
- **Don't Confuse With**: `empty-state`: Skeleton means "loading"; empty state means "nothing here yet". | `streaming-text`: Streaming shows real content arriving; a skeleton shows its shape first.

#### 7.6 Popover vs. Tooltip（浮层与提示） `#popover-vs-tooltip`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: A tooltip only labels something. Anything you can click belongs in a popover. — *提示只放一句说明，能点的东西放进浮层*
- **Contrast Spec**: ❌ *Tooltip* (`controls inside a tooltip`) → ✅ *Popover* (`popover · stays open, holds controls`)
- **Flutter UI Audit Checkpoint**: Keep `Tooltip` strictly to short non-interactive labels; any hint containing copyable values, links, or action buttons belongs in a persistent popover or bottom sheet.
- **Say to AI (ZH / EN)**:
  - ZH: 「提示只放一句短说明，分享链接和复制按钮放进点击展开、常驻不消失的浮层里」
  - EN: "Keep tooltips to a short label, and put the share link field and Copy button in a popover that stays open."
- **Don't Confuse With**: `modal-vs-drawer`: Popovers are small and anchored; modals and drawers take over more space. | `command-palette`: A command palette is a global popover for actions.

#### 7.7 Modal vs. Drawer（弹窗与抽屉） `#modal-vs-drawer`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: A modal interrupts everything. A drawer slides in from the side and keeps the page in view. — *弹窗会打断一切，抽屉从侧边滑出，页面还看得见*
- **Contrast Spec**: ❌ *Modal* (`modal · list hidden`) → ✅ *Drawer* (`drawer · list stays in view`)
- **Flutter UI Audit Checkpoint**: On mobile Flutter, prefer `showModalBottomSheet` (draggable, thumb-reachable, keeps top context visible) for pickers, filters, and quick details; reserve centered `AlertDialog` strictly for high-stakes confirmations.
- **Say to AI (ZH / EN)**:
  - ZH: 「任务详情改成从右侧滑出的抽屉，左边的任务列表依然看得清，居中弹窗只留给需要确认的操作」
  - EN: "Open task details in a drawer on the right so the task list stays readable, and save modals for confirmations."
- **Don't Confuse With**: `popover-vs-tooltip`: Popovers are for small, anchored content. | `shared-element`: A shared element can also open detail while keeping context.

#### 7.8 Tabs vs. Segmented（标签页与分段器） `#tabs-vs-segmented`
- **Symptom Tags**: 常见组件/UI patterns, 没重点/No focus
- **Meaning**: Tabs switch between pages. A segmented control switches the view of the same data. — *标签页切换不同页面，分段器切换同一份数据的视图*
- **Contrast Spec**: ❌ *Two tab bars* (`range looks like a second nav`) → ✅ *Clear roles* (`pages: tabs · range: segmented`)
- **Flutter UI Audit Checkpoint**: Keep top-level destinations on Bottom Navigation / Tabs; use a compact `SegmentedButton` / `CupertinoSlidingSegmentedControl` for switching views/timeframes of the SAME dataset (e.g., 服役中/已闲置/已处置, or 月/年/全部 in Statistics).
- **Say to AI (ZH / EN)**:
  - ZH: 「页面切换保留为标签页，7D、30D、90D 改成数字旁边的小分段器，别让它看起来像第二排导航」
  - EN: "Keep Overview, Reports and Settings as tabs, and make 7D, 30D and 90D a small segmented control by the number."
- **Don't Confuse With**: `switch-vs-checkbox`: Same idea: pick the control that matches what the change does. | `button-hierarchy`: A segmented control is a set of equal options, not a primary action.

#### 7.9 Switch vs. Checkbox（开关与复选框） `#switch-vs-checkbox`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: A switch takes effect immediately. A checkbox waits until you submit. — *开关立刻生效，复选框要等提交才生效*
- **Contrast Spec**: ❌ *Swapped* (`checkbox applies instantly`) → ✅ *Matched* (`switch: instant · checkbox: on save`)
- **Flutter UI Audit Checkpoint**: In Settings & Medicine reminders: use `Switch` ONLY for settings that take effect immediately (Dark Mode, Reminder Toggle); use `Checkbox` for selections committed on Save/Apply.
- **Say to AI (ZH / EN)**:
  - ZH: 「自动保存用开关，拨一下立刻生效；同意条款用复选框，点了保存才算数，别把控件用反」
  - EN: "Use a switch for Auto-save because it applies right away, and a checkbox for terms that only count on Save."
- **Don't Confuse With**: `tabs-vs-segmented`: Same idea: match the control to what it does. | `inline-validation`: Checkbox rules are checked on submit, often with inline messages.

#### 7.10 Command Palette（命令面板） `#command-palette`
- **Symptom Tags**: 常见组件/UI patterns
- **Meaning**: A searchable list of every action, opened with ⌘K. — *按 ⌘K 打开，可以搜索所有操作的列表*
- **Contrast Spec**: ❌ *Menus* (`File ▸ Export ▸ As PDF`) → ✅ *⌘K* (`⌘K · type · enter`)
- **Flutter UI Audit Checkpoint**: Primarily for desktop builds; on mobile, translate into a unified quick-search bar / bottom sheet launcher (`搜索物品、药品、位置...`) reachable from the Home screen.
- **Say to AI (ZH / EN)**:
  - ZH: 「加一个 ⌘K 命令面板，输入几个字就能筛出所有操作，导出 PDF 不用再一层层翻菜单」
  - EN: "Add a ⌘K command palette that filters every action as you type, so Export as PDF is one search away."
- **Don't Confuse With**: `popover-vs-tooltip`: A palette is a popover for actions, opened from anywhere. | `tabs-vs-segmented`: Navigation moves you between pages; a palette runs actions directly.

#### 7.11 Bento Grid（便当盒布局） `#bento-grid`
- **Symptom Tags**: 没重点/No focus, 常见组件/UI patterns
- **Meaning**: A grid of different-sized tiles, sized by how much each item matters. — *大小不一的方块网格，越重要的格子越大*
- **Contrast Spec**: ❌ *Equal* (`4 equal tiles`) → ✅ *Bento* (`sized by importance`)
- **Flutter UI Audit Checkpoint**: HIGH-IMPACT UPGRADE for Assetly Home! Replace monotonous equal-sized KPI cards with an asymmetric Bento layout: large Hero Total Asset Value tile + paired compact tiles (Daily Cost, Active Count, Medicine Expiry Alert).
- **Say to AI (ZH / EN)**:
  - ZH: 「把四个一样大的格子改成便当盒布局，收入做成数字更大的主格，团队、在线率、结算做成旁边的小格」
  - EN: "Turn four equal tiles into a bento grid: make Revenue the large tile with a bigger number, keep the rest small."
- **Don't Confuse With**: `hierarchy`: Bento applies hierarchy to tile sizes. | `nested-cards`: Keep tiles flat; don't put cards inside the tiles.

#### 7.12 Progressive Disclosure（渐进式披露） `#progressive-disclosure`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus
- **Meaning**: Showing only the essential choices upfront and tucking rarely used settings behind a quiet toggle. — *首屏只留常用项，把低频高级选项收进折叠入口*
- **Contrast Spec**: ❌ *All at once* (`5 options upfront · noisy`) → ✅ *Progressive* (`2 core · 3 tucked away`)
- **Flutter UI Audit Checkpoint**: Audit Add Item & Settings forms: keep the 4–5 essential fields (Name, Icon/Photo, Price, Category, Purchase Date) upfront; fold advanced fields (Depreciation, Warranty, Serial No, Notes, Custom Tags) behind a clean expandable '更多选项' disclosure.
- **Say to AI (ZH / EN)**:
  - ZH: 「首屏只保留最常用的 2 个核心参数，把缩放、色彩配置、元数据这类低频设置收进底部的 Advanced options 折叠入口，减少首屏干扰」
  - EN: "Keep only the 2 most common export controls upfront and fold low-frequency settings (scale, color profile, metadata) behind a clean Advanced options disclosure row."
- **Don't Confuse With**: `thinking-disclosure`: Thinking disclosure folds AI reasoning steps; progressive disclosure hides secondary controls in everyday forms and settings. | `empty-state`: Empty state guides a zero-item screen; progressive disclosure trims clutter on a dense settings screen.

#### 7.13 Combobox（可搜下拉框） `#combobox`
- **Symptom Tags**: 常见组件/UI patterns, 看着挤/Cramped
- **Meaning**: A dropdown with a live search box pinned at the top so long option lists narrow down as you type. — *把搜索框放进下拉菜单顶部，选项再多也能打字秒找*
- **Contrast Spec**: ❌ *Plain list* (`scroll & scan · no filter`) → ✅ *Searchable* (`type to filter · 2 matches`)
- **Flutter UI Audit Checkpoint**: In Category Picker, Location Tree Picker, and Brand/Tag selection, pin a live search input at the top of the bottom sheet so users with 20+ rooms/categories filter instantly instead of endless scrolling.
- **Say to AI (ZH / EN)**:
  - ZH: 「把普通长下拉列表换成可搜下拉框（Combobox），在面板顶部固定实时过滤输入框，输入关键词即时筛选选项并高亮匹配项」
  - EN: "Replace the plain scrolling dropdown with a combobox: pin a live search input at the top of the panel that filters options as you type and highlights the top match."
- **Don't Confuse With**: `command-palette`: Command palette searches global app actions; a combobox filters choices for one specific field. | `popover-vs-tooltip`: Popover is the floating container; combobox adds live type-to-filter selection inside it.

#### 7.14 Input Affix（输入框前后缀） `#input-affix`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns
- **Meaning**: Pinning fixed prefixes or units inside an input so users only type the core value without guessing format. — *在输入框内固定协议或单位前后缀，只填核心内容不猜格式*
- **Contrast Spec**: ❌ *Bare input* (`format buried in label`) → ✅ *With affix* (`fixed prefix & suffix slots`)
- **Flutter UI Audit Checkpoint**: Move currency symbols (`¥`/`$`), units (`天`, `片`, `mg`, `%`), and `https://` WebDAV prefixes into `InputDecoration(prefixText / suffixText)` slots instead of cluttering field labels with `(元)` parentheses.
- **Say to AI (ZH / EN)**:
  - ZH: 「把单位和协议做成输入框内固定的浅灰前后缀（$ / USD、https://），删掉标题括号备注，减少填错」
  - EN: "Move format notes like (USD) or (without https://) out of the field label and into fixed muted prefix/suffix slots inside the input."
- **Don't Confuse With**: `inline-validation`: Inline validation reports bad input after typing; input affixes lock fixed units or protocols in place to prevent mistakes upfront. | `shortcut-hint`: Shortcut hints show keyboard bindings in menus; input affixes anchor units like $ or https:// inside form fields.

#### 7.15 Split Button（组合按钮） `#split-button`
- **Symptom Tags**: 看着挤/Cramped, 没重点/No focus, 常见组件/UI patterns
- **Meaning**: Combining a primary action and its secondary variants into one button with a dropdown chevron on the right. — *保留常用次级操作，把多余的同组变体收进主按钮下拉*
- **Contrast Spec**: ❌ *5 buttons* (`5 actions wrap onto 2 rows`) → ✅ *Split button* (`extra variants folded into ▾`)
- **Flutter UI Audit Checkpoint**: Where multiple add/export variants exist (e.g., Add Manually vs AI Scan vs Scan Barcode, or Export JSON vs CSV), group primary + variant chevron or expandable FAB speed-dial instead of crowding 4 buttons in one header.
- **Say to AI (ZH / EN)**:
  - ZH: 「保留 Preview 和 Save draft，只把多余的定时与导出变体收进右侧组合主按钮（Publish | ▾）」
  - EN: "Keep common secondary actions like Preview and Save draft outside, and fold extra variants (Schedule, Export) into one right-aligned split button (Publish | ▾)."
- **Don't Confuse With**: `button-hierarchy`: Button hierarchy separates distinct actions by visual weight; a split button folds variants of one primary action into a dropdown. | `popover-vs-tooltip`: Popover is the floating panel itself; a split button attaches a variant menu directly to the main action.

#### 7.16 Breadcrumb（面包屑导航） `#breadcrumb`
- **Symptom Tags**: 没重点/No focus, 常见组件/UI patterns
- **Meaning**: Showing the clickable parent trail above nested pages so users always know where they are and can jump back up. — *用轻量的层级路径标清当前位置，深层页面能一键退回上级*
- **Contrast Spec**: ❌ *Orphan title* (`no hierarchy · lost in depth`) → ✅ *Breadcrumb* (`clickable trail · clear location`)
- **Flutter UI Audit Checkpoint**: In Assetly's infinite-nesting Tree Locations (`家 › 书房 › 书桌抽屉`), display a clickable muted breadcrumb trail at top with bold current location so users can jump up levels in one tap.
- **Say to AI (ZH / EN)**:
  - ZH: 「给深层页面顶部加上面包屑路径（Workspace › Billing › Permissions），上级弱化可点、当前页加粗」
  - EN: "Add a muted breadcrumb trail (Workspace › Billing › Permissions) to nested pages with subtle chevrons and bold current page text so users can orient and jump back up."
- **Don't Confuse With**: `tabs-vs-segmented`: Tabs switch between peer sibling views at one level; breadcrumbs show vertical parent-to-child nesting. | `sticky-header`: Sticky header keeps the top bar pinned on scroll; breadcrumbs live inside that bar to orient deep pages.

#### 7.17 Step Indicator（步骤条） `#step-indicator`
- **Symptom Tags**: 没重点/No focus, AI 界面/AI UI
- **Meaning**: A multi-step progress rail that clearly separates completed, current, and upcoming states so users always know where they are. — *用完成、当前与待办三态串联多步流程，一眼看清走到哪一步*
- **Contrast Spec**: ❌ *Flat steps* (`equal weight · unclear progress`) → ✅ *Step indicator* (`done · current · upcoming`)
- **Flutter UI Audit Checkpoint**: For multi-step flows (Onboarding, WebDAV Setup Wizard, AI Bulk Import), show a 3-state progress rail (completed muted check, active ring, upcoming dashed) so progress is obvious.
- **Say to AI (ZH / EN)**:
  - ZH: 「多步流程步骤条按已完成浅灰对勾退让、当前步进度弧环聚焦、待办步虚线细环弱化拉开层级，并用 1px 细轨串联」
  - EN: "Style multi-step progress rails with 3 clear states: muted check for done, active progress ring for current, and light dashed ring for upcoming."
- **Don't Confuse With**: `breadcrumb`: Breadcrumbs show nested page hierarchy you can jump up; a step indicator tracks linear progress through a sequence. | `tabs-vs-segmented`: Tabs let users switch freely between peer views; a step indicator guides a sequential multi-step flow.

#### 7.18 Selection Card（选项卡片） `#selection-card`
- **Symptom Tags**: 没重点/No focus, 常见组件/UI patterns, AI 界面/AI UI
- **Meaning**: Turning radio options into full-card click targets with a crisp active ring and subtle surface tint. — *把带说明的单选项做成整卡热区，用浅强调底标清当前项*
- **Contrast Spec**: ❌ *Bare radios* (`bare radio · tiny hit area`) → ✅ *Selection cards* (`full-card target · soft accent tint`)
- **Flutter UI Audit Checkpoint**: Replace tiny bare `RadioListTile` dots for rich choices (Theme Mode, Depreciation Method, Medicine Frequency, Backup Strategy) with full-width Selection Cards featuring subtle primary tint + crisp 1.5dp active border.
- **Say to AI (ZH / EN)**:
  - ZH: 「带副标题或价格的单选项做成整块可点选项卡片，选中项用浅强调底配 1px 细边与实心点，未选项白底极细边」
  - EN: "Wrap rich radio options in full-width selection cards with a soft accent tint, crisp 1px border, and filled dot."
- **Don't Confuse With**: `switch-vs-checkbox`: Switches toggle one setting immediately; selection cards compare mutually exclusive rich options with details and price. | `nested-cards`: Nested cards wrap static content in redundant boxes; selection cards use borders purposefully as interactive hit targets.

#### 7.19 OTP Input（分格验证码） `#otp-input`
- **Symptom Tags**: 看着挤/Cramped, 常见组件/UI patterns, AI 界面/AI UI
- **Meaning**: Splitting verification codes into grouped single-character cells with a clear active slot ring. — *把六位验证码拆成 3+3 独立字格并高亮当前输入位*
- **Contrast Spec**: ❌ *Plain input* (`single plain input · hard to verify`) → ✅ *Split cells* (`3 + 3 cells · clear active slot`)
- **Flutter UI Audit Checkpoint**: Applicable only if Assetly adds PIN lock / 6-digit privacy passcode or sync pairing code: use grouped individual cells with clear active focus ring.
- **Say to AI (ZH / EN)**:
  - ZH: 「六位验证码别塞进普通单行输入框，拆成 3+3 分组的独立圆角字格，并给当前输入格加轻强调聚焦光环」
  - EN: "Split 6-digit verification codes into 3 + 3 character cells with a soft accent focus ring on the active slot."
- **Don't Confuse With**: `input-affix`: Input affixes pin static units inside one text field; OTP inputs split a fixed-length code into individual character slots. | `tabular-numbers`: Tabular numbers align digits in read-only tables; OTP inputs guide digit-by-digit entry and chunked verification.

#### 7.20 Inline Edit（就地编辑） `#inline-edit`
- **Symptom Tags**: 看着挤/Cramped, 发飘发脏/Muddy, 常见组件/UI patterns
- **Meaning**: Rendering editable titles as plain text at rest and revealing a quiet focus frame only when clicked. — *可改名标题平时保持干净纯文字，点击再在原位轻聚焦编辑*
- **Contrast Spec**: ❌ *Always-on input* (`permanent box + Save button`) → ✅ *Inline edit* (`clean title · edit in place`)
- **Flutter UI Audit Checkpoint**: Consider inline tap-to-edit for quick renames (Category name, Location name, Item note) without opening a heavy full modal dialog for a 1-field edit.
- **Say to AI (ZH / EN)**:
  - ZH: 「去掉顶栏常驻的硬边框输入框和保存钮，平时直接显示纯标题，点击原位轻聚焦编辑并自动保存」
  - EN: "Show editable titles as clean plain text at rest instead of a fixed input and Save button; focus inline on click."
- **Don't Confuse With**: `input-affix`: Input affix embeds units or prefixes inside a visible field; inline edit hides field chrome completely until editing starts. | `progressive-disclosure`: Progressive disclosure hides secondary settings behind a toggle; inline edit reveals edit chrome directly on the displayed value.

#### 7.21 Secret Field（密钥脱敏框） `#secret-field`
- **Symptom Tags**: 发飘发脏/Muddy, 常见组件/UI patterns
- **Meaning**: Masking API keys and tokens in a compact monospace bar with inline reveal and copy icon controls. — *用等宽掩码收起密钥中段，并把查看与复制图标集成进输入框内*
- **Contrast Spec**: ❌ *Raw exposed* (`exposed key · detached Copy`) → ✅ *Masked field* (`masked mono · inline actions`)
- **Flutter UI Audit Checkpoint**: MANDATORY for Assetly Settings! Mask AI API Keys (`sk-••••4e9a`) and WebDAV Passwords in monospace with inline eye-reveal + copy icon buttons inside the field—never show raw plaintext keys or detached buttons.
- **Say to AI (ZH / EN)**:
  - ZH: 「把明文密钥改成等宽字体并掩码隐藏中段只留首尾，把查看和复制微图标收进框内右侧，去掉外挂大按钮」
  - EN: "Mask sensitive keys as monospace tk_live_••••4e9a inside one compact bar with inline reveal and copy icon buttons."
- **Don't Confuse With**: `input-affix`: Input affix embeds static units or prefixes; secret field masks sensitive strings with inline reveal and copy actions. | `middle-truncation`: Middle truncation shortens long filenames with ellipses; secret field intentionally obscures sensitive characters for privacy.

#### 7.22 Range Slider（区间滑块） `#range-slider`
- **Symptom Tags**: 常见组件/UI patterns, 没重点/No focus
- **Meaning**: Showing an active track span between dual tactile thumbs with live formatted values and clear min-to-max bounds. — *用双圆柄夹出高亮激活区段，配上实时等宽区间值与首尾刻度边界*
- **Contrast Spec**: ❌ *Flat rail* (`flat rail · no active range`) → ✅ *Range slider* (`active span · tactile thumbs · bounds`)
- **Flutter UI Audit Checkpoint**: Great for Statistics / Item List price-range filtering (`RangeSlider` with highlighted active span, tabular min/max live values, and clear bounds).
- **Say to AI (ZH / EN)**:
  - ZH: 「区间滑块用浅凹轨道配双柄间的高亮激活段和微投影圆柄，上方放格式化实时区间值，下方标清首尾刻度」
  - EN: "Build range sliders with a recessed track, highlighted active span, tactile thumbs, live formatted values, and bounds."
- **Don't Confuse With**: `input-affix`: Input affix adds units inside typed text fields; a range slider lets users drag a bounded span visually with live feedback. | `tabs-vs-segmented`: Segmented controls pick one discrete option; range sliders select a continuous interval across a numeric scale.

#### 7.23 Dropzone（文件投放区） `#dropzone`
- **Symptom Tags**: 常见组件/UI patterns, 看着挤/Cramped
- **Meaning**: Replacing bare native file inputs with a centered dashed target that clarifies drag support, formats, and size limits. — *用居中极细虚线投放区替代原生选文件按钮，标清支持格式与上限*
- **Contrast Spec**: ❌ *Bare file input* (`bare file input · no drop target`) → ✅ *Dropzone* (`dashed dropzone · format & size rules`)
- **Flutter UI Audit Checkpoint**: In Item photo upload, AI image recognition, and Backup JSON/DB import, replace bare '选择文件' buttons with a clean hairline dashed upload zone showing supported actions (拍照 / 相册 / 导入文件) and limits.
- **Say to AI (ZH / EN)**:
  - ZH: 「把原生选文件按钮换成居中 1.25px 极细虚线投放区，配上传图标、一句拖放引导与允许的格式体积限制」
  - EN: "Replace bare file inputs with a centered hairline dashed dropzone showing an upload icon, drag cue, and size limits."
- **Don't Confuse With**: `empty-state`: Empty states orient users on blank pages with no data yet; a dropzone is an active drag-and-browse upload control. | `input-affix`: Input affix frames typed text with fixed units; a dropzone invites dragging files directly onto a dashed surface.

#### 7.24 Split Pane（分栏拖拽条） `#split-pane`
- **Symptom Tags**: 常见组件/UI patterns, 发飘发脏/Muddy
- **Meaning**: Keeping resizable panes on a clean 1px hairline inside an invisible grab zone, revealing the drag handle on hover. — *平时保持 1px 细线，悬停热区再现拖拽微柄，告别粗分隔*
- **Contrast Spec**: ❌ *Fixed divider* (`3px static divider · not resizable`) → ✅ *Split pane* (`1px hairline · handle reveals on hover`)
- **Flutter UI Audit Checkpoint**: Desktop/tablet only (e.g., macOS/Windows Assetly master-detail list + item detail with a 1dp hairline resizable divider).
- **Say to AI (ZH / EN)**:
  - ZH: 「左右分栏平时保持 1px 极细线配 14px 隐形热区，悬停或拖拽时再浮现居中微柄实时调宽」
  - EN: "Keep resizable panes on a clean 1px hairline inside a 14px grab zone, revealing the handle pill only on hover or drag."
- **Don't Confuse With**: `hairline-border`: Hairline border is a static visual separator; split pane wraps a 1px hairline in a wide grab zone for live resizing. | `bento-grid`: Bento grid arranges fixed editorial cards in a mosaic; split pane pairs two adjustable workspace columns side by side.

#### 7.25 Character Counter（字数限制提示） `#character-counter`
- **Symptom Tags**: 常见组件/UI patterns, 没重点/No focus
- **Meaning**: Showing live remaining count inside a constrained field and softly highlighting the exact overflowing characters. — *在限制字数的输入框内实时提示余量，并精准高亮超出的尾部字符*
- **Contrast Spec**: ❌ *Generic error* (`generic error · no cutoff clue`) → ✅ *Overflow counter* (`overflow highlighted · -6 ring`)
- **Flutter UI Audit Checkpoint**: On constrained text inputs (Item Name, Short Note, Custom Tag), replace ugly default Material `0/50` counter bloat with a quiet counter that appears only near the limit and tints overflowing chars.
- **Say to AI (ZH / EN)**:
  - ZH: 「在限字输入框右下角放微圆环与等宽剩余字数，超限时转红显示负数并只给超出的尾部字符铺淡红底高亮」
  - EN: "Place a compact circular counter inside constrained text fields and tint only the exact overflowing tail characters."
- **Don't Confuse With**: `inline-validation`: Inline validation places an error message under the broken field; a character counter shows exact remaining room and highlights the overflowing tail. | `input-affix`: Input affixes display static units like $ or .com; a character counter updates dynamically as you approach or exceed a length cap.

### 2.2.8 AI Patterns — AI 界面 (16 terms)

#### 8.1 Prompt Composer（AI 输入框） `#prompt-composer`
- **Symptom Tags**: AI 界面/AI UI, 常见组件/UI patterns
- **Meaning**: The multi-line AI input with attachments, model choice, and a send button built in. — *多行输入，附件、模型选择和发送按钮都在框里*
- **Contrast Spec**: ❌ *Plain input* (`one-line box + Submit`) → ✅ *Composer* (`multi-line · tools · send`)
- **Flutter UI Audit Checkpoint**: Directly applicable to Assetly's AI Item Recognition dialog (`AI 识别`): combine multi-line text description, photo/camera attach chips, model indicator, and round send button in one cohesive composer.
- **Say to AI (ZH / EN)**:
  - ZH: 「把单行输入框改成多行 AI 输入框，左下角放附件和模型选择两个小标签，右下角放圆形发送按钮」
  - EN: "Turn the one-line input into a composer: a multi-line box with Attach and model chips, plus a round send button."
- **Don't Confuse With**: `suggested-prompts`: Suggestions sit above the composer to help people start. | `slash-command`: Slash commands are typed inside the composer.

#### 8.2 Streaming Text（流式输出） `#streaming-text`
- **Symptom Tags**: AI 界面/AI UI, 动效生硬/Stiff
- **Meaning**: Showing the answer word by word as it's generated, instead of all at once. — *边生成边显示回答，而不是等全部写完*
- **Contrast Spec**: ❌ *Wait* (`1.6s blank, then all at once`) → ✅ *Stream* (`first words in 0.15s`)
- **Flutter UI Audit Checkpoint**: If AI Recognition or AI Asset Insights returns explanations/summaries, stream progress/tokens live instead of freezing on a blank spinner for 5–10 seconds.
- **Say to AI (ZH / EN)**:
  - ZH: 「回答改成逐字流式输出并带闪烁光标，第一批字在 0.15 秒内出现，不要先空白等很久再一次给全」
  - EN: "Stream the reply word by word with a blinking caret, so the first words show within 0.15s instead of a blank wait."
- **Don't Confuse With**: `skeleton`: A skeleton shows a shape; streaming shows the real words arriving. | `thinking-disclosure`: Thinking is the work before the answer; streaming is the answer itself.

#### 8.3 Thinking Disclosure（折叠思考过程） `#thinking-disclosure`
- **Symptom Tags**: AI 界面/AI UI, 看着挤/Cramped
- **Meaning**: Folding the model's reasoning into a small "Thought for 4s" row you can open. — *把推理过程折成一行“思考了 4 秒”，想看再展开*
- **Contrast Spec**: ❌ *Full trace* (`reasoning pushes the answer down`) → ✅ *Folded* (`folded into one row`)
- **Flutter UI Audit Checkpoint**: If using reasoning models for AI item valuation/recognition, collapse verbose reasoning into a single expandable '已分析 3 秒' row so extracted item fields appear first.
- **Say to AI (ZH / EN)**:
  - ZH: 「把推理过程折成回答上方的一行“思考了 4 秒”，点击才展开，让答案排在最前面先被看到」
  - EN: "Fold the reasoning into a single "Thought for 4s" row above the answer that opens on click, so the answer leads."
- **Don't Confuse With**: `tool-call-steps`: Tool steps show what the agent did; thinking shows how it reasoned. | `streaming-text`: The answer still streams after the folded thinking.

#### 8.4 Citation Pill（引用标注） `#citation-pill`
- **Symptom Tags**: AI 界面/AI UI, 发飘发脏/Muddy
- **Meaning**: Small numbered markers in the text that link each claim to its source. — *正文里的小编号，把每句话和来源连起来*
- **Contrast Spec**: ❌ *Raw links* (`long URLs in the text`) → ✅ *Citations* (`numbered pills · source card`)
- **Flutter UI Audit Checkpoint**: Applicable if AI provides market price / depreciation estimates with reference sources; render compact source pills rather than raw URLs.
- **Say to AI (ZH / EN)**:
  - ZH: 「把正文里的长网址换成句末的小编号引用，回答下方再放一张带标题和网站名的来源小卡片，方便核对」
  - EN: "Replace raw URLs with numbered citation pills at the end of the claim and a small source card below the reply."
- **Don't Confuse With**: `diff-view`: Both annotate AI text; citations show sources, diffs show changes. | `popover-vs-tooltip`: A source preview is usually a popover on the pill.

#### 8.5 Slash Command（斜杠指令） `#slash-command`
- **Symptom Tags**: AI 界面/AI UI, 常见组件/UI patterns
- **Meaning**: Typing / in an editor to open a menu of actions right where you're writing. — *在编辑器里输入 /，就地弹出操作菜单*
- **Contrast Spec**: ❌ *Menu bar* (`Insert menu ▸ AI ▸ Summarize`) → ✅ *Slash* (`type / at the cursor`)
- **Flutter UI Audit Checkpoint**: Desktop/power-user optional; on mobile AI input, prefer tappable quick-action chips over typing `/`.
- **Say to AI (ZH / EN)**:
  - ZH: 「支持在光标处输入 / 直接弹出总结、翻译、改写菜单，不用再去顶部菜单栏的插入里一层层翻找」
  - EN: "Let people type / at the cursor to open Summarize, Translate and Rewrite right there, not under Insert ▸ AI."
- **Don't Confuse With**: `command-palette`: A palette is global; a slash menu acts at the cursor. | `prompt-composer`: Slash commands also work inside the AI input.

#### 8.6 Diff View（行内对比） `#diff-view`
- **Symptom Tags**: AI 界面/AI UI, 没重点/No focus
- **Meaning**: Showing an AI edit inline: removed words struck in red, added words in green. — *把 AI 的修改标在原文里：删掉的划红线，新加的标绿*
- **Contrast Spec**: ❌ *Side by side* (`two versions to compare by eye`) → ✅ *Inline diff* (`one line, changes marked`)
- **Flutter UI Audit Checkpoint**: Useful when AI Recognition suggests updates to an *existing* item (showing old vs AI-suggested price/category inline with red strike + green addition before applying).
- **Say to AI (ZH / EN)**:
  - ZH: 「把 AI 改写合成一行显示，删掉的词标红划线，新加的词标绿，下面放接受和拒绝两个按钮」
  - EN: "Show the AI rewrite inline in one line: strike removed words in red, tint added words green, with Accept below."
- **Don't Confuse With**: `citation-pill`: Citations explain where text came from; diffs show what changed. | `semantic-color`: Diff red and green are semantic colors, used only for changes.

#### 8.7 Undo Toast（可撤销提示） `#undo-toast`
- **Symptom Tags**: AI 界面/AI UI, 动效生硬/Stiff
- **Meaning**: Doing the action right away and offering Undo, instead of asking "Are you sure?" — *直接执行操作，再给一个撤销，而不是先问“确定吗”*
- **Contrast Spec**: ❌ *Confirm first* (`"Are you sure?" modal`) → ✅ *Undo after* (`archived now · Undo for 5s`)
- **Flutter UI Audit Checkpoint**: HIGH VALUE for Assetly! On reversible actions (Archive item, Mark disposed, Delete tag, Swipe-complete medicine), execute immediately and show a 4–5s `SnackBar` with an `撤销` action instead of blocking every tap with '确定吗?' dialogs.
- **Say to AI (ZH / EN)**:
  - ZH: 「点归档就立刻归档，并弹出一条带撤销按钮的提示停留 5 秒，不要先弹窗问“确定要归档吗”」
  - EN: "Archive the email right away and show a toast with Undo for 5 seconds instead of an "Are you sure?" modal."
- **Don't Confuse With**: `modal-vs-drawer`: Save modals for actions that truly can't be undone. | `press-state`: Both make the interface feel immediate.

#### 8.8 Suggested Prompts（推荐提问） `#suggested-prompts`
- **Symptom Tags**: AI 界面/AI UI, 常见组件/UI patterns
- **Meaning**: A few ready-made prompts shown on an empty chat, so people know what to ask. — *空白对话先给几个现成提问，不用对着输入框发呆*
- **Contrast Spec**: ❌ *Empty* (`a greeting, nothing to tap`) → ✅ *Suggested* (`3 starters to tap`)
- **Flutter UI Audit Checkpoint**: Inside Assetly's AI Recognition sheet when empty, show 3–4 tappable example chips (e.g., '拍一张购物小票', '粘贴京东/淘宝订单文案', '识别药品包装盒') so users know what works immediately.
- **Say to AI (ZH / EN)**:
  - ZH: 「空白对话时，在问候语下方放 3 个推荐提问标签，比如“总结”“规划行程”，点一下就填进输入框」
  - EN: "On an empty chat, show three suggested prompts as chips under the greeting; tapping one fills the input."
- **Don't Confuse With**: `empty-state`: Suggested prompts are the AI version of an empty state. | `prompt-composer`: Tapping a suggestion fills the composer.

#### 8.9 Tool Call Steps（工具调用步骤） `#tool-call-steps`
- **Symptom Tags**: AI 界面/AI UI, 常见组件/UI patterns
- **Meaning**: Showing what an agent is doing as a short list of steps with status. — *把 Agent 正在做的事列成几步，每步带状态*
- **Contrast Spec**: ❌ *Spinner* (`spinner + raw log`) → ✅ *Steps* (`one row per step, with status`)
- **Flutter UI Audit Checkpoint**: During AI image/receipt recognition or WebDAV sync, replace a vague spinner with 2–3 crisp live step rows (`✓ 压缩图片`, `⟳ 提取商品名称与价格`, `○ 匹配分类`) so wait time feels transparent and fast.
- **Say to AI (ZH / EN)**:
  - ZH: 「把转圈和原始日志换成步骤列表，每次工具调用一行，带完成或进行中的状态图标和一句白话说明」
  - EN: "Replace the spinner and raw logs with one row per tool call, each with a status icon and a plain label."
- **Don't Confuse With**: `thinking-disclosure`: Thinking shows reasoning; tool steps show actions. | `streaming-text`: Steps update live, the same way streamed text does.

#### 8.10 Context Chips（上下文标签） `#context-chips`
- **Symptom Tags**: AI 界面/AI UI, 看着挤/Cramped
- **Meaning**: Turning referenced files or snippets into compact removable pills above the prompt so your request stays clean. — *把引用的文件收成输入框上方的可删胶囊，不挤占指令正文*
- **Contrast Spec**: ❌ *Raw paste* (`raw paths clutter the input`) → ✅ *Context chips* (`removable chips · clean prompt`)
- **Flutter UI Audit Checkpoint**: When attaching receipt photos or screenshots in AI Recognition, render removable compact thumbnail/file chips (`receipt.jpg ×`) above the text box instead of raw paths.
- **Say to AI (ZH / EN)**:
  - ZH: 「把引用的文件路径做成紧凑可一键删除的上下文小胶囊（如 header.tsx ×）排在输入框上方，让下面的核心指令保持干净一行」
  - EN: "Display attached files as compact removable context chips (e.g. header.tsx ×) in a neat strip above the prompt text instead of pasting raw file paths inline."
- **Don't Confuse With**: `prompt-composer`: Prompt composer is the expandable input shell; context chips attach structured file references inside it. | `citation-pill`: Citation pills show sources in AI answers; context chips show files you attach to your prompt.

#### 8.11 Approval Gate（人工确认节点） `#approval-gate`
- **Symptom Tags**: AI 界面/AI UI, 没重点/No focus
- **Meaning**: Pausing an AI agent with a structured confirmation card before irreversible or external actions run. — *高危操作前弹出结构化确认卡，由人点确认再让 AI 执行*
- **Contrast Spec**: ❌ *Plain text* (`buried in prose · easy to miss`) → ✅ *Approval gate* (`explicit scope · human sign-off`)
- **Flutter UI Audit Checkpoint**: CRITICAL for AI auto-fill & batch import: never silently overwrite or insert multiple items from AI—present a structured preview card showing extracted fields with explicit `取消` / `确认填入` sign-off.
- **Say to AI (ZH / EN)**:
  - ZH: 「AI 外发或删改等高危动作前，弹出独立结构化确认卡写明影响范围，并配 Reject / Approve 按钮」
  - EN: "Before the agent sends external emails or modifies data, pause with a structured approval card listing the exact impact and clear Reject / Approve buttons."
- **Don't Confuse With**: `tool-call-steps`: Tool call steps narrate read-only progress; an approval gate stops execution until a human explicitly signs off. | `undo-toast`: Undo toast recovers after a reversible action; an approval gate prevents risky external actions before they fire.

#### 8.12 Structured Output（结构化输出） `#structured-output`
- **Symptom Tags**: 没重点/No focus, AI 界面/AI UI
- **Meaning**: Rendering extracted entities as a typed UI card with direct actions instead of chatty filler prose. — *把提取出的日程或数据做成结构化卡片，别吐大段客套废话*
- **Contrast Spec**: ❌ *Chatty prose* (`chatty filler · manual copy-paste`) → ✅ *Structured card* (`typed fields · instant action`)
- **Flutter UI Audit Checkpoint**: Assetly's AI Recognition MUST present results as a clean typed Item Preview Card (Icon, Name, Price in tabular nums, Category chip, Purchase Date + `一键填入` CTA), never chatty prose paragraphs.
- **Say to AI (ZH / EN)**:
  - ZH: 「AI 提取日程、账单等结果时直接渲染成带字段层级与操作按钮的结构化卡片，去掉开头客套废话和散乱长句」
  - EN: "Render extracted events or receipts as a compact typed card with a direct action button instead of chatty prose."
- **Don't Confuse With**: `approval-gate`: Approval gates pause risky actions for human sign-off; structured output turns verbose prose answers into scannable UI objects. | `tool-call-steps`: Tool call steps show how the agent fetched data; structured output formats the final result into a typed card.

#### 8.13 Ghost Text（幽灵补全） `#ghost-text`
- **Symptom Tags**: AI 界面/AI UI, 看着挤/Cramped
- **Meaning**: Previewing AI text completions inline in muted gray after the caret with a quiet Tab hint instead of a blocking popup. — *把 AI 续写以浅灰接在光标后配 Tab 提示，不弹框挡正文*
- **Contrast Spec**: ❌ *Blocking menu* (`popup menu · covers next line`) → ✅ *Ghost text* (`inline ghost text · Tab to accept`)
- **Flutter UI Audit Checkpoint**: Optional enhancement for Item Name / Brand autocomplete inside Add Item forms (inline muted completion suggestion rather than covering the keyboard with heavy popups).
- **Say to AI (ZH / EN)**:
  - ZH: 「AI 预测补全直接以浅灰字同基线接在光标后，末尾挂极轻 Tab 键帽提示采纳，不弹遮挡下文的下拉菜单」
  - EN: "Show inline predictive completions in muted gray after the caret with a quiet Tab cap instead of a blocking popup."
- **Don't Confuse With**: `streaming-text`: Streaming text renders an assistant reply token by token; ghost text proposes an optional inline completion inside the user input. | `combobox`: Combobox filters a discrete menu of choices; ghost text suggests one low-friction continuation right on the active text line.

#### 8.14 Response Versions（生成版本切换） `#response-versions`
- **Symptom Tags**: AI 界面/AI UI, 看着挤/Cramped
- **Meaning**: Keeping regenerated AI drafts inside one message card with a compact ‹ 2/3 › switcher instead of flooding the thread. — *重新生成时用 2/3 在原位翻看版本，不覆盖旧稿也不刷屏*
- **Contrast Spec**: ❌ *Stacked replies* (`stacked duplicates · floods thread`) → ✅ *Version switcher* (`in-place ‹ 2/3 › switcher`)
- **Flutter UI Audit Checkpoint**: If users tap '重新识别' in AI Recognition, let them toggle `‹ 1/2 ›` between recognition attempts in-place instead of losing the first result.
- **Say to AI (ZH / EN)**:
  - ZH: 「AI 重新生成时保留单条回复卡，在底部放 ‹ 2/3 › 紧凑步进器原地对照，别堆叠重复消息」
  - EN: "Keep regenerated AI replies inside one message card with an inline ‹ 2/3 › stepper instead of stacking duplicates."
- **Don't Confuse With**: `undo-toast`: Undo toast reverses a single recent action temporarily; response versions let users browse every generated draft in place. | `structured-output`: Structured output formats one answer as typed UI; response versions organize multiple alternate generations in one slot.

#### 8.15 Voice Input（语音输入波形） `#voice-input`
- **Symptom Tags**: AI 界面/AI UI, 动效生硬/Stiff
- **Meaning**: Confirming live audio capture with reactive monochrome waveform bars, elapsed duration, and clear cancel/send controls. — *用实时律动的单色声波、等宽计时与取消确认键，反馈语音收音状态*
- **Contrast Spec**: ❌ *Static dot* (`static dot · no audio feedback`) → ✅ *Live waveform* (`live waveform · timer · cancel / send`)
- **Flutter UI Audit Checkpoint**: Great future mobile ergonomics upgrade for quick asset entry ('买了一台 MacBook Pro 花了 14999'): reactive monochrome waveform + tabular timer + cancel/confirm.
- **Say to AI (ZH / EN)**:
  - ZH: 「语音输入条别只放静态红点，改成实时律动的单色微声波条，配等宽计时器和清晰的取消、确认按钮」
  - EN: "Replace static Listening dots with reactive monochrome waveform bars, a tabular timer, and clear cancel/send buttons."
- **Don't Confuse With**: `prompt-composer`: A prompt composer expands text input with attachments and actions; voice input transforms that bar into a live reactive dictation state. | `streaming-text`: Streaming text gives live feedback while AI replies; voice input gives live waveform feedback while the user speaks.

#### 8.16 Selection Toolbar（划词操作条） `#selection-toolbar`
- **Symptom Tags**: AI 界面/AI UI, 看着挤/Cramped
- **Meaning**: Floating a compact AI rewrite bar right beside highlighted text instead of cluttering the top with static tools. — *仅在划选文字旁就近浮出紧凑 AI 改写条，省去顶栏常驻工具堆砌*
- **Contrast Spec**: ❌ *Static toolbar* (`static top toolbar · crowds canvas`) → ✅ *Selection bar* (`floats by selection · click Shorten`)
- **Flutter UI Audit Checkpoint**: Low priority for Assetly (document-editor pattern); only relevant if long rich-text notes get inline AI rewrite.
- **Say to AI (ZH / EN)**:
  - ZH: 「去掉文档顶部常驻的臃肿 AI 工具条，改成仅在用户划选文字旁就近浮出精简单色胶囊，点一下原地改写」
  - EN: "Float a compact monochrome AI pill right beside selected text instead of pinning a bulky static toolbar on top."
- **Don't Confuse With**: `floating-bar`: Floating bar handles batch operations on selected list rows at the bottom; selection toolbar floats right by highlighted prose. | `ghost-text`: Ghost text predicts the next words ahead of your cursor; selection toolbar lets you transform existing text you highlight.

---

## Web/CSS 词汇 → Flutter 原生 API 速查对照表

| Topinspo Vocabulary Concept | Web / CSS Idiom | Flutter Native Equivalent |
|---|---|---|
| `tabular-numbers` | `font-variant-numeric: tabular-nums` | `TextStyle(fontFeatures: [FontFeature.tabularFigures()])` |
| `baseline-alignment` | `align-items: baseline` | `Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic)` |
| `concentric-radius` | `calc(outer - padding)` | `BorderRadius.circular((outerRadius - inset).clamp(0, outerRadius))` |
| `hairline-border` | `0.5px solid rgb(0 0 0 / 10%)` | `BorderSide(width: 0.5, color: cs.outlineVariant.withValues(alpha: 0.5))` |
| `edge-fade` | CSS `mask-image: linear-gradient(...)` | `ShaderMask(blendMode: BlendMode.dstOut, shaderCallback: ...)` |
| `sticky-header` | `position: sticky; top: 0` | `SliverAppBar(pinned: true)` / `SliverPersistentHeader` |
| `touch-target` | `min-width/height: 44px` | `ConstrainedBox(constraints: BoxConstraints(minWidth: 48, minHeight: 48))` / `MaterialTapTargetSize.padded` |
| `easing` | `cubic-bezier(0.32, 0.72, 0, 1)` | `const Cubic(0.32, 0.72, 0.0, 1.0)` / `Curves.easeOutCubic` |
| `spring` | `stiffness: 400, damping: 30` | `SpringSimulation(SpringDescription(mass: 1, stiffness: 400, damping: 30), ...)` |
| `shared-element` | View Transitions API | `Hero(tag: 'item-${item.id}', ...)` |
| `press-state` | `:active { transform: scale(0.97) }` | `AnimatedScale(scale: _pressed ? 0.97 : 1.0, duration: 110ms)` + `HapticFeedback.selectionClick()` |
| `scroll-snap` | `scroll-snap-type: x mandatory` | `PageView(viewportFraction: 0.88)` / `PageScrollPhysics` |
| `shader-dev` / `holo` / `ai-lights` | WebGL / Three.js GLSL shader | Flutter `FragmentProgram.fromAsset('shaders/hero.frag')` + `CustomPainter` (Impeller native 60/120fps) |
| `icon-set-generator` | Inline SVG sprite | `flutter_svg` (`SvgPicture.asset('assets/icons/...')`) bundled offline |
| `status-dot` / `tint-and-shade` | `background: rgba(hue, 0.1)` + deep ink | `color.withValues(alpha: isDark ? 0.18 : 0.10)` + `isDark ? cs.primary : shadeInk` |
| `modal-vs-drawer` | Side Drawer / Popover | `showModalBottomSheet(isScrollControlled: true, useSafeArea: true)` |
| `tabs-vs-segmented` | Segmented Control | `SegmentedButton` / `CupertinoSlidingSegmentedControl` |
| `number-ticker` | Per-digit CSS reel | `AnimatedSwitcher` + `FontFeature.tabularFigures()` + vertical `ShaderMask` |
| `undo-toast` | 5s Toast + Undo button | `ScaffoldMessenger.of(context).showSnackBar(SnackBar(action: SnackBarAction(label: '撤销', ...)))` |
| `secret-field` | Masked mono input + inline icons | `TextFormField(obscureText: _hide, style: mono, suffixIcon: Row([eyeBtn, copyBtn]))` |
| `systemOverlayStyle` (Android 红线) | `<meta name="theme-color">` | `AppBarTheme(systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)` |
| `IndexedStack` 省电休眠 (Flutter 专属) | `document.visibilityState` | `TickerMode(enabled: activeTab == 0)` + `AppLifecycleListener` + `RepaintBoundary` |
