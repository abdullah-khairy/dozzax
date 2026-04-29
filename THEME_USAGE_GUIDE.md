# 🎨 دليل استخدام نظام الألوان والـ Theme

## 🚀 البدء السريع

### 1️⃣ الألوان الأساسية
```dart
import 'package:dozzax/theme/app_colors.dart';

// استخدام الألوان الثابتة
Container(
  color: AppColors.primary,  // بنفسجي #6C63FF
  child: Text(
    'Hello',
    style: TextStyle(color: AppColors.darkText),  // أبيض في Dark
  ),
)
```

### 2️⃣ الألوان الديناميكية
```dart
import 'package:dozzax/theme/app_colors.dart';

// تحديث تلقائي حسب الـ Theme
final isDark = Theme.of(context).brightness == Brightness.dark;

Container(
  color: isDark ? AppColors.darkBg : AppColors.lightBg,
  child: Text(
    'Dynamic Color',
    style: TextStyle(
      color: isDark ? AppColors.darkText : AppColors.lightText,
    ),
  ),
)
```

### 3️⃣ التدرجات
```dart
// تدرج ديناميكي
decoration: BoxDecoration(
  gradient: Theme.of(context).brightness == Brightness.dark
      ? AppColors.darkGradient
      : AppColors.lightGradient,
)
```

---

## 🔄 تبديل الـ Theme

### في أي مكان في التطبيق:
```dart
Consumer<ThemeProvider>(
  builder: (context, themeProvider, child) {
    return FloatingActionButton(
      onPressed: () => themeProvider.toggleTheme(),
      child: Icon(
        themeProvider.isDarkMode 
          ? Icons.light_mode 
          : Icons.dark_mode,
      ),
      tooltip: 'Toggle Theme',
    );
  },
)
```

---

## 🎨 اختيار الألوان

### للخلفيات:
```dart
backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
```

### للنصوص:
```dart
// النص الأساسي
style: TextStyle(
  color: isDark ? AppColors.darkText : AppColors.lightText,
)

// النص الثانوي
style: TextStyle(
  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
)
```

### للحدود:
```dart
border: Border.all(
  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
)
```

### للسطوح (Cards, Containers):
```dart
decoration: BoxDecoration(
  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
)
```

---

## 📦 الألوان المتاحة

### Basic Colors
```dart
AppColors.primary         // #6C63FF - بنفسجي
AppColors.primaryLight    // #7E78FF - بنفسجي فاتح
AppColors.primaryDark     // #4C45CC - بنفسجي غامق
```

### Status Colors
```dart
AppColors.success  // #00D9A3 - أخضر ✅
AppColors.warning  // #FFA500 - برتقالي ⚠️
AppColors.error    // #FF6B6B - أحمر ❌
AppColors.info     // #00D9FF - أزرق ℹ️
```

### Dark Mode
```dart
AppColors.darkBg              // #0A0A0A
AppColors.darkSurface         // #151515
AppColors.darkSecondary       // #1A1A2E
AppColors.darkText            // #FFFFFF
AppColors.darkTextSecondary   // #FFFFFFB2
AppColors.darkBorder          // #2A2A3E
AppColors.darkGradient        // تدرج جميل
```

### Light Mode
```dart
AppColors.lightBg             // #FAFAFA
AppColors.lightSurface        // #FFFFFF
AppColors.lightSecondary      // #F5F5F5
AppColors.lightText           // #1A1A2E
AppColors.lightTextSecondary  // #666666
AppColors.lightBorder         // #E0E0E0
AppColors.lightGradient       // تدرج جميل
```

---

## 💡 نصائح مهمة

### ✅ افضل الممارسات:

1. **استخدم AppColors قدر الإمكان**
   ```dart
   ✅ color: AppColors.primary
   ❌ color: Color(0xFF6C63FF)
   ```

2. **تحقق من الـ Theme قبل الاستخدام**
   ```dart
   ✅ final isDark = Theme.of(context).brightness == Brightness.dark;
   ❌ لا تفترض أن الـ Dark Mode دائماً نشط
   ```

3. **استخدم Consumer للتحديثات الديناميكية**
   ```dart
   ✅ Consumer<ThemeProvider>(builder: ...)
   ❌ لا تستخدم المتغيرات المحلية فقط
   ```

4. **الألوان الأساسية موحدة**
   ```dart
   ✅ AppColors.primary يبقى نفسه في كلا الوضعين
   ✅ الخلفيات والنصوص فقط تتغير
   ```

---

## 🔧 إضافة لون جديد

### في `lib/theme/app_colors.dart`:

```dart
// أضف اللون الجديد للـ class
static const Color customColor = Color(0xFFXXXXXX);

// أضفه للـ Dark و Light إن لزم الأمر
static const Color darkCustom = Color(0xFFXXXXXX);
static const Color lightCustom = Color(0xFFXXXXXX);
```

### ثم استخدمه:
```dart
color: AppColors.customColor
```

---

## 📱 أمثلة عملية

### مثال 1: Card مع ألوان ديناميكية
```dart
Card(
  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
  child: Container(
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      ),
    ),
    child: Column(
      children: [
        Text(
          'Title',
          style: TextStyle(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Subtitle',
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
      ],
    ),
  ),
)
```

### مثال 2: زر مع gradient
```dart
Container(
  decoration: BoxDecoration(
    gradient: Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkGradient
        : AppColors.lightGradient,
    borderRadius: BorderRadius.circular(12),
  ),
  child: ElevatedButton(
    onPressed: () {},
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
    ),
    child: Text('Press Me'),
  ),
)
```

### مثال 3: حالة النجاح/الخطأ
```dart
Container(
  color: _isSuccess ? AppColors.success : AppColors.error,
  child: Text(
    _isSuccess ? 'Success!' : 'Error!',
    style: TextStyle(color: Colors.white),
  ),
)
```

---

## ⚡ الأداء والتحسينات

- ✅ تحديثات **فورية** عند تبديل الـ Theme
- ✅ **لا تحتاج** لإعادة تشغيل التطبيق
- ✅ استهلاك **منخفض للذاكرة**
- ✅ عمل **سلس** مع الحركات والانتقالات

---

## 🐛 استكشاف الأخطاء

### المشكلة: الألوان لا تتحدث عند التبديل

**الحل:**
```dart
// استخدم Consumer أو Builder
✅ Consumer<ThemeProvider>(builder: (context, provider, child) { ... })

❌ لا تستخدم الـ context مباشرة في build method
```

### المشكلة: ألوان غير متطابقة بين الصفحات

**الحل:**
```dart
// استخدم AppColors دائماً
✅ color: AppColors.primary

❌ لا تستخدم ألوان مختلفة
```

---

## 📞 الدعم والمساعدة

للأسئلة أو المشاكل:
1. تحقق من `THEME_DOCUMENTATION.md`
2. راجع الأمثلة في `lib/pages/`
3. استخدم الـ DevTools للتحقق من الألوان

---

**استمتع بنظام الألوان الاحترافي! 🎨✨**
