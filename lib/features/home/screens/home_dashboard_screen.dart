import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/request_model.dart';
import '../../../models/service_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/request_provider.dart';

/// SCREEN 04: Customer Home Dashboard
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.onOpenRequestsTab,
    required this.onOpenNotificationsTab,
    required this.onOpenProfileTab,
  });

  final VoidCallback onOpenRequestsTab;
  final VoidCallback onOpenNotificationsTab;
  final VoidCallback onOpenProfileTab;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final _searchController = TextEditingController();
  final _bannerController = PageController();
  String _searchQuery = '';
  int _bannerPage = 0;

  static const List<({String title, String subtitle, String cta})> _banners = [
    (
      title: 'Fast. Reliable. Local.',
      subtitle: 'Deliveries and errands\nmade easy!',
      cta: 'Book Now',
    ),
    (
      title: 'Same-Day Errands.',
      subtitle: 'Groceries, meds, and bills\nhandled with care.',
      cta: 'Request Errand',
    ),
    (
      title: 'Schedule Ahead.',
      subtitle: 'Pick Morning, Afternoon,\nor Evening slots.',
      cta: 'Schedule Now',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _openService(ServiceModel service) {
    final requestProvider = context.read<RequestProvider>();
    if (service.category == ServiceCategory.localDelivery) {
      requestProvider.startDeliveryDraft(serviceName: service.name);
      Navigator.of(context).pushNamed(
        AppRouter.deliveryRequest,
        arguments: service.name,
      );
    } else {
      requestProvider.startErrandDraft(serviceName: service.name);
      Navigator.of(context).pushNamed(
        AppRouter.errandRequest,
        arguments: service.name,
      );
    }
  }

  void _handleRateUsTap(RequestProvider requestProvider) {
    final completedUnreviewed = requestProvider.requests.where(
      (r) => r.status == RequestStatus.completed && !r.hasReview,
    );
    if (completedUnreviewed.isNotEmpty) {
      Navigator.of(context).pushNamed(
        AppRouter.rateReview,
        arguments: completedUnreviewed.first.id,
      );
    } else {
      Navigator.of(context).pushNamed(AppRouter.myReviews);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final requestProvider = context.watch<RequestProvider>();
    final unreadCount = context.watch<NotificationProvider>().unreadCount;

    final activeRequest = requestProvider.activeRequest;
    final recentRequests = requestProvider.requests.take(3).toList();
    final popularServices =
        requestProvider.services.where((s) => s.isPopular).toList();

    final filteredServices = _searchQuery.trim().isEmpty
        ? <ServiceModel>[]
        : requestProvider.services
            .where(
              (s) =>
                  s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                  s.description
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase()),
            )
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          maxWidth: 720,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Brand Header: Logo + PASABAYGO + Bell + Avatar
                Row(
                  children: [
                    const _CompactBrandLogo(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                              children: [
                                TextSpan(
                                  text: 'PASABAY',
                                  style: TextStyle(
                                    color: AppColors.primaryPurple,
                                  ),
                                ),
                                TextSpan(
                                  text: 'GO',
                                  style: TextStyle(
                                    color: AppColors.accentOrange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            'Your Local Delivery and Errand Partner',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onOpenNotificationsTab,
                      icon: Badge(
                        isLabelVisible: unreadCount > 0,
                        label: Text('$unreadCount'),
                        backgroundColor: AppColors.error,
                        child: const Icon(
                          Icons.notifications_rounded,
                          color: AppColors.primaryPurple,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: widget.onOpenProfileTab,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.lightPurpleTint,
                        backgroundImage: !kIsWeb &&
                                user?.profileImagePath != null &&
                                user!.profileImagePath!.isNotEmpty
                            ? FileImage(File(user.profileImagePath!))
                            : null,
                        child: (user?.profileImagePath == null ||
                                user!.profileImagePath!.isEmpty ||
                                kIsWeb)
                            ? Text(
                                (user?.firstName.isNotEmpty ?? false)
                                    ? user!.firstName[0].toUpperCase()
                                    : 'J',
                                style: const TextStyle(
                                  color: AppColors.primaryPurple,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 2. Greeting
                Text(
                  'Hello, ${user?.fullName ?? 'Customer'}!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Let's get your delivery or errand done today.",
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Rounded Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.06),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search services...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.secondaryText,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(
                          color: AppColors.primaryPurple,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

                if (_searchQuery.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildSearchResults(filteredServices),
                ],
                const SizedBox(height: 18),

                // 4. Promotional Banner Carousel + 3-Dot Indicator
                SizedBox(
                  height: 158,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: _banners.length,
                    onPageChanged: (index) =>
                        setState(() => _bannerPage = index),
                    itemBuilder: (context, index) {
                      final banner = _banners[index];
                      return _PromoBannerCard(
                        title: banner.title,
                        subtitle: banner.subtitle,
                        ctaLabel: banner.cta,
                        onPressed: () {
                          if (index == 1) {
                            requestProvider.startErrandDraft();
                            Navigator.of(context).pushNamed(
                              AppRouter.errandRequest,
                            );
                          } else {
                            Navigator.of(context).pushNamed(
                              AppRouter.serviceSelection,
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_banners.length, (index) {
                    final isActive = _bannerPage == index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primaryPurple
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 18),

                // 5. Our Services Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Our Services',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          AppRouter.serviceSelection,
                        );
                      },
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('See All'),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useRow = constraints.maxWidth >= 320;
                    final deliveryCard = _SoftServiceCard(
                      title: 'Local Delivery',
                      description:
                          'Send packages, documents, and other items.',
                      buttonLabel: 'Book Delivery',
                      cardColor: const Color(0xFFF3EEFC),
                      iconColor: AppColors.primaryPurple,
                      icon: Icons.inventory_2_rounded,
                      showSpeedLines: true,
                      onTap: () {
                        requestProvider.startDeliveryDraft();
                        Navigator.of(context).pushNamed(
                          AppRouter.deliveryRequest,
                        );
                      },
                    );
                    final errandCard = _SoftServiceCard(
                      title: 'Errand Service',
                      description:
                          'Let a rider handle your everyday errands.',
                      buttonLabel: 'Request an Errand',
                      cardColor: const Color(0xFFFFF4E8),
                      iconColor: AppColors.accentOrange,
                      icon: Icons.shopping_bag_rounded,
                      showSpeedLines: false,
                      onTap: () {
                        requestProvider.startErrandDraft();
                        Navigator.of(context).pushNamed(
                          AppRouter.errandRequest,
                        );
                      },
                    );

                    if (useRow) {
                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: deliveryCard),
                            const SizedBox(width: 12),
                            Expanded(child: errandCard),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        deliveryCard,
                        const SizedBox(height: 12),
                        errandCard,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 22),

                // 6. Quick Actions
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _QuickActionTile(
                      icon: Icons.calendar_month_outlined,
                      label: 'Schedule',
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRouter.serviceSelection,
                        );
                      },
                    ),
                    const SizedBox(width: 10),
                    _QuickActionTile(
                      icon: Icons.location_on_rounded,
                      label: 'Track Request',
                      onTap: () {
                        if (activeRequest != null) {
                          Navigator.of(context).pushNamed(
                            AppRouter.trackRequest,
                            arguments: activeRequest.id,
                          );
                        } else {
                          widget.onOpenRequestsTab();
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _QuickActionTile(
                      icon: Icons.star_rounded,
                      label: 'Rate Us',
                      onTap: () => _handleRateUsTap(requestProvider),
                    ),
                    const SizedBox(width: 10),
                    _QuickActionTile(
                      icon: Icons.headset_mic_outlined,
                      label: 'Help & Support',
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRouter.helpSupport,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 7. Your Current Request Banner
                if (activeRequest != null) ...[
                  _CurrentRequestCard(
                    request: activeRequest,
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRouter.trackRequest,
                        arguments: activeRequest.id,
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                ],

                // 8. Popular Services
                const Text(
                  'Popular Services',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 110,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: popularServices.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final srv = popularServices[index];
                      return InkWell(
                        onTap: () => _openService(srv),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 175,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.lightBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    srv.icon,
                                    color: AppColors.primaryPurple,
                                    size: 22,
                                  ),
                                  const Spacer(),
                                  Text(
                                    'From ${AppStrings.currencySymbol}${srv.baseFee.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accentOrange,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                srv.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                srv.category.label,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),

                // 9. Recent Activities
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Activities',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryText,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onOpenRequestsTab,
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (recentRequests.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No recent requests yet.',
                          style: TextStyle(color: AppColors.secondaryText),
                        ),
                      ),
                    ),
                  )
                else
                  ...recentRequests.map(
                    (req) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRouter.trackRequest,
                            arguments: req.id,
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.lightBackground,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.lightPurpleTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  req.type == RequestType.localDelivery
                                      ? Icons.local_shipping_rounded
                                      : Icons.shopping_bag_rounded,
                                  color: AppColors.primaryPurple,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${req.serviceName} • ${req.id}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      DateFormat('MMM d, y • h:mm a')
                                          .format(req.createdAt),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${AppStrings.currencySymbol}${req.totalEstimatedAmount.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  StatusBadge(status: req.status),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(List<ServiceModel> results) {
    if (results.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.lightBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Text(
          'No matching services found.',
          style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: results
            .map(
              (srv) => ListTile(
                leading: Icon(srv.icon, color: AppColors.primaryPurple),
                title: Text(
                  srv.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  srv.category.label,
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openService(srv),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CompactBrandLogo extends StatelessWidget {
  const _CompactBrandLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 36,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Positioned(
            left: 0,
            top: 9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 10,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 13,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryPurple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 8,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: AppColors.primaryPurple,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryPurple, AppColors.secondaryPurple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.inventory_2_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                Positioned(
                  right: 3,
                  bottom: 3,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.accentOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6A29C2),
            AppColors.primaryPurple,
            AppColors.secondaryPurple,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Decorative orange wave on right edge
            Positioned(
              right: -28,
              top: -24,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.accentOrange.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 26,
              bottom: -48,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentOrange,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.94),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: onPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentOrange,
                            foregroundColor: AppColors.primaryText,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(ctaLabel),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward_rounded, size: 15),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.delivery_dining_rounded,
                              color: Colors.white,
                              size: 56,
                            ),
                            Positioned(
                              left: 12,
                              top: 16,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.accentOrange,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.inventory_2_rounded,
                                  color: Colors.white,
                                  size: 14,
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
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftServiceCard extends StatelessWidget {
  const _SoftServiceCard({
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.cardColor,
    required this.iconColor,
    required this.icon,
    required this.showSpeedLines,
    required this.onTap,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final Color cardColor;
  final Color iconColor;
  final IconData icon;
  final bool showSpeedLines;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: iconColor.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showSpeedLines) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 14,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 18,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryPurple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 11,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
              ],
              Icon(
                icon,
                color: iconColor,
                size: 52,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: AppColors.secondaryText,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentOrange,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(38),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(buttonLabel, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryPurple, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentRequestCard extends StatelessWidget {
  const _CurrentRequestCard({
    required this.request,
    required this.onTap,
  });

  final RequestModel request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0EBFA),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                request.type == RequestType.localDelivery
                    ? Icons.inventory_2_rounded
                    : Icons.shopping_bag_rounded,
                color: AppColors.primaryPurple,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Current Request',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '#${request.id}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryText,
                        ),
                      ),
                      StatusBadge(status: request.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${request.type == RequestType.localDelivery ? 'Delivery' : 'Errand'} • ${DateFormat('MMM d, y').format(request.scheduledDate)} • ${request.scheduledTimeSlot}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.primaryPurple,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
