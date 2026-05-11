import 'package:dozzax/constructor/myConstructors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole {
  // رتب الخبرة (Experience Levels)
  intern, // متدرب
  junior, // مبرمج مبتدئ
  mid_level, // مبرمج متوسط الخبرة
  senior, // مبرمج خبير
  tech_lead, // قائد تقني للمشروع
  // التخصصات التقنية داخل Flutter
  flutter_ui_ux, // مبرمج متخصص في الواجهات وتجربة المستخدم (Front-end Flutter)
  flutter_backend, // مبرمج متخصص في الربط مع السيرفرات والداتابيز (Back-end/Integrations)
  full_stack, // مبرمج شامل (Frontend + Backend)
  qa_tester, // مختبر جودة وتأكيد سلامة الأكواد (Quality Assurance)
  // رتب إدارية تقنية
  project_manager, // مدير مشروع (تقني)
  system_architect, // مهندس معمارية الأنظمة (مسؤول عن هيكلة المشروع)
}

class ProgrammerConstractor extends MyConstructors {
  // تعريف اسم الجدول المطلوب في الأب (MyConstructors)
  @override
  String get tableName => 'programmer';

  String email, name, phone;
  List<int> experians;
  int projectId;
  String levelExp;
  bool admin, activate, block, isavailable;
  bool isLoading = false;

  // الكونستركتور الرئيسي
  ProgrammerConstractor({int? id, DateTime? date, this.email = '', this.name = '', this.phone = '', List<int>? experians, this.levelExp = 'junior', this.projectId = 0, this.admin = false, this.activate = true, this.block = false, this.isavailable = true})
    : experians = experians ?? [],
      super(id: id, date: date); // تمرير البيانات للأب

  // تحويل من JSON
  ProgrammerConstractor.fromJson(Map<String, dynamic> json)
    : name = json['name']?.toString() ?? '',
      phone = json['phone']?.toString() ?? '',
      email = json['email'] ?? '',
      levelExp = json['levelExp'] ?? UserRole.junior.name,
      experians = List<int>.from(json['experians'] ?? []),
      projectId = json['projectId'] ?? 0,
      admin = json['king'] ?? false, // ربط 'king' بـ admin للاحترافية
      activate = json['activate'] ?? true,
      block = json['block'] ?? false,
      isavailable = json['isavailable'] ?? true,
      super.fromJson(json); // استدعاء الأب لمعالجة id و date

  // دالة تحويل البيانات للإرسال للسيرفر
  @override
  Map<String, dynamic> baseToJson() {
    // جلب البيانات الأساسية من الأب (id, date)
    final data = super.baseToJson();

    // إضافة بيانات المستخدم الخاصة
    data.addAll({
      'email': email,
      'name': name,
      'phone': phone,
      'experians': experians,
      'levelExp': levelExp,
      'projectId': projectId,
      'king': admin, // الحقل في الداتابيز
      'activate': activate,
      'block': block,
      'isavailable': isavailable,
    });
    return data;
  }

  // --- العمليات الخاصة بـ Supabase ---

  // الإضافة باستخدام منطق الـ Auth الخاص بـ Dozza X
  @override
  Future<bool> insert() async {
    final authUser = Supabase.instance.client.auth.currentUser;
    if (authUser == null) return false;

    final payload = baseToJson();
    payload['uid'] = authUser.id; // ربط السجل باليوزر الحالي
    payload.remove('id'); // ترك المعرف للسيرفر

    try {
      await Supabase.instance.client.from(tableName).upsert(payload);
      return true;
    } catch (e) {
      print("Dozza X Error (Insert Programmer): $e");
      return false;
    }
  }

  // جلب بيانات المستخدم الحالي بناءً على الـ Auth UID
  Future<ProgrammerConstractor?> getProfileData(String? userId) async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) return null;

    final response = await Supabase.instance.client.from(tableName).select().eq('uid', uid).maybeSingle();

    if (response == null) return null;
    return ProgrammerConstractor.fromJson(response);
  }
}
