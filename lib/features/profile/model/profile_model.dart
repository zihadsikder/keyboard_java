// To parse this JSON data, do
//
//     final getMyProfile = getMyProfileFromJson(jsonString);

import 'dart:convert';

GetMyProfile getMyProfileFromJson(String str) => GetMyProfile.fromJson(json.decode(str));

String getMyProfileToJson(GetMyProfile data) => json.encode(data.toJson());

class GetMyProfile {
  final bool? success;
  final int? statusCode;
  final String? message;
  final Data? data;

  GetMyProfile({
    this.success,
    this.statusCode,
    this.message,
    this.data,
  });

  factory GetMyProfile.fromJson(Map<String, dynamic> json) => GetMyProfile(
    success: json["success"],
    statusCode: json["statusCode"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "statusCode": statusCode,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? dateOfBirth;
  final String? gender;
  final String? accessToken;

  Data({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.accessToken,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    phone: json["phone"],
    dateOfBirth: json["dateOfBirth"],
    gender: json["gender"],
    accessToken: json["accessToken"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phone": phone,
    "dateOfBirth": dateOfBirth,
    "gender": gender,
    "accessToken": accessToken,
  };
}
