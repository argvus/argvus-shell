---
title: 작업 표시줄
description: ARGVUS 웨이바 태스크바를 사용하세요.
---

표시줄 항목에 포인터를 올리면 세부 정보가 표시됩니다. 날짜는 오늘 일정이 있을 때만 표시하며 시간은 ARGVUS Clock의 알람과 타이머를 표시합니다. 클릭 동작은 그대로 유지됩니다.

작업 표시줄과 원격 측정 위젯은 `argvus-shell.service`가 관리하는 Quickshell 프로세스의 독립된 표면입니다. 각 표면은 `argvus-taskbar.service`와 `argvus-widget-telemetry.service`로 제어합니다.

작업 표시줄은 작업 공간, 포커스된 창 상태, 시계 및 달력 접근, 네트워크, 블루투스, 오디오/미디어, 알림, 저장소, 녹화, 깨어 있기 및 전원/세션 동작을 통신합니다. 정확한 상태 모듈은 설치된 제공자와 하드웨어에 의해 영향을 받을 수 있습니다.

가장 왼쪽 아이콘은 `argvus launcher`를 엽니다. 기본적으로 비활성화되어 있습니다. 활성화되면, 활성 테마를 따릅니다: 테마 빌드는 테마의 강조 색상(`taskbar/menu.svg`, 이 패키지의 `taskbar-menu` 템플릿에서 가져옴)으로 아이콘을 렌더링하며, 내장된 ARGVUS Dark/ARGVUS Light 테마는 `menu-default-dark.svg`/`menu-default-light.svg`(모두 `argvus-branding`에서 제공)을 사용합니다. 아이콘을 활성화/비활성화하거나 테마 아이콘을 덮어쓸 맞춤 아이콘 이미지를 선택하려면 **제어 센터 → 외형 → 작업 표시줄 → 아이콘 → 런처**를 사용하세요.

작업 표시줄은 제어판이 아닙니다. 이 표시줄은 지속적인 데스크톱 상태와 상태를 전달하며, 제어판은 확장 가능한 빠른 작업 영역입니다. 달력 및 이동식 장치 팝업은 별도의 작업 표시줄이 아닌 보조 애플리케이션/화면입니다.

**Memory** 또는 **CPU**를 클릭하면 테마 ARGVUS 모니터 패널 안에 `btop`가 열리며, `ARGVUS` 헤더와 `Esc Close` 푸터가 표시됩니다. 하단 Kitty 탭에는 현지화된 `Press q to close` 힌트가 나타납니다. `q` 또는 `Esc`를 눌러 닫을 수 있습니다. CPU 온도 모듈은 칩별로 그룹화된 실시간 `argvus sensors` 개요를 엽니다. 지원되는 GPU와 `btop`가 있을 때 GPU 온도 모듈이 표시되며, 최고 GPU 온도 또는 `N/A`를 보여주고, 클릭하면 같은 테마 프레임 안에서 GPU 전용 btop 패널이 열립니다. btop은 최대 여섯 개의 GPU 박스를 지원합니다. NVIDIA 지표는 GPU 지원과 NVML이 필요하며, AMD 지표는 ROCm SMI가 필요하고, Intel 지표는 읽을 수 있는 sysfs 인터페이스가 필요합니다. GPU 온도는 시스템이 해당 장치와 연결된 값을 노출할 때만 표시되며, Intel 온도는 btop 1.4.7에서 제공되지 않습니다. btop이 지원이나 제공자가 없기 때문에 GPU 박스를 렌더링할 수 없을 때 누락된 경우, ARGVUS 패널은 메트릭을 사용할 수 없다고 보고합니다. ARGVUS는 시스템 권한을 변경하지 않습니다.

**모니터 창 제목**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## 위치 및 간격

기본 위치는 도크 모드에서 상단 가장자리입니다. 제어 센터는 **Appearance → Taskbar → Position** 및 **Spaces**에서 작업 표시줄 위치 및 작업 표시줄/쉘 여백을 노출하며, **Appearance → Taskbar → Icons**에서 유틸리티 그룹을 노출합니다. 레이아웃 상태는 독립적인 상, 좌, 우, 하 여백을 저장합니다. 스티키 모드는 하단 여백을 `2`로 기본 설정하고 바를 가장자리 근처에 유지합니다; Spaced 모드는 기본 `18` 단위 쉘 여백을 사용합니다.

