// lib/features/employees/screens/attendance_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/attendance_share_service.dart';
import '../widgets/voice_reason_field.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  final DateTime? initialDate;
  final String? initialEmployeeId;
  const AttendanceScreen({
    super.key,
    this.initialDate,
    this.initialEmployeeId,
  });

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  late DateTime _date;
  bool _saving = false;
  String? _focusedEmployeeId;
  String? _expandedEmployeeId;

  // Local state for each employee on the selected date: employeeId -> _EmpAttState
  final Map<String, _EmpAttState> _empStates = {};

  static DateTime _normalizeDate(DateTime d) =>
      DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    _date = _normalizeDate(widget.initialDate ?? DateTime.now());
    _focusedEmployeeId = widget.initialEmployeeId;
    _expandedEmployeeId = widget.initialEmployeeId;
  }

  void _syncStatesWithData(List<EmployeesTableData> employees,
      List<AttendancesTableData> attendances) {
    final attMap = {for (final a in attendances) a.employeeId: a};

    for (final emp in employees) {
      final existing = attMap[emp.id];
      if (!_empStates.containsKey(emp.id)) {
        _empStates[emp.id] = _EmpAttState(
          status: existing?.status ?? '',
          reasonController:
              TextEditingController(text: existing?.absenceReason ?? ''),
          overtimeHours: existing?.overtimeHours ?? 2.0,
        );
      }
    }
  }

  @override
  void dispose() {
    for (final state in _empStates.values) {
      state.reasonController.dispose();
    }
    super.dispose();
  }

  Future<void> _changeDate(DateTime newDate) async {
    for (final state in _empStates.values) {
      state.reasonController.dispose();
    }
    _empStates.clear();
    setState(() => _date = _normalizeDate(newDate));
  }

  Future<void> _saveAll(List<EmployeesTableData> visibleEmployees) async {
    final items = <Map<String, dynamic>>[];

    for (final emp in visibleEmployees) {
      final state = _empStates[emp.id];
      final status = state?.status ?? '';
      if (status.isEmpty) continue;

      final reason = state?.reasonController.text.trim();
      final ot = state?.overtimeHours;

      items.add({
        'employeeId': emp.id,
        'status': status,
        'absenceReason': status == 'absent'
            ? (reason?.isNotEmpty == true ? reason : null)
            : null,
        'voiceRaw': status == 'absent'
            ? (reason?.isNotEmpty == true ? reason : null)
            : null,
        'overtimeHours': status == 'overtime' ? ot : null,
      });
    }

    if (items.isEmpty) {
      showError(context,
          'कम से कम एक स्टाफ की हाजिरी चुनें / Mark at least one staff');
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(appRepositoryProvider);
      await repo.bulkMarkAttendance(date: _date, items: items);
      if (mounted) {
        showSuccess(context, 'हाजिरी सेव हो गई / Attendance saved');
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('[AttendanceScreen] Save error: $e');
      if (mounted) {
        showError(context, 'सेव करने में त्रुटि / Could not save attendance');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(employeesStreamProvider(''));
    final attendanceAsync = ref.watch(attendanceForDateStreamProvider(_date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('हाजिरी भरें / Mark Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white),
            tooltip: 'हाजिरी रिपोर्ट शेयर करें / Share Report',
            onPressed: () {
              final allEmps = employeesAsync.valueOrNull ?? [];
              final emps = _focusedEmployeeId != null
                  ? allEmps.where((e) => e.id == _focusedEmployeeId).toList()
                  : allEmps;
              if (emps.isEmpty) return;
              final statusMap = {
                for (final e in emps)
                  e.id: (_empStates[e.id]?.status.isNotEmpty == true)
                      ? _empStates[e.id]!.status
                      : 'absent'
              };
              final reasonMap = {
                for (final e in emps)
                  e.id: _empStates[e.id]?.reasonController.text ?? ''
              };
              final otMap = {
                for (final e in emps)
                  e.id: _empStates[e.id]?.overtimeHours ?? 2.0
              };
              AttendanceShareService.showShareTeamSummaryDialog(
                context: context,
                employees: emps,
                statusMap: statusMap,
                reasonMap: reasonMap,
                otMap: otMap,
                date: _date,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today_rounded, color: Colors.white),
            tooltip: 'Change Date',
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime.now().add(const Duration(days: 1)),
              );
              if (d != null) _changeDate(d);
            },
          ),
        ],
      ),
      body: employeesAsync.when(
        data: (employees) {
          if (employees.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('👥', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 16),
                  Text(
                    'कोई कर्मचारी नहीं मिला\nNo active employees found',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 16, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            );
          }

          return attendanceAsync.when(
            data: (attendances) {
              _syncStatesWithData(employees, attendances);

              final visibleEmployees = _focusedEmployeeId != null
                  ? employees.where((e) => e.id == _focusedEmployeeId).toList()
                  : employees;

              // Calculate summary stats for visible employees
              int presentCount = 0;
              int absentCount = 0;
              int halfDayCount = 0;
              int otCount = 0;
              double wagesToday = 0.0;

              for (final emp in visibleEmployees) {
                final state = _empStates[emp.id];
                final status = state?.status ?? '';
                switch (status) {
                  case 'present':
                    presentCount++;
                    wagesToday += emp.dailyWageRate;
                    break;
                  case 'absent':
                    absentCount++;
                    break;
                  case 'half_day':
                    halfDayCount++;
                    wagesToday += (emp.dailyWageRate * 0.5);
                    break;
                  case 'overtime':
                    otCount++;
                    final ot = state?.overtimeHours ?? 2.0;
                    final hourly = emp.dailyWageRate > 0
                        ? (emp.dailyWageRate / 8.0) * 1.5
                        : 0.0;
                    wagesToday += emp.dailyWageRate + (ot * hourly);
                    break;
                }
              }

              return Column(
                children: [
                  if (_focusedEmployeeId != null)
                    Container(
                      width: double.infinity,
                      color: AppTheme.primary.withOpacity(0.08),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.person_rounded,
                              size: 16, color: AppTheme.primary),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'सिर्फ चुने गए स्टाफ की हाजिरी / Single Staff Mode',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onPressed: () {
                              setState(() {
                                _focusedEmployeeId = null;
                                _expandedEmployeeId = null;
                              });
                            },
                            child: const Text('सभी दिखाएं / Show All',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),

                  // ── Date & Summary Banner ──
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    color: Colors.white,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.event,
                                    color: AppTheme.primary, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'तारीख: ${_date.day}/${_date.month}/${_date.year}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'वेतन: ${formatRupees(wagesToday)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primary,
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _QuickStat(
                                count: presentCount,
                                label: 'उपस्थित (P)',
                                color: AppTheme.moneyIn),
                            _QuickStat(
                                count: absentCount,
                                label: 'गैरहाजिर (A)',
                                color: AppTheme.moneyOut),
                            _QuickStat(
                                count: halfDayCount,
                                label: 'आधा दिन (H)',
                                color: Colors.orange),
                            _QuickStat(
                                count: otCount,
                                label: 'ओवरटाइम (OT)',
                                color: Colors.blue),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            if (_focusedEmployeeId == null &&
                                visibleEmployees.length > 1) ...[
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 8),
                                    side: const BorderSide(
                                        color: AppTheme.moneyIn),
                                  ),
                                  icon: const Icon(Icons.done_all_rounded,
                                      size: 16, color: AppTheme.moneyIn),
                                  label: const Text(
                                    'सभी उपस्थित (P)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.moneyIn,
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      for (final emp in visibleEmployees) {
                                        final st = _empStates[emp.id];
                                        if (st != null && st.status.isEmpty) {
                                          st.status = 'present';
                                        }
                                      }
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              flex: 2,
                              child: InkWell(
                                onTap: () {
                                  final statusMap = {
                                    for (final e in visibleEmployees)
                                      e.id: (_empStates[e.id]
                                                  ?.status
                                                  .isNotEmpty ==
                                              true)
                                          ? _empStates[e.id]!.status
                                          : 'absent'
                                  };
                                  final reasonMap = {
                                    for (final e in visibleEmployees)
                                      e.id: _empStates[e.id]
                                              ?.reasonController
                                              .text ??
                                          ''
                                  };
                                  final otMap = {
                                    for (final e in visibleEmployees)
                                      e.id:
                                          _empStates[e.id]?.overtimeHours ?? 2.0
                                  };
                                  AttendanceShareService
                                      .showShareTeamSummaryDialog(
                                    context: context,
                                    employees: visibleEmployees,
                                    statusMap: statusMap,
                                    reasonMap: reasonMap,
                                    otMap: otMap,
                                    date: _date,
                                  );
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFA5D6A7)),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.share,
                                          size: 15, color: Color(0xFF2E7D32)),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'रिपोर्ट शेयर करें (WhatsApp)',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade900,
                                          ),
                                        ),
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
                  ),
                  const Divider(height: 1),

                  // ── Employee Attendance Rows ──
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      itemCount: visibleEmployees.length,
                      itemBuilder: (context, index) {
                        final emp = visibleEmployees[index];
                        final state = _empStates.putIfAbsent(
                          emp.id,
                          () => _EmpAttState(
                            status: '',
                            reasonController: TextEditingController(),
                          ),
                        );
                        final isExpanded = visibleEmployees.length == 1 ||
                            _expandedEmployeeId == emp.id;

                        return _EmployeeAttendanceCard(
                          key: ValueKey(emp.id),
                          employee: emp,
                          state: state,
                          date: _date,
                          isExpanded: isExpanded,
                          onToggleExpand: () {
                            setState(() {
                              _expandedEmployeeId =
                                  (_expandedEmployeeId == emp.id)
                                      ? null
                                      : emp.id;
                            });
                          },
                          onStatusChanged: (newStatus) {
                            setState(() {
                              state.status = newStatus;
                              _expandedEmployeeId = emp.id;
                            });
                          },
                          onOvertimeChanged: (hours) {
                            setState(() {
                              state.overtimeHours = hours;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text('Error loading attendance: $e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _saving
                ? null
                : () {
                    final allEmps = employeesAsync.valueOrNull ?? [];
                    final visible = _focusedEmployeeId != null
                        ? allEmps
                            .where((e) => e.id == _focusedEmployeeId)
                            .toList()
                        : allEmps;
                    if (visible.isNotEmpty) _saveAll(visible);
                  },
            child: _saving
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : Text(
                    _focusedEmployeeId != null
                        ? 'हाजिरी सेव करें / Save Attendance'
                        : 'हाजिरी सेव करें / Save Marked Attendance',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }
}

class _EmpAttState {
  String status;
  final TextEditingController reasonController;
  double overtimeHours;

  _EmpAttState({
    required this.status,
    required this.reasonController,
    this.overtimeHours = 2.0,
  });
}

class _QuickStat extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _QuickStat(
      {required this.count, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$count',
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style:
                const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _EmployeeAttendanceCard extends StatelessWidget {
  final EmployeesTableData employee;
  final _EmpAttState state;
  final DateTime date;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onStatusChanged;
  final ValueChanged<double> onOvertimeChanged;

  const _EmployeeAttendanceCard({
    super.key,
    required this.employee,
    required this.state,
    required this.date,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onStatusChanged,
    required this.onOvertimeChanged,
  });

  static const _otHourOptions = [
    0.5,
    1.0,
    1.5,
    2.0,
    2.5,
    3.0,
    4.0,
    5.0,
    6.0,
    7.0,
    8.0,
  ];

  String _statusBadgeLabel(String status) => switch (status) {
        'present' => 'P • उपस्थित',
        'absent' => 'A • गैरहाजिर',
        'half_day' => 'H • आधा',
        'overtime' => 'OT • ${state.overtimeHours.toStringAsFixed(1)}h',
        'holiday' => 'छुट्टी',
        _ => 'चुनें / Tap',
      };

  Color _statusBadgeColor(String status) => switch (status) {
        'present' => AppTheme.moneyIn,
        'absent' => AppTheme.moneyOut,
        'half_day' => Colors.orange,
        'overtime' => Colors.blue,
        'holiday' => Colors.purple,
        _ => AppTheme.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final isAbsent = state.status == 'absent';
    final isPresent = state.status == 'present';
    final isHalfDay = state.status == 'half_day';
    final isOvertime = state.status == 'overtime';
    final isMarked = state.status.isNotEmpty;

    Color cardBorder = Colors.grey.shade200;
    if (isPresent) cardBorder = AppTheme.moneyIn.withOpacity(0.35);
    if (isAbsent) cardBorder = AppTheme.moneyOut.withOpacity(0.35);
    if (isHalfDay) cardBorder = Colors.orange.withOpacity(0.35);
    if (isOvertime) cardBorder = Colors.blue.withOpacity(0.35);

    final otOptions = _otHourOptions.contains(state.overtimeHours)
        ? _otHourOptions
        : ([..._otHourOptions, state.overtimeHours]..sort());

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cardBorder, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Employee Header — tapping toggles ONLY this employee's marking panel
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onToggleExpand,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppTheme.primary.withOpacity(0.1),
                    child: Text(
                      employee.name.isNotEmpty
                          ? employee.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(employee.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          '₹${employee.dailyWageRate.toStringAsFixed(0)}/दिन • ${AppConstants.employeeTypeLabels[employee.employeeType] ?? employee.employeeType}',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusBadgeColor(state.status).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _statusBadgeLabel(state.status),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _statusBadgeColor(state.status),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
            ),

            if (isExpanded) ...[
              const SizedBox(height: 10),

              // 4 Status Action Buttons
              Row(
                children: [
                  _StatusButton(
                    label: 'P • उपस्थित',
                    selected: isPresent,
                    activeColor: AppTheme.moneyIn,
                    onTap: () => onStatusChanged('present'),
                  ),
                  const SizedBox(width: 6),
                  _StatusButton(
                    label: 'A • गैरहाजिर',
                    selected: isAbsent,
                    activeColor: AppTheme.moneyOut,
                    onTap: () => onStatusChanged('absent'),
                  ),
                  const SizedBox(width: 6),
                  _StatusButton(
                    label: 'H • आधा',
                    selected: isHalfDay,
                    activeColor: Colors.orange,
                    onTap: () => onStatusChanged('half_day'),
                  ),
                  const SizedBox(width: 6),
                  _StatusButton(
                    label: 'OT • ओवरटाइम',
                    selected: isOvertime,
                    activeColor: Colors.blue,
                    onTap: () => onStatusChanged('overtime'),
                  ),
                ],
              ),

              if (isMarked) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: const Color(0xFF25D366),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline, size: 16),
                      label: const Text('WhatsApp',
                          style: TextStyle(fontSize: 12)),
                      onPressed: () {
                        AttendanceShareService.showShareIndividualDialog(
                          context: context,
                          employee: employee,
                          status: state.status,
                          date: date,
                          absenceReason:
                              state.reasonController.text.trim().isNotEmpty
                                  ? state.reasonController.text.trim()
                                  : null,
                          overtimeHours: state.status == 'overtime'
                              ? state.overtimeHours
                              : null,
                        );
                      },
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: Colors.blue.shade700,
                      ),
                      icon: const Icon(Icons.sms_outlined, size: 16),
                      label: const Text('SMS', style: TextStyle(fontSize: 12)),
                      onPressed: () {
                        AttendanceShareService.showShareIndividualDialog(
                          context: context,
                          employee: employee,
                          status: state.status,
                          date: date,
                          absenceReason:
                              state.reasonController.text.trim().isNotEmpty
                                  ? state.reasonController.text.trim()
                                  : null,
                          overtimeHours: state.status == 'overtime'
                              ? state.overtimeHours
                              : null,
                        );
                      },
                    ),
                  ],
                ),
              ],

              // Voice Reason Area for Absence
              if (isAbsent) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'अनुपस्थिति का कारण / Absence Reason (माइक दबाकर बोलें):',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.red),
                      ),
                      const SizedBox(height: 6),
                      VoiceReasonField(
                        controller: state.reasonController,
                        labelText: 'कारण लिखें या बोलें / Reason',
                        hintText: 'e.g. बीमार था, गाँव गया है...',
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],

              // Overtime hours input
              if (isOvertime) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 18, color: Colors.blue),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('अतिरिक्त घंटे / Overtime Hours:',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      DropdownButton<double>(
                        value: state.overtimeHours,
                        items: otOptions
                            .map((h) => DropdownMenuItem<double>(
                                  value: h,
                                  child: Text(
                                      '${h % 1 == 0 ? h.toInt() : h} घंटे / hrs'),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) onOvertimeChanged(v);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? activeColor : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? activeColor : Colors.grey.shade300,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
