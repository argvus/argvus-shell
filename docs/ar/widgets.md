---
title: الحاجيات
description:                    .ﺔﻴﺋﺎﺼﺣﻹ﻿ﺍ ﺕﺎﻣﻮﻠﻌﻤﻟﺍ ﻊﻤﺠﻟ ﺔﻳﺭﺎﻴﺘﺧﻻ﻿ﺍ ﻡﺎﻈﻨﻟﺍ ﺔﻬﺟﺍﻭ ﺮﺻﺎﻨﻋ ﻦﻳﻮﻜﺗ
---

`argvus widget-telemetry` ﺡﺎﺘﻔﻤﻟﺎﺑ ﺕﺍﺭﺎﺼﺘﺧﻻ﻿ﺍ ﺔﻠﺘﻛ ﻦﻳﺰﺨﺗ ﻢﺘﻳ .**ﺕﺍﺭﺎﺼﺘﺧﻻ﻿ﺍ** ﻭ **ﺔﻜﺒﺸﻟﺍ** ،**ﺕﺎﻴﻠﻤﻌﻟﺍ** ،`keys`                                                                .ﺔﻟﺎﺤﻟﺍ ﻒﻠﻣ ﻲﻓ





وحدة التحكم تدعم:

```sh
argvus widget-telemetry-toggle status
argvus widget-telemetry-toggle on
argvus widget-telemetry-toggle off
argvus widget-telemetry-toggle blocks status
argvus widget-telemetry-toggle blocks set memory disabled
argvus widget-telemetry-toggle blocks apply
```

##                                                              ﺶﻳﻮﺸﺘﻟﺍﻭ ﺔﻴﻓﺎﻔﺸﻟﺍ


.**[ ﻖﻴﺒﻄﺗ ]** ﻞّﻌﻓ ﻢﺛ ،**




.ﺎﻬﻗﻮﻓ ﺔﺑﺎﺘﻜﻟﺍ ﻢﺘﻳ ﻻ﻿ ﻦﻴﻣﺪﺨﺘﺴﻤﻟﺍ ﺦﺴﻧ ؛ﺙﺪﺤﻤﻟﺍ ﻡﺎﻈﻨﻟﺍ ﻦﻳﻮﻜﺗ ﻞﻴﻤﺤ




##



.ﻝﻮﺧﺪﻟﺍ ﺕﻼ﻿ﻴﺠﺴﺗ ﻦﻴﺑ ﺭﺎﻴﺘﺧﻻ﻿ﺍ ﻰﻘﺒﻳ .ﻞﺻﻷ﻿ﺍ ﻲﻓ ﺔﻤﺋﺎﻋ ﺖﻧﺎﻛ ﻲﺘﻟﺍ ﺬﻓﺍﻮﻨﻟﺍ ﻰﻠﻋ ﻆﻓﺎﺤﻳ ﺐﻧﺎ



## ﻖﻴﺒﻄﺘﻟﺍ ﻂﻳﺮﺷﻭ

.ﺓﺩﻮﺼﻘﻣ ﺓﺪﺣﻮﻤﻟﺍ ARGVUS ﻢﻜﺤﺗ ﺮﺻﺎﻨﻋ ؛ﻦﻴﻄﻳﺮﺸﻟﺍ ﻼ﻿ﻛ ﺽﺮﻌﺗ ﺪﻗ ﺎﻬﺑ ﺔﺻ



