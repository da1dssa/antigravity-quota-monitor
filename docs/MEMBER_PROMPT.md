# 家庭成员接入提示词（直接发给 Antigravity）

每位成员的邀请码（`agyfam://join?d=...`）由管理员单独生成，以防止陌生人向公开看板写入无效数据。

## 1. 管理员生成成员专属邀请提示词

在项目根目录执行：

```powershell
.\scripts\invite-member.ps1 -Name "成员昵称" -Email "member@gmail.com"
```

（若不限制邮箱绑定，可省略 `-Email` 参数；绑定家庭组 Gmail 后，成员切到个人非家庭账号会自动免计。）

## 2. 成员端 Antigravity 通用提示词模板

将 `<INVITE_URI>` 替换为管理员生成的 `agyfam://join?d=...` 后，直接粘贴到 **Antigravity 桌面端 / IDE / CLI** 对话框发送：

```text
请帮我接入家庭组 Antigravity 额度监控看板，按顺序自动完成以下操作（不要问我多余问题，遇到需要登录授权时直接弹出浏览器窗口让我点同意）：
1. 检查本机 Node.js 版本是否 >= 22.13（如未安装或版本过低请提示或帮我安装）。
2. 执行安装并加入看板命令：
   npm i -g agy-family && agy-family join "<INVITE_URI>"
3. 如果本机 agy 尚未登录家庭组 Google 账号，或需要同步官方共享额度，请执行 agy-family login 弹出 Google 官方授权登录窗口，让我完成授权。
4. 执行 agy-family sync --refresh-quota 与 agy-family status，确认同步成功并把结果告诉我。
（隐私说明：该工具仅只读上报本地 Token/模型数值统计，绝不上传对话内容、代码、文件路径或 Google 凭据。）
```

## 3. 成员日常使用说明

- **自动实时上传**：加入后每轮对话结束自动增量同步到公开监控页面，无需手动操作。
- **随时自查隐私**：在 Antigravity 中输入 `/family audit` 可查看最近一次上报的原始 JSON，确认无任何聊天内容或凭据。
- **手动立即刷新**：在终端或 Antigravity 中运行 `agy-family sync --refresh-quota`。
- **退出与卸载**：随时可运行 `agy-family uninstall` 彻底移除本地 Hook 与配置。
