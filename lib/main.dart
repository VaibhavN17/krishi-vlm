import 'package:flutter/material.dart';
import 'controllers/app_preferences_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'screens/language_selection_screen.dart';
import 'services/auth_service.dart';
import 'services/remote_sync_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SugarcaneLeafApp());
}

/// Root application widget wiring trilingual localization, Sunlight/Dark themes,
/// local-first SQLite + remote sync, and Language -> Auth -> HomeShell workflow.
class SugarcaneLeafApp extends StatefulWidget {
  const SugarcaneLeafApp({super.key});

  @override
  State<SugarcaneLeafApp> createState() => _SugarcaneLeafAppState();
}

class _SugarcaneLeafAppState extends State<SugarcaneLeafApp>
    with WidgetsBindingObserver {
  final AppPreferencesController _preferences = AppPreferencesController();
  final StorageService _storageService = StorageService();
  late final RemoteSyncService _syncService;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncService = RemoteSyncService(storageService: _storageService);
    _authService = AuthService(
      storageService: _storageService,
      syncService: _syncService,
    );
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _preferences.load();
    await _authService.restoreSession();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _authService.isLoggedIn) {
      _syncService.syncPending(userId: _authService.currentUser?.id);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _preferences.dispose();
    _authService.dispose();
    _syncService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_preferences, _authService]),
      builder: (context, _) {
        final ready = _preferences.isLoaded && _authService.isInitialized;
        final Widget home;
        if (!ready) {
          home = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (!_preferences.hasSelectedLanguage) {
          home = LanguageSelectionScreen(preferences: _preferences);
        } else if (!_authService.isLoggedIn) {
          home = AuthScreen(
            preferences: _preferences,
            authService: _authService,
          );
        } else {
          home = HomeShell(
            key: ValueKey(_authService.currentUser!.id),
            preferences: _preferences,
            authService: _authService,
            storageService: _storageService,
            syncService: _syncService,
          );
        }

        return MaterialApp(
          title: 'Sugarcane Leaf Doctor',
          debugShowCheckedModeBanner: false,
          locale: _preferences.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _preferences.themeMode,
          home: home,
        );
      },
    );
  }
}
