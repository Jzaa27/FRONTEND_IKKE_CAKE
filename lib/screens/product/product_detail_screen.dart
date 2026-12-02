import 'package:flutter/material.dart';

import '../../models/product_model.dart';
import '../../services/cart_service.dart';
import '../../utils/app_constants.dart';
import '../checkout/checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);

  int _quantity = 1;
  bool _isAddingToCart = false;
  bool _isOrdering = false;

  ProductModel get product => widget.product;

  bool get _isOutOfStock => product.stock <= 0;

  Future<void> _addToCart({bool goToCheckout = false}) async {
    if (_isOutOfStock) {
      _showMessage('Maaf, stok produk sedang kosong.');
      return;
    }

    if (_quantity > product.stock) {
      _showMessage('Jumlah pesanan melebihi stok tersedia.');
      return;
    }

    setState(() {
      if (goToCheckout) {
        _isOrdering = true;
      } else {
        _isAddingToCart = true;
      }
    });

    try {
      await CartService.addToCart(productId: product.id, quantity: _quantity);

      if (!mounted) return;

      if (goToCheckout) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CheckoutScreen()),
        );
      } else {
        _showMessage('${product.name} berhasil ditambahkan ke keranjang.');
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal menambahkan produk ke keranjang: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isAddingToCart = false;
          _isOrdering = false;
        });
      }
    }
  }

  void _increaseQuantity() {
    if (_quantity >= product.stock) {
      _showMessage('Jumlah sudah mencapai batas stok.');
      return;
    }

    setState(() {
      _quantity++;
    });
  }

  void _decreaseQuantity() {
    if (_quantity <= 1) return;

    setState(() {
      _quantity--;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _surface,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String imageUrl = product.imageUrl ?? '';
    final String description =
        product.description ?? 'Belum ada deskripsi produk.';

    return Scaffold(
      backgroundColor: _background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: _background,
            foregroundColor: _ivory,
            elevation: 0,
            title: const Text(
              'Detail Produk',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _buildProductImage(imageUrl),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 120,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              _background.withValues(alpha: 0.95),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    bottom: 25,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _gold.withValues(alpha: 0.4)),
                      ),
                      child: const Text(
                        'PREMIUM COLLECTION',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SPECIAL SELECTION',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    product.name,
                    style: const TextStyle(
                      color: _ivory,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      height: 1.25,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    AppConstants.formatRupiah(product.price),
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  _buildStockCard(),

                  const SizedBox(height: 22),

                  _buildQuantitySelector(),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 23,
                        decoration: BoxDecoration(
                          color: _gold,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 11),
                      const Text(
                        'Deskripsi Produk',
                        style: TextStyle(
                          color: _ivory,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      description.isNotEmpty
                          ? description
                          : 'Belum ada deskripsi produk.',
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        height: 1.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF282319),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _gold.withValues(alpha: 0.2)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.favorite_border_rounded,
                          color: _gold,
                          size: 23,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Dibuat dengan perhatian untuk menemani momen spesialmu.',
                            style: TextStyle(
                              color: _ivory,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildStockCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: _gold,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ketersediaan Produk',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Text(
                  _isOutOfStock ? 'Stok habis' : 'Stok tersedia',
                  style: TextStyle(
                    color: _isOutOfStock ? Colors.redAccent : _ivory,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${product.stock} Unit',
            style: const TextStyle(
              color: _gold,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jumlah Pesanan',
                  style: TextStyle(
                    color: _ivory,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Pilih jumlah produk',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          _quantityButton(
            icon: Icons.remove,
            onPressed: _quantity > 1 ? _decreaseQuantity : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              '$_quantity',
              style: const TextStyle(
                color: _ivory,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _quantityButton(
            icon: Icons.add,
            onPressed: !_isOutOfStock && _quantity < product.stock
                ? _increaseQuantity
                : null,
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 35,
      height: 35,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF30271B),
          foregroundColor: _gold,
          disabledBackgroundColor: const Color(0xFF252525),
          disabledForegroundColor: _muted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    final bool isBusy = _isAddingToCart || _isOrdering;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _gold.withValues(alpha: 0.18))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: isBusy || _isOutOfStock
                      ? null
                      : () => _addToCart(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _gold,
                    disabledForegroundColor: _muted,
                    side: const BorderSide(color: _gold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: _isAddingToCart
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _gold,
                          ),
                        )
                      : const Icon(Icons.shopping_cart_outlined, size: 19),
                  label: const Text(
                    'Keranjang',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isBusy || _isOutOfStock
                      ? null
                      : () => _addToCart(goToCheckout: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: _background,
                    disabledBackgroundColor: _gold.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    elevation: 0,
                  ),
                  icon: _isOrdering
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _background,
                          ),
                        )
                      : const Icon(Icons.shopping_bag_outlined, size: 19),
                  label: const Text(
                    'Pesan Sekarang',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.isEmpty) {
      return _imagePlaceholder();
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return _imagePlaceholder(showLoading: true);
      },
      errorBuilder: (context, error, stackTrace) {
        return _imagePlaceholder();
      },
    );
  }

  Widget _imagePlaceholder({bool showLoading = false}) {
    return Container(
      color: const Color(0xFF25231F),
      child: Center(
        child: showLoading
            ? const CircularProgressIndicator(color: _gold, strokeWidth: 2)
            : const Icon(Icons.cake_outlined, color: _gold, size: 85),
      ),
    );
  }
}
