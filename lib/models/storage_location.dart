import 'package:hive/hive.dart';

class StorageLocation extends HiveObject {
  final String id;
  final String name;

  StorageLocation({
    required this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  factory StorageLocation.fromJson(Map<String, dynamic> json) =>
      StorageLocation(
        id: json['id'] as String,
        name: json['name'] as String,
      );

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StorageLocation &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class StorageLocationAdapter extends TypeAdapter<StorageLocation> {
  @override
  final int typeId = 1;

  @override
  StorageLocation read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return StorageLocation(
      id: fields[0] as String,
      name: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StorageLocation obj) {
    writer.writeByte(2);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
  }
}
