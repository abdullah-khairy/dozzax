# دليل تتبع مشاكل Supabase - ContactEstimationPage

## 🔍 كيفية تتبع المشاكل

### 1. تفعيل Debug Logs
افتح Console في VS Code واستخدم:
```bash
flutter run -d chrome --web-port 8080
# أو
flutter run -d macos
```
ابحث عن الرسائل التي تبدأ بـ: `🔄`, `✅`, `❌`, `🚫`, `🗄️`

### 2. المشاكل الشائعة وحلولها

#### المشكلة: "لا توجد ميزات متاحة"
```
⚠️ لا توجد ميزات في قاعدة البيانات
```

**الحل:**
1. تحقق من أن جدول `featurePrices` موجود في Supabase
2. أضف بعض السجلات الاختبارية:
```sql
INSERT INTO featurePrices (feature_name, price, days, created_at) VALUES
('Frontend Development', 500, 5, NOW()),
('Backend Development', 700, 7, NOW()),
('Database Design', 300, 3, NOW());
```

#### المشكلة: "خطأ في المصادقة"
```
🚫 خطأ في المصادقة: ...
```

**الحل:**
تحقق من RLS (Row Level Security) rules في Supabase:
1. اذهب إلى: Auth > Policies
2. تأكد من أن جدول `featurePrices` له سياسة SELECT عامة:
```sql
-- للقراءة بدون دعوة
CREATE POLICY "Enable read access for all users"
ON public.featurePrices FOR SELECT
USING (true);

-- للكتابة (إذا لزم الأمر)
CREATE POLICY "Enable insert for all users"
ON public.requistclint FOR INSERT
WITH CHECK (true);
```

#### المشكلة: "خطأ في قاعدة البيانات"
```
🗄️ خطأ في قاعدة البيانات: ...
```

**الحل:**
1. تحقق من أسماء الأعمدة:
   - `feature_name` (NOT featureName)
   - `price`
   - `days`
   - `id`
   - `date` (أو `created_at`)

2. استخدم SQL Query للتحقق:
```sql
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'featurePrices';
```

#### المشكلة: "لا يوجد اتصال إنترنت"
```
❌ لا يوجد اتصال إنترنت...
```

**الحل:**
تأكد من:
- الاتصال بشبكة إنترنت
- أنت لست في mode offline
- جدار ناري لا يحجب اتصال Supabase

### 3. التحقق اليدوي من البيانات

#### اختبر الاتصال مباشرة:
```dart
// أضفها في _fetchFeatures بدلاً من select
final response = await Supabase.instance.client
    .from('featurePrices')
    .select('*')
    .limit(5);
    
print('Response: $response');
```

#### اختبر تنسيق JSON:
```dart
// تحقق من البيانات المرجعة
final data = await Supabase.instance.client
    .from('featurePrices')
    .select();

for (var item in data) {
  print('Item: $item');
  print('Keys: ${item.keys}');
}
```

### 4. ملخص الأعمدة المتوقعة

| الحقل | النوع | الوصف |
|------|------|-------|
| `id` | int | المفتاح الأساسي |
| `feature_name` | string | اسم الميزة |
| `price` | int | السعر |
| `days` | int | عدد الأيام |
| `date` / `created_at` | timestamp | تاريخ الإنشاء |

### 5. خطوات الفحص السريعة

- [ ] هل Supabase URL صحيح في `main.dart`?
  ```dart
  await Supabase.initialize(
    url: 'https://lsgjlstekpxfzbsrfpni.supabase.co', // ✅ تحقق
    anonKey: '...', // ✅ تحقق
  );
  ```

- [ ] هل جدول `featurePrices` موجود؟
  ```sql
  SELECT * FROM information_schema.tables 
  WHERE table_name = 'featurePrices';
  ```

- [ ] هل RLS مفعل؟
  اذهب إلى Database > Tables > featurePrices > RLS

- [ ] هل هناك سياسات؟
  ```sql
  SELECT policy_name, permissive, roles 
  FROM pg_policies 
  WHERE tablename = 'featurePrices';
  ```

### 6. إنشاء الجدول من الصفر

```sql
-- إنشاء جدول featurePrices
CREATE TABLE IF NOT EXISTS public.featurePrices (
  id BIGSERIAL PRIMARY KEY,
  feature_name TEXT NOT NULL,
  price INTEGER NOT NULL DEFAULT 0,
  days INTEGER NOT NULL DEFAULT 0,
  date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- تفعيل RLS
ALTER TABLE public.featurePrices ENABLE ROW LEVEL SECURITY;

-- سياسة القراءة العامة
CREATE POLICY "Enable read access for all users"
ON public.featurePrices FOR SELECT
USING (true);

-- سياسة الكتابة (إذا لزم)
CREATE POLICY "Enable insert for all users"
ON public.featurePrices FOR INSERT
WITH CHECK (true);

-- إضافة البيانات الاختبارية
INSERT INTO public.featurePrices (feature_name, price, days)
VALUES
  ('واجهة أمامية', 500, 5),
  ('خلفية', 700, 7),
  ('قاعدة بيانات', 300, 3),
  ('تصميم UX/UI', 600, 6);
```

### 7. إنشاء جدول requistclint

```sql
-- إنشاء جدول الطلبات
CREATE TABLE IF NOT EXISTS public.requistclint (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  project_type TEXT NOT NULL DEFAULT 'Custom Development',
  details TEXT DEFAULT '',
  features JSONB DEFAULT '[]'::jsonb,
  date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- تفعيل RLS
ALTER TABLE public.requistclint ENABLE ROW LEVEL SECURITY;

-- سياسة الكتابة العامة
CREATE POLICY "Enable insert for all users"
ON public.requistclint FOR INSERT
WITH CHECK (true);

-- سياسة القراءة (للموظفين فقط)
CREATE POLICY "Enable read for authenticated users"
ON public.requistclint FOR SELECT
USING (auth.role() = 'authenticated');
```

---

## 📱 اختبار التطبيق

بعد إضافة البيانات، شغّل التطبيق وتحقق من:

1. **Console Output:**
   - ابحث عن `🔄 جاري جلب الميزات`
   - ابحث عن `✅ تم جلب البيانات بنجاح`
   - تحقق من عدد الميزات المحملة

2. **واجهة المستخدم:**
   - هل الميزات تظهر كـ FilterChips؟
   - هل يمكنك تحديدها؟
   - هل يتم حساب السعر والأيام بشكل صحيح؟

3. **إرسال الطلب:**
   - هل يظهر spinner التحميل؟
   - هل تظهر رسالة النجاح؟
   - هل البيانات تصل إلى Supabase؟

---

## 🆘 للمزيد من المساعدة

1. تحقق من Console في VS Code
2. اقرأ رسائل الخطأ الكاملة
3. استخدم Supabase Dashboard للتحقق المباشر
4. جرّب الاستعلامات SQL مباشرة

