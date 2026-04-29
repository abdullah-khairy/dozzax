import 'package:dozzax/constructor/myConstructors.dart';
import 'package:dozzax/constructor/myProjects/PricingPlanConstractor.dart';
import 'package:dozzax/constructor/myProjects/ProductFeatureConstractor.dart';
import 'package:dozzax/constructor/myProjects/ProjectLinksConstractor.dart';


class AmoProductConstractor extends MyConstructors {
  @override
  String tableName = 'amo_products';

  String title;
  String description;
  String imageUrl;
  
  // تحديث الأنواع لتكون كائنات بدلاً من Maps
  List<PricingPlanConstractor> pricingPlans; 
  List<ProductFeatureConstractor> features;
 ProjectLinksConstractor? projectLinks ;


  AmoProductConstractor({
    int? id,
    DateTime? date,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.pricingPlans = const [],
    this.features = const [],
    this.projectLinks,
  }) : super(id: id, date: date);

  // تحويل البيانات من JSON
  factory AmoProductConstractor.fromJson(Map<String, dynamic> json) {
    return AmoProductConstractor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'] ?? '',
      
      // معالجة البيانات القادمة من جداول مرتبطة أو JSONB
      pricingPlans: (json['pricing_plans'] as List<dynamic>?)
              ?.map((e) => PricingPlanConstractor.fromJson(e as Map<String, dynamic>))
              .toList() ?? [],
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => ProductFeatureConstractor.fromJson(e as Map<String, dynamic>))
              .toList() ?? [],
      projectLinks: json['project_links'] != null
          ? ProjectLinksConstractor.fromJson(json['project_links'] as Map<String, dynamic>)
          : null,
    )..updated = true;
  }

  // تحويل الكائن إلى Map لإرساله إلى Supabase
  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'title': title,
      'description': description,
      'image_url': imageUrl,
      
      // تحويل الكائنات الداخلية إلى JSON عند الحفظ
      'pricing_plans': pricingPlans.map((e) => e.baseToJson()).toList(),
      'features': features.map((e) => e.baseToJson()).toList(),
      'project_links': projectLinks?.baseToJson(),
    });
    return map;
  }
}