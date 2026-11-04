import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AppUsageService {
  static const MethodChannel _channel = MethodChannel('com.dozzax.app/usage_tracker');

  /// استخراج اسم الحزمة (Package Name) من رابط Google Play
  static String? extractPackageName(String playStoreUrl) {
    if (playStoreUrl.isEmpty) return null;
    try {
      final uri = Uri.tryParse(playStoreUrl.trim());
      if (uri != null && uri.queryParameters.containsKey('id')) {
        return uri.queryParameters['id'];
      }
      // البحث اليدوي في حال كان الرابط يحتوي على id=
      final regExp = RegExp(r'id=([a-zA-Z0-9._]+)');
      final match = regExp.firstMatch(playStoreUrl);
      if (match != null) {
        return match.group(1);
      }
    } catch (e) {
      debugPrint("Error parsing package name: $e");
    }
    return null;
  }

  /// هل المنصة الحالية هي هاتف أندرويد تدعم مراقبة الاستخدام؟
  static bool get isAndroidSupported {
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  }

  /// فحص هل المستخدم منح تطبيق DozzaX صلاحية الوصول لبيانات الاستخدام
  static Future<bool> hasUsagePermission() async {
    if (!isAndroidSupported) return true;
    try {
      final bool hasPerm = await _channel.invokeMethod('checkUsagePermission') ?? false;
      return hasPerm;
    } catch (e) {
      debugPrint("hasUsagePermission error: $e");
      return false;
    }
  }

  /// فتح شاشة إعدادات أندرويد لتمكين إذن الوصول لبيانات الاستخدام
  static Future<void> requestUsagePermission() async {
    if (!isAndroidSupported) return;
    try {
      await _channel.invokeMethod('requestUsagePermission');
    } catch (e) {
      debugPrint("requestUsagePermission error: $e");
    }
  }

  /// فحص هل التطبيق المستهدف مثبت على هاتف أندرويد
  static Future<bool> isAppInstalled(String packageName) async {
    if (!isAndroidSupported) return true;
    try {
      final bool installed = await _channel.invokeMethod('isAppInstalled', {
        'packageName': packageName,
      }) ?? false;
      return installed;
    } catch (e) {
      debugPrint("isAppInstalled error: $e");
      return false;
    }
  }

  /// جلب مدة الاستخدام الفعلي للتطبيق المحدد فقط بالثواني بين وقت البدء والانتهاء
  static Future<int> getForegroundUsageSeconds({
    required String packageName,
    required DateTime startTime,
    DateTime? endTime,
  }) async {
    if (!isAndroidSupported) {
      // للمنصات الأخرى نعتمد على الفارق الزمني العادي كبديل
      return (endTime ?? DateTime.now()).difference(startTime).inSeconds;
    }

    try {
      final int startMillis = startTime.millisecondsSinceEpoch;
      final int endMillis = (endTime ?? DateTime.now()).millisecondsSinceEpoch;

      final dynamic res = await _channel.invokeMethod('getAppUsageDuration', {
        'packageName': packageName,
        'startTime': startMillis,
        'endTime': endMillis,
      });

      if (res is num) {
        return res.toInt();
      }
    } catch (e) {
      debugPrint("getForegroundUsageSeconds error: $e");
    }
    return 0;
  }
}
