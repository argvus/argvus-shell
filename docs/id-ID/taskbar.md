---
title: Bilah Tugas
description: Gunakan bilah tugas ARGVUS Quickshell.
---

Arahkan penunjuk ke item pada bilah untuk melihat detail. Tanggal menampilkan acara hari ini jika ada, dan jam menampilkan alarm serta pewaktu dari ARGVUS Clock. Klik tetap menjalankan tindakan semula.

Bilah tugas dan widget telemetri adalah permukaan independen dalam proses Quickshell yang dikelola `argvus-shell.service`. Gunakan `argvus-taskbar.service` dan `argvus-widget-telemetry.service` untuk mengontrol masing-masing permukaan.

Ini mengkomunikasikan ruang kerja, status jendela fokus, akses jam dan kalender, jaringan, Bluetooth, audio/media, notifikasi, penyimpanan, perekaman, tindakan tetap terbangun dan daya/sesi. Modul status yang tepat dapat dipengaruhi oleh penyedia dan perangkat keras yang terpasang.

Ikon paling kiri membuka `argvus launcher`. Secara default, ikon ini dinonaktifkan. Saat diaktifkan, ikon ini mengikuti tema aktif: build tema menampilkannya dalam warna sorotan tema (`taskbar/menu.svg`, dari template `taskbar-menu` dari paket ini), sementara tema bawaan ARGVUS Dark/ARGVUS Light menggunakan `menu-default-dark.svg`/`menu-default-light.svg` (keduanya disediakan oleh `argvus-branding`). Gunakan **Control Center → Appearance → Taskbar → Icons → Launcher** untuk mengaktifkan/menonaktifkannya atau memilih gambar ikon kustom, yang akan menimpa ikon tema.

Taskbar bukan Panel Kontrol. Bar ini mengkomunikasikan status dan keadaan desktop secara persisten; Panel Kontrol adalah permukaan aksi cepat yang dapat diperluas. Popup kalender dan perangkat yang dapat dilepas adalah aplikasi/permukaan pendamping, bukan taskbar terpisah.

Clicking **Memory** or **CPU** opens

 di dalam panel monitor bertema ARGVUS, dengan header `btop` dan footer `ARGVUS`. Tab Kitty bagian bawah menampilkan petunjuk `Esc Close` yang dilokalkan. Tekan `Press q to close` atau `q` untuk menutup. Modul suhu CPU membuka ikhtisar langsung `Esc`, yang dikelompokkan berdasarkan chip. Modul suhu GPU muncul ketika GPU yang didukung dan `argvus sensors` tersedia; ini menunjukkan suhu GPU tertinggi yang dapat diatribusikan atau `btop` `N/A` , dan mengekliknya akan membuka panel btop khusus GPU dalam bingkai bertema yang sama. btop mendukung hingga enam kotak GPU. Metrik NVIDIA memerlukan dukungan GPU dan metrik NVML, AMD memerlukan ROCm SMI, dan metrik Intel memerlukan antarmuka sysfs yang dapat dibaca. Suhu GPU hanya ditampilkan ketika sistem menampilkan pembacaan yang terkait dengan perangkat tersebut; Intel suhu tidak tersedia dari btop 1.4.7. Ketika btop tidak dapat merender kotak GPU karena dukungan atau penyedia tidak ada, panel ARGVUS melaporkan bahwa metrik tidak tersedia. ARGVUS tidak mengubah izin sistem.

**Judul jendela monitor**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## Posisi dan spasi

Posisi default adalah tepi atas dalam mode dock. Pusat Kontrol menampilkan posisi bilah tugas dan margin bilah tugas/desktop di bawah **Penampilan → Bilah Tugas → Posisi** dan **Ruang**, serta grup utilitas di bawah **Penampilan → Bilah Tugas → Ikon**. Status tata letak menyimpan margin atas, kiri, kanan, dan bawah secara independen. Mode lengket secara default mengatur margin bawah ke `2` dan menjaga bilah tetap dekat dengan tepi; mode Spaced menggunakan margin shell `18`-unit secara default.


