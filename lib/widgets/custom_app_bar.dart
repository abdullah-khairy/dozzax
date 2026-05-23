import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dozzax/main.dart'; // للتأكد من الوصول لـ ThemeProvider و LanguageProvider
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({Key? key, required this.profile}) : super(key: key);
  final ProgrammerConstractor profile;
  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    // جلب حالة الثيم واللغة والترجمة
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final localizations = AppLocalizations.of(context);
    final aute = Supabase.instance.client.auth.currentUser;
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, langProvider, child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 50),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(bottom: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 1)),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            // عنوان الشركة (Logo)
            title: Text(
              localizations.dozzax,
              style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 24, color: isDark ? AppColors.darkText : AppColors.lightText),
            ),
            actions: [
              // 1. روابط التنقل للديسكتوب فقط
              if (!isMobile && aute != null)
                Row(
                  children: [
                    // if (profile.admin) _navItem(context, localizations.home, () => Navigator.pushNamed(context, '/')),
                    if (profile.activate) _navItem(context, localizations.profile, () => Navigator.pushNamed(context, '/profile')),
                    if (profile.admin) _navItem(context, localizations.requests, () => Navigator.pushNamed(context, '/requests')),
                    if (profile.admin) _navItem(context, localizations.services, () => Navigator.pushNamed(context, '/services')),
                    if (profile.admin) _navItem(context, localizations.portfolio, () => Navigator.pushNamed(context, '/projects-admin')),
                    const SizedBox(width: 15),
                  ],
                ),

              // 2. قائمة بوب أب للموبايل فقط
              if (isMobile && aute != null)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.menu, color: AppColors.primary),
                  tooltip: "Menu",
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  offset: const Offset(0, 55), // لظهورها أسفل البار مباشرة
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  onSelected: (route) => Navigator.pushNamed(context, route),
                  itemBuilder: (context) => [
                    // if (profile.admin) _buildPopupItem(localizations.home, Icons.home_outlined, '/', isDark),
                    if (profile.activate) _buildPopupItem(localizations.profile, Icons.person_outlined, '/profile', isDark),
                    if (profile.admin) _buildPopupItem(localizations.requests, Icons.assignment_outlined, '/requests', isDark),
                    if (profile.admin) _buildPopupItem(localizations.services, Icons.build_circle_outlined, '/services', isDark),
                    if (profile.admin) _buildPopupItem(localizations.portfolio, Icons.business_center_outlined, '/projects-admin', isDark),
                  ],
                ),

              const SizedBox(width: 5),

              // 3. زر تبديل الثيم
              IconButton(
                icon: Icon(themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: AppColors.primary, size: 20),
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: themeProvider.isDarkMode ? localizations.lightMode : localizations.darkMode,
              ),

              // 4. زر تبديل اللغة
              IconButton(
                icon: const Icon(Icons.translate, color: AppColors.primary, size: 20),
                onPressed: () => langProvider.toggleLanguage(),
                tooltip: langProvider.appLocale.languageCode == 'ar' ? "English" : "العربية",
              ),
            ],
          ),
        );
      },
    );
  }

  // ودجت بناء عنصر في القائمة المنبثقة
  PopupMenuItem<String> _buildPopupItem(String title, IconData icon, String route, bool isDark) {
    return PopupMenuItem(
      value: route,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.lexend(color: isDark ? Colors.white70 : Colors.black87, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ودجت بناء روابط الديسكتوب
  Widget _navItem(BuildContext context, String title, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          title,
          style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
