import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_localizations.dart';

import '../../providers/theme_notifier.dart';
import '../../providers/locale_notifier.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';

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

  void _loadSettings() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);

    if (authProvider.currentUser != null) {
      settingsProvider.loadSettings(authProvider.currentUser!.id);
    }
  }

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
          const SnackBar(content: Text('Could not launch email app')),
        );
      }
    }
  }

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
          title: const Text('Notification Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Push Notifications'),
                subtitle:
                    const Text('Receive push notifications on your device'),
                value: pushNotifications,
                onChanged: (value) => setState(() => pushNotifications = value),
              ),
              SwitchListTile(
                title: const Text('Email Notifications'),
                subtitle: const Text('Receive notifications via email'),
                value: emailNotifications,
                onChanged: (value) =>
                    setState(() => emailNotifications = value),
              ),
              SwitchListTile(
                title: const Text('SMS Notifications'),
                subtitle: const Text('Receive notifications via SMS'),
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
          title: const Text('Unit Preferences'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Temperature Unit
                ListTile(
                  title: const Text('Temperature Unit'),
                  subtitle: Text(temperatureUnit == 'celsius'
                      ? 'Celsius (°C)'
                      : 'Fahrenheit (°F)'),
                  trailing: DropdownButton<String>(
                    value: temperatureUnit,
                    items: const [
                      DropdownMenuItem(
                          value: 'celsius', child: Text('Celsius')),
                      DropdownMenuItem(
                          value: 'fahrenheit', child: Text('Fahrenheit')),
                    ],
                    onChanged: (value) =>
                        setState(() => temperatureUnit = value!),
                  ),
                ),
                // Distance Unit
                ListTile(
                  title: const Text('Distance Unit'),
                  subtitle: Text(distanceUnit == 'metric'
                      ? 'Metric (km)'
                      : 'Imperial (mi)'),
                  trailing: DropdownButton<String>(
                    value: distanceUnit,
                    items: const [
                      DropdownMenuItem(value: 'metric', child: Text('Metric')),
                      DropdownMenuItem(
                          value: 'imperial', child: Text('Imperial')),
                    ],
                    onChanged: (value) => setState(() => distanceUnit = value!),
                  ),
                ),
                // Time Format
                ListTile(
                  title: const Text('Time Format'),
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
                  title: const Text('Date Format'),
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
          title: const Text('Privacy Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: const Text('Data Usage Tracking'),
                subtitle:
                    const Text('Help improve the app by sharing usage data'),
                value: dataUsageTracking,
                onChanged: (value) => setState(() => dataUsageTracking = value),
              ),
              SwitchListTile(
                title: const Text('Crash Reporting'),
                subtitle: const Text(
                    'Automatically report crashes to help fix issues'),
                value: crashReporting,
                onChanged: (value) => setState(() => crashReporting = value),
              ),
              SwitchListTile(
                title: const Text('Analytics'),
                subtitle: const Text('Help us understand how you use the app'),
                value: analyticsEnabled,
                onChanged: (value) => setState(() => analyticsEnabled = value),
              ),
              SwitchListTile(
                title: const Text('Location Services'),
                subtitle: const Text('Allow the app to access your location'),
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

  Future<void> _showThemeDialog(BuildContext context) async {
    final themeNotifier = Provider.of<ThemeNotifier>(context, listen: false);
    String? selectedTheme;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(
                  title: const Text('System Default'),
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
                  title: const Text('Light Theme'),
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
                  title: const Text('Dark Theme'),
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
                  title: const Text('English'),
                  value: 'en',
                  groupValue:
                      selectedLanguage ?? localeNotifier.locale?.languageCode,
                  onChanged: (value) {
                    setState(() => selectedLanguage = value);
                  },
                ),
                RadioListTile(
                  title: const Text('Arabic'),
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

  Future<void> _resetSettingsToDefault() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final settingsProvider =
          Provider.of<SettingsProvider>(context, listen: false);

      if (authProvider.currentUser != null) {
        await settingsProvider.resetToDefaults(authProvider.currentUser!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Settings reset to default')),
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
                  title: 'Appearance', // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.palette,
                      title: 'Theme', // Consider adding to l10n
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
                  title: 'App Settings', // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.notifications,
                      title: 'Notifications', // Consider adding to l10n
                      subtitle: settingsProvider
                                  .settings?.hasAnyNotificationsEnabled ==
                              true
                          ? '${settingsProvider.settings?.enabledNotificationTypes.length} types enabled'
                          : 'All notifications disabled',
                      onTap: () => _showNotificationSettings(context),
                    ),
                    _SettingsTile(
                      icon: Icons.straighten,
                      title: 'Units & Format', // Consider adding to l10n
                      subtitle:
                          '${settingsProvider.settings?.temperatureUnit.toUpperCase()}, '
                          '${settingsProvider.settings?.distanceUnit == 'metric' ? 'km' : 'mi'}, '
                          '${settingsProvider.settings?.timeFormat}',
                      onTap: () => _showUnitPreferences(context),
                    ),
                    _SettingsTile(
                      icon: Icons.security,
                      title: 'Privacy & Data', // Consider adding to l10n
                      subtitle: 'Control your privacy settings',
                      onTap: () => _showPrivacySettings(context),
                    ),
                  ],
                ),
                // Support
                _SettingsSection(
                  title: 'Support', // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.help,
                      title: l10n.helpSupport,
                      onTap: _sendSupportEmail,
                    ),
                    _SettingsTile(
                      icon: Icons.bug_report,
                      title: 'Report a Bug', // Consider adding to l10n
                      onTap: _sendSupportEmail,
                    ),
                    _SettingsTile(
                      icon: Icons.star,
                      title: 'Rate the App', // Consider adding to l10n
                      onTap: () {
                        // Open app store for rating
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.share,
                      title: 'Share App', // Consider adding to l10n
                      onTap: () {
                        // Implement share functionality
                      },
                    ),
                  ],
                ),
                // About
                _SettingsSection(
                  title: 'About', // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.info,
                      title: 'App Version', // Consider adding to l10n
                      subtitle: '1.0.0',
                      onTap: () {},
                    ),
                    _SettingsTile(
                      icon: Icons.description,
                      title: 'Terms of Service', // Consider adding to l10n
                      onTap: () {
                        // Open terms of service
                      },
                    ),
                    _SettingsTile(
                      icon: Icons.privacy_tip,
                      title: 'Privacy Policy', // Consider adding to l10n
                      onTap: () {
                        // Open privacy policy
                      },
                    ),
                  ],
                ),
                // Account & Reset
                _SettingsSection(
                  title: 'Account', // Consider adding to l10n
                  children: [
                    _SettingsTile(
                      icon: Icons.restore,
                      title: 'Reset Settings', // Consider adding to l10n
                      subtitle: 'Restore all settings to default',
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
                      title: 'Delete Account', // Consider adding to l10n
                      titleColor: Colors.red,
                      onTap: () {
                        _showDeleteAccountDialog(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? '
          'This action cannot be undone and all your data will be permanently lost.',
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
      // Implement account deletion
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Account deletion feature not implemented yet')),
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
