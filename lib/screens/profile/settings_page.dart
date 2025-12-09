// screens/profile/settings_page.dart
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/theme_notifier.dart';
import '../../providers/locale_notifier.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';

/// The global application settings page.
///
/// Groups settings into sections:
/// - Appearance (Theme, Language)
/// - App Settings (Notifications, Units/Formats, Privacy)
/// - Support (Help, Bug Report, Rating)
/// - About (Version, Terms, Privacy Policy)
/// - Account (Reset Settings, Logout, Delete)
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Loads the user's settings from the [SettingsProvider].
  void _loadSettings() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      settingsProvider.loadSettings(authProvider.currentUser!.id);
    }
  }

  /// Launches the default email client to contact support.
  Future<void> _sendSupportEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'csalameh131@gmail.com',
      queryParameters: {
        'subject': 'Smart Home App Support Request',
        'body': 'Hello Support Team,\n\nI need assistance with:',
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context)!.couldNotLaunchEmail)),
        );
      }
    }
  }

  /// Shows a dialog to configure push, email, and SMS notifications.
  Future<void> _showNotificationSettings(BuildContext context) async {
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final settings = settingsProvider.settings;

    if (settings == null) return;

    bool pushNotifications = settings.pushNotifications;
    bool emailNotifications = settings.emailNotifications;
    bool smsNotifications = settings.smsNotifications;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.notificationSettings),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.pushNotifications),
                subtitle: Text(
                    AppLocalizations.of(context)!.pushNotificationsSubtitle),
                value: pushNotifications,
                onChanged: (value) => setState(() => pushNotifications = value),
              ),
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.emailNotifications),
                subtitle: Text(
                    AppLocalizations.of(context)!.emailNotificationsSubtitle),
                value: emailNotifications,
                onChanged: (value) =>
                    setState(() => emailNotifications = value),
              ),
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.smsNotifications),
                subtitle: Text(
                    AppLocalizations.of(context)!.smsNotificationsSubtitle),
                value: smsNotifications,
                onChanged: (value) => setState(() => smsNotifications = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                settingsProvider.updateNotificationSettings(
                  pushNotifications: pushNotifications,
                  emailNotifications: emailNotifications,
                  smsNotifications: smsNotifications,
                );
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows a dialog to configure units (temp, distance) and formats (time, date).
  Future<void> _showUnitPreferences(BuildContext context) async {
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final settings = settingsProvider.settings;

    if (settings == null) return;

    String temperatureUnit = settings.temperatureUnit;
    String distanceUnit = settings.distanceUnit;
    String timeFormat = settings.timeFormat;
    String dateFormat = settings.dateFormat;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.unitPreferences),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Temperature Unit
                ListTile(
                  title: Text(AppLocalizations.of(context)!.temperatureUnit),
                  subtitle: Text(temperatureUnit == 'celsius'
                      ? '${AppLocalizations.of(context)!.celsius} (°C)'
                      : '${AppLocalizations.of(context)!.fahrenheit} (°F)'),
                  trailing: DropdownButton<String>(
                    value: temperatureUnit,
                    items: [
                      DropdownMenuItem(
                          value: 'celsius',
                          child: Text(AppLocalizations.of(context)!.celsius)),
                      DropdownMenuItem(
                          value: 'fahrenheit',
                          child:
                              Text(AppLocalizations.of(context)!.fahrenheit)),
                    ],
                    onChanged: (value) =>
                        setState(() => temperatureUnit = value!),
                  ),
                ),
                // Distance Unit
                ListTile(
                  title: Text(AppLocalizations.of(context)!.distanceUnit),
                  subtitle: Text(distanceUnit == 'metric'
                      ? '${AppLocalizations.of(context)!.metric} (km)'
                      : '${AppLocalizations.of(context)!.imperial} (mi)'),
                  trailing: DropdownButton<String>(
                    value: distanceUnit,
                    items: [
                      DropdownMenuItem(
                          value: 'metric',
                          child: Text(AppLocalizations.of(context)!.metric)),
                      DropdownMenuItem(
                          value: 'imperial',
                          child: Text(AppLocalizations.of(context)!.imperial)),
                    ],
                    onChanged: (value) => setState(() => distanceUnit = value!),
                  ),
                ),
                // Time Format
                ListTile(
                  title: Text(AppLocalizations.of(context)!.timeFormat),
                  subtitle: Text(timeFormat == '24h'
                      ? '24-hour format'
                      : '12-hour format'),
                  trailing: DropdownButton<String>(
                    value: timeFormat,
                    items: const [
                      DropdownMenuItem(value: '24h', child: Text('24-hour')),
                      DropdownMenuItem(value: '12h', child: Text('12-hour')),
                    ],
                    onChanged: (value) => setState(() => timeFormat = value!),
                  ),
                ),
                // Date Format
                ListTile(
                  title: Text(AppLocalizations.of(context)!.dateFormat),
                  subtitle: Text(_getDateFormatDescription(dateFormat)),
                  trailing: DropdownButton<String>(
                    value: dateFormat,
                    items: const [
                      DropdownMenuItem(
                          value: 'dd/mm/yyyy', child: Text('DD/MM/YYYY')),
                      DropdownMenuItem(
                          value: 'mm/dd/yyyy', child: Text('MM/DD/YYYY')),
                      DropdownMenuItem(
                          value: 'yyyy-mm-dd', child: Text('YYYY-MM-DD')),
                      DropdownMenuItem(
                          value: 'dd-mm-yyyy', child: Text('DD-MM-YYYY')),
                    ],
                    onChanged: (value) => setState(() => dateFormat = value!),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                settingsProvider.updateUnitPreferences(
                  temperatureUnit: temperatureUnit,
                  distanceUnit: distanceUnit,
                  timeFormat: timeFormat,
                  dateFormat: dateFormat,
                );
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  String _getDateFormatDescription(String format) {
    switch (format) {
      case 'dd/mm/yyyy':
        return 'DD/MM/YYYY';
      case 'mm/dd/yyyy':
        return 'MM/DD/YYYY';
      case 'yyyy-mm-dd':
        return 'YYYY-MM-DD';
      case 'dd-mm-yyyy':
        return 'DD-MM-YYYY';
      default:
        return 'DD/MM/YYYY';
    }
  }

  /// Shows a dialog to configure privacy settings (analytics, crash reporting, etc.).
  Future<void> _showPrivacySettings(BuildContext context) async {
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    final settings = settingsProvider.settings;

    if (settings == null) return;

    bool dataUsageTracking = settings.dataUsageTracking;
    bool crashReporting = settings.crashReporting;
    bool analyticsEnabled = settings.analyticsEnabled;
    bool locationServices = settings.locationServices;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.privacySettings),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.dataUsageTracking),
                subtitle: Text(
                    AppLocalizations.of(context)!.dataUsageTrackingSubtitle),
                value: dataUsageTracking,
                onChanged: (value) => setState(() => dataUsageTracking = value),
              ),
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.crashReporting),
                subtitle:
                    Text(AppLocalizations.of(context)!.crashReportingSubtitle),
                value: crashReporting,
                onChanged: (value) => setState(() => crashReporting = value),
              ),
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.analytics),
                subtitle: Text(AppLocalizations.of(context)!.analyticsSubtitle),
                value: analyticsEnabled,
                onChanged: (value) => setState(() => analyticsEnabled = value),
              ),
              SwitchListTile(
                title: Text(AppLocalizations.of(context)!.locationServices),
                subtitle: Text(
                    AppLocalizations.of(context)!.locationServicesSubtitle),
                value: locationServices,
                onChanged: (value) => setState(() => locationServices = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                settingsProvider.updatePrivacySettings(
                  dataUsageTracking: dataUsageTracking,
                  crashReporting: crashReporting,
                  analyticsEnabled: analyticsEnabled,
                  locationServices: locationServices,
                );
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows a dialog to select the app theme (System, Light, Dark).
  Future<void> _showThemeDialog(BuildContext context) async {
    final themeNotifier = Provider.of<ThemeNotifier>(context, listen: false);
    String? selectedTheme;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectTheme),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(
                  title: Text(AppLocalizations.of(context)!.systemDefault),
                  value: 'system',
                  groupValue: selectedTheme ??
                      (themeNotifier.useSystemTheme
                          ? 'system'
                          : (themeNotifier.isDarkMode ? 'dark' : 'light')),
                  onChanged: (value) {
                    setState(() => selectedTheme = value);
                  },
                ),
                RadioListTile(
                  title: Text(AppLocalizations.of(context)!.lightTheme),
                  value: 'light',
                  groupValue: selectedTheme ??
                      (themeNotifier.useSystemTheme
                          ? 'system'
                          : (themeNotifier.isDarkMode ? 'dark' : 'light')),
                  onChanged: (value) {
                    setState(() => selectedTheme = value);
                  },
                ),
                RadioListTile(
                  title: Text(AppLocalizations.of(context)!.darkTheme),
                  value: 'dark',
                  groupValue: selectedTheme ??
                      (themeNotifier.useSystemTheme
                          ? 'system'
                          : (themeNotifier.isDarkMode ? 'dark' : 'light')),
                  onChanged: (value) {
                    setState(() => selectedTheme = value);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (selectedTheme != null) {
                switch (selectedTheme) {
                  case 'system':
                    themeNotifier.resetToSystemTheme();
                    break;
                  case 'light':
                    themeNotifier.setTheme(false);
                    break;
                  case 'dark':
                    themeNotifier.setTheme(true);
                    break;
                }
              }
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
  }

  /// Shows a dialog to select the app language.
  Future<void> _showLanguageDialog(BuildContext context) async {
    final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
    String? selectedLanguage;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.language),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(
                  title: Text(AppLocalizations.of(context)!.english),
                  value: 'en',
                  groupValue:
                      selectedLanguage ?? localeNotifier.locale?.languageCode,
                  onChanged: (value) {
                    setState(() => selectedLanguage = value);
                  },
                ),
                RadioListTile(
                  title: Text(AppLocalizations.of(context)!.arabic),
                  value: 'ar',
                  groupValue:
                      selectedLanguage ?? localeNotifier.locale?.languageCode,
                  onChanged: (value) {
                    setState(() => selectedLanguage = value);
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (selectedLanguage != null) {
                localeNotifier.setLocale(Locale(selectedLanguage!));
              }
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
  }

  /// Resets all settings to their default values after user confirmation.
  Future<void> _resetSettingsToDefault() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.resetSettings),
        content: Text(
          AppLocalizations.of(context)!.areYouSureReset,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.reset),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);

      if (authProvider.currentUser != null) {
        await settingsProvider.resetToDefaults(authProvider.currentUser!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(AppLocalizations.of(context)!.settingsReset)),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final localeNotifier = Provider.of<LocaleNotifier>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: settingsProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // Appearance Settings
                _SettingsSection(
                  title: l10n.appearance, // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.palette,
                      title: l10n.theme, // Consider adding to l10n
                      subtitle: themeNotifier.getThemeName(),
                      onTap: () => _showThemeDialog(context),
                    ),
                    _SettingsTile(
                      icon: Icons.language,
                      title: l10n.language,
                      subtitle: localeNotifier.getLanguageName(),
                      onTap: () => _showLanguageDialog(context),
                    ),
                  ],
                ),
                // App Settings
                _SettingsSection(
                  title: l10n.appSettings, // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.notifications,
                      title: l10n.notifications, // Consider adding to l10n
                      subtitle: settingsProvider
                                  .settings?.hasAnyNotificationsEnabled ==
                              true
                          ? '${settingsProvider.settings?.enabledNotificationTypes.length} types enabled'
                          : 'All notifications disabled',
                      onTap: () => _showNotificationSettings(context),
                    ),
                    _SettingsTile(
                      icon: Icons.straighten,
                      title: l10n.unitsAndFormat, // Consider adding to l10n
                      subtitle:
                          '${settingsProvider.settings?.temperatureUnit.toUpperCase()}, '
                          '${settingsProvider.settings?.distanceUnit == 'metric' ? 'km' : 'mi'}, '
                          '${settingsProvider.settings?.timeFormat}',
                      onTap: () => _showUnitPreferences(context),
                    ),
                    _SettingsTile(
                      icon: Icons.security,
                      title: l10n.privacyAndData, // Consider adding to l10n
                      subtitle: l10n.privacyAndDataSubtitle,
                      onTap: () => _showPrivacySettings(context),
                    ),
                  ],
                ),
                // Support
                _SettingsSection(
                  title: l10n.support, // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.help,
                      title: l10n.helpSupport,
                      onTap: _sendSupportEmail,
                    ),
                    _SettingsTile(
                      icon: Icons.bug_report,
                      title: l10n.reportBug, // Consider adding to l10n
                      onTap: _sendSupportEmail,
                    ),
                    _SettingsTile(
                      icon: Icons.star,
                      title: l10n.rateApp, // Consider adding to l10n
                      onTap: () {
                        // Open app store for rating
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.share,
                      title: l10n.shareApp, // Consider adding to l10n
                      onTap: () {
                        // Implement share functionality
                      },
                    ),
                  ],
                ),
                // About
                _SettingsSection(
                  title: l10n.about, // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.info,
                      title: l10n.appVersion, // Consider adding to l10n
                      subtitle: '1.0.0',
                      onTap: () {},
                    ),
                    _SettingsTile(
                      icon: Icons.description,
                      title: l10n.termsOfService, // Consider adding to l10n
                      onTap: () {
                        // Open terms of service
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.privacy_tip,
                      title: l10n.privacyPolicy, // Consider adding to l10n
                      onTap: () {
                        // Open privacy policy
                      },
                    ),
                  ],
                ),
                // Account & Reset
                _SettingsSection(
                  title: l10n.account, // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.restore,
                      title: l10n.resetSettings, // Consider adding to l10n
                      subtitle: l10n.resetSettingsSubtitle,
                      onTap: _resetSettingsToDefault,
                    ),
                    _SettingsTile(
                      icon: Icons.logout,
                      title: l10n.logout,
                      titleColor: Colors.red,
                      onTap: () {
                        Provider.of<AuthProvider>(context, listen: false)
                            .logout();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.delete,
                      title: l10n.deleteAccount, // Consider adding to l10n
                      titleColor: Colors.red,
                      onTap: () {
                        _showDeleteAccountDialog();
                      },
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  /// Shows a confirmation dialog for account deletion.
  Future<void> _showDeleteAccountDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteAccount),
        content: Text(
          AppLocalizations.of(context)!.areYouSureDelete,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      // Implement account deletion
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.accountDeletionNotImplemented)),
        );
      }
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon,
          color: titleColor ?? Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(color: titleColor),
      ),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      onTap: onTap,
    );
  }
}
