import 'package:flutter/material.dart';

import '../../models/category_model.dart';
import '../../services/category_service.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _card = Color(0xFF1B1B1B);
  static const Color _surface = Color(0xFF252525);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _red = Color(0xFFE57373);
  static const Color _green = Color(0xFF81C784);

  List<CategoryModel> _categories = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await CategoryService.getCategories();

      dynamic data = response;

      if (response is Map) {
        data =
            response['data'] ??
            response['categories'] ??
            response['items'] ??
            [];
      }

      if (data is Map) {
        data = data['categories'] ?? data['items'] ?? [];
      }

      if (data is! List) {
        throw Exception('Format data kategori tidak valid.');
      }

      final categories = data.map((item) {
        return CategoryModel.fromJson(Map<String, dynamic>.from(item));
      }).toList();

      if (!mounted) return;

      setState(() {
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

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _card,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showAddDialog() async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    await _showCategoryDialog(
      title: 'Tambah Kategori',
      nameController: nameController,
      descriptionController: descriptionController,
      onSave: () async {
        final name = nameController.text.trim();
        final description = descriptionController.text.trim();

        if (name.isEmpty) {
          _showMessage('Nama kategori harus diisi.');
          return;
        }

        try {
          await CategoryService.createCategory({
            'name': name,
            'description': description.isEmpty ? null : description,
          });

          if (!mounted) return;

          Navigator.pop(context);
          _showMessage('Kategori berhasil ditambahkan.');
          await _loadCategories();
        } catch (e) {
          _showMessage('Gagal menambahkan kategori: $e');
        }
      },
    );

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> _showEditDialog(CategoryModel category) async {
    final nameController = TextEditingController(text: category.name);

    final descriptionController = TextEditingController(
      text: category.description ?? '',
    );

    await _showCategoryDialog(
      title: 'Edit Kategori',
      nameController: nameController,
      descriptionController: descriptionController,
      onSave: () async {
        final name = nameController.text.trim();
        final description = descriptionController.text.trim();

        if (name.isEmpty) {
          _showMessage('Nama kategori harus diisi.');
          return;
        }

        try {
          await CategoryService.updateCategory(category.id, {
            'name': name,
            'description': description.isEmpty ? null : description,
          });

          if (!mounted) return;

          Navigator.pop(context);
          _showMessage('Kategori berhasil diperbarui.');
          await _loadCategories();
        } catch (e) {
          _showMessage('Gagal mengubah kategori: $e');
        }
      },
    );

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> _showCategoryDialog({
    required String title,
    required TextEditingController nameController,
    required TextEditingController descriptionController,
    required Future<void> Function() onSave,
  }) async {
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: _card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: _surface),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: _ivory,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(
                      controller: nameController,
                      label: 'Nama Kategori',
                      hint: 'Contoh: Kue Basah',
                      icon: Icons.category_outlined,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      controller: descriptionController,
                      label: 'Deskripsi',
                      hint: 'Deskripsi kategori...',
                      icon: Icons.description_outlined,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: _muted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          setDialogState(() {
                            isSaving = true;
                          });

                          await onSave();

                          if (dialogContext.mounted) {
                            setDialogState(() {
                              isSaving = false;
                            });
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _background,
                          ),
                        )
                      : const Text(
                          'Simpan',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: _ivory),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: _gold),
        hintStyle: const TextStyle(color: _muted),
        prefixIcon: Icon(icon, color: _gold),
        filled: true,
        fillColor: _surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _gold),
        ),
      ),
    );
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus Kategori?',
            style: TextStyle(color: _ivory, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus kategori "${category.name}"?',
            style: const TextStyle(color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal', style: TextStyle(color: _muted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await CategoryService.deleteCategory(category.id);

      if (!mounted) return;

      _showMessage('Kategori berhasil dihapus.');
      await _loadCategories();
    } catch (e) {
      _showMessage('Gagal menghapus kategori: $e');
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
          'Kelola Kategori',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            onPressed: _loadCategories,
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh, color: _gold),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: _gold,
        foregroundColor: _background,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text(
          'Tambah Kategori',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _errorMessage != null
          ? _buildError()
          : _categories.isEmpty
          ? _buildEmpty()
          : _buildCategoryList(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: _red, size: 55),
            const SizedBox(height: 16),
            const Text(
              'Gagal Memuat Kategori',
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
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadCategories,
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return RefreshIndicator(
      onRefresh: _loadCategories,
      color: _gold,
      backgroundColor: _card,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 150),
          Icon(Icons.category_outlined, size: 75, color: _gold),
          SizedBox(height: 18),
          Center(
            child: Text(
              'Belum Ada Kategori',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Center(
            child: Text(
              'Tambahkan kategori pertama tokomu.',
              style: TextStyle(color: _muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList() {
    final activeCount = _categories
        .where((category) => category.isActive)
        .length;

    return RefreshIndicator(
      onRefresh: _loadCategories,
      color: _gold,
      backgroundColor: _card,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF302819), Color(0xFF1B1B1B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.category_outlined,
                    color: _gold,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kategori Produk',
                        style: TextStyle(color: _muted, fontSize: 13),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${_categories.length} Kategori',
                        style: const TextStyle(
                          color: _ivory,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _buildStatCard(
                'Total',
                _categories.length.toString(),
                Icons.layers_outlined,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                'Aktif',
                activeCount.toString(),
                Icons.check_circle_outline,
              ),
            ],
          ),

          const SizedBox(height: 28),

          const Text(
            'DAFTAR KATEGORI',
            style: TextStyle(
              color: _gold,
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          ..._categories.map(_buildCategoryCard),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _surface),
        ),
        child: Row(
          children: [
            Icon(icon, color: _gold, size: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: _ivory,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category) {
    final isActive = category.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _surface),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.category_outlined, color: _gold, size: 24),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(
                    color: _ivory,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (category.description != null &&
                    category.description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    category.description!,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: (isActive ? _green : _red).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? Icons.check_circle : Icons.cancel_outlined,
                        size: 13,
                        color: isActive ? _green : _red,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isActive ? 'Aktif' : 'Tidak Aktif',
                        style: TextStyle(
                          color: isActive ? _green : _red,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            color: _surface,
            icon: const Icon(Icons.more_vert, color: _muted),
            onSelected: (value) {
              if (value == 'edit') {
                _showEditDialog(category);
              } else if (value == 'delete') {
                _deleteCategory(category);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, color: _gold, size: 19),
                    SizedBox(width: 10),
                    Text('Edit', style: TextStyle(color: _ivory)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: _red, size: 19),
                    SizedBox(width: 10),
                    Text('Hapus', style: TextStyle(color: _ivory)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
