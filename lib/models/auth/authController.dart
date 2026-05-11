import 'package:dozzax/models/auth/authentcation.dart';
import 'package:dozzax/models/auth/saved_login_middleware.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AuthController extends ChangeNotifier {
  // النصوص المدخلة
  late TextEditingController email;
  late TextEditingController password;
  late TextEditingController conformPassword;

  // حالة رؤية كلمة المرور
  bool _isPasswordVisible = true;
  bool _isConformPasswordVisible = false;

  bool get isPasswordVisible => _isPasswordVisible;
  bool get isConformPasswordVisible => _isConformPasswordVisible;

  // دالة لتبديل رؤية كلمة المرور
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // دالة لتبديل رؤية تأكيد كلمة المرور
  void toggleConformPasswordVisibility() {
    _isConformPasswordVisible = !_isConformPasswordVisible;
    notifyListeners();
  }

  // سرفر التحقق من صحة البيانات
  Authentcation authentcation;
  SavedLoginMiddleware savedLoginMiddleware;
  List<SavedLoginCredential> _savedAccounts = [];
  bool _isLoading = false;

  List<SavedLoginCredential> get savedAccounts => _savedAccounts;
  bool get isLoading => _isLoading;

  // للتحقق من صحة البيانات
  final formKey = GlobalKey<FormState>();

  AuthController({required this.authentcation, required this.savedLoginMiddleware}) {
    email = TextEditingController();
    password = TextEditingController();
    conformPassword = TextEditingController();
    _init();
  }

  Future<void> _init() async {
    await loadSavedAccounts();
  }

  Future<void> loadSavedAccounts() async {
    _savedAccounts = await savedLoginMiddleware.getSavedAccounts();
    notifyListeners();
  }

  // دالة تسجيل الدخول
  Future<void> login(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      _isLoading = true;
      notifyListeners();

      // هنا يمكنك إضافة عملية التحقق من البيانات أو الاتصال بالسيرفر
      final success = await authentcation.login(context, email.text, password.text);
      if (success) {
        await loadSavedAccounts();
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loginWithSavedAccount(BuildContext context, SavedLoginCredential account) async {
    await authentcation.switchAccount(context, account.email, account.password);
  }

  Future<void> removeSavedAccount(String emailAddress) async {
    await savedLoginMiddleware.removeAccount(emailAddress);
    await loadSavedAccounts();
  }

  // دالة تسجيل الدخول
  Future<void> signUp(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      _isLoading = true;
      notifyListeners();
      // هنا يمكنك إضافة عملية التحقق من البيانات أو الاتصال بالسيرفر
      await authentcation.signUp(context, email.text, password.text);
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    conformPassword.dispose();
    super.dispose();
  }
}
