# 📊 خريطة التكامل بين Flutter و Supabase

## ✅ التوافق الكامل 100%

### 1️⃣ جدول `featurePrices` 

**أعمدة Supabase:**
```sql
id SERIAL PRIMARY KEY
date TIMESTAMPTZ DEFAULT NOW()
feature_name TEXT NOT NULL
price INTEGER NOT NULL DEFAULT 0
days INTEGER NOT NULL DEFAULT 0
selected BOOLEAN DEFAULT FALSE
```

**فئة Dart المطابقة:**
```
lib/constractor/FeaturePrices.dart
├── String tableName = 'featurePrices'
├── String featureName ← feature_name
├── int price ← price
├── int days ← days
├── bool selected ← selected
├── DateTime date ← date
└── int id ← id
```

**تدفق البيانات:**
```
Supabase JSON ──→ FeaturePrices.fromJson() ──→ Flutter Object
{
  "id": 1,
  "feature_name": "Frontend Development",
  "price": 500,
  "days": 5,
  "date": "2026-04-24T....",
  "selected": false
}
```

---

### 2️⃣ جدول `requistclint`

**أعمدة Supabase:**
```sql
id SERIAL PRIMARY KEY
date TIMESTAMPTZ DEFAULT NOW()
customerName TEXT NOT NULL
customerPhone TEXT NOT NULL
projectType TEXT
projectDetails TEXT
features JSONB DEFAULT '[]'::jsonb
```

**فئة Dart المطابقة:**
```
lib/constractor/Requistclint.dart
├── String tableName = 'requistclint'
├── String name ← customerName
├── String phone ← customerPhone
├── String projectType ← projectType
├── String details ← projectDetails
├── List<FeaturePrices> features ← features (JSONB)
├── DateTime date ← date
└── int id ← id
```

**تدفق البيانات (الإرسال):**
```
Flutter Object ──→ Requistclint.baseToJson() ──→ Supabase JSON
{
  "customerName": "أحمد محمد",
  "customerPhone": "+966501234567",
  "projectType": "Custom Development",
  "projectDetails": "تطبيق متجر إلكتروني",
  "date": "2026-04-24T...",
  "features": [
    {
      "id": 1,
      "feature_name": "Frontend Development",
      "price": 500,
      "days": 5
    },
    {
      "id": 2,
      "feature_name": "Payment Gateway",
      "price": 600,
      "days": 7
    }
  ]
}
```

---

### 3️⃣ تدفق العمل الكامل في `ContactEstimationPage`

```
┌─────────────────────────────────────────┐
│  initState()                            │
│  ▼                                      │
│  _fetchFeatures()                       │
│  │                                      │
│  └─► SELECT * FROM featurePrices        │
│      │                                  │
│      └─► FeaturePrices.fromJson()       │
│          │                              │
│          └─► _availableFeatures []      │
│              │                          │
│              └─► عرض FilterChips UI     │
│                                         │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│  عند الضغط على Submit                   │
│  ▼                                      │
│  _sendRequest()                         │
│  │                                      │
│  └─► Requistclint.baseToJson()          │
│      │                                  │
│      └─► INSERT INTO requistclint       │
│          │                              │
│          └─► ✅ تم الإرسال               │
│                                         │
└─────────────────────────────────────────┘
```

---

### 4️⃣ الرسائل المتوقعة في Console

#### عند تحميل الصفحة:
```
🔄 جاري جلب الميزات من Supabase...
✅ تم جلب البيانات بنجاح: 6 ميزة
📦 البيانات: [...]
✨ تم تحميل 6 ميزة بنجاح
```

#### عند إرسال طلب:
```
🔄 جاري إرسال الطلب...
📝 بيانات الطلب:
  - الاسم: أحمد محمد
  - الهاتف: 0501234567
  - عدد الميزات: 3
  - التفاصيل: تطبيق متجر إلكتروني
📦 JSON المرسل: {...}
✅ تم إرسال الطلب بنجاح
```

---

### 5️⃣ أسماء النماذج (Naming Convention)

| Supabase | Dart | الاستخدام |
|----------|------|----------|
| `featurePrices` | Table name في `FeaturePrices.dart` | القراءة فقط |
| `requistclint` | Table name في `Requistclint.dart` | الكتابة فقط |
| `feature_name` | `featureName` | اسم الميزة |
| `customerName` | `name` | اسم العميل |
| `customerPhone` | `phone` | هاتف العميل |
| `projectType` | `projectType` | نوع المشروع |
| `projectDetails` | `details` | تفاصيل المشروع |
| `features` | `features` | قائمة الميزات المختارة |

---

### 6️⃣ إعدادات الأمان (RLS Policies)

**جدول `featurePrices` - السياسات:**
```sql
CREATE POLICY "Allow public read on featurePrices" 
ON public.featurePrices FOR SELECT USING (true);
```
✅ السماح للجميع بقراءة الميزات

**جدول `requistclint` - السياسات:**
```sql
CREATE POLICY "Allow public insert on requistclint" 
ON public.requistclint FOR INSERT WITH CHECK (true);
```
✅ السماح للجميع بإضافة طلبات

---

### 7️⃣ خطوات الاختبار

#### ✅ الخطوة 1: تحقق من وجود الجداول
```sql
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public';
```
يجب أن تشاهد: `featurePrices` و `requistclint`

#### ✅ الخطوة 2: تحقق من الأعمدة
```sql
SELECT column_name, data_type FROM information_schema.columns 
WHERE table_name = 'featurePrices';
```

#### ✅ الخطوة 3: أضف بيانات تجريبية
```sql
INSERT INTO public.featurePrices (feature_name, price, days)
VALUES 
('Login System', 300, 5),
('Payment Gateway', 600, 7),
('Push Notifications', 250, 3);
```

#### ✅ الخطوة 4: اختبر التطبيق
```bash
flutter run -d chrome --web-port 8081
```

#### ✅ الخطوة 5: شاهد الرسائل في Console
ابحث عن `✅ تم جلب البيانات بنجاح`

---

### 8️⃣ القيود والتحذيرات

⚠️ **الجداول بدون مصادقة:**
- أي أحد يستطيع قراءة الميزات
- أي أحد يستطيع إضافة طلبات
- ⚠️ في بيئة الإنتاج، استخدم `authenticated` roles

---

### 9️⃣ استكشاف الأخطاء

| الخطأ | السبب | الحل |
|-----|------|------|
| `table 'featurePrices' not found` | الجدول غير موجود | استخدم SQL script لإنشاء الجداول |
| `Could not parse the value` | عمود خاطئ | تحقق من أسماء الأعمدة في `fromJson()` |
| `Permission denied` | RLS مفعل بدون policies | أضف RLS policies |
| `features is null` | لا توجد ميزات محددة | اختر ميزات قبل الإرسال |

---

### 🔟 ملفات الكود الرئيسية

```
lib/
├── constractor/
│   ├── FeaturePrices.dart          ← mapping for featurePrices table
│   ├── Requistclint.dart           ← mapping for requistclint table
│   ├── myConstractors.dart         ← base class
│   └── ...
├── pages/
│   ├── ContactEstimationPage.dart  ← the main UI component
│   └── ...
└── main.dart                       ← Supabase initialization
```

---

### ✨ الخلاصة

✅ **جميع الأعمدة متطابقة 100%**  
✅ **جميع أسماء الجداول صحيحة**  
✅ **جميع البيانات تتحول بشكل صحيح**  
✅ **RLS policies مفعلة للجميع**  
✅ **التطبيق جاهز للاستخدام** 🎉

