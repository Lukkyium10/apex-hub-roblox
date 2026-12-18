# Apex Hub — دليل خطوة بخطوة (GitHub + Linkvertise + تفعيل كل 24 ساعة)

## شكل الفلو النهائي

1. المشاهد يفتح اليوتيوب/الشورتس ← يضغط الرابط الصغير (رابط `loader.lua` الخام أو مختصر له).
2. يلصق الرابط في الـ Executor ← يشتغل الـ Loader.
3. الـ Loader يفحص ملف التفعيل المحلي: لو التفعيل صالح (أقل من 24 ساعة) يشغّل الهَب مباشرة.
4. لو منتهي/غير موجود ← تظهر نافذة **Apex Hub - Key Required** فيها:
   - رابط Linkvertise (زر Copy Link).
   - مربع لإدخال المفتاح اليومي.
   - زر Activate.
5. المشاهد يذهب إلى رابط Linkvertise ← إعلان/عدّاد ← زر التخطي ← يتوجه تلقائياً إلى `gh-publish/key.txt` (الرابط الخام) حيث يظهر مفتاح اليوم.
6. ينسخ المفتاح (شكل `APEX-XXXXXX`) ويلصقه في النافذة ويضغط Activate ← يُكتب وقت انتهاء التفعيل (`os.time() + 86400`) في ملف `apex_hub_license.txt` ← يشتغل الهَب.
7. بعد 24 ساعة ينتهي التفعيل وتظهر النافذة من جديد بمفتاح اليوم الجديد.

المفتاح يتغير كل يوم الساعة 00:00 بتوقيت UTC+3 (الرياض).

---

## 1) تجهيز الملفات

من مجلد المشروع:

```powershell
# 1. توليد payload.dat و loader.lua (بنفس رابط payload ورابط Linkvertise)
python -X utf8 _pack_hub.py "https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/payload.dat" "https://linkvertise.com/<ID>/<SLUG>"

# 2. توليد مفتاح اليوم وكتابة gh-publish/key.txt
python -X utf8 _keygen.py --write

# 3. عرض مفاتيح الأيام القادمة (اختياري)
python -X utf8 _keygen.py --days 7
```

ملفات الرفع على GitHub:

| الملف | الغرض |
|---|---|
| `gh-publish/payload.dat` | الهَب مشفّر (base64 + XOR) — لا يُشارك رابطه مع أحد |
| `gh-publish/loader.lua` | الـ Loader الصغير اللي ينشره المشاهد/يُمرر عبر Linkvertise أو الرابط الصغير |
| `gh-publish/key.txt` | مفتاح اليوم — هذا هو **هدف رابط Linkvertise**، يُحدّث كل يوم |

> `gh-publish/loader.lua` هو اللي فيه الرابط الصغير (`key.txt` رابط خام لازم الريبو Public).

---

## 2) إنشاء ريبو GitHub العام

1. افتح GitHub Desktop ← **New repository**.
2. الاسم: `apex-hub` ← اختر **Public** (لازم Public حتى يعمل `raw.githubusercontent.com`).
3. انسخ إليها المجلد `gh-publish/` بما فيه `payload.dat` و `loader.lua` و `key.txt`.
4. Commit ثم **Publish repository**.

روابط الـ raw تصبح:

```
payload: https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/payload.dat
loader : https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/loader.lua
key    : https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/key.txt
```

---

## 3) إنشاء رابط Linkvertise

1. سجّل في `linkvertise.com` (Publisher).
2. **+ Create Link**.
3. **Target URL** = رابط `key.txt` الخام:
   `https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/key.txt`
   (وليس رابط `loader.lua` — لأن المستخدم لازم يشوف المفتاح بعد الإعلان).
4. اختر نوع الأرباح **CPM / Ad Gate**.
5. سمّ الرابط مثلاً `Apex Hub - Daily Key` وانسخ رابط Linkvertise الناتج (مثل `https://linkvertise.com/123456/apex-hub`).

---

## 4) تثبيت الروابط داخل الـ Loader

بعد ما يصير عندك رابط Linkvertise ورابط payload، شغّل:

```powershell
python -X utf8 _pack_hub.py "https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/payload.dat" "https://linkvertise.com/<ID>/<SLUG>"
```

ثم افتح GitHub Desktop ← Commit ← Push للتغييرات (`gh-publish/loader.lua` و `key.txt`).

---

## 5) الرابط الصغير الذي تنشره

انشر رابط الـ loader الخام:

```
https://raw.githubusercontent.com/<USERNAME>/apex-hub/main/gh-publish/loader.lua
```

أو اختصره عبر `is.gd` / `tinyurl.com` ليصير رابطاً قصيراً جداً (مثلاً `https://is.gd/apexhub`) وضعه في وصف الفيديو/البايو.

> لا تضع رابط `payload.dat` أبداً — أي شخص يفتحه لا يستفيد منه لأنه مشفّر، لكن الأهم أن المشاهد لازم يمر بنافذة المفتاح أولاً.

---

## 6) التشغيل اليومي (كل 24 ساعة)

المفتاح يتغير كل يوم. كل يوم قبل ما تنشر/بعد منتصف الليل بتوقيت الرياض:

```powershell
python -X utf8 _keygen.py --write
```

ثم GitHub Desktop ← Commit ← Push (تحديث `gh-publish/key.txt` فقط).

بديل أسهل: أبقِ `key.txt` على GitHub وعدّله يدوياً من المتصفح بمفتاح اليوم اللي يعطيه `python -X utf8 _keygen.py`.

---

## 7) اختبار سريع

1. افتح اللعبة في الإكسكيوتور والصق رابط `loader.lua` الخام ونفّذه.
2. أول تشغيل: لازم تظهر نافذة **Apex Hub - Key Required** مع رابط Linkvertise.
3. جرّب مفتاحاً غلطاً ← لازم تظهر رسالة **Invalid or expired key**.
4. افتح رابط Linkvertise ← أكمل الإعلان ← يفتح `key.txt` ← انسخ المفتاح ← الصقه ← **Activate** ← يشتغل الهَب.
5. أعد تشغيل الـ loader في نفس الجلسة/خلال 24 ساعة ← يشتغل مباشرة بدون نافذة.
6. لاختبار الانتهاء: في مجلد workspace للإكسكيوتور احذف `apex_hub_license.txt` أو عدّل الرقم بداخله لوقت قديم ← لازم تظهر النافذة من جديد.

---

## ملاحظات

- بعض الإكسكيوتورات ما تدعم `readfile`/`writefile`؛ وقتها التفعيل يبقى في الذاكرة فقط وتظهر النافذة مع كل تشغيل جديد.
- التفعيل يُحفظ في ملف `apex_hub_license.txt` (داخل مجلد workspace الخاص بالإكسكيوتور) بقيمة وقت الانتهاء بالثواني.
- `key.txt` يُقرأ من قبل المشاهد فقط بعد إعلان Linkvertise؛ الـ Loader يتحقق من المفتاح محلياً بدون إنترنت إضافي (نفس خوارزمية `_keygen.py`).
- إن أعدت توليد الـ payload وتغيّر عدد الـ chunks (`N`) لازم ترفع `loader.lua` الجديد أيضاً (نفس أمر `_pack_hub.py` يحدّثه).
- حساب Linkvertise قد يطلب تحقق هوية/وسيلة سحب (PayPal أو تحويل بنكي).
