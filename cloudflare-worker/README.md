# 物语 Assetly · 微信定时用药推送 Worker

让物语在**彻底关闭 App、国产手机杀后台、甚至手机离线**的情况下，也能到点把服药提醒准时推送到你的微信。

- **工作原理**：每次打开物语、修改用药计划或打卡时，App 自动把有效用药计划与今日打卡状态通过 HTTPS 同步到你自己的 Cloudflare Worker KV；Worker 每分钟运行一次免费 Cron 检查到点药物并推到微信；**已打卡的时段自动跳过，不会重复打扰**。
- **费用**：Cloudflare Workers 免费套餐每日 10 万次请求 + KV 免费额度，个人/家庭使用完全 **\$0 成本**。
- **隐私**：完全部署在你自己的 Cloudflare 账号下，不经过任何第三方中转服务器；同步密钥使用系统安全区加密保存。

---

## 一、选择微信推送通道（任选其一）

| 通道 | 费用与额度 | 怎么在个人微信收消息 |
| --- | --- | --- |
| **企业微信群机器人（推荐）** | 免费、无条数限制、免可信 IP | 免费注册企业微信（无需营业执照）→ 建一个仅自己的群 → 添加群机器人复制 Webhook → 在企业微信后台打开「微工作台 / 微信插件」用个人微信扫码关注，以后个人微信直接收消息 |
| **企业微信自建应用** | 免费、私聊直达个人微信（无需建群） | 在企业微信管理后台「应用管理」创建自建应用，复制 `CorpID`、`AgentId`、`Secret`，同样开启「微信插件」在个人微信接收。*注意*：新版企业微信自建应用校验「企业可信 IP」，因 Cloudflare 出口 IP 动态变化，如遇 `60020` 错误可在配置页填写固定出口 IP 反代地址 |
| **PushPlus 推送加** | 免费版每日 200 条 | 登录 [pushplus.plus](https://www.pushplus.plus/) 微信扫码关注公众号，复制 Token |
| **Server酱 / Server酱³** | 免费版每日 5 条 | 登录 [sct.ftqq.com](https://sct.ftqq.com/) 微信扫码，复制 SendKey |
| **WxPusher** | 免费 | 注册 [wxpusher.zjiecode.com](https://wxpusher.zjiecode.com/) 创建应用并关注，获取 AppToken 和 UID |

---

## 二、部署步骤（任选命令行或网页零命令行）

### 方式 A：命令行一键部署（推荐，约 2 分钟）

> **说明**：`wrangler` 是 **Cloudflare 官方** 开源维护的命令行部署工具（[github.com/cloudflare/workers-sdk](https://github.com/cloudflare/workers-sdk)）。`npx wrangler login` 会打开浏览器跳转到 Cloudflare 官网授权登录你的账号，无需担心第三方工具风险；如果不想装命令行，也可直接用下方「方式 B」在 Cloudflare 网页控制台粘贴代码。

```bash
cd cloudflare-worker

# 1. 登录 Cloudflare
npx wrangler login

# 2. 创建 KV 命名空间，将输出的 id 填入 wrangler.toml 中的 id 字段
npx wrangler kv namespace create ASSETLY_KV

# 3. 设置同步密钥（自己编一个随机密码，稍后填进物语 App）
npx wrangler secret put SYNC_SECRET

# 4. 部署 Worker（会自动启用每分钟 Cron 定时任务）
npx wrangler deploy
```

部署完成后，终端会输出类似地址：
`https://assetly-reminder-push.<你的子域>.workers.dev`

### 方式 B：Cloudflare 网页控制台（零命令行）

1. 登录 [Cloudflare Dashboard](https://dash.cloudflare.com/) → **Workers & Pages** → **KV** → 创建命名空间 `ASSETLY_KV`。
2. 进入 **Workers & Pages** → **Create Worker** → 粘贴 `cloudflare-worker/src/index.js` 全部代码并部署。
3. 在该 Worker 的 **Settings → Bindings** 中绑定 KV：Variable name 填 `ASSETLY_KV`，选择刚才创建的命名空间。
4. 在 **Settings → Variables and Secrets** 中添加 Secret：`SYNC_SECRET`（自定义密码）。
5. 在 **Settings → Trigger Events → Cron Triggers** 中添加：`* * * * *`（每分钟触发）。

---

## 三、在物语 App 中配置

1. 打开物语 → **设置 → 服药提醒 → 微信定时推送（云端兜底）**。
2. 开启「开启微信定时推送」，填入你的 Worker 地址与 `SYNC_SECRET`。
3. 选择微信推送通道并填入对应 Webhook / Token（或者选「仅使用 Worker 环境变量」，把 `WECOM_WEBHOOK` / `PUSHPLUS_TOKEN` / `SERVERCHAN_KEY` 设在 Cloudflare Secrets 里）。
4. 点击 **保存并同步**，再点击 **发送测试微信提醒**，微信秒收即配置成功！
