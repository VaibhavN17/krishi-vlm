import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// First-launch 3-card language selector (`मराठी` / `हिंदी` / `English`).
class LanguageSelectionScreen extends StatefulWidget {
  final AppPreferencesController preferences;

  const LanguageSelectionScreen({
    super.key,
    required this.preferences,
  });

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.preferences.languageCode;
  }

  Future<void> _selectAndPreview(String code) async {
    setState(() => _selectedCode = code);
    await widget.preferences.setLanguage(code, markSelected: false);
  }

  Future<void> _confirm() async {
    await widget.preferences.setLanguage(_selectedCode, markSelected: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.themeToggleTooltip,
                    onPressed: widget.preferences.toggleTheme,
                    icon: Icon(
                      isDark
                          ? Icons.wb_sunny_rounded
                          : Icons.dark_mode_rounded,
                      color: isDark
                          ? AppTheme.warningAmber
                          : scheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                l10n.chooseLanguageTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.chooseLanguageSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _LanguageOptionCard(
                      code: 'mr',
                      nativeTitle: 'मराठी',
                      subtitle: 'महाराष्ट्र ऊस रोग सल्ला, आवाज आणि गुंठा कॅल्क्युलेटर',
                      badge: 'MR',
                      selected: _selectedCode == 'mr',
                      onTap: () => _selectAndPreview('mr'),
                    ),
                    const SizedBox(height: 14),
                    _LanguageOptionCard(
                      code: 'hi',
                      nativeTitle: 'हिंदी',
                      subtitle: 'गन्ना रोग पहचान, आवाज़ सलाह और एकड़/गुंठा मात्रा',
                      badge: 'HI',
                      selected: _selectedCode == 'hi',
                      onTap: () => _selectAndPreview('hi'),
                    ),
                    const SizedBox(height: 14),
                    _LanguageOptionCard(
                      code: 'en',
                      nativeTitle: 'English',
                      subtitle: 'Sugarcane leaf AI diagnosis, voice & spray guide',
                      badge: 'EN',
                      selected: _selectedCode == 'en',
                      onTap: () => _selectAndPreview('en'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _confirm,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(l10n.continueLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String code;
  final String nativeTitle;
  final String subtitle;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.code,
    required this.nativeTitle,
    required this.subtitle,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final border = selected
        ? scheme.primary
        : Theme.of(context).dividerColor;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.13)
              : scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: selected ? 2.2 : 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? scheme.primary
                    : scheme.secondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: selected ? scheme.onPrimary : scheme.secondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nativeTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? scheme.primary : Theme.of(context).hintColor,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}
