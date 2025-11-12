import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/profile_screen.dart';
// Nuevas pantallas a crear en pasos posteriores
// import 'screens/reports_screen.dart';
// import 'screens/report_detail_screen.dart';
// import 'screens/sales_screen.dart';
// import 'screens/sale_detail_screen.dart';
// import 'screens/notifications_screen.dart';
// import 'screens/settings_screen.dart';
// import 'screens/splash_screen.dart';
// import 'screens/home_shell.dart';
import 'screens/favorites_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/delivery_date_screen.dart';
import 'screens/billing_details_screen.dart';
import 'screens/credit_card_screen.dart';
import 'screens/qr_payment_screen.dart';
// Nuevas pantallas y shell
import 'screens/home_shell.dart';
import 'screens/report_detail_screen.dart';
import 'screens/sale_detail_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'package:fast_pedido/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartSales365',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      // Mantiene rutas legacy mientras migramos a router central.
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(), // Entrada ahora muestra Splash
        '/login': (context) => const LoginScreen(), // legacy
        '/auth/login': (context) => const LoginScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/perfil': (context) => const ProfileScreen(),
        '/cart': (context) => const CartScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/delivery-date': (context) => const DeliveryDateScreen(),
        '/billing-details': (context) => const BillingDetailsScreen(),
        '/credit-card': (context) => const CreditCardScreen(),
        '/qr-payment': (context) => const QRPaymentScreen(),
        // Nuevas rutas (mock):
        '/splash': (context) => const SplashScreen(),
        '/ajustes': (context) => const SettingsScreen(),
        '/home': (context) => const HomeShell(),
        '/home/dashboard': (context) => const HomeShell(initialIndex: 0),
        '/home/reportes': (context) => const HomeShell(initialIndex: 1),
        '/home/ventas': (context) => const HomeShell(initialIndex: 2),
        '/home/notificaciones': (context) => const HomeShell(initialIndex: 3),
        '/reporte/detalle': (context) => const ReportDetailScreen(),
        '/venta/detalle': (context) => const SaleDetailScreen(),
      },
    );
  }
}
