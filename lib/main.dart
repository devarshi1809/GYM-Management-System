// Clean app entry
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/member_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/tab_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/home_scaffold.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
  ChangeNotifierProvider(create: (_) => ThemeProvider()),
  ChangeNotifierProvider(create: (_) => MemberProvider()..loadMembers()),
  ChangeNotifierProvider(create: (_) => TabProvider()),
      ],
      child: Consumer<ThemeProvider>(builder: (context, themeProv, _) {
        return MaterialApp(
          title: 'Gym Management',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeProv.isDark ? ThemeMode.dark : ThemeMode.light,
          home: const SplashScreen(),
          routes: {'/home': (_) => const HomeScaffold()},
        );
      }),
    );
  }
}

