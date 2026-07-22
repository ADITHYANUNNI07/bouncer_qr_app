import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bouncer_qr_app/data/network/api_wrapper.dart';
import 'package:bouncer_qr_app/data/repositories/auth_repository.dart';
import 'package:bouncer_qr_app/providers/provider.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:bouncer_qr_app/utilities/size_config.dart';
import 'package:bouncer_qr_app/utilities/utilities.dart';

final GlobalKey<NavigatorState> kNavigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionManager.instance.init();

  // Initialize Android-specific theme manager
  await AndroidThemeManager.initialize();

  final api = ApiWrapper(StringConstants.baseUrl);
  final sessionManager = SessionManager.instance;
  final authRepository = AuthRepository(api, sessionManager);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository, sessionManager),
        ),
        ChangeNotifierProvider(
          create: (_) => EventProvider(api, sessionManager),
        ),
        ChangeNotifierProvider(create: (_) => NavItemProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: Utility.hideKeyboard,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      color: AppColors.primaryColor,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: AppPages.router,
    ),
  );
}