Kontrol posisi bilah tugas saat ini memilih **Atas** atau **Bawah**. Empat margin independen mengontrol seberapa jauh bilah berada dari setiap tepi layar. Grup utilitas dapat menggunakan perilaku **Otomatis** atau **Selalu diperluas**. Ketersediaan modul masih bergantung pada penyedia dan perangkat keras yang terpasang, jadi indikator Bluetooth, kecerahan, atau penyimpanan yang hilang tidak dibuat dengan mengubah jarak bilah.

**Tinggi** mengatur tinggi bilah menjadi 24 (default), 28, 32, atau 36 piksel. **Bingkai** menghidupkan atau mematikan bingkai taskbar dan mengatur ketebalannya menjadi 1, 2, atau 3 piksel. Ketebalan berlaku untuk jendela taskbar, grup `right-0`, `right-1`, `focus`, dan `right-2`, serta bingkai pemutar MPRIS. Ruang kerja aktif ditampilkan dengan warna terbalik pada latar persegi panjang. Tooltip menggunakan warna dan fon tema aktif. Dengan bingkai dimatikan, bingkai tersebut ditulis sebagai `0px`. Keduanya adalah draft di **Control Center → Tampilan → Taskbar** sampai **[ Terapkan ]** dipilih.

**Pusat Kontrol → Tampilan → Bilah Tugas → Ikon → Modul opsional** mengontrol visibilitas modul status dan aksi opsional. Ruang kerja, judul jendela yang sedang fokus, Pengaturan, dan Daya tetap tersedia. **Presentasi ruang kerja** memilih label ruang kerja (default) atau ikon aplikasi. Pemutar MPRIS menampilkan detail lagu di tooltip mereka; pemutar tidak lagi menggunakan denyut warna kontinu.

## Transparansi dan blur

Gunakan **Pusat Kontrol → Penampilan → Taskbar** untuk mengkonfigurasi Ikon Utilitas, Transparansi dan Blur. Transparansi dan Blur masing-masing memiliki sakelar aktif dan nilai `0–100%`. Ubah nilai dengan `+` dan `-` dalam langkah 5%; perubahan bersifat draf hingga **[ Terapkan ]** dipilih. Tema baru secara default mengaktifkan kedua efek pada `50%`.
Gunakan `↑/↓` untuk berpindah antara baris enable dan value. Tekan `Tab` untuk **Tindakan**, kemudian aktifkan **[ Terapkan ]**.

## Konfigurasi dan override

The taskbar configuration is owned by


## Jendela dan panel

Bilah tugas adalah satu permukaan shell di samping Panel Kontrol dan widget telemetri opsional. Hyprland mengatur jendela sesuai dengan status tata letak aktif, sementara permukaan ini memiliki jangkar dan marginnya sendiri.

 toggles the focused window between tiled and floating layouts.

## Jam dan Fokus

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## Memuat ulang

Layanan utama adalah `argvus-taskbar.service`. Ketika perubahan konfigurasi yang terdokumentasi memerlukan pemuatan ulang manual, gunakan pengendali sesi:

```sh
argvus sessionctl restart taskbar
```

 untuk jalur yang diinstal dan pengguna. untuk jalur yang diinstal dan jalur pengguna.(/docs/argvus-shell/).

Utilitas runtuh menjadi pengembang dalam mode hover dan menampilkan kontrol yang diaktifkan saat penunjuk masuk. Kontrol visibilitas baki sistem mengatur ikon aplikasi latar belakang; baki kosong tidak memiliki ikon yang terlihat. Presentasi ikon ruang kerja menampilkan ikon aplikasi untuk jendela yang terbuka bersama dengan label ruang kerja.

## Ruang kerja proyek

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

