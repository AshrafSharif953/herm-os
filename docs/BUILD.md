<div dir="rtl">

# بناء HERM OS

## آليًا (المسار المستخدم فعلًا)

`.github/workflows/build-iso.yml` عند كل دفعة إلى `main`:

1. يجلب كود هرم AI من مستودعه الخاص عبر السر `HERM_SRC_TOKEN`.
2. يبني الـISO داخل حاوية `debian:trixie` بصلاحيات كاملة (live-build يحتاجها).
3. يشغّل اختبارًا داخل chroot المبني: `herm --version`، `herm doctor`، ومجموعة اختبارات هرم.
4. يُقلع الـISO في QEMU وينتظر حكم الاختبار الذاتي من داخل النظام.
5. ينشر الـISO والبصمة والدليل في إصدار `nightly`.

## على جهاز لينكس

```bash
sudo apt-get install live-build debootstrap squashfs-tools xorriso
git clone https://github.com/AshrafSharif953/herm-os.git
git clone https://github.com/AshrafSharif953/herm-ai.git   # مستودع خاص، يحتاج صلاحية
cd herm-os
HERM_SRC=../herm-ai sudo -E bash scripts/ci-build.sh
```

النتيجة: `dist/herm-os-0.1.0-amd64.iso` و`dist/SHA256SUMS`.

يجب أن يعمل البناء على دبيان 13 أو حاوية `debian:trixie` وبصلاحيات root. البناء يفشل بوضوح إن كان كود هرم AI غير موجود، لأن صورة بلا التطبيق ليست صورة هرم OS.

## ما يفحصه البناء قبل أن ينجح

- `tests/check-repo.sh`: شكل المستودع، صحة صياغة السكربتات، وجود أصول الهوية.
- هرم AI يستورد ويعمل داخل chroot المبني.
- قائمة الإقلاع تحمل اسم HERM OS.
- المثبَّت موجود داخل الـISO.
- محتوى الـsquashfs يحوي كل ملف وعدت به `docs/FEATURE-MATRIX.md`.
- حجم الـISO أقل من 2 جيجابايت (حد أصول GitHub).

</div>

---

# Building HERM OS

## In CI (the path that is actually used)

`.github/workflows/build-iso.yml`, on every push to `main`:

1. Fetches HERM AI from its private repository using the `HERM_SRC_TOKEN` secret.
2. Builds the ISO inside a `debian:trixie` container with full privileges (live-build needs them).
3. Runs an in-chroot check of the built image: `herm --version`, `herm doctor`, and the app's unit suite.
4. Boots the ISO in QEMU and waits for the running system's own self-test verdict.
5. Publishes the ISO, its SHA256 and the evidence to the `nightly` release.

## On your own Linux machine

```bash
sudo apt-get install live-build debootstrap squashfs-tools xorriso
git clone https://github.com/AshrafSharif953/herm-os.git
git clone https://github.com/AshrafSharif953/herm-ai.git   # private, needs access
cd herm-os
HERM_SRC=../herm-ai sudo -E bash scripts/ci-build.sh
```

Result: `dist/herm-os-0.1.0-amd64.iso` and `dist/SHA256SUMS`.

Build on Debian 13 or in a `debian:trixie` container as root. The build stops loudly when the HERM AI source is missing: an image without the application is not a HERM OS image.

## What the build checks before it succeeds

- `tests/check-repo.sh`: repository shape, script syntax, branding assets present.
- HERM AI imports and runs inside the built chroot.
- The boot menu says HERM OS.
- The Debian installer is inside the ISO.
- The squashfs contains every file `docs/FEATURE-MATRIX.md` promises.
- The ISO is under 2 GiB (GitHub's release asset limit).
