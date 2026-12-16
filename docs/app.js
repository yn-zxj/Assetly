/* ==========================================================================
   Assetly (物语) v1.8.1 — Flagship Launch Interactive Engine
   - Bilingual ZH / EN i18n with URL & localStorage sync
   - Dual Light / Dark theme synced across all 11 real-device screenshot pairs
   - HyperOS / ColorOS horizontal peeking carousel controls
   - ColorOS interactive tabbed studio stage
   - Scroll-driven sticky craft narrative + two-tier scrollspy sub-nav
   - Desktop cursor follower, radial spotlight, magnetic CTA, Hero 3D fan tilt
   - Ambient Silk Light-Field Canvas (auto-pauses offscreen & tab hidden)
   ========================================================================== */

(() => {
  'use strict';

  const REDUCED_MOTION = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const FINE_POINTER = window.matchMedia('(hover: hover) and (pointer: fine)').matches;

  /* ------------------------------------------------------------------------
     1. All 11 Unique Real-Device Captures (Light + Dark pairs)
     ------------------------------------------------------------------------ */
  const SHOTS = [
    { file: '01_home.webp', titleKey: 'shotHome' },           // 0
    { file: '09_stats.webp', titleKey: 'shotStats' },         // 1
    { file: '10_icons.webp', titleKey: 'shotIcons' },         // 2
    { file: '11_reminder_card.webp', titleKey: 'shotCard' },  // 3
    { file: '05_spaces.webp', titleKey: 'shotSpaces' },       // 4
    { file: '02_items.webp', titleKey: 'shotItems' },         // 5
    { file: '03_detail.webp', titleKey: 'shotDetail' },       // 6
    { file: '04_pharmacy.webp', titleKey: 'shotPharmacy' },   // 7
    { file: '08_ai.webp', titleKey: 'shotAi' },               // 8
    { file: '06_theme.webp', titleKey: 'shotTheme' },         // 9
    { file: '07_settings.webp', titleKey: 'shotSettings' },   // 10
    { file: '12_calendar.webp', titleKey: 'shotCalendar' },   // 11
    { file: '13_wechat_push.webp', titleKey: 'shotWechatPush' }, // 12
  ];

  /* ------------------------------------------------------------------------
     2. Bilingual Copy Dictionary (ZH / EN)
     ------------------------------------------------------------------------ */
  const I18N = {
    zh: {
      pageTitle: '物语 Assetly · 本地优先的家庭资产与药箱管理',
      pageDesc: '物语（Assetly）是一款本地优先的 Flutter 应用：管理家庭物品、月度统计、收纳空间与家庭药箱，内置 199 枚自研 3D 图标、Impeller 丝绸光场与真实全局悬浮服药提醒卡片。',
      topDownload: '立即下载',
      themeToggleLabel: '切换浅色与深色主题',
      heroWordmarkPre: '物语',

      subNavHighlights: '亮点抢鲜看',
      subNavInsights: '资产与统计',
      subNavPharmacy: '悬浮提醒与药箱',
      subNavCraft: '图标与智能录入',
      subNavDownload: '下载安装',

      heroTagline: '一气呵成，秩序入微',
      heroSub: '本地优先的家庭物品、月度统计、多级空间与健康药箱管理应用。199 枚自研 3D 图标、Impeller 丝绸光场、全局悬浮服药提醒与 AI 识图，所有数据只存在你自己的手机里。',
      ctaDownload: '下载 Android 安装包',
      ctaSource: '查看开源代码',
      themeLight: '浅色模式',
      themeDark: '深色模式',

      hlEyebrow: '亮点抢鲜看',
      hlTitle: '五大旗舰体验，眼见为实',
      hlSub: '滚动鼠标滚轮即可横向浏览全部真机画面，点击任意卡片支持全帧放大与明暗实时对比。',
      hlScrollHint: '继续向下滚动滚轮横向切换',
      hl1Title: '丝绸光场仪表盘',
      hl1Desc: 'Flutter 原生 Impeller GLSL 着色器勾勒柔和流光，首屏汇集家庭资产总值、日均消耗与分类占比彩带。',
      hl2Title: '完整数据统计页',
      hl2Desc: '专属月度统计视图，清晰呈现各类资产原值占比进度条与跨年度全部月份新增明细。',
      hl3Title: '199 枚自研 3D 图标库',
      hl3Desc: '添加物品时直达全墙 3D 实物图标选择器，覆盖数码、家电、家具与药剂，支持关键词即时检索。',
      hl4Title: '全局悬浮服药提醒卡片',
      hl4Desc: '到点直接在桌面或其他应用顶部弹出实景提醒卡片，支持「稍后提醒」与一键「知道了」确认。',
      hl5Title: '多级空间树与二维码贴纸',
      hl5Desc: '按「家 / 公司 → 房间 → 柜子」逐级管理，一键生成物理二维码收纳贴纸，扫码即看箱内全部物品。',

      insEyebrow: '资产洞察',
      insTitle: '每一笔投入，都算得清清楚楚',
      insSub: '从全屋跨年月度统计表，到单件好物的实时日均摊薄成本，再到多维筛选资产库，帮你真正看懂每一件物品的长期价值。',
      tabStats: '完整数据统计',
      tabDetail: '日均成本透视',
      tabItems: '物品资产库',

      p1Badge: '专属统计视图',
      p1Title: '分类占比与全周期月度明细',
      p1Desc: '点击首页「近 6 个月」即可进入完整数据统计页：按购买日期精准归属月份，支持连续空白月智能折叠展开，各类别资产原值与占比一目了然。',
      p1F1Val: '全部月份',
      p1F1Lbl: '2022 至今完整时间轴',
      p1F2Val: '等宽数字',
      p1F2Lbl: '零抖动对齐，中文紧凑单位',

      p2Badge: '日均成本引擎',
      p2Title: '持有越久，越懂它的价值',
      p2Desc: '自动根据购买日期、实付金额与在役天数计算每日摊薄成本，配合 3 年参考折旧进度条、质保与保质期到期预警及条码记录，理性评估每一件随身好物。',
      p2F1Val: '实时摊薄',
      p2F1Lbl: '价格 ÷ 实际使用天数',
      p2F2Val: '完整档案',
      p2F2Lbl: '质保 · 保质期 · 存放空间',

      p3Badge: '全生命周期管理',
      p3Title: '多维检索与三态流转',
      p3Desc: '支持按名称、条码、型号与空间备注全文检索；清晰区分「服役中」「闲置」与「已处置」状态，顶部汇总在役估值与日均综合消耗。',
      p3F1Val: '毫秒检索',
      p3F1Lbl: '本地 SQLite 即时过滤',
      p3F2Val: '三态清晰',
      p3F2Lbl: '服役中 · 闲置 · 已处置',

      phEyebrow: '健康守护 · 精准提醒引擎',
      phTitle: '到点就弹卡，重要剂量不错过',
      phSub: '打通 Android 精确闹钟、全局悬浮提醒卡片、实况状态栏胶囊与自托管 Cloudflare Worker 微信全场景推送——即使关闭应用，用药、临期、低库存与质保到期提醒也能准点送达。',
      phLeftTitle: '真实全局悬浮提醒卡片',
      phLeftDesc: '到点顶栏自动弹出，清晰显示药品名、服用说明与时间，一键稍后提醒或确认。',
      phRightTitle: '家庭药箱与多时段进度',
      phRightDesc: '今日多时段服药进度环、临期与过期严格分色预警，打卡自动扣减库存。',
      phCalTitle: '服药打卡日历与秒级溯源',
      phCalDesc: '按月纵览打卡频次与消耗总量，精确到秒核对每次记录，支持撤销返还库存与补录。',
      cm1Lbl: '自研统一光影 3D 实物图标',
      cm1Val: '199 枚',
      cm2Lbl: 'Impeller 原生 GLSL 丝绸光场',
      cm2Val: '120 fps',
      cm3Lbl: '数据上传至第三方云端',
      cm3Val: '0 字节',

      craftEyebrow: '流畅美学与进阶能力',
      craftTitle: '滚动细看，每一屏都经得起放大',
      craftSub: '跟随滚轮切换右侧真机画面，探索 3D 图标选择器、AI 拍照识图、明暗多主题系统与本地安全架构。',
      c1Tag: '图标选择器',
      c1Title: '添加物品时，199 枚 3D 图标一屏任选',
      c1Desc: '告别系统裸 Emoji 的塑料割裂感。199 枚自研 3D 实物图标覆盖数码、家电、家居、厨具与药剂，提供「最近使用」、分类筛选与中文搜索，深色模式下自带微亮底托护边。',
      c1Chips: ['199 枚 3D 图标', '分类筛选', '最近使用', '关键词搜索'],
      c2Tag: '智能录入',
      c2Title: 'AI 多模态拍照识图 + 相册扫码',
      c2Desc: '接入任意 OpenAI 兼容视觉模型，拍照或从相册选图即可自动提取名称、分类、条码、有效期与厂商；同时支持条码与药监码极速扫描，API Key 仅存于系统安全区。',
      c2Chips: ['多模态 AI 识图', '相册选图识别', '条码 / 药监码速扫'],
      c3Tag: '主题与外观',
      c3Title: '明暗双色、8 色主题盘与动态光影开关',
      c3Desc: '顶栏实时微缩预览卡片随选随变；支持浅色、深色与跟随系统，全部主题色在暗黑模式下均经 WCAG 2.2 AA 亮度自适应校准，并可独立开关首页动态光影以省电。',
      c3Chips: ['实时预览', 'WCAG AA 暗色校准', '4×2 对称色盘', '光影省电开关'],
      c4Tag: '本地与提醒',
      c4Title: 'SQLite 本地优先 + 多通道提醒中心',
      c4Desc: '数据默认只落在你自己的手机里，飞行模式完整可用；统一管理 WebDAV 备份、双模型 AI 网关、全局悬浮卡片、实况状态栏胶囊与微信定时推送入口。',
      c4Chips: ['SQLite v10', 'WebDAV 同步', '实况状态栏胶囊', '全局悬浮卡片'],
      c5Tag: '微信全场景推送',
      c5Title: '关闭应用也能准点收微信全场景预警',
      c5Desc: '免费自托管 Cloudflare Worker 定时调度，支持企业微信自建应用与群机器人；涵盖定时用药、药品临期、在服低库存、物品保质期与质保到期五大场景，自定义每日汇总时间。',
      c5Chips: ['企业微信自建应用', '5 类全场景预警', '自定义汇总时间', 'Cloudflare 免费托管'],

      bannerTitle: '物语 Assetly v1.8.1',
      bannerDesc: '开源免费、本地优先、零广告零追踪。现在就装进手机，开始整理你的全屋资产与家庭药箱。',
      bannerBtnDl: '下载通用安装包',
      bannerBtnRel: '全部历史版本',

      abi1Name: '通用安装包',
      abi1Desc: 'universal · 不确定设备架构时的首选',
      abi1Tag: '推荐',
      abi2Name: 'arm64-v8a',
      abi2Desc: '现代 64 位 Android 手机 · 安装包更轻巧',
      abi2Tag: '体积更小',
      abi3Name: 'armeabi-v7a',
      abi3Desc: '较旧的 32 位 ARM 设备',
      abi4Name: 'x86_64',
      abi4Desc: 'Android 模拟器与 x86 平板',
      specVerLbl: '当前版本',
      specSysLbl: '支持系统',
      specSysVal: 'Android 7.0+',
      specDbLbl: '存储架构',
      specDbVal: 'Local SQLite v10',
      installTitle: '安装与升级指南',
      installStep1: '选择适合你手机架构的 APK 安装包并下载到本地。',
      installStep2: '在文件管理中打开 APK，按提示允许安装未知来源应用。',
      installStep3: '首次打开默认空库，数据全部安全存储在设备本机。',
      installStep4: '已安装旧版可在「设置 → 检查更新」里一键在线更新。',
      checksumPre: '每个 Release 均附带',
      checksumMid: '，可使用',
      checksumPost: '校验安装包完整性。',
      allReleases: '查看全部版本 →',

      footerCopy: '© 2026 Assetly · MIT License',
      footerSource: '源码仓库',
      footerReleases: '版本发布',
      footerPrd: '产品文档',
      footerCredit: 'Flutter · Impeller GLSL · Lucide Icons · 199 自研 3D 图标',

      shotHome: '首页丝绸光场仪表盘',
      shotStats: '完整数据统计',
      shotIcons: '199 枚 3D 图标选择器',
      shotCard: '全局悬浮服药提醒卡片',
      shotSpaces: '空间与收纳树',
      shotItems: '物品资产库',
      shotDetail: '价值与折旧透视',
      shotPharmacy: '家庭药箱',
      shotAi: '智能拍照与扫码录入',
      shotTheme: '主题与外观',
      shotSettings: '设置与提醒引擎',
      shotCalendar: '服药打卡日历与溯源明细',
      shotWechatPush: '微信全场景定时推送配置',
      lbClose: '关闭',
      lbPrev: '上一张',
      lbNext: '下一张',
      lbFlipTheme: '切换明暗',
    },

    en: {
      pageTitle: 'Assetly · Local-First Home Inventory & Family Pharmacy',
      pageDesc: 'Assetly is a local-first Flutter app for home assets, full monthly analytics, nested storage spaces, and family pharmacy—with 199 custom 3D icons, an Impeller silk shader, and floating dose reminder cards.',
      topDownload: 'Download',
      themeToggleLabel: 'Toggle light and dark theme',
      heroWordmarkPre: '',

      subNavHighlights: 'Highlights',
      subNavInsights: 'Analytics & Value',
      subNavPharmacy: 'Floating Reminders',
      subNavCraft: '3D Icons & AI',
      subNavDownload: 'Download',

      heroTagline: 'Effortless order, crafted to the pixel',
      heroSub: 'A local-first Flutter app for home assets, monthly analytics, storage trees, and family pharmacy—with 199 custom 3D icons, an Impeller silk shader, floating dose reminder cards, and AI vision entry.',
      ctaDownload: 'Download Android APK',
      ctaSource: 'View Source',
      themeLight: 'Light',
      themeDark: 'Dark',

      hlEyebrow: 'Highlights',
      hlTitle: 'Five flagship moments, uncropped',
      hlSub: 'Scroll down with your mouse wheel to glide through real-device captures horizontally—tap any card to zoom in.',
      hlScrollHint: 'Keep scrolling to glide horizontally',
      hl1Title: 'Silk Shader Dashboard',
      hl1Desc: 'Native Flutter Impeller GLSL shader powers fluid ambient silk light behind total valuation, daily burn, and category ribbons.',
      hl2Title: 'Full Monthly Analytics',
      hl2Desc: 'Dedicated statistics view with category valuation bars and a complete multi-year monthly acquisition timeline.',
      hl3Title: '199 Custom 3D Icon Picker',
      hl3Desc: 'Browse a full wall of 199 cohesive 3D object icons right when adding items—searchable by keyword and category.',
      hl4Title: 'Floating Medication Reminder Card',
      hl4Desc: 'Real system-wide overlay card pops cleanly above your launcher or other apps with Snooze and one-tap Confirm.',
      hl5Title: 'Nested Spaces & QR Labels',
      hl5Desc: 'Organize Home / Office down to cabinets and boxes, track room totals, and generate printable QR box stickers.',

      insEyebrow: 'Asset Intelligence',
      insTitle: 'Every purchase, crystal clear',
      insSub: 'Move effortlessly between full monthly analytics, per-item daily cost amortization, and your full-lifecycle inventory vault.',
      tabStats: 'Full Analytics',
      tabDetail: 'Daily Cost View',
      tabItems: 'Asset Vault',

      p1Badge: 'Dedicated Analytics Sheet',
      p1Title: 'Category Breakdown & All-Month Ledger',
      p1Desc: 'Tap "6 Months" on Home to open the dedicated Full Analytics view: every item is attributed by purchase date with smart collapsible empty-month spans and clear category share bars.',
      p1F1Val: 'All Months',
      p1F1Lbl: 'Complete multi-year acquisition ledger',
      p1F2Val: 'Tabular',
      p1F2Lbl: 'Zero-jitter aligned figures',

      p2Badge: 'Daily Cost Engine',
      p2Title: 'See true value over time',
      p2Desc: 'Automatically divides purchase price by actual days in service alongside a 3-year depreciation bar, warranty & shelf-life expiry alerts, location path, and barcode records.',
      p2F1Val: 'Real-Time',
      p2F1Lbl: 'Purchase price ÷ days in service',
      p2F2Val: 'Full Specs',
      p2F2Lbl: 'Warranty · Shelf Life · Location',

      p3Badge: 'Full Lifecycle Vault',
      p3Title: 'Instant Search & Three-State Tracking',
      p3Desc: 'Search locally across names, barcodes, models, and space notes in milliseconds; cleanly separate Active, Idle, and Disposed items with live valuation KPIs.',
      p3F1Val: 'Instant',
      p3F1Lbl: 'Local SQLite full-text filtering',
      p3F2Val: '3 States',
      p3F2Lbl: 'Active · Idle · Disposed',

      phEyebrow: 'Family Health · Precision Reminder Engine',
      phTitle: 'Timely floating cards, zero missed doses',
      phSub: 'Powered by exact Android alarms, floating overlay cards, Android 16 Live Update pills, and self-hosted Cloudflare Worker WeChat push—delivering dose, expiry, low-stock, and warranty alerts even when the app is closed.',
      phLeftTitle: 'Real Floating Overlay Card',
      phLeftDesc: 'Pops cleanly at the top of your screen with medicine name, dosage note, time, Snooze, and Confirm.',
      phRightTitle: 'Family Pharmacy & Multi-Slot Ring',
      phRightDesc: 'Daily multi-slot progress ring, amber-vs-red expiry alerts, and one-tap check-in that auto-deducts stock.',
      phCalTitle: 'Traceable Dose Check-In Calendar',
      phCalDesc: 'Monthly dose frequency and total consumption stats, exact second-level timestamps, undo with stock refund, and historical backfill.',
      cm1Lbl: 'Cohesive custom 3D object icons',
      cm1Val: '199',
      cm2Lbl: 'Native Impeller GLSL silk shader',
      cm2Val: '120 fps',
      cm3Lbl: 'Uploaded to third-party servers',
      cm3Val: '0 bytes',

      craftEyebrow: 'Craft & Power Features',
      craftTitle: 'Scroll deeper into every craft layer',
      craftSub: 'Scroll through four focused screens—the 3D icon wall, AI vision entry, dual-theme system, and local-first settings.',
      c1Tag: 'Icon Picker',
      c1Title: '199 Custom 3D Icons when Adding Items',
      c1Desc: 'Say goodbye to mismatched system emojis. Pick from 199 studio-lit 3D icons across tech, appliances, home, kitchen, and pharmacy—with Recent Picks, category filters, and instant search.',
      c1Chips: ['199 3D Icons', 'Category Filters', 'Recent Picks', 'Instant Search'],
      c2Tag: 'Smart Entry',
      c2Title: 'Multimodal AI Photo & Gallery Barcode Scan',
      c2Desc: 'Plug in any OpenAI-compatible vision model to snap or pick photos and auto-fill item name, category, expiry date, and manufacturer—plus fast barcode & drug-code scanning.',
      c2Chips: ['AI Vision Entry', 'Gallery Photo Scan', 'Barcode & Drug Code'],
      c3Tag: 'Themes',
      c3Title: 'Light & Dark Modes + 8 Adaptive Accents',
      c3Desc: 'Live miniature preview updates instantly across Light, Dark, and System modes. Every swatch is calibrated for WCAG 2.2 AA dark contrast, with a dedicated motion toggle for battery savings.',
      c3Chips: ['Live Preview', 'WCAG AA Dark Contrast', '4×2 Swatch Grid', 'Motion Toggle'],
      c4Tag: 'Local & Alerts',
      c4Title: 'SQLite Local-First + Multi-Channel Alert Hub',
      c4Desc: 'All data stays privately on your device and works offline. Manage WebDAV backup, dual-model AI split, floating overlay cards, Live Update pills, and WeChat scheduled push in one place.',
      c4Chips: ['SQLite v10', 'WebDAV Sync', 'Live Update Pill', 'Floating Overlay'],
      c5Tag: 'WeChat Cloud Push',
      c5Title: 'On-Time WeChat Alerts Even When App Is Closed',
      c5Desc: 'Self-hosted free Cloudflare Worker cron scheduler supporting WeCom Self-Built Apps & Bots—covering timed doses, medicine expiry, low stock, shelf life, and warranty alerts with custom daily digest time.',
      c5Chips: ['WeCom App & Bot', '5 Alert Categories', 'Daily Digest Time', 'Free Cloudflare Worker'],

      bannerTitle: 'Assetly v1.8.1',
      bannerDesc: 'Free, open source, local-first, zero tracking. Install on Android and bring serene order to your home assets and pharmacy.',
      bannerBtnDl: 'Download Universal APK',
      bannerBtnRel: 'All Releases',

      abi1Name: 'Universal APK',
      abi1Desc: 'universal · Best choice if unsure about CPU ABI',
      abi1Tag: 'Recommended',
      abi2Name: 'arm64-v8a',
      abi2Desc: 'Modern 64-bit Android phones · Smaller footprint',
      abi2Tag: 'Smaller',
      abi3Name: 'armeabi-v7a',
      abi3Desc: 'Older 32-bit ARM devices',
      abi4Name: 'x86_64',
      abi4Desc: 'Android emulators & x86 tablets',
      specVerLbl: 'Version',
      specSysLbl: 'Platform',
      specSysVal: 'Android 7.0+',
      specDbLbl: 'Storage',
      specDbVal: 'Local SQLite v10',
      installTitle: 'Installation Guide',
      installStep1: 'Download the APK package matching your Android device architecture.',
      installStep2: 'Open the APK in your file manager and allow unknown apps.',
      installStep3: 'Launches with a clean empty SQLite database on your device.',
      installStep4: 'Already installed? Use Settings → Check Updates for seamless upgrades.',
      checksumPre: 'Every release ships with',
      checksumMid: 'so you can verify integrity via',
      checksumPost: '.',
      allReleases: 'All Releases →',

      footerCopy: '© 2026 Assetly · MIT License',
      footerSource: 'Source',
      footerReleases: 'Releases',
      footerPrd: 'PRD',
      footerCredit: 'Flutter · Impeller GLSL · Lucide Icons · 199 Custom 3D Icons',

      shotHome: 'Silk Shader Home Dashboard',
      shotStats: 'Full Monthly Analytics',
      shotIcons: '199 Custom 3D Icon Picker',
      shotCard: 'Floating Medication Reminder Card',
      shotSpaces: 'Spaces & Storage Tree',
      shotItems: 'Asset Inventory Vault',
      shotDetail: 'Value & Depreciation View',
      shotPharmacy: 'Family Pharmacy',
      shotAi: 'AI Vision & Barcode Entry',
      shotTheme: 'Theme & Appearance',
      shotSettings: 'Settings & Reminder Engine',
      shotCalendar: 'Medication Check-In Calendar',
      shotWechatPush: 'WeChat Scheduled Alerts Setup',
      lbClose: 'Close',
      lbPrev: 'Previous',
      lbNext: 'Next',
      lbFlipTheme: 'Toggle Theme',
    }
  };

  /* ------------------------------------------------------------------------
     3. Language & Theme State Management
     ------------------------------------------------------------------------ */
  const THEME_KEY = 'assetly-site-theme';
  const LANG_KEY = 'assetly-site-lang';
  const root = document.documentElement;

  let currentLang = 'zh';
  let currentTheme = 'light';

  function detectInitialLang() {
    const params = new URLSearchParams(window.location.search);
    const paramLang = params.get('lang');
    if (paramLang === 'en' || paramLang === 'zh') return paramLang;
    const saved = localStorage.getItem(LANG_KEY);
    if (saved === 'en' || saved === 'zh') return saved;
    return (navigator.language || '').toLowerCase().startsWith('zh') ? 'zh' : 'en';
  }

  function detectInitialTheme() {
    const saved = localStorage.getItem(THEME_KEY);
    if (saved === 'light' || saved === 'dark') return saved;
    return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
  }

  function applyTheme(theme, persist = true) {
    currentTheme = theme === 'dark' ? 'dark' : 'light';
    root.setAttribute('data-theme', currentTheme);
    if (persist) localStorage.setItem(THEME_KEY, currentTheme);

    document.querySelectorAll('[data-set-theme]').forEach((btn) => {
      const active = btn.getAttribute('data-set-theme') === currentTheme;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-pressed', String(active));
    });

    const themeMeta = document.querySelector('meta[name="theme-color"]');
    if (themeMeta) {
      themeMeta.setAttribute('content', currentTheme === 'dark' ? '#060908' : '#ffffff');
    }
  }

  function applyLang(lang, persist = true) {
    currentLang = lang === 'en' ? 'en' : 'zh';
    const dict = I18N[currentLang];
    root.setAttribute('lang', currentLang === 'en' ? 'en' : 'zh-CN');
    if (persist) {
      localStorage.setItem(LANG_KEY, currentLang);
      const url = new URL(window.location.href);
      url.searchParams.set('lang', currentLang);
      window.history.replaceState({}, '', url.toString());
    }

    document.title = dict.pageTitle;
    const descMeta = document.querySelector('meta[name="description"]');
    if (descMeta) descMeta.setAttribute('content', dict.pageDesc);

    document.querySelectorAll('[data-i18n]').forEach((el) => {
      const key = el.getAttribute('data-i18n');
      if (dict[key] !== undefined) el.textContent = dict[key];
    });
    document.querySelectorAll('[data-i18n-aria]').forEach((el) => {
      const key = el.getAttribute('data-i18n-aria');
      if (dict[key] !== undefined) el.setAttribute('aria-label', dict[key]);
    });
    document.querySelectorAll('[data-i18n-chips]').forEach((el) => {
      const key = el.getAttribute('data-i18n-chips');
      const items = dict[key];
      if (Array.isArray(items)) el.innerHTML = items.map((t) => `<span>${t}</span>`).join('');
    });
    document.querySelectorAll('[data-set-lang]').forEach((btn) => {
      const active = btn.getAttribute('data-set-lang') === currentLang;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-pressed', String(active));
    });

    updateTourCaption();
    updateLightboxCaption();
  }

  /* ------------------------------------------------------------------------
     4. Sticky Horizontal Scroll Runway (#highlights)
        Desktop: section pins in place while vertical scroll smoothly translates
        all 5 cards horizontally! Arrow buttons also smoothly scroll the runway.
        Mobile/Reduced-Motion: falls back gracefully to native horizontal swipe.
     ------------------------------------------------------------------------ */
  function initCarousel() {
    const runway = document.getElementById('highlights');
    const viewport = document.getElementById('peekViewport');
    const track = document.getElementById('peekTrack');
    const fill = document.getElementById('peekProgressFill');
    const prevBtn = document.getElementById('peekPrev');
    const nextBtn = document.getElementById('peekNext');
    if (!runway || !viewport || !track || !prevBtn || !nextBtn) return;

    let maxTranslate = 0;

    function isPinnedMode() {
      return window.innerWidth > 900 && !REDUCED_MOTION;
    }

    function measure() {
      if (!isPinnedMode()) {
        runway.style.height = '';
        track.style.transform = '';
        maxTranslate = 0;
        syncNativeButtons();
        return;
      }
      maxTranslate = Math.max(0, track.scrollWidth - viewport.clientWidth);
      // Runway height = sticky viewport height + exact horizontal scroll distance
      const stickyH = window.innerHeight - 52;
      runway.style.height = `${Math.round(stickyH + maxTranslate)}px`;
      updatePinnedScroll();
    }

    function updatePinnedScroll() {
      if (!isPinnedMode()) return;
      const rect = runway.getBoundingClientRect();
      const stickyTop = 52;
      const scrollable = Math.max(1, runway.offsetHeight - (window.innerHeight - stickyTop));
      const raw = (stickyTop - rect.top) / scrollable;
      const p = Math.min(1, Math.max(0, raw));
      const tx = p * maxTranslate;
      track.style.transform = `translate3d(${-tx.toFixed(1)}px, 0, 0)`;
      if (fill) {
        const minScale = 0.2;
        fill.style.transform = `scaleX(${(minScale + (1 - minScale) * p).toFixed(4)})`;
      }
      prevBtn.disabled = p <= 0.01;
      nextBtn.disabled = p >= 0.99;
    }

    function syncNativeButtons() {
      prevBtn.disabled = viewport.scrollLeft <= 12;
      nextBtn.disabled = viewport.scrollLeft + viewport.clientWidth >= viewport.scrollWidth - 12;
    }

    const stepSize = () => {
      const card = track.querySelector('.peek-card');
      return card ? card.getBoundingClientRect().width + 24 : 400;
    };

    prevBtn.addEventListener('click', () => {
      if (isPinnedMode()) {
        window.scrollBy({ top: -stepSize(), behavior: 'smooth' });
      } else {
        viewport.scrollBy({ left: -stepSize(), behavior: REDUCED_MOTION ? 'auto' : 'smooth' });
      }
    });
    nextBtn.addEventListener('click', () => {
      if (isPinnedMode()) {
        window.scrollBy({ top: stepSize(), behavior: 'smooth' });
      } else {
        viewport.scrollBy({ left: stepSize(), behavior: REDUCED_MOTION ? 'auto' : 'smooth' });
      }
    });

    let rafPending = false;
    window.addEventListener('scroll', () => {
      if (!isPinnedMode() || rafPending) return;
      rafPending = true;
      requestAnimationFrame(() => {
        rafPending = false;
        updatePinnedScroll();
      });
    }, { passive: true });

    viewport.addEventListener('scroll', () => {
      if (!isPinnedMode()) syncNativeButtons();
    }, { passive: true });
    window.addEventListener('resize', measure, { passive: true });
    window.addEventListener('load', measure);
    measure();
  }

  /* ------------------------------------------------------------------------
     5. ColorOS 17 Interactive Tabbed Studio Stage (#insights)
     ------------------------------------------------------------------------ */
  let activeStageTab = 0;
  const stageToShotIdx = [1, 6, 5]; // 09_stats, 03_detail, 02_items

  function initTabbedStage() {
    const btns = Array.from(document.querySelectorAll('#stagePillTabs button'));
    const slides = Array.from(document.querySelectorAll('#stagePhone .stage-slide'));
    const panels = Array.from(document.querySelectorAll('.tabbed-copy-panel'));

    function setStage(idx) {
      activeStageTab = idx;
      btns.forEach((b, i) => {
        const active = i === idx;
        b.classList.toggle('is-active', active);
        b.setAttribute('aria-selected', String(active));
      });
      slides.forEach((s, i) => s.classList.toggle('is-active', i === idx));
      panels.forEach((p, i) => p.classList.toggle('is-active', i === idx));
    }

    btns.forEach((b, i) => b.addEventListener('click', () => setStage(i)));

    const stagePhone = document.getElementById('stagePhone');
    stagePhone?.addEventListener('click', () => openLightbox(stageToShotIdx[activeStageTab] ?? 1));
    stagePhone?.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        openLightbox(stageToShotIdx[activeStageTab] ?? 1);
      }
    });
  }

  /* ------------------------------------------------------------------------
     6. Scroll-Driven Sticky Craft Narrative (#craft) + Scroll Progress
     ------------------------------------------------------------------------ */
  let activeTourIndex = 0;
  const tourSteps = Array.from(document.querySelectorAll('.tour-step'));
  const tourSlides = Array.from(document.querySelectorAll('.tour-slide'));
  const tourMobileBtns = Array.from(document.querySelectorAll('.tour-mobile-tabs button'));
  const tourCaptionTitle = document.getElementById('tourCaptionTitle');
  const tourCaptionStep = document.getElementById('tourCaptionStep');
  const tourToShotIdx = [2, 8, 9, 10, 12]; // 10_icons, 08_ai, 06_theme, 07_settings, 13_wechat_push

  function updateTourCaption() {
    const dict = I18N[currentLang];
    const key = `c${activeTourIndex + 1}Tag`;
    if (tourCaptionTitle && dict[key]) tourCaptionTitle.textContent = dict[key];
    if (tourCaptionStep) tourCaptionStep.textContent = `0${activeTourIndex + 1} / 0${tourSteps.length}`;
  }

  function setTourIndex(idx) {
    const clamped = Math.max(0, Math.min(tourSteps.length - 1, idx));
    if (clamped === activeTourIndex && tourSteps[clamped]?.classList.contains('is-active')) return;
    activeTourIndex = clamped;
    tourSteps.forEach((el, i) => el.classList.toggle('is-active', i === clamped));
    tourSlides.forEach((el, i) => el.classList.toggle('is-active', i === clamped));
    tourMobileBtns.forEach((el, i) => {
      const active = i === clamped;
      el.classList.toggle('is-active', active);
      el.setAttribute('aria-selected', String(active));
    });
    updateTourCaption();
  }

  function initScrollytelling() {
    tourSteps.forEach((step, idx) => {
      step.addEventListener('click', () => {
        setTourIndex(idx);
        if (window.innerWidth > 920) {
          step.scrollIntoView({ behavior: REDUCED_MOTION ? 'auto' : 'smooth', block: 'center' });
        }
      });
    });
    tourMobileBtns.forEach((btn, idx) => btn.addEventListener('click', () => setTourIndex(idx)));

    const tourTrigger = document.getElementById('tourPhoneTrigger');
    const openTourShot = () => openLightbox(tourToShotIdx[activeTourIndex] ?? 2);
    tourTrigger?.addEventListener('click', openTourShot);
    tourTrigger?.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        openTourShot();
      }
    });

    let ticking = false;
    const onScroll = () => {
      if (ticking) return;
      ticking = true;
      requestAnimationFrame(() => {
        ticking = false;
        const doc = document.documentElement;
        const maxScroll = Math.max(1, doc.scrollHeight - window.innerHeight);
        const progress = Math.min(1, Math.max(0, window.scrollY / maxScroll));
        const bar = document.getElementById('scrollProgress');
        if (bar) bar.style.transform = `scaleX(${progress.toFixed(4)})`;

        if (window.innerWidth > 920 && tourSteps.length) {
          const anchorY = window.innerHeight * 0.45;
          let bestIdx = activeTourIndex;
          let bestDist = Infinity;
          tourSteps.forEach((step, idx) => {
            const r = step.getBoundingClientRect();
            const center = r.top + r.height * 0.5;
            const dist = Math.abs(center - anchorY);
            if (r.bottom > 80 && r.top < window.innerHeight - 80 && dist < bestDist) {
              bestDist = dist;
              bestIdx = idx;
            }
          });
          setTourIndex(bestIdx);
        }
      });
    };
    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();
  }

  /* ------------------------------------------------------------------------
     7. Scroll Reveals + ColorOS Sticky Sub-Nav Scrollspy
     ------------------------------------------------------------------------ */
  function initRevealsAndScrollspy() {
    const targets = document.querySelectorAll('[data-reveal]');
    if (REDUCED_MOTION || !('IntersectionObserver' in window)) {
      targets.forEach((el) => el.classList.add('is-revealed'));
    } else {
      const io = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            if (entry.isIntersecting) {
              entry.target.classList.add('is-revealed');
              io.unobserve(entry.target);
            }
          });
        },
        { threshold: 0.1, rootMargin: '0px 0px -36px 0px' }
      );
      targets.forEach((el) => io.observe(el));
    }

    const navLinks = Array.from(document.querySelectorAll('.sub-nav-inner a[href^="#"]'));
    const sections = navLinks.map((a) => document.querySelector(a.getAttribute('href'))).filter(Boolean);
    if (sections.length && 'IntersectionObserver' in window) {
      const secIo = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            if (entry.isIntersecting) {
              const id = '#' + entry.target.id;
              navLinks.forEach((a) => a.classList.toggle('active', a.getAttribute('href') === id));
            }
          });
        },
        { rootMargin: '-28% 0px -58% 0px' }
      );
      sections.forEach((s) => secIo.observe(s));
    }
  }

  /* ------------------------------------------------------------------------
     8. Cursor Follower, Card Spotlight, Magnetic Buttons & Hero 3D Fan Tilt
     ------------------------------------------------------------------------ */
  function initPointerCraft() {
    if (!FINE_POINTER || REDUCED_MOTION) return;

    const ring = document.createElement('div');
    ring.className = 'cursor-ring';
    const dot = document.createElement('div');
    dot.className = 'cursor-dot';
    document.body.append(ring, dot);

    let mx = window.innerWidth / 2;
    let my = window.innerHeight / 2;
    let rx = mx;
    let ry = my;
    let loopRunning = false;

    const interactiveSel = 'a, button, .tour-step, .peek-media, .fan-phone, .cinema-phone-item, [data-magnetic]';

    function tick() {
      rx += (mx - rx) * 0.16;
      ry += (my - ry) * 0.16;
      ring.style.transform = `translate3d(${rx.toFixed(1)}px, ${ry.toFixed(1)}px, 0)`;
      dot.style.transform = `translate3d(${mx.toFixed(1)}px, ${my.toFixed(1)}px, 0)`;
      if (Math.abs(mx - rx) > 0.25 || Math.abs(my - ry) > 0.25) {
        requestAnimationFrame(tick);
      } else {
        loopRunning = false;
      }
    }

    document.addEventListener('pointermove', (e) => {
      mx = e.clientX;
      my = e.clientY;
      document.body.classList.add('cursor-visible');
      if (!loopRunning) {
        loopRunning = true;
        requestAnimationFrame(tick);
      }
      document.body.classList.toggle('cursor-hover', Boolean(e.target && e.target.closest(interactiveSel)));
    }, { passive: true });
    document.addEventListener('pointerdown', () => document.body.classList.add('cursor-press'));
    document.addEventListener('pointerup', () => document.body.classList.remove('cursor-press'));
    document.addEventListener('pointerleave', () => document.body.classList.remove('cursor-visible'));

    document.querySelectorAll('.spotlight-card').forEach((card) => {
      card.addEventListener('pointermove', (e) => {
        const r = card.getBoundingClientRect();
        card.style.setProperty('--mx', `${(e.clientX - r.left).toFixed(1)}px`);
        card.style.setProperty('--my', `${(e.clientY - r.top).toFixed(1)}px`);
      }, { passive: true });
    });

    document.querySelectorAll('[data-magnetic]').forEach((btn) => {
      btn.addEventListener('pointermove', (e) => {
        const r = btn.getBoundingClientRect();
        const dx = (e.clientX - (r.left + r.width / 2)) * 0.14;
        const dy = (e.clientY - (r.top + r.height / 2)) * 0.16;
        btn.style.transform = `translate3d(${dx.toFixed(1)}px, ${dy.toFixed(1)}px, 0)`;
      }, { passive: true });
      btn.addEventListener('pointerleave', () => { btn.style.transform = ''; });
    });

    const heroStage = document.getElementById('heroStage');
    const heroFan = document.getElementById('heroFan');
    if (heroStage && heroFan) {
      heroStage.addEventListener('pointermove', (e) => {
        const r = heroStage.getBoundingClientRect();
        const nx = (e.clientX - r.left) / r.width - 0.5;
        const ny = (e.clientY - r.top) / r.height - 0.5;
        heroFan.style.transform = `rotateX(${(-ny * 8).toFixed(2)}deg) rotateY(${(nx * 10).toFixed(2)}deg)`;
      }, { passive: true });
      heroStage.addEventListener('pointerleave', () => {
        heroFan.style.transform = 'rotateX(0deg) rotateY(0deg)';
      });
    }
  }

  /* ------------------------------------------------------------------------
     9. Ambient Silk & Star-Streak Canvas (auto-pauses offscreen & tab hide)
     ------------------------------------------------------------------------ */
  function initSilkCanvas() {
    const canvas = document.getElementById('silkCanvas');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    let rafId = 0;
    let isVisible = true;
    const startTime = performance.now();

    function resize() {
      const rect = canvas.getBoundingClientRect();
      const scale = Math.min(window.devicePixelRatio || 1, 1.5) * 0.4;
      canvas.width = Math.max(1, Math.floor(rect.width * scale));
      canvas.height = Math.max(1, Math.floor(rect.height * scale));
    }

    function drawFrame(now) {
      const w = canvas.width;
      const h = canvas.height;
      const t = REDUCED_MOTION ? 0 : (now - startTime) * 0.00042;
      const dark = currentTheme === 'dark';

      ctx.clearRect(0, 0, w, h);

      const orbs = [
        {
          x: w * (0.25 + Math.sin(t * 0.9) * 0.08),
          y: h * (0.28 + Math.cos(t * 0.7) * 0.07),
          r: Math.max(w, h) * 0.46,
          c: dark ? 'rgba(52, 211, 153, 0.18)' : 'rgba(16, 185, 129, 0.12)',
        },
        {
          x: w * (0.76 + Math.cos(t * 0.75) * 0.09),
          y: h * (0.24 + Math.sin(t * 0.65) * 0.07),
          r: Math.max(w, h) * 0.44,
          c: dark ? 'rgba(56, 189, 248, 0.15)' : 'rgba(14, 165, 233, 0.10)',
        },
        {
          x: w * (0.50 + Math.sin(t * 0.55 + 1.1) * 0.10),
          y: h * (0.64 + Math.cos(t * 0.6) * 0.06),
          r: Math.max(w, h) * 0.42,
          c: dark ? 'rgba(16, 185, 129, 0.12)' : 'rgba(9, 130, 87, 0.07)',
        },
      ];

      for (const orb of orbs) {
        const g = ctx.createRadialGradient(orb.x, orb.y, 0, orb.x, orb.y, orb.r);
        g.addColorStop(0, orb.c);
        g.addColorStop(1, 'rgba(0,0,0,0)');
        ctx.fillStyle = g;
        ctx.fillRect(0, 0, w, h);
      }

      if (!REDUCED_MOTION && isVisible && !document.hidden) {
        rafId = requestAnimationFrame(drawFrame);
      } else {
        rafId = 0;
      }
    }

    function syncLoop() {
      if (REDUCED_MOTION) { drawFrame(startTime); return; }
      if (isVisible && !document.hidden && !rafId) {
        rafId = requestAnimationFrame(drawFrame);
      } else if ((!isVisible || document.hidden) && rafId) {
        cancelAnimationFrame(rafId);
        rafId = 0;
      }
    }

    resize();
    window.addEventListener('resize', () => { resize(); drawFrame(performance.now()); }, { passive: true });
    document.addEventListener('visibilitychange', syncLoop);
    if ('IntersectionObserver' in window) {
      new IntersectionObserver((entries) => {
        isVisible = entries[0]?.isIntersecting ?? true;
        syncLoop();
      }, { threshold: 0.02 }).observe(canvas);
    }
    syncLoop();
  }

  /* ------------------------------------------------------------------------
     10. Full-Frame 11-Screen Lightbox
     ------------------------------------------------------------------------ */
  const lightbox = document.getElementById('lightbox');
  const lbLightImg = document.getElementById('lbLightImg');
  const lbDarkImg = document.getElementById('lbDarkImg');
  const lbCaption = document.getElementById('lbCaption');
  let lbIndex = 0;

  function updateLightboxCaption() {
    if (!lbCaption) return;
    const item = SHOTS[lbIndex];
    const title = I18N[currentLang][item.titleKey] || '';
    lbCaption.textContent = `${title} · ${lbIndex + 1}/${SHOTS.length}`;
  }

  function showLightboxAt(idx) {
    lbIndex = (idx + SHOTS.length) % SHOTS.length;
    const item = SHOTS[lbIndex];
    if (lbLightImg) lbLightImg.src = `screenshots/light/${item.file}`;
    if (lbDarkImg) lbDarkImg.src = `screenshots/dark/${item.file}`;
    updateLightboxCaption();
  }

  function openLightbox(idx) {
    if (!lightbox) return;
    showLightboxAt(idx);
    lightbox.classList.add('is-open');
    lightbox.setAttribute('aria-hidden', 'false');
    document.body.style.overflow = 'hidden';
  }

  function closeLightbox() {
    if (!lightbox) return;
    lightbox.classList.remove('is-open');
    lightbox.setAttribute('aria-hidden', 'true');
    document.body.style.overflow = '';
  }

  function initLightbox() {
    document.querySelectorAll('[data-open-shot]').forEach((el) => {
      el.addEventListener('click', () => {
        const idx = Number(el.getAttribute('data-open-shot')) || 0;
        openLightbox(idx);
      });
    });

    document.getElementById('lbPrev')?.addEventListener('click', () => showLightboxAt(lbIndex - 1));
    document.getElementById('lbNext')?.addEventListener('click', () => showLightboxAt(lbIndex + 1));
    document.getElementById('lbClose')?.addEventListener('click', closeLightbox);
    document.getElementById('lbTheme')?.addEventListener('click', () => {
      applyTheme(currentTheme === 'dark' ? 'light' : 'dark');
    });
    lightbox?.addEventListener('click', (e) => { if (e.target === lightbox) closeLightbox(); });
    document.addEventListener('keydown', (e) => {
      if (!lightbox?.classList.contains('is-open')) return;
      if (e.key === 'Escape') closeLightbox();
      else if (e.key === 'ArrowLeft') showLightboxAt(lbIndex - 1);
      else if (e.key === 'ArrowRight') showLightboxAt(lbIndex + 1);
    });
  }

  /* ------------------------------------------------------------------------
     11. Live GitHub Releases Hydration (Fallback: v1.8.1)
     ------------------------------------------------------------------------ */
  function hydrateLatestRelease() {
    fetch('https://api.github.com/repos/yn-zxj/Assetly/releases/latest', {
      headers: { Accept: 'application/vnd.github+json' },
    })
      .then((r) => (r.ok ? r.json() : null))
      .then((data) => {
        if (!data || !Array.isArray(data.assets)) return;
        const tag = data.tag_name || '';
        const apks = data.assets.filter((a) => /\.apk$/i.test(a.name));
        const universal = apks.find((a) => /universal\.apk$/i.test(a.name)) || apks[0];

        if (tag) {
          ['specVersion'].forEach((id) => {
            const el = document.getElementById(id);
            if (el) el.textContent = tag;
          });
        }
        if (universal) {
          ['downloadBtn', 'bannerDlBtn'].forEach((id) => {
            const btn = document.getElementById(id);
            if (btn) {
              btn.href = universal.browser_download_url;
              btn.setAttribute('download', universal.name);
            }
          });
        }
        const patterns = [/universal\.apk$/i, /arm64-v8a\.apk$/i, /armeabi-v7a\.apk$/i, /x86_64\.apk$/i];
        const rows = document.querySelectorAll('#abiList .abi-row');
        patterns.forEach((re, i) => {
          const asset = apks.find((a) => re.test(a.name));
          if (asset && rows[i]) rows[i].href = asset.browser_download_url;
        });
      })
      .catch(() => {});
  }

  /* ------------------------------------------------------------------------
     12. Wire Controls & Boot
     ------------------------------------------------------------------------ */
  document.getElementById('themeToggle')?.addEventListener('click', () => {
    applyTheme(currentTheme === 'dark' ? 'light' : 'dark');
  });
  document.querySelectorAll('[data-set-theme]').forEach((btn) => {
    btn.addEventListener('click', () => applyTheme(btn.getAttribute('data-set-theme')));
  });
  document.querySelectorAll('[data-set-lang]').forEach((btn) => {
    btn.addEventListener('click', () => applyLang(btn.getAttribute('data-set-lang')));
  });

  applyTheme(detectInitialTheme(), false);
  applyLang(detectInitialLang(), false);
  setTourIndex(0);
  initCarousel();
  initTabbedStage();
  initScrollytelling();
  initRevealsAndScrollspy();
  initPointerCraft();
  initSilkCanvas();
  initLightbox();
  hydrateLatestRelease();
})();
