
import 'package:dozzax/constructor/myConstructors.dart';

class PricingPlanConstractor extends MyConstructors {
  @override
  String tableName = 'pricing_plans';

  String planName;
  String price;
  String subtitle;
  List<String> includedFeatures; // قائمة نصية للميزات المضمنة في الخطة
  bool isFeatured;

  PricingPlanConstractor({
    int? id, 
    DateTime? date,
    required this.planName,
    required this.price,
    required this.subtitle,
    this.includedFeatures = const [],
    this.isFeatured = false,
  }) : super(id: id, date: date);

  factory PricingPlanConstractor.fromJson(Map<String, dynamic> json) {
    return PricingPlanConstractor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      planName: json['plan_name'] ?? '',
      price: json['price']?.toString() ?? '0',
      subtitle: json['subtitle'] ?? '',
      // تحويل مصفوفة النصوص من قاعدة البيانات
      includedFeatures: List<String>.from(json['included_features'] ?? []),
      isFeatured: json['is_featured'] ?? false,
    )..updated = true;
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'plan_name': planName,
      'price': price,
      'subtitle': subtitle,
      'included_features': includedFeatures,
      'is_featured': isFeatured,
    });
    return map;
  }
}