Modul **Status Pembaruan** memiliki grup sendiri antara Utilitas dan jaringan/performa serta menunjukkan jumlah pembaruan paket yang tersedia. Modul ini memeriksa repositori resmi saat startup dan setiap jam menggunakan `checkupdates` (dari `pacman-contrib`), tanpa memperbarui paket. **Periksa AUR** dimatikan secara default; ketika diaktifkan, modul ini memeriksa dengan `paru` atau `yay`. Saat startup, modul menampilkan hasil terakhir yang diketahui dan tersimpan di `$XDG_CACHE_HOME/argvus/taskbar/update-status/` (biasanya `~/.cache/argvus/taskbar/update-status/`), alih-alih `0?` merah selama jaringan belum siap; paket yang diperbarui atau dihapus sejak itu tidak dihitung. Setiap pemeriksaan yang berhasil memperbarui hasil yang tersimpan. Ketika pemeriksaan gagal dan ada hasil tersimpan, jumlahnya tetap memakai warna normal, tooltip menampilkan kegagalan di samping sumber tersebut, dan pemeriksaan baru dijalankan setelah 30 detik. Tooltip memisahkan sumber dan melaporkan kegagalan. `?` merah berarti totalnya tidak lengkap; tanda ini hanya muncul ketika sebuah sumber gagal dan tidak punya hasil tersimpan, atau ketika **Periksa AUR** aktif dan `paru` maupun `yay` tidak terpasang. Klik modul untuk membuka pembaruan resmi di Paket. Konfigurasikan kedua opsi di bawah **Ikon → Modul opsional** dan terapkan rancangan bilah tugas. Modul ini diaktifkan secara default.

Indikator jaringan di taskbar mengikuti peristiwa NetworkManager menggunakan `argvus networkctl taskbar --follow`, dengan snapshot awal dan penyambungan ulang monitor secara otomatis. Ini tidak lagi menunggu interval polling 10 detik. Terhubung, akses Internet terbatas, dan terputus tetap merupakan status yang berbeda. Status Wi-Fi membaca titik akses yang di-cache tanpa meminta pemindaian. `argvus networkctl taskbar` mengeluarkan satu snapshot JSON Taskbar.

Indikator notifikasi memantau mode Jangan Ganggu Dunst dengan `argvus notifications taskbar --follow`. Jika pemantauan berbasis peristiwa tidak tersedia, bilah tugas menjalankan perintah status yang ada setiap dua detik.

Indikator perekaman menerima status dari `argvus capture video status --taskbar --follow`, satu baris JSON untuk setiap perubahan. Jika pemantauan peristiwa tidak tersedia, bilah tugas menjalankan `argvus capture video status` setiap detik. Tooltip-nya juga menampilkan saat mikrofon sedang direkam. Lihat [ARGVUS Capture](/docs/components/argvus-capture/).

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

Setelah operasi paket di Control Center selesai (termasuk peningkatan resmi dan AUR), bilah tugas otomatis memeriksa pembaruan tersisa tanpa memulai ulang. Pemeriksaan juga dilakukan setelah kegagalan karena beberapa paket mungkin sudah berubah. Pemeriksaan setiap jam tetap aktif dan mendeteksi operasi di luar Control Center.

### Navigasi per monitor

Berikutnya/sebelumnya berputar hanya pada ruang kerja yang ada di monitor terfokus: numerik dahulu, lalu nama dan proyek menurut nama asli. Gulir bilah memakai monitor di bawah penunjuk. Ruang khusus dikecualikan dan menghentikan siklus saat terbuka. Pintasan angka tetap memakai ID global. Penetapan tetap di `/displays/workspaces`.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

Papan klip aktif secara default dan dapat dibuka dari grup utilitas di bilah tugas. Untuk berhenti merekam teks dan gambar, hapus centang pada opsi di Control Center → Appearance → Taskbar → Icons → Optional modules lalu pilih Apply. Ikon akan disembunyikan dan riwayat tidak bisa dibuka hingga opsi diaktifkan kembali. Entri yang tersimpan tetap tersedia.

Pemutaran dari peramban muncul hanya jika pemutar mengidentifikasi Spotify sebagai sumber. Tooltip memakai latar tanpa bingkai. Klik kanan pada pemutar untuk mengaktifkan jendelanya, termasuk di ruang kerja lain; jika tidak ada jendela yang cocok dengan pemutar, tindakan sebelumnya dijalankan.

