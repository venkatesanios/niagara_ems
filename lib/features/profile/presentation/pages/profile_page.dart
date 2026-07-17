import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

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
              'Profile', 
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar & Basic Info
                Expanded(
                  child: Card(
                    color: theme.cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: theme.colorScheme.primary,
                            child: const Text('JD', style: TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'John Doe', 
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Managing Director', 
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 24),
                          _buildProfileInfoRow(context, Icons.email_outlined, 'john.doe@niagara.com'),
                          _buildProfileInfoRow(context, Icons.phone_outlined, '+1 234 567 890'),
                          _buildProfileInfoRow(context, Icons.location_on_outlined, 'Dubai, UAE'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Performance & Activity
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildProfileCard(context, 'Professional Summary', 'Experienced Managing Director with 10+ years in industrial services management.'),
                      const SizedBox(height: 24),
                      _buildProfileCard(context, 'Recent Activity', 'You approved 3 leave requests today.\nYou scheduled a site visit for Grand Hyatt.'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoRow(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurface.withOpacity(0.6)),
          const SizedBox(width: 12),
          Text(text, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, String title, String content) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(
              content, 
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
