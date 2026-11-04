import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:dozzax/constructor/RoadmapConstructor.dart';

class servicesAdminDashboardPage extends StatefulWidget {
  @override
  _servicesAdminDashboardPageState createState() => _servicesAdminDashboardPageState();
}

class _servicesAdminDashboardPageState extends State<servicesAdminDashboardPage> {
  List<ServicesConstractors> _features = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await Supabase.instance.client.from('featureprices').select().order('id', ascending: true);

      setState(() {
        _features = (data as List).map((e) => ServicesConstractors.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      _showMsg("خطأ في التحميل: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _showFeatureDialog({ServicesConstractors? feature}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameCtrl = TextEditingController(text: feature?.featureName ?? "");
    final priceCtrl = TextEditingController(text: feature?.price.toString() ?? "");
    final daysCtrl = TextEditingController(text: feature?.days.toString() ?? "");

    // قائمة مؤقتة لإدارة خطوات خارطة الطريق داخل الديالوج
    List<RoadmapConstructor> tempRoadmaps = List.from(feature?.roadmaps ?? []);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            feature == null ? "إضافة ميزة تقنية" : "تعديل الميزة والخدمة",
            style: GoogleFonts.lexend(
              color: AppColors.text(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Container(
            width: 600, // زيادة العرض لاستيعاب خارطة الطريق
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernField("اسم الميزة", nameCtrl, Icons.extension),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(child: _buildModernField("السعر (\$)", priceCtrl, Icons.attach_money, isNumber: true)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildModernField("الأيام", daysCtrl, Icons.calendar_today, isNumber: true)),
                    ],
                  ),
                  Divider(color: Theme.of(context).dividerColor, height: 40),

                  // --- قسم إدارة خارطة الطريق (Roadmap) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("خارطة طريق التنفيذ لهذه الخدمة:", style: GoogleFonts.lexend(color: AppColors.primary, fontSize: 14)),
                      IconButton(
                        icon: Icon(Icons.add_circle, color: Colors.greenAccent),
                        onPressed: () {
                          setDialogState(() {
                            tempRoadmaps.add(RoadmapConstructor(stepOrder: tempRoadmaps.length + 1, titleAr: "", descriptionAr: ""));
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  ...tempRoadmaps.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var step = entry.value;
                    return Container(
                      margin: EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBg : AppColors.lightSecondary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  "${step.stepOrder}",
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: _buildInlineField("عنوان المرحلة", (v) => step.titleAr = v, step.titleAr)),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.redAccent, size: 18),
                                onPressed: () {
                                  setDialogState(() => tempRoadmaps.removeAt(idx));
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          _buildInlineField("وصف المرحلة الفني", (v) => step.descriptionAr = v, step.descriptionAr),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "إلغاء",
                style: TextStyle(color: AppColors.secondaryText(context)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12)),
              onPressed: () async {
                final newFeature = ServicesConstractors(
                  id: feature?.id,
                  featureName: nameCtrl.text,
                  price: int.tryParse(priceCtrl.text) ?? 0,
                  days: int.tryParse(daysCtrl.text) ?? 0,
                  roadmaps: tempRoadmaps, // حفظ الخارطة الجديدة
                );

                try {
                  if (feature == null) {
                    await newFeature.insert();
                  } else {
                    newFeature.updated = true;
                    await newFeature.update();
                  }
                  Navigator.pop(context);
                  _loadData();
                  _showMsg("تم حفظ الخدمة مع خارطة الطريق");
                } catch (e) {
                  _showMsg("فشلت العملية: $e", isError: true);
                }
              },
              child: Text(
                "حفظ شامل",
                style: GoogleFonts.lexend(fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineField(String hint, Function(String) onChange, String initial) {
    return TextFormField(
      initialValue: initial,
      onChanged: onChange,
      // تسمح للحق بالتمدد لعدد غير محدود من الأسطر حسب طول النص
      maxLines: null,
      // يحدد نوع لوحة المفاتيح لتكون متعددة الأسطر لسهولة الإدخال
      keyboardType: TextInputType.multiline,
      style: TextStyle(color: AppColors.text(context), fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.secondaryText(context)),
        isDense: true,
        border: InputBorder.none,
        // تأكد من ضبط الحواف الداخلية ليتنفس النص عند تعدد الأسطر
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }

  // ... (باقي ميثودات الصفحة buildContent, statCard, etc كما هي في الكود السابق)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: AppBar(
        title: Text(
          "Dozza X - Services Roadmap Admin",
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            color: AppColors.text(context),
          ),
        ),
        backgroundColor: AppColors.surface(context),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.primary),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: Icon(Icons.add),
        label: Text("إضافة خدمة جديدة", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
        onPressed: () => _showFeatureDialog(),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return ListView(padding: EdgeInsets.all(20), children: [_buildStatCards(), const SizedBox(height: 30), _buildResponsiveTable()]);
  }

  Widget _buildStatCards() {
    return Wrap(spacing: 20, runSpacing: 20, children: [_statCard("إجمالي الخدمات", _features.length.toString(), Icons.layers, Colors.blue), _statCard("متوسط السعر", "\$${_calcAvgPrice()}", Icons.account_balance_wallet, Colors.green)]);
  }

  Widget _buildResponsiveTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkBorder
              : AppColors.lightBorder,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text("الخدمة", style: GoogleFonts.lexend(color: AppColors.primary)),
              ),
              DataColumn(
                label: Text("السعر", style: GoogleFonts.lexend(color: AppColors.primary)),
              ),
              DataColumn(
                label: Text("الخارطة", style: GoogleFonts.lexend(color: AppColors.primary)),
              ),
              DataColumn(
                label: Text("الإجراءات", style: GoogleFonts.lexend(color: AppColors.primary)),
              ),
            ],
            rows: _features
                .map(
                  (f) => DataRow(
                    cells: [
                      DataCell(
                        Text(
                          f.featureName,
                          style: TextStyle(color: AppColors.text(context)),
                        ),
                      ),
                      DataCell(
                        Text(
                          "\$${f.price}",
                          style: TextStyle(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.greenAccent
                                : Colors.green.shade800,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          "${f.roadmaps.length} مراحل",
                          style: TextStyle(color: AppColors.secondaryText(context)),
                        ),
                      ),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.blueAccent),
                              onPressed: () => _showFeatureDialog(feature: f),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.redAccent),
                              onPressed: () => _confirmDelete(f),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  // (دوال المساعدة الباقية تظل كما هي)
  Widget _statCard(String title, String val, IconData icon, Color color) {
    return Container(
      width: 250,
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: AppColors.secondaryText(context), fontSize: 12),
              ),
              Text(
                val,
                style: GoogleFonts.lexend(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: AppColors.text(context)),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelText: label,
        labelStyle: TextStyle(color: AppColors.secondaryText(context)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBg
            : AppColors.lightSecondary,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }

  void _confirmDelete(ServicesConstractors f) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface(context),
        title: Text("حذف الميزة؟", style: TextStyle(color: AppColors.text(context))),
        content: Text(
          "هل أنت متأكد من حذف ${f.featureName}؟",
          style: TextStyle(color: AppColors.secondaryText(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "إلغاء",
              style: TextStyle(color: AppColors.secondaryText(context)),
            ),
          ),
          TextButton(
            onPressed: () async {
              await f.delete();
              Navigator.pop(context);
              _loadData();
            },
            child: Text("حذف", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  String _calcAvgPrice() {
    if (_features.isEmpty) return "0";
    double avg = _features.map((e) => e.price).reduce((a, b) => a + b) / _features.length;
    return avg.toStringAsFixed(1);
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.lexend()),
        backgroundColor: isError ? Colors.redAccent : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20),
      ),
    );
  }
}
