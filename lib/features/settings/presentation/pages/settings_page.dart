import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/theme/app_colors.dart';

/// Settings screen with app configuration options.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isDarkMode = true;
  bool _snippetsEnabled = false;
  bool _notificationsEnabled = true;
  bool _morningReminder = true;
  bool _weeklyReport = true;
  double _sensitivity = 0.5;

  String get _sensitivityLabel {
    if (_sensitivity < 0.33) return 'Low';
    if (_sensitivity < 0.66) return 'Medium';
    return 'High';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.homeDashboard),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Appearance section
          _SectionHeader(title: 'Appearance'),
          SwitchListTile(
            value: _isDarkMode,
            onChanged: (v) => setState(() => _isDarkMode = v),
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme for better nighttime use'),
            secondary: Icon(
              _isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: AppColors.violet,
            ),
            activeColor: AppColors.violet,
          ),

          const Divider(),

          // Monitoring section
          _SectionHeader(title: 'Monitoring'),
          ListTile(
            leading: const Icon(Icons.tune, color: AppColors.cyan),
            title: const Text('Detection Sensitivity'),
            subtitle: Text('Current: $_sensitivityLabel'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Low', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: _sensitivity,
                    onChanged: (v) => setState(() => _sensitivity = v),
                    activeColor: AppColors.violet,
                    inactiveColor: AppColors.violet.withOpacity(0.2),
                  ),
                ),
                const Text('High', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),

          const Divider(),

          // Privacy section
          _SectionHeader(title: 'Privacy'),
          SwitchListTile(
            value: _snippetsEnabled,
            onChanged: (v) {
              if (v) {
                _showSnippetWarning();
              } else {
                setState(() => _snippetsEnabled = false);
              }
            },
            title: const Text('Save Event Snippets'),
            subtitle: const Text('Save short audio clips of detected events'),
            secondary: const Icon(Icons.mic, color: AppColors.amber),
            activeColor: AppColors.violet,
          ),
          if (_snippetsEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.amber.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.amber, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Audio snippets (max 15 seconds) will be saved locally '
                        'on your device. They are never uploaded.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const Divider(),

          // Notifications section
          _SectionHeader(title: 'Notifications'),
          SwitchListTile(
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
            title: const Text('Notifications'),
            subtitle: const Text('Enable push notifications'),
            secondary:
                const Icon(Icons.notifications_outlined, color: AppColors.cyan),
            activeColor: AppColors.violet,
          ),
          SwitchListTile(
            value: _morningReminder,
            onChanged: _notificationsEnabled
                ? (v) => setState(() => _morningReminder = v)
                : null,
            title: const Text('Morning Check-in Reminder'),
            subtitle: const Text('Remind me to fill in my morning check-in'),
            activeColor: AppColors.violet,
          ),
          SwitchListTile(
            value: _weeklyReport,
            onChanged: _notificationsEnabled
                ? (v) => setState(() => _weeklyReport = v)
                : null,
            title: const Text('Weekly Report'),
            subtitle: const Text('Notify when weekly summary is ready'),
            activeColor: AppColors.violet,
          ),

          const Divider(),

          // Data management section
          _SectionHeader(title: 'Data Management'),
          ListTile(
            leading: const Icon(Icons.download, color: AppColors.cyan),
            title: const Text('Export Data'),
            subtitle: const Text('Export all your sleep data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.red),
            title: const Text('Clear All Data'),
            subtitle: const Text('Permanently delete all stored data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showClearDataDialog(),
          ),

          const Divider(),

          // About section
          _SectionHeader(title: 'About'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined,
                color: AppColors.violet),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading:
                const Icon(Icons.description_outlined, color: AppColors.violet),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.violet),
            title: const Text('About Sleep Sentinel AI'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () {},
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showSnippetWarning() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enable Audio Snippets?'),
        content: const Text(
          'When enabled, short audio clips (up to 15 seconds) of detected events '
          'will be saved on your device. These are never uploaded to any server. '
          'You can delete them at any time.\n\n'
          'This helps you verify detected events and improves accuracy.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _snippetsEnabled = true);
              Navigator.of(ctx).pop();
            },
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text(
          'This will permanently delete all your sleep data, reports, and settings. '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: AppColors.violet,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
