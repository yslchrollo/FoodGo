import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'models/user_model.dart';
import 'providers/app_state.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/vendor/vendor_shell.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const FoodGoApp(),
    ),
  );
}

class FoodGoApp extends StatelessWidget {
  const FoodGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;

    Widget home;
    if (user == null) {
      home = const LoginScreen();
    } else {
      switch (user.role) {
        case UserRole.customer:
          home = const CustomerShell();
        case UserRole.vendor:
          home = const VendorShell();
        case UserRole.admin:
          home = const AdminShell();
      }
    }

    return MaterialApp(
      title: 'FoodGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: home,
    );
  }
}
