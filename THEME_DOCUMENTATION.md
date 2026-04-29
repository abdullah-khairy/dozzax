# نظام الألوان والـ Theme في تطبيق Dozza X

## نظرة عامة
تم تطوير نظام ألوان شامل يدعم **Dark Mode** و **Light Mode** بسلاسة. تم استخدام `Provider` لتتبع حالة الـ Theme والتنقل بين الأكوان.

## ملفات النظام

### 1. `lib/theme/app_colors.dart`
يحتوي على جميع الألوان المستخدمة في التطبيق:

#### Dark Mode Colors
- **Background**: `#0A0A0A` - أسود فاخر رئيسي
- **Surface**: `#151515` - رمادي غامق
- **Secondary**: `#1A1A2E` - أزرق غامق جداً
- **Text**: `#FFFFFF` - أبيض
- **Secondary Text**: `#FFFFFFB2` - أبيض مع شفافية

#### Light Mode Colors
- **Background**: `#FAFAFA` - أبيض فاتح جداً
- **Surface**: `#FFFFFF` - أبيض خالص
- **Secondary**: `#F5F5F5` - رمادي خفيف جداً
- **Text**: `#1A1A2E` - أسود غامق
- **Secondary Text**: `#666666` - رمادي

#### Primary & Accent Colors (متطابقة في كلا الوضعين)
- **Primary**: `#6C63FF` - بنفسجي رئيسي ✨
- **Primary Light**: `#7E78FF` - بنفسجي فاتح
- **Primary Dark**: `#4C45CC` - بنفسجي غامق
- **Success**: `#00D9A3` - أخضر
- **Warning**: `#FFA500` - برتقالي
- **Error**: `#FF6B6B` - أحمر
- **Info**: `#00D9FF` - أزرق فاتح

### 2. `lib/theme/color_helper.dart`
يوفر دوال مساعدة للحصول على الألوان الديناميكية بناءً على الـ Theme الحالي.

## كيفية الاستخدام

### في files الستاتيك:
```dart
// الاستيراد
import 'package:dozzax/theme/app_colors.dart';

// استخدام الألوان المباشرة
backgroundColor: AppColors.primary
textColor: AppColors.darkText

// استخدام التدرجات
decoration: BoxDecoration(
  gradient: AppColors.darkGradient
)
```

### في files الديناميكية:
```dart
// الاستيراد
import 'package:dozzax/theme/app_colors.dart';

// الحصول على اللون الديناميكي
final isDark = Theme.of(context).brightness == Brightness.dark;

backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg
textColor: isDark ? AppColors.darkText : AppColors.lightText
```

### تبديل الـ Theme:
```dart
// داخل أي widget
Consumer<ThemeProvider>(
  builder: (context, themeProvider, child) {
    return IconButton(
      icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode),
      onPressed: () => themeProvider.toggleTheme(),
    );
  },
)
```

## ملفات معدلة

✅ **lib/main.dart**
- تم إضافة `ThemeProvider`
- استخدام `AppTheme.darkTheme()` و `AppTheme.lightTheme()`
- دعم `Consumer<ThemeProvider>` للتحديثات الديناميكية

✅ **lib/pages/Home.dart**
- استبدال الألوان الثابتة بـ AppColors
- استخدام الألوان الديناميكية حسب الـ Theme

✅ **lib/pages/AmoProductPage.dart**
- تحديث backgroundColor
- استخدام AppColors للألوان الأساسية

✅ **lib/pages/ContactEstimationPage.dart**
- إضافة استيراد AppColors

✅ **lib/pages/PortfolioPage.dart**
- تحديث النسق الديناميكي

✅ **lib/pages/MainFooter.dart**
- إضافة دعم الألوان الديناميكية

## المميزات

### 🎨 الألوان الرئيسية
- البنفسجي `#6C63FF` موحد في كلا الوضعين
- يطابق ألوان موقع Dozzax الرسمي

### 🌙 Dark Mode (الافتراضي)
- خلفية سوداء فاخرة لراحة العين
- تباين عالي مع نصوص بيضاء
- تدرج جميل من الأزرق الغامق إلى الأسود

### ☀️ Light Mode
- خلفية بيضاء فاتحة احترافية
- نصوص سوداء غامقة للوضوح
- تدرج ناعم من الرمادي الفاتح إلى الأبيض

### 🔄 تحديثات ديناميكية
- تبديل فوري بين الأوضاع
- جميع الـ Widgets تتحدث تلقائياً
- لا حاجة لإعادة تشغيل التطبيق

## نصائح الاستخدام

1. **استخدم AppColors الثابتة** عندما تكون الألوان ثابتة
2. **استخدم isDark + conditional** عندما تحتاج لألوان ديناميكية
3. **استخدم ColorHelper** عندما تريد دالة مساعدة منظمة
4. **تجنب الألوان المحددة مباشرة** مثل `Color(0xFF6C63FF)`

## الخطوات التالية

- [ ] تطبيق الألوان الديناميكية على جميع الصفحات المتبقية
- [ ] إضافة زر تبديل الـ Theme في الـ AppBar
- [ ] حفظ تفضيل الـ Theme في التخزين المحلي
- [ ] تطبيق الألوان على جميع المكونات وأصغر التفاصيل
