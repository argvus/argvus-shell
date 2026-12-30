---
title: Widget'lar
description: İsteğe bağlı sistem telemetri bileşenlerini yapılandırın.
---

`argvus widget-telemetry`, sistem bilgileri için isteğe bağlı bir yardımcı Quickshell yüzeyi sağlar. Mevcut blokları **Sistem**, **CPU/GPU**, **Bellek**, **Depolama**, **İşlemler**, **Ağ** ve **Kısayollar**dır. Kısayollar bloğu durum dosyasında `keys` anahtarı ile saklanır.

**Kontrol Merkezi → Görünüm → Widget Telemetri** kullanarak yüzeyi etkinleştirin ve tek tek blokları açıp kapatın. Bir bloğu devre dışı bırakmak, o telemetri modülünü Quickshell profilinden gizler; bir paketi kaldırmaz veya oturumun geri kalanını durdurmaz. Ana geçiş, telemetri yüzeyini bir bütün olarak kontrol eder.

Görev çubuğu ve telemetri bileşeni, `argvus-shell.service` tarafından yönetilen Quickshell sürecindeki bağımsız yüzeylerdir. Her yüzeyi `argvus-taskbar.service` ve `argvus-widget-telemetry.service` ile denetleyin.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Denetleyici şunları destekler:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

The service is

 ve `argvus-widget-telemetry.service` `argvus-session` tarafından yönetilmektedir. Geçerli sayfada ayrı bir blok başına sıfırlama düğmesi yoktur: oluşturulan Quickshell çıktısını düzenlemek yerine bloğu tekrar etkinleştirin veya sağlayıcının desteklenen durum yönetimini kullanın.

## Şeffaflık ve bulanıklık

**Kontrol Merkezi → Görünüm → Widget Telemetri** kullanarak ana anahtarı, telemetri oturumlarını, Şeffaflık ve Bulanıklığı yapılandırın. Her iki etkinin de bağımsız açma kapama anahtarları ve `0–100%` değerleri vardır. `+` ve `-`'yi %5 adımlarla kullanın ve **[ Uygula ]** seçeneğini işaretleyin; değerler yalnızca onaylandıktan sonra uygulanır ve aktif tema için saklanır.
Etkinleştirme ve değer satırları arasında geçiş yapmak için `↑/↓` kullanın. **Eylemler** için `Tab` tuşuna basın, ardından **[ Uygula ]** öğesini etkinleştirin.

GPU sıcaklık modülü, DRM/sysfs desteklenen bir NVIDIA, AMD veya Intel GPU'yu açığa çıkardığında ve `btop` yüklü olduğunda gösterilir. Değeri, tespit edilen GPU'lardan birine atfedilebilecek en yüksek geçerli sıcaklıktır; sensör açığa çıkmadığında, `N/A` gösterir. Üzerine tıklamak, taskbar-monitor profili kullanılarak `argvus tui-terminal` üzerinden Kitty'de sadece GPU btop panellerini açar. Kapatmak için  `taskbar-monitor` `q` veya `Esc` tuşlayın; yerelleştirilmiş alt sekme `Press q to close` der. btop 1.4.7, altı GPU kutusuna kadar destekler. NVIDIA metrikleri btop GPU desteği ve NVML gerektirir; AMD btop GPU desteği ve ROCm SMI gerektirir; Intel okunabilir sysfs arayüzlerini gerektirir. NVIDIA nouveau, AMD ve Intel sıcaklıkları yalnızca bağlı bir hwmon sensörü açığa çıkarsa görünür. ARGVUS izinleri değiştirmez veya ayrıcalıklı yardımcı programlar eklemez. Görev çubuğu paketi btop'a bağımlıdır; üretici sağlayıcıları isteğe bağlıdır.


Grup/sağ-2’deki isteğe bağlı AI ajanlar simgesi argvus-ai menüsünü açar. Her beş saniyede bir kontrol edilir ve yardımcı mevcut olmadığında veya herhangi bir ajan bulunmadığında gizlenir. Claude, mise bulunduğunda kurulabilir olarak sunulur. Bunu seçmek ARGVUS terminalini açar, mevcut kullanıcı profiline eksikse kurar ve ardından ikili dizinini işlem PATH’ine ekleyerek başlatır. Herhangi bir paket kurulum kancası kullanılmaz. Güncellenmiş sistem yapılandırmasını yüklemek için çubuğu yeniden yükleyin; kullanıcı kopyaları üzerine yazılmaz.


AI başlatıcı, Symbols Nerd Font Mono ile nf-md-robot (U+F06A9) kullanır. Görünüm projektörü bunu mikrofon ve ses kontrollerinin yanında grup/sağ-2'de korur.

## Pencere modu seçici

