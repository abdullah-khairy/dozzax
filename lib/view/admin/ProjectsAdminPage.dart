import 'package:dozzax/constructor/myProjects/ProjectLinksConstractor.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/constructor/myProjects/AmoProductConstractor.dart';
import 'package:dozzax/constructor/myProjects/PricingPlanConstractor.dart';
import 'package:dozzax/constructor/myProjects/ProductFeatureConstractor.dart';

class ProjectsAdminPage extends StatefulWidget {
  const ProjectsAdminPage({Key? key}) : super(key: key);

  @override
  State<ProjectsAdminPage> createState() => _ProjectsAdminPageState();
}

class _ProjectsAdminPageState extends State<ProjectsAdminPage> {
  List<AmoProductConstractor> _projects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() => _isLoading = true);
    try {
      final data = await AmoProductConstractor(title: '', description: '', imageUrl: '').getAllData();
      setState(() {
        _projects = data.map((e) => AmoProductConstractor.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      _showSnackBar("خطأ في التحميل: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _openFullEditDialog({AmoProductConstractor? project}) {
    final titleCtrl = TextEditingController(text: project?.title ?? "");
    final descCtrl = TextEditingController(text: project?.description ?? "");
    final urlCtrl = TextEditingController(text: project?.imageUrl ?? "");

    // --- إعداد حقول روابط المنصات ---
    // نفترض أن AmoProductConstractor يحتوي على حقل links من نوع ProjectLinksConstractor
    final links = project?.projectLinks; // استدعاء الروابط من كائن المشروع
    final macCtrl = TextEditingController(text: links?.macOS ?? "");
    final winCtrl = TextEditingController(text: links?.windows ?? "");
    final iosCtrl = TextEditingController(text: links?.iOS ?? "");
    final androidCtrl = TextEditingController(text: links?.android ?? "");
    final androidTesterCtrl = TextEditingController(text: links?.tester ?? "");
    final webCtrl = TextEditingController(text: links?.web ?? "");

    // نسخ الكائنات لإدارتها داخل الـ Dialog
    List<ProductFeatureConstractor> tempFeatures = List.from(project?.features ?? []);
    List<PricingPlanConstractor> tempPlans = List.from(project?.pricingPlans ?? []);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.darkSurface,
          title: Text(project == null ? "إضافة نظام جديد" : "تعديل النظام", style: GoogleFonts.lexend(color: Colors.white)),
          content: SizedBox(
            width: 1000,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader("1. المعلومات الأساسية"),
                  _buildField("عنوان النظام (مثل: AMO POS)", titleCtrl),
                  _buildField("وصف مختصر", descCtrl, isMultiline: true),
                  _buildField("رابط صورة الغلاف", urlCtrl),

                  const Divider(color: Colors.white10, height: 50),

                  // --- القسم الجديد: روابط المنصات ---
                  _buildSectionHeader("2. روابط المنصات المتاحة (Platform Links)"),
                  Row(
                    children: [
                      Expanded(child: _buildFieldicon("رابط macOS", macCtrl, icon: Icons.apple)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildFieldicon("رابط iOS", iosCtrl, icon: Icons.phone_iphone)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildFieldicon("رابط Tester", androidTesterCtrl, icon: Icons.android)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildFieldicon("رابط Android", androidCtrl, icon: Icons.android)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildFieldicon("رابط Windows", winCtrl, icon: Icons.window)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildFieldicon("رابط Web Dashboard", webCtrl, icon: Icons.language)),
                    ],
                  ),

                  const Divider(color: Colors.white10, height: 50),

                  _buildSectionHeader("3. الميزات التقنية (Product Features)"),
                  ...tempFeatures.asMap().entries.map((entry) {
                    int idx = entry.key;
                    return _buildFeatureEditor(feature: entry.value, onDelete: () => setDialogState(() => tempFeatures.removeAt(idx)));
                  }).toList(),
                  _buildAddButton("إضافة ميزة تقنية", () => setDialogState(() => tempFeatures.add(ProductFeatureConstractor(title: '', description: '', iconName: 'rocket_launch')))),

                  const Divider(color: Colors.white10, height: 50),

                  _buildSectionHeader("4. خطط الأسعار (Pricing Plans)"),
                  ...tempPlans.asMap().entries.map((entry) {
                    int idx = entry.key;
                    return _buildPlanEditor(plan: entry.value, onDelete: () => setDialogState(() => tempPlans.removeAt(idx)), onUpdate: () => setDialogState(() {}));
                  }).toList(),
                  _buildAddButton("إضافة خطة سعرية", () => setDialogState(() => tempPlans.add(PricingPlanConstractor(planName: '', price: '0', subtitle: '')))),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.all(20)),

              onPressed: () async {
                // تجميع روابط المنصات في الكائن الخاص بها
                final updatedLinks = ProjectLinksConstractor(
                  macOS: macCtrl.text.isEmpty ? null : macCtrl.text,
                  windows: winCtrl.text.isEmpty ? null : winCtrl.text,
                  iOS: iosCtrl.text.isEmpty ? null : iosCtrl.text,
                  android: androidCtrl.text.isEmpty ? null : androidCtrl.text,
                  web: webCtrl.text.isEmpty ? null : webCtrl.text,
                  tester: androidTesterCtrl.text.isEmpty ? null : androidTesterCtrl.text,
                );

                final result = AmoProductConstractor(
                  id: project?.id,
                  title: titleCtrl.text,
                  description: descCtrl.text,
                  imageUrl: urlCtrl.text,
                  features: tempFeatures,
                  pricingPlans: tempPlans,
                  projectLinks: updatedLinks, // ربط الروابط بالمشروع
                );

                if (project == null)
                  await result.insert();
                else {
                  result.updated = true;
                  await result.update();
                }
                Navigator.pop(context);
                _fetchProjects();
                _showSnackBar("تم حفظ جميع التعديلات بنجاح");
              },
              child: Text("حفظ النظام بالكامل", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // تعديل بسيط على _buildField لدعم الأيقونات
  Widget _buildFieldicon(String label, TextEditingController ctrl, {bool isMultiline = false, IconData? icon}) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextField(
      controller: ctrl,
      maxLines: isMultiline ? 3 : 1,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon, color: AppColors.primary, size: 20) : null,
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    ),
  ); // محرر الميزات التقنية

  Widget _buildFeatureEditor({required ProductFeatureConstractor feature, required VoidCallback onDelete}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: feature.title,
              onChanged: (v) => feature.title = v,
              decoration: _inputDeco("اسم الميزة"),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextFormField(
              initialValue: feature.description,
              onChanged: (v) => feature.description = v,
              decoration: _inputDeco("الوصف"),
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  // محرر خطط الأسعار
  // محرر خطط الأسعار المطور ليشمل includedFeatures
  Widget _buildPlanEditor({required PricingPlanConstractor plan, required VoidCallback onDelete, required VoidCallback onUpdate}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(15),
        border: plan.isFeatured ? Border.all(color: AppColors.primary) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: plan.planName,
                  onChanged: (v) => plan.planName = v,
                  decoration: _inputDeco("اسم الخطة"),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue: plan.price,
                  onChanged: (v) => plan.price = v,
                  decoration: _inputDeco("السعر"),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Checkbox(
                value: plan.isFeatured,
                onChanged: (v) {
                  plan.isFeatured = v!;
                  onUpdate();
                },
                activeColor: AppColors.primary,
              ),
              IconButton(
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: plan.subtitle,
            onChanged: (v) => plan.subtitle = v,
            decoration: _inputDeco("الوصف الفرعي"),
            style: const TextStyle(color: Colors.white24, fontSize: 12),
          ),

          const SizedBox(height: 15),
          // --- قسم الميزات المضمنة في الخطة (Included Features) ---
          Text(
            "ميزات هذه الخطة:",
            style: GoogleFonts.lexend(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // عرض الميزات الحالية كحقول نصية قابلة للتعديل
          ...plan.includedFeatures.asMap().entries.map((entry) {
            int fIdx = entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  const Icon(Icons.check, size: 14, color: Colors.greenAccent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: entry.value,
                      onChanged: (newVal) => plan.includedFeatures[fIdx] = newVal,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                      decoration: _inputDeco("مثال: دعم فني 24/7"),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, size: 18, color: Colors.white24),
                    onPressed: () {
                      plan.includedFeatures.removeAt(fIdx);
                      onUpdate(); // تحديث الواجهة لحذف السطر
                    },
                  ),
                ],
              ),
            );
          }).toList(),

          // زر إضافة ميزة نصية جديدة داخل الخطة
          TextButton.icon(
            onPressed: () {
              plan.includedFeatures.add(""); // إضافة حقل نصي فارغ
              onUpdate(); // تحديث الواجهة لإظهار السطر الجديد
            },
            icon: const Icon(Icons.add, size: 16, color: Colors.greenAccent),
            label: const Text("إضافة ميزة للخطة", style: TextStyle(fontSize: 11, color: Colors.greenAccent)),
          ),
        ],
      ),
    );
  }

  // التصميم العام للحقول
  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white24, fontSize: 12),
    filled: true,
    fillColor: Colors.black26,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    isDense: true,
  );

  Widget _buildSectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      title,
      style: GoogleFonts.lexend(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
    ),
  );

  Widget _buildField(String label, TextEditingController ctrl, {bool isMultiline = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextField(
      controller: ctrl,
      maxLines: isMultiline ? 3 : 1,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _buildAddButton(String text, VoidCallback onTap) => TextButton.icon(
    onPressed: onTap,
    icon: const Icon(Icons.add_circle_outline, size: 20),
    label: Text(text, style: GoogleFonts.lexend()),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        title: Text("Dozza X - Master Admin", style: GoogleFonts.lexend()),
        backgroundColor: AppColors.lightTextSecondary,
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchProjects)],
      ),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: AppColors.primary, onPressed: () => _openFullEditDialog(), icon: const Icon(Icons.add), label: const Text("إضافة نظام جديد")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(25),
              itemCount: _projects.length,
              itemBuilder: (context, index) {
                final p = _projects[index];
                return Card(
                  color: AppColors.darkSurface,
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    leading: Image.network(p.imageUrl, width: 50, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                    title: Text(
                      p.title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("${p.features.length} ميزات | ${p.pricingPlans.length} خطط", style: const TextStyle(color: Colors.white38)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueAccent),
                          onPressed: () => _openFullEditDialog(project: p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () async {
                            await p.delete();
                            _fetchProjects();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: isError ? Colors.redAccent : AppColors.primary));
}
