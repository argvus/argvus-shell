---
title: وجیٹس
description:                                    ۔ﮟﯾﺩ ﺐﯿﺗﺮﺗ ﻮﮐ ﺲﭩﯿﺟﻭ ﯼﺮﭩﯿﻣ ﯽﻠﯿﭨ ﻢﭩﺴﺳ ﯼﺭﺎﯿﺘﺧﺍ
---

`argvus widget-telemetry` ﮯﮨ ﺎﺗﺎﺟ ﺎﯿﮐ ﻅﻮﻔﺤﻣ ﮫﺗﺎﺳ ﮯﮐ ﺪﯿﻠﮐ ﮎﻼ﻿ﺑ ﺲﭩﮐ ﭦﺭﺎﺷ ۔**ﺲﭩﮐ ﭦﺭﺎﺷ** ﺭﻭﺍ **ﮎﺭﻭ ﭧﯿﻧ** ،**`keys` in the state file.



ٹاسک بار اور ٹیلی میٹری ویجیٹ `argvus-shell.service` کے زیر انتظام Quickshell عمل کی الگ سطحیں ہیں۔ ہر سطح کو `argvus-taskbar.service` اور `argvus-widget-telemetry.service` سے کنٹرول کریں۔

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

کنٹرولر سپورٹ کرتا ہے:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

##                                                             ﻦﭘﻻ﻿ﺪﻨﮬﺩ ﺭﻭﺍ ﺖﯿﻓﺎﻔﺷ


