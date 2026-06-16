import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:sakina_app/l10n/app_localizations.dart';
import 'package:sakina_app/theme/app_theme.dart';
import 'package:sakina_app/screens/home_screen.dart';
import 'package:sakina_app/screens/insights_screen.dart';
import 'package:sakina_app/screens/radar_screen.dart';
import 'package:sakina_app/screens/profile_screen.dart';
import 'package:sakina_app/screens/auth_screen.dart';
import 'package:sakina_app/services/api_client.dart';
import 'package:sakina_app/services/app_state.dart';
import 'package:sakina_app/widgets/pill_nav_bar.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
final ValueNotifier<Locale> localeNotifier = ValueNotifier(const Locale('en'));

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  await apiClient.init();

  runApp(SakinaApp(apiClient: apiClient));
}

class SakinaApp extends StatelessWidget {
  final ApiClient apiClient;

  const SakinaApp({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(apiClient),
      child: ValueListenableBuilder<Locale>(
        valueListenable: localeNotifier,
        builder: (_, Locale locale, child) {
          return ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (_, ThemeMode currentMode, child) {
              return MaterialApp(
                title: 'Sakina Digital Twin',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme(locale),
                darkTheme: AppTheme.darkTheme(locale),
                themeMode: currentMode,
                locale: locale,
                localizationsDelegates: const [
                  AppLocalizationsDelegate(),
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('en'),
                  Locale('ar'),
                ],
                home: const _AppEntry(),
              );
            },
          );
        },
      ),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    switch (appState.loadState) {
      case AppLoadState.initializing:
        return const _SplashScreen();
      case AppLoadState.authenticated:
        return const MainShell();
      case AppLoadState.unauthenticated:
        return const AuthScreen();
    }
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 64, color: primary),
            const SizedBox(height: 24),
            CircularProgressIndicator(color: primary),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).get('sakinaAi'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const InsightsScreen(),
    const RadarScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _pages[_currentIndex],
          Align(
            alignment: Alignment.bottomCenter,
            child: PillNavBar(
              selectedIndex: _currentIndex,
              onItemSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
