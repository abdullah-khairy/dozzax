import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/constructor/RoadmapConstructor.dart';
import 'package:dozzax/constructor/requestConstructor.dart';
import 'package:dozzax/l10n/string_extensions.dart';
import 'package:dozzax/utils/currency_amounts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dozzax/theme/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ActivProject extends StatefulWidget {
  const ActivProject({Key? key, required this.profile}) : super(key: key);
  final ProgrammerConstractor profile;
  @override
  State<ActivProject> createState() => _ActivProjectState();
}

class _ActivProjectState extends State<ActivProject> {
  late RequestConstructor _requests;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    try {
      // جلب البيانات من جدول الطلبات
      final data =
          await RequestConstructor(
                name: '',
                phone: '',
                projectType: '',
                details: '',
                features: [],
                sinor: 0,
                tester: 0,
                teamMembers: [],
              )
              .getRow(widget.profile.projectId)
              .then((valio) => RequestConstructor.fromJson(valio.first));

      setState(() {
        _requests = data;
        // ترتيب الطلبات من الأحدث للأقدم
        _isLoading = false;
      });
    } catch (e) {
      _showSnackBar("${'خطأ في جلب الطلبات:'.tr(context)} $e", isError: true);
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        : SingleChildScrollView(
            // إضافة Scroll لضمان عدم حدوث Overflow
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: _buildRequestsList(),
            ),
          );
  }

  Widget _buildRequestsList() {
    return Column(
      spacing: 20,
      children: [
        Text(
          "المشاريع النشطة".tr(context),
          style: GoogleFonts.lexend(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.text(context),
          ),
        ),
        // المشروع الذي اعمل عليه حاليا
        _buildRequestCard(_requests),
        //الفريق المشارك في المشروع
        ..._requests.teamMembers.map((member) {
          bool cancelled = member.cancelled;
          bool isMe = member.programmer.id == widget.profile.id;
          if (cancelled)
            return Text(
              '${'لق اعتذر العضو'.tr(context)} ${member.programmer.name}',
            ); // إظهار رسالة اعتذار العضو إذا كان تم اعتذاره
          if (isMe) return _memberCard(member);
          return _memberFrind(
            member,
          ); // إظهار بطاقة العضو فقط إذا كان هو المستخدم الحالي
        }).toList(),
      ],
    );
  }

  Widget _memberFrind(TeamMembers member) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Text(
            member.programmer.name.isNotEmpty
                ? member.programmer.name[0].toUpperCase()
                : "?",
            style: const TextStyle(color: AppColors.primary),
          ),
        ),
        title: Text(
          member.programmer.name,
          style: GoogleFonts.lexend(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.programmer.levelExp,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              "عضو في الفريق".tr(context),
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
            ...member.features
                .map(
                  (f) => Container(
                    margin: const EdgeInsets.only(top: 20),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(
                          context,
                        ).dividerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      f.featureName,
                      style: GoogleFonts.lexend(
                        fontSize: 10,
                        color: AppColors.text(context),
                      ),
                    ),
                  ),
                )
                .toList(),
          ],
        ),
      ),
    ); //
  }

  Widget _memberCard(TeamMembers member) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        spacing: 20,
        children: [
          ListTile(
            // عرض صورة رمزية للمبرمج (يمكن استبدالها بصورة فعلية إذا كانت متاحة)
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Text(
                member.programmer.name.isNotEmpty
                    ? member.programmer.name[0].toUpperCase()
                    : "?",
                style: const TextStyle(color: AppColors.primary),
              ),
            ),

            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عرض اسم المبرمج ومستوى الخبرة
                Text(
                  member.programmer.name,
                  style: GoogleFonts.lexend(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text(context),
                  ),
                ),
                // عرض مستوى الخبرة بلون مختلف
                Text(
                  member.programmer.levelExp,
                  style: TextStyle(
                    color: AppColors.secondaryText(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            //  إضافة زر لحفظ التغييرات في حالة وجود تعديلات على الخدمات أو الخطوات في خارطة الطريق
            trailing: IconButton(
              onPressed: _saveProfile,
              icon: const Icon(
                Icons.save_as_outlined,
                color: AppColors.primary,
              ),
            ),
          ),
          _memberFetures(member),
        ],
      ),
    );
  }

  void _saveProfile() {
    // حفظ التغييرات في قاعدة البيانات
    setState(() {
      _requests.save();
    });
    _showSnackBar("تم حفظ التغييرات بنجاح".tr(context));
  }

  Widget _memberFetures(TeamMembers member) {
    return Column(
      spacing: 8,
      children: member.features
          .map(
            (f) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  f.featureName,
                  style: GoogleFonts.lexend(
                    fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
                value: f.selected,
                onChanged: (val) {
                  setState(() {
                    f.selected = val ?? false; // تحديث حالة التحديد
                    // لا حاجة لتحديث قاعدة البيانات هنا لأن هذه مجرد واجهة عرض
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${'السعر:'.tr(context)} ${CurrencyAmounts.formatEgp(CurrencyAmounts.usdToEgp(f.price / .8))}",
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: AppColors.secondaryText(context),
                      ),
                    ),
                    Text(
                      "${'مدة التنفيذ:'.tr(context)} ${f.days / 2} ${Localizations.localeOf(context).languageCode == 'ar' ? 'يوم' : 'days'}",
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: AppColors.secondaryText(context),
                      ),
                    ),
                    ...f.roadmaps
                        .map(
                          (RoadmapConstructor roadmap) => CheckboxListTile(
                            title: Text(
                              roadmap.titleAr,
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                color: AppColors.text(context),
                              ),
                            ),
                            subtitle: Text(
                              roadmap.descriptionAr,
                              style: GoogleFonts.lexend(
                                fontSize: 10,
                                color: AppColors.secondaryText(context),
                              ),
                            ),
                            value: roadmap.selected,
                            onChanged: (val) {
                              setState(() {
                                roadmap.selected = !roadmap.selected;
                              });
                            },
                          ),
                        )
                        .toList(),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildRequestCard(RequestConstructor req) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          ListTile(
            // tilePadding: const EdgeInsets.all(15),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.1),
              child: Text(
                req.name.isNotEmpty ? req.name[0].toUpperCase() : "?",
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
            title: Text(
              req.name,
              style: GoogleFonts.lexend(
                fontWeight: FontWeight.bold,
                color: AppColors.text(context),
              ),
            ),
            subtitle: Text(
              "${req.projectType} • ${req.date.toString().substring(0, 10)}",
              style: TextStyle(
                color: AppColors.secondaryText(context),
                fontSize: 12,
              ),
            ),
            trailing: Icon(
              Icons.arrow_drop_down,
              color: AppColors.secondaryText(context),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  Icons.description,
                  "تفاصيل المشروع:".tr(context),
                  req.details,
                ),
                const SizedBox(height: 25),
                _buildServesButtons(req),
                const SizedBox(height: 25),
                Text(
                  "الميزات التقنية المطلوبة:".tr(context),
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _buildServicesGrid(req),
                Divider(
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                  height: 40,
                ),
                _buildActionButtons(req),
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
        bool isDon = service.idProgrammer != 0;
        bool isMe =
            service.idProgrammer ==
            widget.profile.id; // التحقق مما إذا كانت الخدمة مخصصة لهذا المبرمج

        bool isHidden =
            isDon && !isMe; // إخفاء الميزات التي تم تخصيصها لمبرمج آخر
        return FilterChip(
          label: Text(
            service.featureName,
            style: GoogleFonts.lexend(fontSize: 12),
          ),
          selected: service.selected,
          selectedColor: isHidden
              ? AppColors.success
              : AppColors.primary.withOpacity(0.2),
          checkmarkColor: isHidden ? AppColors.success : AppColors.primary,
          onSelected: isHidden
              ? null
              : (selected) {
                  setState(() {
                    if (selected) {
                      service.selected =
                          !service.selected; // تحديث حالة التحديد
                    }
                  });
                },
        ); // إخفاء الميزات غير المتوافقة تماماً
      }).toList(),
    );
  }

  Widget _buildServesButtons(RequestConstructor req) {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        if (widget.profile.levelExp == UserRole.senior.name)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              setState(() {
                widget.profile.activate = true;
                widget.profile.isavailable =
                    false; // تعيين المتاح إلى false بعد الموافقة
                widget.profile.projectId = req.id!;
                req.sinor =
                    widget.profile.id!; // تعيين معرف المبرمج كـ tester في الطلب
                if (!req.teamMembers.any(
                  (member) => member.programmer.id == widget.profile.id,
                )) {
                  req.teamMembers.add(
                    TeamMembers(
                      programmer: widget.profile,
                      features: [],
                      notsMemper: [],
                    ),
                  ); // إضافة المبرمج إلى قائمة أعضاء الفريق في الطلب
                }
                req.save(); // حفظ التغييرات في الطلب
                widget.profile.save(); // حفظ التغييرات في البروفايل
              });
              _showSnackBar("تم الموافقة على المشروع بنجاح".tr(context));
            },
            icon: const Icon(Icons.link, color: Colors.white),
            label: const Text(
              "Senior",
              style: TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        if (widget.profile.levelExp == UserRole.senior.name)
          TextField(
            onChanged: (val) {
              setState(() {
                req.githubLink = val; // تحديث رابط GitHub في الطلب
              });
            },
            style: GoogleFonts.lexend(),
            decoration: InputDecoration(
              labelText: "رابط GitHub (اختياري)".tr(context),
              prefixIcon: const Icon(Icons.link, color: AppColors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        if (widget.profile.levelExp == UserRole.qa_tester.name)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              setState(() {
                widget.profile.activate = true;
                widget.profile.isavailable =
                    false; // تعيين المتاح إلى false بعد الموافقة
                widget.profile.projectId = req.id!;
                req.tester =
                    widget.profile.id!; // تعيين معرف المبرمج كـ tester في الطلب
                if (!req.teamMembers.any(
                  (member) => member.programmer.id == widget.profile.id,
                )) {
                  req.teamMembers.add(
                    TeamMembers(
                      programmer: widget.profile,
                      features: [],
                      notsMemper: [],
                    ),
                  ); // إضافة المبرمج إلى قائمة أعضاء الفريق في الطلب
                }
                req.save(); // حفظ التغييرات في الطلب
                widget.profile.save(); // حفظ التغييرات في البروفايل
              });
              _showSnackBar("تم الموافقة على المشروع بنجاح".tr(context));
            },
            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
            label: const Text(
              "tester",
              style: TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons(RequestConstructor req) {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      alignment: WrapAlignment.end,
      children: [
        if (widget.profile.projectId == req.id)
          TextButton.icon(
            onPressed: () => _confirmDelete(req),
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            label: Text(
              "الاعتذار".tr(context),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        SizedBox(width: 80),
        if (widget.profile.activate && widget.profile.projectId == req.id)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              _launchWhatsApp(req.githubLink!);
            },
            icon: const Icon(Icons.link, color: Colors.white),
            label: Text(
              "رابط".tr(context),
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
      ],
    );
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
          style: TextStyle(
            color: AppColors.secondaryText(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: AppColors.secondaryText(context)),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(RequestConstructor req) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface(context),
        title: Text(
          "حذف الطلب؟".tr(context),
          style: TextStyle(color: AppColors.text(context)),
        ),
        content: Text(
          "سيتم حذف بيانات الطلب نهائياً.".tr(context),
          style: TextStyle(color: AppColors.secondaryText(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("إلغاء".tr(context)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              widget.profile.isavailable =
                  true; // تحديث حالة المشروع في البروفايل
              req.features.forEach((feature) {
                feature.idProgrammer =
                    0; // إعادة تعيين idProgrammer إلى 0 في الطلب
              });
              TeamMembers me = req.teamMembers.firstWhere(
                (member) => member.programmer.id == widget.profile.id,
              ); // إزالة المبرمج من قائمة أعضاء الفريق في الطلب
              me.cancelled = true;
              if (widget.profile.levelExp == UserRole.senior.name)
                req.sinor = 0; // إزالة تعيين المبرمج كـ sinor في الطلب
              if (widget.profile.levelExp == UserRole.qa_tester.name)
                req.tester = 0; // إزالة تعيين المبرمج كـ tester في الطلب
              setState(() {
                widget.profile.upsertForUser(); // حفظ التغييرات في البروفايل
                req.save(); // حفظ التغييرات في الطلب
              }); // إعادة بناء الواجهة لتعكس التغييرات
              _showSnackBar("تم حذف الطلب بنجاح".tr(context));
            },
            child: Text(
              "تأكيد".tr(context),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.redAccent : AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
