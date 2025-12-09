// main.dart (complete with all services)
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:smarthomeautomation/l10n/app_localizations.dart';
import 'package:smarthomeautomation/utils/logger.dart';

import 'screens/auth/login_page.dart';
import 'screens/auth/signup_page.dart';
import 'screens/home/home_page.dart';

import 'screens/home/add_device_page.dart';
import 'screens/profile/profile_page.dart';
import 'screens/profile/settings_page.dart';
import 'screens/profile/security_page.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_notifier.dart';
import 'providers/locale_notifier.dart';
import 'providers/user_provider.dart';
import 'providers/settings_provider.dart';
import 'services/firestore_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/storage_service.dart';
import 'services/shared_preferences_service.dart';
import 'services/connectivity_service.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// The entry point of the application.
///
/// Initializes Firebase, SharedPreferences, and Connectivity services.
/// Sets up the app structure with [MyApp], or [ErrorApp] on failure.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize logging
  AppLogger.info('App starting...');

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize SharedPreferences
    final sharedPreferences = SharedPreferencesService();
    await sharedPreferences.init();

    // Check initial connectivity
    final connectivity = ConnectivityService();
    await connectivity.initialize();

    if (!connectivity.isConnected) {
      AppLogger.warning('App started without internet connection');
    }

    runApp(MyApp(
      sharedPreferences: sharedPreferences,
    ));
  } catch (e, stack) {
    AppLogger.error('App initialization failed', error: e, stackTrace: stack);
    runApp(const ErrorApp());
  }
}

/// A fallback application widget displayed when initialization fails.
class ErrorApp extends StatelessWidget {
  const ErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Initialization Error',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Failed to initialize the app. Please check your connection and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => main(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The root widget of the application.
///
/// Configures [MultiProvider] to inject all services and providers into the widget tree.
/// Sets up routing, localization, and themes.
class MyApp extends StatelessWidget {
  final SharedPreferencesService sharedPreferences;

  const MyApp({
    super.key,
    required this.sharedPreferences,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Core Services
        Provider<SharedPreferencesService>(create: (_) => sharedPreferences),
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        Provider<FirebaseAuthService>(create: (_) => FirebaseAuthService()),
        Provider<StorageService>(create: (_) => StorageService()),
        Provider<ConnectivityService>(
          create: (_) => ConnectivityService()..initialize(),
        ),

        // Theme & Locale Providers
        ChangeNotifierProvider<ThemeNotifier>(
          create: (context) => ThemeNotifier(
            Provider.of<SharedPreferencesService>(context, listen: false),
          ),
        ),
        ChangeNotifierProvider<LocaleNotifier>(
          create: (context) => LocaleNotifier(
            Provider.of<SharedPreferencesService>(context, listen: false),
          ),
        ),

        // Auth Provider
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            Provider.of<FirebaseAuthService>(context, listen: false),
            Provider.of<FirestoreService>(context, listen: false),
            Provider.of<StorageService>(context, listen: false),
            Provider.of<SharedPreferencesService>(context, listen: false),
          ),
        ),

        // User Provider
        ChangeNotifierProxyProvider<AuthProvider, UserProvider>(
          create: (context) => UserProvider(
            Provider.of<FirestoreService>(context, listen: false),
            Provider.of<StorageService>(context, listen: false),
            Provider.of<SharedPreferencesService>(context, listen: false),
          ),
          update: (context, auth, userProvider) {
            userProvider?.updateUser(auth.currentUser);
            return userProvider!;
          },
        ),
        // Settings Provider
        ChangeNotifierProxyProvider<AuthProvider, SettingsProvider>(
          create: (context) => SettingsProvider(
            Provider.of<FirestoreService>(context, listen: false),
          ),
          update: (context, auth, settingsProvider) {
            if (auth.currentUser != null && settingsProvider != null) {
              settingsProvider.loadSettings(auth.currentUser!.id);
            }
            return settingsProvider!;
          },
        ),
      ],
      child: Consumer2<ThemeNotifier, LocaleNotifier>(
        builder: (context, themeNotifier, localeNotifier, _) {
          return MaterialApp(
            title: 'Smart Home Automation',
            theme: themeNotifier.getTheme(context),
            darkTheme: themeNotifier.darkTheme(context),
            themeMode: themeNotifier.themeMode,
            locale: localeNotifier.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AuthWrapper(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/signup': (context) => const SignUpForm(),
              '/home': (context) => const HomePage(),
              '/add-device': (context) => const AddDevicePage(),
              '/profile': (context) => const ProfilePage(),
              '/settings': (context) => const SettingsPage(),
              '/security': (context) => const SecurityPage(),
            },
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(
                      1.0), // Prevent system font scaling
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}

/// A widget that decides whether to show the [HomePage] or [LoginPage].
///
/// It restores the user session on startup and navigates accordingly.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSession();
    });
  }

  /// Checks for an existing user session and navigates to Home or Login.
  Future<void> _checkSession() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    await authProvider.restoreSession();

    if (mounted) {
      if (authProvider.isLoggedIn) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
