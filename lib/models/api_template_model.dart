// // To parse this JSON data, do
// //
// //     final templateModel = templateModelFromJson(jsonString);
//
// import 'dart:convert';
//
// ApiTemplateModel templateModelFromJson(String str) => ApiTemplateModel.fromJson(json.decode(str));
//
// String templateModelToJson(ApiTemplateModel data) => json.encode(data.toJson());
//
// class ApiTemplateModel {
//   final bool? success;
//   final int? statusCode;
//   final String? message;
//   final List<Datum>? data;
//
//   ApiTemplateModel({
//     this.success,
//     this.statusCode,
//     this.message,
//     this.data,
//   });
//
//   factory ApiTemplateModel.fromJson(Map<String, dynamic> json) => ApiTemplateModel(
//     success: json["success"],
//     statusCode: json["statusCode"],
//     message: json["message"],
//     data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "success": success,
//     "statusCode": statusCode,
//     "message": message,
//     "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
//   };
// }
//
// class Datum {
//   final String? id;
//   final String? userId;
//   final String? name;
//   final String? text;
//   final DateTime? createdAt;
//   final DateTime? updatedAt;
//
//   Datum({
//     this.id,
//     this.userId,
//     this.name,
//     this.text,
//     this.createdAt,
//     this.updatedAt,
//   });
//
//   factory Datum.fromJson(Map<String, dynamic> json) => Datum(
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
