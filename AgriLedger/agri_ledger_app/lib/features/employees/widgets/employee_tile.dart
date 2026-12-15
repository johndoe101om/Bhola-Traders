// lib/features/employees/widgets/employee_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import '../screens/add_employee_screen.dart';
import '../screens/attendance_calendar_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/employee_detail_screen.dart';
import '../screens/employee_payment_screen.dart';
import 'employee_exit_dialogs.dart';

class EmployeeTile extends ConsumerWidget {
  final EmployeesTableData employee;
  final VoidCallback? onRefresh;

  const EmployeeTile({super.key, required this.employee, this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLeft = !employee.isActive;
    final accentColor = isLeft ? Colors.orange.shade800 : AppTheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isLeft
            ? BorderSide(color: Colors.orange.shade200, width: 1)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EmployeeDetailScreen(employeeId: employee.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    employee.name.isNotEmpty
                        ? employee.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: accentColor),
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Name + Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isLeft
                            ? AppTheme.textSecondary
                            : AppTheme.textPrimary,
                      ),
                    ),
                    if (employee.phone != null && employee.phone!.isNotEmpty)
                      Text(
                        employee.phone!,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.textSecondary),
                      ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            AppConstants.employeeTypeLabels[
                                    employee.employeeType] ??
                                employee.employeeType,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (employee.teamGroup != null &&
                            employee.teamGroup!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              employee.teamGroup!,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.blue.shade800,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        if (isLeft)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Text(
                              employee.leftDate != null &&
                                      employee.leftDate!.isNotEmpty
                                  ? 'काम छोड़ा • ${formatDateYmd(employee.leftDate!)}'
                                  : 'काम छोड़ा / Left',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.orange.shade900,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (isLeft &&
                        employee.leaveReason != null &&
                        employee.leaveReason!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'कारण: ${employee.leaveReason}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.orange.shade900,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Wage
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRupees(employee.dailyWageRate),
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color:
                            isLeft ? AppTheme.textSecondary : AppTheme.moneyIn),
                  ),
                  const Text('प्रति दिन / Day',
                      style: TextStyle(
                          fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),

              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppTheme.textHint),
                onSelected: (val) async {
                  if (val == 'detail') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EmployeeDetailScreen(employeeId: employee.id),
                      ),
                    );
                  } else if (val == 'mark_attendance') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AttendanceScreen(initialEmployeeId: employee.id),
                      ),
                    );
                  } else if (val == 'attendance') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AttendanceCalendarScreen(
                            initialEmployeeId: employee.id),
                      ),
                    );
                  } else if (val == 'pay') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EmployeePaymentScreen(
                            initialEmployeeId: employee.id),
                      ),
                    );
                  } else if (val == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddEmployeeScreen(employeeTableData: employee),
                      ),
                    );
                  } else if (val == 'mark_left') {
                    await showMarkEmployeeLeftDialog(context, ref, employee);
                  } else if (val == 'rejoin') {
                    await showRejoinEmployeeDialog(context, ref, employee);
                  } else if (val == 'delete') {
                    final confirm = await confirmDialog(
                      context,
                      title: 'हटाएं? / Delete?',
                      message:
                          'क्या आप वाकई ${employee.name} को हटाना चाहते हैं?',
                    );
                    if (confirm) {
                      try {
                        await ref
                            .read(appRepositoryProvider)
                            .deleteEmployee(employee.id);
                        if (context.mounted) {
                          showSuccess(context, 'हटा दिया गया / Deleted');
                        }
                      } catch (e) {
                        debugPrint('[EmployeeTile] Delete error: $e');
                        if (context.mounted) {
                          showError(context,
                              'हटाने में त्रुटि / Could not delete employee');
                        }
                      }
                    }
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'detail', child: Text('विवरण / Details')),
                  if (employee.isActive)
                    const PopupMenuItem(
                        value: 'mark_attendance',
                        child: Text('हाजिरी भरें / Mark Attendance')),
                  const PopupMenuItem(
                      value: 'attendance',
                      child: Text('हाजिरी कैलेंडर / Calendar')),
                  PopupMenuItem(
                      value: 'pay',
                      child: Text(employee.isActive
                          ? 'भुगतान दर्ज करें / Record Payment'
                          : 'हिसाब / Settle Payment')),
                  const PopupMenuItem(
                      value: 'edit', child: Text('एडिट करें / Edit')),
                  if (employee.isActive)
                    PopupMenuItem(
                      value: 'mark_left',
                      child: Text('काम छोड़ा / Mark Left',
                          style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.w600)),
                    )
                  else
                    const PopupMenuItem(
                      value: 'rejoin',
                      child: Text('वापस जोड़ें / Rejoin Work',
                          style: TextStyle(
                              color: AppTheme.moneyIn,
                              fontWeight: FontWeight.w600)),
                    ),
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('हटाएं / Delete',
                          style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
