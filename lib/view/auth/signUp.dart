import 'package:dozzax/models/auth/authController.dart';
import 'package:dozzax/models/auth/authentcation.dart';
import 'package:dozzax/models/auth/saved_login_middleware.dart';
import 'package:dozzax/l10n/string_extensions.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  late AuthController authController;

  @override
  void initState() {
    super.initState();
    // Initialize AuthController with dependencies
    final savedLoginMiddleware = context.read<SavedLoginMiddleware>();
    final authentcation = Authentcation(savedLoginMiddleware);
    authController = AuthController(authentcation: authentcation, savedLoginMiddleware: savedLoginMiddleware);
  }

  @override
  void dispose() {
    authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppColors.darkBg, AppColors.darkSurface]
                : [AppColors.lightBg, AppColors.lightSurface],
          ),
        ),
        child: SingleChildScrollView(
          child: Container(
            constraints: BoxConstraints(minHeight: size.height),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 60),
                // العنوان العلوي
                _buildHeader(),

                // منطقة النموذج
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 500),
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: Form(
                      key: authController.formKey,
                      child: StreamBuilder(
                        stream: InternetConnection().hasInternetAccess.asStream(),
                        builder: (context, asyncSnapshot) {
                          if (asyncSnapshot.connectionState == ConnectionState.done && asyncSnapshot.data != true) {
                            return _buildNoInternet();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTitleRow(),
                              const SizedBox(height: 30),

                              // حقل البريد الإلكتروني
                              _buildTextField(
                                controller: authController.email,
                                label: 'Email'.tr(context),
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'please_enter_email'.tr(context);
                                  }
                                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                                    return 'invalid_email'.tr(context);
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // حقل كلمة المرور
                              ListenableBuilder(
                                listenable: authController,
                                builder: (context, _) => _buildTextField(
                                  controller: authController.password,
                                  label: 'password'.tr(context),
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  obscureText: authController.isConformPasswordVisible,
                                  togglePassword: () => authController.toggleConformPasswordVisibility(),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'please_enter_password'.tr(context);
                                    }
                                    if (value.length < 6) {
                                      return 'password_min_length'.tr(context);
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),

                              // حقل تأكيد كلمة المرور
                              ListenableBuilder(
                                listenable: authController,
                                builder: (context, _) => _buildTextField(
                                  controller: authController.conformPassword,
                                  label: 'conform password'.tr(context),
                                  icon: Icons.lock_reset_outlined,
                                  isPassword: true,
                                  obscureText: authController.isConformPasswordVisible,
                                  togglePassword: () => authController.toggleConformPasswordVisibility(),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'please_confirm_password'.tr(context);
                                    }
                                    if (value != authController.password.text) {
                                      return 'passwords_not_match'.tr(context);
                                    }
                                    return null;
                                  },
                                ),
                              ),

                              const SizedBox(height: 30),

                              // زر إنشاء الحساب
                              ListenableBuilder(
                                listenable: authController,
                                builder: (context, _) => authController.isLoading
                                    ? const Center(child: CircularProgressIndicator())
                                    : ElevatedButton(
                                        onPressed: () => authController.signUp(context),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          elevation: 2,
                                        ),
                                        child: Text('Sign up'.tr(context), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                              ),

                              const SizedBox(height: 15),

                              // العودة لتسجيل الدخول
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('have account'.tr(context), style: TextStyle(color: AppColors.secondaryText(context))),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
                                    child: Text(
                                      'Login'.tr(context),
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // التذييل
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // مكونات الصفحة الصغيرة لترتيب الكود
  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'Dozzax'.tr(context),
          style: TextStyle(color: AppColors.text(context), fontSize: 50, letterSpacing: 10, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Container(
          height: 4,
          width: 40,
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
        ),
      ],
    );
  }

  Widget _buildTitleRow() {
    return Builder(
      builder: (context) => Row(
        children: [
          const Icon(Icons.app_registration_rounded, size: 34, color: AppColors.primary),
          const SizedBox(width: 15),
          Text(
            'Sign up'.tr(context),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.text(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({TextEditingController? controller, required String label, required IconData icon, bool isPassword = false, bool obscureText = false, VoidCallback? togglePassword, TextInputType? keyboardType, String? Function(String?)? validator}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? !obscureText : false,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: AppColors.text(context)),

      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        suffixIcon: isPassword ? IconButton(icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off), onPressed: togglePassword) : null,
        filled: true,
        fillColor: isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Builder(
        builder: (context) => TextButton(
          onPressed: () => launchUrl(Uri.parse('https://dozzax.com')),
          child: Text(
            'from_dozza_x'.tr(context),
            style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildNoInternet() {
    return Column(
      children: [
        Image.asset('images/nointernet.png', height: 200),
        const SizedBox(height: 20),
        Builder(
          builder: (context) => Text('check_internet_connection'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
