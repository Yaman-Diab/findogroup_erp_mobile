# حزمة بناء تطبيق ERP (Flutter) بواسطة وكيل برمجة

## ما فيها
- `AGENTS.md` (في الجذر): أول ملف يقرؤه الوكيل ويوجّهه لـ RUNNER.
- `docs/ai/00_RUNNER.md`: دليل تشغيل الوكيل (الحلقة، القواعد، إدارة الـ context، التقارير).
- `docs/ai/prompts/T01 … T31`: 31 مهمة صغيرة بالترتيب (الأساسات ← المحرك العام ← Workspace ← Sales ← Clients ← Projects ← الجودة ← التسليم).
- `docs/ai/PROGRESS.md`: جدول الحالة + الـ handoff الحالي + الافتراضات + **تقرير لكل مهمة** (ملف واحد).
- `docs/ai/CONVENTIONS.md` و`DESIGN_TOKENS.md` و`MODULES.md`: المعمارية، ألوان وخطوط الموقع، وخريطة الشاشات الـ 33 مع الـ API.
- `docs/api/ENTITIES.md`: ملخص جاهز لحقول ومراحل 26 كيانًا من الـ API.
- `tools/`: `progress.py` (تتبع التقدم)، `api_entity.py` (قراءة الـ API دون فتح الملف الضخم)، `check.sh` / `check.ps1` (format + analyze + test).

## التركيب (مرة واحدة)
1. فك الضغط داخل **جذر مشروع Flutter** (يدمج `docs` و`tools` و`AGENTS.md`).
2. ضع `openapi.json` في `docs/api/`.
3. ضع ملفات الخط في `assets/fonts/` (من Google Fonts): `IBMPlexSansArabic-Regular.ttf` و`-Medium` و`-SemiBold` و`-Bold`.
4. تأكد من وجود: `git init` (وأول commit)، Python 3، Flutter.
5. اجعل الوكيل يعمل بوضع **auto-approve / full-auto** للأوامر داخل مجلد المشروع، حتى لا يتوقف ينتظر موافقتك.

## تشغيل الوكيل (الصق هذا)
```text
Read AGENTS.md, then docs/ai/00_RUNNER.md completely. Then follow the loop in RUNNER §2 starting with
`python tools/progress.py next`. Execute the tasks T01..T31 one after another, autonomously, without asking me
anything and without stopping between tasks, until `progress.py next` prints ALL DONE. Do not paste code in chat;
write files directly. After each finished task print one line only. Reply to me in Arabic.
```

## إذا توقف (انتهى الـ context أو الجلسة)
```text
Continue. Read AGENTS.md and docs/ai/00_RUNNER.md, run `python tools/progress.py status` then `next`, read that task's
prompt and the Current handoff in docs/ai/PROGRESS.md, and resume exactly where the Note says. Same rules: no questions, no stopping.
```
لا يضيع شيء عند التوقف: كل خطوة تُحفظ بـ commit وملاحظة "resume at step N" في الجدول.

## المتابعة
- `python tools/progress.py status` أو افتح أعلى `docs/ai/PROGRESS.md`.
- ⛔ = مهمة متعثرة بعد 3 محاولات؛ يكمل الوكيل غيرها ويكتب السبب في التقرير.
- ✅* = أنجزها بدون القدرة على تشغيل Flutter؛ شغّل أنت `tools/check.ps1` وأرسل لي الأخطاء إن وُجدت.

## ملاحظات صريحة
- لا توجد أداة تضمن عدم التوقف تمامًا؛ التصميم هنا يجعل الاستئناف بلا فقدان وبأمر واحد.
- شاشات بلا endpoint (لوحة المبيعات، تحليلاتها، ربحية المشروع، بوابة العميل) وشاشة Scope of work (ربط غير مؤكد) مسجّلة كافتراضات.
- شاشات تسجيل الدخول خارج هذه المرحلة.
