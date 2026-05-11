import 'package:dozzax/models/auth/authController.dart';
import 'package:dozzax/models/auth/authentcation.dart';
import 'package:dozzax/models/auth/saved_login_middleware.dart';
import 'package:dozzax/l10n/string_extensions.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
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

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.blueGrey.shade50, Colors.white]),
        ),
        child: SingleChildScrollView(
          child: Container(
            constraints: BoxConstraints(minHeight: size.height),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 60),
                Column(
                  children: [
                    Text(
                      'Dozzax'.tr(context),
                      style: TextStyle(color: Colors.blueGrey.shade800, fontSize: 50, letterSpacing: 10, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 4,
                      width: 40,
                      decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(2)),
                    ),
                  ],
                ),
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 500),
                    margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(color: Colors.black.withAlpha((0.05 * 255).round()), blurRadius: 20, offset: const Offset(0, 10))],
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
                              Row(
                                children: [
                                  const Icon(Icons.verified_user_outlined, size: 34, color: Colors.green),
                                  const SizedBox(width: 15),
                                  Text(
                                    'Login'.tr(context),
                                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              ListenableBuilder(listenable: authController, builder: (context, _) => _buildSavedAccountsSection()),
                              const SizedBox(height: 10),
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
                              ListenableBuilder(
                                listenable: authController,
                                builder: (context, _) => _buildTextField(
                                  controller: authController.password,
                                  label: 'password'.tr(context),
                                  icon: Icons.lock_outline,
                                  isPassword: true,
                                  obscureText: authController.isPasswordVisible,
                                  togglePassword: () => authController.togglePasswordVisibility(),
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
                              const SizedBox(height: 30),
                              ListenableBuilder(
                                listenable: authController,
                                builder: (context, _) => authController.isLoading
                                    ? const Center(child: CircularProgressIndicator())
                                    : ElevatedButton(
                                        onPressed: () => authController.login(context),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: _roundedRectanglePlatform(), elevation: 2),
                                        child: Text('Login'.tr(context), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                      ),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Create Account'.tr(context), style: TextStyle(color: Colors.grey.shade600)),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pushReplacementNamed('/signup'),
                                    child: Text(
                                      'Sign up'.tr(context),
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: TextButton(
                    onPressed: () => launchUrl(Uri.parse('https://dozzax.com')),
                    child: Text(
                      'from_dozza_x'.tr(context),
                      style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedAccountsSection() {
    if (authController.savedAccounts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'بيانات دخول محفوظة',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: authController.savedAccounts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final account = authController.savedAccounts[index];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => authController.loginWithSavedAccount(context, account),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.account_circle_outlined, color: Colors.green),
                    title: Text(account.email, style: const TextStyle(fontSize: 13)),
                    subtitle: const Text('انقر لتسجيل الدخول', style: TextStyle(fontSize: 11)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      tooltip: 'حذف بيانات الدخول المحفوظة',
                      onPressed: () => authController.removeSavedAccount(account.email),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false, bool obscureText = false, VoidCallback? togglePassword, TextInputType? keyboardType, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? !obscureText : false,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        suffixIcon: isPassword ? IconButton(icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off), onPressed: togglePassword) : null,
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.green, width: 1.5),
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
          builder: (context) => Text('no_internet_connection'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  OutlinedBorder _roundedRectanglePlatform() {
    return RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  }
}
