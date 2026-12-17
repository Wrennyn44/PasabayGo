import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/request_model.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 13: My Requests Screen
class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  static const List<String> _filters = [
    'All',
    'Pending',
    'Ongoing',
    'Completed',
    'Cancelled',
  ];

  String _activeFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final requestProvider = context.watch<RequestProvider>();
    final items = requestProvider.getByFilter(_activeFilter);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('My Requests'),
        actions: [
          IconButton(
            tooltip: 'New Request',
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.primaryPurple,
            ),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRouter.serviceSelection);
            },
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: ResponsiveConstrainedBody(
        maxWidth: 720,
        child: Column(
          children: [
            // Filter Tabs
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final selected = _activeFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _activeFilter = filter),
                      selectedColor: AppColors.primaryPurple,
                      backgroundColor: AppColors.lightBackground,
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.primaryText,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.primaryPurple
                            : AppColors.border,
                      ),
                    );
                  },
                ),
              ),
            ),

            // Request List or Empty State
            Expanded(
              child: items.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _RequestCard(request: items[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.lightPurpleTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inbox_outlined,
                size: 36,
                color: AppColors.primaryPurple,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No $_activeFilter Requests',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Book a local delivery or errand anytime from the services menu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(AppRouter.serviceSelection);
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Book a Service'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(180, 46),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final RequestModel request;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                request.id,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryPurple,
                ),
              ),
              const Spacer(),
              StatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${request.type.label} • ${request.serviceName}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Requested: ${DateFormat('MMM d, y').format(request.createdAt)}',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Scheduled: ${DateFormat('MMM d, y').format(request.scheduledDate)} • ${request.scheduledTimeSlot}',
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.secondaryText,
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated Fee',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  Text(
                    '${AppStrings.currencySymbol}${request.totalEstimatedAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (request.status == RequestStatus.completed &&
                  !request.hasReview) ...[
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.rateReview,
                      arguments: request.id,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(86, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Rate'),
                ),
                const SizedBox(width: 8),
              ],
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRouter.trackRequest,
                    arguments: request.id,
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(110, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('View Details'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