작업 표시줄 여백, 창 외부 간격 및 패널 지오메트리는 관련이 있지만 서로 다릅니다. 하나를 변경한다고 해서 다른 모든 값이 다시 작성되지는 않습니다. 바가 시각적으로 창에서 분리되어 보이는 경우, 모드, 작업 표시줄 여백 및 창 간격을 함께 검토하십시오; [Windows and layout](/docs/argvus-hyprland/windows-and-layout/)를 참조하세요.

작업 표시줄 위치 제어는 현재 **위쪽** 또는 **아래쪽**을 선택할 수 있습니다. 네 개의 독립 마진은 작업 표시줄이 각 화면 가장자리로부터 얼마나 떨어져 있는지를 제어합니다. 유틸리티 그룹은 **자동** 또는 **항상 확장됨** 동작을 사용할 수 있습니다. 모듈의 사용 가능 여부는 여전히 설치된 제공자 및 하드웨어에 따라 달라지므로, 블루투스, 밝기 또는 저장 장치 표시기가 없다고 해서 바 간격을 변경한다고 생성되지 않습니다.

**높이**는 작업 표시줄 높이를 24(기본값), 28, 32 또는 36픽셀로 설정합니다. **테두리**는 작업 표시줄 테두리를 켜거나 끄고, 두께를 1, 2 또는 3픽셀로 설정합니다. 두께는 작업 표시줄 창, `right-0`, `right-1`, `focus`, `right-2` 그룹 및 MPRIS 플레이어 테두리에 적용됩니다. 활성 작업 공간은 직사각형 배경에 반전된 색상으로 표시됩니다. 툴팁은 현재 테마의 색상과 글꼴을 사용합니다. 테두리를 끄면 해당 테두리는 `0px`로 표시됩니다. 두 가지 모두 **제어 센터 → 모양 → 작업 표시줄**에서 **[ 적용 ]**을 선택할 때까지 초안 상태로 남아 있습니다.**제어 센터 → 모양 → 작업 표시줄 → 아이콘 → 선택적 모듈**은 선택적 상태 및 작업 모듈의 표시 여부를 제어합니다. 작업 공간, 현재 창 제목, 설정 및 전원은 계속 사용할 수 있습니다. **작업 공간 표시**에서는 작업 공간 라벨(기본값) 또는 애플리케이션 아이콘을 선택할 수 있습니다. MPRIS 플레이어는 툴팁에 트랙 세부 정보를 표시하며, 플레이어는 더 이상 연속 색상 깜박임을 사용하지 않습니다.

## 투명도 및 블러

**제어 센터 → 모양 → 작업 표시줄**을 사용하여 유틸리티 아이콘, 투명도 및 블러를 구성할 수 있습니다. 투명도와 블러에는 각각 활성화 스위치와 `0–100%` 값이 있습니다. `+` 및 `-`로 값을 5% 단위로 변경할 수 있으며, 변경 사항은 **[ 적용 ]**을 선택할 때까지 임시 저장됩니다. 새 테마는 두 효과가 모두 `50%`에서 활성화된 상태로 기본 설정됩니다.
`↑/↓`를 사용하여 활성화 행과 값 행 사이를 이동합니다. **작업**을 위해 `Tab`를 누른 후 **[ 적용 ]**을 활성화하세요.

## 구성 및 재정의

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## 윈도우 및 패널

작업 표시줄은 제어판 및 선택적 텔레메트리 위젯과 함께 있는 하나의 셸 표면입니다. Hyprland는 활성 레이아웃 상태에 따라 창을 배치하는 반면, 이러한 표면들은 자체적인 앵커와 여백을 가지고 있습니다. `SUPER + SHIFT + Space`는 포커스된 창을 타일 레이아웃과 플로팅 레이아웃 사이에서 전환합니다.

## 시계와 포커스

