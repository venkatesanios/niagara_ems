import 'package:flutter/material.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Schedule', 
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {}, 
                  icon: const Icon(Icons.today), 
                  label: const Text('Today'),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(onPressed: () {}, icon: const Icon(Icons.chevron_left)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.chevron_right)),
                const SizedBox(width: 16),
                Text(
                  'October 2023', 
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Card(
                color: theme.cardColor,
                child: Column(
                  children: [
                    _buildCalendarHeader(context),
                    const Divider(height: 1),
                    Expanded(child: _buildCalendarGrid(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarHeader(BuildContext context) {
    final theme = Theme.of(context);
    final days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: days
            .map((day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildCalendarGrid(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.5,
      ),
      itemCount: 35,
      itemBuilder: (context, index) {
        final day = index - 3; // Mocking Oct starts on Thursday
        final isCurrentMonth = day > 0 && day <= 31;
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.dividerColor, 
              width: 0.5,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isCurrentMonth ? '$day' : '',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isCurrentMonth 
                      ? (day == 23 ? theme.colorScheme.primary : theme.textTheme.bodyMedium?.color)
                      : (isDark ? Colors.grey[800] : Colors.grey[300]),
                  fontWeight: day == 23 ? FontWeight.bold : null,
                ),
              ),
              if (day == 23)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1), 
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    'Site Visit: Hyatt', 
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10, 
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
