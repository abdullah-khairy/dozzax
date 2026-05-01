import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/models/PdfService.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyRequestsSection extends StatefulWidget {
  const MyRequestsSection({Key? key}) : super(key: key);

  @override
  State<MyRequestsSection> createState() => _MyRequestsSectionState();
}

class _MyRequestsSectionState extends State<MyRequestsSection> {
  List<RequestConstructor> _myRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserAndFetchRequests();
  }

  // جلب بيانات المستخدم من SharedPreferences ثم جلب طلباته من Supabase
  Future<void> _loadUserAndFetchRequests() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone'); // استرجاع الرقم المحفوظ

      if (userPhone == null || userPhone.isEmpty) {
        if (mounted) {
          setState(() {
            _myRequests = [];
            _isLoading = false;
          });
        }
        return;
      }

      // جلب الطلبات المرتبطة برقم الهاتف المحفوظ فقط لضمان الخصوصية
      final data = await Supabase.instance.client
          .from('requistclint')
          .select()
          .eq('customerPhone', userPhone)
          .order('date', ascending: false);

      if (mounted) {
        setState(() {
          _myRequests = (data as List).map((e) => RequestConstructor.fromJson(e)).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching user requests: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // إخفاء القسم تماماً إذا لم يكن هناك طلبات للمستخدم لضمان جمالية الصفحة الرئيسية
    if (!_isLoading && _myRequests.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 25),
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : _buildRequestsList(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "تتبع طلباتك السابقة",
              style: GoogleFonts.lexend(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "هنا تظهر المشاريع التي أرسلتها لنا في Dozza X",
              style: GoogleFonts.lexend(color: Colors.white38, fontSize: 13),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: AppColors.primary),
          onPressed: _loadUserAndFetchRequests,
        ),
      ],
    );
  }

  Widget _buildRequestsList() {
    return ListView.builder(
      shrinkWrap: true, // للسماح للقائمة بأخذ حجم محتواها داخل الـ Column
      physics: const NeverScrollableScrollPhysics(), // منع تعارض التمرير مع الصفحة الرئيسية
      itemCount: _myRequests.length,
      itemBuilder: (context, index) {
        final req = _myRequests[index];
        return _buildUserRequestCard(req);
      },
    );
  }

  Widget _buildUserRequestCard(RequestConstructor req) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        iconColor: AppColors.primary,
        collapsedIconColor: Colors.white24,
        leading: const Icon(Icons.rocket_launch, color: AppColors.primary),
        title: Text(
          req.projectType,
          style: GoogleFonts.lexend(color: Colors.white, fontSize: 15),
        ),
        subtitle: Text(
          "بتاريخ: ${req.date.toString().substring(0, 10)}",
          style: const TextStyle(color: Colors.white38, fontSize: 11),
        ),
        childrenPadding: const EdgeInsets.all(20),
        children: [
          _infoTile("تفاصيل طلبي:", req.details),
          const SizedBox(height: 15),
          _buildFeaturesSection(req),
          const Divider(color: Colors.white10, height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => _confirmUserDelete(req),
                icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 18),
                label: const Text(
                  "حذف الطلب",
                  style: TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => PdfService.generateVisualQuotation(req), // توليد PDF مخصص
                icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.white),
                label: const Text(
                  " تحميل عرض السعرPDF",
                  style: TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildFeaturesSection(RequestConstructor req) {
    if (req.features.isEmpty) return const SizedBox();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: req.features
          .map(
            (f) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                f.featureName,
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ),
          )
          .toList(),
    );
  }

  void _confirmUserDelete(RequestConstructor req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text("حذف الطلب؟", style: GoogleFonts.lexend(color: Colors.white)),
        content: const Text(
          "هل أنت متأكد؟ سيتم حذف بيانات الطلب نهائياً من سجلاتنا.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () async {
              await req.delete(); // حذف الطلب نهائياً
              if (mounted) {
                Navigator.pop(context);
                _loadUserAndFetchRequests();
              }
            },
            child: const Text(
              "تأكيد الحذف",
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}