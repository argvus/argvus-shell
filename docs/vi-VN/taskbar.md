---
title: Thanh tác vụ
description: Sử dụng thanh tác vụ Quickshell ARGVUS.
---

Di chuột lên mục trên thanh tác vụ để xem chi tiết. Ngày hiển thị các sự kiện hôm nay nếu có, còn giờ hiển thị báo thức và bộ hẹn giờ của ARGVUS Clock. Thao tác bấm giữ nguyên.

Thanh tác vụ và tiện ích đo từ xa là các bề mặt độc lập trong tiến trình Quickshell do `argvus-shell.service` quản lý. Dùng `argvus-taskbar.service` và `argvus-widget-telemetry.service` để điều khiển từng bề mặt.

Nó truyền đạt các không gian làm việc, trạng thái cửa sổ đang được tập trung, truy cập đồng hồ và lịch, mạng, Bluetooth, âm thanh/phương tiện, thông báo, lưu trữ, ghi âm, giữ máy thức và các hành động nguồn/phiên. Các mô-đun trạng thái chính xác có thể bị ảnh hưởng bởi các nhà cung cấp và phần cứng đã được cài đặt.

Biểu tượng bên trái mở `argvus launcher`. Nó bị vô hiệu hóa theo mặc định. Khi được bật, nó sẽ theo chủ đề đang kích hoạt: bản dựng chủ đề sẽ hiển thị nó bằng màu nổi bật của chủ đề (`taskbar/menu.svg`, từ mẫu `taskbar-menu` của gói này), trong khi các chủ đề ARGVUS Dark/ARGVUS Light tích hợp sẵn sử dụng `menu-default-dark.svg`/`menu-default-light.svg` (cả hai được cung cấp bởi `argvus-branding`). Sử dụng **Control Center → Appearance → Taskbar → Icons → Launcher** để bật/tắt hoặc chọn hình ảnh biểu tượng tùy chỉnh, điều này sẽ ghi đè lên biểu tượng của chủ đề.

Thanh tác vụ không phải là Bảng điều khiển. Thanh này truyền đạt trạng thái và tình trạng liên tục của màn hình; Bảng điều khiển là một bề mặt hành động nhanh có thể mở rộng. Các cửa sổ pop-up của lịch và thiết bị có thể tháo rời là các ứng dụng/bề mặt đi kèm, không phải thanh tác vụ riêng biệt.

Clicking **Memory** or **CPU** opens

bên trong bảng điều khiển màn hình ARGVUS theo chủ đề, với tiêu đề `btop` và chân trang `ARGVUS`. Tab Kitty phía dưới hiển thị gợi ý `Esc Close` đã bản địa hóa. Nhấn `Press q to close` hoặc `q` để đóng. Mô-đun nhiệt độ CPU mở ra phần tổng quan `Esc` trực tiếp, được nhóm theo chip. Mô-đun nhiệt độ GPU xuất hiện khi có sẵn GPU được hỗ trợ và `argvus sensors`; nó hiển thị nhiệt độ GPU cao nhất có thể quy cho hoặc `btop` `N/A` và việc nhấp vào nó sẽ mở các bảng btop chỉ dành cho GPU trong cùng một khung theo chủ đề. btop hỗ trợ tối đa sáu hộp GPU. Số liệu NVIDIA cần hỗ trợ GPU và số liệu NVML, AMD cần ROCm SMI và số liệu Intel cần giao diện sysfs có thể đọc được. Nhiệt độ GPU chỉ được hiển thị khi hệ thống hiển thị kết quả đọc được liên kết với thiết bị đó; Intel nhiệt độ không có sẵn từ btop 1.4.7. Khi btop không thể hiển thị hộp GPU do thiếu hỗ trợ hoặc nhà cung cấp, bảng ARGVUS sẽ báo cáo rằng không có số liệu. ARGVUS không thay đổi quyền của hệ thống.

**Tiêu đề cửa sổ giám sát**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## Vị trí và khoảng cách

Vị trí mặc định là cạnh trên trong chế độ dock. Trung tâm điều khiển hiển thị vị trí thanh tác vụ và lề thanh tác vụ/vỏ dưới **Appearance → Taskbar → Position** và **Spaces**, và nhóm tiện ích dưới **Appearance → Taskbar → Icons**. Trạng thái bố cục lưu giữ các lề độc lập ở trên, trái, phải và dưới. Chế độ dính mặc định lề dưới là `2` và giữ thanh gần cạnh; Chế độ giãn cách sử dụng lề vỏ `18` đơn vị mặc định.


