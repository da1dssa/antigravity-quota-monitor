<#
.SYNOPSIS
  Generate a dedicated Antigravity family member invite and ready-to-paste AI prompt.
.EXAMPLE
  .\scripts\invite-member.ps1 -Name "Alice" -Email "alice@gmail.com" -Quota 20
  .\scripts\invite-member.ps1 -Name "Bob"
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$Name,

  [string]$Email = '',

  [string]$Quota = '',

  [string]$BoardUrl = '',

  [string]$AdminKey = ''
)

$ErrorActionPreference = 'Stop'

$cliPath = Join-Path $PSScriptRoot '..\packages\cli\bin\agy-family.mjs'
$cliArgs = @($cliPath, 'invite', $Name, '--json')
if ($Email) { $cliArgs += @('--email', $Email) }
if ($Quota) { $cliArgs += @('--quota', $Quota) }
if ($BoardUrl) { $cliArgs += @('--url', $BoardUrl) }
if ($AdminKey) { $cliArgs += @('--admin-key', $AdminKey) }

$raw = & node @cliArgs
if ($LASTEXITCODE -ne 0) {
  throw "agy-family invite failed with exit code $LASTEXITCODE"
}

$res = $raw | ConvertFrom-Json
$joinCmd = $res.joinCommand
$inviteUri = $res.inviteUri
$memberName = if ($res.member.name) { $res.member.name } else { $Name }

Write-Host "=== 已为成员 [$memberName] 生成专属邀请 ===" -ForegroundColor Green
Write-Host "Invite URI: $inviteUri"
Write-Host ""
Write-Host "=== 直接复制下方提示词发给成员，让对方粘贴到 Antigravity 聊天框发送 ===" -ForegroundColor Cyan
Write-Host ""

$prompt = @"
请帮我接入家庭组 Antigravity 额度监控看板，按顺序自动完成以下操作（不要问我多余问题，遇到需要登录授权时直接弹出浏览器窗口让我点同意）：
1. 检查本机 Node.js 版本是否 >= 22.13（如未安装或版本过低请提示或帮我安装）。
2. 执行安装并加入看板命令：
   $joinCmd
3. 如果本机 agy 尚未登录家庭组 Google 账号，或需要同步官方共享额度，请执行 agy-family login 弹出 Google 官方授权登录窗口，让我完成授权。
4. 执行 agy-family sync --refresh-quota 与 agy-family status，确认同步成功并把结果告诉我。
（隐私说明：该工具仅只读上报本地 Token/模型数值统计，绝不上传对话内容、代码、文件路径或 Google 凭据。）
"@

Write-Output $prompt
