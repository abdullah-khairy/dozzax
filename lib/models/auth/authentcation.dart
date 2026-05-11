import 'package:dozzax/models/auth/saved_login_middleware.dart';
import 'package:dozzax/models/auth/userController.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Authentcation {
  SupabaseClient? supabase;
  User? user;
  final SavedLoginMiddleware savedLoginMiddleware;

  Authentcation(this.savedLoginMiddleware) {
    // Defer Supabase access and guard it so widget tests (or other contexts)
    // that didn't call Supabase.initialize() won't crash on construction.
    try {
      supabase = Supabase.instance.client;
      user = supabase?.auth.currentUser;
    } catch (_) {
      supabase = null;
      user = null;
    }

    // String uEmail = supabase?.auth.currentUser?.email ?? '';
    // String uId = supabase?.auth.currentUser?.id ?? '';
  }

  Future<dynamic> signUp(BuildContext context, String email, String password) async {
    try {
      if (supabase == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('خطأ: لم يتم تهيئة Supabase'), backgroundColor: Colors.red),
        );
        return null;
      }
      final response = await supabase!.auth.signUp(email: email, password: password);

      if (response.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('يرجى فحص بريدك الإلكتروني ${response.user!.email.toString()} للحصول على رابط التأكيد'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 20),
          ),
        );
        Navigator.of(context).pushReplacementNamed('/login');
        return response;
      }
      return response;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
      );
      return null;
    }
  }

  Future<bool> login(BuildContext context, String email, String password) async {
    try {
      if (supabase == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('خطأ: لم يتم تهيئة Supabase'), backgroundColor: Colors.red),
        );
        return false;
      }
      final response = await supabase!.auth.signInWithPassword(email: email, password: password);

      if (response.user != null) {
        await savedLoginMiddleware.saveAccount(email: email, password: password);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('مرحباً بعودتك ${response.user!.email.toString()}'),
            backgroundColor: Colors.grey,
            duration: const Duration(seconds: 20),
          ),
        );
        Navigator.of(context).pushReplacementNamed('/');
        return true;
      }
      return false;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('خطأ: اسم المستخدم أو كلمة المرور غير صحيحة'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
      return false;
    }
  }

  Future<bool> switchAccount(BuildContext context, String email, String password) async {
    try {
      if (supabase == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('خطأ: لم يتم تهيئة Supabase'), backgroundColor: Colors.red),
        );
        return false;
      }

      final response = await supabase!.auth.signInWithPassword(email: email, password: password);

      if (response.user != null) {
        // حفظ الحساب
        await savedLoginMiddleware.saveAccount(email: email, password: password);

        // تنظيف UserController قبل التبديل
        if (context.mounted) {
          final userController = context.read<UserController>();
          userController.clearCurrentUser();

          // إغلاق جميع الـ dialogs المفتوحة
          Navigator.of(context).popUntil((route) => route.isFirst);

          // الانتقال للصفحة الجديدة
          Navigator.of(context).pushReplacementNamed('/');

          // عرض رسالة النجاح بعد بناء الصفحة
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم التبديل إلى $email'),
                backgroundColor: const Color(0xFF10B981),
                duration: const Duration(seconds: 3),
              ),
            );
          });
        }

        return true;
      }
      return false;
    } catch (e) {
      // إغلاق جميع الـ dialogs في حالة الفشل
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: فشل تبديل الحساب - اسم المستخدم أو كلمة المرور غير صحيحة'),
            backgroundColor: const Color(0xFFEF4444),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      return false;
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      if (supabase == null) return;
      if (context.mounted) {
        final userController = context.read<UserController>();
        userController.clearCurrentUser();
      }
      await supabase!.auth.signOut();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      }
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }
}