Bộ điều khiển vị trí thanh tác vụ hiện đang chọn **Trên cùng** hoặc **Dưới cùng**. Bốn lề độc lập điều khiển khoảng cách của thanh so với mỗi cạnh màn hình. Nhóm tiện ích có thể sử dụng hành vi **Tự động** hoặc **Luôn mở rộng**. Việc có sẵn module vẫn phụ thuộc vào nhà cung cấp và phần cứng đã cài đặt, vì vậy việc thiếu chỉ số Bluetooth, độ sáng hoặc lưu trữ không được tạo ra bằng cách thay đổi khoảng cách thanh.

**Chiều cao** đặt chiều cao thanh tác vụ thành 24 (mặc định), 28, 32 hoặc 36 pixel. **Viền** bật hoặc tắt viền thanh tác vụ và đặt độ dày của nó thành 1, 2 hoặc 3 pixel. Độ dày này áp dụng cho cửa sổ thanh tác vụ, các nhóm `right-0`, `right-1`, `focus` và `right-2`, cũng như viền của trình phát MPRIS. Không gian làm việc đang hoạt động hiển thị màu đảo ngược trên nền hình chữ nhật. Chú giải dùng màu sắc và phông chữ của chủ đề đang hoạt động. Khi viền tắt, những viền đó được ghi là `0px`. Cả hai đều là bản nháp trong **Trung tâm điều khiển → Giao diện → Thanh tác vụ** cho đến khi **[ Áp dụng ]** được chọn.

**Trung tâm điều khiển → Giao diện → Thanh tác vụ → Biểu tượng → Mô-đun tùy chọn** điều khiển việc hiển thị của các mô-đun trạng thái và hành động tùy chọn. Các không gian làm việc, tiêu đề cửa sổ đang tập trung, Cài đặt và Nguồn vẫn sẵn có. **Hiển thị không gian làm việc** chọn nhãn không gian làm việc (mặc định) hoặc biểu tượng ứng dụng. Trình phát MPRIS hiển thị chi tiết bài hát trong chú giải công cụ của chúng; trình phát không còn sử dụng nhịp màu liên tục nữa.

## Độ trong suốt và làm mờ

Sử dụng **Trung tâm điều khiển → Giao diện → Thanh tác vụ** để cấu hình Biểu tượng tiện ích, Độ trong suốt và Làm mờ. Độ trong suốt và Làm mờ mỗi cái đều có công tắc bật/tắt và một giá trị `0–100%`. Thay đổi giá trị bằng `+` và `-` theo bước 5%; các thay đổi là dự thảo cho đến khi **[ Áp dụng ]** được chọn. Chủ đề mới mặc định cả hai hiệu ứng đều bật ở `50%`.
Sử dụng `↑/↓` để di chuyển giữa các hàng bật và giá trị. Nhấn `Tab` cho **Hành động**, sau đó kích hoạt **[ Áp dụng ]**.

## Cấu hình và ghi đè

The taskbar configuration is owned by


## Cửa sổ và các bảng

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## Đồng hồ và Tập trung

Module thời gian (`clock#time`) mở hoặc ẩn cửa sổ bật lên ARGVUS Clock và truyền tọa độ nhấp gốc của nó để có thể căn chỉnh với thanh tác vụ và màn hình đã nhấp. Chỉ báo Focus có nhóm `focus` riêng nằm giữa nhóm mạng/hiệu suất (`right-1`) và ngày/giờ (`right-0`). Nó chạy `argvus focus status --taskbar --follow` mà không tải GTK: khi nhàn rỗi, nó hiển thị biểu tượng hẹn giờ, và trong giai đoạn tập trung hoặc nghỉ, nó thêm `MM:SS` còn lại; màu sắc của nó xác định giai đoạn và trạng thái tạm dừng. Di chuột lên chỉ báo sẽ mở bảng Focus Morphing được nhúng. Bảng đóng sau năm giây kể từ khi con trỏ rời cả chỉ báo lẫn bảng; nhấp vào chỉ báo vẫn chuyển đổi trạng thái bảng. Cả hai cửa sổ bật lên cũng đóng bằng **Esc** hoặc nhấp ra ngoài.

## Đang tải lại

Dịch vụ chính là `argvus-taskbar.service`. Khi một thay đổi cấu hình được ghi chép yêu cầu tải lại thủ công, hãy sử dụng bộ điều khiển phiên:

```sh
argvus sessionctl restart taskbar
```

 for the installed and user paths.cho các đường dẫn đã cài đặt và người dùng.(/docs/argvus-shell/) path.

Các tiện ích sụp xuống thành một bộ mở rộng ở chế độ di chuột và hiển thị các điều khiển được bật khi con trỏ vào. Hiển thị khay hệ thống kiểm soát các biểu tượng ứng dụng nền; khay trống không có biểu tượng hiển thị. Trình bày biểu tượng không gian làm việc hiển thị các biểu tượng ứng dụng cho các cửa sổ đang mở cùng với nhãn không gian làm việc. Các không gian làm việc dự án

