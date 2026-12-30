---
title: 위젯
description: 선택적 시스템 텔레메트리 위젯을 구성합니다.
---
`argvus widget-telemetry`는 시스템 정보를 위한 선택적 보조 Quickshell 표면을 제공합니다. 현재 블록은 **시스템**, **CPU/GPU**, **메모리**, **스토리지**, **프로세스**, **네트워크** 및 **단축키**입니다. 단축키 블록은 상태 파일에서 키 `keys`로 저장됩니다.

**제어 센터 → 외관 → 위젯 텔레메트리**를 사용하여 표면을 활성화하고 개별 블록을 켜거나 끌 수 있습니다. 블록을 비활성화하면 해당 텔레메트리 모듈이 Quickshell 프로필에서 숨겨지지만, 패키지를 제거하거나 나머지 세션을 중지하지 않습니다. 마스터 토글은 텔레메트리 표면 전체를 제어합니다.

작업 표시줄과 원격 측정 위젯은 `argvus-shell.service`가 관리하는 Quickshell 프로세스의 독립된 표면입니다. 각 표면은 `argvus-taskbar.service`와 `argvus-widget-telemetry.service`로 제어합니다.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

컨트롤러는 다음을 지원합니다:

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

서비스는 `argvus-widget-telemetry.service`이며 `argvus-session`에 의해 관리됩니다. 현재 페이지에는 블록별 개별 재설정 버튼이 없으므로, 블록을 다시 활성화하거나 생성된 Quickshell 출력을 편집하지 말고 공급자의 지원 상태 관리를 사용하십시오.

## 투명도 및 블러

**제어 센터 → 모양 → 위젯 텔레메트리**를 사용하여 마스터 스위치, 텔레메트리 세션, 투명도 및 블러를 구성하십시오. 두 효과에는 각각 독립적인 활성화 스위치와 `0–100%` 값이 있습니다. `+` 및 `-`를 5% 단위로 사용하고 **[ 적용 ]**을 선택하십시오; 값은 확인 후에만 적용되며 활성 테마에 저장됩니다.
활성화 및 값 행 사이를 이동하려면 `↑/↓`를 사용하십시오. **작업**을 위해 `Tab`를 누른 다음 **[ 적용 ]**을 활성화하십시오.

GPU 온도 모듈은 DRM/sysfs가 지원되는 NVIDIA, AMD 또는 Intel GPU를 노출하고 `btop`가 설치된 경우 표시됩니다. 그 값은 감지된 GPU 중 하나에 할당될 수 있는 가장 높은 유효 온도입니다. 센서가 노출되지 않으면 `N/A`를 표시합니다. 클릭하면 `argvus tui-terminal`를 통해 `taskbar-monitor` 프로필을 사용하여 Kitty에서 GPU 전용 btop 패널이 열립니다. 닫으려면 `q` 또는 `Esc`를 누르십시오; 로컬화된 하단 탭에는 `Press q to close`가 표시됩니다. btop 1.4.7은 최대 여섯 개의 GPU 박스를 지원합니다. NVIDIA 메트릭은 btop GPU 지원과 NVML이 필요하며; AMD는 btop GPU 지원과 ROCm SMI가 필요하고; Intel은 읽을 수 있는 sysfs 인터페이스가 필요합니다. 연결된 hwmon 센서가 노출될 때만 NVIDIA nouveau, AMD 및 Intel 온도가 나타납니다. ARGVUS는 권한을 변경하거나 권한이 있는 도우미를 추가하지 않습니다. 작업 표시줄 패키지는 btop에 의존하며, 제조업체 제공자는 선택 사항으로 남습니다.


그룹/오른쪽-2에 있는 선택적 AI 에이전트 아이콘은 argvus-ai 메뉴를 엽니다. 이 아이콘은 5초마다 확인되며, 헬퍼가 없거나 사용 가능한 에이전트가 없을 경우 숨겨집니다. mise가 있는 경우 Claude가 설치 가능한 옵션으로 제공됩니다. 선택하면 ARGVUS 터미널이 열리고, 누락된 경우 현재 사용자 프로필에 설치한 다음 프로세스 PATH에 있는 바이너리 디렉토리로 실행됩니다. 패키지 설치 훅은 사용되지 않습니다. 업데이트된 시스템 구성을 로드하려면 바를 다시 로드하세요; 사용자 복사는 덮어쓰지 않습니다.

AI 런처는 Symbols Nerd Font Mono와 함께 nf-md-robot(U+F06A9)을 사용합니다. 외관 프로젝터는 이것을 마이크 및 오디오 컨트롤과 함께 그룹/오른쪽-2에 유지합니다.

## 창 모드 선택기

