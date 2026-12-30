---
title: Widget
description: Cấu hình các tiện ích theo dõi hệ thống tùy chọn.
---

`argvus widget-telemetry` cung cấp một bề mặt Quickshell phụ tùy chọn để hiển thị thông tin hệ thống. Các khối hiện tại của nó là **Hệ thống**, **CPU/GPU**, **Bộ nhớ**, **Lưu trữ**, **Quy trình**, **Mạng** và **Phím tắt**. Khối Phím tắt được lưu với khóa `keys` trong tệp trạng thái.

Sử dụng **Control Center → Appearance → Widget Telemetry** để bật giao diện và bật hoặc tắt các khối riêng lẻ. Vô hiệu hóa một khối sẽ ẩn mô-đun theo dõi đó khỏi hồ sơ Quickshell; nó không gỡ cài đặt gói hay ngừng phần còn lại của phiên. Cần gạt chính điều khiển toàn bộ giao diện telemetry.

Thanh tác vụ và tiện ích đo từ xa là các bề mặt độc lập trong tiến trình Quickshell do `argvus-shell.service` quản lý. Dùng `argvus-taskbar.service` và `argvus-widget-telemetry.service` để điều khiển từng bề mặt.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Bộ điều khiển hỗ trợ:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

Dịch vụ là `argvus-widget-telemetry.service` và được quản lý bởi `argvus-session`. Không có nút đặt lại riêng cho từng khối trên trang hiện tại: hãy bật lại khối, hoặc sử dụng quản lý trạng thái được nhà cung cấp hỗ trợ, thay vì chỉnh sửa đầu ra Quickshell đã tạo.

## Độ trong suốt và làm mờ

Sử dụng **Control Center → Appearance → Widget Telemetry** để cấu hình công tắc chính, các phiên thu thập dữ liệu, Độ trong suốt và Làm mờ. Cả hai hiệu ứng đều có công tắc bật riêng và các giá trị `0–100%`. Sử dụng `+` và `-` theo bước 5% và chọn **[ Áp dụng ]**; các giá trị chỉ được áp dụng sau khi xác nhận và được lưu cho chủ đề đang hoạt động.
Sử dụng `↑/↓` để di chuyển giữa các hàng bật và giá trị. Nhấn `Tab` cho **Hành động**, sau đó kích hoạt **[ Áp dụng ]**.

Mô-đun nhiệt độ GPU được hiển thị khi DRM/sysfs cung cấp GPU NVIDIA, AMD hoặc Intel được hỗ trợ và `btop` được cài đặt. Giá trị của nó là nhiệt độ hợp lệ cao nhất có thể gán cho một trong các GPU được phát hiện; khi không có cảm biến nào được hiển thị, nó sẽ hiển thị `N/A`. Nhấp vào nó sẽ mở các bảng chỉ GPU của btop trong Kitty thông qua `argvus tui-terminal` sử dụng hồ sơ `taskbar-monitor`. Nhấn `q` hoặc `Esc` để đóng; tab dưới cùng đã được địa phương hóa hiển thị `Press q to close`. btop 1.4.7 hỗ trợ tối đa sáu hộp GPU. Các chỉ số NVIDIA yêu cầu hỗ trợ GPU btop và NVML; AMD yêu cầu hỗ trợ GPU btop và ROCm SMI; Intel yêu cầu các giao diện sysfs có thể đọc được. Nhiệt độ NVIDIA nouveau, AMD và Intel chỉ xuất hiện khi một cảm biến hwmon liên kết được hiển thị. ARGVUS không thay đổi quyền hay thêm trợ giúp đặc quyền. Gói thanh tác vụ phụ thuộc vào btop; các nhà cung cấp của nhà sản xuất vẫn là tùy chọn.


Biểu tượng tác nhân AI tùy chọn ở nhóm/phải-2 mở menu argvus-ai. Nó được kiểm tra mỗi năm giây và bị ẩn khi trợ lý không có mặt hoặc không có tác nhân nào sẵn có. Claude được cung cấp dưới dạng có thể cài đặt khi mise có mặt. Chọn nó sẽ mở terminal ARGVUS, cài đặt nó trong hồ sơ người dùng hiện tại nếu chưa có, sau đó khởi chạy nó với thư mục nhị phân của nó trong PATH của tiến trình. Không sử dụng hook cài đặt gói. Tải lại thanh để tải cấu hình hệ thống đã cập nhật; các bản sao của người dùng không bị ghi đè.


Trình khởi chạy AI sử dụng nf-md-robot (U+F06A9) với Symbols Nerd Font Mono. Máy chiếu giao diện giữ nó trong nhóm/right-2 cùng với điều khiển micro và âm thanh.

## Bộ chọn chế độ cửa sổ

