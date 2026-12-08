import 'package:daymark/pages/main_pages/home.dart';
import 'package:daymark/pages/onboarding_pages/account_setup_page.dart';
import 'package:daymark/pages/onboarding_pages/welcome_page.dart';
import 'package:daymark/storage/local_session_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final destination = await LocalSessionStorage.instance.getStartDestination();
  runApp(MainApp(destination: destination));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.destination});

  final AppStartDestination destination;

  @override
  Widget build(BuildContext context) {
    final darkTheme = ThemeData.dark();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: darkTheme.copyWith(
        canvasColor: AppColors.background,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: darkTheme.colorScheme.copyWith(
          surface: AppColors.background,
        ),
      ),
      home: switch (destination) {
        AppStartDestination.welcome => const WelcomePage(),
        AppStartDestination.accountSetup => const AccountSetupPage(),
        AppStartDestination.home => const HomeScreen(),
      },
    );
  }
}
