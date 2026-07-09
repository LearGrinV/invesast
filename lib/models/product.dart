import 'package:hive/hive.dart';

class Product extends HiveObject {
  final String id;
  final String name;
  final String description;
  final String enterpriseSerialNumber;
  final String? productSerialNumber;
  final String? classificationId;
  final String? storageLocationId;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.enterpriseSerialNumber,
    this.productSerialNumber,
    this.classificationId,
    this.storageLocationId,
    this.photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isComplete =>
      enterpriseSerialNumber.isNotEmpty &&
      classificationId != null &&
      storageLocationId != null;

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? enterpriseSerialNumber,
    String? productSerialNumber,
    String? classificationId,
    String? storageLocationId,
    String? photoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      enterpriseSerialNumber:
          enterpriseSerialNumber ?? this.enterpriseSerialNumber,
      productSerialNumber:
          productSerialNumber ?? this.productSerialNumber,
      classificationId: classificationId ?? this.classificationId,
      storageLocationId:
          storageLocationId ?? this.storageLocationId,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'enterpriseSerialNumber': enterpriseSerialNumber,
        'productSerialNumber': productSerialNumber,
        'classificationId': classificationId,
        'storageLocationId': storageLocationId,
        'photoPath': photoPath,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        enterpriseSerialNumber:
            json['enterpriseSerialNumber'] as String,
        productSerialNumber:
            json['productSerialNumber'] as String?,
        classificationId: json['classificationId'] as String?,
        storageLocationId: json['storageLocationId'] as String?,
        photoPath: json['photoPath'] as String?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : null,
      );

  @override
  String toString() => name;
}

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 2;

  @override
  Product read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numFields; i++) {
      final key = reader.readByte();
      final value = reader.read();
      fields[key] = value;
    }
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      enterpriseSerialNumber: fields[3] as String,
      productSerialNumber:
          (fields[4] as String?)?.isEmpty == true ? null : fields[4] as String?,
      classificationId:
          (fields[5] as String?)?.isEmpty == true ? null : fields[5] as String?,
      storageLocationId:
          (fields[6] as String?)?.isEmpty == true ? null : fields[6] as String?,
      photoPath:
          (fields[7] as String?)?.isEmpty == true ? null : fields[7] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[8] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer.writeByte(10);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
    writer.writeByte(2);
    writer.write(obj.description);
    writer.writeByte(3);
    writer.write(obj.enterpriseSerialNumber);
    writer.writeByte(4);
    writer.write(obj.productSerialNumber ?? '');
    writer.writeByte(5);
    writer.write(obj.classificationId ?? '');
    writer.writeByte(6);
    writer.write(obj.storageLocationId ?? '');
    writer.writeByte(7);
    writer.write(obj.photoPath ?? '');
    writer.writeByte(8);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeByte(9);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
