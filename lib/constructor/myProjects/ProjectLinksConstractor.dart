

import 'package:dozzax/constructor/myConstructors.dart';

class ProjectLinksConstractor extends MyConstructors {
  @override
  String get tableName => 'project_links';

  String? macOS;
  String? windows;
  String? iOS;
  String? android;
  String? web;

  ProjectLinksConstractor({
    int? id,
    DateTime? date,
    this.macOS,
    this.windows,
    this.iOS,
    this.android,
    this.web,
  }) : super(id: id, date: date);

  factory ProjectLinksConstractor.fromJson(Map<String, dynamic> json) {
    return ProjectLinksConstractor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      macOS: json['macos_link'],
      windows: json['windows_link'],
      iOS: json['ios_link'],
      android: json['android_link'],
      web: json['web_link'],
    )..updated = true;
  }

  @override
  Map<String, dynamic> baseToJson() {
    final map = super.baseToJson();
    map.addAll({
      'macos_link': macOS,
      'windows_link': windows,
      'ios_link': iOS,
      'android_link': android,
      'web_link': web,
    });
    return map;
  }
}