시간 모듈(`clock#time`)은 ARGVUS 시계 팝업을 열거나 숨기고, 클릭된 작업 표시줄 및 모니터에 맞추기 위해 루트 클릭 좌표를 전달합니다. 포커스 표시기는 네트워크/성능 그룹( `focus` `right-1`)과 날짜/시간(`right-0`) 사이에 자체 focus 그룹을 가지고 있습니다. 이는 GTK를 로드하지 않고 `argvus focus status --taskbar --follow`를 실행하며, 유휴 상태에서는 타이머 아이콘을 표시하고 포커스 또는 휴식 단계 동안에는 남은 `MM:SS`를 추가하며, 색상은 단계와 일시 중지 상태를 나타냅니다. 표시기에 포인터를 올리면 내장 Focus Morphing 패널이 열립니다. 포인터가 표시기와 패널 모두를 벗어난 뒤 5초 후 닫히며, 표시기를 클릭해도 계속 전환할 수 있습니다. 두 팝업 모두 **Esc** 키를 누르거나 외부를 클릭하면 닫힙니다.

## 다시 로드

메인 서비스는 `argvus-taskbar.service`입니다. 문서화된 구성 변경으로 인해 수동으로 다시 로드해야 하는 경우 세션 컨트롤러를 사용하세요:

```sh
argvus sessionctl restart taskbar
```
캘린더 및 제거 가능한 저장소 팝업은 ARGVUS Quickshell 빌드에서 제공하는 불변 루트 좌표 계약을 사용하여 모니터를 식별합니다. 캘린더는 실제 수평 작업 표시줄 표면을 따릅니다: 상단 바 아래 4픽셀 또는 하단 바 위 4픽셀에 열리며, 날짜 모듈 내 어디를 클릭했는지와 상관없이 날짜 모듈이 캘린더를 엽니다. 지속적인 변경을 위해 생성된 런타임 구성을 편집하지 마십시오; 제어 센터 또는 문서화된 경로를 사용하십시오.

유틸리티는 호버 모드에서 확장기로 축소되며 포인터가 진입하면 활성화된 컨트롤을 표시합니다. 시스템 트레이 가시성은 백그라운드 응용 프로그램 아이콘을 제어합니다; 비어 있는 트레이에는 표시 가능한 아이콘이 없습니다. 워크스페이스 아이콘 표시에는 열린 창의 응용 프로그램 아이콘과 워크스페이스 레이블이 함께 표시됩니다.

## 프로젝트 워크스페이스

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

**업데이트 상태(Update Status)** 모듈은 유틸리티(Utilities)와 네트워크/성능(network/performance) 사이에 자체 그룹이 있으며, 사용 가능한 패키지 업데이트 수를 표시합니다. 이 모듈은 시작 시와 매시간 `checkupdates`(`pacman-contrib`에서 가져옴)을 사용하여 공식 저장소를 확인하며 패키지를 업그레이드하지는 않습니다. **AUR 확인(Check AUR)**은 기본적으로 꺼져 있으며, 활성화하면 `paru` 또는 `yay`과 확인합니다. 툴팁은 소스를 구분하고 실패를 보고하며, `?`는 총합이 불완전함을 의미합니다. 모듈을 클릭하면 패키지에서 공식 업데이트가 열립니다. 두 옵션은 **아이콘 → 선택적 모듈(Icons → Optional modules)**에서 구성하고 작업 표시줄 초안을 적용합니다. 모듈은 기본적으로 활성화되어 있습니다.

Control Center의 패키지 작업(공식 저장소 및 AUR 업그레이드 포함)이 끝나면 작업 표시줄이 재시작 없이 남은 업데이트를 자동으로 확인합니다. 일부 패키지가 이미 변경되었을 수 있으므로 실패 후에도 확인합니다. 매시간 확인도 계속 유지되어 Control Center 외부의 작업을 감지합니다.

### 모니터별 작업 공간 이동

이전/다음은 포커스된 모니터의 기존 작업 공간만 순환합니다. 숫자 공간 다음에 이름 있는 공간과 프로젝트를 원래 이름순으로 배치합니다. 작업 표시줄 스크롤은 포인터 아래 모니터를 사용합니다. 특수 공간은 제외되며 열려 있는 동안 순환을 멈춥니다. 숫자 단축키는 전역 ID를 유지합니다. 할당은 `/displays/workspaces`에 남습니다.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

