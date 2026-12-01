import 'package:flutter/material.dart';
import 'controllers/app_preferences_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_shell.dart';
import 'screens/language_selection_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SugarcaneLeafApp());
}

/// Root application widget wiring trilingual localization and Sunlight/Dark themes.
class SugarcaneLeafApp extends StatefulWidget {
  const SugarcaneLeafApp({super.key});

  @override
  State<SugarcaneLeafApp> createState() => _SugarcaneLeafAppState();
}

class _SugarcaneLeafAppState extends State<SugarcaneLeafApp> {
  final AppPreferencesController _preferences = AppPreferencesController();

  @override
  void initState() {
    super.initState();
    _preferences.load();
  }

  @override
  void dispose() {
    _preferences.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preferences,
      builder: (context, _) {
        return MaterialApp(
          title: 'Sugarcane Leaf Doctor',
          debugShowCheckedModeBanner: false,
          locale: _preferences.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _preferences.themeMode,
          home: !_preferences.isLoaded
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : (_preferences.hasSelectedLanguage
                  ? HomeShell(preferences: _preferences)
                  : LanguageSelectionScreen(preferences: _preferences)),
        );
      },
    );
  }
}
