import 'package:dozzax/constructor/myProjects/AmoProductConstractor.dart';
import 'package:dozzax/constructor/myProjects/PricingPlanConstractor.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class AmoProductPage extends StatefulWidget {
  const AmoProductPage({Key? key}) : super(key: key);

  @override
  State<AmoProductPage> createState() => _AmoProductPageState();
}

class _AmoProductPageState extends State<AmoProductPage> {
  // 1. إزالة كلمة late وجعله nullable لتجنب خطأ التهيأة
  Future<AmoProductConstractor?>? _amoData;

  @override
  void initState() {
    super.initState();
    // 2. جلب الـ ID من المعاملات وتمريره إلى دالة جلب البيانات
    _amoData = _fetchAmoProduct();
  }

  Future<AmoProductConstractor?> _fetchAmoProduct() async {
    // إذا كان الـ ID نول (بسبب الـ Reload)، ابحث عنه في الذاكرة المحلية
    final prefs = await SharedPreferences.getInstance();
    int? finalId = prefs.getInt('last_project_id'); // جلب الـ ID أو تعيين -1 إذا لم يكن موجوداً

    if (finalId != null) {
      final data = await AmoProductConstractor(title: '', description: '', imageUrl: '').getRow(finalId);
      if (data.isNotEmpty) {
        return AmoProductConstractor.fromJson(data.first);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      // 3. التحقق من أن _amoData ليس نول قبل تشغيل FutureBuilder
      body: _amoData == null
          ? const Center(child: Text("برجاء العودة لصفحة المعرض واختيار مشروع"))
          : FutureBuilder<AmoProductConstractor?>(
              future: _amoData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }

                if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
                  return const Center(child: Text("تعذر تحميل بيانات المشروع"));
                }

                final product = snapshot.data!;
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildAmoHero(context, product),
                      _buildPlatformAvailability(context, product), // تمرير كائن المنتج لعرض الروابط
                      _buildFeaturesSection(context, product),
                      _buildPricingSection(context, product),
                      _buildActionSection(context),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // ... (بقيت الدوال المساعدة كما هي في الكود الأصلي الخاص بك)

  // --- 1. Hero Section (Dynamic) ---
  Widget _buildAmoHero(BuildContext context, AmoProductConstractor product) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 50, vertical: 100),
      decoration: BoxDecoration(gradient: LinearGradient(colors: isDark ? [AppColors.darkBg, AppColors.darkSurface] : [AppColors.lightBg, AppColors.lightSurface])),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 50,
        runSpacing: 30,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: Icon(Icons.arrow_back),
              ),
            ],
          ),
          Container(
            width: isMobile ? double.infinity : 550,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTag("ENTERPRISE POS SOLUTION"),
                const SizedBox(height: 25),
                Text(
                  product.title,
                  style: GoogleFonts.lexend(fontSize: isMobile ? 35 : 55, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkText : AppColors.lightText, height: 1.1),
                ),
                const SizedBox(height: 25),
                Text(product.description, style: GoogleFonts.lexend(fontSize: 18, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.6)),
                const SizedBox(height: 45),
                _buildModernButton(context, "Get Started Now", Icons.rocket_launch),
              ],
            ),
          ),
          _buildHeroImage(product.imageUrl),
        ],
      ),
    );
  }

  // --- 2. Platform Availability (Dynamic) ---
  Widget _buildPlatformAvailability(BuildContext context, AmoProductConstractor product) {
    return Container(
      // ... التنسيق الخاص بك
      child: Column(
        children: [
          Text("AVAILABLE ON ALL PLATFORMS", style: GoogleFonts.lexend(color: AppColors.primary, letterSpacing: 3)),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 50,
            runSpacing: 30,
            children: [
              if (product.projectLinks?.macOS != null) _platformItem(context, Icons.apple, "macOS", product.projectLinks!.macOS!),
              if (product.projectLinks?.windows != null) _platformItem(context, Icons.window, "Windows", product.projectLinks!.windows!),
              if (product.projectLinks?.iOS != null) _platformItem(context, Icons.phone_iphone, "iOS", product.projectLinks!.iOS!),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [if (product.projectLinks?.tester != null) _platformItem(context, Icons.group, "Teste Android", product.projectLinks!.tester!), if (product.projectLinks?.android != null) _platformItem(context, Icons.android, "Android", product.projectLinks!.android!)],
              ),
              if (product.projectLinks?.web != null) _platformItem(context, Icons.language, "Web Dashboard", product.projectLinks!.web!),
            ],
          ),
        ],
      ),
    );
  }

  // تعديل دالة _platformItem لتستقبل الرابط وتنفذه
  Widget _platformItem(BuildContext context, IconData icon, String label, String url) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () async {
          final uri = Uri.parse(url);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isDark ? Colors.white : AppColors.primary, size: 28),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // --- 3. Core Features (Dynamic) ---
  Widget _buildFeaturesSection(BuildContext context, AmoProductConstractor product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 50),
      child: Column(
        children: [
          Text("CORE ENGINE", style: GoogleFonts.lexend(color: AppColors.primary, letterSpacing: 3)),
          const SizedBox(height: 10),
          Text(
            "Enterprise-Grade Features",
            style: GoogleFonts.lexend(fontSize: 32, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkText : AppColors.lightText),
          ),
          const SizedBox(height: 70),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: product.features.map((feature) {
              return _buildFeatureCard(context, feature.title, feature.description, _getIconData(feature.iconName));
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- 4. Pricing Plans (Dynamic) ---
  Widget _buildPricingSection(BuildContext context, AmoProductConstractor product) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 50),
      child: Column(
        children: [
          Text("CHOOSE YOUR PLAN", style: GoogleFonts.lexend(color: AppColors.primary, letterSpacing: 3)),
          const SizedBox(height: 70),
          Wrap(
            spacing: 30,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: product.pricingPlans.map((plan) {
              return _pricingCard(context, plan: plan);
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: GoogleFonts.lexend(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildHeroImage(String url) {
    return Container(
      width: 450,
      height: 500,
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.15), blurRadius: 100, spreadRadius: 20)]),
      child: Image.network(
        url,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.devices, size: 100, color: Colors.white10),
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, String title, String desc, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 350,
      padding: const EdgeInsets.all(35),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.primary.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 35),
          const SizedBox(height: 25),
          Text(
            title,
            style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkText : AppColors.lightText),
          ),
          const SizedBox(height: 12),
          Text(desc, style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _pricingCard(BuildContext context, {PricingPlanConstractor? plan}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (plan == null) return const SizedBox.shrink();
    return Container(
      width: 320,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: plan?.isFeatured == true ? (isDark ? const Color(0xFF1A1A2E) : const Color(0xFFF0F0FF)) : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: plan?.isFeatured == true ? AppColors.primary : Colors.white10, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plan.planName, style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            children: [
              Text("\$", style: GoogleFonts.lexend(fontSize: 20, color: AppColors.primary)),
              Text(plan.price, style: GoogleFonts.lexend(fontSize: 45, fontWeight: FontWeight.bold)),
              const Text("/mo", style: TextStyle(color: Colors.white38)),
            ],
          ),
          const SizedBox(height: 30),
          ...plan.includedFeatures
              .map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(f),
                    ],
                  ),
                ),
              )
              .toList(),
          const SizedBox(height: 30),
          // _buildModernButton(context, "Choose Plan", null, isOutline: !plan.isFeatured),
        ],
      ),
    );
  }

  Widget _buildModernButton(BuildContext context, String text, IconData? icon, {bool isOutline = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 18),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : AppColors.primary,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: Colors.white), const SizedBox(width: 10)],
          Text(
            text,
            style: GoogleFonts.lexend(fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String? name) {
    switch (name) {
      case 'gavel':
        return Icons.gavel;
      case 'cloud_sync':
        return Icons.cloud_sync;
      case 'analytics':
        return Icons.analytics;
      default:
        return Icons.rocket_launch;
    }
  }

  Widget _buildActionSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(80),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(50)),
      ),
      child: Column(
        children: [
          Text(
            "Experience the power of DozzaX",
            style: GoogleFonts.lexend(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 40),
          _buildModernButton(context, "Schedule a Live Demo", Icons.calendar_month, isOutline: true),
        ],
      ),
    );
  }
}
