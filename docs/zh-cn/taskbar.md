---
title: 任务栏
description: 使用 ARGVUS Quickshell 任务栏。
---

将指针悬停在任务栏项目上可查看详细信息。日期仅在今天有日程时显示提示，时间显示 ARGVUS Clock 的闹钟与计时器。点击仍执行原有操作。

任务栏和遥测组件是由 `argvus-shell.service` 管理的 Quickshell 进程中的独立界面。使用 `argvus-taskbar.service` 和 `argvus-widget-telemetry.service` 分别控制它们。

它传递工作区信息、聚焦窗口状态、时钟和日历访问、网络、蓝牙、音频/媒体、通知、存储、录制、保持唤醒以及电源/会话操作。具体的状态模块可能会受到已安装的提供程序和硬件的影响。

最左边的图标会打开 `argvus launcher`。默认情况下它是禁用的。启用后，它会遵循当前主题：主题构建会以主题的高亮颜色渲染它（`taskbar/menu.svg`，来自此软件包的 `taskbar-menu` 模板），而内置的 ARGVUS Dark/ARGVUS Light 主题则使用 `menu-default-dark.svg`/`menu-default-light.svg`（均由 `argvus-branding` 提供）。使用 **控制中心 → 外观 → 任务栏 → 图标 → 启动器** 来启用/禁用它，或选择自定义图标图片，自定义图标会覆盖主题图标。

任务栏不是控制面板。任务栏用于显示持久桌面状态和状态信息；控制面板是可扩展的快速操作界面。日历和可移动设备弹出窗口是伴随应用/界面，而不是独立的任务栏。

点击 **内存** 或 **CPU** 会在主题 ARGVUS 显示器面板中打开 `btop`，其中包含 `ARGVUS` 页眉和 `Esc Close` 页脚。底部的 Kitty 选项卡显示本地化的 `Press q to close` 提示。按下 `q` 或 `Esc` 来关闭。CPU 温度模块会打开按芯片分组的实时 `argvus sensors` 概览。当支持的 GPU 和 `btop` 可用时，会显示 GPU 温度模块；它显示可归属的最高 GPU 温度或 `N/A`，点击它会在相同主题框架中打开仅 GPU 的 btop 面板。btop 支持最多六个 GPU 框。NVIDIA 指标需要其 GPU 支持和 NVML，AMD 指标需要 ROCm SMI，Intel 指标需要可读取的 sysfs 接口。只有当系统暴露与该设备相关的读数时，才显示 GPU 温度；btop 1.4.7 不提供 Intel 温度。当 btop 因支持或提供者问题无法渲染 GPU 框时 缺失时，ARGVUS 面板报告指标不可用。ARGVUS 不会更改系统权限。

**监视器窗口标题**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## 位置和间距

默认位置是在停靠模式下的顶部边缘。控制中心在 **外观 → 任务栏 → 位置** 和 **间距** 下显示任务栏位置和任务栏/外壳边距，在 **外观 → 任务栏 → 图标** 下显示实用程序组。布局状态存储独立的顶部、左侧、右侧和底部边距。粘性模式将底部边距默认设置为 `2` 并保持任务栏靠近边缘；间距模式使用默认的 `18` 单位外壳边距。

任务栏边距、窗口外间隙和面板几何相关但不同。更改一个不会重写其他所有值。如果任务栏在视觉上与窗口脱离，请同时检查模式、任务栏边距和窗口间距；参见 [Windows and layout](/docs/argvus-hyprland/windows-and-layout/)。

任务栏位置控制当前可选择 **顶部** 或 **底部**。四个独立的边距控制任务栏与每个屏幕边缘的距离。实用程序组可以使用 **自动** 或 **始终展开** 的行为。模块的可用性仍然取决于已安装的提供程序和硬件，因此通过更改任务栏间距不会创建缺失的蓝牙、亮度或存储指示器。

**高度** 将任务栏高度设置为 24（默认）、28、32 或 36 像素。**边框** 可以打开或关闭任务栏边框，并将其厚度设置为 1、2 或 3 像素。此厚度适用于任务栏窗口、`right-0`、`right-1`、`focus` 和 `right-2` 组，以及 MPRIS 播放器边框。当前工作区在矩形背景上以反色显示。工具提示采用当前主题的颜色和字体。关闭边框后，这些边框将显示为 `0px`。在 **控制中心 → 外观 → 任务栏** 中，这些都是草稿状态，直到选择 **[ 应用 ]**。**控制中心 → 外观 → 任务栏 → 图标 → 可选模块** 控制可选状态和操作模块的可见性。工作区、焦点窗口标题、设置和电源保持可用。**工作区显示** 可选择工作区标签（默认）或应用程序图标。MPRIS 播放器在其工具提示中显示播放曲目详情；播放器不再使用连续的颜色脉冲。