`group/right-2`의 창 아이콘은 유틸리티 확장기 이후 GTK 팝업을 열며, 여기에는 **타일 창(기본값)**과 **플로팅 창**이 있습니다. 현재 선호 설정이 표시됩니다. 옵션을 선택하면 즉시 적용되며, Esc 키를 누르거나 팝업 외부를 클릭하면 팝업이 닫힙니다. 아이콘은 효과적인 모드를 반영하며, 애플리케이션이 완료되지 않은 경우 보류/오류 스타일로 표시됩니다. 팝업은 작업 표시줄 위치와 현재 테마를 따릅니다.

이 설정은 **제어판 → 데스크탑 및 입력 → Hyprland → 창 → 모드**와 공유됩니다. 플로팅은 모든 모니터와 작업 공간의 애플리케이션 창에 영향을 줍니다. 타일로 돌아가면 원래 플로팅 상태였던 창은 유지됩니다. 선택 사항은 로그인 간에도 지속됩니다.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## 창 버튼 및 애플리케이션 바

플로팅 모드는 일반 애플리케이션 창에 **최소화**, **최대화 / 복원**, **닫기** 버튼이 있는 ARGVUS 제목 표시줄을 추가합니다. 제목 표시줄을 더블 클릭하면 최대화가 전환됩니다. 추가 장식은 타일 및 전체 화면 모드에서는 숨겨집니다. 자체 컨트롤을 그리는 애플리케이션은 두 개의 바가 모두 표시될 수 있으며; ARGVUS의 통일된 컨트롤은 의도된 것입니다.

플로팅 모드에서는 공유 Shell의 ARGVUS Dock이 앱을 그룹화하고 고정된 항목을 표시합니다. 제어 센터에서 위치와 표시 방식을 설정할 수 있습니다. 아이콘을 끌어서 순서를 바꿀 수 있습니다. 끄는 동안 다른 아이콘이 자리를 비켜 줍니다. 고정된 항목의 순서는 저장됩니다. 고정되지 않은 실행 중인 앱끼리도 순서를 바꿀 수 있지만, 이 순서는 세션 동안에만 유지됩니다. Dock 메뉴의 **잠그다**는 순서 변경을 막습니다.

창 모드 아이콘은 기본적으로 숨겨져 있습니다. Control Center → Appearance → Taskbar → Icons → Optional modules에서 켤 수 있습니다.

최소화는 예약된 `special:argvus-minimized` 작업 공간을 사용합니다. 해당 작업 공간을 수동으로 사용하지 마십시오. `argvus windows service` 프로세스는 컴포지터 인스턴스별 런타임 레지스트리에 `$XDG_RUNTIME_DIR/argvus` 아래에서 정체, 원래 작업 공간/모니터, 지오메트리, 전체 화면/최대화 및 고정 상태를 기록합니다. 기록은 서비스 재시작이나 설정 다시 불러오기 후에도 남아 있지만, 컴포지터 세션 간에는 공유되지 않습니다. 창을 닫으면 해당 기록이 삭제됩니다. 모니터가 사라지면 복원은 사용 가능한 출력으로 수행됩니다. 누락되거나 복원에 실패한 바는 새로운 최소화를 방해하며, 복원 실패 시 기록과 복원 바가 유지됩니다.

