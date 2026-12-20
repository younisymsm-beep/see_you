import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/auth_service.dart';
import 'screens/auth_screen.dart';
import 'screens/main_nav_screen.dart';
import 'theme/app_theme.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final prefs = await SharedPreferences.getInstance();
  final langCode = prefs.getString('app_lang') ?? 'ar';
  runApp(SeeYouApp(initialLang: langCode));
}

class SeeYouApp extends StatefulWidget {
  final String initialLang;
  const SeeYouApp({super.key, required this.initialLang});

  static void setLocale(BuildContext context, String langCode) {
    final state = context.findAncestorStateOfType<_SeeYouAppState>();
    state?.changeLocale(langCode);
  }

  @override
  State<SeeYouApp> createState() => _SeeYouAppState();
}

class _SeeYouAppState extends State<SeeYouApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = Locale(widget.initialLang);
  }

  void changeLocale(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', langCode);
    setState(() => _locale = Locale(langCode));
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'see you',
      theme: AppTheme.darkTheme,
      locale: _locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('tr'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: user != null ? const MainNavScreen() : const AuthScreen(),
    );
  }
}
