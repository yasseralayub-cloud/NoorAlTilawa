# تطبيق الساعة: خطوات التجهيز والنشر


4. بعد كل قسم، اكتب لأحمد سطرًا بما تم وانتقل للتالي. وفي النهاية املأ جدول «ما يُسلَّم» في آخر الملف.

## ثوابت المشروع

| البند | القيمة |
|---|---|
| Team ID في Apple | `T958VWM76Z` |
| معرّف التطبيق (iOS وmacOS وAndroid) | `app.tibyan.tibyan` |
| تطبيق الساعة | `app.tibyan.tibyan.watchkitapp` |
| إضافة واجهة الساعة (complication) | `app.tibyan.tibyan.watchkitapp.widgets` |
| App Group | `group.app.tibyan.tibyan` |
| النطاق | `altibyan.app` |
| سياسة الخصوصية | https://altibyan.app/privacy |
| بريد الدعم | info@altibyan.app |
| اسم التطبيق | تبيان (Tibyan) |

بصمات SHA-1 لتوقيع أندرويد (بصمات عامة، ليست أسرارًا):

| المفتاح | SHA-1 |
|---|---|
| debug (للتجربة من الماك) | `28:CC:02:B4:91:4A:0E:95:1F:DB:FE:4A:E2:47:02:BA:EA:91:29:55` |
| upload (مفتاح الرفع) | `F1:FF:F2:F9:10:A3:F8:56:5D:63:FC:A7:82:02:1B:26:38:C0:72:5F` |
| Play app signing | تُنسخ من Play Console في الخطوة ج-1 |

---

## ب. App Store Connect (appstoreconnect.apple.com)

تطبيق الساعة **ليس منصة مستقلة** هنا، ولا يُضاف من قائمة المنصات (التي تعرض tvOS وvisionOS فقط). هو جزء من تطبيق iOS نفسه ويُرفع داخل نفس الـ build. ما يُعمل في المتصفح:

1. Apps > تبيان > تأكد أن صفحة نسخة iOS موجودة. لا تُنشئ تطبيقًا جديدًا للساعة.
2. لا شيء آخر قبل الرفع. بعد أول build فيه الساعة (من قسم «بعد المتصفح») يظهر في صفحة نسخة iOS قسم **Apple Watch** لصور الشاشة، وفي TestFlight يظهر نفس الـ build ومعه الساعة.
3. (بعد الرفع) TestFlight: تأكد أن الـ build الجديد حالته Ready to Test، ثم أبلغ أحمد ليثبّته على الآيفون، ومن تطبيق **Watch** على الآيفون يضغط Install بجوار تبيان.

---

## ج. Google Play Console (play.google.com/console)

### ج-1. بصمة توقيع Play
1. التطبيق تبيان > **Test and release** > **App integrity** (أو Setup > App signing) > **App signing key certificate**.
2. انسخ **SHA-1** (وليس SHA-256) واكتبه في جدول «ما يُسلَّم».

### ج-2. إضافة Wear OS
1. Test and release > **Advanced settings** > **Form factors** > **+ Add form factor** > **Wear OS**.
2. اقرأ لأحمد شروط مراجعة Wear OS، **وتوقف ليقبلها هو**.
3. اختر مسار Wear OS للاختبار الداخلي (Internal testing) إن عُرض اختيار.
4. صور شاشة الساعة: توقف واطلبها من أحمد (يجهّزها Claude Code لاحقًا من المحاكي). لا ترفع صورًا من عندك.
5. لا ترفع أي ملف bundle: الرفع يتم من الماك (قسم «بعد المتصفح»).

---

## ما يُسلَّم (يملؤه الوكيل في النهاية ويرسله لأحمد)

| البند | الحالة / القيمة |
|---|---|
| أ-3 Associated Domains | تمت: مفعّلة |
| أ-4 App IDs الساعة (2) + App Group | تمت: `app.tibyan.tibyan.watchkitapp` و`app.tibyan.tibyan.watchkitapp.widgets`، App Groups فقط مع `group.app.tibyan.tibyan` |
| أ-5 تسجيل الماك | تمت: Ahmed Mac، UDID `00008132-000A61D10E03001C` |
| ب التحقق من صفحة iOS | تمت: تبيان iOS 1.0 وmacOS 1.0 بحالة Prepare for Submission |
| ج-1 SHA-1 لتوقيع Play | `F4:86:80:DD:2A:9C:84:AE:4F:D8:E5:4A:7C:1C:87:67:30:B8:4C:3D` |
| ج-2 Wear OS مضاف | تمت: ظاهر في Form factors، ومستني صور الساعة وbundle ثم الموافقة على سياسة المراجعة |
| ملاحظة Apple | اتفاقية Apple المحدثة اتقبلت. |
| د-3 عملاء أندرويد (3) | تمت: Tibyan Android debug وupload وPlay، بالحزمة `app.tibyan.tibyan` |

---

## بعد المتصفح (يقوم به Claude Code على الماك)

3. **الساعة:** تمت. `ruby tools/apple/add_watch_target.rb --embed` يضبط التوقيع والأيقونة والإصدار (يتبع إصدار فلاتر تلقائيًا). التفاصيل في `docs/WATCH.md`.
4. **Wear OS:** صور الشاشة جاهزة في `docs/brand/play/wear/`. الباقي: `cd android && ./gradlew :wear:bundleRelease` ورفعه لمسار Wear OS الداخلي (حين يطلب أحمد)، وقبول أحمد لشروط مراجعة Wear OS في Play.
5. **الرفع:** أرشيف iOS وmacOS ورفعهما، وحزمة أندرويد إلى Play الداخلي. فقط حين يطلب أحمد.

---

