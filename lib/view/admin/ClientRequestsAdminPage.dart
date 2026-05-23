import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/models/PdfService.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientRequestsAdminPage extends StatefulWidget {
  const ClientRequestsAdminPage({Key? key}) : super(key: key);

  @override
  State<ClientRequestsAdminPage> createState() => _ClientRequestsAdminPageState();
}

class _ClientRequestsAdminPageState extends State<ClientRequestsAdminPage> {
  List<RequestConstructor> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    try {
      // استخدام دالة getAllData الموروثة من MyConstructors
      final data = await RequestConstructor(name: '', phone: '', projectType: '', details: '', features: [], teamMembers: []).getAllData();

      setState(() {
        _requests = data.map((e) => RequestConstructor.fromJson(e)).toList();
        // ترتيب الطلبات من الأحدث إلى الأقدم بناءً على التاريخ الموروث
        _requests.sort((a, b) => b.date!.compareTo(a.date!));
        _isLoading = false;
      });
    } catch (e) {
      _showSnackBar("خطأ في جلب الطلبات: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: AppBar(
        title: Text("إدارة طلبات العملاء", style: GoogleFonts.lexend().copyWith(color: Colors.white)),
        backgroundColor: AppColors.lightTextSecondary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchRequests,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _requests.isEmpty
          ? _buildEmptyState()
          : _buildRequestsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80, color: Colors.white10),
          const SizedBox(height: 20),
          Text("لا توجد طلبات جديدة حالياً", style: GoogleFonts.lexend(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _requests.length,
      itemBuilder: (context, index) {
        final request = _requests[index];
        return _buildRequestCard(request);
      },
    );
  }

  Widget _buildRequestCard(RequestConstructor req) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Text(req.name.isNotEmpty ? req.name[0].toUpperCase() : "?", style: const TextStyle(color: AppColors.primary)),
        ),
        title: Text(
          req.name,
          style: GoogleFonts.lexend(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        subtitle: Text("${req.projectType} • ${req.date.toString().substring(0, 10)}", style: const TextStyle(color: Colors.white38, fontSize: 12)),
        trailing: const Icon(Icons.arrow_drop_down, color: Colors.white24),
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  Icons.phone,
                  "رقم التواصل:",
                  req.phone,
                  isLink: true,
                  onTap: () => _makePhoneCall(req.phone), // تمرير دالة الاتصال
                ),
                const SizedBox(height: 15),
                _buildInfoRow(Icons.description, "تفاصيل المشروع:", req.details),
                const SizedBox(height: 25),
                Text(
                  "الميزات التقنية المطلوبة:",
                  style: GoogleFonts.lexend(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildFeaturesChip(req),
                const Divider(color: Colors.white10, height: 40),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: req.activate ? Colors.green : Colors.white),
                      onPressed: () async {
                        req.activate = !req.activate; // عكس حالة الموافقة
                        await req.save();
                        await _fetchRequests(); // إعادة جلب البيانات لتحديث الواجهة
                        setState(() {});
                      },
                      icon: Icon(Icons.chat, color: req.activate ? Colors.white : Colors.black),
                      label: Text(req.activate ? "تم التأكيد" : "تاكيد", style: TextStyle(fontSize: 12, color: req.activate ? Colors.white : Colors.black)),
                    ),
                    TextButton.icon(
                      onPressed: () => _confirmDelete(req),
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      label: const Text("حذف الطلب", style: TextStyle(color: Colors.redAccent)),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () => _launchWhatsApp(req.phone, req.name),
                      icon: const Icon(Icons.chat, color: Colors.white),
                      label: const Text("تواصل عبر واتساب", style: TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      onPressed: () => PdfService.generateVisualQuotation(req), // استدعاء الخدمة هنا
                      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                      label: const Text("إنشاء عرض سعر PDF", style: TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // تعديل دالة _buildInfoRow لتستقبل onTap
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isLink = false,
    VoidCallback? onTap, // إضافة هذا البراميتر
  }) {
    return InkWell(
      // استخدام InkWell لإعطاء تأثير عند الضغط
      onTap: isLink ? onTap : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isLink ? Colors.blueAccent : Colors.white70,
                decoration: isLink ? TextDecoration.underline : null, // إضافة خط تحت الرابط
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phone) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Widget _buildFeaturesChip(RequestConstructor req) {
    if (req.features.isEmpty) return const Text("لم يتم اختيار ميزات إضافية", style: TextStyle(color: Colors.white24, fontSize: 12));

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: req.features
          .map(
            (f) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Text("${f.featureName} (\$${f.price})", style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ),
          )
          .toList(),
    );
  }

  void _launchWhatsApp(String phone, String name) async {
    final msg = "أهلاً $name، نحن من شركة Dozza X بخصوص طلبك لإنشاء مشروع ${name}...";
    final url = "https://wa.me/$phone?text=${Uri.encodeComponent(msg)}";
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _confirmDelete(RequestConstructor req) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: const Text("حذف الطلب؟"),
        content: const Text("سيتم حذف بيانات الطلب نهائياً من قاعدة البيانات."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          TextButton(
            onPressed: () async {
              await req.delete(); // استخدام دالة delete من الأب
              Navigator.pop(context);
              _fetchRequests();
              _showSnackBar("تم حذف الطلب بنجاح");
            },
            child: const Text("تأكيد الحذف", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: isError ? Colors.redAccent : AppColors.primary, behavior: SnackBarBehavior.floating));
  }
}
