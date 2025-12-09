// widgets/language_selector.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_notifier.dart';
import '../l10n/app_localizations.dart';

/// A widget for selecting the application language.
///
/// Displays a list of languages with flags and native names.
/// Can show a label and supports a dense mode.
class LanguageSelector extends StatefulWidget {
  final bool showLabel;
  final bool dense;
  final EdgeInsetsGeometry? padding;
  final ValueChanged<String>? onLanguageChanged;

  /// A widget for selecting the application language.
  ///
  /// Displays a list of languages with flags and native names.
  /// [showLabel]: Whether to show the "Language" label above the selector.
  /// [dense]: If true, uses smaller padding.
  const LanguageSelector({
    super.key,
    this.showLabel = true,
    this.dense = false,
    this.padding,
    this.onLanguageChanged,
  });

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  Map<String, Map<String, String>> _getLanguages(BuildContext context) {
    return {
      'en': {
        'name': AppLocalizations.of(context)!.english,
        'nativeName': 'English',
        'flag': '🇺🇸',
      },
      'ar': {
        'name': AppLocalizations.of(context)!.arabic,
        'nativeName': 'العربية',
        'flag': '🇸🇦',
      },
      'fr': {
        'name': AppLocalizations.of(context)!.french,
        'nativeName': 'Français',
        'flag': '🇫🇷',
      },
      'es': {
        'name': AppLocalizations.of(context)!.spanish,
        'nativeName': 'Español',
        'flag': '🇪🇸',
      },
      'de': {
        'name': AppLocalizations.of(context)!.german,
        'nativeName': 'Deutsch',
        'flag': '🇩🇪',
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final localeNotifier = Provider.of<LocaleNotifier>(context);
    final currentLanguage = localeNotifier.locale?.languageCode ?? 'en';
    final languages = _getLanguages(context);
    final currentLanguageInfo = languages[currentLanguage] ?? languages['en']!;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showLabel) ...[
            Text(
              l10n.language,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 8),
          ],
          GestureDetector(
            onTap: _showLanguageSelectionDialog,
            child: Container(
              width: double.infinity,
              padding: widget.dense
                  ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade400,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey.shade900
                    : Colors.grey.shade50,
              ),
              child: Row(
                children: [
                  // Flag
                  Text(
                    currentLanguageInfo['flag']!,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 12),
                  // Language name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentLanguageInfo['name']!,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        if (!widget.dense) ...[
                          const SizedBox(height: 2),
                          Text(
                            currentLanguageInfo['nativeName']!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Dropdown arrow
                  Icon(
                    Icons.arrow_drop_down,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLanguageSelectionDialog() async {
    final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
    String? selectedLanguage = localeNotifier.locale?.languageCode;
    final l10n = AppLocalizations.of(context)!;
    final languages = _getLanguages(context);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.language),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: languages.entries.map((entry) {
              final languageCode = entry.key;
              final languageInfo = entry.value;
              final isSelected = selectedLanguage == languageCode;

              return ListTile(
                leading: Text(
                  languageInfo['flag']!,
                  style: const TextStyle(fontSize: 20),
                ),
                title: Text(languageInfo['name']!),
                subtitle: Text(languageInfo['nativeName']!),
                trailing: isSelected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  selectedLanguage = languageCode;
                  Navigator.pop(context, selectedLanguage);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    ).then((selectedLanguage) {
      if (selectedLanguage != null && selectedLanguage is String) {
        _changeLanguage(selectedLanguage);
      }
    });
  }

  Future<void> _changeLanguage(String languageCode) async {
    final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);

    try {
      await localeNotifier.setLocale(Locale(languageCode));
      widget.onLanguageChanged?.call(languageCode);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.languageChangedTo(
                _getLanguages(context)[languageCode]?['name'] ?? 'Unknown')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!
                .failedToChangeLanguage(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// A compact language selector (icon only) suitable for AppBars.
class CompactLanguageSelector extends StatelessWidget {
  final double iconSize;
  final Color? iconColor;

  const CompactLanguageSelector({
    super.key,
    this.iconSize = 24,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final localeNotifier = Provider.of<LocaleNotifier>(context);
    final l10n = AppLocalizations.of(context)!;
    //final currentLanguage = localeNotifier.locale?.languageCode ?? 'en';

    return PopupMenuButton<String>(
      icon: Icon(
        Icons.language,
        size: iconSize,
        color: iconColor,
      ),
      onSelected: (languageCode) {
        localeNotifier.setLocale(Locale(languageCode));
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'en',
          child: Row(
            children: [
              const Text('🇺🇸'),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.english),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'ar',
          child: Row(
            children: [
              const Text('🇸🇦'),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.arabic),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'fr',
          child: Row(
            children: [
              const Text('🇫🇷'),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.french),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'es',
          child: Row(
            children: [
              const Text('🇪🇸'),
              const SizedBox(width: 8),
              Text(AppLocalizations.of(context)!.spanish),
            ],
          ),
        ),
      ],
      tooltip: l10n.language,
    );
  }
}

/// A Row of clickable flags for quick language switching.
class FlagLanguageSelector extends StatelessWidget {
  final double flagSize;
  final ValueChanged<String>? onLanguageChanged;

  const FlagLanguageSelector({
    super.key,
    this.flagSize = 32,
    this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final localeNotifier = Provider.of<LocaleNotifier>(context);
    final currentLanguage = localeNotifier.locale?.languageCode ?? 'en';

    final languages = {
      'en': '🇺🇸',
      'ar': '🇸🇦',
      'fr': '🇫🇷',
      'es': '🇪🇸',
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: languages.entries.map((entry) {
        final isSelected = currentLanguage == entry.key;
        return GestureDetector(
          onTap: () {
            localeNotifier.setLocale(Locale(entry.key));
            onLanguageChanged?.call(entry.key);
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: isSelected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              entry.value,
              style: TextStyle(fontSize: flagSize),
            ),
          ),
        );
      }).toList(),
    );
  }
}
