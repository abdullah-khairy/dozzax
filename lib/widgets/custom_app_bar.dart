import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dozzax/main.dart';
import 'package:dozzax/theme/app_colors.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  @override
  Size get preferredSize => Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 50),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border(
              bottom: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 1,
              ),
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              "DOZZA X",
              style: GoogleFonts.lexend(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            actions: [
              if (!isMobile)
                Row(
                  children: [
                    _navItem(context, "Home", () => Navigator.pushNamed(context, '/')),
                    _navItem(context, "AMO", () => Navigator.pushNamed(context, '/amo')),
                    _navItem(context, "Contact", () => Navigator.pushNamed(context, '/contact')),
                    _navItem(context, "Portfolio", () => Navigator.pushNamed(context, '/portfolio')),
                    SizedBox(width: 20),
                  ],
                ),
              // زر تبديل الـ Theme
              IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  color: AppColors.primary,
                ),
                onPressed: () => themeProvider.toggleTheme(),
                tooltip: themeProvider.isDarkMode ? 'Light Mode' : 'Dark Mode',
              ),
              if (isMobile)
                IconButton(
                  icon: Icon(Icons.menu, color: AppColors.primary),
                  onPressed: () {
                    // TODO: Open drawer
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem(BuildContext context, String title, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.lexend(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
