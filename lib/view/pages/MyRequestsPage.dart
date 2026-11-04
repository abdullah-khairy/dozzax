import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/models/PdfService.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:dozzax/l10n/string_extensions.dart';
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
      User? user = Supabase.instance.client.auth.currentUser;

      final prefs = await SharedPreferences.getInstance();
      final userId = user != null ? user.id : prefs.getString('user_id'); // استرجاع الرقم المحفوظ

      if (userId == null || userId.isEmpty) {
        if (mounted) {
          setState(() {
            _myRequests = [];
            _isLoading = false;
          });
        }
        return;
      }

      // جلب الطلبات المرتبطة برقم الهاتف المحفوظ فقط لضمان الخصوصية
      final data = await RequestConstructor(name: '', phone: '', projectType: '', details: '', teamMembers: []).getColumn('uid', userId);
      print(data);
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
          _isLoading ? const Center(child: CircularProgressIndicator(color: AppColors.primary)) : _buildRequestsList(),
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
              "تتبع طلباتك السابقة".tr(context),
              style: GoogleFonts.lexend(color: AppColors.text(context), fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text("هنا تظهر المشاريع التي أرسلتها لنا في Dozza X".tr(context), style: GoogleFonts.lexend(color: AppColors.secondaryText(context), fontSize: 13)),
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
    final dateLabel = Localizations.localeOf(context).languageCode == 'en'
        ? 'Date'
        : 'بتاريخ';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.secondaryText(context),
        leading: const Icon(Icons.rocket_launch, color: AppColors.primary),
        title: Text(req.projectType, style: GoogleFonts.lexend(color: AppColors.text(context), fontSize: 15)),
        subtitle: Text(
          "$dateLabel: ${req.date.toString().substring(0, 10)}",
          style: TextStyle(color: AppColors.secondaryText(context), fontSize: 11),
        ),
        childrenPadding: const EdgeInsets.all(20),
        children: [
          _infoTile("تفاصيل طلبي:".tr(context), req.details),
          const SizedBox(height: 15),
          _buildFeaturesSection(req),
          Divider(color: Theme.of(context).dividerColor, height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => _confirmUserDelete(req),
                icon: const Icon(Icons.delete_forever, color: Colors.redAccent, size: 18),
                label: Text("حذف الطلب".tr(context), style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => PdfService.generateVisualQuotation(req), // توليد PDF مخصص
                icon: const Icon(Icons.picture_as_pdf, size: 16, color: Colors.white),
                label: Text(" تحميل عرض السعرPDF".tr(context), style: const TextStyle(fontSize: 12, color: Colors.white)),
              ),
            ],
          ),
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
          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(color: AppColors.secondaryText(context), fontSize: 13)),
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
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                f.featureName,
                style: TextStyle(color: AppColors.secondaryText(context), fontSize: 10),
              ),
            ),
          )
          .toList(),
    );
  }

  void _confirmUserDelete(RequestConstructor req) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(dialogContext),
        title: Text("حذف الطلب؟".tr(dialogContext), style: GoogleFonts.lexend(color: AppColors.text(dialogContext))),
        content: Text(
          "هل أنت متأكد؟ سيتم حذف بيانات الطلب نهائياً من سجلاتنا.".tr(dialogContext),
          style: TextStyle(color: AppColors.secondaryText(dialogContext)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text("إلغاء".tr(dialogContext))),
          TextButton(
            onPressed: () async {
              await req.delete(); // حذف الطلب نهائياً
              if (mounted) {
                Navigator.pop(dialogContext);
                _loadUserAndFetchRequests();
              }
            },
            child: Text("تأكيد الحذف".tr(dialogContext), style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