세션은 `argvus-windows.service` 및 `argvus-window-bar.service`를 소유합니다. 후자는 Dock을 호스팅하며, Tile에서는 **Tile Windows에서 표시**를 켠 경우에만 Dock이 표시됩니다. hyprbars 플러그인은 `argvus-hyprland`에 번들로 포함되어 있으며, x86_64에서 Hyprland 0.57.0 ABI용으로 빌드되었습니다; 사용자의 홈 디렉토리에서 컴파일되지 않았습니다. 컴포지터 ABI 업데이트 시 플러그인을 다시 빌드하십시오. 명령어: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all`, `minimize|restore|activate|maximize|close ADDRESS`. 창 주소는 리스트에서 가져옵니다. `position top --persist`는 메인 바를 재시작하지 않고도 환경 설정을 저장/프로젝트합니다. 구성 및 런타임 오류 세부 사항은 저널에 기록되며, 눈에 보이는 동작 실패는 번역된 알림으로 표시됩니다.

**Spaced + Floating** 모드에서, 창은 외부 간격과 두 바가 예약한 영역을 존중합니다. 경계에는 테두리와 제목이 포함되며, 제목은 같은 창 테두리 안에 위치합니다. ARGVUS 제어를 통해 최대화하면 이 영역이 여백과 함께 채워지고, 복원하면 이전 지오메트리를 복구하며, 서비스 재시작 이후에도 마찬가지입니다. 전체 화면은 여전히 전체 출력 영역을 사용합니다. 플로팅 창은 겹칠 수 있으며, 타일링 내부 간격은 창을 분리하지 않습니다.

프로세스 목록은 매초 갱신되며 최근 CPU 사용률과 상주 메모리 비율의 합계가 가장 높은 프로세스 5개를 표시합니다.

`Super + Backspace`는 작업 표시줄을 페이드 효과와 함께 숨기거나 표시하며, 현재 모드에서 ARGVUS Dock을 사용할 수 있으면 Dock도 함께 숨기거나 표시합니다. Dock은 Floating Windows에서 항상 사용할 수 있고, Tile Windows에서는 **Tile Windows에서 표시**를 켠 경우에만 사용할 수 있습니다.

**ARGVUS Dock** · **Super+Alt+D** · Dock 표시 및 포커스

ARGVUS Dock을 사용할 수 있으면 **Super+Alt+D**로 Dock을 표시하고 키보드 포커스를 넘깁니다. Tile에서 **Super+Backspace**로 숨긴 Dock은 Floating Windows로 들어가면 다시 표시됩니다. 표시 정책은 두 모드 모두에 적용되며, 항상 표시 모드는 두 모드 모두에서 화면 공간을 예약합니다. 최소화와 복원은 계속 Floating Windows 기능입니다.

앱 아이콘에 포인터를 올리면 이름이 표시됩니다. 클릭해 앱을 열거나 표시하면 아이콘이 튀어 오릅니다.

### ARGVUS Dock Settings

독 배경을 마우스 오른쪽 버튼으로 클릭하여 설정을 열고 화면 가장자리, 정렬, 테마를 선택하세요. 항상 표시 모드는 기본 아이콘 크기와 안팎 여백만큼 공간을 예약합니다. 확대에는 별도 영역을 사용합니다. 자동 숨김과 창 겹침 정책은 공간을 예약하지 않습니다. 설정을 초기화해도 고정한 앱과 순서는 유지됩니다.

동작 탭의 표시 그룹에서 첫 번째 항목은 **Tile Windows에서 표시**(`/dock/tile_mode`, 기본값 끔)입니다. 같은 설정은 `argvus config set /dock/tile_mode true`로 지정하며 실행 중에 적용되고, 기본값 복원 및 `argvus config dock-reset`으로 꺼집니다.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

새 설치에서는 다음 애플리케이션이 기본적으로 Dock에 고정됩니다:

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

고정되어 있지만 설치되지 않은 애플리케이션은 숨겨진 상태로 자리를 유지하며, 설치되면 나타납니다. 이 기본값은 새 설치와 새 프로필에 적용되며, 기존 독 구성은 변경되지 않습니다.

Devices, Clipboard, 휴지통 독릿은 애플리케이션 뒤에 이 순서대로 기본적으로 활성화됩니다. 기본 독 테마는 **ARGVUS Dark**이며, 확대와 실행 애니메이션이 켜져 있습니다.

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

#### 실행 애니메이션

- 튀어 오르기 애니메이션 · `true`
- 튀어 오르는 높이 · `12` px (4–32)
- 튀어 오르는 시간 · `450` ms (150–800)

독 설정의 모양에서 **ARGVUS Dark** 또는 **ARGVUS Light**를 선택하세요. 이어진 받침대는 아이콘 뒤에 배치되며 확대할 때 아이콘 줄의 너비에 맞춰 넓어져 양쪽 아이콘도 받침대 위에 유지됩니다. 아이콘 전체가 앞쪽에 표시되고 표시기는 받침대 위에 표시됩니다.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

독릿과 독릿이 여는 창은 아이콘 하나를 공유합니다. **Clipboard**, **Devices** 또는 Projects를 독릿으로 활성화하면 해당 창은 독에 아이콘을 하나 더 추가하지 않습니다. 독릿에 열린 창 표시기가 나타나며, 클릭하면 창이 활성화되고, 이미 포커스된 창이면 최소화됩니다. 창이 열려 있지 않으면 독릿을 클릭해 창을 엽니다.

**휴지통** 독릿은 기본적으로 켜져 있습니다. 독 설정 → 독 위젯에서 끌 수 있습니다. 아이콘은 휴지통이 비었는지 가득 찼는지를 보여 주며, 다른 디스크의 휴지통도 포함해 계산합니다. 독릿의 위치나 순서와 관계없이 항상 독의 마지막 항목입니다(가로 독은 오른쪽 끝, 세로 독은 아래쪽). 따라서 위로 이동하는 버튼이 없습니다. 클릭하면 ARGVUS Files에서 휴지통이 열리며, `argvus-files`가 설치되어 있지 않으면 기본 파일 관리자에서 열립니다. 오른쪽 클릭 메뉴에는 **열기**, **휴지통 비우기**(휴지통이 비었으면 비활성), **독 설정**이 있습니다. 비우기는 항상 확인을 묻고 **취소**에 초점이 있으며, 항목을 영구적으로 삭제합니다. 선택 패키지: `gvfs`(휴지통 상태)와 `argvus-files`(휴지통 열기).

Control Panel에서 알림 요약을 마우스 오른쪽 버튼으로 클릭하면 요약과 본문이 별도의 줄로 클립보드에 복사됩니다. 본문이 없으면 요약만 복사됩니다. 왼쪽 클릭은 계속 알림을 펼치거나 접습니다.
