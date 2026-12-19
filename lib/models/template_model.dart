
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

/// for hive

// import 'package:hive/hive.dart';
//
// part 'template_model.g.dart';
//
// @HiveType(typeId: 0) // Unique typeId for each model
// class TemplateModel {
//   @HiveField(0)
//   final String? id;
//
//   @HiveField(1)
//   final String? userId;
//
//   @HiveField(2)
//   final String? name;
//
//   @HiveField(3)
//   final String? description;
//
//   @HiveField(4)
//   final DateTime? createdAt;
//
//   TemplateModel({
//     this.id,
//     this.userId,
//     this.name,
//     this.description,
//     this.createdAt,
//   });
//
//   factory TemplateModel.fromJson(Map<String, dynamic> json) => TemplateModel(
//     id: json["id"],
//     userId: json["userId"],
//     name: json["name"],
//     description: json["description"],
//     createdAt: json["created_at"] == null
//         ? null
//         : DateTime.parse(json["created_at"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "userId": userId,
//     "name": name,
//     "description": description,
//     "created_at": createdAt?.toIso8601String(),
//   };
// }