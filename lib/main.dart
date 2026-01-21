import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'screens/splash_screen.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  try {
    debugPrint('=== App Initialization Started ===');
    WidgetsFlutterBinding.ensureInitialized();
    debugPrint('Flutter binding initialized');

    try {
      await dotenv.load(fileName: ".env");
      debugPrint('.env file loaded successfully');
    } catch (e) {
      debugPrint('Warning: .env file not found or error loading: $e');
      // Continue anyway - Supabase might still work with empty strings
    }

    final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

    debugPrint('Supabase URL: ${supabaseUrl.isNotEmpty ? "Found" : "Empty"}');
    debugPrint('Supabase Key: ${supabaseKey.isNotEmpty ? "Found" : "Empty"}');

    if (supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty) {
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
      debugPrint('Supabase initialized successfully');
    } else {
      debugPrint(
        'Warning: Supabase credentials missing, app may not work properly',
      );
    }

    debugPrint('=== Starting MyApp ===');
    runApp(const MyApp());
  } catch (e, stackTrace) {
    debugPrint('=== CRITICAL ERROR during app initialization ===');
    debugPrint('Error: $e');
    debugPrint('Stack trace: $stackTrace');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Erreur de démarrage',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$e',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title: 'EduExchange',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            locale: languageProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return ConnectivityWrapper(
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(themeProvider.textScale),
                  ),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

class ConnectivityWrapper extends StatefulWidget {
  final Widget child;
  const ConnectivityWrapper({super.key, required this.child});

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  ConnectivityService? _connectivityService;
  bool? _wasOnline;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final service = Provider.of<ConnectivityService>(context, listen: false);
    if (_connectivityService != service) {
      _connectivityService?.removeListener(_onConnectivityChange);
      _connectivityService = service;
      _connectivityService?.addListener(_onConnectivityChange);

      // Initial check
      if (_wasOnline == null) {
        _wasOnline = service.isOnline;
        if (!_wasOnline!) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showOfflineSnackBar();
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _connectivityService?.removeListener(_onConnectivityChange);
    super.dispose();
  }

  void _onConnectivityChange() {
    if (!mounted || _connectivityService == null) return;

    final isOnline = _connectivityService!.isOnline;

    // Only notify if state definitely changed or we are forcing an update
    if (_wasOnline != isOnline) {
      _wasOnline = isOnline;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();

      if (isOnline) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Connexion rétablie'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _showOfflineSnackBar();
      }
    }
  }

  void _showOfflineSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pas de connexion internet'),
        backgroundColor: Colors.red,
        duration: Duration(days: 365), // Persistent
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
