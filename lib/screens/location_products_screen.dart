import 'dart:io';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class LocationProductsScreen extends StatefulWidget {
  final String locationId;

  const LocationProductsScreen({super.key, required this.locationId});

  @override
  State<LocationProductsScreen> createState() =>
      _LocationProductsScreenState();
}

class _LocationProductsScreenState extends State<LocationProductsScreen> {
  final _db = DatabaseService();
  List<Product> _products = [];
  String _sortBy = 'name'; // 'name' or 'classification'

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    setState(() {
      _products = _db.getProductsByLocation(widget.locationId);
      _sortProducts();
    });
  }

  void _sortProducts() {
    if (_sortBy == 'classification') {
      _products.sort((a, b) {
        final aClass = a.classificationId != null
            ? _db.getClassification(a.classificationId!)?.name ?? ''
            : '';
        final bClass = b.classificationId != null
            ? _db.getClassification(b.classificationId!)?.name ?? ''
            : '';
        final cmp = aClass.compareTo(bClass);
        if (cmp != 0) return cmp;
        return a.name.compareTo(b.name);
      });
    } else {
      _products.sort((a, b) => a.name.compareTo(b.name));
    }
  }

  String _getClassificationName(Product product) {
    if (product.classificationId == null) return 'Sin clasificación';
    return _db.getClassification(product.classificationId!)?.name ??
        'Sin clasificación';
  }

  @override
  Widget build(BuildContext context) {
    final location = _db.getLocation(widget.locationId);
    final locationName = location?.name ?? 'Ubicación';

    return Scaffold(
      appBar: AppBar(
        title: Text(locationName),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
                _sortProducts();
              });
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'name',
                child: Row(
                  children: [
                    if (_sortBy == 'name')
                      const Icon(Icons.check, size: 18)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Ordenar por nombre'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'classification',
                child: Row(
                  children: [
                    if (_sortBy == 'classification')
                      const Icon(Icons.check, size: 18)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    const Text('Ordenar por clasificación'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 64,
                      color: AppColors.textSecondary
                          .withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay productos en este lugar',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: () async => _loadProducts(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  final classificationName =
                      _getClassificationName(product);
                  return _buildProductCard(
                      product, classificationName);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'addProduct',
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductFormScreen(
                preSelectedLocationId: widget.locationId,
              ),
            ),
          );
          _loadProducts();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildProductCard(
      Product product, String classificationName) {
    final isComplete = product.isComplete;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: isComplete ? null : AppColors.lightRed.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ProductDetailScreen(productId: product.id),
            ),
          ).then((_) => _loadProducts());
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Photo/icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isComplete
                      ? AppColors.lightGreen.withValues(alpha: 0.25)
                      : AppColors.lightRed.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: product.photoPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(product.photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              _buildProductIcon(isComplete),
                        ),
                      )
                    : _buildProductIcon(isComplete),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.enterpriseSerialNumber,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.category_outlined,
                            size: 13,
                            color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            classificationName,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isComplete)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.lightRed,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Incompleto',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF5C2020),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right,
                  color: AppColors.lightBrown, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductIcon(bool isComplete) {
    return Icon(
      Icons.inventory_2_outlined,
      color: isComplete
          ? const Color(0xFF1A3A1A)
          : const Color(0xFF5C2020),
    );
  }
}
