import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

// استدعاء الصفحات التي صممناها سابقاً
// import 'home_page.dart';
// import 'amo_page.dart';
// import 'contact_page.dart';
// import 'portfolio_page.dart';

// --- تذييل الصفحة (The Grand Footer) ---
class MainFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth < 1000 && screenWidth >= 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.all(
        isMobile
            ? 30
            : isTablet
            ? 50
            : 80,
      ),
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      child: Column(
        children: [
          Wrap(
            spacing: isTablet ? 50 : 100,
            runSpacing: 40,
            alignment: WrapAlignment.center,
            children: [
              // معلومات الشركة
              Container(
                width: isMobile ? double.infinity : 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.dozzaxCompany,
                      style: GoogleFonts.lexend(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkText : AppColors.lightText),
                    ),
                    SizedBox(height: 20),
                    Text(localizations.elevatingBusinesses, style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary, height: 1.6)),
                  ],
                ),
              ),
              //  روابط سريعة
              // _buildFooterColumn(context, localizations.solutions, [
              //   _launchUrl("https://dozzax.com/amo-system", localizations.amoSystem),
              //   _launchUrl("https://dozzax.com/raie-lms", localizations.raieLms),
              //   _launchUrl("https://dozzax.com/custom-apps", localizations.customApps),
              //   _launchUrl("https://dozzax.com/ui-ux-design", localizations.uiuxDesign),
              // ]),
              // تواصل مباشر
              _buildFooterColumn(context, localizations.contact, [localizations.gizaEgypt, localizations.supportEmail, _launchWhatsApp("+201274158070", localizations.liveChat)]),
            ],
          ),
          SizedBox(height: 80),
          Divider(color: (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.1)),
          SizedBox(height: 30),
          Text(localizations.copyright, style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary.withOpacity(0.5) : AppColors.lightTextSecondary.withOpacity(0.5), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _launchWhatsApp(String phone, String name) {
    return TextButton(
      onPressed: () async {
        final msg = "أهلاً , أود التواصل معكم بخصوص خدمات Dozzax. هل يمكنني معرفة المزيد عن عروضكم وكيف يمكنني الاستفادة منها؟ شكراً!";
        final url = "https://wa.me/$phone?text=${Uri.encodeComponent(msg)}";
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        }
      },
      child: Text(name),
    );
  }

  Widget _launchUrl(String url, String name) {
    return TextButton(
      onPressed: () async {
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        }
      },
      child: Text(name),
    );
  }

  Widget _buildFooterColumn(BuildContext context, String title, List links) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.lexend(fontWeight: FontWeight.bold, fontSize: 18, color: isDark ? AppColors.darkText : AppColors.lightText),
        ),
        SizedBox(height: 20),
        ...links
            .map(
              (link) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: link is String ? Text(link, style: GoogleFonts.lexend(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)) : link,
              ),
            )
            .toList(),
      ],
    );
  }
}
