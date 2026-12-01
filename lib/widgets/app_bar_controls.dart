import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Compact AppBar language switcher pill + Sunlight/Dark mode toggle.
class AppBarControls extends StatelessWidget {
  final AppPreferencesController preferences;

  const AppBarControls({
    super.key,
    required this.preferences,
  });

  String _shortLabel(String code) {
    switch (code) {
      case 'mr':
        return 'मरा';
      case 'hi':
        return 'हिं';
      default:
        return 'EN';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<String>(
          tooltip: l10n.preferredLanguageLabel,
          initialValue: preferences.languageCode,
          onSelected: (code) => preferences.setLanguage(code),
          itemBuilder: (ctx) => [
            PopupMenuItem(
              value: 'mr',
              child: Text(l10n.languageMarathi),
            ),
            PopupMenuItem(
              value: 'hi',
              child: Text(l10n.languageHindi),
            ),
            PopupMenuItem(
              value: 'en',
              child: Text(l10n.languageEnglish),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 16,
                  color: scheme.secondary,
                ),
                const SizedBox(width: 4),
                Text(
                  _shortLabel(preferences.languageCode),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: l10n.themeToggleTooltip,
          onPressed: preferences.toggleTheme,
          icon: Icon(
            isDark ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
            color: isDark ? AppTheme.warningAmber : scheme.primary,
          ),
        ),
      ],
    );
  }
}
