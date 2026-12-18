<div dir="rtl">

# التجربة والتثبيت

## في VirtualBox

1. نزّل `herm-os-0.1.0-amd64.iso` وتأكد من بصمة SHA256 المرفقة.
2. VirtualBox → New → النوع Linux، الإصدار Debian (64-bit).
3. الذاكرة: **2048 ميجا على الأقل** (سطح المكتب + المتصفح + هرم). المعالج: نواتان.
4. Settings → Storage → أضف الـISO في قرص DVD.
5. اقلع. ستظهر قائمة إقلاع باسم **HERM OS**.

## على فلاشة

```bash
sudo dd if=herm-os-0.1.0-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

(`/dev/sdX` هو الفلاشة، لا القرص الذي عليه نظامك.)

## الدخول

- الجلسة الحية: المستخدم `herm`، وكلمة المرور الافتراضية لصورة دبيان الحية `live`. الدخول تلقائي في الوضع الحي.
- سطح المكتب يفتح، وهرم AI يبدأ معه ويفتح الشات على `127.0.0.1:8765`.

## أول ما تفعله داخل النظام

```bash
herm --version
herm doctor                       # ماذا يستطيع هذا الجهاز أن يشغّل
cd ~/HERM
herm run --workspace ~/HERM --yes "حلل ملف examples/sales.csv وقولي أعلى ٣ منتجات بالمبيعات"
```

هرم يعمل بلا نموذج (محرك قواعد). لتنزيل نموذج محلي:

```bash
curl -fsSL https://ollama.com/install.sh | sh   # يحتاج إنترنت وصلاحية root
ollama pull qwen2.5:3b-instruct
```

بعدها `herm doctor` يعرض النموذج، وهرم يستخدمه في الفهم والصياغة.

## التثبيت على القرص

في قائمة الإقلاع اختر **Install HERM OS**. المثبَّت هو مثبَّت دبيان الرسومي، مُهيَّأ بالعربية ولوحة المفاتيح المصرية وتوقيت القاهرة، ويسألك فقط: القرص، اسم المستخدم، كلمة المرور.

</div>

---

# Trying and installing HERM OS

## In VirtualBox

1. Download `herm-os-0.1.0-amd64.iso` and check it against the published SHA256.
2. VirtualBox → New → type Linux, version Debian (64-bit).
3. Memory: **at least 2048 MB** (desktop + browser + HERM). CPUs: 2.
4. Settings → Storage → attach the ISO to the optical drive.
5. Boot. The boot menu says **HERM OS**.

## On a USB stick

```bash
sudo dd if=herm-os-0.1.0-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

(`/dev/sdX` is the stick, not the disk your system is on.)

## Signing in

- Live session: user `herm`; Debian live images use the password `live`. The live session logs in automatically.
- The desktop comes up, and HERM AI starts with it and opens its chat at `127.0.0.1:8765`.

## First things to run

```bash
herm --version
herm doctor
cd ~/HERM
herm run --workspace ~/HERM --yes "حلل ملف examples/sales.csv وقولي أعلى ٣ منتجات بالمبيعات"
```

HERM works without a model (rule engine). For a local model:

```bash
curl -fsSL https://ollama.com/install.sh | sh   # needs network and root
ollama pull qwen2.5:3b-instruct
```

After that `herm doctor` lists the model and HERM uses it for understanding and prose.

## Installing to disk

Choose **Install HERM OS** in the boot menu. It is Debian's graphical installer, preseeded for Arabic, an Egyptian keyboard and Cairo time, and it asks only for the disk, the user name and the password.
