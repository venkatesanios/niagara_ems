import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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
              'Good morning, John Doe', 
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Here is what is happening with your projects today.', 
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            
            // Stats Row
            Row(
              children: [
                _buildStatCard(context, 'Active Projects', '12', Icons.folder_open, Colors.blue),
                const SizedBox(width: 20),
                _buildStatCard(context, 'Tasks in Progress', '48', Icons.assignment_outlined, Colors.orange),
                const SizedBox(width: 20),
                _buildStatCard(context, 'Team Members', '24', Icons.people_outline, Colors.green),
                const SizedBox(width: 20),
                _buildStatCard(context, 'Upcoming Visits', '5', Icons.location_on_outlined, Colors.red),
              ],
            ),
            const SizedBox(height: 32),
            
            // Recent Activity & Tasks
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _buildDashboardSection(context, 'Recent Activity', _buildActivityList(context)),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildDashboardSection(context, 'My Tasks', _buildTaskList(context)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        color: theme.cardColor,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1), 
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                value, 
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title, 
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardSection(BuildContext context, String title, Widget content) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title, 
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: theme.cardColor,
          child: content,
        ),
      ],
    );
  }

  Widget _buildActivityList(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) => ListTile(
        leading: CircleAvatar(
          radius: 16, 
          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
          child: Icon(Icons.person, size: 18, color: theme.colorScheme.primary),
        ),
        title: Text(
          'Alice Johnson updated status of BUG-101 to Done',
          style: theme.textTheme.bodyMedium,
        ),
        subtitle: Text(
          '2 hours ago',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
          ),
        ),
        dense: true,
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) => CheckboxListTile(
        value: false,
        onChanged: (val) {},
        title: Text(
          'Task #$index detail title',
          style: theme.textTheme.bodyMedium,
        ),
        controlAffinity: ListTileControlAffinity.leading,
        dense: true,
      ),
    );
  }
}
