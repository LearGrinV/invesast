import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/classification.dart';
import '../models/storage_location.dart';
import '../models/product.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  late Box<String> _classBox;
  late Box<String> _locationBox;
  late Box<String> _productBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    // Sin adapters personalizados - almacenamos JSON en Box<String>
    final instance = DatabaseService();
    instance._classBox = await Hive.openBox<String>('classifications');
    instance._locationBox = await Hive.openBox<String>('storage_locations');
    instance._productBox = await Hive.openBox<String>('products');
  }

  // ==================== HELPERS DE SERIALIZACIÓN ====================

  List<Classification> _allClassifications() =>
      _classBox.values.map((json) => Classification.fromJson(jsonDecode(json))).toList();

  Classification? _classificationById(String id) {
    final raw = _classBox.get(id);
    return raw != null ? Classification.fromJson(jsonDecode(raw)) : null;
  }

  List<StorageLocation> _allLocations() =>
      _locationBox.values.map((json) => StorageLocation.fromJson(jsonDecode(json))).toList();

  StorageLocation? _locationById(String id) {
    final raw = _locationBox.get(id);
    return raw != null ? StorageLocation.fromJson(jsonDecode(raw)) : null;
  }

  List<Product> _allProducts() =>
      _productBox.values.map((json) => Product.fromJson(jsonDecode(json))).toList();

  Product? _productById(String id) {
    final raw = _productBox.get(id);
    return raw != null ? Product.fromJson(jsonDecode(raw)) : null;
  }

  // ==================== CLASSIFICATIONS ====================

  List<Classification> getAllClassifications() => _allClassifications();

  Classification? getClassification(String id) => _classificationById(id);

  Classification createClassification(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw Exception('El nombre no puede estar vacío');

    final existing = _allClassifications().where(
      (c) => c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (existing.isNotEmpty) return existing.first;

    final id = const Uuid().v4();
    final classification = Classification(id: id, name: trimmed);
    _classBox.put(id, jsonEncode(classification.toJson()));
    return classification;
  }

  void deleteClassification(String id) => _classBox.delete(id);

  // ==================== STORAGE LOCATIONS ====================

  List<StorageLocation> getAllLocations() => _allLocations();

  StorageLocation? getLocation(String id) => _locationById(id);

  StorageLocation createLocation(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw Exception('El nombre no puede estar vacío');

    final existing = _allLocations().where(
      (l) => l.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (existing.isNotEmpty) return existing.first;

    final id = const Uuid().v4();
    final location = StorageLocation(id: id, name: trimmed);
    _locationBox.put(id, jsonEncode(location.toJson()));
    return location;
  }

  void deleteLocation(String id) => _locationBox.delete(id);

  // ==================== PRODUCTS ====================

  List<Product> getAllProducts() => _allProducts();

  List<Product> getIncompleteProducts() =>
      _allProducts().where((p) => !p.isComplete).toList();

  List<Product> getProductsByLocation(String locationId) =>
      _allProducts().where((p) => p.storageLocationId == locationId).toList();

  List<Product> getProductsByClassification(String classificationId) =>
      _allProducts().where((p) => p.classificationId == classificationId).toList();

  Product? getProductById(String id) => _productById(id);

  Product? getProductByEnterpriseSerial(String serial) {
    try {
      return _allProducts().firstWhere(
        (p) => p.enterpriseSerialNumber.toLowerCase() == serial.trim().toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<Product> saveProduct({
    required String name,
    required String description,
    required String enterpriseSerialNumber,
    String? productSerialNumber,
    String? classificationId,
    String? storageLocationId,
    String? photoPath,
    String? existingId,
  }) async {
    final now = DateTime.now();

    if (existingId != null) {
      final existing = _productById(existingId);
      if (existing == null) throw Exception('Producto no encontrado');

      final updated = existing.copyWith(
        name: name,
        description: description,
        enterpriseSerialNumber: enterpriseSerialNumber,
        productSerialNumber: productSerialNumber,
        classificationId: classificationId,
        storageLocationId: storageLocationId,
        photoPath: photoPath,
        updatedAt: now,
      );
      await _productBox.put(existingId, jsonEncode(updated.toJson()));
      return updated;
    } else {
      final id = const Uuid().v4();
      final product = Product(
        id: id,
        name: name,
        description: description,
        enterpriseSerialNumber: enterpriseSerialNumber,
        productSerialNumber: productSerialNumber,
        classificationId: classificationId,
        storageLocationId: storageLocationId,
        photoPath: photoPath,
      );
      await _productBox.put(id, jsonEncode(product.toJson()));
      return product;
    }
  }

  Future<void> deleteProduct(String id) => _productBox.delete(id);

  // ==================== SEARCH ====================

  List<Product> searchProducts(String query) {
    final q = query.toLowerCase();
    return _allProducts().where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.enterpriseSerialNumber.toLowerCase().contains(q) ||
          (p.productSerialNumber?.toLowerCase().contains(q) ?? false) ||
          p.description.toLowerCase().contains(q);
    }).toList();
  }

  List<Product> searchByClassification(String query) {
    final q = query.toLowerCase();
    final matchingClassIds = _allClassifications()
        .where((c) => c.name.toLowerCase().contains(q))
        .map((c) => c.id)
        .toList();

    return _allProducts()
        .where((p) =>
            p.classificationId != null &&
            matchingClassIds.contains(p.classificationId))
        .toList();
  }

  List<Product> globalSearch(String query) {
    final productResults = searchProducts(query);
    final classificationResults = searchByClassification(query);

    final seen = <String>{};
    return [...productResults, ...classificationResults].where((p) {
      if (seen.contains(p.id)) return false;
      seen.add(p.id);
      return true;
    }).toList();
  }
}
