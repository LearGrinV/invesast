import 'dart:io';
import 'package:flutter/material.dart';
import '../models/storage_location.dart';
import '../models/product.dart';
import '../services/database_service.dart';
import '../theme/app_theme.dart';
import 'location_products_screen.dart';
import 'product_form_screen.dart';
import 'product_detail_screen.dart';
import 'export_screen.dart';

class MainScreen extends StatefulWidget {
  final void Function() onThemeToggle;
  final bool isDarkMode;

  const MainScreen({
    super.key,
    required this.onThemeToggle,
    required this.isDarkMode,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _db = DatabaseService();
  final _searchController = TextEditingController();
  List<StorageLocation> _locations = [];
  List<Product> _incompleteProducts = [];
  List<Product> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadHomeData() {
    setState(() {
      _locations = _db.getAllLocations();
      _incompleteProducts = _db.getIncompleteProducts();
    });
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _searchResults = _db.globalSearch(query);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _searchResults = [];
    });
  }

  int _productCountForLocation(String locationId) {
    return _db.getProductsByLocation(locationId).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invesast'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ExportScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _isSearching
                ? _buildSearchResults()
                : _buildHomeContent(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const ProductFormScreen()),
          );
          _loadHomeData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.lightBrown,
          width: 0.5,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Buscar producto o clasificación...',
          prefixIcon:
              const Icon(Icons.search, color: AppColors.textSecondary),
          suffixIcon: _isSearching
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: _clearSearch,
                )
              : null,
          border: InputBorder.none,
          filled: true,
          fillColor: Colors.transparent,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'Sin resultados',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final product = _searchResults[index];
        final locationName = product.storageLocationId != null
            ? _db.getLocation(product.storageLocationId!)?.name ?? ''
            : '';
        final classificationName = product.classificationId != null
            ? _db.getClassification(product.classificationId!)?.name ?? ''
            : '';
        return _buildProductSearchTile(
            product, locationName, classificationName);
      },
    );
  }

  Widget _buildProductSearchTile(
      Product product, String locationName, String classificationName) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: product.isComplete
                ? AppColors.lightGreen.withValues(alpha: 0.3)
                : AppColors.lightRed.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: product.photoPath != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(product.photoPath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                        Icons.inventory_2_outlined),
                  ),
                )
              : Icon(
                  Icons.inventory_2_outlined,
                  color: product.isComplete
                      ? const Color(0xFF1A3A1A)
                      : const Color(0xFF5C2020),
                ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${product.enterpriseSerialNumber}${classificationName.isNotEmpty ? ' · $classificationName' : ''}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: locationName.isNotEmpty
            ? Chip(
                label: Text(locationName,
                    style: const TextStyle(fontSize: 11)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              )
            : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ProductDetailScreen(productId: product.id),
            ),
          ).then((_) => _loadHomeData());
        },
      ),
    );
  }

  Widget _buildHomeContent() {
    // Build the list of items combining incompletes + locations
    final items = <Widget>[];

    if (_incompleteProducts.isNotEmpty) {
      items.add(_buildIncompleteHeader());
      for (final product in _incompleteProducts) {
        items.add(_buildIncompleteProductCard(product));
      }
      items.add(const SizedBox(height: 8));
    }

    if (_locations.isNotEmpty) {
      items.add(_buildLocationsHeader());
      for (final location in _locations) {
        final count = _productCountForLocation(location.id);
        items.add(_buildLocationTile(location, count));
      }
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 80,
                color: AppColors.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text(
              'No hay productos ni lugares',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Agrega un producto para comenzar',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadHomeData(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: items,
      ),
    );
  }

  Widget _buildIncompleteHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.lightRed,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Productos incompletos (${_incompleteProducts.length})',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF5C2020),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncompleteProductCard(Product product) {
    final missingParts = <String>[];
    if (product.enterpriseSerialNumber.isEmpty) {
      missingParts.add('serie empresarial');
    }
    if (product.classificationId == null) {
      missingParts.add('clasificación');
    }
    if (product.storageLocationId == null) {
      missingParts.add('lugar');
    }
    final missingText = 'Falta: ${missingParts.join(', ')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: AppColors.lightRed.withValues(alpha: 0.08),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ProductDetailScreen(productId: product.id),
            ),
          ).then((_) => _loadHomeData());
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightRed.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFF5C2020),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      missingText,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppColors.lightBrown, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationsHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Lugares de almacenamiento',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTile(StorageLocation location, int count) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.lightGreen.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.inventory_outlined,
            color: Color(0xFF1A3A1A),
          ),
        ),
        title: Text(
          location.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Text(
          '$count producto${count == 1 ? '' : 's'}',
          style: const TextStyle(fontSize: 13),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppColors.lightBrown,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  LocationProductsScreen(locationId: location.id),
            ),
          ).then((_) => _loadHomeData());
        },
      ),
    );
  }
}
