import 'package:material_ui/material_ui.dart';

import 'models/models.dart';
import 'screens/guide_screen.dart';
import 'screens/home_screen.dart';
import 'screens/inspect_screen.dart';
import 'screens/inspection_detail_screen.dart';
import 'screens/login_screen.dart';
import 'screens/playgrounds_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/registration_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/settings_sheet.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/safety_store.dart';
import 'theme/app_theme.dart';

class PlaygroundLensApp extends StatefulWidget {
  const PlaygroundLensApp({
    super.key,
    required this.store,
    this.showSplash = true,
    this.showWelcome,
  });

  final SafetyStore store;
  final bool showSplash;
  final bool? showWelcome;

  @override
  State<PlaygroundLensApp> createState() => _PlaygroundLensAppState();
}

class _PlaygroundLensAppState extends State<PlaygroundLensApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;
  late bool _showingSplash = widget.showSplash;
  late bool _showingWelcome =
      widget.showWelcome ?? !widget.store.hasCompletedOnboarding;

  void _openInspection(InspectionRecord record) {
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => InspectionDetailScreen(
          store: widget.store,
          record: record,
        ),
      ),
    );
  }

  void _openLogin() {
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => LoginScreen(
          store: widget.store,
          onAuthenticated: () {
            _navigatorKey.currentState!.popUntil((route) => route.isFirst);
            setState(() => _showingWelcome = false);
          },
          onOpenRegister: () {
            _navigatorKey.currentState!.pop();
            _openRegistration();
          },
        ),
      ),
    );
  }

  void _openRegistration() {
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => RegistrationScreen(
          store: widget.store,
          onRegistered: () {
            _navigatorKey.currentState!.popUntil((route) => route.isFirst);
            setState(() => _showingWelcome = false);
          },
          onOpenLogin: () {
            _navigatorKey.currentState!.pop();
            _openLogin();
          },
        ),
      ),
    );
  }

  void _openPlaygrounds() {
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => PlaygroundsScreen(store: widget.store),
      ),
    );
  }

  void _openGuide() {
    _navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Safety Guide & Tools')),
          body: const GuideScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final openCount = widget.store.openHazardCount;
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'PlaygroundLens',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.store.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _showingSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onFinished: () {
                      if (mounted) setState(() => _showingSplash = false);
                    },
                  )
                : _showingWelcome
                ? WelcomeScreen(
                    key: const ValueKey('welcome'),
                    onGetStarted: () {
                      widget.store.completeOnboarding();
                      setState(() => _showingWelcome = false);
                    },
                    onLogin: _openLogin,
                    onRegister: _openRegistration,
                  )
                : Builder(
                    key: const ValueKey('main_shell'),
                    builder: (scaffoldContext) => Scaffold(
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  HomeScreen(
                    store: widget.store,
                    onStartInspection: () => setState(() => _selectedIndex = 1),
                    onOpenHazards: () => setState(() => _selectedIndex = 2),
                    onOpenInspection: _openInspection,
                    onOpenPlaygrounds: _openPlaygrounds,
                    onOpenSettings: () => showSettingsSheet(
                      scaffoldContext,
                      widget.store,
                      onShowWelcome: () =>
                          setState(() => _showingWelcome = true),
                    ),
                  ),
                  InspectScreen(
                    store: widget.store,
                    onInspectionSaved: (record) {
                      setState(() => _selectedIndex = 0);
                      _openInspection(record);
                    },
                  ),
                  ReportsScreen(
                    store: widget.store,
                    onOpenInspection: _openInspection,
                    onStartInspection: () => setState(() => _selectedIndex = 1),
                  ),
                  ProfileScreen(
                    store: widget.store,
                    onOpenPlaygrounds: _openPlaygrounds,
                    onOpenGuide: _openGuide,
                    onOpenLogin: _openLogin,
                    onOpenRegister: _openRegistration,
                    onShowWelcome: () => setState(() => _showingWelcome = true),
                    onLogout: () => setState(() {
                      _selectedIndex = 0;
                      _showingWelcome = true;
                    }),
                  ),
                ],
              ),
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: scaffoldContext.safetyColors.subtleBorder,
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _selectedIndex = index),
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.fact_check_outlined),
                      selectedIcon: Icon(Icons.fact_check_rounded),
                      label: 'Inspection',
                    ),
                    NavigationDestination(
                      icon: Badge.count(
                        count: openCount,
                        isLabelVisible: openCount > 0,
                        child: const Icon(Icons.analytics_outlined),
                      ),
                      selectedIcon: Badge.count(
                        count: openCount,
                        isLabelVisible: openCount > 0,
                        child: const Icon(Icons.analytics_rounded),
                      ),
                      label: 'Reports',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        );
      },
    );
  }
}