클립보드는 기본적으로 활성화되어 있으며 작업 표시줄의 유틸리티 그룹에서 열 수 있습니다. 텍스트와 이미지 기록을 중지하려면 Control Center → Appearance → Taskbar → Icons → Optional modules에서 항목을 해제하고 Apply를 선택하세요. 아이콘이 사라지고 다시 활성화할 때까지 기록을 열 수 없습니다. 저장된 항목은 유지됩니다.

브라우저 재생은 플레이어가 Spotify를 소스로 식별할 때만 표시됩니다. 툴팁에는 테두리가 없습니다.

확인에 실패하면 작업 표시줄이 30초 후 다시 시도합니다.

작업 표시줄의 클립보드 또는 AI 에이전트 아이콘을 클릭하면 패널이 열립니다. 같은 아이콘을 다시 클릭하면 닫힙니다.

포커스된 창이 작업 표시줄에 표시된 플레이어에 속하면 중복을 피하기 위해 창 제목을 숨깁니다. 브라우저에서는 현재 트랙을 식별하는 제목만 숨깁니다.

트레이 아이콘을 왼쪽 클릭하면 앱을 활성화하고 다른 작업 공간에 있어도 해당 창에 초점을 맞춥니다. 오른쪽 클릭은 사용 가능한 앱 메뉴를 엽니다. 가운데 클릭과 스크롤은 앱 동작을 유지합니다.

알림 표시기는 `argvus notifications taskbar --follow`로 Dunst의 방해 금지 모드를 확인합니다. 이벤트 기반 모니터링을 사용할 수 없으면 작업 표시줄은 2초마다 기존 상태 명령을 실행합니다.

녹화 표시기는 `argvus hypr-screenshot status --taskbar --follow`에서 상태를 받습니다. 이벤트 감시를 사용할 수 없으면 작업 표시줄이 기존 상태 명령을 매초 실행합니다.

The taskbar Control Panel button, the shortcut, and the IPC command open the interactive Morphing panel inside the taskbar process; Esc or clicking outside closes it.

## 작업 표시줄 미리 보기

Focus와 Clock은 기본적으로 작업 표시줄에 내장됩니다. 시간 위에 포인터를 올리면 Clock이 열립니다. 내장 Calendar를 사용해 보려면 작업 표시줄의 Quickshell을 `ARGVUS_MORPHING_PREVIEW=1`로 시작하세요. 패널은 작업 표시줄 테마와 앱 설정을 따릅니다. 좌표를 지정하지 않은 명령은 활성 모니터에서 실행됩니다. 연결에 실패하면 GTK 창이 열립니다. 미리 보기 모드에서 날짜에 포인터를 올리면 Calendar Morphing 패널이 열리고, 날짜를 클릭하면 패널이 전환됩니다. 포인터가 버튼과 패널을 모두 벗어난 뒤 5초 후 닫힙니다. Sticky 모드에서는 Control Center의 전역 모서리 둥글기 설정이 적용되지 않는 한 요소 모서리가 직각입니다. 시계의 GTK 대체 창은 클릭하거나 열기 명령을 실행한 경우에만 표시됩니다.

내장 캘린더에는 간결한 월간 그리드와 아이콘 바로 가기가 있으며, 넓은 화면에서는 일정이 옆에 표시됩니다. 설정 화면은 전환 후 3초 동안과 언어 목록이 열려 있는 동안 유지됩니다.

Floating Windows 모드에서 창을 최소화해도 원래 작업 공간은 해당 창이 있던 모니터의 작업 표시줄 버튼으로 계속 표시됩니다.

## 비밀번호 생성기

유용 · AI 에이전트 · `argvus password-generator` · `Super + Shift + P`

Control Center → 모양 → 작업 표시줄 → 아이콘 → 선택적 모듈 → 비밀번호 생성기 · `/taskbar/icons/password_generator_enabled` = `true`

창이 데스크톱 항목과 일치하면 작업 공간에 등록된 앱 아이콘이 표시됩니다.

### 보조 도구

`argvus-assistive-tools` · 화면 읽기 프로그램 (Orca) · 음성 인식 (Whisper)

`Tab`과 `Shift+Tab`으로 컨트롤 사이를 이동하고 `Esc`로 패널을 닫습니다.
