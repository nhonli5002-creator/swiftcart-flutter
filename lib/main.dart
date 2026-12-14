import 'package:flutter/material.dart';

// --- Account ---
import 'screens/account/account_screen.dart';
import 'screens/account/settings_screen.dart';

// --- Admin ---
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_drivers_screen.dart';
import 'screens/admin/admin_orders_screen.dart';
import 'screens/admin/admin_products_screen.dart';
import 'screens/admin/admin_revenue_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/admin_vouchers_screen.dart';

// --- Auth ---
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';

// --- Cart ---
import 'screens/cart/cart_checkout_screen.dart';
import 'screens/cart/cart_screen.dart';

// --- Chat ---
import 'screens/chat/chat_screen.dart';

// --- Home ---
import 'screens/home/home_screen.dart';
import 'screens/home/product_detail_screen.dart';
import 'screens/home/promotion_screen.dart';

// --- Notification ---
import 'screens/notification/notification_screen.dart';

// --- Order ---
import 'screens/order/order_history_screen.dart';
import 'screens/order/realtime_tracking_screen.dart';

// --- Search ---
import 'screens/search/search_screen.dart';

// --- Shipper ---
import 'screens/shipper/shipper_orders_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.grey[50],
      cardColor: Colors.white,
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121214),
      cardColor: const Color(0xFF1E1E22),
    );

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeModeNotifier,
      builder: (context, currentThemeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'SwiftCart E-Commerce',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: currentThemeMode,

          // Màn hình khởi chạy đầu tiên
          initialRoute: '/home',

          // Bảng định tuyến toàn bộ màn hình trong ứng dụng
          routes: {
            // --- Auth Routes ---
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),

            // --- Customer Routes ---
            '/home': (context) => const HomeScreen(),
            '/product-detail': (context) => const ProductDetailScreen(),
            '/promotion': (context) => const PromotionScreen(),
            '/cart': (context) => const CartScreen(userId: 1),
            '/cart-checkout': (context) => const CartCheckoutScreen(),
            '/realtime-tracking': (context) => const RealtimeTrackingScreen(),
            '/order-history': (context) => const OrderHistoryScreen(),
            '/chat': (context) => const ChatScreen(),
            '/notification': (context) => const NotificationScreen(),
            '/notifications': (context) => const NotificationScreen(),
            '/search': (context) => const SearchScreen(),

            // --- Account Routes ---
            '/account': (context) => const AccountScreen(),
            '/settings': (context) => const SettingsScreen(),

            // --- Shipper Routes ---
            '/shipper-orders': (context) => const ShipperOrdersScreen(),

            // --- Admin Routes ---
            '/admin-dashboard': (context) => const AdminDashboardScreen(),
            '/admin/dashboard': (context) => const AdminDashboardScreen(),
            '/admin/products': (context) => const AdminProductsScreen(),
            '/admin-products': (context) => const AdminProductsScreen(),
            '/admin/orders': (context) => const AdminOrdersScreen(),
            '/admin-orders': (context) => const AdminOrdersScreen(),
            '/admin/users': (context) => const AdminUsersScreen(),
            '/admin-users': (context) => const AdminUsersScreen(),
            '/admin/vouchers': (context) => const AdminVouchersScreen(),
            '/admin-vouchers': (context) => const AdminVouchersScreen(),
            '/admin/drivers': (context) => const AdminDriversScreen(),
            '/admin-drivers': (context) => const AdminDriversScreen(),
            '/admin/revenue': (context) => const AdminRevenueScreen(),
            '/admin-revenue': (context) => const AdminRevenueScreen(),
          },
        );
      },
    );
  }
}