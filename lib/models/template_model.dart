class TemplateModel {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;

  TemplateModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  // Convert from JSON
  factory TemplateModel.fromJson(Map<String, dynamic> json) {
    return TemplateModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
