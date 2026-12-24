# Antigravity 家庭组额度监控 — 部署与运维文档

本项目基于开源项目 [xy-tuoren/agy-family](https://github.com/xy-tuoren/agy-family)（MIT 协议），在其基础上新增 **`VIEW_ONLY_UI=1` 纯只读公开监控模式**：

- **公开页面仅供查看**：隐藏网页端所有管理后台入口（`家庭组管理`）、邀请指南弹窗、CSV 导出、版本升级弹窗与主号配置跳转，家庭成员打开网址即可直接查看双池周额度剩余、各成员用量排行、24 小时/按日走势与共享周额度历史曲线。
- **前台仅展示周额度（精确到 2 位小数），后台留存各成员 5h 明细**：监控页面全面去除 5h 展示，周剩余百分比精确保留至小数点后两位（如 `93.12%`）；数据库与管理后台（`/api/admin/overview`）仍完整保留各成员独立上报的 5h 与周额度明细供管理员查看。
- **任意成员协同刷新周额度 & 曲线悬停来源**：当主号超过 2 小时未上线时，任意 1 位已绑定邮箱并核验通过的成员同步周额度即可刷新全组周池与历史曲线（含新周期/提前重置）；曲线悬停同时展示更新时间与隐藏中间部分的成员数据来源（`quota_history.source_label` 自动随启动迁移补列）。
- **不拦截任何成员对话**：默认保持仅统计查看模式，不开启超额锁定。
- **Antigravity Max 口径对齐**：支持通过 Tier 1 `customPricing` 导入 `Antigravity Max` 模型费率并在看板展示来源；`period=cycle` 按 Gemini 与 Claude/GPT 各自官方周额度重置时间（`weeklyResetAt - 7d`）分池切割，并分开展示双池周重置倒计时；邮箱脱敏保留前 2 位 + `***` + 后 2 位。
- **零依赖轻量自托管**：直接使用 Node.js 22+ 内置 `node:sqlite`，内存占用低（约 40–60 MB），适合单机 VPS + Caddy/Nginx HTTPS 反代部署。

---

## 一、环境变量说明

在服务器配置 `/etc/agy-family.env`（建议权限 `chmod 600`）：

```env
HOST=127.0.0.1
PORT=8787
DB_PATH=/var/lib/agy-family/agy-family.db
AGY_FAMILY_ADMIN_KEY=<使用 openssl rand -hex 32 生成>
BOARD_TITLE=Antigravity 家庭组额度监控
PUBLIC_BASE_URL=https://<你的公网域名与端口>
TRUST_PROXY=1
VIEW_ONLY_UI=1
DISABLE_UPDATE_CHECK=1
# 如需给公开查看页面加共享密码，可填写 BOARD_VIEW_KEY；留空表示完全公开只读
BOARD_VIEW_KEY=
```

---

## 二、Linux VPS（Node.js 22 + systemd + Caddy）部署步骤

### 1. 安装 Node.js 22 LTS

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs
node -v   # 确认 >= v22.13
```

### 2. 部署源码与数据目录

```bash
sudo mkdir -p /opt/agy-family /var/lib/agy-family
# 将仓库代码放入 /opt/agy-family
```

### 3. 创建 systemd 服务 `/etc/systemd/system/agy-family.service`

```ini
[Unit]
Description=Antigravity Family Quota Monitor (Read-Only Board)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=<your-linux-user>
WorkingDirectory=/opt/agy-family
EnvironmentFile=/etc/agy-family.env
ExecStart=/usr/bin/node /opt/agy-family/packages/server-node/src/server.mjs
Restart=on-failure
RestartSec=3
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
```

启用并启动服务：

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now agy-family
sudo systemctl status agy-family
```

### 4. 配置 Caddy HTTPS 反向代理

如果服务器 443 端口已被其他代理服务占用，可将 Caddy 配置在 `8443`（需放行 `80/tcp` 用于 Let's Encrypt HTTP-01 自动签发证书以及 `8443/tcp` 用于 HTTPS 访问）：

```caddyfile
{
    https_port 8443
    auto_https disable_redirects
    servers {
        # 仅放行 TCP 8443 时禁用 HTTP/3，避免浏览器尝试 UDP QUIC 卡顿
        protocols h1 h2
    }
}

http://agy.<your-ip-dashed>.sslip.io {
    redir https://agy.<your-ip-dashed>.sslip.io:8443{uri} 301
}

agy.<your-ip-dashed>.sslip.io:8443 {
    reverse_proxy 127.0.0.1:8787 {
        header_up Host {host}
    }
}
```

重载 Caddy：

```bash
sudo caddy validate --config /etc/caddy/Caddyfile
sudo systemctl reload caddy
```

---

## 三、管理员本地关联与日常操作

由于公开网页已开启 `VIEW_ONLY_UI=1` 隐藏管理界面，所有成员邀请与主号绑定均通过本地 CLI 完成（安全且不会在公网暴露管理入口）：

1. **关联远端看板（管理员本机执行一次）**：
   ```bash
   node packages/cli/bin/agy-family.mjs host link \
     --url "https://<你的公网域名与端口>" \
     --admin-key "<AGY_FAMILY_ADMIN_KEY>"
   ```
2. **绑定主号共享额度来源（可选，推荐管理员执行一次）**：
   ```bash
   node packages/cli/bin/agy-family.mjs master bind
   node packages/cli/bin/agy-family.mjs login
   node packages/cli/bin/agy-family.mjs master sync
   ```
3. **邀请家庭成员并生成 Antigravity 授权提示词**：
   ```powershell
   .\scripts\invite-member.ps1 -Name "成员昵称" -Email "member@gmail.com"
   ```
   将终端输出的一整段提示词发给成员，让对方粘贴到自己的 Antigravity 聊天框发送即可。