شريط المهام وأداة القياس عن بُعد سطحان مستقلان في عملية Quickshell التي تديرها `argvus-shell.service`. استخدم `argvus-taskbar.service` و`argvus-widget-telemetry.service` للتحكم في كل سطح.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`





أيقونة وضع النوافذ مخفية افتراضيًا ويمكن تفعيلها من Control Center ← Appearance ← Taskbar ← Icons ← Optional modules.

يجمع ARGVUS Dock التطبيقات ويعرض العناصر المثبتة في Shell المشترك. يظهر دائمًا في وضع النوافذ العائمة، وفي وضع النوافذ المبلطة يظهر فقط عند تفعيل **إظهار في Tile Windows**. يمكن ضبط الموضع والظهور وهذا الخيار من مركز التحكم. اسحب أيقونة لإعادة ترتيبها: تفسح الأيقونات الأخرى المكان أثناء السحب. يُحفظ ترتيب العناصر المثبتة. يمكن أيضًا إعادة ترتيب التطبيقات المفتوحة غير المثبتة فيما بينها، لكن هذا الترتيب يبقى للجلسة فقط. **قفل** في قائمة Dock يمنع إعادة الترتيب.

Commands:  argvus-hyprland argvus-window-bar.service argvus-windows.service $XDG_RUNTIME_DIR/argvus argvus خدمة ويندوز `special:argvus-minimized` `argvus windows service` `$XDG_RUNTIME_DIR/argvus` `argvus-windows.service` `argvus-window-bar.service` `argvus-hyprland` `argvus windows list --json`، `watch --json`، `position top|bottom`، `restore-all`، و`minimize|restore|activate|maximize|close ADDRESS`. عناوين النافذة تأتي من القائمة. `position top --persist` يخزن/يعرض التفضيلات دون إعادة تشغيل الشريط الرئيسي. تتم كتابة تفاصيل أخطاء التكوين ووقت التشغيل إلى المجلة؛ تُظهر حالات فشل الإجراء المرئي أيضًا إشعارًا مترجمًا.

تُحدَّث قائمة العمليات كل ثانية وتعرض العمليات الخمس ذات أعلى مجموع لنسب استخدام المعالج مؤخرًا والذاكرة المقيمة.

`Super + Backspace` يخفي شريط المهام ويعرضه بتأثير تلاشٍ، كما يخفي Dock ويعرضه عندما يكون ARGVUS Dock متاحًا في الوضع الحالي. Dock متاح دائمًا في وضع النوافذ العائمة، وفي وضع النوافذ المبلطة يكون متاحًا فقط عند تفعيل **إظهار في Tile Windows**.

**ARGVUS Dock** · **Super+Alt+D** · إظهار شريط التطبيقات وتركيزه

عندما يكون ARGVUS Dock متاحًا، يعرضه **Super+Alt+D** وينقل إليه تركيز لوحة المفاتيح. الانتقال إلى وضع النوافذ العائمة يعرض Dock الذي أُخفي بـ **Super+Backspace** في وضع النوافذ المبلطة. تنطبق سياسات الظهور على الوضعين؛ ويحجز الظهور الدائم مساحة في الوضعين. التصغير والاستعادة يبقيان ميزتين لوضع النوافذ العائمة.

مرّر المؤشر فوق أيقونة تطبيق لعرض اسمه. عند النقر على أيقونة لفتح التطبيق أو إظهاره، تقفز الأيقونة.

### ARGVUS Dock Settings

انقر بزر الفأرة الأيمن على خلفية الشريط لفتح الإعدادات. اختر الحافة والمحاذاة والسمة. يحجز وضع الظهور الدائم مساحة للأيقونات بحجمها العادي مع الحشو والهامش الخارجي. يستخدم التكبير مساحة إضافية. لا يحجز الإخفاء التلقائي أو الإخفاء عند التداخل أي مساحة. تبقى التطبيقات المثبتة وترتيبها عند إعادة ضبط التفضيلات.

الخيار الأول في مجموعة الظهور ضمن تبويب السلوك هو **إظهار في Tile Windows** (`/dock/tile_mode`، مُعطّل افتراضيًا). يُضبط التفضيل نفسه بالأمر `argvus config set /dock/tile_mode true`، ويُطبّق أثناء التشغيل، ويُعطَّل بإعادة ضبط الافتراضيات أو بالأمر `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

في التثبيت الجديد، يتم تثبيت هذه التطبيقات في الشريط افتراضيًا:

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

يبقى التطبيق المثبّت غير المثبّت مخفيًا، ويحتفظ بموضعه، ويظهر عند تثبيته. تنطبق هذه الإعدادات الافتراضية على التثبيتات الجديدة والملفات الشخصية الجديدة؛ ولا يتغير إعداد Dock الموجود.

تكون docklets الخاصة بـ Devices و Clipboard و Trash مفعّلة افتراضيًا، بهذا الترتيب بعد التطبيقات. سمة Dock الافتراضية هي **ARGVUS Dark**، مع تفعيل التكبير وتحريك الأيقونة عند الإطلاق.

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

#### حركة التشغيل

- حركة الارتداد · `true`
- ارتفاع الارتداد · `12` px (4–32)
- مدة الارتداد · `450` ms (150–800)

اختر **ARGVUS Dark** أو **ARGVUS Light** من إعدادات الشريط ← المظهر. تمتد القاعدة المتصلة أسفل الأيقونات وتتابع عرضها عند التكبير، وتُرسم الأيقونات في المقدمة لتظل كاملة الوضوح. تظهر المؤشرات فوق القاعدة.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

يشترك docklet والنافذة التي يفتحها في أيقونة واحدة. عند تفعيل **Clipboard** أو **Devices** أو Projects بوصفه docklet، لا تضيف نافذته أيقونة ثانية إلى Dock. يعرض docklet مؤشر النافذة المفتوحة، ويؤدي النقر عليه إلى تفعيل النافذة، أو تصغيرها إذا كانت هي النافذة المركزة بالفعل. وإذا لم تكن النافذة مفتوحة، فالنقر على docklet يفتحها.

docklet **المهملات** مفعّل افتراضيًا؛ يمكن تعطيله من إعدادات الشريط → أدوات الشريط. تعرض أيقونته ما إذا كانت المهملات فارغة أم ممتلئة، ويحسب أيضًا مهملات الأقراص الأخرى. يكون دائمًا آخر عنصر في Dock، في الطرف الأيمن أو في الأسفل عند عرض Dock عموديًا، مهما كان موضع docklet أو ترتيبه، لذلك لا يملك زر نقل إلى الأعلى. يفتح النقر عليه المهملات في ARGVUS Files، أو في مدير الملفات الافتراضي إذا لم يكن `argvus-files` مثبتًا. يعرض النقر بالزر الأيمن: **فتح**، و**إفراغ المهملات** (معطّل عندما تكون فارغة)، و**إعدادات الشريط**. يطلب الإفراغ دائمًا تأكيدًا، والزر **إلغاء** هو المحدد، ويحذف العناصر نهائيًا. حزم اختيارية: `gvfs` (حالة المهملات) و`argvus-files` (فتح المهملات).

في لوحة التحكم، انقر بزر الفأرة الأيمن على ملخص الإشعار لنسخ الملخص والمتن إلى الحافظة، كلٌّ في سطر. إذا لم يوجد متن، يُنسخ الملخص فقط. يظل النقر الأيسر يوسّع الإشعار أو يطويه.
