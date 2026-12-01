import 'package:flutter/material.dart';

import '../application/auth_use_cases.dart';
import '../application/cart_use_cases.dart';
import '../application/checkout_use_cases.dart';
import '../application/get_categories.dart';
import '../application/get_products.dart';
import '../application/order_use_cases.dart';
import '../application/product_repository.dart';
import '../application/customer_features_repository.dart';
import 'auth_page.dart';
import 'admin_dashboard_page.dart';
import 'catalog_page.dart';
import 'orders_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({
    required this.getProducts,
    required this.getProductDetail,
    required this.getCategories,
    required this.getCart,
    required this.addProductToCart,
    required this.setCartQuantity,
    required this.removeProductFromCart,
    required this.clearCart,
    required this.startCheckout,
    required this.getCheckoutStatus,
    required this.getCustomerOrders,
    required this.getOrderDetail,
    required this.markOrderReceived,
    required this.loginCustomer,
    required this.updateCustomerProfile,
    required this.updateProfileImage,
    required this.changePassword,
    required this.adminDashboard,
    required this.updateCatalogProduct,
    required this.registerCustomer,
    required this.logoutCustomer,
    required this.getCurrentCustomer,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.syncAccountCart,
    required this.customerFeaturesRepository,
    super.key,
  });

  final GetProducts getProducts;
  final GetProductDetail getProductDetail;
  final GetCategories getCategories;
  final GetCart getCart;
  final AddProductToCart addProductToCart;
  final SetCartQuantity setCartQuantity;
  final RemoveProductFromCart removeProductFromCart;
  final ClearCart clearCart;
  final StartCheckoutUseCase startCheckout;
  final GetCheckoutStatusUseCase getCheckoutStatus;
  final GetCustomerOrdersUseCase getCustomerOrders;
  final GetOrderDetailUseCase getOrderDetail;
  final MarkOrderReceivedUseCase markOrderReceived;
  final LoginCustomerUseCase loginCustomer;
  final UpdateCustomerProfileUseCase updateCustomerProfile;
  final UpdateProfileImageUseCase updateProfileImage;
  final ChangePasswordUseCase changePassword;
  final AdminDashboardUseCase adminDashboard;
  final UpdateCatalogProductUseCase updateCatalogProduct;
  final RegisterCustomerUseCase registerCustomer;
  final LogoutCustomerUseCase logoutCustomer;
  final GetCurrentCustomerUseCase getCurrentCustomer;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Future<void> Function() syncAccountCart;
  final CustomerFeaturesRepository customerFeaturesRepository;

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  int _cartSyncVersion = 0;
  int _ordersRefreshVersion = 0;

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 1) _ordersRefreshVersion++;
    });
  }

  Future<void> _onAuthSuccess() async {
    if (widget.getCurrentCustomer()?.isAdmin != true) await _syncAccountCart();
    if (!mounted) return;
    _navigateToTab(0);
  }

  void _onLogout() {
    if (mounted)
      setState(() {
        _currentIndex = 0;
        _cartSyncVersion++;
      });
  }

  Future<void> _onAccountBlocked() async {
    await widget.logoutCustomer();
    if (!mounted) return;
    setState(() {
      _currentIndex = 2;
      _cartSyncVersion++;
    });
  }

  Future<void> _syncAccountCart() async {
    try {
      await widget.syncAccountCart();
      if (mounted) setState(() => _cartSyncVersion++);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo actualizar el carrito de tu cuenta.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.getCurrentCustomer()?.isAdmin == true;
    final pages = [
      CatalogPage(
        isAdmin: isAdmin,
        updateCatalogProduct: widget.updateCatalogProduct,
        cartSyncVersion: _cartSyncVersion,
        getProducts: widget.getProducts,
        getCategories: widget.getCategories,
        getCart: widget.getCart,
        addProductToCart: widget.addProductToCart,
        setCartQuantity: widget.setCartQuantity,
        removeProductFromCart: widget.removeProductFromCart,
        clearCart: widget.clearCart,
        startCheckout: widget.startCheckout,
        getCheckoutStatus: widget.getCheckoutStatus,
        getCurrentCustomer: widget.getCurrentCustomer,
        customerFeaturesRepository: widget.customerFeaturesRepository,
        onNavigateToAuth: () => _navigateToTab(2),
        onNavigateToOrders: () => _navigateToTab(1),
        onAccountBlocked: _onAccountBlocked,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
      ),
      if (isAdmin)
        AdminDashboardPage(dashboard: widget.adminDashboard)
      else
        OrdersPage(
          refreshVersion: _ordersRefreshVersion,
          getCustomerOrders: widget.getCustomerOrders,
          getOrderDetail: widget.getOrderDetail,
          markOrderReceived: widget.markOrderReceived,
          getCurrentCustomer: widget.getCurrentCustomer,
          onNavigateToAuth: () => _navigateToTab(2),
          customerFeaturesRepository: widget.customerFeaturesRepository,
        ),
      AuthPage(
        loginCustomer: widget.loginCustomer,
        updateCustomerProfile: widget.updateCustomerProfile,
        updateProfileImage: widget.updateProfileImage,
        changePassword: widget.changePassword,
        adminDashboard: widget.adminDashboard,
        registerCustomer: widget.registerCustomer,
        logoutCustomer: widget.logoutCustomer,
        getCurrentCustomer: widget.getCurrentCustomer,
        getProductDetail: widget.getProductDetail,
        getCart: widget.getCart,
        addProductToCart: widget.addProductToCart,
        onCartChanged: () {
          if (mounted) setState(() => _cartSyncVersion++);
        },
        customerFeaturesRepository: widget.customerFeaturesRepository,
        onAuthSuccess: _onAuthSuccess,
        onLogout: _onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _navigateToTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(
              isAdmin ? Icons.bar_chart_outlined : Icons.receipt_long_outlined,
            ),
            selectedIcon: Icon(isAdmin ? Icons.bar_chart : Icons.receipt_long),
            label: isAdmin ? 'Ventas' : 'Mis Pedidos',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Mi Cuenta',
          ),
        ],
      ),
    );
  }
}
