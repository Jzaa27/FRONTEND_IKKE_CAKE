import 'package:flutter/material.dart';

import '../../models/cart_model.dart';
import '../../services/cart_service.dart';
import '../../utils/app_constants.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color _background = Color(0xFF101010);
  static const Color _surface = Color(0xFF1B1B1B);
  static const Color _gold = Color(0xFFD6B779);
  static const Color _ivory = Color(0xFFF5F1E8);
  static const Color _muted = Color(0xFF999999);
  static const Color _error = Color(0xFFE57373);

  List<CartModel> _cartItems = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await CartService.getCart();

      dynamic data = response;

      if (response is Map) {
        data = response['data'] ?? response['items'] ?? [];
      }

      if (data is Map) {
        data = data['items'] ?? data['cart'] ?? [];
      }

      if (!mounted) return;

      setState(() {
        _cartItems = (data as List)
            .map((item) => CartModel.fromJson(item))
            .toList();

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

  double get _totalPrice {
    return _cartItems.fold(0.0, (total, item) => total + item.subtotal);
  }

  int get _totalItems {
    return _cartItems.fold(0, (total, item) => total + item.quantity);
  }

  Future<void> _updateQuantity(CartModel item, int quantity) async {
    try {
      await CartService.updateCartItem(itemId: item.id, quantity: quantity);

      await _loadCart();
    } catch (e) {
      _showMessage('Gagal mengubah jumlah produk.');
    }
  }

  Future<void> _removeItem(int itemId) async {
    try {
      await CartService.removeCartItem(itemId);

      await _loadCart();

      _showMessage('Produk berhasil dihapus.');
    } catch (e) {
      _showMessage('Gagal menghapus produk.');
    }
  }

  Future<void> _clearCart() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Kosongkan Keranjang?',
            style: TextStyle(color: _ivory, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Semua produk dalam keranjang akan dihapus.',
            style: TextStyle(color: _muted, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal', style: TextStyle(color: _muted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await CartService.clearCart();
      await _loadCart();

      _showMessage('Keranjang berhasil dikosongkan.');
    } catch (e) {
      _showMessage('Gagal mengosongkan keranjang.');
    }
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

  void _goToCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CheckoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ivory,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Keranjang Saya',
              style: TextStyle(
                color: _ivory,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'YOUR SHOPPING BAG',
              style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1.5),
            ),
          ],
        ),
        actions: [
          if (!_isLoading && _cartItems.isNotEmpty)
            IconButton(
              onPressed: _clearCart,
              tooltip: 'Kosongkan keranjang',
              icon: const Icon(Icons.delete_outline, color: _error),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _gold))
          : _errorMessage != null
          ? _buildErrorState()
          : _cartItems.isEmpty
          ? _buildEmptyCart()
          : _buildCartContent(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, color: _gold, size: 48),
            const SizedBox(height: 15),
            const Text(
              'Keranjang gagal dimuat',
              style: TextStyle(
                color: _ivory,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _loadCart,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return RefreshIndicator(
      color: _gold,
      backgroundColor: _surface,
      onRefresh: _loadCart,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 25),
        children: [
          const SizedBox(height: 115),
          Container(
            width: 115,
            height: 115,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _surface,
              shape: BoxShape.circle,
              border: Border.all(color: _gold.withValues(alpha: 0.25)),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 52,
              color: _gold,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Keranjang Masih Kosong',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _ivory,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Yuk, pilih kue favoritmu dan tambahkan ke keranjang.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildCartContent() {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: _gold,
            backgroundColor: _surface,
            onRefresh: _loadCart,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              children: [
                _buildCartHeading(),
                const SizedBox(height: 18),
                ..._cartItems.map(_buildCartItem),
              ],
            ),
          ),
        ),
        _buildBottomSummary(),
      ],
    );
  }

  Widget _buildCartHeading() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF282319),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shopping_bag_outlined, color: _gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan Kamu',
                  style: TextStyle(
                    color: _ivory,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_totalItems item dalam keranjang',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '${_cartItems.length} Produk',
            style: const TextStyle(
              color: _gold,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartModel item) {
    final imageUrl = item.imageUrl ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 95,
              height: 105,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _imagePlaceholder();
                      },
                    )
                  : _imagePlaceholder(),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ivory,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  AppConstants.formatRupiah(item.price),
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    _quantityButton(
                      icon: Icons.remove,
                      onPressed: item.quantity > 1
                          ? () => _updateQuantity(item, item.quantity - 1)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text(
                        '${item.quantity}',
                        style: const TextStyle(
                          color: _ivory,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      onPressed: () => _updateQuantity(item, item.quantity + 1),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Subtotal: ${AppConstants.formatRupiah(item.subtotal)}',
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeItem(item.id),
            tooltip: 'Hapus produk',
            icon: const Icon(Icons.delete_outline, color: _error, size: 21),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFF25231F),
      child: const Icon(Icons.cake_outlined, size: 38, color: _gold),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 30,
      height: 30,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF30271B),
          foregroundColor: _gold,
          disabledBackgroundColor: const Color(0xFF252525),
          disabledForegroundColor: _muted,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildBottomSummary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(21, 20, 21, 25),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
        border: Border(top: BorderSide(color: _gold.withValues(alpha: 0.18))),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Belanja',
                style: TextStyle(color: _muted, fontSize: 13),
              ),
              Text(
                AppConstants.formatRupiah(_totalPrice),
                style: const TextStyle(
                  color: _gold,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Row(
            children: [
              Icon(Icons.verified_user_outlined, color: _muted, size: 13),
              SizedBox(width: 6),
              Text(
                'Periksa kembali pesanan sebelum checkout.',
                style: TextStyle(color: _muted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 19),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton(
              onPressed: _goToCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _background,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lanjut ke Checkout',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 10),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
