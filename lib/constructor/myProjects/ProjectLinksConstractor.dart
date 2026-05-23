class ProjectLinksConstractor {
  String? macOS;
  String? windows;
  String? iOS;
  String? android, tester;
  bool isTester = false;
  String? web;

  ProjectLinksConstractor({this.macOS, this.windows, this.iOS, this.android, this.web, this.tester, this.isTester = false});

  factory ProjectLinksConstractor.fromJson(Map<String, dynamic> json) {
    return ProjectLinksConstractor(macOS: json['macos_link'], windows: json['windows_link'], iOS: json['ios_link'], android: json['android_link'], web: json['web_link'], tester: json['tester_link'], isTester: json['is_tester'] ?? false);
  }

  Map<String, dynamic> baseToJson() {
    final map = <String, dynamic>{};
    map.addAll({'macos_link': macOS, 'windows_link': windows, 'ios_link': iOS, 'android_link': android, 'web_link': web, 'tester_link': tester, 'is_tester': isTester});
    return map;
  }
}
