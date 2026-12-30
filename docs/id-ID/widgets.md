---
title: Widget
description: Konfigurasikan widget telemetri sistem opsional.
---

argvus widget-telemetry menyediakan permukaan Quickshell tambahan opsional untuk informasi sistem. Blok saat ini adalah **Sistem**, **CPU/GPU**, **Memori**, **Penyimpanan**, **Proses**, **Jaringan**, dan **Pintasan**. Blok Pintasan disimpan dengan kunci keys dalam file status.

Gunakan **Control Center → Appearance → Widget Telemetry** untuk mengaktifkan tampilan dan menyalakan atau mematikan blok individu. Menonaktifkan sebuah blok menyembunyikan modul telemetri tersebut dari profil Quickshell; ini tidak mencopot pemasangan paket atau menghentikan sisa sesi. Saklar utama mengontrol tampilan telemetri secara keseluruhan.

Block selection is canonical in

Bilah tugas dan widget telemetri adalah permukaan independen dalam proses Quickshell yang dikelola `argvus-shell.service`. Gunakan `argvus-taskbar.service` dan `argvus-widget-telemetry.service` untuk mengontrol masing-masing permukaan.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Pengontrol mendukung:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

Bilah tugas dan widget telemetri adalah permukaan independen dalam proses Quickshell yang dikelola `argvus-shell.service`. Gunakan `argvus-taskbar.service` dan `argvus-widget-telemetry.service` untuk mengontrol masing-masing permukaan.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Layanannya adalah `argvus-widget-telemetry.service` dan dikelola oleh `argvus-session`. Tidak ada tombol reset per-blok terpisah di halaman saat ini: aktifkan blok lagi, atau gunakan manajemen status yang didukung penyedia, bukannya mengedit output Quickshell yang dihasilkan.

## Transparansi dan blur

Gunakan **Control Center → Appearance → Widget Telemetry** untuk mengonfigurasi saklar utama, sesi telemetri, Transparansi, dan Blur. Kedua efek memiliki saklar aktif yang independen dan nilai `0–100%`. Gunakan `+` dan `-` dalam langkah 5% dan pilih **[ Apply ]**; nilai hanya diterapkan setelah konfirmasi dan disimpan untuk tema yang aktif.
Gunakan `↑/↓` untuk berpindah antara baris enable dan value. Tekan `Tab` untuk **Tindakan**, kemudian aktifkan **[ Terapkan ]**.

Modul suhu GPU ditampilkan ketika DRM/sysfs mengekspos GPU NVIDIA, AMD, atau Intel yang didukung dan `btop` terpasang. Nilainya adalah suhu valid tertinggi yang dapat dikaitkan dengan salah satu GPU yang terdeteksi; ketika tidak ada sensor yang diekspos, itu menunjukkan `N/A`. Mengkliknya membuka panel btop khusus GPU di Kitty melalui `argvus tui-terminal` menggunakan profil `taskbar-monitor`. Tekan `q` atau `Esc` untuk menutup; tab bawah yang dilokalkan menampilkan `Press q to close`. btop 1.4.7 mendukung hingga enam kotak GPU. Metrik NVIDIA memerlukan dukungan GPU btop dan NVML; AMD memerlukan dukungan GPU btop dan ROCm SMI; Intel memerlukan antarmuka sysfs yang dapat dibaca. Suhu NVIDIA nouveau, AMD, dan Intel muncul hanya ketika sensor hwmon yang terhubung diekspos. ARGVUS tidak mengubah izin atau menambahkan pembantu dengan hak istimewa. Paket taskbar bergantung pada btop; penyedia produsen tetap opsional.


Ikon agen AI opsional di grup/kanan-2 membuka menu argvus-ai. Ikon ini diperiksa setiap lima detik dan disembunyikan ketika pembantu tidak ada atau tidak ada agen yang tersedia. Claude ditawarkan sebagai yang dapat diinstal ketika mise hadir. Memilihnya membuka terminal ARGVUS, menginstalnya di profil pengguna saat ini jika belum ada, lalu meluncurkannya dengan direktori biner di PATH proses. Tidak ada hook instalasi paket yang digunakan. Muat ulang bar untuk memuat konfigurasi sistem yang diperbarui; salinan pengguna tidak ditimpa.


Peluncur AI menggunakan nf-md-robot (U+F06A9) dengan Symbols Nerd Font Mono. Proyektor tampilan mempertahankannya di group/right-2 bersama dengan mikrofon dan kontrol audio.

## Pemilih mode jendela

