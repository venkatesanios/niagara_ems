import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:niagara_ems/core/di/injection.dart';
import 'package:niagara_ems/core/theme/app_colors.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:niagara_ems/features/auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/attendance_punch_entity.dart';
import '../../domain/entities/shift_entity.dart';
import '../../domain/entities/visitor_pass_entity.dart';
import '../../domain/entities/access_log_entity.dart';
import '../bloc/cosec_bloc.dart';
import '../bloc/cosec_event.dart';
import '../bloc/cosec_state.dart';

class CosecPage extends StatefulWidget {
  const CosecPage({super.key});

  @override
  State<CosecPage> createState() => _CosecPageState();
}

class _CosecPageState extends State<CosecPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
      create: (context) => CosecBloc(getIt())..add(LoadCosecData(employeeId)),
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
                  Tab(icon: Icon(Icons.fingerprint), text: 'Attendance & Punches'),
                  Tab(icon: Icon(Icons.schedule), text: 'Shift Roster'),
                  Tab(icon: Icon(Icons.badge), text: 'Visitor Passes'),
                  Tab(icon: Icon(Icons.security), text: 'Access Logs'),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<CosecBloc, CosecState>(
                builder: (context, state) {
                  if (state is CosecLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is CosecError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }
                  if (state is CosecLoaded) {
                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _AttendanceTab(
                          punches: state.punches,
                          employeeId: employeeId,
                        ),
                        _ShiftRosterTab(
                          shifts: state.shifts,
                        ),
                        _VisitorPassTab(
                          passes: state.visitorPasses,
                        ),
                        _AccessLogsTab(
                          logs: state.accessLogs,
                        ),
                      ],
                    );
                  }
                  return const Center(child: Text('Initializing COSEC Module...'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= ATTENDANCE TAB =================
class _AttendanceTab extends StatelessWidget {
  final List<AttendancePunchEntity> punches;
  final String employeeId;

  const _AttendanceTab({
    required this.punches,
    required this.employeeId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    // Check if employee has checked in today (any punch with lastOut == null)
    final bool hasCheckedInToday = punches.any((p) =>
        p.date.year == today.year &&
        p.date.month == today.month &&
        p.date.day == today.day &&
        p.lastOut == null);
    final AttendancePunchEntity? activePunch = hasCheckedInToday
        ? punches.firstWhere((p) =>
            p.date.year == today.year &&
            p.date.month == today.month &&
            p.date.day == today.day &&
            p.lastOut == null)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Punch card
              Expanded(
                flex: 1,
                child: Card(
                  color: theme.cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 12,
                              color: hasCheckedInToday ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              hasCheckedInToday ? 'STATUS: WORK IN PROGRESS' : 'STATUS: CHECKED OUT',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: hasCheckedInToday ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          hasCheckedInToday
                              ? 'Checked In: ${DateFormat('hh:mm a').format(activePunch!.firstIn!)}'
                              : 'Ready to Punch In',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'COSEC Biometrics integration validates your active workspace geofencing and active IP subnet routing.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              if (hasCheckedInToday) {
                                context.read<CosecBloc>().add(PunchOutRequested(employeeId));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Punch Out successful.')),
                                );
                              } else {
                                _showPunchInLocationDialog(context);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hasCheckedInToday ? Colors.red : theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            child: Text(hasCheckedInToday ? 'Punch Out' : 'Punch In'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          children: const [
                            Icon(Icons.wifi, size: 16, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('COSEC Server: CONNECTED', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blue)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: const [
                            Icon(Icons.device_hub, size: 16, color: Colors.grey),
                            SizedBox(width: 8),
                            Text('Terminal: Main Gate Reader #12', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Punch Logs Table
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attendance Roster Logs',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: theme.cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Punch In', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Punch Out', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Late In', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Total Hrs', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: punches.map((p) {
                            return DataRow(
                              cells: [
                                DataCell(Text(DateFormat('MMM dd, yyyy').format(p.date))),
                                DataCell(Text(p.firstIn != null ? DateFormat('hh:mm a').format(p.firstIn!) : '--')),
                                DataCell(Text(p.lastOut != null ? DateFormat('hh:mm a').format(p.lastOut!) : 'Active')),
                                DataCell(Text(p.lateInMinutes > 0 ? '${p.lateInMinutes.toInt()} min' : '0 min', style: TextStyle(color: p.lateInMinutes > 0 ? Colors.red : Colors.green))),
                                DataCell(Text('${p.totalHours} hrs')),
                              ],
                            );
                          }).toList(),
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

  void _showPunchInLocationDialog(BuildContext context) {
    String selectedLoc = 'Main Office Gate 1';
    final locations = ['Main Office Gate 1', 'Warehouse Entrance Gate 3', 'Server Room Door B', 'Niagara HQ Lobby'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('COSEC Biometric Punch In'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select your current terminal / gate access point:'),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedLoc,
                    decoration: const InputDecoration(labelText: 'Gate Terminal'),
                    items: locations.map((loc) {
                      return DropdownMenuItem(value: loc, child: Text(loc));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedLoc = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    context.read<CosecBloc>().add(PunchInRequested(employeeId: employeeId, location: selectedLoc));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Punch In registered successfully at $selectedLoc.')),
                    );
                  },
                  child: const Text('Confirm Punch'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ================= SHIFT ROSTER TAB =================
class _ShiftRosterTab extends StatelessWidget {
  final List<ShiftEntity> shifts;

  const _ShiftRosterTab({required this.shifts});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Roster Allocations',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showShiftSwapDialog(context),
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Request Shift Swap'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: shifts.length,
              itemBuilder: (context, index) {
                final shift = shifts[index];
                return Card(
                  color: theme.cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            shift.dayOfWeek.toUpperCase(),
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          shift.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          shift.timing,
                          style: theme.textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Row(
                          children: const [
                            Icon(Icons.person, size: 14, color: Colors.grey),
                            SizedBox(width: 4),
                            Text('John Doe', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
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
    );
  }

  void _showShiftSwapDialog(BuildContext context) {
    String selectedShift = 'S-001';
    String targetEmployee = 'Bob Smith';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Request Shift Swap'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedShift,
                  decoration: const InputDecoration(labelText: 'Select Your Shift'),
                  items: const [
                    DropdownMenuItem(value: 'S-001', child: Text('Monday: Morning Shift A')),
                    DropdownMenuItem(value: 'S-002', child: Text('Tuesday: Morning Shift A')),
                  ],
                  onChanged: (val) {},
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: targetEmployee,
                  decoration: const InputDecoration(labelText: 'Swap With Employee'),
                  items: const [
                    DropdownMenuItem(value: 'Bob Smith', child: Text('Bob Smith')),
                    DropdownMenuItem(value: 'Alice Johnson', child: Text('Alice Johnson')),
                  ],
                  onChanged: (val) {},
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Shift swap request sent for approval.')),
                );
              },
              child: const Text('Request Swap'),
            ),
          ],
        );
      },
    );
  }
}

// ================= VISITOR PASS TAB =================
class _VisitorPassTab extends StatelessWidget {
  final List<VisitorPassEntity> passes;

  const _VisitorPassTab({required this.passes});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Visitor Registration & QR Passes',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showRegisterVisitorDialog(context),
                icon: const Icon(Icons.add_moderator, size: 18),
                label: const Text('Register Visitor'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Visitor passes layout
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pass List
              Expanded(
                flex: 3,
                child: Card(
                  color: theme.cardColor,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: passes.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final pass = passes[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: pass.status == 'Active' ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                          child: Icon(Icons.badge_outlined, color: pass.status == 'Active' ? Colors.green : Colors.grey),
                        ),
                        title: Text(pass.visitorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${pass.company} • Host: ${pass.hostName} • Gate: ${pass.gateNumber}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildVisitorStatusChip(pass.status),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.qr_code_2),
                              onPressed: () => _showDigitalPassDialog(context, pass),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Security Policy Tip Box
              Expanded(
                flex: 1,
                child: Card(
                  color: theme.cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.shield_outlined, color: Colors.orange),
                            SizedBox(width: 8),
                            Text('COSEC Protocol', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'All visitor gates validate the generated QR code against the local database. Guests must present a digital or printed version of the pass at the selected gate terminal.',
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorStatusChip(String status) {
    final bool isActive = status == 'Active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isActive ? Colors.green : Colors.grey,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }

  void _showDigitalPassDialog(BuildContext context, VisitorPassEntity pass) {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(context);
        return AlertDialog(
          title: const Text('Digital Gate Pass'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.qr_code_2, size: 100, color: theme.colorScheme.onSurface),
                      const SizedBox(height: 8),
                      Text(
                        pass.id,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(pass.visitorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(pass.company, style: TextStyle(color: theme.textTheme.bodySmall?.color?.withOpacity(0.7))),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Host Employee:', style: TextStyle(fontSize: 13)),
                  Text(pass.hostName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Access Location:', style: TextStyle(fontSize: 13)),
                  Text(pass.gateNumber, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  void _showRegisterVisitorDialog(BuildContext context) {
    final visitorNameController = TextEditingController();
    final companyController = TextEditingController();
    final purposeController = TextEditingController();
    String selectedGate = 'Gate 1 (Main Lobby)';
    final gates = ['Gate 1 (Main Lobby)', 'Gate 2 (Warehouse)', 'Gate 3 (Server Room)'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Register Corporate Visitor'),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: visitorNameController,
                      decoration: const InputDecoration(labelText: 'Visitor Full Name', hintText: 'e.g. Robert Vance'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: companyController,
                      decoration: const InputDecoration(labelText: 'Visitor Company Name', hintText: 'e.g. Vance Refrigeration'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: purposeController,
                      decoration: const InputDecoration(labelText: 'Purpose of Visit', hintText: 'e.g. Maintenance inspection'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedGate,
                      decoration: const InputDecoration(labelText: 'Assigned Gate'),
                      items: gates.map((gate) {
                        return DropdownMenuItem(value: gate, child: Text(gate));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => selectedGate = val);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () {
                    final name = visitorNameController.text;
                    final company = companyController.text;
                    if (name.isNotEmpty && company.isNotEmpty) {
                      final newPass = VisitorPassEntity(
                        id: 'VP-${DateTime.now().millisecondsSinceEpoch % 10000}',
                        visitorName: name,
                        company: company,
                        purpose: purposeController.text,
                        hostName: 'John Doe',
                        visitDate: DateTime.now(),
                        gateNumber: selectedGate,
                        qrCodeData: 'NIAGARA-VP-$name',
                        status: 'Active',
                      );
                      context.read<CosecBloc>().add(CreateVisitorPassRequested(newPass));
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Visitor pass generated successfully.')),
                      );
                    }
                  },
                  child: const Text('Generate Pass'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ================= ACCESS LOGS TAB =================
class _AccessLogsTab extends StatelessWidget {
  final List<AccessLogEntity> logs;

  const _AccessLogsTab({required this.logs});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A), // Dark slate terminal background
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.shade800, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Terminal header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
              border: Border(bottom: BorderSide(color: Colors.blueGrey.shade800)),
            ),
            child: Row(
              children: [
                Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.yellow, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
                const SizedBox(width: 16),
                const Text(
                  'COSEC-GATEWAY-CONTROLLER v1.0.4 - LIVE SWIPE EVENT LOGS',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final String timeStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(log.timestamp);
                Color logColor = Colors.greenAccent;
                if (log.action == 'Access Denied') {
                  logColor = Colors.redAccent;
                } else if (log.action == 'Swipe Out') {
                  logColor = Colors.cyanAccent;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        height: 1.4,
                      ),
                      children: [
                        TextSpan(
                          text: '[$timeStr] ',
                          style: TextStyle(color: Colors.blueGrey.shade400),
                        ),
                        TextSpan(
                          text: '[${log.action.toUpperCase()}] ',
                          style: TextStyle(color: logColor, fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: 'Employee: ',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                        TextSpan(
                          text: log.employeeName,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: ' @ Location: ',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                        TextSpan(
                          text: log.location,
                          style: const TextStyle(color: Colors.amberAccent),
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
    );
  }
}