##

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

Mô-đun **Cập nhật Trạng thái** có nhóm riêng nằm giữa Tiện ích và mạng/hiệu suất và hiển thị số lượng gói cập nhật có sẵn. Nó kiểm tra các kho chính thức khi khởi động và mỗi giờ bằng `checkupdates` (từ `pacman-contrib`), mà không nâng cấp gói. **Kiểm tra AUR** mặc định tắt; khi bật, nó kiểm tra với `paru` hoặc `yay`. Khi khởi động, mô-đun hiển thị kết quả đã biết gần nhất được lưu trong `$XDG_CACHE_HOME/argvus/taskbar/update-status/` (thường là `~/.cache/argvus/taskbar/update-status/`), thay vì `0?` màu đỏ trong khi mạng chưa sẵn sàng; các gói đã nâng cấp hoặc gỡ bỏ kể từ đó sẽ không được đếm. Mỗi lần kiểm tra thành công đều cập nhật kết quả đã lưu. Khi một lần kiểm tra thất bại và có kết quả đã lưu, số lượng giữ màu bình thường, chú giải công cụ hiển thị lỗi bên cạnh nguồn đó, và một lần kiểm tra mới chạy sau 30 giây. Chú giải công cụ tách các nguồn và báo cáo lỗi. `?` màu đỏ nghĩa là tổng số chưa đầy đủ; nó chỉ xuất hiện khi một nguồn thất bại và không có kết quả đã lưu, hoặc khi **Kiểm tra AUR** bật nhưng cả `paru` và `yay` đều chưa được cài đặt. Nhấp vào mô-đun để mở các bản cập nhật chính thức trong Gói. Cấu hình cả hai tùy chọn dưới **Biểu tượng → Mô-đun tùy chọn** và áp dụng bản nháp thanh tác vụ. Mô-đun được bật theo mặc định.

Chỉ báo mạng trên thanh tác vụ theo dõi các sự kiện của NetworkManager sử dụng `argvus networkctl taskbar --follow`, với một bản chụp ban đầu và tự động kết nối lại giám sát. Nó không còn chờ khoảng thời gian kiểm tra 10 giây nữa. Kết nối, truy cập Internet hạn chế và ngắt kết nối vẫn là các trạng thái khác nhau. Trạng thái Wi-Fi đọc các điểm truy cập đã lưu mà không yêu cầu quét. `argvus networkctl taskbar` phát ra một bản chụp Taskbar JSON duy nhất.

Chỉ báo thông báo theo dõi chế độ Không làm phiền của Dunst bằng `argvus notifications taskbar --follow`. Khi không thể theo dõi sự kiện, thanh tác vụ chạy lệnh kiểm tra trạng thái hiện có mỗi hai giây.

Chỉ báo ghi hình nhận trạng thái từ `argvus capture video status --taskbar --follow`, mỗi thay đổi là một dòng JSON. Khi không thể theo dõi sự kiện, thanh tác vụ chạy `argvus capture video status` mỗi giây một lần. Chú thích cũng cho biết khi nào micrô đang được ghi. Xem [ARGVUS Capture](/docs/components/argvus-capture/).

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

Sau khi thao tác gói trong Control Center kết thúc (gồm nâng cấp chính thức và AUR), thanh tác vụ tự động kiểm tra các bản cập nhật còn lại mà không khởi động lại. Việc kiểm tra cũng diễn ra sau lỗi vì một số gói có thể đã thay đổi. Kiểm tra hàng giờ vẫn hoạt động để phát hiện các thao tác ngoài Control Center.

### Điều hướng theo màn hình

Trước/sau chỉ duyệt vòng các không gian hiện có trên màn hình đang được chọn: số trước, rồi tên và dự án theo tên gốc. Cuộn trên thanh tác vụ dùng màn hình dưới con trỏ. Không gian đặc biệt bị loại và tạm dừng chu kỳ khi mở. Phím tắt số giữ ID toàn cục. Phân công vẫn ở `/displays/workspaces`.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

Bảng tạm được bật mặc định và mở từ nhóm tiện ích trên thanh tác vụ. Để dừng ghi lại văn bản và hình ảnh, bỏ chọn mục này trong Control Center → Appearance → Taskbar → Icons → Optional modules rồi chọn Apply. Biểu tượng sẽ ẩn và chỉ có thể mở lại lịch sử sau khi bật lại. Các mục đã lưu vẫn được giữ.

