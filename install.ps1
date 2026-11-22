# ==============================================================================
# Google Antigravity 中文汉化 + Clash 代理一键安装与配置脚本
# Repository: https://github.com/a1113622001/antigravity-proxy-hans
# ==============================================================================

[CmdletBinding()]
param(
    [string]$ProxyPort = "7897",
    [string]$RepoBranch = "main"
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "   Google Antigravity 中文汉化 + Clash 代理 一键配置程序   " -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# 1. 检测本地 Antigravity 安装
$localAppData = [System.Environment]::GetFolderPath('LocalApplicationData')
$antigravityExe = "$localAppData\Programs\antigravity\Antigravity.exe"
$antigravityDir = "$localAppData\Programs\antigravity"

if (!(Test-Path $antigravityExe)) {
    Write-Warning "未在默认路径检测到 Antigravity.exe ($antigravityExe)"
    Write-Warning "若已安装在自定义目录，请在安装完成后手动检查脚本路径。"
} else {
    Write-Host "[✓] 已定位 Antigravity 主程序: $antigravityExe" -ForegroundColor Green
}

# 2. 准备本地配置目录 ~/.antigravity_proxy
$targetDir = Join-Path $HOME ".antigravity_proxy"
if (!(Test-Path $targetDir)) {
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    Write-Host "[✓] 已创建本地配置目录: $targetDir" -ForegroundColor Green
}

# 3. 下载/更新核心启动脚本
$baseUrl = "https://raw.githubusercontent.com/a1113622001/antigravity-proxy-hans/$RepoBranch/scripts"
$filesToDownload = @("Antigravity_Hans_Proxy.vbs", "Antigravity_Proxy.vbs")

foreach ($file in $filesToDownload) {
    $destPath = Join-Path $targetDir $file
    $remoteUrl = "$baseUrl/$file"
    Write-Host "[-] 正在下载启动脚本: $file ..." -NoNewline
    try {
        Invoke-WebRequest -Uri $remoteUrl -OutFile $destPath -UseBasicParsing
        Write-Host " [成功]" -ForegroundColor Green
    } catch {
        Write-Host " [失败: $($_.Exception.Message)]" -ForegroundColor Red
        throw "无法从 GitHub 下载 $file ，请检查网络或稍后重试。"
    }
}

# 4. 检测 antigravity-hans 汉化注入工具
$hansExe1 = "$localAppData\Antigravity-Hans\antigravity-hans.exe"
$hansExe2 = Join-Path $HOME "Downloads\antigravity-hans-windows-amd64.exe"

if ((Test-Path $hansExe1) -or (Test-Path $hansExe2)) {
    Write-Host "[✓] 已检测到 antigravity-hans 汉化程序" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "[提示] 本机暂未检测到 antigravity-hans 汉化注入工具。" -ForegroundColor Yellow
    Write-Host "       请确保已将汉化程序放置于以下任意位置之一：" -ForegroundColor Yellow
    Write-Host "       1) $hansExe1" -ForegroundColor Gray
    Write-Host "       2) $hansExe2" -ForegroundColor Gray
    Write-Host ""
}

# 5. 在桌面创建专属快捷方式「Antigravity 中文代理」
$wsh = New-Object -ComObject WScript.Shell
$desktop = [System.Environment]::GetFolderPath('Desktop')
$shortcutPath = Join-Path $desktop "Antigravity 中文代理.lnk"

$sc = $wsh.CreateShortcut($shortcutPath)
$sc.TargetPath = "C:\Windows\System32\wscript.exe"
$sc.Arguments = "`"$targetDir\Antigravity_Hans_Proxy.vbs`""
$sc.WorkingDirectory = $antigravityDir
if (Test-Path $antigravityExe) {
    $sc.IconLocation = "$antigravityExe,0"
}
$sc.Description = "Antigravity (中文汉化 + Clash $ProxyPort 代理)"
$sc.Save()

Write-Host "[✓] 已成功在桌面创建快捷方式: $shortcutPath" -ForegroundColor Green

# 6. 完成总结
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "                     配置全部完成！                         " -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "• 桌面快捷方式: [Antigravity 中文代理]" -ForegroundColor White
Write-Host "• 默认代理端口: 127.0.0.1:$ProxyPort (支持 Clash / Clash Verge)" -ForegroundColor White
Write-Host "• 启动机制: 静默无黑框运行，自动适配 CDP 调试端口与汉化注入" -ForegroundColor White
Write-Host "• 更多分流扩展脚本请访问: https://github.com/a1113622001/antigravity-proxy-hans" -ForegroundColor Cyan
Write-Host ""