`group/right-2`'deki pencere simgesi, yardımcı genişletici çalıştırıldıktan sonra, **Pencereyi Döşeme (Varsayılan)** ve **Yüzen Pencereler** ile bir GTK açılır penceresi açar. Mevcut tercih işaretlenmiştir. Bir seçeneği hemen uygulamak için seçin; Escape tuşuna basmak veya dışarıya tıklamak açılır pencereyi kapatır. Simge, uygulama tamamlanmadığında bekleyen/hata stilinde olmak üzere geçerli modu yansıtır. Açılır pencere, görev çubuğu konumunu ve mevcut temayı takip eder.

Ayar, **Kontrol Merkezi → Masaüstü ve Girdi → Hyprland → Pencereler → Mod** ile paylaşılır. Yüzen durum, monitörler ve çalışma alanlarındaki tüm uygulama pencerelerini etkiler. Tile durumuna geri dönmek, başlangıçta yüzen olan pencereleri korur. Seçim, girişler arasında devam eder.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Pencere düğmeleri ve uygulama çubuğu

Yüzen mod, normal uygulama pencerelerine **Simge Durumuna Küçült**, **Büyüt / Geri Yükle** ve **Kapat** içeren bir ARGVUS başlık çubuğu ekler. Başlık çubuğuna çift tıklamak, pencereyi büyütme durumunu değiştirir. Ek dekorasyon, Döşeme ve tam ekran modunda gizlenir. Kendi kontrollerini çizen uygulamalar her iki çubuğu da gösterebilir; standart ARGVUS kontrolleri kasıtlıdır.

Yüzen pencere modunda ARGVUS Dock, uygulamaları gruplar ve sabitlenen öğeleri ortak Shell sürecinde gösterir. Konumu ve görünürlüğü Denetim Merkezi’nde ayarlayın. Simgeyi sürükleyerek sırasını değiştirin: sürükleme sırasında diğer simgeler yer açar. Sabitlenen öğelerin sırası kaydedilir. Sabitlenmemiş açık uygulamalar da kendi aralarında yeniden sıralanabilir, ancak bu sıra yalnızca oturum boyunca geçerlidir. Dock menüsündeki **Kilitle** sırayı değiştirmeyi engeller.

Pencere modu simgesi varsayılan olarak gizlidir; Control Center → Appearance → Taskbar → Icons → Optional modules bölümünden açın.

Minimize etme, rezerve edilmiş `special:argvus-minimized` çalışma alanını kullanır. Bu çalışma alanını manuel olarak kullanmayın. `argvus windows service` işlemi, kimliği, orijinal çalışma alanını/monitörü, geometrisini, tam ekran/masimleştirme ve sabitleme durumunu `$XDG_RUNTIME_DIR/argvus` altında her kompozitör örneğine özgü bir çalışma zamanı kaydında kaydeder. Kayıtlar bir servis yeniden başlatması veya yapılandırma yeniden yüklemesini geçirir, ancak kompozitör oturumlarını geçmez. Bir pencere kapatıldığında kaydı silinir. Bir monitör kaybolursa, geri yükleme mevcut bir çıktı kullanır. Eksik veya başarısız bir geri kazanım çubuğu, yeni minimize işlemlerini engeller; başarısız geri yükleme kaydı ve geri kazanım çubuğunu korur.

Oturum `argvus-windows.service` ve `argvus-window-bar.service` adlı öğelere sahiptir. İkincisi Dock'u barındırır; Tile'da Dock yalnızca **Tile Windows modunda göster** açıkken gösterilir. hyprbars eklentisi `argvus-hyprland` tarafından paketlenmiştir, Hyprland 0.57.0 ABI için x86_64 üzerinde oluşturulmuştur; kullanıcı ev dizininde derlenmemiştir. Eklentiyi bir compositor ABI güncellemesi ile yeniden derleyin.

