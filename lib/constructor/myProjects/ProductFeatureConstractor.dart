import 'package:dozzax/constructor/myConstructors.dart';
import 'package:flutter/material.dart';

class ProductFeatureConstractor extends MyConstructors {
  @override
  String tableName = 'product_features';

  String title;
  String description;
  String iconName; // سنخزن اسم الأيقونة كنص (String) لاستدعائها ديناميكياً

  ProductFeatureConstractor({
    int? id,
    DateTime? date,
    required this.title,
    required this.description,
    required this.iconName,
  }) : super(id: id, date: date);

  factory ProductFeatureConstractor.fromJson(Map<String, dynamic> json) {
    return ProductFeatureConstractor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      iconName: json['icon_name'] ?? 'help_outline',
    )..updated = true;
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'title': title,
      'description': description,
      'icon_name': iconName,
    });
    return map;
  }
}