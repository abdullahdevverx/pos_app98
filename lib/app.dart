import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/storage/session_manager.dart';
import 'features/auth/pages/login_page.dart';
import 'features/auth/pages/signup_page.dart';
import 'features/pos/controllers/cart_controller.dart';
import 'features/pos/controllers/product_repository.dart';
import 'features/pos/pages/dashboard_page.dart';

class POSApp extends StatelessWidget {
  const POSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartController()),
        Provider(create: (_) => ProductRepository()),
        ChangeNotifierProvider(create: (_) => SessionManager()),
      ],
      child: Consumer<SessionManager>(
        builder: (_, session, __) {
          final isDark = session.darkMode;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'POS App',
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              colorSchemeSeed: const Color(0xFF2563EB),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorSchemeSeed: const Color(0xFF22C55E),
              useMaterial3: true,
            ),
            initialRoute: session.isLoggedIn ? DashboardPage.route : LoginPage.route,
            routes: {
              LoginPage.route: (_) => const LoginPage(),
              SignupPage.route: (_) => const SignupPage(),
              DashboardPage.route: (_) => const DashboardPage(),
            },
          );
        },
      ),
    );
  }
}