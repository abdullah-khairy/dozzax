import 'package:dozzax/constructor/RoadmapConstructor.dart';
import 'package:dozzax/constructor/myConstructors.dart';
import 'package:dozzax/constructor/requestConstructor.dart';

class ServicesConstractors extends MyConstructors {
  @override
  String tableName = 'featureprices';

  String featureName;
  int price, days, idProgrammer; // تم تصحيح الاسم وإضافته للعملية البرمجية
  List<TeamMembers> teamMembers; // قائمة لتخزين معرفات الخطوات في خارطة الطريق
  bool selected, don;

  List<RoadmapConstructor> roadmaps = []; // قائمة لربط الخدمات بالخطوات في خارطة الطريق

  ServicesConstractors({
    int? id,
    DateTime? date,
    this.don = false,
    required this.featureName,
    required this.price,
    this.days = 0, // إضافته هنا
    this.selected = false,
    this.teamMembers = const [], // تهيئة القائمة بشكل افتراضي
    this.idProgrammer = 0, // تهيئة معرف المبرمج بشكل افتراضي
    this.roadmaps = const [], // تهيئة القائمة بشكل افتراضي
  }) : super(id: id, date: date);

  factory ServicesConstractors.fromJson(Map<String, dynamic> json) {
    return ServicesConstractors(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      featureName: json['feature_name'] ?? '',
      price: json['price'] ?? 0,
      days: json['days'] ?? 0, // استلامه من JSON
      teamMembers: (json['team_members'] as List<dynamic>?)?.map((e) => TeamMembers.fromJson(e)).toList() ?? [], // Initialize the teamMembers list
      idProgrammer: json['id_programmer'] ?? 0, // Initialize the idProgrammer
      roadmaps: (json['roadmaps'] as List<dynamic>?)?.map((e) => RoadmapConstructor.fromJson(e)).toList() ?? [], // Initialize the roadmaps list
      selected: json['selected'] ?? false, // Initialize the selected value
      don: json['don'] ?? false,
    )..updated = true;
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'feature_name': featureName,
      'price': price,
      'days': days, // إرساله لقاعدة البيانات
      'roadmaps': roadmaps.map((e) => e.baseToJson()).toList(), // إرسال قائمة الخطوات في خارطة الطريق
      'don': don, // إرسال قيمة don لقاعدة البيانات
      'selected': selected, // إرسال قيمة selected لقاعدة البيانات
    });
    return map;
  }
}
