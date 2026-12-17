import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:pasabaygo/core/constants/app_colors.dart';
import 'package:pasabaygo/core/widgets/status_badge.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/admin/providers/admin_auth_provider.dart';
import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';

/// ADMIN SCREEN 09: Schedule Management
class ScheduleManagementScreen extends StatefulWidget {
  const ScheduleManagementScreen({super.key});

  @override
  State<ScheduleManagementScreen> createState() =>
      _ScheduleManagementScreenState();
}

class _ScheduleManagementScreenState extends State<ScheduleManagementScreen> {
  String _viewMode = 'Weekly';

  static const List<String> _slots = [
    '08:00 AM - 10:00 AM',
    '10:00 AM - 12:00 PM',
    '01:00 PM - 03:00 PM',
    '03:00 PM - 05:00 PM',
    '05:30 PM - 07:30 PM',
  ];

  void _showRescheduleDialog(
    BuildContext context,
    RequestModel req,
    AdminDashboardProvider dash,
    String adminName,
  ) {
    var selectedSlot = _slots.contains(req.scheduledTimeSlot)
        ? req.scheduledTimeSlot
        : _slots.first;
    var selectedDate = req.scheduledDate;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: Text('Reschedule ${req.id}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) {
                    setStateDialog(() => selectedDate = picked);
                  }
                },
                icon: const Icon(Icons.calendar_today_rounded, size: 16),
                label: Text(DateFormat('MMM d, y').format(selectedDate)),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedSlot,
                decoration: const InputDecoration(labelText: 'Time Slot'),
                items: _slots
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setStateDialog(() => selectedSlot = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                dash.rescheduleRequest(
                  requestId: req.id,
                  newDate: selectedDate,
                  newTimeSlot: selectedSlot,
                  adminName: adminName,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Save Schedule'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dash = context.watch<AdminDashboardProvider>();
    final adminName =
        context.watch<AdminAuthProvider>().currentAdmin?.fullName ?? 'Admin';
    final now = DateTime.now();

    final scheduled = dash.requests.where((r) {
      if (_viewMode == 'Daily') {
        return r.scheduledDate.year == now.year &&
            r.scheduledDate.month == now.month &&
            r.scheduledDate.day == now.day;
      }
      if (_viewMode == 'Weekly') {
        return r.scheduledDate
            .isAfter(now.subtract(const Duration(days: 7)));
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Schedule Management',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Operating Hours: ${dash.settings.operatingHours}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: ['Daily', 'Weekly', 'Monthly'].map((mode) {
              final selected = _viewMode == mode;
              return ChoiceChip(
                label: Text('$mode View'),
                selected: selected,
                onSelected: (_) => setState(() => _viewMode = mode),
                selectedColor: AppColors.primaryPurple,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.primaryText,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          ...scheduled.map(
            (r) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.id} • ${r.serviceName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        Text(
                          '${DateFormat('EEE, MMM d, y').format(r.scheduledDate)} • ${r.scheduledTimeSlot}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          'Rider: ${r.riderId ?? 'Unassigned'} • Customer: ${r.customerName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: r.status),
                  const SizedBox(width: 8),
                  if (r.status != RequestStatus.completed &&
                      r.status != RequestStatus.cancelled)
                    TextButton(
                      onPressed: () =>
                          _showRescheduleDialog(context, r, dash, adminName),
                      child: const Text('Reschedule'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
