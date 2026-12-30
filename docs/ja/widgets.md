---
title: ウィジェット
description: オプションのシステムテレメトリウィジェットを設定します。
---
`argvus widget-telemetry`は、システム情報用のオプションの補助Quickshellサーフェスを提供します。現在のブロックは**System（システム）**、**CPU/GPU**、**Memory（メモリ）**、**Storage（ストレージ）**、**Processes（プロセス）**、**Network（ネットワーク）**、**Shortcuts（ショートカット）**です。Shortcutsブロックは、状態ファイルで`keys`というキーで保存されます。

**Control Center → Appearance → Widget Telemetry**を使って、サーフェスを有効にし、個別のブロックをオンまたはオフに切り替えます。ブロックを無効にすると、そのテレメトリモジュールはQuickshellプロファイルから非表示になります。パッケージのアンインストールやセッションの他の部分の停止は行われません。マスタートグルは、テレメトリサーフェス全体を制御します。

タスクバーとテレメトリは、`argvus-shell.service` が管理する Quickshell プロセス内の独立したサーフェスです。各サーフェスは `argvus-taskbar.service` と `argvus-widget-telemetry.service` で制御します。

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

コントローラーは以下をサポートします:

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

サービスは`argvus-widget-telemetry.service`で、`argvus-session`によって管理されています。現在のページにはブロックごとのリセットボタンはありません。ブロックを再度有効にするか、生成されたQuickshell出力を編集する代わりに、プロバイダーがサポートする状態管理を使用してください。

## 透明性とぼかし

マスター スイッチ、テレメトリ セッション、透明度およびぼかしを構成するには、**コントロールセンター → 外観 → ウィジェット テレメトリ** を使用します。両方の効果には独立した有効化スイッチおよび `0–100%` の値があります。`+` および `-` を5％ステップで使用し、**[適用]** を選択します。値は確認後にのみ適用され、アクティブテーマに保存されます。  
有効化行と値の行の間を移動するには `↑/↓` を使用します。**アクション** を行うには `Tab` を押し、次に **[適用]** を有効化します。

GPU温度モジュールは、DRM/sysfsがサポートされているNVIDIA、AMD、またはIntel GPUを公開し、`btop`がインストールされている場合に表示されます。その値は、検出されたGPUのうち1つに割り当て可能な有効な最大温度です。センサーが公開されていない場合は`N/A`を表示します。クリックすると、`argvus tui-terminal`を使用してKittyでGPU専用のbtopパネルが開き、`taskbar-monitor`プロファイルが使用されます。閉じるには`q`または`Esc`を押してください。ローカライズされた下部タブには`Press q to close`と表示されます。btop 1.4.7は最大6つのGPUボックスをサポートします。NVIDIAのメトリクスにはbtop GPUサポートとNVMLが必要です。AMDにはbtop GPUサポートとROCm SMIが必要です。Intelには読み取り可能なsysfsインターフェースが必要です。NVIDIA nouveau、AMD、およびIntelの温度は、リンクされたhwmonセンサーが公開されている場合にのみ表示されます。ARGVUSは権限を変更したり、特権付きヘルパーを追加したりしません。タスクバーのパッケージはbtopに依存します。メーカー提供のプロバイダーは任意です。


グループ/右端-2 のオプションの AI エージェントアイコンは argvus-ai メニューを開きます。5 秒ごとにチェックされ、ヘルパーがいない場合や利用可能なエージェントがない場合には非表示になります。mise が存在する場合、Claude がインストール可能として提示されます。それを選択すると ARGVUS ターミナルが開き、存在しない場合は現在のユーザープロファイルにインストールされ、バイナリディレクトリをプロセス PATH に含めて起動されます。パッケージインストールフックは使用されません。システム構成を更新するにはバーをリロードしてください。ユーザーコピーは上書きされません。

AI ランチャーは Symbols Nerd Font Mono の nf-md-robot (U+F06A9) を使用します。表示プロジェクターは、マイクとオーディオコントロールとともに、グループ/右端-2 にそれを保持します。

## ウィンドウモードセレクター

