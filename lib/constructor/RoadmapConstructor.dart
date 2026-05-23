class RoadmapConstructor {
  String tableName = 'project_roadmaps';

  int stepOrder;
  String titleAr;
  String descriptionAr;
  String iconName;
  bool isMandatory, selected;

  RoadmapConstructor({int? id, DateTime? date, required this.stepOrder, required this.titleAr, required this.descriptionAr, this.selected = false, this.iconName = 'work_outline', this.isMandatory = true});

  factory RoadmapConstructor.fromJson(Map<String, dynamic> json) {
    return RoadmapConstructor(
      id: json['id'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      stepOrder: json['step_order'] ?? 1,
      titleAr: json['title_ar'] ?? '',
      descriptionAr: json['description_ar'] ?? '',
      iconName: json['icon_name'] ?? 'work_outline',
      isMandatory: json['is_mandatory'] ?? true,
      selected: json['selected'] ?? false,
    );
  }

  Map<String, dynamic> baseToJson() {
    final map = ({'step_order': stepOrder, 'title_ar': titleAr, 'description_ar': descriptionAr, 'icon_name': iconName, 'is_mandatory': isMandatory, 'selected': selected});
    return map;
  }
}