## 透明度和模糊

使用 **控制中心 → 外观 → 任务栏** 来配置实用图标、透明度和模糊。透明度和模糊各有一个启用开关和 `0–100%` 值。使用 `+` 和 `-` 以 5% 步长更改值；更改为草稿状态，直到选择 **[ 应用 ]**。新主题默认同时启用两个效果，值为 `50%`。使用 `↑/↓` 在启用行和数值行之间切换。按 `Tab` 进入 **操作**，然后激活 **[ 应用 ]**。

## 配置和覆盖

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## 窗口与面板

任务栏是与控制面板和可选遥测小部件并列的一个外壳界面。Hyprland 根据活动布局状态排列窗口，而这些界面有它们自己的锚点和边距。`SUPER + SHIFT + Space` 在平铺和浮动布局之间切换被聚焦的窗口。

## 时钟与焦点

时间模块 (`clock#time`) 打开或隐藏 ARGVUS 时钟弹出窗口，并传递其根点击坐标，以便可以与所点击的任务栏和显示器对齐。焦点指示器在网络/性能组 ( `focus` `right-1`) 和日期/时间 (`right-0`) 之间有自己的 focus 组。它运行 `argvus focus status --taskbar --follow` 而无需加载 GTK：空闲时显示计时器图标，在焦点或休息阶段则添加剩余的 `MM:SS`；其颜色表示阶段和暂停状态。将指针悬停在指示器上会打开内嵌的 Focus Morphing 面板。指针离开指示器和面板五秒后面板关闭；点击指示器仍可切换面板。两者弹出窗口也可以通过 **Esc** 键或点击窗口外部关闭。

## 重新加载

主服务是 `argvus-taskbar.service`。当文档化的配置更改需要手动重新加载时，请使用会话控制器：

```sh
argvus sessionctl restart taskbar
```
日历和可移动存储弹出窗口使用 ARGVUS Quickshell 构建提供的不可变根坐标契约来识别显示器。日历遵循实际的水平任务栏表面：无论点击日期模块的哪里，它都会在顶部栏下方 4 个像素或底部栏上方 4 个像素处打开；日期模块用于打开日历。请勿编辑生成的运行时配置以进行持久更改；请使用控制中心或文档中记录的 路径。

实用程序在悬停模式下会折叠为展开器，并在指针进入时显示已启用的控件。系统托盘可见性控制后台应用图标；空托盘没有可见的图标。工作区图标展示打开窗口的应用图标以及工作区标签。

## 项目工作区

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

**更新状态**模块在“实用工具”和“网络/性能”之间有自己的分组，并显示可用的软件包更新数量。它在启动时以及每小时使用`checkupdates`（来自`pacman-contrib`）检查官方仓库，但不会升级软件包。**检查AUR**默认关闭；启用后，它会使用`paru`或`yay`进行检查。启动时，模块会显示保存在`$XDG_CACHE_HOME/argvus/taskbar/update-status/`（通常为`~/.cache/argvus/taskbar/update-status/`）中的上次已知结果，而不是在网络未就绪时显示红色的`0?`；自那时以来已升级或删除的软件包不会被计入。每次成功检查都会更新已保存的结果。如果检查失败且存在已保存的结果，数量保持正常颜色，工具提示会在该来源旁显示失败信息，并在30秒后重新检查。工具提示会区分来源并报告失败。红色的`?`表示总数不完整，仅当某个来源失败且没有已保存结果，或**检查AUR**已启用且未安装`paru`或`yay`时才会出现。点击该模块可在“软件包”中打开官方更新。在**图标 → 可选模块**下配置两个选项，并应用任务栏草稿。该模块默认启用。

Control Center 中的软件包操作结束后（包括官方仓库和 AUR 升级），任务栏会自动检查剩余更新，无需重启。失败后也会检查，因为部分软件包可能已发生变化。每小时检查仍然启用，用于检测 Control Center 之外的操作。

### 按显示器切换工作区

