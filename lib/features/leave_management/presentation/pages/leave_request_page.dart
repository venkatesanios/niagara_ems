import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:niagara_ems/core/di/injection.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import 'package:niagara_ems/features/auth/domain/entities/user_entity.dart';
import '../../domain/entities/leave_entity.dart';
import '../bloc/leave_bloc.dart';
import '../bloc/leave_event.dart';
import '../bloc/leave_state.dart';

class LeaveRequestPage extends StatelessWidget {
  const LeaveRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final bool isEmployee = authState is AuthAuthenticated && authState.user.role == UserRole.employee;
    final String currentUserName = authState is AuthAuthenticated ? authState.user.name : '';
    final String currentUserId = authState is AuthAuthenticated ? authState.user.id : '';

    return BlocProvider(
      create: (context) => LeaveBloc(getIt())..add(LoadLeaveRequests()),
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Leave Requests', 
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  const Spacer(),
                  Builder(
                    builder: (context) => ElevatedButton.icon(
                      onPressed: () async {
                        final newLeave = await showDialog<LeaveEntity>(
                          context: context,
                          builder: (context) => RequestLeaveDialog(
                            employeeName: currentUserName.isNotEmpty ? currentUserName : 'John Employee',
                            employeeId: currentUserId.isNotEmpty ? currentUserId : '2',
                          ),
                        );
                        if (newLeave != null && context.mounted) {
                          context.read<LeaveBloc>().add(SubmitLeaveRequestRequested(newLeave));
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('New Request'),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BlocBuilder<LeaveBloc, LeaveState>(
                  builder: (context, state) {
                    if (state is LeaveLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state is LeaveLoaded) {
                      // Filter leave requests based on user role
                      final requests = isEmployee
                          ? state.requests.where((r) => r.employeeName == currentUserName || r.employeeId == currentUserId).toList()
                          : state.requests;

                      return Card(
                        color: theme.cardColor,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            child: DataTable(
                              headingRowColor: MaterialStateProperty.all(theme.colorScheme.onSurface.withOpacity(0.02)),
                              columns: const [
                                DataColumn(label: Text('Employee', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Duration', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: requests.map((request) {
                                return DataRow(cells: [
                                  DataCell(Text(request.employeeName)),
                                  DataCell(Text(request.type.name.toUpperCase())),
                                  DataCell(Text(
                                    '${DateFormat('MMM d').format(request.startDate)} - ${DateFormat('MMM d').format(request.endDate)}',
                                  )),
                                  DataCell(_buildStatusBadge(context, request.status)),
                                  DataCell(
                                    isEmployee
                                        ? Padding(
                                            padding: const EdgeInsets.only(left: 8.0),
                                            child: Text(
                                              '--',
                                              style: TextStyle(color: theme.textTheme.bodySmall?.color?.withOpacity(0.5)),
                                            ),
                                          )
                                        : Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.check, color: AppColors.success),
                                                onPressed: () => context.read<LeaveBloc>().add(
                                                      UpdateLeaveStatusRequested(request.id, LeaveStatus.approved),
                                                    ),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.close, color: AppColors.error),
                                                onPressed: () => context.read<LeaveBloc>().add(
                                                      UpdateLeaveStatusRequested(request.id, LeaveStatus.rejected),
                                                    ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                      );
                    }
                    return const Center(child: Text('No leave requests found'));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, LeaveStatus status) {
    final theme = Theme.of(context);
    Color color = theme.textTheme.bodySmall?.color?.withOpacity(0.7) ?? Colors.grey;
    switch (status) {
      case LeaveStatus.approved: color = AppColors.success; break;
      case LeaveStatus.rejected: color = AppColors.error; break;
      case LeaveStatus.pending: color = AppColors.warning; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), 
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.name.toUpperCase(), 
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class RequestLeaveDialog extends StatefulWidget {
  final String employeeName;
  final String employeeId;
  const RequestLeaveDialog({super.key, required this.employeeName, required this.employeeId});

  @override
  State<RequestLeaveDialog> createState() => _RequestLeaveDialogState();
}

class _RequestLeaveDialogState extends State<RequestLeaveDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  LeaveType _selectedType = LeaveType.annual;
  DateTime _startDate = DateTime.now().add(const Duration(days: 1));
  DateTime _endDate = DateTime.now().add(const Duration(days: 2));

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: theme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Request Leave', 
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              Text(
                'Leave Type', 
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<LeaveType>(
                value: _selectedType,
                dropdownColor: theme.cardColor,
                style: theme.textTheme.bodyMedium,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: LeaveType.values.map((t) {
                  return DropdownMenuItem(value: t, child: Text(t.name.toUpperCase()));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Date', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (date != null) setState(() => _startDate = date);
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('End Date', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _endDate,
                              firstDate: _startDate,
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (date != null) setState(() => _endDate = date);
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('yyyy-MM-dd').format(_endDate)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              Text('Reason', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                maxLines: 2,
                style: theme.textTheme.bodyMedium,
                decoration: const InputDecoration(
                  hintText: 'Reason for leave request...',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Reason is required';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel', 
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final newLeave = LeaveEntity(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          employeeId: widget.employeeId,
                          employeeName: widget.employeeName,
                          type: _selectedType,
                          startDate: _startDate,
                          endDate: _endDate,
                          reason: _reasonController.text.trim(),
                          status: LeaveStatus.pending,
                          createdAt: DateTime.now(),
                        );
                        Navigator.pop(context, newLeave);
                      }
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