Jika pemeriksaan gagal, bilah tugas mencoba lagi setelah 30 detik.

Klik ikon papan klip atau agen AI di bilah tugas untuk membuka panel. Klik ikon yang sama lagi untuk menutupnya.

Saat jendela yang aktif milik pemutar yang tampil di bilah, judulnya disembunyikan agar tidak berulang. Di peramban, judul hanya disembunyikan jika mengenali trek saat ini.

Klik kiri ikon baki mengaktifkan aplikasi dan memfokuskan jendela yang cocok, termasuk di ruang kerja lain. Klik kanan membuka menu aplikasi jika tersedia; klik tengah dan gulir tetap menjalankan tindakan aplikasi.

The taskbar Control Panel button, the shortcut, and the IPC command open the interactive Morphing panel inside the taskbar process; Esc or clicking outside closes it.

## Pratinjau bilah tugas

Focus dan Clock terintegrasi ke bilah tugas secara bawaan. Arahkan penunjuk ke waktu untuk membuka Clock. Panel mengikuti tema bilah tugas dan preferensi aplikasi. Perintah tanpa koordinat menggunakan monitor aktif. Jika koneksi gagal, jendela GTK akan terbuka. Mengarahkan penunjuk ke tanggal membuka kalender terintegrasi; klik tanggal untuk menampilkan atau menyembunyikannya. Panel tertutup lima detik setelah penunjuk meninggalkan tombol dan panel. Ketiga panel memakai tombol, kartu, dan kolom yang sama, dan setiap tombol memiliki bingkai. Warna dan sudut mengikuti tema aktif: sudut siku pada mode Sticky, kecuali pengaturan sudut global Control Center mengaktifkan pembulatan, dan sudut membulat pada mode Spaced. Untuk Jam, jendela GTK cadangan hanya terbuka setelah klik atau perintah buka.

Kalender terintegrasi memiliki kisi bulanan ringkas, agenda di samping pada layar lebar, dan pintasan ikon untuk tindakan kalender. Pengaturan tetap terbuka selama tiga detik setelah dibuka dan selama daftar bahasa masih terbuka.

Arahkan penunjuk ke indikator Focus untuk membuka panel Focus Morphing yang tertanam. Panel tertutup lima detik setelah penunjuk meninggalkan indikator dan panel; klik indikator tetap dapat menampilkan atau menyembunyikannya.

Saat jendela diminimalkan dalam mode Floating Windows, ruang kerja asalnya tetap tersedia sebagai tombol di taskbar monitor asal.

## Pembuat Kata Sandi

Utilitas · Agen · `argvus password-generator` · `Super + Shift + P`

Control Center → Penampilan → Taskbar → Ikon → Modul opsional → Pembuat Kata Sandi · `/taskbar/icons/password_generator_enabled` = `true`

Ikon aplikasi di ruang kerja menggunakan ikon terdaftar jika jendela cocok dengan entri desktop.

### Alat Bantu

`argvus-assistive-tools` · Pembaca layar (Orca) · Pengenalan suara (Whisper)

Gunakan `Tab` dan `Shift+Tab` untuk berpindah antarkontrol dan `Esc` untuk menutup panel.

## ARGVUS Wellness

Utilitas · `argvus wellness` · Klik kanan: `argvus wellness pause --toggle`

Control Center → Penampilan → Bilah Tugas → Ikon → Modul opsional → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

Ikon ini nonaktif secara default dan hanya tampil jika paket opsional `argvus-wellness` terpasang. Warnanya mengikuti pengingat: warna normal saat pengingat berjalan, warna aksen saat ada pengingat di layar, warna jeda saat dijeda, dan warna redup saat layanan berhenti. Tooltip menampilkan pengingat berikutnya beserta waktunya, pengingat di layar (atau status jeda atau berhenti), dan air hari ini. Klik kiri membuka ARGVUS Wellness. Klik kanan menjeda atau melanjutkan pengingat, dan memulai layanan jika sedang berhenti. Bilah tugas membaca status dengan `argvus wellness status --taskbar --follow`; membaca status tidak pernah memulai layanan.
