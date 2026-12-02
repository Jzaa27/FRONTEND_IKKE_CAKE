
class CartModel {
  final int id;
  final int productId;
  final String productName;
  final String? imageUrl;
  final double price;
  final int quantity;

  CartModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_name': productName,
      'image_url': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }
}