Ikon jendela di `group/right-2`, setelah utilitas expander, membuka popup GTK dengan **Tile Windows (Default)** dan **Floating Windows**. Preferensi saat ini ditandai. Pilih opsi untuk menerapkannya segera; menekan Escape atau mengklik di luar akan menutup popup. Ikon mencerminkan mode yang berlaku, dengan gaya tertunda/eror ketika aplikasi belum selesai. Popup mengikuti posisi taskbar dan tema saat ini.

Pengaturan dibagikan dengan **Control Center → Desktop & Input → Hyprland → Windows → Mode**. Floating memengaruhi semua jendela aplikasi di semua monitor dan ruang kerja. Kembali ke Tile mempertahankan jendela yang awalnya dalam mode floating. Pilihan ini bertahan antara login.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Tombol jendela dan bilah aplikasi

Mode mengambang menambahkan bilah judul ARGVUS dengan **Perkecil**, **Perbesar / Pulihkan**, dan **Tutup** pada jendela aplikasi normal. Klik ganda pada bilah judul akan mengubah status perbesaran. Dekorasi tambahan ini disembunyikan pada mode Tile dan layar penuh. Aplikasi yang menampilkan kontrolnya sendiri mungkin menampilkan kedua bilah; kontrol ARGVUS yang seragam adalah sengaja.

Dalam mode mengambang, ARGVUS Dock mengelompokkan aplikasi dan menampilkan item yang disematkan dalam Shell bersama. Atur posisi dan visibilitas di Pusat Kontrol. Seret ikon untuk mengubah urutannya: ikon lain bergeser memberi ruang selama diseret. Urutan item yang disematkan disimpan. Aplikasi terbuka yang tidak disematkan juga dapat diubah urutannya di antara sesamanya, tetapi urutan itu hanya berlaku untuk sesi ini. **Kunci** di menu Dock mencegah pengubahan urutan.

Ikon mode jendela tersembunyi secara default; aktifkan di Control Center → Appearance → Taskbar → Icons → Optional modules.

Minimisasi menggunakan workspace cadangan `special:argvus-minimized`. Jangan gunakan workspace itu secara manual. Proses `argvus windows service` mencatat identitas, workspace/monitor asli, geometri, layar penuh/maksimalisasi, dan status pin dalam registry runtime spesifik-instansi compositor di bawah `$XDG_RUNTIME_DIR/argvus`. Catatan tetap ada saat layanan dimulai ulang atau konfigurasi dimuat ulang, tetapi tidak melintasi sesi compositor. Menutup jendela menghapus catatannya. Jika sebuah monitor hilang, pemulihan menggunakan output yang tersedia. Bar pemulihan yang hilang atau gagal mencegah minimisasi baru; pemulihan yang gagal mempertahankan catatan dan bar pemulihan.

Sesi memiliki `argvus-windows.service` dan `argvus-window-bar.service`. Yang terakhir menampung Dock; di Tile, Dock hanya ditampilkan saat **Tampilkan di Tile Windows** diaktifkan. Plugin hyprbars dibundel oleh `argvus-hyprland`, dibuat untuk Hyprland 0.57.0 ABI di x86_64; itu tidak dikompilasi di direktori home pengguna. Bangun ulang plugin dengan pembaruan ABI compositor.

