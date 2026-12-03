# Assetly 前端设计规范文档

> **项目名称**: Assetly (家庭物品管家)
> **版本**: 0.3.3
> **许可证**: MIT
> **最后更新**: 2026-06-05

---

## 目录

1. [项目概述](#1-项目概述)
2. [技术栈](#2-技术栈)
3. [项目目录结构](#3-项目目录结构)
4. [设计系统](#4-设计系统)
   - [4.1 色彩体系](#41-色彩体系)
   - [4.2 主题色预设](#42-主题色预设)
   - [4.3 色彩模式](#43-色彩模式)
   - [4.4 字体规范](#44-字体规范)
   - [4.5 圆角规范](#45-圆角规范)
   - [4.6 间距规范](#46-间距规范)
   - [4.7 移动端适配](#47-移动端适配)
5. [路由架构](#5-路由架构)
6. [布局系统](#6-布局系统)
   - [6.1 桌面端布局](#61-桌面端布局)
   - [6.2 移动端布局](#62-移动端布局)
   - [6.3 响应式断点](#63-响应式断点)
7. [状态管理](#7-状态管理)
8. [数据层架构](#8-数据层架构)
   - [8.1 数据库层](#81-数据库层)
   - [8.2 Service 层](#82-service-层)
   - [8.3 Store 层](#83-store-层)
9. [功能模块详细说明](#9-功能模块详细说明)
   - [9.1 仪表盘 (Dashboard)](#91-仪表盘-dashboard)
   - [9.2 物品管理](#92-物品管理)
   - [9.3 分类管理](#93-分类管理)
   - [9.4 位置管理](#94-位置管理)
   - [9.5 药箱管理](#95-药箱管理)
   - [9.6 统计分析](#96-统计分析)
   - [9.7 设置中心](#97-设置中心)
   - [9.8 AI 识别](#98-ai-识别)
   - [9.9 WebDAV 云同步](#99-webdav-云同步)
   - [9.10 运行日志](#910-运行日志)
10. [组件库](#10-组件库)
    - [10.1 共享组件](#101-共享组件)
    - [10.2 图表组件](#102-图表组件)
    - [10.3 业务组件](#103-业务组件)
11. [数据模型](#11-数据模型)
12. [样式编写规范](#12-样式编写规范)
13. [国际化现状](#13-国际化现状)
14. [性能优化策略](#14-性能优化策略)
15. [构建与部署](#15-构建与部署)

---

## 1. 项目概述

Assetly 是一款跨平台家庭资产管理桌面/移动应用，帮助用户记录、分类、追踪和管理家庭中的所有物品。内置药箱模块，支持药品过期提醒和用药提醒功能。

**核心特性**:
- 📦 物品全生命周期管理（服役中 / 已闲置 / 已处置）
- 📂 树形位置管理，支持无限层级嵌套
- 💊 药箱管理，支持 7 种药品类型、用药频率设置、过期预警
- 📊 数据可视化，品类分布饼图、月度消费趋势图
- 🤖 AI 识别，支持文本和图片识别自动填充物品信息
- ☁️ WebDAV 云同步备份
- 🌓 深色模式 / 浅色模式 / 跟随系统
- 🎨 8 种主题色可选
- 💱 5 种货币符号支持

**支持平台**: macOS (Universal)、Windows (x64)、Linux、Android (多架构)

---

## 2. 技术栈

| 类别 | 技术 | 版本 |
|---|---|---|
| **桌面/移动端框架** | Tauri | 2.x |
| **前端框架** | React | 19.1 |
| **开发语言** | TypeScript | 5.8 |
| **样式方案** | Tailwind CSS | 4.2 |
| **构建工具** | Vite | 7.0 |
| **状态管理** | Zustand | 5.0 |
| **路由** | react-router-dom (MemoryRouter) | 7.14 |
| **图表库** | Recharts | 3.8 |
| **图标库** | lucide-react | 1.8 |
| **日期处理** | dayjs | 1.11 |
| **样式工具** | clsx + tailwind-merge + CVA | - |
| **Headless 组件** | @radix-ui/react-slot, @radix-ui/react-tooltip | 1.2 |
| **AI 集成** | @langchain/core, @langchain/openai | 1.1 / 1.4 |
| **后端语言** | Rust | 2021 Edition |
| **本地数据库** | SQLite (via tauri-plugin-sql) | - |
| **包管理器** | pnpm | 10+ |

---

## 3. 项目目录结构

```
assetly/
├── src/                          # 前端源码
│   ├── main.tsx                  # React 入口
│   ├── App.tsx                   # 根组件 (MemoryRouter)
│   ├── index.css                 # 全局样式 & Tailwind 主题
│   ├── lib/
│   │   └── utils.ts              # cn() 样式合并工具
│   ├── assets/                   # 静态资源
│   ├── components/               # 组件
│   │   ├── charts/               # 图表组件
│   │   │   ├── Chart.tsx         # Recharts 封装
│   │   │   ├── AreaChart.tsx     # 面积图
│   │   │   └── PieChart.tsx      # 饼图
│   │   ├── dashboard/            # 仪表盘组件 (待扩展)
│   │   ├── items/                # 物品相关组件
│   │   │   ├── ItemCard.tsx      # 物品卡片
│   │   │   └── LocationPicker.tsx# 位置级联选择器
│   │   ├── layout/               # 布局组件
│   │   │   └── AppShell.tsx      # 主布局壳
│   │   ├── medicine/             # 药品相关组件
│   │   │   ├── ExpiryBadge.tsx   # 过期状态徽章
│   │   │   └── MedicineCard.tsx  # 药品卡片
│   │   └── shared/               # 共享通用组件
│   │       ├── AIRecognizeDialog.tsx
│   │       ├── ConfirmDialog.tsx
│   │       ├── CustomSelect.tsx
│   │       ├── DatePicker.tsx
│   │       ├── EmojiPicker.tsx
│   │       ├── EmptyState.tsx
│   │       ├── SearchBar.tsx
│   │       └── TimePicker.tsx
│   ├── routes/                   # 页面路由组件
│   │   ├── Dashboard.tsx
│   │   ├── ItemList.tsx
│   │   ├── ItemForm.tsx
│   │   ├── ItemDetail.tsx
│   │   ├── Categories.tsx
│   │   ├── Locations.tsx
│   │   ├── MedicineBox.tsx
│   │   ├── MedicineForm.tsx
│   │   ├── Statistics.tsx
│   │   ├── Settings.tsx
│   │   └── Logs.tsx
│   ├── services/                 # 数据服务层
│   │   ├── database.ts           # SQLite 连接 & 迁移
│   │   ├── aiService.ts          # AI 识别服务
│   │   ├── categoryService.ts    # 分类 CRUD
│   │   ├── itemService.ts        # 物品 CRUD
│   │   ├── locationService.ts    # 位置 CRUD
│   │   ├── medicineService.ts    # 药品 CRUD
│   │   ├── statisticsService.ts  # 统计查询
│   │   ├── exportService.ts      # 导入导出
│   │   ├── medicationReminder.ts # 用药提醒定时器
│   │   ├── httpFetch.ts          # HTTP 请求封装
│   │   └── webdavService.ts      # WebDAV 同步
│   ├── stores/                   # Zustand 状态管理
│   │   ├── useSettingsStore.ts
│   │   ├── useItemStore.ts
│   │   ├── useCategoryStore.ts
│   │   ├── useLocationStore.ts
│   │   ├── useMedicineStore.ts
│   │   └── useDashboardStore.ts
│   ├── types/                    # TypeScript 类型定义
│   │   ├── item.ts
│   │   ├── category.ts
│   │   ├── location.ts
│   │   ├── medicine.ts
│   │   └── settings.ts
│   └── utils/                    # 工具函数
│       ├── constants.ts          # 常量定义
│       ├── currencyHelper.ts     # 货币格式化
│       ├── dateHelper.ts         # 日期工具
│       └── logger.ts             # 日志工具
├── src-tauri/                    # Rust 后端
│   ├── tauri.conf.json           # Tauri 配置
│   ├── capabilities/             # 权限声明
│   └── src/
│       ├── main.rs               # 桌面入口
│       └── lib.rs                # Tauri 初始化 & 命令
├── index.html                    # SPA 入口 HTML
├── vite.config.ts                # Vite 配置
├── tsconfig.json                 # TypeScript 配置
├── package.json                  # 项目依赖
└── bump-version.sh               # 版本号更新脚本
```

---

## 4. 设计系统

### 4.1 色彩体系

所有颜色通过 CSS 自定义属性（CSS Custom Properties）定义，位于 `src/index.css`。

#### 功能色

| Token | 浅色模式值 | 深色模式值 | 用途 |
|---|---|---|---|
| `--color-primary` | `#22C55E` | 同左 | 主题强调色（可动态切换） |
| `--color-primary-light` | `#4ADE80` | 同左 | 主色浅变体 |
| `--color-primary-dark` | `#16A34A` | 同左 | 主色深变体 |
| `--color-danger` | `#EF4444` | 同左 | 危险/删除操作（红色） |
| `--color-warning` | `#F59E0B` | 同左 | 警告状态（琥珀色） |
| `--color-info` | `#3B82F6` | 同左 | 信息提示（蓝色） |

#### 中性色

| Token | 浅色模式值 | 深色模式值 | 用途 |
|---|---|---|---|
| `--color-surface` | `#FFFFFF` | `#1E1E1E` | 卡片/面板背景 |
| `--color-background` | `#F5F5F5` | `#121212` | 页面背景 |
| `--color-muted` | `#6B7280` | `#9CA3AF` | 次要文本 |
| `--color-border` | `#E5E7EB` | `#374151` | 边框 |

### 4.2 主题色预设

用户可在设置中选择 8 种预设主题色，定义于 `src/utils/constants.ts` 的 `THEME_PRESETS`：

| 名称 | 色值 | 预览 |
|---|---|---|
| 绿色 (默认) | `#22C55E` | 🟢 |
| 蓝色 | `#3B82F6` | 🔵 |
| 橙色 | `#F97316` | 🟠 |
| 紫色 | `#A855F7` | 🟣 |
| 粉色 | `#EC4899` | 🩷 |
| 红色 | `#EF4444` | 🔴 |
| 青色 | `#14B8A6` | 🩵 |
| 灰色 | `#4B5563` | ⚫ |

主题色通过 `document.documentElement.style.setProperty('--color-primary', color)` 动态应用。

### 4.3 色彩模式

支持三种色彩模式：

| 模式 | 实现方式 |
|---|---|
| **浅色 (light)** | 默认模式，无额外 class |
| **深色 (dark)** | 在 `<html>` 元素上添加 `.dark` class |
| **跟随系统 (system)** | 监听 `prefers-color-scheme` 媒体查询，自动切换 |

深色模式下的样式差异在 `index.css` 中通过 `.dark` 选择器定义。

### 4.4 字体规范

#### 正文字体栈

```css
font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto,
             "Helvetica Neue", Arial, "Noto Sans SC", sans-serif;
```

- 优先使用系统原生字体，保证各平台最佳阅读体验
- 包含 `Noto Sans SC` 以确保中文字体渲染质量

#### 等宽字体栈（用于货币/数字显示）

```css
font-family: "SF Mono", "JetBrains Mono", "Fira Code", ui-monospace, monospace;
```

#### 字体渲染优化

```css
-webkit-font-smoothing: antialiased;
-moz-osx-font-smoothing: grayscale;
```

### 4.5 圆角规范

| 元素类型 | 圆角值 | Tailwind 类名 |
|---|---|---|
| 卡片 (Card) | 20px | `rounded-[20px]` |
| 按钮 (Button) | 12px | `rounded-[12px]` |
| 输入框 (Input) | 10px | `rounded-[10px]` |

> **设计原则**: 使用较大的圆角值营造现代、友好的视觉风格，所有圆角值统一维护，避免硬编码。

### 4.6 间距规范

基于 Tailwind CSS 默认间距体系：

| 场景 | 间距 | Tailwind 类名 |
|---|---|---|
| 卡片内边距 | 16px / 20px | `p-4` / `p-5` |
| 页面内边距（移动端） | 16px | `p-4` |
| 页面内边距（桌面端） | 24px | `md:p-6` |
| 最大内容宽度 (Dashboard) | 1024px | `max-w-5xl` |
| 最大内容宽度 (ItemList) | 1152px | `max-w-6xl` |
| 最大内容宽度 (Settings) | 672px | `max-w-2xl` |

### 4.7 移动端适配

```css
/* 移动端隐藏滚动条 */
@media (max-width: 768px) {
  ::-webkit-scrollbar { display: none; }
}

/* 桌面端自定义薄滚动条 */
::-webkit-scrollbar { width: 6px; }

/* 安全区域适配（刘海屏） */
padding-bottom: env(safe-area-inset-bottom);

/* 禁用过度滚动 */
overscroll-behavior-y: none;
```

---

## 5. 路由架构

使用 `react-router-dom` v7.14 的 `MemoryRouter`（Tauri 应用无真实 URL 栏，不使用 BrowserRouter）。

所有路由嵌套在 `AppShell` 布局组件内。

| 路径 | 组件 | 功能描述 |
|---|---|---|
| `/` | `Dashboard` | 首页仪表盘：统计卡片、快捷操作、图表 |
| `/items` | `ItemList` | 物品列表：搜索、筛选、分类标签 |
| `/items/new` | `ItemForm` | 新建物品表单 |
| `/items/:id` | `ItemDetail` | 物品详情页 |
| `/items/:id/edit` | `ItemForm` | 编辑物品表单 |
| `/categories` | `Categories` | 分类管理（增删改） |
| `/locations` | `Locations` | 位置树管理（无限层级） |
| `/medicine` | `MedicineBox` | 药箱列表（按类型 Tab 切换） |
| `/medicine/new` | `MedicineForm` | 新建药品表单 |
| `/medicine/:id/edit` | `MedicineForm` | 编辑药品表单 |
| `/statistics` | `Statistics` | 统计分析页 |
| `/settings` | `Settings` | 设置中心 |
| `/logs` | `Logs` | 运行日志查看器 |

---

## 6. 布局系统

### 6.1 桌面端布局

- **侧边栏**: 固定左侧，宽度 60px
- **内容区**: 占据剩余空间，支持滚动
- **导航项**: 图标 + 文字标签

### 6.2 移动端布局

- **底部导航栏**: 浮动胶囊样式，仅显示图标
- **内容区**: 全宽，底部留出导航栏空间
- **安全区**: 适配 iPhone 刘海屏和底部 Home 条

### 6.3 响应式断点

| 断点 | 宽度 | 布局方式 |
|---|---|---|
| 移动端 | < 768px | 底部导航栏 + 全宽内容 |
| 桌面端 | ≥ 768px | 左侧边栏 + 内容区 |

检测方式：`AppShell` 组件通过 `window.innerWidth < 768` 判断，并监听 `resize` 事件动态切换。

---

## 7. 状态管理

采用 **Zustand 5.0** 按业务域划分 Store，每个 Store 独立管理状态和异步操作。

### Store 列表

| Store | 文件 | 职责 |
|---|---|---|
| `useSettingsStore` | `stores/useSettingsStore.ts` | 主题色、货币符号、色彩模式、AI 配置、WebDAV 配置。持久化至 SQLite `settings` 表 |
| `useItemStore` | `stores/useItemStore.ts` | 物品列表 + 筛选状态（分类、位置、状态、搜索关键词） |
| `useCategoryStore` | `stores/useCategoryStore.ts` | 分类列表 |
| `useLocationStore` | `stores/useLocationStore.ts` | 位置列表 + 计算属性 `locationTree` |
| `useMedicineStore` | `stores/useMedicineStore.ts` | 药品列表 + `activeTab` 类型筛选 |
| `useDashboardStore` | `stores/useDashboardStore.ts` | 仪表盘统计数据、图表数据、即将过期药品 |

### 数据流模式

```
用户操作 → Store Action → Service 函数 → SQLite 数据库
                                          ↓
                                    Store 更新状态
                                          ↓
                                    React 组件重新渲染
```

- **Store** 负责调用 Service 函数并更新本地状态
- **Service** 负责数据库 CRUD 操作
- 无全局中间件，无 Redux DevTools

---

## 8. 数据层架构

### 8.1 数据库层

**文件**: `src/services/database.ts`

- 使用 `@tauri-apps/plugin-sql` 连接本地 SQLite 数据库 (`assetly.db`)
- **单例模式**: `getDb()` 懒初始化，全局共享一个连接
- **迁移系统**: 自定义 6 版本迁移，通过 `_migrations` 表追踪
- **安全查询**: 所有 SQL 使用参数化查询 (`$1`, `$2`, ...)

### 8.2 Service 层

每个业务域拥有独立的 Service 文件：

| Service | 文件 | 功能 |
|---|---|---|
| `itemService` | `services/itemService.ts` | 物品 CRUD，JOIN 关联分类/位置 |
| `categoryService` | `services/categoryService.ts` | 分类 CRUD |
| `locationService` | `services/locationService.ts` | 位置 CRUD，树形结构，递归路径更新 |
| `medicineService` | `services/medicineService.ts` | 药品 CRUD，1:1 扩展物品表 |
| `statisticsService` | `services/statisticsService.ts` | 仪表盘统计、品类分布、月度消费 |
| `exportService` | `services/exportService.ts` | JSON/CSV 导出，JSON 导入（含校验） |
| `webdavService` | `services/webdavService.ts` | WebDAV 上传/下载/测试连接 |
| `aiService` | `services/aiService.ts` | AI 文本/图片识别（SSE 流式） |

**Service 编码规范**:
1. 导入 `getDb()` 获取数据库连接
2. 导出纯异步函数
3. 使用 `crypto.randomUUID()` 生成 ID
4. 使用参数化 SQL 查询
5. 调用 `logInfo()` / `logError()` 记录结构化日志

### 8.3 Store 层

详见 [状态管理](#7-状态管理) 章节。

---

## 9. 功能模块详细说明

### 9.1 仪表盘 (Dashboard)

**路由**: `/`
**组件**: `routes/Dashboard.tsx`
**Store**: `useDashboardStore`

#### 功能点

| 功能 | 说明 |
|---|---|
| 统计卡片 | 总资产价值、物品总数、药品总数、过期预警数 |
| 快捷操作 | AI 识别、添加物品、添加药品、查看统计 |
| 即将过期药品 | 展示临近过期的药品列表 |
| 正在服用药品 | 展示当前正在服用的药品 |
| 品类分布饼图 | Recharts 环形图展示各分类物品占比 |

#### 数据加载

使用 `Promise.all` 并行加载所有统计数据，减少首屏等待时间。

---

### 9.2 物品管理

**路由**: `/items`、`/items/new`、`/items/:id`、`/items/:id/edit`
**组件**: `ItemList`、`ItemForm`、`ItemDetail`
**Store**: `useItemStore`

#### 功能点

| 功能 | 说明 |
|---|---|
| 物品列表 | 响应式网格布局，支持搜索、状态筛选、分类标签筛选 |
| 物品卡片 | 显示 Emoji 图标、名称、状态徽章、日均成本 |
| 新建/编辑表单 | 完整表单：名称、描述、分类、位置、购买日期、价格、数量、保修期、保质期、图标选择 |
| 物品详情 | 完整信息展示 |
| AI 预填充 | 通过 URL query params 接收 AI 识别结果，自动填充表单 |

#### 物品状态

| 状态值 | 中文标签 | 含义 |
|---|---|---|
| `active` | 服役中 | 正在使用 |
| `archived` | 已闲置 | 暂时不用 |
| `disposed` | 已处置 | 已丢弃/转让 |

#### 物品卡片信息

- Emoji 图标（可自定义）
- 物品名称
- 状态徽章（颜色区分）
- 日均成本计算（价格 ÷ 使用天数）

---

### 9.3 分类管理

**路由**: `/categories`
**组件**: `routes/Categories.tsx`
**Store**: `useCategoryStore`

#### 功能点

| 功能 | 说明 |
|---|---|
| 分类列表 | 展示所有分类，支持增删改 |
| 图标选择 | Emoji 图标选择器 |
| 颜色自定义 | 为每个分类指定颜色 |
| 排序 | 支持自定义排序顺序 |

#### 默认分类（12 个）

| 分类名 | Emoji |
|---|---|
| 电子产品 | 📱 |
| 家具家电 | 🪑 |
| 厨房用品 | 🍳 |
| 衣物鞋帽 | 👔 |
| 日用百货 | 🧴 |
| 食品饮料 | 🍎 |
| 办公用品 | 📎 |
| 运动户外 | ⚽ |
| 美妆护肤 | 💄 |
| 母婴用品 | 🍼 |
| 工具五金 | 🔧 |
| 其他 | 📦 |

---

### 9.4 位置管理

**路由**: `/locations`
**组件**: `routes/Locations.tsx`
**Store**: `useLocationStore`

#### 功能点

| 功能 | 说明 |
|---|---|
| 树形位置管理 | 支持无限层级嵌套 |
| 级联选择器 | `LocationPicker` 组件，逐级展开选择 |
| 完整路径 | 自动维护 `full_path` 字段（如 "客厅 > 电视柜 > 第二层"） |
| 图片支持 | 可为位置添加图片 |
| 排序 | 支持同级排序 |

#### 数据结构

```typescript
interface Location {
  id: string;
  name: string;
  parent_id: string | null;  // null 表示顶级
  full_path: string;
  level: number;
  sort_order: number;
  image_path: string | null;
}
```

---

### 9.5 药箱管理

**路由**: `/medicine`、`/medicine/new`、`/medicine/:id/edit`
**组件**: `MedicineBox`、`MedicineForm`
**Store**: `useMedicineStore`

#### 功能点

| 功能 | 说明 |
|---|---|
| 药品列表 | 按类型 Tab 切换浏览 |
| 过期状态徽章 | 安全 / 警告 / 已过期，颜色区分 |
| 用药提醒 | 60 秒间隔定时检查，触发原生通知 |
| 频率设置 | 每天 / 每N天 / 每周指定日 |
| 时间段设置 | 可配置多个服药时间点 |
| 疗程管理 | 设置开始/结束日期 |

#### 药品类型

| 类型值 | 中文标签 |
|---|---|
| `internal` | 内服 |
| `external` | 外用 |
| `emergency` | 急救 |
| `injection` | 注射 |
| `inhalation` | 吸入 |
| `ophthalmical` | 眼科 |
| `topical` | 外敷 |

#### 频率类型

| 类型值 | 含义 |
|---|---|
| `daily` | 每天 |
| `interval` | 每 N 天 |
| `weekly` | 每周指定日 |

---

### 9.6 统计分析

**路由**: `/statistics`
**组件**: `routes/Statistics.tsx`

#### 功能点

| 功能 | 说明 |
|---|---|
| 品类分布饼图 | 各分类物品数量占比，环形图 + 图例 + 百分比 |
| 月度消费趋势 | 面积图展示每月消费金额变化，渐变填充 |

---

### 9.7 设置中心

**路由**: `/settings`
**组件**: `routes/Settings.tsx`
**Store**: `useSettingsStore`

#### 功能模块

| 模块 | 说明 |
|---|---|
| **外观设置** | 色彩模式切换（浅色/深色/跟随系统）、8 种主题色选择 |
| **货币设置** | 5 种货币符号可选（¥、$、€、£、₩） |
| **数据导出** | 导出为 JSON 或 CSV 文件 |
| **数据导入** | 从 JSON 文件导入（含数据校验） |
| **WebDAV 云同步** | 配置 WebDAV 服务器、测试连接、上传/下载备份 |
| **AI 配置** | 配置 API 地址、密钥、模型名称（支持统一或分别配置文本/视觉模型） |
| **运行日志** | 跳转至日志查看页面 |
| **关于** | 显示应用版本号 |

---

### 9.8 AI 识别

**组件**: `components/shared/AIRecognizeDialog.tsx`
**服务**: `services/aiService.ts`

#### 功能点

| 功能 | 说明 |
|---|---|
| 文本识别 | 输入文字描述，AI 解析为结构化物品信息 |
| 图片识别 | 拍照/选择图片，AI 识别物品并提取信息 |
| 流式输出 | 基于 SSE 的实时流式显示识别进度 |
| 图片压缩 | 最大边长 768px，JPEG 质量 0.8 |
| 结果预填充 | 识别结果自动填充到物品表单 |

#### 技术实现

- 前端通过 Tauri `invoke('ai_chat_stream', ...)` 调用 Rust 后端
- Rust 使用 `reqwest` 的 `bytes_stream()` 实现真正的 SSE 流式传输
- 通过 Tauri `Channel` 传递 `StreamEvent`（Start / Chunk / Error / Done）
- 前端解析 SSE `data:` 行，通过 `onDelta` 回调更新 UI

---

### 9.9 WebDAV 云同步

**服务**: `services/webdavService.ts`

#### 功能点

| 功能 | 说明 |
|---|---|
| 连接测试 | 验证 WebDAV 服务器可达性 |
| 上传备份 | 将本地数据导出为 JSON 并上传至 WebDAV |
| 下载恢复 | 从 WebDAV 下载备份并导入本地 |
| 自动建目录 | 使用 MKCOL 自动创建不存在的父目录 |
| 备份检测 | 比较远程备份时间与本地最后同步时间 |

#### 支持的 WebDAV 方法

- `PROPFIND` - 列出目录/检查资源
- `MKCOL` - 创建目录
- `PUT` - 上传文件
- `GET` - 下载文件
- `HEAD` - 检查资源是否存在

---

### 9.10 运行日志

**路由**: `/logs`
**组件**: `routes/Logs.tsx`
**工具**: `utils/logger.ts`

#### 功能点

| 功能 | 说明 |
|---|---|
| 日志查看 | 实时展示应用运行日志 |
| 级别筛选 | 按日志级别过滤（Info / Warn / Error） |
| 内存缓冲 | 最多保留 500 条日志记录 |
| 文件输出 | 同时写入 `assetly.log` 文件 |

---

## 10. 组件库

### 10.1 共享组件

#### AIRecognizeDialog

**文件**: `src/components/shared/AIRecognizeDialog.tsx`

- 全屏模态框
- 支持文本和图片两种识别模式
- 流式显示识别进度
- 识别结果可直接用于预填充物品表单

#### ConfirmDialog

**文件**: `src/components/shared/ConfirmDialog.tsx`

- 通用确认/取消对话框
- 支持 `danger` 变体（红色按钮用于危险操作）
- 可自定义标题、描述、按钮文字

#### CustomSelect

**文件**: `src/components/shared/CustomSelect.tsx`

- 移动端优先的底部弹出选择器 (Bottom Sheet)
- 使用 Portal 渲染，脱离父组件 DOM
- 支持选项列表滚动

#### DatePicker

**文件**: `src/components/shared/DatePicker.tsx`

- 自定义日历选择器
- 支持日/月/年三种视图切换
- "今天"快捷按钮
- 可限制日期范围

#### EmojiPicker

**文件**: `src/components/shared/EmojiPicker.tsx`

- 约 200 个分类 Emoji
- 网格布局展示
- 用于物品/分类图标选择

#### EmptyState

**文件**: `src/components/shared/EmptyState.tsx`

- 空列表占位组件
- 可配置图标、标题、描述、操作按钮

#### SearchBar

**文件**: `src/components/shared/SearchBar.tsx`

- 搜索输入框
- 带清除按钮
- 可配置 placeholder

#### TimePicker

**文件**: `src/components/shared/TimePicker.tsx`

- 滚轮式时间选择器（仿移动端体验）
- 支持吸附对齐 (snap-to)
- 防抖处理

---

### 10.2 图表组件

#### ChartContainer

**文件**: `src/components/charts/Chart.tsx`

- Recharts 封装组件
- 基于 Context 的图表配置
- 统一的 Tooltip 和 Legend 样式

#### AreaChartComponent

**文件**: `src/components/charts/AreaChart.tsx`

- 月度消费趋势面积图
- 渐变填充效果
- 悬浮提示显示具体数值

#### PieChartComponent

**文件**: `src/components/charts/PieChart.tsx`

- 品类分布环形图 (Donut Chart)
- 图例展示分类名称
- 百分比标签

---

### 10.3 业务组件

#### ItemCard

**文件**: `src/components/items/ItemCard.tsx`

- 物品网格卡片
- 显示 Emoji 图标、名称、状态徽章、日均成本
- 点击跳转详情页

#### LocationPicker

**文件**: `src/components/items/LocationPicker.tsx`

- 级联树形位置选择器
- 逐级展开子节点
- 用于物品表单中的位置字段

#### ExpiryBadge

**文件**: `src/components/medicine/ExpiryBadge.tsx`

- 药品过期状态徽章
- 三种状态：安全（绿色）、警告（黄色）、已过期（红色）
- 显示剩余天数

#### MedicineCard

**文件**: `src/components/medicine/MedicineCard.tsx`

- 药品列表卡片
- 显示药品名称、类型、过期状态、用量信息

#### AppShell

**文件**: `src/components/layout/AppShell.tsx`

- 应用主布局壳
- 桌面端：固定侧边栏 + 内容区
- 移动端：浮动底部导航 + 全宽内容
- 启动时显示加载动画（等待数据库初始化完成）
- 应用主题色至 CSS 变量

---

## 11. 数据模型

### 数据库表结构

#### items 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | TEXT (PK) | UUID 主键 |
| `name` | TEXT | 物品名称 |
| `description` | TEXT | 描述 |
| `category_id` | TEXT (FK) | 关联分类 |
| `location_id` | TEXT (FK) | 关联位置 |
| `purchase_date` | TEXT | 购买日期 |
| `purchase_price` | REAL | 购买价格 |
| `quantity` | INTEGER | 数量 |
| `image_path` | TEXT | 图片路径 |
| `icon` | TEXT | Emoji 图标 |
| `status` | TEXT | 状态：active / archived / disposed |
| `is_medicine` | INTEGER | 是否为药品 (0/1) |
| `warranty_expiry` | TEXT | 保修到期日 |
| `shelf_life_expiry` | TEXT | 保质期到期日 |

#### categories 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | TEXT (PK) | UUID 主键 |
| `name` | TEXT | 分类名称 |
| `icon` | TEXT | Emoji 图标 |
| `color` | TEXT | 颜色值 |
| `sort_order` | INTEGER | 排序序号 |

#### locations 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | TEXT (PK) | UUID 主键 |
| `name` | TEXT | 位置名称 |
| `parent_id` | TEXT (FK) | 父位置 ID (自引用) |
| `full_path` | TEXT | 完整路径（如 "客厅 > 电视柜"） |
| `level` | INTEGER | 层级深度 |
| `sort_order` | INTEGER | 排序序号 |
| `image_path` | TEXT | 位置图片路径 |

#### medicines 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `id` | TEXT (PK) | UUID 主键 |
| `item_id` | TEXT (FK) | 关联物品 (CASCADE 删除) |
| `medicine_type` | TEXT | 药品类型 |
| `expiry_date` | TEXT | 过期日期 |
| `dosage_instructions` | TEXT | 用法用量 |
| `remaining_quantity` | REAL | 剩余数量 |
| `unit` | TEXT | 单位 |
| `manufacturer` | TEXT | 生产厂家 |
| `is_taking` | INTEGER | 是否正在服用 (0/1) |
| `frequency_type` | TEXT | 频率类型：daily / interval / weekly |
| `frequency_days` | INTEGER | 间隔天数 (interval 类型) |
| `week_days` | TEXT | 每周几 (JSON 数组，weekly 类型) |
| `time_slots` | TEXT | 服药时间段 (JSON 数组) |
| `duration_start` | TEXT | 疗程开始日期 |
| `duration_end` | TEXT | 疗程结束日期 |
| `last_reminded` | TEXT | 上次提醒时间 |

#### settings 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `key` | TEXT (PK) | 设置键名 |
| `value` | TEXT | 设置值 (JSON 字符串) |
| `updated_at` | TEXT | 更新时间 |

#### _migrations 表

| 字段 | 类型 | 说明 |
|---|---|---|
| `version` | INTEGER (PK) | 迁移版本号 |
| `applied_at` | TEXT | 应用时间 |

---

## 12. 样式编写规范

### Tailwind CSS 使用规范

1. **使用 `cn()` 工具函数** 合并条件类名：
   ```tsx
   import { cn } from '@/lib/utils';

   <div className={cn(
     'base-class',
     isActive && 'active-class',
     variant === 'danger' && 'danger-class'
   )}>
   ```

2. **避免硬编码颜色值**，使用 CSS 自定义属性：
   ```css
   /* ✅ 推荐 */
   background-color: var(--color-surface);

   /* ❌ 避免 */
   background-color: #ffffff;
   ```

3. **响应式设计** 使用 Tailwind 断点前缀：
   ```tsx
   <div className="p-4 md:p-6">
   ```

4. **深色模式** 使用 `.dark` 选择器或 `dark:` 前缀：
   ```tsx
   <div className="bg-white dark:bg-[#1E1E1E]">
   ```

### 组件样式规范

- 所有组件使用 Tailwind 工具类，不编写独立 CSS 文件
- 使用 `class-variance-authority` (CVA) 定义组件变体
- 使用 `tailwind-merge` 解决类名冲突
- 图标统一使用 `lucide-react`

---

## 13. 国际化现状

**当前状态**: 无国际化框架，全部 UI 文本硬编码为**简体中文**。

所有标签、占位符、错误信息、按钮文字、分类名称、状态标签等均直接写在组件代码或 `constants.ts` 中。

**涉及的常量**:

- `ITEM_STATUS_LABELS` - 物品状态标签
- `MEDICINE_TYPE_LABELS` - 药品类型标签
- `DEFAULT_CATEGORIES` - 默认分类名称
- `THEME_PRESETS` - 主题色名称
- `CURRENCY_OPTIONS` - 货币选项

---

## 14. 性能优化策略

| 策略 | 说明 |
|---|---|
| **懒初始化** | 数据库连接使用 `getDb()` 单例懒加载 |
| **并行加载** | Dashboard 使用 `Promise.all` 并行获取所有统计数据 |
| **SSE 流式传输** | AI 识别使用流式输出，避免长等待 |
| **图片压缩** | 上传前压缩图片至最大 768px，JPEG 质量 0.8 |
| **参数化查询** | 所有 SQL 使用参数化，避免注入并提升查询缓存效率 |
| **虚拟滚动** | 列表页使用响应式网格，减少 DOM 节点 |
| **移动端优化** | 隐藏滚动条、禁用过度滚动、安全区域适配 |
| **日志缓冲** | 内存中最多保留 500 条日志，避免内存泄漏 |

---

## 15. 构建与部署

### 开发命令

```bash
# 安装依赖
pnpm install

# 启动开发服务器 (前端)
pnpm dev

# 启动 Tauri 开发模式 (前端 + Rust 后端)
pnpm tauri dev

# 构建前端
pnpm build

# 构建桌面应用
pnpm tauri build
```

### 构建产物

| 平台 | 产物格式 |
|---|---|
| macOS | `.dmg` (Universal Binary) |
| Windows | `.msi` / `.exe` |
| Linux | `.deb` / `.AppImage` |
| Android | `.apk` (aarch64 / armv7 / i686 / x86_64) |

### 版本管理

使用 `bump-version.sh` 脚本同步更新 `package.json` 和 `src-tauri/tauri.conf.json` 中的版本号。

### CI/CD

GitHub Actions 自动发布流程位于 `.github/workflows/release.yml`。

---

> 📝 **文档维护说明**: 本文档基于项目 v0.3.3 版本编写，随项目迭代应同步更新。
