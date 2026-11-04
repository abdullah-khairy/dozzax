import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/l10n/string_extensions.dart';
import 'package:dozzax/view/programmers/activProject.dart';
import 'package:dozzax/view/programmers/freeProject.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';

class ProgrammerProfilePage extends StatefulWidget {
  const ProgrammerProfilePage({Key? key}) : super(key: key);

  @override
  State<ProgrammerProfilePage> createState() => _ProgrammerProfilePageState();
}

class _ProgrammerProfilePageState extends State<ProgrammerProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // الكونسطركتورز والبيانات
  ProgrammerConstractor profile = ProgrammerConstractor();
  List<ServicesConstractors> allServices = [];
  bool isLoading = true;

  // وحدات التحكم في النصوص
  late TextEditingController nameController;
  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    _loadInitialData();
  }

  // جلب البيانات من Supabase
  Future<void> _loadInitialData() async {
    try {
      // 1. جلب كافة الخدمات المتاحة في الشركة
      final servicesData = await ServicesConstractors(featureName: '', price: 0).getAllData();

      // 2. جلب بيانات بروفايل المبرمج الحالي
      final profileData = await profile.getProfileData(null);

      setState(() {
        allServices = servicesData.map((e) => ServicesConstractors.fromJson(e)).toList();
        if (profileData != null) {
          profile = profileData;
          nameController.text = profile.name;
          phoneController.text = profile.phone;
        }
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading profile: $e");
    }
  }

  // حفظ التعديلات
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      profile.name = nameController.text;
      profile.phone = phoneController.text;

      // عملية الـ Update (باستخدام الدالة الموروثة من MyConstructors)
      bool success = await profile.upsertForUser(); // تم استخدام insert لأنها تستخدم upsert داخلياً

      if (mounted) {
        setState(() => isLoading = false);
        final message = success ? "تم تحديث البيانات بنجاح" : "فشل التحديث";
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message.tr(context)), backgroundColor: success ? Colors.green : Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        backgroundColor: AppColors.surface(context),
        title: Text(
          "ملفي الشخصي كخبير".tr(context),
          style: GoogleFonts.lexend(color: AppColors.text(context)),
        ),
        actions: [
          if (!isLoading)
            IconButton(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save_as_outlined, color: AppColors.primary),
            ),
          IconButton(
            onPressed: () async {
              nameController = TextEditingController();
              phoneController = TextEditingController();
              await _loadInitialData();
              setState(() {});
            },
            icon: const Icon(Icons.restart_alt, color: AppColors.primary),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle("المعلومات الأساسية".tr(context)),
                      _buildTextField("الاسم بالكامل".tr(context), nameController, Icons.person_outline),
                      const SizedBox(height: 15),
                      _buildTextField("رقم الهاتف / واتساب".tr(context), phoneController, Icons.phone_android_outlined),
                      const SizedBox(height: 30),
                      _buildSectionTitle("المستوى التقني".tr(context)),
                      _buildLevelDropdown(),
                      const SizedBox(height: 30),
                      _buildSectionTitle("تقنيات وخدمات أتقنها (Experiences)".tr(context)),
                      _buildServicesGrid(),
                      const SizedBox(height: 30),
                      if (profile.isavailable) FreeProject(profile: profile),
                      if (!profile.isavailable) ActivProject(profile: profile),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // بناء حقول النصوص
  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return TextFormField(
      controller: controller,
      style: GoogleFonts.lexend(color: AppColors.text(context)),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface(context),
        labelText: label,
        labelStyle: TextStyle(color: AppColors.secondaryText(context)),
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
        ),
      ),
    );
  }

  // بناء اختيار مستوى الخبرة
  Widget _buildLevelDropdown() {
    return DropdownButtonFormField<String>(
      value: profile.levelExp,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface(context),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: UserRole.values.map((role) {
        return DropdownMenuItem(
          value: role.name,
          child: Text(
            role.name.toUpperCase().replaceAll('_', ' '),
            style: GoogleFonts.lexend(color: AppColors.text(context)),
          ),
        );
      }).toList(),
      onChanged: (val) => setState(() => profile.levelExp = val!),
    );
  }

  // بناء شبكة الخدمات (Multi-Select)
  Widget _buildServicesGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: allServices.map((service) {
        bool isSelected = profile.experians.contains(service.id);
        return FilterChip(
          label: Text(
            service.featureName,
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: isSelected ? AppColors.primaryDark : AppColors.text(context),
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primary.withOpacity(0.18),
          backgroundColor: AppColors.surface(context),
          side: BorderSide(
            color: isSelected
                ? AppColors.primary.withOpacity(0.5)
                : (Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder),
          ),
          checkmarkColor: AppColors.primary,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                profile.experians.add(service.id!);
              } else {
                profile.experians.remove(service.id);
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.lexend(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
