import 'package:dozzax/constructor/servicesConstractor.dart';
import 'package:dozzax/constructor/myConstructors.dart';

class RequestConstructor extends MyConstructors {
  // لا داعي لإعادة تعريف id و date و updated هنا لأنها موروثة

  @override
  String tableName = 'requistclint';
  String name;
  String phone;
  
  String projectType;
  String details;
  List<ServicesConstractors> features;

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
              ?.map((e) => ServicesConstractors.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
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
      // تأكد أن الميزات التي يتم اختيارها من قبل المستخدم في التطبيق 
      // يتم تعيين selected = true لها في صفحة "ContactEstimationPage"
      'features': features
          .where((f) => f.selected) 
          .map((f) => f.baseToJson())
          .toList(),
    });
    return map;
  }
}