上一个/下一个仅循环切换焦点显示器上已有的工作区：先按数字排序，再按原始名称排列命名工作区和项目。任务栏滚动使用指针所在的显示器。特殊工作区不参与循环，打开时暂停切换。数字快捷键保留全局 ID。显示器分配仍保存在 `/displays/workspaces`。

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

剪贴板默认启用，可从任务栏的实用工具组打开。若要停止记录文本和图像，请在 Control Center → Appearance → Taskbar → Icons → Optional modules 中取消勾选该选项并选择 Apply。图标会隐藏，重新启用前无法打开历史记录。已保存的条目会保留。

仅当播放器标明来源为 Spotify 时才显示浏览器播放内容。悬停提示没有边框。右键单击播放器可激活其窗口，包括位于其他工作区的窗口；若没有与播放器匹配的窗口，则执行原有操作。

检查失败时，任务栏会在 30 秒后重试。

单击任务栏上的剪贴板或 AI 智能体图标可打开面板，再次单击同一图标可关闭面板。

当焦点窗口属于任务栏中显示的播放器时，窗口标题会被隐藏，以避免重复。对于浏览器播放，仅当标题能识别当前曲目时才隐藏。

左键单击托盘图标可激活应用并聚焦其对应窗口，即使窗口位于其他工作区。右键单击可打开可用的应用菜单；中键和滚轮保留应用原有操作。

通知指示器通过 `argvus notifications taskbar --follow` 跟踪 Dunst 的勿扰模式。无法监听事件时，任务栏每两秒运行一次原有的状态查询命令。

录制指示器通过 `argvus capture video status --taskbar --follow` 获取状态，每次状态变化输出一行 JSON。无法监控事件时，任务栏每秒运行一次 `argvus capture video status`。其工具提示还会说明何时正在录制麦克风。参见 [ARGVUS Capture](/docs/components/argvus-capture/)。

The taskbar Control Panel button, the shortcut, and the IPC command open the interactive Morphing panel inside the taskbar process; Esc or clicking outside closes it.

## 任务栏预览

Focus 和 Clock 默认内嵌在任务栏中。将指针悬停在时间上即可打开 Clock。面板沿用任务栏主题和应用设置。未指定坐标的命令使用当前活动显示器。连接失败时会打开 GTK 窗口。 将指针悬停在日期上会打开内嵌日历；点击日期可切换其显示状态。指针离开按钮和面板五秒后，面板会关闭。 三个面板使用相同的按钮、卡片和字段，且每个按钮都有边框。颜色和圆角跟随当前主题：Sticky 模式下为直角，除非 Control Center 的全局圆角设置启用了圆角；Spaced 模式下为圆角。 时钟仅在点击或执行打开命令时才会回退到 GTK 窗口。

内嵌日历使用紧凑的月视图，在宽屏上将日程显示在侧边，并为日历操作提供图标快捷按钮。 进入设置后的三秒内，以及语言列表打开期间，设置面板会保持开启。

在 Floating Windows 模式下最小化窗口后，其原工作区仍会作为按钮显示在窗口原先所在显示器的任务栏上。

## 密码生成器

公用事业 · AI 代理 · `argvus password-generator` · `Super + Shift + P`

Control Center → 外观 → 任务栏 → 图标 → 可选模块 → 密码生成器 · `/taskbar/icons/password_generator_enabled` = `true`

当窗口与桌面条目匹配时，工作区会使用该条目中注册的应用图标。

### 辅助工具

`argvus-assistive-tools` · 屏幕阅读器 (Orca) · 语音识别 (Whisper)

按 `Tab` 和 `Shift+Tab` 在控件间移动，按 `Esc` 关闭面板。

## ARGVUS Wellness

公用事业 · `argvus wellness` · 右键: `argvus wellness pause --toggle`

Control Center → 外观 → 任务栏 → 图标 → 可选模块 → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

该图标默认关闭，只有安装了可选包 `argvus-wellness` 时才会显示。颜色随提醒状态变化：提醒运行时为普通颜色，屏幕上有提醒时为强调色，暂停时为暂停颜色，服务停止时为淡化颜色。提示信息显示下一次提醒及其时间、屏幕上的提醒（或暂停、停止状态）以及今天的饮水量。左键打开 ARGVUS Wellness。右键暂停或继续提醒；服务停止时，右键会启动服务。任务栏通过 `argvus wellness status --taskbar --follow` 读取状态，读取状态不会启动服务。
