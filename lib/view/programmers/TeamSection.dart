import 'package:dozzax/l10n/app_localizations.dart';
import 'package:dozzax/models/auth/ProgrammerConstractor.dart';
import 'package:dozzax/view/programmers/ProgrammerCard.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TeamSection extends StatelessWidget {
  final List<ProgrammerConstractor> teamMembers;

  const TeamSection({required this.teamMembers, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUth = Supabase.instance.client.auth.currentUser != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "فريق خبراء Dozza X",
                style: GoogleFonts.lexend(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? AppColors.darkText : AppColors.lightText),
              ),
              // زر الانضمام للفريق
              isUth
                  ? TextButton.icon(
                      onPressed: () => showAddProgrammerDialog(context),
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: Text("انضم إلينا", style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16)),
                    )
                  : TextButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      icon: const Icon(Icons.person_add_alt_1, size: 18),
                      label: Text("انضم إلينا", style: GoogleFonts.lexend(fontWeight: FontWeight.w600)),
                      style: TextButton.styleFrom(foregroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 16)),
                    ),
            ],
          ),
        ),
        // عرض المبرمجين بشكل أفقي (Row)
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: teamMembers.length,
            itemBuilder: (context, index) {
              final member = teamMembers[index];
              return ProgrammerCard(
                name: member.name,
                level: member.levelExp, // يتم عرض الاسم التقني للرتبة
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> addNewProgrammer(BuildContext context) async {
    // 1. إنشاء كائن جديد ببيانات المبرمج
    ProgrammerConstractor newProgrammer = ProgrammerConstractor(
      name: "عبدالله خيري", // يمكنك أخذ الاسم من TextField
      email: "abdallah@example.com",
      phone: "010xxxxxxx",
      levelExp: UserRole.senior.name, // تحديد الرتبة من الـ Enum
      activate: true,
      isavailable: true,
    );

    // 2. تنفيذ عملية الإضافة في Supabase
    bool success = await newProgrammer.insert();

    if (context.mounted) {
      if (success) {
        // إظهار رسالة نجاح (Native Snackbar)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم إضافة المبرمج للفريق بنجاح"), backgroundColor: Colors.green));
        // استدعاء دالة التحديث لإعادة بناء الواجهة
      } else {
        // إظهار رسالة خطأ
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("فشلت عملية الإضافة، تأكد من الاتصال بالإنترنت"), backgroundColor: Colors.red));
      }
    }
  }

  void showAddProgrammerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("إضافة مبرمج جديد لـ Dozza X"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: const InputDecoration(labelText: "اسم المبرمج")),
            const SizedBox(height: 10),
            // يمكنك إضافة Dropdown لاختيار الـ UserRole هنا
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            onPressed: () {
              addNewProgrammer(context); // استدعاء دالة الإضافة
              Navigator.pop(context);
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }
}