Biểu tượng cửa sổ trong `group/right-2`, sau khi tiện ích mở rộng, mở một popup GTK với **Cửa sổ xếp gạch (Mặc định)** và **Cửa sổ nổi**. Tùy chọn hiện tại được đánh dấu. Chọn một tùy chọn để áp dụng ngay; nhấn Escape hoặc nhấp ra ngoài để đóng popup. Biểu tượng phản ánh chế độ hiệu quả, với kiểu đang chờ/lỗi khi ứng dụng chưa hoàn tất. Popup theo vị trí thanh tác vụ và chủ đề hiện tại.

Cài đặt được chia sẻ với **Control Center → Desktop & Input → Hyprland → Windows → Mode**. Chế độ nổi ảnh hưởng đến tất cả các cửa sổ ứng dụng trên các màn hình và không gian làm việc. Quay lại chế độ Tile sẽ giữ các cửa sổ vốn đang ở trạng thái nổi. Lựa chọn này được giữ nguyên giữa các lần đăng nhập.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

##

Chế độ nổi thêm một thanh tiêu đề ARGVUS với **Thu nhỏ**, **Phóng to / Khôi phục** và **Đóng** cho các cửa sổ ứng dụng bình thường. Nháy đúp vào thanh tiêu đề sẽ chuyển đổi giữa trạng thái phóng to và khôi phục. Trang trí bổ sung này sẽ ẩn trong chế độ Tile và toàn màn hình. Các ứng dụng tự vẽ các điều khiển của riêng chúng có thể hiển thị cả hai thanh; các điều khiển ARGVUS đồng bộ là có chủ ý.

Trong chế độ cửa sổ nổi, ARGVUS Dock nhóm ứng dụng và hiển thị các mục đã ghim trong Shell dùng chung. Chỉnh vị trí và chế độ hiển thị trong Trung tâm điều khiển. Kéo một biểu tượng để sắp xếp lại: các biểu tượng khác nhường chỗ trong khi bạn kéo. Thứ tự các mục đã ghim được lưu. Các ứng dụng đang mở chưa ghim cũng có thể sắp xếp lại với nhau, nhưng thứ tự đó chỉ có hiệu lực trong phiên làm việc này. **Khoá** trong menu Dock sẽ ngăn việc sắp xếp lại.

Biểu tượng chế độ cửa sổ bị ẩn theo mặc định; bật tại Control Center → Appearance → Taskbar → Icons → Optional modules.

Việc thu gọn sử dụng không gian làm việc `special:argvus-minimized` đã được dành riêng. Không sử dụng không gian làm việc đó một cách thủ công. Quá trình `argvus windows service` ghi nhận danh tính, không gian làm việc/màn hình gốc, hình học, chế độ toàn màn hình/tối đa hóa và trạng thái ghim trong một đăng ký thời gian chạy cụ thể cho từng phiên bản compositor dưới `$XDG_RUNTIME_DIR/argvus`. Bản ghi tồn tại sau khi dịch vụ khởi động lại hoặc tải lại cấu hình, nhưng không vượt quá các phiên bản compositor. Đóng cửa sổ sẽ xóa bản ghi của nó. Nếu một màn hình biến mất, việc khôi phục sẽ sử dụng một đầu ra có sẵn. Thanh phục hồi bị mất hoặc thất bại sẽ ngăn việc thu gọn mới; việc khôi phục thất bại sẽ giữ lại bản ghi và thanh phục hồi.

Phiên làm việc sở hữu `argvus-windows.service` và `argvus-window-bar.service`. Cái sau lưu trữ Dock; trong Tile, Dock chỉ được hiển thị khi bật **Hiển thị trong Tile Windows**. Plugin hyprbars được đóng gói bởi `argvus-hyprland`, được xây dựng cho ABI Hyprland 0.57.0 trên x86_64; nó không được biên dịch trong thư mục nhà của người dùng. Xây dựng lại plugin với cập nhật ABI trình hợp nhất.

