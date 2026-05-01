import 'package:dozzax/constructor/myProjects/AmoProductConstractor.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PortfolioPage extends StatefulWidget {
    PortfolioPage({Key? key}) : super(key: key);
  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  late Future<List<AmoProductConstractor>> _projectsData;

  @override
  void initState() {
    super.initState();
    // جلب كافة المشاريع من السيرفر عند تحميل الصفحة
    _projectsData = _fetchProjects();
  }

  Future<List<AmoProductConstractor>> _fetchProjects() async {
    try {
      final data = await AmoProductConstractor(
        title: '',
        description: '',
        imageUrl: '',
      ).getAllData();
      return data.map((e) => AmoProductConstractor.fromJson(e)).toList();
    } catch (e) {
      debugPrint("❌ Error fetching projects: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AmoProductConstractor>>(
      future: _projectsData,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final projects = snapshot.data ?? [];

        return SingleChildScrollView(
          child: Column(
            children: [
              _buildPortfolioHeader(context),
              _buildProjectsGrid(context, projects),
              _buildTechStackSection(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPortfolioHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.only(top: 120, bottom: 60),
      child: Column(
        children: [
          Text(
            localizations.showcasingExcellence,
            style: GoogleFonts.lexend(
              color: AppColors.primary,
              letterSpacing: 4,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 15),
          Text(
            localizations.builtWithFlutter,
            textAlign: TextAlign.center,
            style: GoogleFonts.lexend(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              localizations.portfolioDescription,
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectsGrid(
    BuildContext context,
    List<AmoProductConstractor> projects,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Wrap(
        spacing: 30,
        runSpacing: 30,
        alignment: WrapAlignment.center,
        children: projects
            .map((project) => _buildProjectCard(project))
            .toList(),
      ),
    );
  }

  Widget _buildProjectCard(AmoProductConstractor project) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: isMobile ? double.infinity : 380,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
              .withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // قسم الصورة أو الأيقونة
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: isDark
                    ? LinearGradient(
                        colors: [AppColors.darkSecondary, AppColors.darkBg],
                      )
                    : LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.15),
                          AppColors.lightSecondary,
                        ],
                      ),
              ),
              child: project.imageUrl.isNotEmpty
                  ? Image.network(
                      project.imageUrl,
                      fit: BoxFit.contain,
                      // في حالة فشل التحميل، نعود للأيقونة الافتراضية
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.broken_image,
                        size: 70,
                        color: AppColors.primary.withOpacity(
                          isDark ? 0.35 : 0.4,
                        ),
                      ),
                      // إضافة مؤشر تحميل بسيط للصورة
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary.withOpacity(0.2),
                          ),
                        );
                      },
                    )
                  : Icon(
                      Icons.broken_image,
                      size: 70,
                      color: AppColors.primary.withOpacity(isDark ? 0.35 : 0.4),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCategoryTag("Uncategorized"),
                const SizedBox(height: 15),
                Text(
                  project.title,
                  style: GoogleFonts.lexend(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  project.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 25),
                _buildDetailsLink(context, isDark, project.id!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTag(String category) {
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        localizations.uncategorized,
        style: GoogleFonts.lexend(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailsLink(BuildContext context, bool isDark, int projectId) {
    final localizations = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          localizations.details,
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkText : AppColors.lightText,
            fontSize: 14,
          ),
        ),
        IconButton(
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt(
              'last_project_id',
              projectId,
            ); // تخزين الـ ID محلياً
            Navigator.pushNamed(context, '/amo',);
          }, // تمرير العنوان كمعامل للصفحة القادمة
          icon: Icon(Icons.arrow_forward, color: AppColors.primary, size: 18),
        ),
      ],
    );
  }

  Widget _buildTechStackSection(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 120, horizontal: 50),
      child: Column(
        children: [
          Divider(
            color: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                .withOpacity(0.2),
          ),
          SizedBox(height: 60),
          Text(
            localizations.coreEngine,
            style: GoogleFonts.lexend(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
              letterSpacing: 4,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 40),
          Wrap(
            spacing: 50,
            runSpacing: 30,
            alignment: WrapAlignment.center,
            children: [
              _techItem(context, localizations.flutter, Icons.flutter_dash),
              _techItem(context, localizations.firebase, Icons.local_fire_department),
              _techItem(context, localizations.supabase, Icons.storage),
              _techItem(context, localizations.restApi, Icons.api),
              _techItem(context, localizations.sqlNoSql, Icons.dns),
            ],
          ),
        ],
      ),
    );
  }

  Widget _techItem(BuildContext context, String name, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        SizedBox(width: 10),
        Text(
          name,
          style: GoogleFonts.lexend(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
      ],
    );
  }
}
