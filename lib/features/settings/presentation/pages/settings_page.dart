import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings', 
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 32),
            _buildSettingsSection(context, 'General', [
              _buildSettingsTile(context, Icons.person_outline, 'Account Information', 'Manage your profile and personal details'),
              _buildSettingsTile(context, Icons.notifications_none, 'Notifications', 'Configure how you receive alerts'),
            ]),
            const SizedBox(height: 24),
            _buildSettingsSection(context, 'Organization', [
              _buildSettingsTile(context, Icons.business, 'Company Profile', 'Update company logo and details'),
              _buildSettingsTile(context, Icons.security, 'Roles & Permissions', 'Manage team access levels'),
              _buildSettingsTile(context, Icons.palette_outlined, 'Appearance', 'Change theme and colors'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.bold, 
            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: theme.cardColor,
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(BuildContext context, IconData icon, String title, String subtitle) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withOpacity(0.05), 
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: theme.colorScheme.primary, size: 20),
      ),
      title: Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
      subtitle: Text(
        subtitle, 
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
        ),
      ),
      trailing: Icon(Icons.chevron_right, size: 16, color: theme.colorScheme.onSurface.withOpacity(0.4)),
      onTap: () {},
    );
  }
}
