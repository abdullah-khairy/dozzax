import 'package:dozzax/constructor/FeaturePrices.dart';
import 'package:dozzax/constructor/myConstructors.dart';

class RequestConstructor extends MyConstructors {
  // لا داعي لإعادة تعريف id و date و updated هنا لأنها موروثة

  @override
  String tableName = 'requistclint';
  String name;
  String phone;
  
  String projectType;
  String details;
  List<FeaturePrices> features;

  RequestConstructor({
    int? id,
    DateTime? date,
    required this.name,
    required this.phone,
    required this.projectType,
    required this.details,
    this.features = const [],
  }) : super(id: id, date: date);

  factory RequestConstructor.fromJson(Map<String, dynamic> json) {
    return RequestConstructor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      name: json['customerName'] ?? '',
      phone: json['customerPhone'] ?? '',
      projectType: json['projectType'] ?? '',
      details: json['projectDetails'] ?? '',
      features:
          (json['features'] as List<dynamic>?)
              ?.map((e) => FeaturePrices.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    )..updated = true;
  }

  @override
  Map<String, dynamic> baseToJson() {
    // استدعاء baseToJson من الأب للحصول على id و date
    final map = super.baseToJson();
    map.addAll({
      'customerName': name,
      'customerPhone': phone,
      'projectType': projectType,
      'projectDetails': details,
      // تخزين الميزات كقائمة من الأسماء فقط (بدلاً من الكائنات الكاملة)
      'features': features
          .where((f) => f.selected) // فقط الميزات المختارة
          .map(
            (f) => {
              'id': f.id,
              'feature_name': f.featureName,
              'price': f.price,
              'days': f.days,
            },
          )
          .toList(),
    });
    return map;
  }
}
