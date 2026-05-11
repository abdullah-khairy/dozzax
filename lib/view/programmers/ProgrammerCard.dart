import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';

class ProgrammerCard extends StatelessWidget {
  final String name;
  final String level;

  const ProgrammerCard({required this.name, required this.level, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 220,
      margin: const EdgeInsets.only(left: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // أيقونة افتراضية أو صورة مبرمج
          CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.code, color: AppColors.primary, size: 35),
          ),
          const SizedBox(height: 15),
          // اسم المبرمج
          Text(
            name,
            style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? AppColors.darkText : AppColors.lightText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // مستوى الخبرة
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(
              level,
              style: GoogleFonts.lexend(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