`group/right-2` のウィンドウアイコンは、ユーティリティ拡張後に GTK ポップアップを開き、**タイルウィンドウ（デフォルト）** と **フローティングウィンドウ** が表示されます。現在の設定がマークされています。項目を選択するとすぐに適用されます。Escape キーまたはポップアップ外のクリックで閉じることができます。アイコンは有効なモードを反映し、アプリケーションが完了していない場合は保留/エラー表示になります。ポップアップはタスクバーの位置と現在のテーマに従います。

この設定は **コントロールセンター → デスクトップ＆入力 → Hyprland → ウィンドウ → モード** と共有されています。フローティングはすべてのアプリケーションウィンドウに、モニターおよびワークスペース全体で影響します。タイルに戻しても、元々フローティングだったウィンドウは保持されます。選択内容はログイン間で保持されます。

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## ウィンドウボタンとアプリケーションバー

フローティングモードは、通常のアプリケーションウィンドウに ARGVUS タイトルバー（**最小化**、**最大化 / 元に戻す**、**閉じる**）を追加します。タイトルバーをダブルクリックすると最大化が切り替わります。追加の装飾はタイル表示および全画面表示中は非表示です。独自にコントロールを描画するアプリケーションは両方のバーを表示することがあります；統一された ARGVUS コントロールは意図的です。

フローティングモードでは、共有 Shell の ARGVUS Dock がアプリをグループ化し、固定項目を表示します。位置と表示方法はコントロールセンターで設定できます。 アイコンをドラッグして並べ替えます。ドラッグ中、ほかのアイコンが場所を空けます。固定項目の順序は保存されます。固定されていない開いているアプリも、アプリ同士で並べ替えられますが、その順序はセッション中のみ有効です。Dock メニューの **ロック** を有効にすると、並べ替えできなくなります。

ウィンドウモードのアイコンは既定で非表示です。Control Center → Appearance → Taskbar → Icons → Optional modules で有効にできます。

最小化は予約された `special:argvus-minimized` ワークスペースを使用します。そのワークスペースを手動で使用しないでください。`argvus windows service` プロセスは、識別情報、元のワークスペース/モニター、ジオメトリ、全画面/最大化状態、およびピン状態を、コンポジタインスタンス固有のランタイムレジストリの `$XDG_RUNTIME_DIR/argvus` 下に記録します。記録はサービスの再起動や設定の再読み込み後も保持されますが、コンポジタセッションをまたぐことはありません。ウィンドウを閉じると、その記録は削除されます。モニターが消えた場合、復元は利用可能な出力を使用します。欠落または復旧に失敗したバーは新しい最小化を防ぎます。復元に失敗しても記録と復旧バーは保持されます。

セッションは `argvus-windows.service` および `argvus-window-bar.service` を所有します。後者は Dock をホストします。Tile では、**Tile Windows で表示** が有効な場合にのみ Dock が表示されます。hyprbars プラグインは `argvus-hyprland` によってバンドルされ、x86_64 上の Hyprland 0.57.0 ABI 用にビルドされています。ユーザーのホームディレクトリでコンパイルされたものではありません。コンポジタ ABI のアップデート時にはプラグインを再ビルドしてください。コマンド: `argvus windows list --json`、`watch --json`、`position top|bottom`、`restore-all`、および `minimize|restore|activate|maximize|close ADDRESS`。ウィンドウアドレスはリストから取得されます。`position top --persist` はメインバーを再起動せずに設定を保存/適用します。構成および実行時のエラーの詳細はジャーナルに書き込まれます。表示可能なアクションの失敗も翻訳された通知として表示されます。

**Spaced + Floating** では、ウィンドウは外側のギャップと両方のバーによって確保された領域を尊重します。ボーダーとタイトルを含む境界は、同じウィンドウボーダー内にタイトルが配置されます。ARGVUS コントロールを使った最大化は、この領域をマージン付きで埋めます。復元するとサービス再起動後も以前のジオメトリを回復します。フルスクリーンは依然として出力全体を使用します。フローティングウィンドウは重なり合う可能性があります。タイル内の内部ギャップはそれらを分離しません。

プロセス一覧は毎秒更新され、直近の CPU 使用率と常駐メモリの使用率の合計が最も高い 5 件を表示します。

