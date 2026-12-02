import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../services/product_service.dart';
import '../../services/category_service.dart';
import '../../services/image_service.dart';
import '../../utils/app_constants.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _card = Color(0xFF1B1B1B);
  static const Color _surface = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _green = Color(0xFF81C784);
  static const Color _red = Color(0xFFE57373);

  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  dynamic _unwrap(dynamic response) {
    dynamic data = response;

    if (data is Map) {
      data =
          data['data'] ??
          data['products'] ??
          data['categories'] ??
          data['items'] ??
          [];
    }

    if (data is Map) {
      data = data['products'] ?? data['categories'] ?? data['items'] ?? [];
    }

    return data;
  }

  Future<void> _loadProducts() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final results = await Future.wait([
        ProductService.getAllProducts(),
        CategoryService.getCategories(),
      ]);

      final productData = _unwrap(results[0]);
      final categoryData = _unwrap(results[1]);

      if (productData is! List || categoryData is! List) {
        throw Exception('Format data tidak valid.');
      }

      final products = productData.map((item) {
        return ProductModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      final categories = categoryData.map((item) {
        return CategoryModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      if (!mounted) return;

      setState(() {
        _products = products;
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openProductForm({ProductModel? product}) async {
    if (_categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan kategori terlebih dahulu.')),
      );
      return;
    }

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _card,
      builder: (_) =>
          _ProductFormSheet(categories: _categories, product: product),
    );

    if (result == null) return;

    await _saveProduct(result, product: product);
  }

  Future<void> _saveProduct(
    Map<String, dynamic> data, {
    ProductModel? product,
  }) async {
    setState(() => _isSaving = true);

    try {
      final File? image = data['image'] as File?;

      final productData = {
        'category_id': data['category_id'],
        'name': data['name'],
        'description': data['description'],
        'price': data['price'],
        'stock': data['stock'],
        'preparation_days': data['preparation_days'],
      };

      int productId;

      if (product == null) {
        final response = await ProductService.createProduct(productData);

        if (response is! Map || response['product_id'] == null) {
          throw Exception(
            'Produk berhasil dikirim, tetapi ID produk tidak ditemukan.',
          );
        }

        productId = int.parse(response['product_id'].toString());
      } else {
        productId = product.id;

        await ProductService.updateProduct(productId, productData);
      }

      if (image != null) {
        await ProductService.uploadProductImage(productId, image);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            product == null
                ? 'Produk berhasil ditambahkan!'
                : 'Produk berhasil diperbarui!',
          ),
          backgroundColor: _green,
        ),
      );

      await _loadProducts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan produk: $e'),
          backgroundColor: _red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _toggleProduct(ProductModel product) async {
    final action = product.isActive ? 'menonaktifkan' : 'mengaktifkan';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _card,
        title: Text('Konfirmasi', style: const TextStyle(color: _ivory)),
        content: Text(
          'Yakin ingin $action produk ${product.name}?',
          style: const TextStyle(color: _muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: _muted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya', style: TextStyle(color: _gold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      if (product.isActive) {
        await ProductService.deactivateProduct(product.id);
      } else {
        await ProductService.activateProduct(product.id);
      }

      await _loadProducts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status produk berhasil diperbarui.'),
          backgroundColor: _green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status produk: $e'),
          backgroundColor: _red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ivory,
        elevation: 0,
        title: const Text(
          'Kelola Produk',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh, color: _gold),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : () => _openProductForm(),
        backgroundColor: _gold,
        foregroundColor: _background,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Produk',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _errorMessage != null
          ? _buildError()
          : _buildProductList(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: _red, size: 50),
            const SizedBox(height: 15),
            const Text(
              'Gagal Memuat Produk',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _loadProducts,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    if (_products.isEmpty) {
      return const Center(
        child: Text('Belum ada produk.', style: TextStyle(color: _muted)),
      );
    }

    final activeCount = _products.where((item) => item.isActive).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF302819), Color(0xFF1B1B1B)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _gold.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: _gold, size: 35),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Inventaris Toko',
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_products.length} Produk • $activeCount Aktif',
                      style: const TextStyle(
                        color: _ivory,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'DAFTAR PRODUK',
          style: TextStyle(
            color: _gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 15),
        ..._products.map(_buildProductCard),
      ],
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _surface),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                ? Image.network(
                    product.imageUrl!,
                    width: 90,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _placeholder(),
                  )
                : _placeholder(),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ivory,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.formatRupiah(product.price),
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Stok: ${product.stock}',
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  product.isActive ? 'Aktif' : 'Tidak Aktif',
                  style: TextStyle(
                    color: product.isActive ? _green : _red,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: _surface,
            icon: const Icon(Icons.more_vert, color: _gold),
            onSelected: (value) {
              if (value == 'edit') {
                _openProductForm(product: product);
              } else if (value == 'toggle') {
                _toggleProduct(product);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Text('Edit Produk', style: TextStyle(color: _ivory)),
              ),
              PopupMenuItem(
                value: 'toggle',
                child: Text(
                  product.isActive ? 'Nonaktifkan Produk' : 'Aktifkan Produk',
                  style: const TextStyle(color: _ivory),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 90,
      height: 100,
      color: _surface,
      child: const Icon(Icons.cake_outlined, color: _gold, size: 35),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  final List<CategoryModel> categories;
  final ProductModel? product;

  const _ProductFormSheet({required this.categories, this.product});

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _surface = Color(0xFF252525);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _preparationController;

  int? _categoryId;
  File? _selectedImage;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    _nameController = TextEditingController(text: product?.name ?? '');

    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );

    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );

    _stockController = TextEditingController(
      text: product?.stock.toString() ?? '',
    );

    _preparationController = TextEditingController(text: '1');

    _categoryId =
        product?.categoryId ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _preparationController.dispose();
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _surface,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: _gold),
              title: const Text(
                'Pilih dari Galeri',
                style: TextStyle(color: _ivory),
              ),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: _gold),
              title: const Text(
                'Ambil dari Kamera',
                style: TextStyle(color: _ivory),
              ),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final File? image = source == 'gallery'
        ? await ImageService.pickFromGallery()
        : await ImageService.pickFromCamera();

    if (image != null && mounted) {
      setState(() => _selectedImage = image);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_categoryId == null) return;

    Navigator.pop(context, {
      'category_id': _categoryId,
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': double.parse(_priceController.text.trim()),
      'stock': int.parse(_stockController.text.trim()),
      'preparation_days': int.parse(_preparationController.text.trim()),
      'image': _selectedImage,
    });
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _muted),
      prefixIcon: Icon(icon, color: _gold),
      filled: true,
      fillColor: _surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: _gold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 22,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Produk' : 'Tambah Produk',
                  style: const TextStyle(
                    color: _ivory,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                GestureDetector(
                  onTap: _chooseImage,
                  child: Container(
                    width: double.infinity,
                    height: 175,
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: _gold.withValues(alpha: 0.35)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _selectedImage != null
                        ? Image.file(_selectedImage!, fit: BoxFit.cover)
                        : widget.product?.imageUrl != null &&
                              widget.product!.imageUrl!.isNotEmpty
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                widget.product!.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.cake_outlined,
                                  color: _gold,
                                  size: 55,
                                ),
                              ),
                              Container(
                                color: Colors.black.withValues(alpha: 0.35),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 35,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                color: _gold,
                                size: 40,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Pilih Foto Produk',
                                style: TextStyle(color: _ivory),
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: _ivory),
                  decoration: _decoration('Nama Produk', Icons.cake_outlined),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama produk wajib diisi'
                      : null,
                ),

                const SizedBox(height: 14),

                DropdownButtonFormField<int>(
                  value: _categoryId,
                  dropdownColor: _surface,
                  style: const TextStyle(color: _ivory),
                  decoration: _decoration('Kategori', Icons.category_outlined),
                  items: widget.categories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _categoryId = value);
                  },
                  validator: (value) => value == null ? 'Pilih kategori' : null,
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: _ivory),
                  maxLines: 3,
                  decoration: _decoration(
                    'Deskripsi Produk',
                    Icons.description_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _priceController,
                  style: const TextStyle(color: _ivory),
                  keyboardType: TextInputType.number,
                  decoration: _decoration(
                    'Harga Produk',
                    Icons.payments_outlined,
                  ),
                  validator: (value) {
                    final price = double.tryParse(value ?? '');
                    if (price == null || price <= 0) {
                      return 'Masukkan harga yang valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _stockController,
                  style: const TextStyle(color: _ivory),
                  keyboardType: TextInputType.number,
                  decoration: _decoration(
                    'Stok Produk',
                    Icons.inventory_2_outlined,
                  ),
                  validator: (value) {
                    final stock = int.tryParse(value ?? '');
                    if (stock == null || stock < 0) {
                      return 'Masukkan stok yang valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _preparationController,
                  style: const TextStyle(color: _ivory),
                  keyboardType: TextInputType.number,
                  decoration: _decoration(
                    'Waktu Persiapan (Hari)',
                    Icons.schedule_outlined,
                  ),
                  validator: (value) {
                    final days = int.tryParse(value ?? '');
                    if (days == null || days < 0) {
                      return 'Masukkan jumlah hari yang valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: const Color(0xFF101010),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isEditing ? 'Simpan Perubahan' : 'Tambah Produk',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
