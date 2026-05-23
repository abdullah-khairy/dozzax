import 'package:dozzax/constructor/ProgrammerConstractor.dart';
import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:dozzax/constructor/myConstructors.dart';

class RequestConstructor extends MyConstructors {
  // لا داعي لإعادة تعريف id و date و updated هنا لأنها موروثة

  @override
  String tableName = 'requistclint';
  String name, phone, projectType, details;
  String? githubLink, uid;
  int? sinor, tester;
  List<TeamMembers> teamMembers = [];
  List<ServicesConstractors> features;
  bool activate = false, aprove = false, testing = false; // لإدارة حالة الطلب (نشط، ملغي، إلخ)

  RequestConstructor({
    int? id,
    DateTime? date,
    required this.name,
    required this.phone,
    required this.projectType,
    required this.details,
    this.features = const [],
    this.sinor,
    this.tester,
    this.githubLink,
    required this.teamMembers,
    this.uid,
    this.activate = false,
    this.aprove = false,
    this.testing = false,
  }) : super(id: id, date: date);

  factory RequestConstructor.fromJson(Map<String, dynamic> json) {
    return RequestConstructor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      name: json['customerName'] ?? '',
      phone: json['customerPhone'] ?? '',
      projectType: json['projectType'] ?? '',
      details: json['projectDetails'] ?? '',
      features: (json['features'] as List<dynamic>?)?.map((e) => ServicesConstractors.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      sinor: json['sinor'] ?? 0,
      tester: json['tester'] ?? 0,
      githubLink: json['githubLink'] ?? '',
      teamMembers: (json['teamMembers'] as List<dynamic>?)?.map((e) => TeamMembers.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      uid: json['uid'],
      activate: json['activate'] ?? false,
      aprove: json['aprove'] ?? false,
      testing: json['testing'] ?? false,
    )..updated = true;
  }
  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'customerName': name,
      'customerPhone': phone,
      'projectType': projectType,
      'projectDetails': details,
      'sinor': sinor,
      'tester': tester,
      'githubLink': githubLink,
      'uid': uid,
      'activate': activate,
      'aprove': aprove,
      'testing': testing,
      'teamMembers': teamMembers.map((e) => e.baseToJson()).toList(),
      // تأكد أن الميزات التي يتم اختيارها من قبل المستخدم في التطبيق
      // يتم تعيين selected = true لها في صفحة "ContactEstimationPage"
      'features': features.map((e) => e.baseToJson()).toList(),
    });
    return map;
  }
}

class TeamMembers extends MyConstructors {
  @override
  String get tableName => 'team_members';

  ProgrammerConstractor programmer;
  bool cancelled = false; // لإدارة حالة العضو في الفريق (مضاف، ملغي، إلخ)
  List<note> notsMemper = [];
  List<ServicesConstractors> features;
  // قائمة لتخزين الملاحظات المتعلقة بالعضو في الفريق
  TeamMembers({required this.programmer, int? id, DateTime? date, required this.features, required this.notsMemper}) : super(id: id, date: date);

  @override
  factory TeamMembers.fromJson(Map<String, dynamic> json) {
    return TeamMembers(
      programmer: ProgrammerConstractor.fromJson(json['programmer'] as Map<String, dynamic>),
      features: (json['features'] as List<dynamic>?)?.map((e) => ServicesConstractors.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      notsMemper: (json['notsMemper'] as List<dynamic>?)?.map((e) => note.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    )..cancelled = json['cancelled'] ?? false; // استلام حالة العضو من JSON
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({'programmer': programmer.baseToJson(), 'cancelled': cancelled, 'features': features.map((e) => e.baseToJson()).toList(), 'notsMemper': notsMemper.map((e) => e.baseToJson()).toList()});
    return map;
  }
}

class note extends MyConstructors {
  @override
  String get tableName => 'notes';
  String name = "note"; // اسم الحقل في قاعدة البيانات

  String content;
  int sinderId;
  int reciverId; // معرف المبرمج الذي أرسل الملاحظة
  note({required this.content, int? id, DateTime? date, required this.name, required this.sinderId, required this.reciverId}) : super(id: id, date: date);

  @override
  factory note.fromJson(Map<String, dynamic> json) {
    return note(content: json['content'] ?? '', id: json['id'], date: json['date'] != null ? DateTime.parse(json['date']) : null, name: json['name'] ?? '', sinderId: json['sinderId'] ?? 0, reciverId: json['reciverId'] ?? 0);
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({'content': content, 'name': name, 'sinderId': sinderId, 'reciverId': reciverId});
    return map;
  }
}
