import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import 'scanner_screen.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  final String? preSelectedLocationId;

  const ProductFormScreen({
    super.key,
    this.product,
    this.preSelectedLocationId,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _enterpriseSerialController = TextEditingController();
  final _productSerialController = TextEditingController();
  final _classificationController = TextEditingController();
  final _locationController = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _selectedClassificationId;
  String? _selectedLocationId;
  String? _photoPath;
  bool _isEditing = false;
  bool _showNoPhotoWarning = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _isEditing = true;
      final p = widget.product!;
      _nameController.text = p.name;
      _descriptionController.text = p.description;
      _enterpriseSerialController.text = p.enterpriseSerialNumber;
      _productSerialController.text = p.productSerialNumber ?? '';
      _selectedClassificationId = p.classificationId;
      _selectedLocationId = p.storageLocationId;
      _photoPath = p.photoPath;

      if (p.classificationId != null) {
        final classif =
            _db.getClassification(p.classificationId!);
        if (classif != null) {
          _classificationController.text = classif.name;
        }
      }
      if (p.storageLocationId != null) {
        final loc = _db.getLocation(p.storageLocationId!);
        if (loc != null) {
          _locationController.text = loc.name;
        }
      }
    } else if (widget.preSelectedLocationId != null) {
      _selectedLocationId = widget.preSelectedLocationId;
      final loc =
          _db.getLocation(widget.preSelectedLocationId!);
      if (loc != null) {
        _locationController.text = loc.name;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _enterpriseSerialController.dispose();
    _productSerialController.dispose();
    _classificationController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final xfile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xfile != null) {
      setState(() {
        _photoPath = xfile.path;
        _showNoPhotoWarning = false;
      });
    }
  }

  Future<void> _pickFromGallery() async {
    final xfile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (xfile != null) {
      setState(() {
        _photoPath = xfile.path;
        _showNoPhotoWarning = false;
      });
    }
  }

  void _removePhoto() {
    setState(() {
      _photoPath = null;
    });
  }

  Future<void> _openScanner() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );

    if (result != null && result.isNotEmpty) {
      // Check if product exists with this serial
      final existing =
          _db.getProductByEnterpriseSerial(result);
      if (existing != null) {
        // Auto-fill all data
        _nameController.text = existing.name;
        _descriptionController.text = existing.description;
        _enterpriseSerialController.text =
            existing.enterpriseSerialNumber;
        _productSerialController.text =
            existing.productSerialNumber ?? '';
        _selectedClassificationId = existing.classificationId;
        _selectedLocationId = existing.storageLocationId;
        _photoPath = existing.photoPath;

        if (existing.classificationId != null) {
          final classif =
              _db.getClassification(existing.classificationId!);
          if (classif != null) {
            _classificationController.text = classif.name;
          }
        }
        if (existing.storageLocationId != null) {
          final loc =
              _db.getLocation(existing.storageLocationId!);
          if (loc != null) {
            _locationController.text = loc.name;
          }
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  'Producto existente cargado: ${existing.name}'),
              backgroundColor: AppColors.lightGreen,
            ),
          );
        }
      } else {
        _enterpriseSerialController.text = result;
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Fotografía del producto',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Elegir de galería'),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
              if (_photoPath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: Colors.red),
                  title: const Text('Eliminar foto',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _removePhoto();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClassificationSelector() {
    final classifications = _db.getAllClassifications();
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Seleccionar clasificación'),
        children: [
          ...classifications.map(
            (c) => SimpleDialogOption(
              onPressed: () {
                setState(() {
                  _selectedClassificationId = c.id;
                  _classificationController.text = c.name;
                });
                Navigator.pop(ctx);
              },
              child: Text(c.name),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _classificationController,
              decoration: const InputDecoration(
                hintText: 'Nueva clasificación...',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  final newClass =
                      _db.createClassification(value.trim());
                  setState(() {
                    _selectedClassificationId = newClass.id;
                    _classificationController.text = newClass.name;
                  });
                  Navigator.pop(ctx);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationSelector() {
    final locations = _db.getAllLocations();
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Seleccionar lugar de almacenamiento'),
        children: [
          ...locations.map(
            (l) => SimpleDialogOption(
              onPressed: () {
                setState(() {
                  _selectedLocationId = l.id;
                  _locationController.text = l.name;
                });
                Navigator.pop(ctx);
              },
              child: Text(l.name),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'Nuevo lugar...',
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  final newLoc =
                      _db.createLocation(value.trim());
                  setState(() {
                    _selectedLocationId = newLoc.id;
                    _locationController.text = newLoc.name;
                  });
                  Navigator.pop(ctx);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Creación on-the-fly de clasificación si se escribió algo nuevo
    if (_classificationController.text.trim().isNotEmpty &&
        _selectedClassificationId == null) {
      final newClass =
          _db.createClassification(_classificationController.text.trim());
      _selectedClassificationId = newClass.id;
    }

    // Creación on-the-fly de lugar si se escribió algo nuevo
    if (_locationController.text.trim().isNotEmpty &&
        _selectedLocationId == null) {
      final newLoc =
          _db.createLocation(_locationController.text.trim());
      _selectedLocationId = newLoc.id;
    }

    // Aviso no bloqueante si no hay foto
    if (_photoPath == null) {
      setState(() => _showNoPhotoWarning = true);
    }

    try {
      await _db.saveProduct(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        enterpriseSerialNumber:
            _enterpriseSerialController.text.trim(),
        productSerialNumber:
            _productSerialController.text.trim().isNotEmpty
                ? _productSerialController.text.trim()
                : null,
        classificationId: _selectedClassificationId,
        storageLocationId: _selectedLocationId,
        photoPath: _photoPath,
        existingId: _isEditing ? widget.product!.id : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditing
                    ? 'Producto actualizado'
                    : 'Producto guardado',
                style:
                    const TextStyle(color: Color(0xFF1A3A1A))),
            backgroundColor: AppColors.lightGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.lightRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isComplete =
        _selectedClassificationId != null && _selectedLocationId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Producto' : 'Nuevo Producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Sección de foto
            _buildPhotoSection(),
            if (_showNoPhotoWarning)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.lightRed.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: AppColors.lightRed, width: 0.5),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 18, color: Color(0xFF5C2020)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No se ha añadido fotografía',
                        style: TextStyle(
                            color: Color(0xFF5C2020), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            // Nombre
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 14),

            // Descripción
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción *',
                prefixIcon: Icon(Icons.description_outlined),
              ),
              maxLines: 3,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Obligatorio' : null,
            ),
            const SizedBox(height: 14),

            // Número de Serie Empresarial (opcional)
            TextFormField(
              controller: _enterpriseSerialController,
              decoration: InputDecoration(
                labelText: 'Núm. Serie Empresarial',
                hintText: 'Opcional - puede escanearse',
                prefixIcon: const Icon(Icons.qr_code),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: _openScanner,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Número de Serie del Producto (opcional)
            TextFormField(
              controller: _productSerialController,
              decoration: const InputDecoration(
                labelText: 'Núm. Serie del Producto (opcional)',
                prefixIcon: Icon(Icons.tag_outlined),
              ),
            ),
            const SizedBox(height: 14),

            // Clasificación
            GestureDetector(
              onTap: _showClassificationSelector,
              child: AbsorbPointer(
                child: TextFormField(
                  controller: _classificationController,
                  decoration: InputDecoration(
                    labelText: 'Clasificación',
                    prefixIcon: const Icon(Icons.category_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_drop_down),
                      onPressed: _showClassificationSelector,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Lugar de Almacenamiento
            GestureDetector(
              onTap: _showLocationSelector,
              child: AbsorbPointer(
                child: TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: 'Lugar de almacenamiento',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_drop_down),
                      onPressed: _showLocationSelector,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Indicador de completitud
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isComplete
                    ? AppColors.lightGreen.withValues(alpha: 0.2)
                    : AppColors.lightRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isComplete ? AppColors.lightGreen : AppColors.lightRed,
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isComplete
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_rounded,
                    size: 20,
                    color: isComplete
                        ? const Color(0xFF1A3A1A)
                        : const Color(0xFF5C2020),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isComplete
                          ? 'Producto completo'
                          : 'Falta: serie empresarial, clasificación o lugar',
                      style: TextStyle(
                        fontSize: 13,
                        color: isComplete
                            ? const Color(0xFF1A3A1A)
                            : const Color(0xFF5C2020),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Botón guardar
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                  _isEditing ? 'Actualizar Producto' : 'Guardar Producto'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Container(
        width: double.infinity,
        height: 180,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.lightBrown,
            width: 0.5,
          ),
        ),
        child: _photoPath != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Image.file(
                      File(_photoPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          _buildPhotoPlaceholder(),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: _removePhoto,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Cambiar foto',
                        style: TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                ],
              )
            : _buildPhotoPlaceholder(),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_outlined,
            size: 40, color: AppColors.textSecondary),
        SizedBox(height: 8),
        Text(
          'Añadir fotografía',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        Text(
          '(opcional)',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
