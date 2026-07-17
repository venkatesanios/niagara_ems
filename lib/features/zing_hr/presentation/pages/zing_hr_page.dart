import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:niagara_ems/core/di/injection.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/payslip_entity.dart';
import '../../domain/entities/claim_entity.dart';
import '../../domain/entities/goal_entity.dart';
import '../bloc/zing_hr_bloc.dart';
import '../bloc/zing_hr_event.dart';
import '../bloc/zing_hr_state.dart';

class ZingHrPage extends StatefulWidget {
  const ZingHrPage({super.key});

  @override
  State<ZingHrPage> createState() => _ZingHrPageState();
}

class _ZingHrPageState extends State<ZingHrPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final String employeeId = authState is AuthAuthenticated ? authState.user.id : '2';
    final theme = Theme.of(context);

    return BlocProvider(
      create: (context) => ZingHrBloc(getIt())..add(LoadZingHrData(employeeId)),
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: theme.cardColor,
              child: TabBar(
                controller: _tabController,
                indicatorColor: theme.colorScheme.primary,
                labelColor: theme.colorScheme.primary,
                unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                tabs: const [
                  Tab(icon: Icon(Icons.payments_outlined), text: 'Payroll & Claims'),
                  Tab(icon: Icon(Icons.insights_outlined), text: 'Performance (PMS)'),
                  Tab(icon: Icon(Icons.folder_shared_outlined), text: 'Document Center'),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ZingHrBloc, ZingHrState>(
                builder: (context, state) {
                  if (state is ZingHrLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ZingHrError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }
                  if (state is ZingHrLoaded) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _PayrollClaimsTab(
                          payslips: state.payslips,
                          claims: state.claims,
                          employeeId: employeeId,
                        ),
                        _PerformanceTab(goals: state.goals),
                        const _DocumentCenterTab(),
                      ],
                    );
                  }
                  return const Center(child: Text('Initializing ZingHR...'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= PAYROLL & CLAIMS TAB =================
class _PayrollClaimsTab extends StatelessWidget {
  final List<PayslipEntity> payslips;
  final List<ClaimEntity> claims;
  final String employeeId;

  const _PayrollClaimsTab({
    required this.payslips,
    required this.claims,
    required this.employeeId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Payslips List
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Payslips',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: theme.cardColor,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: payslips.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final payslip = payslips[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              child: const Icon(Icons.receipt_long, color: Colors.blue),
                            ),
                            title: Text(payslip.month, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Net Pay: ₹${NumberFormat('#,##,###').format(payslip.netPay)}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.visibility_outlined),
                              onPressed: () => _showPayslipDetails(context, payslip),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Expense Claims List
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Expense Claims',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _showNewClaimDialog(context),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('File Claim'),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: theme.cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: claims.isEmpty
                            ? const Center(child: Padding(padding: EdgeInsets.all(24.0), child: Text('No claims submitted yet.')))
                            : Table(
                                columnWidths: const {
                                  0: FlexColumnWidth(2),
                                  1: FlexColumnWidth(1),
                                  2: FlexColumnWidth(1.2),
                                  3: FlexColumnWidth(1.2),
                                  4: FlexColumnWidth(1),
                                },
                                children: [
                                  TableRow(
                                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor))),
                                    children: const [
                                      TableCell(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Title', style: TextStyle(fontWeight: FontWeight.bold)))),
                                      TableCell(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Category', style: TextStyle(fontWeight: FontWeight.bold)))),
                                      TableCell(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold)))),
                                      TableCell(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold)))),
                                      TableCell(child: Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)))),
                                    ],
                                  ),
                                  ...claims.map((claim) {
                                    return TableRow(
                                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.5)))),
                                      children: [
                                        TableCell(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(claim.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                                if (claim.description.isNotEmpty) ...[
                                                  const SizedBox(height: 4),
                                                  Text(claim.description, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6))),
                                                ]
                                              ],
                                            ),
                                          ),
                                        ),
                                        TableCell(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(claim.type.name.toUpperCase(), style: const TextStyle(fontSize: 12)))),
                                        TableCell(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text('₹${claim.amount}'))),
                                        TableCell(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(DateFormat('MMM d, yyyy').format(claim.date)))),
                                        TableCell(child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: _buildClaimStatusBadge(claim.status))),
                                      ],
                                    );
                                  }).toList(),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClaimStatusBadge(ClaimStatus status) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case ClaimStatus.approved:
        bg = AppColors.success.withOpacity(0.1);
        fg = AppColors.success;
        text = 'APPROVED';
        break;
      case ClaimStatus.rejected:
        bg = AppColors.error.withOpacity(0.1);
        fg = AppColors.error;
        text = 'REJECTED';
        break;
      case ClaimStatus.pending:
        bg = AppColors.warning.withOpacity(0.1);
        fg = AppColors.warning;
        text = 'PENDING';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  void _showPayslipDetails(BuildContext context, PayslipEntity payslip) {
    showDialog(
      context: context,
      builder: (ctx) {
        final dialogTheme = Theme.of(context);
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.receipt_long, color: Colors.blue),
              const SizedBox(width: 12),
              Text('Payslip Details - ${payslip.month}'),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPayslipRow('Basic Salary', payslip.basic),
                _buildPayslipRow('House Rent Allowance (HRA)', payslip.hra),
                _buildPayslipRow('Leave Travel Allowance (LTA)', payslip.lta),
                _buildPayslipRow('Special Allowance', payslip.specialAllowance),
                const Divider(),
                _buildPayslipRow('Provident Fund (PF) Contribution', -payslip.pfDeduction, isDeduction: true),
                _buildPayslipRow('Professional Tax / TDS', -payslip.taxDeduction, isDeduction: true),
                const Divider(thickness: 2),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Net Salary Credited', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('₹${NumberFormat('#,##,###').format(payslip.netPay)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: dialogTheme.colorScheme.primary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Downloading payslip PDF for ${payslip.month}...')),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Download PDF'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPayslipRow(String label, double val, {bool isDeduction = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text(
            '${val > 0 ? "+" : ""}₹${NumberFormat('#,##,###').format(val.abs())}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDeduction ? Colors.red : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  void _showNewClaimDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();
    ClaimType selectedType = ClaimType.travel;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('File Expense Claim'),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Claim Title', hintText: 'e.g. Travel to HQ'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ClaimType>(
                      value: selectedType,
                      decoration: const InputDecoration(labelText: 'Claim Category'),
                      items: ClaimType.values.map((t) {
                        return DropdownMenuItem(value: t, child: Text(t.name.toUpperCase()));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => selectedType = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Amount (₹)', hintText: 'e.g. 1200'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description / Purpose'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text;
                    final amt = double.tryParse(amountController.text) ?? 0.0;
                    if (title.isNotEmpty && amt > 0) {
                      final newClaim = ClaimEntity(
                        id: 'CLM-${DateTime.now().millisecondsSinceEpoch}',
                        employeeId: employeeId,
                        title: title,
                        type: selectedType,
                        amount: amt,
                        date: DateTime.now(),
                        status: ClaimStatus.pending,
                        description: descController.text,
                      );
                      context.read<ZingHrBloc>().add(SubmitClaimRequested(newClaim));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Expense claim filed successfully.')),
                      );
                    }
                  },
                  child: const Text('Submit Claim'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ================= PERFORMANCE (PMS) TAB =================
class _PerformanceTab extends StatefulWidget {
  final List<GoalEntity> goals;

  const _PerformanceTab({required this.goals});

  @override
  State<_PerformanceTab> createState() => _PerformanceTabState();
}

class _PerformanceTabState extends State<_PerformanceTab> {
  double _appraisalScore = 8.5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Goal Tracker list
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Performance Goals & KPIs (Q3 2026)',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...widget.goals.map((goal) {
                      final pct = goal.progressPercentage;
                      return Card(
                        color: theme.cardColor,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      goal.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ),
                                  _buildGoalStatusBadge(goal.status),
                                ],
                              ),
                              const SizedBox(height: 16),
                              LinearProgressIndicator(
                                value: pct / 100,
                                backgroundColor: theme.dividerColor,
                                valueColor: AlwaysStoppedAnimation<Color>(_getGoalColor(goal.status)),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Progress: ${goal.currentValue} / ${goal.targetValue} ${goal.unit}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  Text(
                                    'Target Date: ${DateFormat('MMM dd, yyyy').format(goal.deadline)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Appraisal & Feedback
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Self Appraisal & Review',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: theme.cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Submit Self Appraisal Score',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rate your performance for this quarter:',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Slider(
                                    value: _appraisalScore,
                                    min: 1.0,
                                    max: 10.0,
                                    divisions: 18,
                                    label: _appraisalScore.toStringAsFixed(1),
                                    onChanged: (val) {
                                      setState(() => _appraisalScore = val);
                                    },
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _appraisalScore.toStringAsFixed(1),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Appraisal Score ${_appraisalScore.toStringAsFixed(1)} submitted.')),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                                child: const Text('Submit Rating'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      color: theme.cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Manager Feedback',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                                  radius: 16,
                                  child: const Text('AJ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 8),
                                const Text('Alice Johnson (Lead)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '"John has demonstrated great ownership in executing site visits this quarter. I recommend focusing on minimizing database latency issues during the upcoming sprint planning."',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoalStatusBadge(GoalStatus status) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case GoalStatus.achieved:
        bg = Colors.blue.withOpacity(0.1);
        fg = Colors.blue;
        text = 'ACHIEVED';
        break;
      case GoalStatus.onTrack:
        bg = Colors.green.withOpacity(0.1);
        fg = Colors.green;
        text = 'ON TRACK';
        break;
      case GoalStatus.behind:
        bg = Colors.orange.withOpacity(0.1);
        fg = Colors.orange;
        text = 'BEHIND';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  Color _getGoalColor(GoalStatus status) {
    switch (status) {
      case GoalStatus.achieved:
        return Colors.blue;
      case GoalStatus.onTrack:
        return Colors.green;
      case GoalStatus.behind:
        return Colors.orange;
    }
  }
}

// ================= DOCUMENT CENTER TAB =================
class _DocumentCenterTab extends StatelessWidget {
  const _DocumentCenterTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<Map<String, String>> docs = [
      {'name': 'Employment Contract.pdf', 'size': '2.4 MB', 'date': 'July 15, 2025'},
      {'name': 'Form 16 - FY 2025-26.pdf', 'size': '1.8 MB', 'date': 'June 10, 2026'},
      {'name': 'Relieving Letter Template.pdf', 'size': '840 KB', 'date': 'May 02, 2026'},
      {'name': 'Niagara EMS HR Policies.pdf', 'size': '4.2 MB', 'date': 'Jan 10, 2026'},
    ];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Corporate Document Repository',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              color: theme.cardColor,
              child: ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child: const Icon(Icons.picture_as_pdf, color: Colors.red),
                    ),
                    title: Text(doc['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Size: ${doc['size']} • Uploaded: ${doc['date']}'),
                    trailing: const Icon(Icons.download_for_offline_outlined),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Opening document: ${doc['name']}...')),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
