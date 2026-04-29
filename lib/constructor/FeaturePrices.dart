import 'package:dozzax/constructor/myConstructors.dart';

class FeaturePrices extends MyConstructors { 
  @override
  String tableName = 'featureprices';

  String featureName;
  int price;
  int days; // تم تصحيح الاسم وإضافته للعملية البرمجية
  bool selected;

  FeaturePrices({
    int? id,
    DateTime? date,
    required this.featureName,
    required this.price,
    this.days = 0, // إضافته هنا
    this.selected = false,
  }) : super(id: id, date: date);

  factory FeaturePrices.fromJson(Map<String, dynamic> json) {
    return FeaturePrices(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      featureName: json['feature_name'] ?? '',
      price: json['price'] ?? 0,
      days: json['days'] ?? 0, // استلامه من JSON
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
    });
    return map;
  }
}