Commands: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all`, và `minimize|restore|activate|maximize|close ADDRESS`. Các địa chỉ cửa sổ được lấy từ danh sách. `position top --persist` lưu/truyền sở thích mà không cần khởi động lại thanh chính. Chi tiết cấu hình và lỗi thời gian chạy được ghi vào nhật ký; các thất bại hành động hiển thị cũng hiện thông báo đã được dịch.

Trong **Spaced + Floating**, các cửa sổ tuân theo khoảng trống bên ngoài và các khu vực được cả hai thanh dành riêng. Phạm vi bao gồm viền và tiêu đề, nằm bên trong cùng một viền cửa sổ. Phóng to thông qua điều khiển ARGVUS sẽ lấp đầy khu vực này với các lề; khôi phục sẽ lấy lại hình học trước đó, bao gồm cả sau khi khởi động lại dịch vụ. Toàn màn hình vẫn sử dụng toàn bộ đầu ra. Các cửa sổ nổi có thể chồng lên nhau; khoảng trống bên trong khi xếp gạch không tách chúng ra.

Danh sách cập nhật mỗi giây và hiển thị năm tiến trình có tổng tỷ lệ sử dụng CPU gần đây và tỷ lệ bộ nhớ thường trú cao nhất.

`Super + Backspace` ẩn và hiện thanh tác vụ với hiệu ứng mờ dần và, khi ARGVUS Dock khả dụng ở chế độ hiện tại, cả Dock. Dock luôn khả dụng trong Floating Windows; trong Tile Windows, Dock chỉ khả dụng khi bật **Hiển thị trong Tile Windows**.

**ARGVUS Dock** · **Super+Alt+D** · Hiện và chuyển tiêu điểm đến Dock

Khi ARGVUS Dock khả dụng, **Super+Alt+D** hiện Dock và chuyển tiêu điểm bàn phím sang Dock. Chuyển sang Floating Windows sẽ hiện lại Dock đã bị ẩn bằng **Super+Backspace** trong Tile. Các chính sách hiển thị áp dụng ở cả hai chế độ; Luôn hiện sẽ dành chỗ trên màn hình ở cả hai chế độ. Thu nhỏ và khôi phục vẫn là tính năng của Floating Windows.

Di chuột lên biểu tượng ứng dụng để xem tên. Khi nhấp để mở hoặc hiển thị ứng dụng, biểu tượng sẽ nảy lên.

### ARGVUS Dock Settings

Nhấp chuột phải vào nền Dock để mở cài đặt. Chọn cạnh màn hình, căn chỉnh và giao diện. Chế độ luôn hiện dành chỗ cho kích thước biểu tượng thông thường, khoảng đệm và lề ngoài. Hiệu ứng phóng đại dùng vùng bổ sung. Chế độ tự ẩn và ẩn khi chồng lấp không dành chỗ. Đặt lại tùy chọn vẫn giữ các ứng dụng đã ghim và thứ tự.

Mục đầu tiên của nhóm hiển thị trong tab hành vi là **Hiển thị trong Tile Windows** (`/dock/tile_mode`, mặc định tắt). Cùng tùy chọn này đặt bằng `argvus config set /dock/tile_mode true`, áp dụng ngay khi chạy và được tắt bởi Đặt lại mặc định cũng như `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Trong cài đặt mới, các ứng dụng này được ghim vào Dock theo mặc định:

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

Ứng dụng đã ghim nhưng chưa cài đặt sẽ ẩn, giữ nguyên vị trí và hiện ra khi được cài đặt. Các mặc định này áp dụng cho cài đặt mới và hồ sơ mới; cấu hình Dock hiện có không bị thay đổi.

Các docklet Devices, Clipboard và Thùng rác được bật theo mặc định, theo thứ tự này, sau các ứng dụng. Giao diện Dock mặc định là **ARGVUS Dark**, với phóng to biểu tượng và hoạt ảnh khởi chạy được bật.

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

#### Hiệu ứng khởi chạy

- Hiệu ứng nảy · `true`
- Độ cao nảy · `12` px (4–32)
- Thời lượng nảy · `450` ms (150–800)

Chọn **ARGVUS Dark** hoặc **ARGVUS Light** trong Cài đặt Dock → Giao diện. Đế liền nằm phía sau và mở rộng theo hàng biểu tượng khi phóng to, giữ các biểu tượng hai bên trên đế. Biểu tượng luôn hiện đầy đủ ở lớp trước. Chỉ báo nằm trên đế.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Docklet và cửa sổ mà nó mở dùng chung một biểu tượng. Khi **Clipboard**, **Devices** hoặc Projects được bật làm docklet, cửa sổ của nó không thêm biểu tượng thứ hai vào Dock: docklet hiển thị chỉ báo cửa sổ đang mở, và nhấp vào đó sẽ kích hoạt cửa sổ, hoặc thu nhỏ nếu cửa sổ đã có tiêu điểm. Nếu cửa sổ chưa mở, nhấp vào docklet sẽ mở nó.

Docklet **Thùng rác** bật theo mặc định; có thể tắt trong Cài đặt Dock → Tiện ích Dock. Biểu tượng cho biết thùng rác đang trống hay đầy, và cũng tính thùng rác của các ổ đĩa khác. Nó luôn là mục cuối cùng của Dock, ở đầu bên phải hoặc phía dưới của Dock dọc, bất kể vị trí hay thứ tự của docklet, nên không có nút di chuyển lên. Nhấp vào sẽ mở thùng rác trong ARGVUS Files, hoặc trong trình quản lý tệp mặc định nếu chưa cài `argvus-files`. Nhấp chuột phải có các mục **Mở**, **Dọn sạch thùng rác** (bị vô hiệu khi thùng rác trống) và **Cài đặt Dock**. Dọn sạch luôn yêu cầu xác nhận, với **Hủy** được chọn sẵn, và xóa vĩnh viễn các mục. Gói tùy chọn: `gvfs` (trạng thái thùng rác) và `argvus-files` (mở thùng rác).

Trong Control Panel, nhấp chuột phải vào phần tóm tắt thông báo để sao chép phần tóm tắt và nội dung vào bảng tạm trên các dòng riêng. Nếu không có nội dung, chỉ phần tóm tắt được sao chép. Nhấp chuột trái vẫn mở rộng hoặc thu gọn thông báo.
