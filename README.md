<div dir="rtl">

# هرم OS — HERM OS

نظام تشغيل مبني على **دبيان 13 (trixie)**، بواجهة XFCE عربية أولًا، و**هرم AI** — تطبيق الذكاء الاصطناعي المحلي — مثبَّت وجاهز ويبدأ مع الجلسة. يُبنى آليًا إلى ملف ISO حقيقي على GitHub Actions.

**الإصدار: 0.1.0 «نواة» — إصدار أول للتجربة، ليس بديلًا لنظامك اليومي.**

## ما هذا فعلًا

- نواة دبيان 13 حقيقية، مع سطح مكتب XFCE كامل، عربي افتراضيًا: `ar_EG.UTF-8`، لوحة مفاتيح مصرية، القاهرة.
- **هرم AI داخل الصورة**: الكود في `/opt/herm`، الأمر `herm` على PATH، أيقونة على سطح المكتب، وتشغيل تلقائي مع الجلسة يفتح الشات في المتصفح على `127.0.0.1:8765`.
- هوية هرم: شعار، خلفية، ثيم GTK، شاشة إقلاع، وشاشة دخول.
- **مثبَّت دبيان** على نفس الـISO، بهوية هرم، فيمكن تثبيت النظام على قرص.
- الـISO يُبنى ويُختبر آليًا: يُقلع في QEMU، والنظام نفسه يكتب نتيجة اختباره الذاتي على الـserial console.

## ما هذا ليس

- ليس نواة مكتوبة من الصفر. النواة نواة لينكس في دبيان، وسطح المكتب هو XFCE. ما يميّز هرم OS هو الهوية، والإعدادات، وهرم AI فوقهما. راجع `docs/ARCHITECTURE.md`.
- لا يوجد نموذج ذكاء اصطناعي داخل الصورة (حجمها يقترب من الحد). هرم يعمل بمحرك القواعد، وتنزيل نموذج محلي خطوة أولى على الجهاز. راجع `docs/STATUS.md`.
- لا متجر تطبيقات، ولا مركز حماية سيبرانية، ولا إصلاح ذاتي في هذا الإصدار. تلك المنظومات مذكورة في `docs/FEATURE-MATRIX.md` بحالتها الحقيقية.

## التنزيل

أحدث ISO في قسم Releases:

https://github.com/AshrafSharif953/herm-os/releases/download/nightly/herm-os-0.1.0-amd64.iso

بصمة SHA256 بجواره. اكتبه على فلاشة 4 جيجا واقلع منها، أو جرّبه في VirtualBox. راجع `docs/INSTALL.md`.

## البناء

- آليًا: تبويب Actions في هذا المستودع.
- على جهازك: `docs/BUILD.md`.

## الحالة

`docs/STATUS.md` هو المصدر الوحيد للحقيقة: ما يعمل بدليل، وما هو جزئي، وما لم يبدأ. و`docs/TESTING.md` يسجّل كل اختبار ونتيجته.

</div>

---

# HERM OS (English)

A **Debian 13 (trixie)** based operating system: Arabic-first XFCE desktop, with **HERM AI**, the local AI workforce application, installed, wired into the session, and proven to answer a real request inside the running image.

**Version 0.1.0 "nawah" — first experimental build, not a daily driver.**

What it is:

- A real Debian 13 base, full XFCE desktop, Arabic by default (`ar_EG.UTF-8`, Egyptian keyboard, Cairo time).
- **HERM AI inside the image**: source at `/opt/herm`, `herm` on PATH, a desktop icon, and a session autostart that opens its chat at `127.0.0.1:8765`.
- HERM identity: logo, wallpaper, GTK theme, boot splash, login screen.
- The **Debian installer** on the same ISO, branded, so the system can be installed to disk.
- Every build is booted in QEMU by CI, and the running system writes its own self-test verdict to the serial console.

What it is not:

- Not a kernel or a desktop written from scratch. The kernel is Debian's, the desktop is XFCE; HERM OS is the identity, the configuration and HERM AI on top. See `docs/ARCHITECTURE.md`.
- No AI model is bundled (the image is already near the 2 GiB release limit). HERM runs on its rule engine until a model is downloaded on the machine. See `docs/STATUS.md`.
- No app store, cyber-defence centre or self-healing subsystem in this release. `docs/FEATURE-MATRIX.md` states each one's real status.

Download: https://github.com/AshrafSharif953/herm-os/releases/download/nightly/herm-os-0.1.0-amd64.iso

Build: `.github/workflows/build-iso.yml` (CI) or `docs/BUILD.md` (local).

Status: `docs/STATUS.md` and `docs/TESTING.md`.

License: GPL-3.0-or-later for HERM OS's own code; bundled Debian packages keep their own licenses. HERM AI itself is proprietary and is fetched from its own repository at build time.
