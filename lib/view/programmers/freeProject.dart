import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class FreeProject extends StatefulWidget {
  const FreeProject({Key? key, required this.profile}) : super(key: key);
  final ProgrammerConstractor profile;
  @override
  State<FreeProject> createState() => _FreeProjectState();
}

class _FreeProjectState extends State<FreeProject> {
  List<RequestConstructor> _requests = [];
  bool _isLoading = true;
  List<int> get allServices => widget.profile.experians; // إضافة final للممارسات الفضلى

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    try {
      // جلب البيانات من جدول الطلبات
      final data = await RequestConstructor(name: '', phone: '', projectType: '', details: '', features: [], sinor: 0, tester: 0, teamMembers: []).getAllData();

      setState(() {
        _requests = data.map((e) => RequestConstructor.fromJson(e)).toList();
        // ترتيب الطلبات من الأحدث للأقدم
        _requests.sort((a, b) => (b.date ?? DateTime.now()).compareTo(a.date ?? DateTime.now()));
        _isLoading = false;
        // print(_requests.map((r) => r.baseToJson()).toList()); // طباعة بيانات الطلبات للتأكد من جلبها بشكل صحيح
      });
    } catch (e) {
      _showSnackBar("خطأ في جلب الطلبات: $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _requests.isEmpty
        ? _buildEmptyState()
        : SingleChildScrollView(
            // إضافة Scroll لضمان عدم حدوث Overflow
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 15), child: _buildRequestsList()),
          );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox, size: 80, color: Colors.white10),
          const SizedBox(height: 20),
          Text("لا توجد طلبات متوافقة مع خبراتك حالياً", style: GoogleFonts.lexend(color: Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    // print(_requests.map((r) => r.baseToJson()).toList()); // طباعة بيانات الطلبات للتأكد من جلبها بشكل صحيح

    return Column(
      children: [
        Text(
          "الطلبات المتوافقة مع خبراتك (${allServices.length} خدمة/ميزة)",
          style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 10),

        ..._requests.map((request) {
          bool isMatch = request.features.any((f) => allServices.contains(f.id));
          bool activate = request.activate;

          return isMatch && activate ? _buildRequestCard(request) : const SizedBox.shrink();
        }).toList(),
      ],
    );
  }

  Widget _buildRequestCard(RequestConstructor req) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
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
                _buildInfoRow(Icons.description, "تفاصيل المشروع:", req.details),
                const SizedBox(height: 25),
                Text(
                  "الميزات التقنية المطلوبة:",
                  style: GoogleFonts.lexend(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 25),
                _buildServicesGrid(req),
                const Divider(color: Colors.white10, height: 40),
                _buildServesButtons(req),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // بناء شبكة الخدمات (Multi-Select)
  Widget _buildServicesGrid(RequestConstructor req) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: req.features.map((service) {
        // bool isSelected = profile.experians.contains(service.id);
        bool isMatch = allServices.contains(service.id);

        return isMatch
            ? FilterChip(
                label: Text(service.featureName, style: GoogleFonts.lexend(fontSize: 12)),
                selected: service.selected,
                selectedColor: AppColors.primary.withOpacity(0.2),
                checkmarkColor: AppColors.primary,
                onSelected: (selected) {
                  setState(() {
                    service.selected = !service.selected; // تحديث حالة التحديد
                    if (selected) {
                      service.idProgrammer = widget.profile.id!; // تعيين معرف المبرمج للخدمة المحددة
                    } else {
                      service.idProgrammer = 0; // إعادة تعيين معرف المبرمج للخدمة غير المحددة
                    }
                  });
                },
              )
            : const SizedBox.shrink(); // إخفاء الميزات غير المتوافقة تماماً
      }).toList(),
    );
  }

  Widget _buildServesButtons(RequestConstructor req) {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        if (req.sinor != null && widget.profile.levelExp == UserRole.senior.name)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              setState(() {
                widget.profile.activate = true;
                widget.profile.isavailable = false; // تعيين المتاح إلى false بعد الموافقة
                widget.profile.projectId = req.id!;
                req.sinor = widget.profile.id!; // تعيين معرف المبرمج كـ tester في الطلب
                if (!req.teamMembers.any((member) => member.programmer.id == widget.profile.id)) {
                  req.teamMembers.add(
                    TeamMembers(
                      programmer: widget.profile,
                      features: [
                        req.features.firstWhere(
                          (f) => allServices.contains(f.id),
                          orElse: () => ServicesConstractors(featureName: "غير محدد", price: 0, idProgrammer: widget.profile.id!),
                        ),
                      ],
                      notsMemper: [],
                    ),
                  ); // إضافة المبرمج إلى قائمة أعضاء الفريق في الطلب
                }
                req.save(); // حفظ التغييرات في الطلب
                widget.profile.save(); // حفظ التغييرات في البروفايل
              });
              _showSnackBar("تم الموافقة على المشروع بنجاح");
            },
            icon: const Icon(Icons.link, color: Colors.white),
            label: const Text("Senior", style: TextStyle(fontSize: 12, color: Colors.white)),
          ),

        if (req.tester != null && widget.profile.levelExp == UserRole.qa_tester.name)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              setState(() {
                widget.profile.activate = true;
                widget.profile.isavailable = false; // تعيين المتاح إلى false بعد الموافقة
                widget.profile.projectId = req.id!;
                req.tester = widget.profile.id!; // تعيين معرف المبرمج كـ tester في الطلب
                if (!req.teamMembers.any((member) => member.programmer.id == widget.profile.id)) {
                  req.teamMembers.add(
                    TeamMembers(
                      programmer: widget.profile,
                      features: [
                        req.features.firstWhere(
                          (f) => allServices.contains(f.id),
                          orElse: () => ServicesConstractors(featureName: "غير محدد", price: 0, idProgrammer: widget.profile.id!),
                        ),
                      ],
                      notsMemper: [],
                    ),
                  ); // إضافة المبرمج إلى قائمة أعضاء الفريق في الطلب
                }
                req.save(); // حفظ التغييرات في الطلب
                widget.profile.save(); // حفظ التغييرات في البروفايل
              });
              _showSnackBar("تم الموافقة على المشروع بنجاح");
            },
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            label: const Text("tester", style: TextStyle(fontSize: 12, color: Colors.white)),
          ),
        if (widget.profile.isavailable == true)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => _agreeToProject(req),
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            label: const Text("الموافقة", style: TextStyle(fontSize: 12, color: Colors.white)),
          ),
      ],
    );
  }

  void _agreeToProject(RequestConstructor req) {
    setState(() {
      widget.profile.isavailable = false; // تعيين المتاح إلى false بعد الموافقة
      widget.profile.projectId = req.id!;
      req.features.where((f) => allServices.contains(f.id)).forEach((f) => f.idProgrammer = widget.profile.id!); // تعيين معرف المبرمج للخدمات المتوافقة في الطلب
      req.teamMembers.add(TeamMembers(programmer: widget.profile, features: [...req.features.where((f) => f.idProgrammer == widget.profile.id)], notsMemper: [])); // إضافة المبرمج إلى قائمة أعضاء الفريق في الطلب
      req.save(); // حفظ التغييرات في الطلب
      widget.profile.upsertForUser(); // حفظ التغييرات في البروفايل
    });
    _showSnackBar("تم الموافقة على المشروع بنجاح");
  }

  void _launchWhatsApp(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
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
          child: Text(value, style: const TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: isError ? Colors.redAccent : AppColors.primary, behavior: SnackBarBehavior.floating));
  }
}
