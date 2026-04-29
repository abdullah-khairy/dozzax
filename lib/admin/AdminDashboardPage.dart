import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/constructor/FeaturePrices.dart';

class AdminDashboardPage extends StatefulWidget {
  @override
  _AdminDashboardPageState createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  List<FeaturePrices> _features = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await Supabase.instance.client
          .from('featureprices') // تأكد من مطابقة اسم الجدول في سوبابيز
          .select()
          .order('id', ascending: true);
      
      setState(() {
        _features = (data as List).map((e) => FeaturePrices.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      _showMsg("خطأ في التحميل: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  void _showFeatureDialog({FeaturePrices? feature}) {
    final nameCtrl = TextEditingController(text: feature?.featureName ?? "");
    final priceCtrl = TextEditingController(text: feature?.price.toString() ?? "");
    final daysCtrl = TextEditingController(text: feature?.days.toString() ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          feature == null ? "إضافة ميزة تقنية" : "تعديل الميزة", 
          style: GoogleFonts.lexend(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        content: Container(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text("إلغاء", style: TextStyle(color: Colors.white60))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12)
            ),
            onPressed: () async {
              final newFeature = FeaturePrices(
                id: feature?.id,
                featureName: nameCtrl.text,
                price: int.tryParse(priceCtrl.text) ?? 0,
                days: int.tryParse(daysCtrl.text) ?? 0,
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
                _showMsg("تمت العملية بنجاح");
              } catch (e) {
                _showMsg("فشلت العملية: $e", isError: true);
              }
            },
            child: Text("حفظ البيانات", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text("Dozza X Control Panel", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: Icon(Icons.refresh, color: AppColors.primary), onPressed: _loadData),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        icon: Icon(Icons.add),
        label: Text("إضافة ميزة", style: GoogleFonts.lexend(fontWeight: FontWeight.bold)),
        onPressed: () => _showFeatureDialog(),
      ),
      body: _isLoading 
          ? Center(child: CircularProgressIndicator(color: AppColors.primary)) 
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        _buildStatCards(),
        const SizedBox(height: 30),
        _buildResponsiveTable(),
      ],
    );
  }

  Widget _buildStatCards() {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        _statCard("إجمالي الميزات", _features.length.toString(), Icons.list_alt, Colors.blue),
        _statCard("متوسط السعر", "\$${_calcAvgPrice()}", Icons.trending_up, Colors.green),
      ],
    );
  }

  Widget _buildResponsiveTable() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(AppColors.primary.withOpacity(0.1)),
            columns: [
              DataColumn(label: Text("اسم الميزة", style: GoogleFonts.lexend(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("السعر", style: GoogleFonts.lexend(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("المدة التقديرية", style: GoogleFonts.lexend(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("الإجراءات", style: GoogleFonts.lexend(fontWeight: FontWeight.bold))),
            ],
            rows: _features.map((f) => DataRow(cells: [
              DataCell(Text(f.featureName)),
              DataCell(Text("\$${f.price}", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
              DataCell(Text("${f.days} يوم")),
              DataCell(Row(
                children: [
                  IconButton(icon: Icon(Icons.edit_outlined, color: Colors.blueAccent), onPressed: () => _showFeatureDialog(feature: f)),
                  IconButton(icon: Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _confirmDelete(f)),
                ],
              )),
            ])).toList(),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color color) {
    return Container(
      width: 250,
      padding: EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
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
              Text(title, style: TextStyle(color: Colors.white54, fontSize: 12)),
              Text(val, style: GoogleFonts.lexend(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildModernField(String label, TextEditingController ctrl, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        labelText: label,
        labelStyle: TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primary)),
      ),
    );
  }

  void _confirmDelete(FeaturePrices f) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text("حذف الميزة؟"),
        content: Text("هل أنت متأكد من حذف ${f.featureName}؟"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("إلغاء")),
          TextButton(
            onPressed: () async {
              await f.delete();
              Navigator.pop(context);
              _loadData();
            }, 
            child: Text("حذف", style: TextStyle(color: Colors.redAccent))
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(20),
      )
    );
  }
}