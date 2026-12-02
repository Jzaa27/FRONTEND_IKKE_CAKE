class ApiConfig {
  // Base URL backend Express melalui VS Code Dev Tunnel
  static const String baseUrl = 'https://3kg0dpp3-3000.asse.devtunnels.ms';

  // Authentication
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';

  // Categories
  static const String categories = '/api/categories';

  // Products
  static const String products = '/api/products';
  static const String allProducts = '/api/products/all';

  // Store
  static const String store = '/api/store';
  static const String storeQris = '/api/store/qris';

  // Schedules
  static const String schedules = '/api/schedules';

  // Cart
  static const String cart = '/api/cart';
  static const String cartItems = '/api/cart/items';

  // Orders
  static const String orders = '/api/orders';
  static const String checkout = '/api/orders/checkout';
  static const String myOrders = '/api/orders/my-orders';

  // Payments
  static const String payments = '/api/payments';

  // Profile
  static const String profile = '/api/profile';
}
