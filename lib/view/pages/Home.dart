import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/view/pages/MyRequestsPage.dart';
import 'package:dozzax/view/programmers/TeamSection.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/view/pages/ContactEstimationPage.dart';
import 'package:dozzax/view/pages/MainFooter.dart';
import 'package:dozzax/view/pages/PortfolioPage.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/widgets/custom_app_bar.dart';
import 'package:dozzax/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // 1. تعريف المفاتيح للأقسام المستهدفة
  final GlobalKey _contactKey = GlobalKey();
  final GlobalKey _portfolioKey = GlobalKey();

  // 2. دالة التمرير البرمجي للوصول للقسم المطلوب
  void _scrollToSection(GlobalKey key) {
    Scrollable.ensureVisible(key.currentContext!, duration: const Duration(seconds: 1), curve: Curves.easeInOut);
  }

  ProgrammerConstractor profile = ProgrammerConstractor();
  List<ProgrammerConstractor> programmers = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadInitialData();
  }

  // جلب البيانات من Supabase
  Future<void> _loadInitialData() async {
    try {
      // 1. جلب كافة الخدمات المتاحة في الشركة
      final allprogrammer = await ProgrammerConstractor().getAllData().then((data) => data.map((e) => ProgrammerConstractor.fromJson(e)).toList());
      // 2. جلب بيانات بروفايل المبرمج الحالي
      final profileData = await profile.getProfileData(null);

      setState(() {
        // print("allServices: ${allServices.map((s) => s.baseToJson()).toList()}"); // طباعة أسماء الخدمات للتأكد
        if (profileData != null) {
          profile = profileData;
          programmers = allprogrammer;
        }
      });
    } catch (e) {
      debugPrint("Error loading profile: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // appBar: CustomAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: CustomAppBar(profile: profile)), // استخدام الـ AppBar المخصص داخل Row
              ],
            ),
            // قسم الهيرو مع تمرير دوال النقر
            HeroSection(onLaunchTap: () => _scrollToSection(_contactKey), onExploreTap: () => _scrollToSection(_portfolioKey)),

            PlatformSection(), // استعراض المنصات

            FeaturesHighlight(), // مميزات الوكالة
            // ربط مفتاح التواصل
            ContactEstimationPage(key: _contactKey),

            MyRequestsSection(), // طلباتي
            StatsSection(), // الإحصائيات
            // ربط مفتاح المعرض
            PortfolioPage(key: _portfolioKey),
            TeamSection(teamMembers: programmers, profile: profile), // سيتم جلب الأعضاء لاحقًا
            SizedBox(height: 50),
            MainFooter(),
          ],
        ),
      ),
    );
  }
}

// --- قسم البطولة (Hero Section) المطور ---
class HeroSection extends StatelessWidget {
  final VoidCallback onLaunchTap;
  final VoidCallback onExploreTap;

  HeroSection({required this.onLaunchTap, required this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: screenHeight > 800 ? screenHeight * 0.8 : 700,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: RadialGradient(center: Alignment.centerRight, radius: 1.5, colors: isDark ? [AppColors.darkSecondary, AppColors.darkBg] : [AppColors.lightSecondary, AppColors.lightBg]),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBadge(context),
            const SizedBox(height: 30),
            _buildMainTitle(context, isMobile),
            const SizedBox(height: 25),
            _buildSubtitle(context, isMobile),
            const SizedBox(height: 45),

            // أزرار التحكم في التمرير
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 15,
              children: [
                _heroButton(
                  context,
                  AppLocalizations.of(context).launchProject,
                  isPrimary: true,
                  onTap: onLaunchTap, // تمرير التمرير لقسم التواصل
                ),
                _heroButton(
                  context,
                  AppLocalizations.of(context).exploreWork,
                  isPrimary: false,
                  onTap: onExploreTap, // تمرير التمرير لقسم المعرض
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ويجت العنوان الرئيسي مع ShaderMask
  Widget _buildMainTitle(BuildContext context, bool isMobile) {
    final localizations = AppLocalizations.of(context);
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(colors: [Color.fromARGB(255, 190, 203, 239), AppColors.primary]).createShader(bounds),
      child: Text(
        localizations.buildOnceRunEverywhere,
        textAlign: TextAlign.center,
        style: GoogleFonts.lexend(fontSize: isMobile ? 35 : 65, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
      ),
    );
  }

  Widget _buildBadge(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.4)),
      ),
      child: Text(
        localizations.topTierAgency,
        style: GoogleFonts.lexend(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context, bool isMobile) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Text(
      localizations.highPerformanceDesc,
      textAlign: TextAlign.center,
      style: GoogleFonts.lexend(fontSize: isMobile ? 14 : 18, color: isDark ? Colors.white70 : AppColors.lightTextSecondary, height: 1.6),
    );
  }
}

// --- ويجت الأزرار المطورة ---
Widget _heroButton(BuildContext context, String text, {required bool isPrimary, required VoidCallback onTap}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.primary, width: 2),
          boxShadow: isPrimary ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold, color: isPrimary ? Colors.white : (isDark ? Colors.white : AppColors.primary)),
            ),
            const SizedBox(width: 10),
            Icon(isPrimary ? Icons.rocket_launch : Icons.arrow_forward_ios, size: 18, color: isPrimary ? Colors.white : (isDark ? Colors.white : AppColors.primary)),
          ],
        ),
      ),
    ),
  );
}

// --- قسم المنصات (Platform Showcase) ---
class PlatformSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 30),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(localizations.crossPlatformMastery, style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, letterSpacing: 2, fontSize: 12)),
          const SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 60,
            runSpacing: 40,
            children: [
              _platformIcon(context, Icons.apple, localizations.macos),
              _platformIcon(context, Icons.window, localizations.windows),
              _platformIcon(context, Icons.phone_iphone, localizations.ios),
              _platformIcon(context, Icons.android, localizations.android),
              _platformIcon(context, Icons.language, localizations.web),
            ],
          ),
        ],
      ),
    );
  }

  Widget _platformIcon(BuildContext context, IconData icon, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        Icon(icon, color: isDark ? AppColors.darkText : AppColors.lightText, size: 35),
        const SizedBox(height: 12),
        Text(
          label,
          style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

// --- قسم الكلمات الجاذبة (Features Highlight) ---
class FeaturesHighlight extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 40,
        runSpacing: 40,
        children: [
          _highlightItem(context, Icons.bolt, localizations.lightningFast, localizations.optimizedPerformance),
          _highlightItem(context, Icons.security, localizations.enterpriseGrade, localizations.secureScalable),
          _highlightItem(context, Icons.devices, localizations.multiPlatform, localizations.oneCodebase),
        ],
      ),
    );
  }

  Widget _highlightItem(BuildContext context, IconData icon, String title, String sub) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 280,
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 40),
          const SizedBox(height: 15),
          Text(
            title,
            style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.lightText),
          ),
          const SizedBox(height: 10),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(color: isDark ? Colors.white54 : AppColors.lightTextSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// --- قسم الإحصائيات (Stats Section) ---
class StatsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      margin: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: isDark ? [AppColors.primary, AppColors.darkSecondary] : [AppColors.primaryLight, const Color.fromARGB(255, 171, 191, 247)]),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 80,
        runSpacing: 40,
        children: [_statItem(localizations.successfulProjects, localizations.successfulProjectsLabel), _statItem(localizations.globalPartners, localizations.globalPartnersLabel), _statItem(localizations.yearsOfInnovation, localizations.yearsOfInnovationLabel)],
      ),
    );
  }

  Widget _statItem(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.lexend(fontSize: 45, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: GoogleFonts.lexend(fontSize: 16, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
