Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ============================================================
#  网络连接监控 - 系统托盘版
#  断连/重连时通过系统声音提醒
# ============================================================

# --- 生成托盘图标（彩色圆点）---
function New-StatusIcon {
    param([System.Drawing.Color]$Color)
    $bm = New-Object System.Drawing.Bitmap(32, 32)
    $g = [System.Drawing.Graphics]::FromImage($bm)
    $g.SmoothingMode = "HighQuality"
    $brush = New-Object System.Drawing.SolidBrush($Color)
    $g.FillEllipse($brush, 3, 3, 26, 26)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(60, 0, 0, 0), 1.5)
    $g.DrawEllipse($pen, 3, 3, 26, 26)
    $g.Dispose(); $brush.Dispose(); $pen.Dispose()
    $handle = $bm.GetHicon()
    return [System.Drawing.Icon]::FromHandle($handle)
}

# --- Server酱 微信推送（可选）---
function Send-WechatNotification {
    param($Title, $Message)
    if (-not $env:SERVERCHAN_KEY) { return }
    Start-Job -ArgumentList $env:SERVERCHAN_KEY, $Title, $Message -ScriptBlock {
        param($key, $title, $msg)
        try {
            $body = @{ title = $title; desp = $msg } | ConvertTo-Json
            Invoke-RestMethod -Uri "https://sctapi.ftqq.com/$key.send" `
                -Method Post -Body $body -ContentType "application/json" -TimeoutSec 5 | Out-Null
        } catch {}
    } | Out-Null
}

# --- 检测目标（多主机容错）---
$hosts = @("114.114.114.114", "8.8.8.8", "223.5.5.5")
$ping = New-Object System.Net.NetworkInformation.Ping

function Test-Network {
    $ok = 0
    foreach ($h in $script:hosts) {
        try {
            $r = $script:ping.Send($h, 1000)
            if ($r.Status -eq "Success") { $ok++ }
        } catch {}
    }
    return $ok -ge 2   # 至少2/3通才算在线
}

# --- 状态变量 ---
$state = $null      # null=初始, online, offline
$running = $true

# --- 图标 ---
$iconOnline  = New-StatusIcon "LimeGreen"
$iconOffline = New-StatusIcon "Red"

# --- 系统托盘 ---
$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Text = "网络监控 - 检测中..."
$tray.Visible = $true

# --- 右键菜单 ---
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$statusLabel = $menu.Items.Add("状态: 检测中...")
$statusLabel.Enabled = $false
$menu.Items.Add("-") | Out-Null

$exitBtn = $menu.Items.Add("退出")
$exitBtn.Add_Click({ $script:running = $false })

$tray.ContextMenuStrip = $menu

# --- 清理 ---
function Cleanup {
    $tray.Visible = $false
    $tray.Dispose()
    $ping.Dispose()
}

# --- 主循环 ---
try {
    while ($running) {
        $online = Test-Network

        if ($null -eq $state) {
            # 首次检测
            $state = if ($online) { "online" } else { "offline" }
            if ($online) {
                $tray.Icon = $iconOnline
                $tray.Text = "网络监控 - 已连接"
                $statusLabel.Text = "状态: 已连接"
            } else {
                $tray.Icon = $iconOffline
                $tray.Text = "网络监控 - 已断开"
                $statusLabel.Text = "状态: 已断开"
            }
        }
        elseif ($state -eq "online" -and -not $online) {
            # 断连！
            $state = "offline"
            $tray.Icon = $iconOffline
            $tray.Text = "网络监控 - 已断开"
            $statusLabel.Text = "状态: 已断开"
            [System.Media.SystemSounds]::Hand.Play()
            Send-WechatNotification -Title "⚠ 网络已断开" -Message "时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n3个DNS服务器中至少2个无法连通。"
        }
        elseif ($state -eq "offline" -and $online) {
            # 重连！
            $state = "online"
            $tray.Icon = $iconOnline
            $tray.Text = "网络监控 - 已连接"
            $statusLabel.Text = "状态: 已连接"
            [System.Media.SystemSounds]::Asterisk.Play()
            Send-WechatNotification -Title "✅ 网络已恢复" -Message "时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n网络连接已恢复正常。"
        }

        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Seconds 5
    }
}
finally {
    Cleanup
}
