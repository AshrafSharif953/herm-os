<div dir="rtl">

# سجل الاختبارات — HERM OS 0.1.0

كل سطر هنا نتيجة تشغيل فعلي، لا نية. التشغيل المرجعي: بناء `{{RUN_ID}}` على GitHub Actions.

## 1. فحوصات ثابتة (قبل البناء)

```bash
bash tests/check-repo.sh
```

تفحص: وجود مجلدات المستودع، صحة صياغة كل سكربت وخطاف، صلاحية التنفيذ، أسماء قوائم الحزم، وجود أصول الهوية، ووجود ملفات التوثيق التي تُنسخ داخل الصورة.

النتيجة: **{{CHECK_REPO}}**

## 2. التطبيق داخل chroot المبني (أثناء البناء)

```bash
chroot build/chroot /bin/sh -c 'PYTHONPATH=/opt/herm python3 -m herm --version'
chroot build/chroot /bin/sh -c 'cd /opt/herm && PYTHONPATH=/opt/herm python3 -m herm doctor'
chroot build/chroot /bin/sh -c 'cd /opt/herm && python3 -m unittest discover -s tests -t .'
```

الغرض: إثبات أن التطبيق يعمل على بايثون الصورة نفسها، لا على بايثون بيئة التطوير.

- `herm --version`: **{{APP_VERSION}}**
- `herm doctor`: **{{DOCTOR}}**
- مجموعة اختبارات هرم: **{{UNIT_TESTS}}**

## 3. محتوى الـISO

```bash
bash scripts/verify-iso.sh dist/herm-os-0.1.0-amd64.iso build/binary/live/filesystem.squashfs
```

تفحص داخل squashfs: الهوية، العربية، سطح المكتب، ملفات هرم AI، التشغيل التلقائي، خدمة الاختبار الذاتي، الحزم المطلوبة، والتوثيق.

النتيجة: **{{VERIFY_ISO}}**

## 4. الإقلاع في QEMU

```bash
bash scripts/ci-boot-test.sh dist/herm-os-0.1.0-amd64.iso dist/boot-evidence
```

يُقلع الـISO، يضغط Enter على قائمة الإقلاع، ينتظر رسائل النواة ثم userspace على الـserial console، ثم ينتظر **حكم النظام نفسه** من `herm-os-selftest.service`، ويصوّر سطح المكتب.

المخرجات: `boot-menu.png`, `boot-live.png`, `serial-live.log`, `herm-selftest.txt`.

- القائمة ظهرت: **{{BOOT_MENU}}**
- النواة ثم userspace: **{{BOOT_US}}**
- حكم الاختبار الذاتي: **{{SELFTEST}}**
- صورة سطح المكتب: **{{DESKTOP_SHOT}}**

## 5. ما لم يُختبر

- تثبيت كامل من البداية للنهاية على قرص (المثبَّت موجود ومُهيَّأ، لكن التشغيل لم يُنفَّذ).
- الإقلاع على عتاد حقيقي (كل الاختبارات داخل QEMU).
- نموذج محلي داخل الصورة (لا نموذج داخل الـISO).

</div>

---

# Test log — HERM OS 0.1.0

Every line here is a real run, not an intention. Reference run: build `{{RUN_ID}}` on GitHub Actions.

## 1. Static checks (before the build)

```bash
bash tests/check-repo.sh
```

Checks repository shape, script and hook syntax, executable bits, package-list names, branding assets, and the documentation the image carries.

Result: **{{CHECK_REPO}}**

## 2. The application inside the built chroot (during the build)

```bash
chroot build/chroot /bin/sh -c 'PYTHONPATH=/opt/herm python3 -m herm --version'
chroot build/chroot /bin/sh -c 'cd /opt/herm && PYTHONPATH=/opt/herm python3 -m herm doctor'
chroot build/chroot /bin/sh -c 'cd /opt/herm && python3 -m unittest discover -s tests -t .'
```

The point: prove the app runs on the image's Python, not on the development machine's.

- `herm --version`: **{{APP_VERSION}}**
- `herm doctor`: **{{DOCTOR}}**
- HERM's own unit suite: **{{UNIT_TESTS}}**

## 3. ISO content

```bash
bash scripts/verify-iso.sh dist/herm-os-0.1.0-amd64.iso build/binary/live/filesystem.squashfs
```

Checks inside the squashfs: identity, Arabic, desktop, HERM AI files, autostart, the self-test service, required packages, documentation.

Result: **{{VERIFY_ISO}}**

## 4. Boot in QEMU

```bash
bash scripts/ci-boot-test.sh dist/herm-os-0.1.0-amd64.iso dist/boot-evidence
```

Boots the ISO, presses Enter on the boot menu, waits for kernel output and then userspace on the serial console, then waits for **the system's own verdict** from `herm-os-selftest.service`, and screenshots the desktop.

Artifacts: `boot-menu.png`, `boot-live.png`, `serial-live.log`, `herm-selftest.txt`.

- Boot menu appeared: **{{BOOT_MENU}}**
- Kernel, then userspace: **{{BOOT_US}}**
- Self-test verdict: **{{SELFTEST}}**
- Desktop screenshot: **{{DESKTOP_SHOT}}**

## 5. What was not tested

- A full end-to-end install to disk (the installer is present and preseeded; the run was not executed).
- Boot on real hardware (everything here is QEMU).
- A local model inside the image (no model in the ISO).
