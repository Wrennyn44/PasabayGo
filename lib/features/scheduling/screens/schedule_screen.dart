import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/loading_widget.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../providers/request_provider.dart';
import '../../../services/request_service.dart';

/// SCREEN 08: Schedule Screen
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate;
  String? _selectedSlotLabel;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final draft = context.read<RequestProvider>().draft;
    _selectedDate = draft.scheduledDate != null &&
            !draft.scheduledDate!.isBefore(today)
        ? draft.scheduledDate!
        : today;
    _selectedSlotLabel = draft.scheduledTimeSlot;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RequestProvider>().loadTimeSlots(_selectedDate);
    });
  }

  Future<void> _onDateChanged(DateTime date) async {
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _selectedSlotLabel = null;
    });
    await context.read<RequestProvider>().loadTimeSlots(_selectedDate);
  }

  void _continueToSummary() {
    if (_selectedSlotLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an available time slot.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<RequestProvider>().setSchedule(
          date: _selectedDate,
          timeSlot: _selectedSlotLabel!,
        );

    Navigator.of(context).pushNamed(AppRouter.requestSummary);
  }

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<RequestProvider>();
    final now = DateTime.now();
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = firstDate.add(const Duration(days: 30));

    final slots = requestProvider.timeSlots;
    final periods = ['Morning', 'Afternoon', 'Evening'];

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Schedule Date & Time',
        subtitle: 'Step 2 of 3 • Pick your preferred slot',
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Calendar Date Picker Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  onDateChanged: _onDateChanged,
                ),
              ),
              const SizedBox(height: 20),

              // Selected Date & Time Summary Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightPurpleTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_available_rounded,
                      color: AppColors.primaryPurple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, MMMM d, y')
                                .format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedSlotLabel ?? 'Select a time slot below',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _selectedSlotLabel != null
                                  ? AppColors.primaryPurple
                                  : AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (requestProvider.isLoadingSlots)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: LoadingWidget(message: 'Loading available slots...'),
                )
              else
                ...periods.map((period) {
                  final periodSlots =
                      slots.where((s) => s.period == period).toList();
                  if (periodSlots.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          period,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: periodSlots
                              .map((slot) => _buildSlotTile(slot))
                              .toList(),
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 12),
              CustomButton(
                label: 'Continue to Summary',
                variant: CustomButtonVariant.accent,
                icon: Icons.arrow_forward_rounded,
                onPressed: _continueToSummary,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlotTile(TimeSlotOption slot) {
    final isSelected = _selectedSlotLabel == slot.label;
    final isEnabled = slot.isAvailable;

    return InkWell(
      onTap: isEnabled
          ? () => setState(() => _selectedSlotLabel = slot.label)
          : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: !isEnabled
              ? AppColors.lightBackground
              : isSelected
                  ? AppColors.primaryPurple
                  : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: !isEnabled
                ? AppColors.border
                : isSelected
                    ? AppColors.primaryPurple
                    : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              slot.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: !isEnabled
                    ? AppColors.secondaryText.withValues(alpha: 0.6)
                    : isSelected
                        ? Colors.white
                        : AppColors.primaryText,
              ),
            ),
            if (!isEnabled)
              Text(
                'Unavailable',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.error.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
