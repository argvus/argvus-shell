---
title: 小工具
description: 配置可选的系统遥测小部件。
---
`argvus widget-telemetry` 提供了一个可选的辅助 Quickshell 界面，用于显示系统信息。它当前的模块包括 **系统**、**CPU/GPU**、**内存**、**存储**、**进程**、**网络** 和 **快捷方式**。快捷方式模块在状态文件中以键 `keys` 存储。

使用 **控制中心 → 外观 → 小部件遥测** 来启用该界面，并打开或关闭各个模块。禁用某个模块会将该遥测模块从 Quickshell 配置文件中隐藏；它不会卸载软件包或停止其他会话。主开关控制整个遥测界面。

任务栏和遥测组件是由 `argvus-shell.service` 管理的 Quickshell 进程中的独立界面。使用 `argvus-taskbar.service` 和 `argvus-widget-telemetry.service` 分别控制它们。

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

控制器支持：

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

该服务是 `argvus-widget-telemetry.service`，由 `argvus-session` 管理。目前页面上没有单独的每块重置按钮：再次启用该块，或使用提供者支持的状态管理，而不是编辑生成的 Quickshell 输出。

## 透明度和模糊

使用 **控制中心 → 外观 → 小部件遥测** 来配置主开关、遥测会话、透明度和模糊效果。这两种效果都有独立的启用开关和 `0–100%` 值。使用 `+` 和 `-` 以 5% 步长调整，并选择 **[ 应用 ]**；数值仅在确认后应用，并为当前主题存储。
使用 `↑/↓` 在启用行和值行之间切换。按 `Tab` 进入 **操作**，然后激活 **[ 应用 ]**。

当 DRM/sysfs 暴露受支持的 NVIDIA、AMD 或 Intel GPU，并且安装了 `btop` 时，将显示 GPU 温度模块。其值是可以归因于检测到的 GPU 中的最高有效温度；当没有传感器暴露时，它显示 `N/A`。点击它会通过 `argvus tui-terminal` 使用 `taskbar-monitor` 配置文件在 Kitty 中打开仅 GPU 的 btop 面板。按 `q` 或 `Esc` 关闭；本地化底部标签显示 `Press q to close`。btop 1.4.7 支持最多六个 GPU 框。NVIDIA 指标需要 btop GPU 支持和 NVML；AMD 需要 btop GPU 支持和 ROCm SMI；Intel 需要可读的 sysfs 接口。当链接的 hwmon 传感器暴露时，NVIDIA nouveau、AMD 和 Intel 温度才会显示。ARGVUS 不会更改权限或添加特权助手。任务栏包依赖于 btop；制造商提供程序仍为可选。


组/右侧-2 中的可选 AI 代理图标打开 argvus-ai 菜单。它每五秒检查一次，如果助手缺失或没有可用的代理，则隐藏。当 mise 存在时，Claude 可作为可安装选项提供。选择它会打开 ARGVUS 终端，如果当前用户配置中缺失，则安装它，然后将其二进制目录加入进程 PATH 并启动它。不使用任何软件包安装钩子。重新加载工具栏以加载更新的系统配置；用户副本不会被覆盖。

AI 启动器使用 nf-md-robot (U+F06A9) 与 Symbols Nerd Font Mono。外观投影器在组/右侧-2 中保留它，与麦克风和音频控制一起显示。

## 窗口模式选择器

`group/right-2` 中的窗口图标，在实用程序扩展后，会打开一个 GTK 弹出窗口，显示 **平铺窗口（默认）** 和 **浮动窗口**。当前偏好设置会被标记。选择一个选项即可立即应用；按 Esc 或点击外部可关闭弹出窗口。图标会反映有效模式，当应用尚未完成时，会显示待处理/错误样式。弹出窗口会跟随任务栏位置和当前主题。

此设置与 **控制中心 → 桌面与输入 → Hyprland → 窗口 → 模式** 共享。浮动会影响所有显示器和工作区的应用窗口。返回平铺模式会保留最初为浮动的窗口。此选择在登录之间会保持不变。

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## 窗口按钮和应用程序栏

浮动模式会在普通应用窗口中添加一个带有 **最小化**、**最大化 / 还原** 和 **关闭** 的 ARGVUS 标题栏。双击标题栏可切换最大化。在平铺和全屏模式下，额外的装饰会被隐藏。绘制自己控件的应用程序可能会同时显示两个工具栏；统一的 ARGVUS 控件是有意为之。

在浮动窗口模式下，共享 Shell 中的 ARGVUS Dock 会对应用分组并显示固定项。可在控制中心设置位置和可见性。 拖动图标即可重新排序：拖动时其他图标会让出位置。已固定项目的顺序会被保存。未固定的已打开应用也可以彼此重新排序，但该顺序仅在当前会话中有效。Dock 菜单中的 **锁** 会阻止重新排序。

窗口模式图标默认隐藏，可在 Control Center → Appearance → Taskbar → Icons → Optional modules 中启用。

最小化使用保留的 `special:argvus-minimized` 工作区。不要手动使用该工作区。`argvus windows service` 进程在特定于合成器实例的运行时注册表下的 `$XDG_RUNTIME_DIR/argvus` 记录身份、原始工作区/显示器、几何形状、全屏/最大化和固定状态。记录在服务重启或配置重新加载后仍然存在，但不会跨合成器会话。关闭窗口会删除其记录。如果显示器消失，恢复将使用可用的输出。缺失或恢复条失败会阻止新的最小化；恢复失败会保留记录和恢复条。