`Super + Backspace` はフェード付きでタスクバーの表示を切り替え、ARGVUS Dock が現在のモードで利用可能な場合は Dock も切り替えます。Dock は Floating Windows では常に利用可能で、Tile Windows では **Tile Windows で表示** が有効な場合にのみ利用可能です。

**ARGVUS Dock** · **Super+Alt+D** · Dock を表示してフォーカスする

ARGVUS Dock が利用可能な場合、**Super+Alt+D** で Dock を表示してキーボードフォーカスを移します。Tile で **Super+Backspace** により非表示にした Dock は、Floating Windows に切り替えると再表示されます。表示ポリシーは両方のモードに適用され、常時表示は両方のモードで画面領域を予約します。最小化と復元は引き続き Floating Windows の機能です。

アプリのアイコンにポインターを合わせると名前が表示されます。クリックしてアプリを起動または表示すると、アイコンが跳ねます。

### ARGVUS Dock Settings

Dock の背景を右クリックして設定を開き、画面の辺、配置、テーマを選びます。常時表示では通常のアイコン寸法と内外の余白を予約します。拡大表示には追加領域を使います。自動非表示やウィンドウの重なりによる非表示では領域を予約しません。設定をリセットしても固定アプリとその順序は保持されます。

設定の動作タブにある表示グループの最初の項目は **Tile Windows で表示**（`/dock/tile_mode`、既定ではオフ）です。`argvus config set /dock/tile_mode true` でも設定でき、実行時に適用されます。「デフォルトに戻す」と `argvus config dock-reset` でオフになります。

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

新しいインストールでは、これらのアプリケーションが既定でドックにピン留めされます：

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

ピン留めされているがインストールされていないアプリケーションは非表示のままになり、位置を保持し、インストールされると表示されます。これらの既定値は新しいインストールと新しいプロファイルに適用され、既存の Dock 設定は変更されません。

Devices、Clipboard、ゴミ箱のドックレットは、アプリケーションの後にこの順序で既定で有効になります。既定の Dock テーマは **ARGVUS Dark** で、拡大表示と起動アニメーションが有効です。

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

#### 起動アニメーション

- バウンスアニメーション · `true`
- バウンスの高さ · `12` px (4–32)
- バウンスの時間 · `450` ms (150–800)

Dock 設定の外観で **ARGVUS Dark** または **ARGVUS Light** を選びます。連続した台座はアイコンの背面に配置され、拡大時にはアイコン列に合わせて広がるため、端のアイコンも台座の上に収まります。アイコン全体が前面に表示され、インジケーターは台座の上に表示されます。

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

ドックレットとそれが開くウィンドウは、1 つのアイコンを共有します。**Clipboard**、**Devices**、Projects をドックレットとして有効にしても、そのウィンドウが Dock にアイコンを追加することはありません。ドックレットには開いているウィンドウの表示が付き、クリックするとウィンドウがアクティブになります。既にフォーカスされている場合は最小化されます。ウィンドウが開いていない場合は、クリックして開きます。

**ゴミ箱**のドックレットは既定で有効です。Dock 設定 → Dock アクセサリで無効にできます。アイコンはゴミ箱が空か満杯かを示し、他のディスクのゴミ箱も含めて数えます。ドックレットの位置や順序に関係なく、常に Dock の最後の項目になります（水平 Dock では右端、縦向きの Dock では下端）。そのため、上へ移動するボタンはありません。クリックするとゴミ箱が ARGVUS Files で開きます。`argvus-files` がインストールされていない場合は、既定のファイルマネージャーで開きます。右クリックで **開く**、**ゴミ箱を空にする**（空のときは無効）、**Dock 設定** が表示されます。空にする操作は必ず確認を求め、キャンセルにフォーカスがあります。項目は完全に削除されます。オプションのパッケージ: `gvfs`（ゴミ箱の状態）と `argvus-files`（ゴミ箱を開く）。

Control Panel で通知の概要を右クリックすると、概要と本文が別々の行としてクリップボードにコピーされます。本文がない場合は概要のみをコピーします。左クリックでは引き続き通知を展開または折りたたみます。
