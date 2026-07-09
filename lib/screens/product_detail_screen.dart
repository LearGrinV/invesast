import 'dart:io';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _db = DatabaseService();
  Product? _product;
  String? _classificationName;
  String? _locationName;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  void _loadProduct() {
    final p = _db.getProductById(widget.productId);
    setState(() {
      _product = p;
      _classificationName = p?.classificationId != null
          ? _db.getClassification(p!.classificationId!)?.name
          : null;
      _locationName = p?.storageLocationId != null
          ? _db.getLocation(p!.storageLocationId!)?.name
          : null;
    });
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
            '¿Estás seguro de eliminar "${_product?.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true && _product != null) {
      await _db.deleteProduct(_product!.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Producto')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final product = _product!;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductFormScreen(
                      product: product),
                ),
              );
              _loadProduct();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: Color(0xFF5C2020)),
            onPressed: _deleteProduct,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Foto
          if (product.photoPath != null)
            _buildPhotoSection(product.photoPath!),

          // Estado de completitud
          if (!product.isComplete)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.lightRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.lightRed, width: 0.5),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 20, color: Color(0xFF5C2020)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Producto incompleto: faltan clasificación o lugar de almacenamiento',
                      style: TextStyle(
                        color: Color(0xFF5C2020),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Campos
          _buildInfoField(
            icon: Icons.label_outline,
            label: 'Nombre',
            value: product.name,
          ),
          _buildInfoField(
            icon: Icons.description_outlined,
            label: 'Descripción',
            value: product.description,
          ),
          _buildInfoField(
            icon: Icons.qr_code,
            label: 'Núm. Serie Empresarial',
            value: product.enterpriseSerialNumber,
          ),
          if (product.productSerialNumber != null &&
              product.productSerialNumber!.isNotEmpty)
            _buildInfoField(
              icon: Icons.tag_outlined,
              label: 'Núm. Serie del Producto',
              value: product.productSerialNumber!,
            ),
          _buildInfoField(
            icon: Icons.category_outlined,
            label: 'Clasificación',
            value: _classificationName ?? '—',
          ),
          _buildInfoField(
            icon: Icons.location_on_outlined,
            label: 'Lugar de almacenamiento',
            value: _locationName ?? '—',
          ),
          _buildInfoField(
            icon: Icons.calendar_today,
            label: 'Creado',
            value: _formatDate(product.createdAt),
          ),
          _buildInfoField(
            icon: Icons.update,
            label: 'Actualizado',
            value: _formatDate(product.updatedAt),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection(String photoPath) {
    return Container(
      width: double.infinity,
      height: 220,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: AppColors.lightBrown, width: 0.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.file(
          File(photoPath),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: AppColors.beige,
            child: const Center(
              child: Icon(Icons.broken_image_outlined,
                  size: 48, color: AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoField({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF1A3A1A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
