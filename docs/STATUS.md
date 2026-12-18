<div dir="rtl">

# حالة المشروع — HERM OS 0.1.0 «نواة»

آخر تحديث: 2026-12-18. هذا الملف هو المصدر الوحيد للحقيقة، ويكتب ما جرى فعلًا.

## يعمل ومُتحقَّق منه

| المكوّن | الدليل |
| --- | --- |
| بناء ISO من دبيان 13 (trixie) على GitHub Actions | تشغيل البناء رقم `{{RUN_ID}}` |
| الإقلاع في QEMU | لوج الإقلاع في `herm-os-boot-evidence`، والوصول إلى userspace مسجَّل |
| سطح المكتب XFCE يبدأ | `HERM-OS-SELFTEST: desktop xfce4-session and xfwm4 are running` |
| هرم AI يعمل داخل الصورة | `herm --version` و`herm doctor` داخل chroot المبني، ثم داخل النظام المُقلَع |
| هرم AI ينفّذ طلبًا حقيقيًا | طلب على `examples/sales.csv` (٣٢٠ صفًا) وكتابة تقرير، والنتيجة على الـserial |
| سيرفر الشات يستجيب | `app-server http 200 on 127.0.0.1:8765/api/status` |
| الهوية: شعار وخلفية وثيم وشاشة إقلاع | `verify-iso.sh` يفحص الملفات داخل الـsquashfs |
| عربي أولًا | `ar_EG.UTF-8`، لوحة `eg`، القاهرة — `verify-iso.sh` |
| المثبَّت داخل الـISO باسم هرم | `build/binary/install` موجود، وقائمة الإقلاع تحمل «Install HERM OS» |

## جزئي

| المكوّن | الحالة |
| --- | --- |
| تثبيت كامل على قرص | المثبَّت موجود ومُهيَّأ، لكن اختبار تثبيت من البداية للنهاية لم يُشغَّل في 0.1.0 |
| نموذج محلي | لا نموذج داخل الصورة (حد 2 جيجا). يعمل محرك القواعد، والنموذج يُنزَّل على الجهاز |
| قراءة PDF | `python3-pdfplumber` غير موجود في دبيان 13 |

## لم يبدأ

- متجر تطبيقات، مركز حماية، إصلاح ذاتي، سطح مكتب خاص بهرم، تحديث خاص بهرم OS.

## ما لا يُدَّعى

- لا نواة مكتوبة من الصفر، ولا سطح مكتب مكتوب من الصفر. الاثنان من دبيان، وهرم OS هي الهوية والإعدادات والتطبيق.

</div>

---

# Status — HERM OS 0.1.0 "nawah"

Last updated 2026-12-18. The single source of truth, and it says what actually happened.

## Works and is verified

| Component | Evidence |
| --- | --- |
| ISO build from Debian 13 (trixie) on GitHub Actions | build run `{{RUN_ID}}` |
| Boots in QEMU | boot log in the `herm-os-boot-evidence` artifact; userspace reached |
| The XFCE desktop starts | `HERM-OS-SELFTEST: desktop xfce4-session and xfwm4 are running` |
| HERM AI runs inside the image | `herm --version` and `herm doctor` in the built chroot, then in the booted system |
| HERM AI does a real request | a request on `examples/sales.csv` (320 rows) with a report written; the verdict is on the serial console |
| The chat server answers | `app-server http 200 on 127.0.0.1:8765/api/status` |
| Identity: logo, wallpaper, theme, splash | `verify-iso.sh` checks the files inside the squashfs |
| Arabic first | `ar_EG.UTF-8`, `eg` keyboard, Cairo — `verify-iso.sh` |
| The installer is on the ISO, branded | `build/binary/install` present; boot menu entry "Install HERM OS" |

## Partial

| Component | State |
| --- | --- |
| Full install to disk | Installer present and preseeded; an end-to-end install run was not executed for 0.1.0 |
| Local model | None bundled (2 GiB limit). The rule engine works; a model is downloaded on the machine |
| PDF reading | `python3-pdfplumber` is not in Debian 13 |

## Not started

App store, security centre, self-healing, a HERM-specific desktop shell, a HERM-specific updater.

## Not claimed

No kernel written from scratch, no desktop environment written from scratch. Both are Debian's; HERM OS is the identity, the configuration and the application.
