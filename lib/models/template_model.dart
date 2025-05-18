// class TemplateModel {
//   final String id;
//   final String name;
//   final String description;
//   final DateTime createdAt;
//
//   TemplateModel({
//     required this.id,
//     required this.name,
//     required this.description,
//     required this.createdAt,
//   });
//
//   // Convert from JSON
//   factory TemplateModel.fromJson(Map<String, dynamic> json) {
//     return TemplateModel(
//       id: json['id'],
//       name: json['name'],
//       description: json['description'],
//       createdAt: DateTime.parse(json['created_at']),
//     );
//   }
//
//   // Convert to JSON
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'description': description,
//       'created_at': createdAt.toIso8601String(),
//     };
//   }
// }
// class TemplateModel {
//   final String? id;
//   final String? userId;
//   final String? name;
//   final String? text;
//   final DateTime? createdAt;
//   final DateTime? updatedAt;
//
//   TemplateModel({
//     this.id,
//     this.userId,
//     this.name,
//     this.text,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory TemplateModel.fromJson(Map<String, dynamic> json) => TemplateModel(
//     id: json["id"],
//     userId: json["userId"],
//     name: json["name"],
//     text: json["text"],
//     createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
//     updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "userId": userId,
//     "name": name,
//     "text": text,
//     "createdAt": createdAt?.toIso8601String(),
//     "updatedAt": updatedAt?.toIso8601String(),
//   };
// }
class TemplateModel {
  final String? id;
  final String? userId;
  final String? name;
  final String? description;
  final DateTime? createdAt;

  TemplateModel({
    this.id,
    this.userId,
    this.name,
    this.description,
    this.createdAt,
  });

  factory TemplateModel.fromJson(Map<String, dynamic> json) => TemplateModel(
    id: json["id"],
    userId: json["userId"],
    name: json["name"],
    description: json["description"],
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "userId": userId,
    "name": name,
    "description": description,
    "created_at": createdAt?.toIso8601String(),
  };
}