۔ﮟﯾﺮﮐ ﻝﺎﻌﻓ ﻮﮐ **[







۔ﮯﮨ ﺎﺘﮭﮐﺭ ﻅﻮﻔﺤﻣ ﮫﺗﺎﺳ ﮯﮐ ﺰﻟﻭﺮﭩﻨﮐ ﻮﯾﮈﺁ ﺭﻭﺍ ﻥﻮﻓﻭﺮﮑﯿﺋﺎﻣ ﮟﯿﻣ 2-ﭧﺋﺍﺭ/ﭖﻭﺮﮔ ﮯﺳﺍ ﺮﭩﮑﯿﺟﻭ

##                                                                ﺮﭩﮑﯿﻠﺳ ﮈﻮﻣ ﻭﮉﻧﻭ

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

۔ﮯﮨ ﺎﺘﮨﺭ ﺭﺍﺮﻗﺮﺑ ﻥﺎﯿﻣﺭﺩ ﮯﮐ ﻥﺍ ﮒﻻ﻿ ﺏﺎﺨﺘﻧﺍ ۔ﮟﯿﮭﺗ ﮓﻨﭨﻮﻠﻓ ﮟﯿﻣ ﻞﺻﺍ ﻮﺟ ﮟﯿﮨ ﯽﺘﮨﺭ ﻅﻮﻔﺤﻣ



## ﺭﺎﺑ ﯽﮐ ﺖﺳﺍﻮﺧﺭﺩ ﺭﻭﺍ ﻦﭩﺑ ﻭﮉﻧﻭ





`argvus window-mode-menu` · `argvus window-mode-menu --status`

مائنسائزیشن محفوظ استعمال کرتا ہے۔

ونڈو موڈ کا آئیکن بطور ڈیفالٹ پوشیدہ ہے؛ اسے Control Center → Appearance → Taskbar → Icons → Optional modules میں فعال کریں۔

فلوٹنگ موڈ میں مشترکہ Shell کا ARGVUS Dock ایپس کو گروپ کرتا ہے اور پن کیے گئے آئٹم دکھاتا ہے۔ مقام اور نمائش کنٹرول سینٹر سے طے کریں۔ آئیکن کو گھسیٹ کر اس کی ترتیب بدلیں: گھسیٹتے وقت باقی آئیکن جگہ چھوڑ دیتے ہیں۔ پن کیے گئے آئٹمز کی ترتیب محفوظ رہتی ہے۔ غیر پن شدہ کھلی ایپس بھی آپس میں دوبارہ ترتیب دی جا سکتی ہیں، لیکن یہ ترتیب صرف اس سیشن کے لیے رہتی ہے۔ Dock کے مینو میں **مقفل کریں** ترتیب بدلنے سے روکتا ہے۔

کام کی جگہ اس ورک اسپیس کو دستی طور پر استعمال نہ کریں۔ `special:argvus-minimized` پروسیس شناخت، اصل ورک اسپیس/مانیٹر، جیومیٹری، فل سکرین/زیادہ سے زیادہ اور پن کی حالت کو `argvus windows service` کے تحت کمپوزیٹر-انسٹانس-مخصوص رن ٹائم رجسٹری میں ریکارڈ کرتا ہے۔ ریکارڈز سروس کے دوبارہ شروع ہونے یا تشکیل دوبارہ لوڈ کرنے سے بچ جاتے ہیں، لیکن کمپوزیٹر سیشنز کو عبور نہیں کرتے ہیں۔ ونڈو کو بند کرنے سے اس کا ریکارڈ ختم ہوجاتا ہے۔ اگر ایک مانیٹر غائب ہو جاتا ہے، بحالی ایک دستیاب آؤٹ پٹ کا استعمال کرتا ہے. ایک گمشدہ یا ناکام ریکوری بار نئی مائنسائزیشن کو روکتا ہے۔ ناکام بحالی ریکارڈ اور ریکوری بار کو برقرار رکھتی ہے۔



Commands:

, `$XDG_RUNTIME_DIR/argvus`، `argvus-windows.service`، `argvus-window-bar.service`، اور `argvus-hyprland`۔ ونڈو کے پتے فہرست سے آتے ہیں۔ `argvus windows list --json` پوزیشن ٹاپ --persist minimize|restore|activate|maximize|close ADDRESS restore-all position top|bottom `watch --json` `position top|bottom` `restore-all` `minimize|restore|activate|maximize|close ADDRESS` `position top --persist` اسٹورز کی پریفرنسنگ کے بغیر مین بار/پرو۔ کنفیگریشن اور رن ٹائم غلطی کی تفصیلات جرنل میں لکھی جاتی ہیں۔ مرئی کارروائی کی ناکامیاں بھی ترجمہ شدہ اطلاع دکھاتی ہیں۔

In **Spaced + Floating**، ۔ﮯﮨ ﺎﺘﮭﭩﯿﺑ ﺭﺪﻧﺍ ﮯﮐ ﺭﮈﺭﺎﺑ ﻭﮉﻧﻭ ﯽﺳﺍ ﻮﺟ ،ﮟﯿﮨ ﻞﻣﺎﺷ ﻞﭩﺋﺎﭨ

عملیات کی فہرست ہر سیکنڈ تازہ ہوتی ہے اور حالیہ CPU استعمال اور مقیم میموری کی شرحوں کے سب سے زیادہ مجموعے والے پانچ عمل دکھاتی ہے۔

`Super + Backspace` ٹاسک بار کو فیڈ کے ساتھ چھپاتا اور دکھاتا ہے، اور موجودہ موڈ میں ARGVUS Dock دستیاب ہونے پر Dock بھی۔ Dock Floating Windows میں ہمیشہ دستیاب ہے؛ Tile Windows میں صرف **Tile Windows میں دکھائیں** فعال ہونے پر دستیاب ہے۔

**ARGVUS Dock** · **Super+Alt+D** · ڈاک دکھائیں اور فوکس کریں

جب ARGVUS Dock دستیاب ہو تو **Super+Alt+D** اسے دکھاتا ہے اور کی بورڈ فوکس اسے دیتا ہے۔ Floating Windows میں جانے سے Tile میں **Super+Backspace** سے چھپایا گیا Dock دوبارہ دکھائی دیتا ہے۔ مرئیت کی پالیسیاں دونوں موڈز میں لاگو ہوتی ہیں؛ ہمیشہ ظاہر رہنے کی حالت دونوں موڈز میں جگہ مختص کرتی ہے۔ کم سے کم کرنا اور بحال کرنا Floating Windows کی خصوصیات ہیں۔

ایپ کا نام دیکھنے کے لیے اس کے آئیکن پر پوائنٹر لے جائیں۔ ایپ کھولنے یا دکھانے کے لیے آئیکن پر کلک کرنے سے آئیکن اچھلتا ہے۔

### ARGVUS Dock Settings

ترتیبات کھولنے کے لیے ڈاک کے پس منظر پر دایاں کلک کریں۔ کنارہ، سیدھ اور تھیم منتخب کریں۔ ہمیشہ ظاہر رہنے کی حالت میں آئیکن کے معمول کے حجم اور اندرونی و بیرونی فاصلے کے لیے جگہ مختص ہوتی ہے۔ بڑا کرنے کے لیے اضافی حصہ استعمال ہوتا ہے۔ خودکار اخفا اور دریچوں کے متجاوز ہونے کی صورت میں جگہ مختص نہیں ہوتی۔ ترجیحات بحال کرنے سے پن کی گئی ایپس اور ان کی ترتیب برقرار رہتی ہے۔

ترجیحات کے رویے والے ٹیب کے مرئیت کے گروپ میں پہلا آپشن **Tile Windows میں دکھائیں** ہے (`/dock/tile_mode`، ڈیفالٹ طور پر بند)۔ یہی ترجیح `argvus config set /dock/tile_mode true` سے مقرر ہوتی ہے، رن ٹائم پر لاگو ہوتی ہے، اور ڈیفالٹ بحال کرنے اور `argvus config dock-reset` سے بند ہوتی ہے۔

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

نئی تنصیب میں یہ ایپلیکیشنز ڈاک میں بطورِ طبعی پن کی جاتی ہیں:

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

جو ایپ ڈاک میں پن ہو مگر انسٹال نہ ہو وہ چھپی رہتی ہے، اپنی جگہ برقرار رکھتی ہے، اور انسٹال ہونے پر ظاہر ہو جاتی ہے۔ یہ ڈیفالٹس نئی انسٹالیشن اور نئے پروفائلز پر لاگو ہوتے ہیں؛ موجودہ ڈاک کی ترتیب تبدیل نہیں ہوتی۔

Devices، Clipboard اور ردی کی ٹوکری ڈاکلیٹس، ایپلیکیشنز کے بعد اسی ترتیب سے بطورِ طبعی فعال ہوتے ہیں۔ ڈاک کا ڈیفالٹ تھیم **ARGVUS Dark** ہے، جس میں میگنیفکیشن اور لانچ اینیمیشن فعال ہیں۔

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

#### آغاز کی حرکت

- اچھال کی حرکت · `true`
- اچھال کی اونچائی · `12` px (4–32)
- اچھال کا دورانیہ · `450` ms (150–800)

ڈاک کی ترتیبات میں ظاہری شکل سے **ARGVUS Dark** یا **ARGVUS Light** منتخب کریں۔ مسلسل پٹی آئیکونوں کے پیچھے رہتی ہے اور بڑا ہونے پر آئیکونوں کی قطار کے ساتھ پھیلتی ہے، تاکہ اطراف کے آئیکن بھی پٹی پر رہیں۔ آئیکن پیش منظر میں مکمل دکھائی دیتے ہیں۔ اشاریے پٹی کے اوپر دکھتے ہیں۔

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

ڈاکلیٹ اور وہ ونڈو جسے وہ کھولتا ہے ایک ہی آئیکن استعمال کرتے ہیں۔ جب **Clipboard**، **Devices** یا Projects کو ڈاکلیٹ کے طور پر فعال کیا جاتا ہے تو اس کی ونڈو ڈاک میں دوسرا آئیکن شامل نہیں کرتی: ڈاکلیٹ کھلی ونڈو کا اشارہ دکھاتا ہے، اور اس پر کلک کرنے سے ونڈو فعال ہو جاتی ہے، یا اگر وہ پہلے ہی فوکس میں ہو تو چھوٹی کر دی جاتی ہے۔ اگر ونڈو کھلی نہ ہو تو ڈاکلیٹ پر کلک کرنے سے وہ کھل جاتی ہے۔

**ردی کی ٹوکری** ڈاکلیٹ بطورِ طبعی فعال ہوتا ہے؛ اسے ڈاک کی ترتیبات → ڈاک کے اوزار میں بند کیا جا سکتا ہے۔ اس کا آئیکن بتاتا ہے کہ ٹوکری خالی ہے یا بھری ہوئی، اور دوسری ڈسکوں کی ٹوکریوں کو بھی شمار کرتا ہے۔ ڈاکلیٹ کی جگہ یا ترتیب کچھ بھی ہو، یہ ہمیشہ ڈاک کا آخری عنصر ہوتا ہے (افقی ڈاک میں دائیں سرے پر، عمودی ڈاک میں نیچے)، اس لیے اس کا اوپر لے جانے کا بٹن نہیں ہوتا۔ کلک کرنے سے ٹوکری ARGVUS Files میں کھلتی ہے، یا اگر `argvus-files` انسٹال نہ ہو تو ڈیفالٹ فائل مینیجر میں۔ دائیں کلک کے مینو میں **کھولیں**، **ردی کی ٹوکری خالی کریں** (خالی ہونے پر غیر فعال) اور **ڈاک کی ترتیبات** ہیں۔ خالی کرنے سے ہمیشہ تصدیق طلب کی جاتی ہے، جس میں **منسوخ** پر فوکس ہوتا ہے، اور اشیا مستقل طور پر حذف ہو جاتی ہیں۔ اختیاری پیکجز: `gvfs` (ٹوکری کی حالت) اور `argvus-files` (ٹوکری کھولنا)۔

Control Panel میں اطلاع کے خلاصے پر دائیں کلک کرنے سے خلاصہ اور متن الگ سطروں میں کلپ بورڈ پر نقل ہو جاتے ہیں۔ متن نہ ہو تو صرف خلاصہ نقل ہوتا ہے۔ بائیں کلک اطلاع کو پھیلانے یا سمیٹنے کا کام کرتا رہے گا۔
