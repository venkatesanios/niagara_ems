import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';
import '../../domain/entities/site_visit_entity.dart';

class SiteVisitListPage extends StatelessWidget {
  const SiteVisitListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Mock data for display
    final visits = [
      SiteVisitEntity(
        id: '1',
        clientName: 'Grand Hyatt Hotel',
        address: 'Downtown, 1st St.',
        scheduledAt: DateTime.now().add(const Duration(hours: 2)),
        status: VisitStatus.scheduled,
        technicianId: 'T001',
        purpose: 'HVAC Maintenance',
      ),
      SiteVisitEntity(
        id: '2',
        clientName: 'City Hospital',
        address: 'Medical District, Bldg 4',
        scheduledAt: DateTime.now().subtract(const Duration(hours: 1)),
        status: VisitStatus.inProgress,
        technicianId: 'T001',
        purpose: 'Electrical Repair',
      ),
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Site Visits', 
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: visits.length,
                itemBuilder: (context, index) {
                  final visit = visits[index];
                  return Card(
                    color: theme.cardColor,
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.location_on, color: theme.colorScheme.primary),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visit.clientName, 
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  visit.address, 
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time, 
                                      size: 14, 
                                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      DateFormat('MMM d, h:mm a').format(visit.scheduledAt),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          _StatusBadge(status: visit.status),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(100, 36),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: Text(visit.status == VisitStatus.scheduled ? 'Start' : 'View'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final VisitStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case VisitStatus.scheduled: color = AppColors.info; break;
      case VisitStatus.inProgress: color = AppColors.warning; break;
      case VisitStatus.completed: color = AppColors.success; break;
      case VisitStatus.cancelled: color = AppColors.error; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}