Commands: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all`, dan `minimize|restore|activate|maximize|close ADDRESS`. Alamat jendela berasal dari daftar. `position top --persist` menyimpan/memproyeksikan preferensi tanpa memulai ulang bilah utama. Detail konfigurasi dan kesalahan runtime dicatat di jurnal; kegagalan tindakan yang terlihat juga menampilkan notifikasi yang diterjemahkan.

Dalam **Spaced + Floating**, jendela menghormati celah luar dan area yang dicadangkan oleh kedua bilah. Batas mencakup border dan judul, yang berada di dalam border jendela yang sama. Memaksimalkan melalui kontrol ARGVUS mengisi area ini dengan margin; memulihkan mengembalikan geometri sebelumnya, termasuk setelah restart layanan. Layar penuh tetap menggunakan seluruh output. Jendela mengambang bisa saling tumpang tindih; celah dalam pada tiling tidak memisahkan mereka.

Daftar diperbarui setiap detik dan menampilkan lima proses dengan jumlah persentase penggunaan CPU terkini dan memori residen tertinggi.

`Super + Backspace` menyembunyikan dan menampilkan bilah tugas dengan efek fade dan, jika ARGVUS Dock tersedia di mode saat ini, juga Dock. Dock selalu tersedia di Floating Windows; di Tile Windows hanya tersedia jika **Tampilkan di Tile Windows** diaktifkan.

**ARGVUS Dock** · **Super+Alt+D** · Tampilkan dan fokuskan Dock

Jika ARGVUS Dock tersedia, **Super+Alt+D** menampilkannya dan memindahkan fokus keyboard. Beralih ke Floating Windows menampilkan kembali Dock yang disembunyikan dengan **Super+Backspace** di Tile. Kebijakan visibilitas berlaku di kedua mode; Selalu terlihat menyediakan ruang di kedua mode. Minimisasi dan pemulihan tetap merupakan fitur Floating Windows.

Arahkan kursor ke ikon aplikasi untuk melihat namanya. Saat ikon diklik untuk membuka atau menampilkan aplikasi, ikon akan memantul.

### ARGVUS Dock Settings

Klik kanan latar Dock untuk membuka pengaturan. Pilih tepi layar, perataan, dan tema. Mode selalu terlihat menyediakan ruang untuk ukuran ikon normal beserta bantalan dan margin luar. Pembesaran memakai area tambahan. Sembunyi otomatis dan kebijakan tumpang tindih tidak mencadangkan ruang. Mengatur ulang preferensi mempertahankan aplikasi tersemat dan urutannya.

Item pertama dalam grup visibilitas pada tab perilaku adalah **Tampilkan di Tile Windows** (`/dock/tile_mode`, nonaktif secara default). Preferensi yang sama diatur dengan `argvus config set /dock/tile_mode true`, diterapkan saat runtime, dan dinonaktifkan oleh Atur ulang default serta `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Pada instalasi baru, aplikasi ini sudah disematkan di Dock secara default:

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

Aplikasi yang disematkan tetapi belum terpasang tetap tersembunyi, mempertahankan posisinya, dan muncul saat dipasang. Default ini berlaku untuk instalasi baru dan profil baru; konfigurasi Dock yang sudah ada tidak diubah.

Docklet Devices, Clipboard, dan Tempat sampah diaktifkan secara default, dengan urutan tersebut setelah aplikasi. Tema Dock default adalah **ARGVUS Dark**, dengan pembesaran dan animasi peluncuran aktif.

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

#### Animasi peluncuran

- Animasi pantulan · `true`
- Tinggi pantulan · `12` px (4–32)
- Durasi pantulan · `450` ms (150–800)

Pilih **ARGVUS Dark** atau **ARGVUS Light** di Pengaturan Dock → Tampilan. Alas berada di belakang ikon dan melebar mengikuti baris saat diperbesar agar ikon di sisi tetap berada di atas alas. Ikon tetap terlihat utuh di latar depan. Indikator berada di atas alas.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Docklet dan jendela yang dibukanya berbagi satu ikon. Saat **Clipboard**, **Devices**, atau Projects diaktifkan sebagai docklet, jendelanya tidak menambahkan ikon kedua ke Dock: docklet menampilkan indikator jendela terbuka, dan mengklik docklet itu mengaktifkan jendela, atau meminimalkannya jika jendela itu sudah menjadi jendela yang difokuskan. Jika jendela belum terbuka, mengklik docklet akan membukanya.

Docklet **Tempat sampah** aktif secara default; Anda dapat menonaktifkannya di Pengaturan Dock → Aksesori Dock. Ikonnya menunjukkan apakah tempat sampah kosong atau penuh, dan juga menghitung tempat sampah disk lain. Docklet ini selalu menjadi item terakhir di Dock, di ujung kanan atau di bagian bawah Dock vertikal, apa pun posisi atau urutan docklet, sehingga tidak memiliki tombol pindah ke atas. Mengklik ikonnya membuka tempat sampah di ARGVUS Files, atau di pengelola berkas bawaan jika `argvus-files` tidak terpasang. Klik kanan menawarkan **Buka**, **Kosongkan tempat sampah** (nonaktif saat kosong), dan **Pengaturan Dock**. Pengosongan selalu meminta konfirmasi, dengan **Batal** yang difokuskan, dan menghapus item secara permanen. Paket opsional: `gvfs` (status tempat sampah) dan `argvus-files` (membuka tempat sampah).

Di Control Panel, klik kanan ringkasan notifikasi untuk menyalin ringkasan dan isi ke papan klip pada baris terpisah. Jika tidak ada isi, hanya ringkasan yang disalin. Klik kiri tetap memperluas atau menciutkan notifikasi.
