// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'template_model.dart';
//
// // **************************************************************************
// // TypeAdapterGenerator
// // **************************************************************************
//
// class TemplateModelAdapter extends TypeAdapter<TemplateModel> {
//   @override
//   final int typeId = 0;
//
//   @override
//   TemplateModel read(BinaryReader reader) {
//     final numOfFields = reader.readByte();
//     final fields = <int, dynamic>{
//       for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
//     };
//     return TemplateModel(
//       id: fields[0] as String?,
//       userId: fields[1] as String?,
//       name: fields[2] as String?,
//       description: fields[3] as String?,
//       createdAt: fields[4] as DateTime?,
//     );
//   }
//
//   @override
//   void write(BinaryWriter writer, TemplateModel obj) {
//     writer
//       ..writeByte(5)
//       ..writeByte(0)
//       ..write(obj.id)
//       ..writeByte(1)
//       ..write(obj.userId)
//       ..writeByte(2)
//       ..write(obj.name)
//       ..writeByte(3)
//       ..write(obj.description)
//       ..writeByte(4)
//       ..write(obj.createdAt);
//   }
//
//   @override
//   int get hashCode => typeId.hashCode;
//
//   @override
//   bool operator ==(Object other) =>
//       identical(this, other) ||
//       other is TemplateModelAdapter &&
//           runtimeType == other.runtimeType &&
//           typeId == other.typeId;
// }
