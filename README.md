# 网络连接监控 (Network Monitor)

Windows 系统托盘工具，实时监控网络连接状态，断连/重连时通过系统声音提醒。

## 功能

- 系统托盘图标显示网络状态（绿色在线 / 红色断线）
- 每 5 秒自动检测网络连通性
- 同时 ping 3 个 DNS 服务器，2/3 通才算在线，避免误报
- 断连时播放 Windows 警告音
- 重连时播放 Windows 提示音
- 后台静默运行，无命令行窗口

## 使用方法

1. 双击 LaunchMonitor.vbs 启动（无窗口）
2. 任务栏右下角出现托盘图标
3. 右键图标可查看状态或退出

### 开机自启

将 LaunchMonitor.vbs 的快捷方式放入启动文件夹：
- 按 Win+R，输入 shell:startup，回车
- 把快捷方式拖进去即可

## 文件说明

| 文件 | 说明 |
|------|------|
| LaunchMonitor.vbs | 静默启动器，双击运行 |
| NetworkMonitor.ps1 | 核心监控脚本 |

## 依赖

- Windows 7/10/11
- PowerShell 3.0+
- 无需安装任何第三方软件
