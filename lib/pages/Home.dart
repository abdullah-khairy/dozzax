import 'package:dozzax/pages/ContactEstimationPage.dart';
import 'package:dozzax/pages/MainFooter.dart';
import 'package:dozzax/pages/PortfolioPage.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // appBar: CustomAppBar(), // تأكد من إلغاء التعليق هنا ليظهر الهيدر
      body: SingleChildScrollView(
        child: Column(
          children: [
            HeroSection(),
            PlatformSection(), // استعراض المنصات أولاً لبناء الثقة
            FeaturesHighlight(), // قسم الكلمات الجاذبة الجديد
            ContactEstimationPage(),
            StatsSection(),
            PortfolioPage(), // قسم المشاريع والإنجازات 
            MainFooter(),
          ],
        ),
      ),
    );
  }
}

// --- قسم البطولة (Hero Section) المطور تسويقياً ---
class HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;

    return Container(
      height:  600, // زيادة الارتفاع قليلاً للإبهار
      width: double.infinity,
      decoration: BoxDecoration(
         
        gradient: RadialGradient(
          center: Alignment.centerRight,
          radius: 1.5,
          colors: Theme.of(context).brightness == Brightness.dark 
              ? [AppColors.darkSecondary, AppColors.darkBg]
              : [AppColors.lightSecondary, AppColors.lightBg],
        ),
         boxShadow: [
          BoxShadow(
            color: ( Theme.of(context).brightness == Brightness.dark  ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.1),
            blurRadius: 50,
            spreadRadius: 20,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              child: Text("TOP-TIER FLUTTER DEVELOPMENT AGENCY", 
                style: GoogleFonts.lexend(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            SizedBox(height: 30),
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppColors.lightText,
                  AppColors.primary,
                ],
              ).createShader(bounds),
              child: Text(
                "Build Once, Run Everywhere\nWith Superior Quality",
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: isMobile ? 35 : 65,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "High-performance, scalable applications for iOS, Android, Windows, and macOS.\nEngineered by experts, designed for growth.",
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: isMobile ? 14 : 18,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white70
                    : AppColors.lightTextSecondary,
                height: 1.6,
              ),
            ),
            SizedBox(height: 45),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 15,
              children: [
                // _heroButton(context, "Launch Your Project", isPrimary: true, onTap: () => Navigator.pushNamed(context, '/admin')),
                // _heroButton(context, "Explore Our Work", isPrimary: false, onTap: () => Navigator.pushNamed(context, '/projects-admin')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --- قسم الكلمات الجاذبة (Features Highlight) ---
class FeaturesHighlight extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 80, horizontal: 20),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 40,
        runSpacing: 40,
        children: [
          _highlightItem(Icons.bolt, "Lightning Fast", "Optimized performance for a smooth user experience."),
          _highlightItem(Icons.security, "Enterprise Grade", "Secure and scalable architecture built to last."),
          _highlightItem(Icons.devices, "Multi-Platform", "One codebase for Mobile, Desktop, and Web."),
        ],
      ),
    );
  }

  Widget _highlightItem(IconData icon, String title, String sub) {
    return Builder(
      builder: (context) => Container(
        width: 280,
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 40),
            SizedBox(height: 15),
            Text(title, style: GoogleFonts.lexend(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.lightText)),
            SizedBox(height: 10),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white54 : AppColors.lightTextSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- قسم المنصات (Platform Showcase) المنسق ---
class PlatformSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      padding: EdgeInsets.symmetric(vertical: 60, horizontal: 30),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text("CROSS-PLATFORM MASTERY",
              style: GoogleFonts.lexend(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  letterSpacing: 2,
                  fontSize: 12)),
          SizedBox(height: 40),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 60,
            runSpacing: 40,
            children: [
              _platformIcon(context, Icons.apple, "macOS"),
              _platformIcon(context, Icons.window, "Windows"),
              _platformIcon(context, Icons.phone_iphone, "iOS"),
              _platformIcon(context, Icons.android, "Android"),
              _platformIcon(context, Icons.language, "Web"),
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
        Icon(icon,
            color: isDark ? AppColors.darkText : AppColors.lightText,
            size: 35),
        SizedBox(height: 12),
        Text(label,
            style: GoogleFonts.lexend(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}

Widget _heroButton(BuildContext context,String text, {required bool isPrimary, required VoidCallback onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          decoration: BoxDecoration(
            // الزر الأساسي ملون، والثانوي شفاف بحدود
            color: isPrimary 
                ? AppColors.primary 
                : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.primary, 
              width: 2
            ),
            boxShadow: isPrimary ? [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              )
            ] : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isPrimary 
                      ? Colors.white 
                      : (isDark ? Colors.white : AppColors.primary),
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                isPrimary ? Icons.rocket_launch : Icons.arrow_forward_ios,
                size: 18,
                color: isPrimary 
                    ? Colors.white 
                    : (isDark ? Colors.white : AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
// --- قسم الإحصائيات (Stats Section) بلمسة جمالية ---
class StatsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 80, horizontal: 40),
      margin: EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: isDark
            ? [AppColors.primary, AppColors.darkSecondary]
            : [AppColors.primaryLight, AppColors.lightSecondary]),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 30, offset: Offset(0, 15))],
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 80,
        runSpacing: 40,
        children: [
          _statItem("100+", "Successful Projects"),
          _statItem("50+", "Global Partners"),
          _statItem("6+", "Years of Innovation"),
        ],
      ),
    );
  }

  Widget _statItem(String val, String label) {
    return Column(
      children: [
        Text(val, style: GoogleFonts.lexend(fontSize: 45, fontWeight: FontWeight.w900, color: Colors.white)),
        SizedBox(height: 5),
        Text(label, style: GoogleFonts.lexend(fontSize: 16, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w500)),
      ],
    );
  }
  
}