会话拥有 `argvus-windows.service` 和 `argvus-window-bar.service`。后者托管 Dock；在 Tile 中，只有启用 **在 Tile Windows 中显示** 时才会显示 Dock。hyprbars 插件由 `argvus-hyprland` 打包，为 x86_64 上的 Hyprland 0.57.0 ABI 构建；它未在用户的主目录中编译。更新合成器 ABI 后重新构建该插件。命令：`argvus windows list --json`、`watch --json`、`position top|bottom`、`restore-all` 和 `minimize|restore|activate|maximize|close ADDRESS`。窗口地址来自列表。`position top --persist` 存储/应用偏好设置而无需重新启动主栏。配置和运行时错误详细信息会记录到日志中；可见的操作失败也会显示翻译后的通知。

在 **Spaced + Floating** 模式下，窗口会遵循外部间隙和两个栏位预留的区域。边界包括边框和标题，标题位于同一窗口边框内。通过 ARGVUS 控制最大化时，会用边距填充该区域；恢复时会恢复之前的几何设置，包括服务重启后。全屏仍然占用整个输出区域。浮动窗口可能重叠；铺砖模式中的内部间隙不会将它们分开。

进程列表每秒刷新一次，显示近期 CPU 使用率与常驻内存占比之和最高的五个进程。

`Super + Backspace` 以淡出淡入效果隐藏并显示任务栏；当 ARGVUS Dock 在当前模式下可用时，也会隐藏并显示 Dock。Dock 在浮动窗口模式下始终可用；在 Tile 模式下，只有启用 **在 Tile Windows 中显示** 时才可用。

**ARGVUS Dock** · **Super+Alt+D** · 显示并聚焦 Dock

当 ARGVUS Dock 可用时，**Super+Alt+D** 会显示它并转移键盘焦点。切换到浮动窗口模式时，会重新显示在 Tile 模式下被 **Super+Backspace** 隐藏的 Dock。可见性策略在两种模式下都适用；始终可见会在两种模式下预留屏幕空间。最小化和恢复仍然是浮动窗口模式的功能。

将指针悬停在应用图标上即可查看名称。点击图标以打开或显示应用时，图标会跳动。

### ARGVUS Dock Settings

右键点击程序坞背景即可打开设置，选择屏幕边缘、对齐方式和主题。始终显示模式为图标正常尺寸和内外边距预留空间。放大动画使用额外的表面区域。自动隐藏和重叠隐藏模式不预留空间。重置偏好设置会保留固定应用及其顺序。

行为选项卡中可见性分组的第一项是 **在 Tile Windows 中显示**（`/dock/tile_mode`，默认关闭）。也可以使用 `argvus config set /dock/tile_mode true` 设置，运行时立即生效；恢复默认设置和 `argvus config dock-reset` 会将其关闭。

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

全新安装时，这些应用程序默认固定在程序坞中：

- ARGVUS Launcher
- ARGVUS Files
- Kitty
- Firefox
- ARGVUS Calculator
- ARGVUS Wallpapers
- ARGVUS Focus
- ARGVUS Weather
- ARGVUS Theme Selector
- ARGVUS Layout Mode
- ARGVUS Disk Usage Analyzer
- ARGVUS System Monitor
- ARGVUS Control Center
- ARGVUS Backup

已固定但未安装的应用程序会保持隐藏并保留其位置，安装后即会显示。这些默认值适用于全新安装和新配置文件；现有的程序坞配置不会更改。

Devices、Clipboard 和回收站挂件默认启用，顺序如下，位于应用程序之后。程序坞的默认主题为 **ARGVUS Dark**，并开启放大和启动动画。

`harbor.json`

```json
{
  "version": 1,
  "id": "user-harbor",
  "name": "Harbor",
  "top": "#486579",
  "bottom": "#172933",
  "border": "#829ca8",
  "indicator": "#e3d094",
  "opacity": 0.92,
  "borderWidth": 1
}
```

#### 启动动画

- 弹跳动画 · `true`
- 弹跳高度 · `12` px (4–32)
- 弹跳时长 · `450` ms (150–800)

在程序坞设置的外观中选择 **ARGVUS Dark** 或 **ARGVUS Light**。连续底座位于图标后方，并在放大时随图标行扩展，让两侧图标仍位于底座上。图标完整显示在前景中，指示器显示在底座上。

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

挂件与其打开的窗口共用一个图标。将 **Clipboard**、**Devices** 或 Projects 启用为挂件后，其窗口不会在 Dock 中再添加一个图标：挂件会显示打开窗口的指示器，点击它会激活窗口；若窗口已获得焦点，则将其最小化。窗口未打开时，点击挂件会将其打开。

**回收站**挂件默认启用；可在程序坞设置 → 程序坞小工具中关闭。其图标显示回收站是空的还是满的，并同时统计其他磁盘的回收站。无论挂件的位置或顺序如何，它始终是 Dock 的最后一项（水平 Dock 位于右端，垂直 Dock 位于底部），因此没有上移按钮。点击它会在 ARGVUS Files 中打开回收站；未安装 `argvus-files` 时，则使用默认文件管理器打开。右键菜单提供**打开**、**清空回收站**（回收站为空时禁用）和**程序坞设置**。清空操作始终会要求确认，默认焦点在**取消**上，且会永久删除项目。可选软件包：`gvfs`（回收站状态）和 `argvus-files`（打开回收站）。

在 Control Panel 中，右键点击通知摘要即可将摘要和正文分别复制到剪贴板的不同行中。如果没有正文，则只复制摘要。左键点击仍用于展开或折叠通知。
