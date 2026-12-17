import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pasabaygo/admin/providers/admin_dashboard_provider.dart';
import 'package:pasabaygo/admin/services/admin_auth_service.dart';
import 'package:pasabaygo/admin/services/admin_data_service.dart';
import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/main_admin.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/providers/request_provider.dart';
import 'package:pasabaygo/rider/models/task_model.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/services/task_service.dart';
import 'package:pasabaygo/services/api_client.dart';
import 'package:pasabaygo/services/request_service.dart';
import 'package:pasabaygo/services/shared_mock_backend.dart';

Widget _buildAdminTestApp() {
  final apiClient = ApiClient();
  return PasabayGoAdminApp(
    adminAuthService: AdminAuthService(apiClient: apiClient),
    adminDataService: AdminDataService(apiClient: apiClient),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedMockBackend.instance.seedDefaults();
  });

  testWidgets('Admin Login -> Dashboard Overview renders desktop shell', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(_buildAdminTestApp());
    expect(find.text('PASABAYGO Administration'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'AdminGO');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');

    final signInBtn = find.widgetWithText(
      ElevatedButton,
      'Sign In to Dashboard',
    );
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Overview'), findsOneWidget);
    expect(find.text('Total Customers'), findsOneWidget);
    expect(find.text('Registered Riders'), findsOneWidget);
    expect(find.text('Needs Attention'), findsOneWidget);
  });

  test('Unauthorized customer/rider credentials cannot access Admin', () async {
    final authService = AdminAuthService(apiClient: ApiClient());
    expect(
      () => authService.login(
        email: AppStrings.demoEmail,
        password: AppStrings.demoPassword,
        rememberMe: false,
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test(
    'Full 3-role E2E Tests 1-13 (Local Delivery + Errand + Validation)',
    () async {
      final apiClient = ApiClient();
      final customerProvider = RequestProvider(
        requestService: RequestService(apiClient: apiClient),
      );
      final adminProvider = AdminDashboardProvider(
        dataService: AdminDataService(apiClient: apiClient),
      );
      final riderProvider = RiderTaskProvider(
        taskService: TaskService(apiClient: apiClient),
      );

      // Register Rider A and an unapproved/offline Rider B via Admin
      SharedMockBackend.instance.recordRiderAccount(
        id: 'RDR-01',
        fullName: 'Kerwin Noja',
        email: 'kerwin@pasabaygo.local',
        phoneNumber: '09185550192',
        vehicleType: 'Motorcycle',
        plateNumber: 'NXY 4821',
      );
      adminProvider.addRider(
        fullName: 'Pending Rider',
        email: 'pending@pasabaygo.local',
        phoneNumber: '09170009999',
        vehicleType: 'Motorcycle',
        plateNumber: 'PEND 01',
        adminName: 'AdminGO',
      );
      final pendingRiderId = adminProvider.riders.last.id;
      adminProvider.toggleRiderActive(pendingRiderId, 'AdminGO');

      // TEST 1: Customer creates a Local Delivery request
      customerProvider.startDeliveryDraft(serviceName: 'Package Delivery');
      customerProvider.updateDeliveryDetails(
        serviceName: 'Package Delivery',
        pickupAddress: '10 Quezon Ave., Quezon City',
        destinationAddress: '50 Ayala Ave., Makati City',
        recipientName: 'Leo Santos',
        recipientContact: '09170001111',
        itemCategory: 'Parcel / Box',
        itemDescription: 'Office documents & laptop stand',
        packageSize: PackageSize.medium,
      );
      customerProvider.setSchedule(
        date: DateTime.now().add(const Duration(days: 4)),
        timeSlot: '01:00 PM - 03:00 PM',
      );
      final deliveryReq = await customerProvider.submitDraft(
        customerName: 'Juan Dela Cruz',
        customerPhone: '09171234567',
      );

      // TEST 2: Admin sees request in Pending Requests
      expect(
        adminProvider.requests.any(
          (r) => r.id == deliveryReq.id && r.status == RequestStatus.pending,
        ),
        isTrue,
      );

      // TEST 3: Admin approves the request
      adminProvider.approveRequest(deliveryReq.id, 'PASABAYGO Admin');
      expect(
        adminProvider.requests
            .firstWhere((r) => r.id == deliveryReq.id)
            .status,
        RequestStatus.approved,
      );

      // TEST 4: Admin assigns Rider A (RDR-01)
      final assignedOk = adminProvider.assignRider(
        requestId: deliveryReq.id,
        riderId: 'RDR-01',
        adminName: 'PASABAYGO Admin',
      );
      expect(assignedOk, isTrue);

      // Duplicate assignment prevention
      final duplicateOk = adminProvider.assignRider(
        requestId: deliveryReq.id,
        riderId: 'RDR-01',
        adminName: 'PASABAYGO Admin',
      );
      expect(duplicateOk, isFalse);

      // Unavailable / inactive rider prevention
      final pendingRiderAssign = adminProvider.assignRider(
        requestId: deliveryReq.id,
        riderId: pendingRiderId,
        adminName: 'AdminGO',
      );
      expect(pendingRiderAssign, isFalse);

      // TEST 5: Rider A sees assigned task
      await riderProvider.loadTasks('RDR-01');
      expect(riderProvider.getById(deliveryReq.id), isNotNull);

      // TEST 6: Rider A accepts task
      await riderProvider.acceptTask(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
      );

      // TEST 7: Customer sees updated Rider Accepted status
      customerProvider.refreshFromBackend();
      expect(
        customerProvider.getById(deliveryReq.id)?.status,
        RequestStatus.riderAccepted,
      );

      // TEST 8 & 9: Rider updates progress & Admin monitors In Progress
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.arrivedAtPickup,
      );
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.pickedUp,
      );
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.inProgress,
      );
      expect(
        adminProvider.requests
            .firstWhere((r) => r.id == deliveryReq.id)
            .status,
        RequestStatus.inProgress,
      );

      // TEST 10 & 11: Rider uploads proof & completes; Admin sees Completed
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.outForDelivery,
      );
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.arrivedAtDestination,
      );
      await riderProvider.updateTaskStatus(
        requestId: deliveryReq.id,
        authenticatedRiderId: 'RDR-01',
        nextStatus: RiderTaskStatus.completed,
        completionProofPath: '/proof/pod_123.jpg',
      );
      expect(
        adminProvider.requests
            .firstWhere((r) => r.id == deliveryReq.id)
            .status,
        RequestStatus.completed,
      );

      // TEST 12 & 13: Customer submits review & Admin sees it
      customerProvider.refreshFromBackend();
      await customerProvider.submitReview(
        requestId: deliveryReq.id,
        rating: 5,
        comment: 'Smooth synchronized delivery!',
      );
      expect(
        adminProvider.reviews.any((r) => r.requestId == deliveryReq.id),
        isTrue,
      );
      expect(adminProvider.activityLogs.isNotEmpty, isTrue);
    },
  );
}
