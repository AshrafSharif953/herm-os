<div dir="rtl">

# مصفوفة الميزات — HERM OS 0.1.0 «نواة»

هذا الملف يخصّ كل منظومة ذكرت في الطلب، ويقول حالتها الحقيقية لا المأمولة. الحالات الخمس:

| الحالة | المعنى |
| --- | --- |
| **منفَّذ ومُختبَر** | يعمل، وهناك دليل تشغيل فعلي (لوج أو صورة أو اختبار) في `docs/TESTING.md` |
| **منفَّذ، لم يُختبر كاملًا** | موجود ويعمل في البناء، لكن اختباره ناقص أو على بيئة واحدة |
| **جزئي** | جزء منه يعمل وجزء ناقص، ومكتوب أي جزء |
| **مخطَّط** | لم يُنفَّذ، وهناك تصميم أو مكان محجوز له فقط |
| **محجوب** | لا يمكن تنفيذه في هذا الإصدار، والسبب مكتوب |

## المنظومات

| المنظومة | الحالة | التفصيل |
| --- | --- | --- |
| ISO قابل للإقلاع (Debian 13 + XFCE) | منفَّذ ومُختبَر | يُبنى بـlive-build، ويُقلع في QEMU في CI، ولوج الإقلاع محفوظ كدليل |
| واجهة سطح مكتب عربية بهوية هرم | منفَّذ ومُختبَر | XFCE + خلفية + شعار + ثيم GTK + شاشة دخول + شاشة إقلاع plymouth |
| تثبيت النظام على قرص | منفَّذ، لم يُختبر كاملًا | مثبَّت دبيان الرسومي موجود داخل الـISO بقائمة إقلاع باسم هرم، ومُهيَّأ بالعربية. اختبار تثبيت كامل من البداية للنهاية غير مُشغَّل في 0.1.0 |
| هرم AI: التطبيق | منفَّذ ومُختبَر | مثبَّت في `/opt/herm`، `herm --version` و`herm doctor` وطلب حقيقي على ملف مبيعات ٣٢٠ صف داخل الصورة |
| هرم AI: البدء مع الجلسة والشات | منفَّذ ومُختبَر | تشغيل تلقائي، سيرفر محلي على 127.0.0.1:8765، نافذة المتصفح، والدليل من اختبار ذاتي داخل النظام |
| هرم AI: النموذج المحلي | جزئي | لا نموذج داخل الـISO (الحجم). يحتاج تنزيلًا على الجهاز؛ محرك القواعد يعمل بدونه |
| هرم AI: قراءة PDF | محجوب | `python3-pdfplumber` غير موجود في دبيان 13، فقارئ PDF غير مثبَّت. باقي الصيغ (CSV/JSON/XLSX/DOCX) مثبَّتة |
| فريق الوكلاء الرقميين (٩ موظفين) | منفَّذ ومُختبَر | جزء من تطبيق هرم، ويعمل داخل الصورة (اختبار الوحدة يُشغَّل داخل chroot أثناء البناء) |
| متجر التطبيقات | مخطَّط | لا كتالوج ولا تثبيت بضغطة في 0.1.0 |
| مركز الحماية السيبرانية | مخطَّط | سياسة أمان فقط (sysctl تقوية + ufw مثبَّت وغير مُشغَّل) |
| الإصلاح الذاتي للنظام | مخطَّط | لا شيء |
| التحديث الذاتي للنظام | جزئي | `apt` يعمل على النظام المثبَّت؛ لا أداة تحديث خاصة بهرم OS في 0.1.0 |
| وضع Kiosk / سطح مكتب هرم كامل | مخطَّط | سطح المكتب XFCE، لا سطح مكتب خاص |
| نواة مكتوبة من الصفر | محجوب | خارج نطاق هذا الإصدار تمامًا، وليس ادعاءً |

</div>

---

# Feature matrix — HERM OS 0.1.0 "nawah"

Five states, and every subsystem the brief named, stated as it is rather than as hoped:

- **Implemented & tested** — works, with real evidence (log, screenshot or test run) in `docs/TESTING.md`.
- **Implemented, not fully tested** — present and working in the build, but the test coverage is partial or on one environment only.
- **Partial** — part works, part does not; the part is named.
- **Planned** — not built; only a design or a reserved place exists.
- **Blocked** — cannot be done in this release, with the reason.

| Subsystem | State | Detail |
| --- | --- | --- |
| Bootable ISO (Debian 13 + XFCE) | Implemented & tested | live-build; booted in QEMU in CI; boot log kept as evidence |
| Arabic desktop with HERM identity | Implemented & tested | XFCE + wallpaper + logo + GTK theme + login screen + plymouth boot splash |
| Install the system to disk | Implemented, not fully tested | Debian's graphical installer is on the ISO with a HERM boot entry, preseeded to Arabic. A full end-to-end install run was not executed for 0.1.0 |
| HERM AI: the application | Implemented & tested | Installed at `/opt/herm`; `herm --version`, `herm doctor` and a real 320-row request inside the image |
| HERM AI: session start and chat window | Implemented & tested | Autostart, local server on 127.0.0.1:8765, browser window; the in-image self-test records the HTTP status |
| HERM AI: local model | Partial | No model in the ISO (size). Download on the machine; the rule engine works without one |
| HERM AI: PDF reading | Blocked | `python3-pdfplumber` is not in Debian 13, so no PDF reader is installed. CSV/JSON/XLSX/DOCX readers are |
| Digital workforce (9 employees) | Implemented & tested | Part of the HERM application; its unit suite runs inside the build chroot |
| App store | Planned | No catalogue, no one-click install in 0.1.0 |
| Cyber-defence centre | Planned | Security policy only (sysctl hardening; ufw installed but not enabled) |
| System self-healing | Planned | Nothing |
| System self-update | Partial | `apt` works on an installed system; no HERM OS-specific updater in 0.1.0 |
| Kiosk mode / HERM's own desktop shell | Planned | The desktop is XFCE; there is no separate shell |
| A kernel written from scratch | Blocked | Out of scope for this release, and not claimed |
