import 'package:dozzax/constructor/RoadmapConstructor.dart';
import 'package:dozzax/constructor/myConstructors.dart';

class ServicesConstractors extends MyConstructors { 
  @override
  String tableName = 'featureprices';

  String featureName;
  int price;
  int days; // تم تصحيح الاسم وإضافته للعملية البرمجية
  bool selected;

  List<RoadmapConstructor> roadmaps = []; // قائمة لربط الخدمات بالخطوات في خارطة الطريق

  ServicesConstractors({
    int? id,
    DateTime? date,
    required this.featureName,
    required this.price,
    this.days = 0, // إضافته هنا
    this.selected = false,
    this.roadmaps = const [], // تهيئة القائمة بشكل افتراضي
  }) : super(id: id, date: date);

  factory ServicesConstractors.fromJson(Map<String, dynamic> json) {
    return ServicesConstractors(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      featureName: json['feature_name'] ?? '',
      price: json['price'] ?? 0,
      days: json['days'] ?? 0, // استلامه من JSON
      roadmaps: (json['roadmaps'] as List<dynamic>?)?.map((e) => RoadmapConstructor.fromJson(e)).toList() ?? [], // Initialize the roadmaps list
      selected:  false,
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
    });
    return map;
  }
}