Nội dung phát trong trình duyệt chỉ xuất hiện khi trình phát xác định Spotify là nguồn. Chú giải khi di chuột không có viền. Nhấp chuột phải vào trình phát để kích hoạt cửa sổ của nó, kể cả khi ở không gian làm việc khác; nếu không có cửa sổ nào khớp với trình phát, hành động trước đó sẽ được thực hiện.

Nếu kiểm tra thất bại, thanh tác vụ thử lại sau 30 giây.

Nhấp biểu tượng bộ nhớ tạm hoặc tác nhân AI trên thanh tác vụ để mở bảng. Nhấp lại cùng biểu tượng để đóng.

Khi cửa sổ đang được chọn thuộc trình phát hiển thị trên thanh, tiêu đề cửa sổ được ẩn để tránh trùng lặp. Trong trình duyệt, tiêu đề chỉ được ẩn khi xác định được bản nhạc hiện tại.

Nhấp trái biểu tượng khay để kích hoạt ứng dụng và tập trung cửa sổ tương ứng, kể cả ở không gian làm việc khác. Nhấp phải mở trình đơn ứng dụng nếu có; nhấp giữa và cuộn vẫn thực hiện thao tác của ứng dụng.

The taskbar Control Panel button, the shortcut, and the IPC command open the interactive Morphing panel inside the taskbar process; Esc or clicking outside closes it.

## Xem trước trên thanh tác vụ

Focus và Clock được tích hợp sẵn vào thanh tác vụ. Di chuột qua giờ để mở Clock. Các bảng dùng chủ đề của thanh tác vụ và tùy chọn ứng dụng. Lệnh không có tọa độ dùng màn hình đang hoạt động. Nếu kết nối thất bại, cửa sổ GTK sẽ mở. Di chuột qua ngày sẽ mở lịch tích hợp; nhấp vào ngày sẽ bật hoặc tắt lịch. Bảng đóng sau năm giây kể từ khi con trỏ rời cả nút lẫn bảng. Ba bảng dùng chung các nút, thẻ và ô nhập, và mỗi nút đều có viền. Màu sắc và góc theo chủ đề đang dùng: ở chế độ Sticky góc vuông, trừ khi thiết lập bo góc toàn cục của Control Center bật góc tròn; ở chế độ Spaced góc tròn. Với Đồng hồ, cửa sổ GTK dự phòng chỉ mở khi nhấp hoặc chạy lệnh mở.

Lịch tích hợp có lưới tháng gọn, chương trình bên cạnh trên màn hình rộng và lối tắt có biểu tượng cho các thao tác lịch. Phần cài đặt vẫn mở trong ba giây sau khi chuyển trang và trong suốt thời gian danh sách ngôn ngữ đang mở.

Khi thu nhỏ cửa sổ ở chế độ Floating Windows, không gian làm việc ban đầu vẫn có thể được mở bằng nút trên thanh tác vụ của màn hình chứa cửa sổ đó.

## Trình tạo mật khẩu

Tiện ích · Đặc vụ · `argvus password-generator` · `Super + Shift + P`

Control Center → Diện mạo → Thanh tác vụ → Biểu tượng → Mô- đun tùy chọn → Trình tạo mật khẩu · `/taskbar/icons/password_generator_enabled` = `true`

Biểu tượng ứng dụng trong không gian làm việc dùng biểu tượng đã đăng ký khi cửa sổ khớp với mục desktop.

### Công cụ hỗ trợ

`argvus-assistive-tools` · Trình đọc màn hình (Orca) · Nhận dạng giọng nói (Whisper)

Dùng `Tab` và `Shift+Tab` để di chuyển giữa các điều khiển, và `Esc` để đóng bảng.

## ARGVUS Wellness

Tiện ích · `argvus wellness` · Nhấp chuột phải: `argvus wellness pause --toggle`

Control Center → Diện mạo → Thanh tác vụ → Biểu tượng → Mô- đun tùy chọn → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

Biểu tượng này tắt theo mặc định và chỉ hiện khi đã cài gói tùy chọn `argvus-wellness`. Màu của biểu tượng theo trạng thái nhắc nhở: màu thường khi nhắc nhở đang chạy, màu nhấn khi có nhắc nhở trên màn hình, màu tạm dừng khi đang tạm dừng, và màu nhạt khi dịch vụ đã dừng. Chú thích hiển thị nhắc nhở kế tiếp và thời gian, nhắc nhở trên màn hình (hoặc trạng thái tạm dừng hay đã dừng), và lượng nước hôm nay. Nhấp chuột trái để mở ARGVUS Wellness. Nhấp chuột phải để tạm dừng hoặc tiếp tục nhắc nhở, và khởi động dịch vụ nếu đang dừng. Thanh tác vụ đọc trạng thái bằng `argvus wellness status --taskbar --follow`; việc đọc trạng thái không bao giờ khởi động dịch vụ.