Commands: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` ve `minimize|restore|activate|maximize|close ADDRESS`. Pencere adresleri listeden gelir. `position top --persist` tercihi ana çubuğu yeniden başlatmadan kaydeder/projeler. Yapılandırma ve çalışma zamanı hata detayları günlük dosyasına yazılır; görülebilen işlem hataları ayrıca çevrilmiş bir bildirim gösterir.

**Spaced + Floating** modunda, pencereler dış boşluklara ve her iki çubuğun ayırdığı alanlara saygı gösterir. Sınırlar, aynı pencere sınırının içinde yer alan kenarlık ve başlığı içerir. ARGVUS kontrolleri ile tam ekran yapıldığında bu alan kenar boşluklarıyla doldurulur; geri yükleme, hizmet yeniden başlatıldıktan sonra bile önceki geometrinin geri getirilmesini sağlar. Tam ekran hâlâ tüm çıktıyı kullanır. Pencereler serbest şekilde hareket edebilir; döşeme iç boşlukları onları ayırmaz.

Süreç listesi her saniye güncellenir ve yakın zamandaki CPU kullanımı ile yerleşik bellek yüzdelerinin toplamı en yüksek beş süreci gösterir.

`Super + Backspace` görev çubuğunu bir solma efektiyle gizler veya gösterir; ARGVUS Dock geçerli modda kullanılabilirse Dock'u da gizler veya gösterir. Dock Floating Windows modunda her zaman kullanılabilir; Tile Windows modunda yalnızca **Tile Windows modunda göster** açıksa kullanılabilir.

**ARGVUS Dock** · **Super+Alt+D** · Dock’u göster ve odakla

ARGVUS Dock kullanılabilir olduğunda **Super+Alt+D** Dock'u gösterir ve klavye odağını ona verir. Floating Windows moduna geçmek, Tile modunda **Super+Backspace** ile gizlenen Dock'u yeniden gösterir. Görünürlük ilkeleri iki modda da geçerlidir; Her zaman görünür modu iki modda da yer ayırır. Küçültme ve geri yükleme Floating Windows modunun özellikleridir.

Uygulama adını görmek için simgenin üzerine gelin. Uygulamayı açmak veya göstermek için simgeye tıkladığınızda simge zıplar.

### ARGVUS Dock Settings

Ayarları açmak için Dock arka planına sağ tıklayın. Kenarı, hizalamayı ve temayı seçin. Her zaman görünür modu normal simge boyutuyla birlikte iç ve dış boşluğu ayırır. Büyütme ek bir alan kullanır. Otomatik gizleme ve çakışma ilkeleri yer ayırmaz. Ayarları sıfırlamak sabitlenen uygulamaları ve sıralarını korur.

Davranış sekmesindeki görünürlük grubunun ilk seçeneği **Tile Windows modunda göster** seçeneğidir (`/dock/tile_mode`, varsayılan olarak kapalı). Aynı tercih `argvus config set /dock/tile_mode true` ile ayarlanır, çalışma zamanında uygulanır ve Varsayılanları sıfırla ile `argvus config dock-reset` komutuyla kapatılır.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Yeni kurulumlarda bu uygulamalar Dock'a varsayılan olarak sabitlenir:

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

Sabitlenmiş ama kurulu olmayan bir uygulama gizli kalır, yerini korur ve kurulduğunda görünür. Bu varsayılanlar yeni kurulumlara ve yeni profillere uygulanır; mevcut Dock yapılandırması değiştirilmez.

Devices, Clipboard ve Çöp kutusu docklet'leri, uygulamalardan sonra bu sırayla varsayılan olarak etkindir. Varsayılan Dock teması **ARGVUS Dark** olup büyütme ve açılış animasyonu açıktır.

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

#### Başlatma animasyonu

- Sıçrama animasyonu · `true`
- Sıçrama yüksekliği · `12` px (4–32)
- Sıçrama süresi · `450` ms (150–800)

Dock Ayarları → Görünüm bölümünde **ARGVUS Dark** veya **ARGVUS Light** seçin. Kesintisiz taban simgelerin arkasında kalır ve büyütme sırasında simge sırasıyla genişleyerek yan simgeleri de tabanın üzerinde tutar. Simgeler önde tamamen görünür. Göstergeler tabanın üzerindedir.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Docklet ile açtığı pencere tek bir simgeyi paylaşır. **Clipboard**, **Devices** veya Projects docklet olarak etkinleştirildiğinde penceresi Dock'a ikinci bir simge eklemez: docklet açık pencere göstergesini gösterir; üzerine tıklamak pencereyi etkinleştirir, ya da pencere zaten odaktaysa küçültür. Pencere açık değilse docklet'e tıklamak onu açar.

**Çöp kutusu** docklet'i varsayılan olarak etkindir; Dock ayarları → Dock araçları bölümünden devre dışı bırakabilirsiniz. Simgesi çöp kutusunun boş mu dolu mu olduğunu gösterir ve diğer disklerdeki çöp kutularını da sayar. Docklet konumu veya sırası ne olursa olsun her zaman Dock'un son öğesidir (yatay Dock'ta sağ uçta, dikey Dock'ta altta), bu yüzden yukarı taşıma düğmesi yoktur. Tıklamak çöp kutusunu ARGVUS Files'ta açar; `argvus-files` kurulu değilse varsayılan dosya yöneticisinde açar. Sağ tık menüsünde **Aç**, **Çöp kutusunu boşalt** (boşsa devre dışı) ve **Dock ayarları** bulunur. Boşaltma her zaman onay ister, **İptal** odaklıdır ve öğeleri kalıcı olarak siler. İsteğe bağlı paketler: `gvfs` (çöp kutusu durumu) ve `argvus-files` (çöp kutusunu açma).

Control Panel’de bildirim özetine sağ tıklayarak özeti ve gövdeyi ayrı satırlar hâlinde panoya kopyalayın. Gövde yoksa yalnızca özet kopyalanır. Sol tıklama bildirimi genişletip daraltmaya devam eder.
