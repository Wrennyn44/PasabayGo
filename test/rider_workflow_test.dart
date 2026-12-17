import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pasabaygo/core/constants/app_strings.dart';
import 'package:pasabaygo/main_rider.dart';
import 'package:pasabaygo/models/request_model.dart';
import 'package:pasabaygo/providers/request_provider.dart';
import 'package:pasabaygo/rider/models/rider_profile_model.dart';
import 'package:pasabaygo/rider/models/task_model.dart';
import 'package:pasabaygo/rider/providers/rider_task_provider.dart';
import 'package:pasabaygo/rider/services/earnings_service.dart';
import 'package:pasabaygo/rider/services/rider_auth_service.dart';
import 'package:pasabaygo/rider/services/rider_notification_service.dart';
import 'package:pasabaygo/rider/services/rider_service.dart';
import 'package:pasabaygo/rider/services/task_service.dart';
import 'package:pasabaygo/services/api_client.dart';
import 'package:pasabaygo/services/request_service.dart';
import 'package:pasabaygo/services/shared_mock_backend.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedMockBackend.instance.seedDefaults();
  });

  testWidgets('Rider Splash -> Login -> Rider Dashboard', (tester) async {
    final apiClient = ApiClient();
    final authService = RiderAuthService(apiClient: apiClient);
    await tester.runAsync(() async {
      await authService.registerRider(
        fullName: 'Kerwin Noja',
        email: 'kerwin.noja@pasabaygo.local',
        phoneNumber: '09185550192',
        password: 'riderpassword123',
        vehicle: const VehicleInfoModel(
          vehicleType: 'Motorcycle',
          brand: 'Honda',
          model: 'Click 125i',
          plateNumber: 'NXY 4821',
          color: 'Black',
        ),
      );
      await authService.logout();
    });

    await tester.pumpWidget(
      PasabayGoRiderApp(
        riderAuthService: authService,
        riderService: RiderService(apiClient: apiClient),
        taskService: TaskService(apiClient: apiClient),
        earningsService: EarningsService(apiClient: apiClient),
        notificationService: RiderNotificationService(apiClient: apiClient),
      ),
    );
    expect(find.text(AppStrings.riderTagline), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('Rider Sign In'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'kerwin.noja@pasabaygo.local',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'riderpassword123',
    );

    final loginBtn = find.widgetWithText(ElevatedButton, 'Login as Rider');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Kerwin Noja!'), findsOneWidget);
    expect(find.text('Availability Status'), findsOneWidget);
    expect(find.text('Current Assignment'), findsOneWidget);
  });

  test('Unregistered or wrong rider credentials cannot log in', () async {
    final authService = RiderAuthService(apiClient: ApiClient());
    expect(
      () => authService.login(
        identifier: 'unknown.rider@pasabaygo.local',
        password: 'wrongpassword',
        rememberMe: false,
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('End-to-End Tests 1-12: Customer -> Admin -> Rider A -> Rating & Rider B isolation', () async {
    final apiClient = ApiClient();
    final customerRequestProvider = RequestProvider(
      requestService: RequestService(apiClient: apiClient),
    );
    final riderTaskService = TaskService(apiClient: apiClient);
    final riderATaskProvider = RiderTaskProvider(taskService: riderTaskService);

    // TEST 1: Customer submits a Local Delivery request
    customerRequestProvider.startDeliveryDraft(serviceName: 'Package Delivery');
    customerRequestProvider.updateDeliveryDetails(
      serviceName: 'Package Delivery',
      pickupAddress: '100 Aurora Blvd, Quezon City',
      destinationAddress: '55 Ayala Ave, Makati City',
      recipientName: 'Ana Cruz',
      recipientContact: '09171112222',
      itemCategory: 'Parcel / Box',
      itemDescription: 'Laptop charger',
      packageSize: PackageSize.small,
    );
    customerRequestProvider.setSchedule(
      date: DateTime.now().add(const Duration(days: 2)),
      timeSlot: '10:00 AM - 12:00 PM',
    );
    final created = await customerRequestProvider.submitDraft(
      customerName: 'Juan Dela Cruz',
      customerPhone: '09171234567',
    );
    expect(created.status, RequestStatus.pending);

    // TEST 2: Administrator assigns the request to Rider A (RDR-01)
    SharedMockBackend.instance.adminAssignRequest(
      requestId: created.id,
      riderId: 'RDR-01',
    );

    // TEST 3: Rider A sees the assignment in the Rider Application
    await riderATaskProvider.loadTasks('RDR-01');
    final assignedTask = riderATaskProvider.getById(created.id);
    expect(assignedTask, isNotNull);
    expect(assignedTask!.status, RiderTaskStatus.assigned);

    // TEST 12: Rider B (RDR-02) cannot access Rider A's assigned task
    final riderBTaskProvider = RiderTaskProvider(taskService: riderTaskService);
    await riderBTaskProvider.loadTasks('RDR-02');
    expect(riderBTaskProvider.getById(created.id), isNull);
    expect(
      () => riderTaskService.acceptTask(
        requestId: created.id,
        authenticatedRiderId: 'RDR-02',
      ),
      throwsA(isA<ApiException>()),
    );

    // TEST 4: Rider A accepts the request
    final accepted = await riderATaskProvider.acceptTask(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
    );
    expect(accepted?.status, RiderTaskStatus.accepted);

    // TEST 5: Customer sees the Rider Accepted status
    customerRequestProvider.refreshFromBackend();
    expect(
      customerRequestProvider.getById(created.id)?.status,
      RequestStatus.riderAccepted,
    );

    // TEST 6: Rider A progresses task to In Progress
    await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.arrivedAtPickup,
    );
    await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.pickedUp,
    );
    await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.inProgress,
    );

    // TEST 7: Customer sees In Progress status
    customerRequestProvider.refreshFromBackend();
    expect(
      customerRequestProvider.getById(created.id)?.status,
      RequestStatus.inProgress,
    );

    // TEST 8 & 9: Rider uploads proof of delivery and completes the task
    await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.outForDelivery,
    );
    await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.arrivedAtDestination,
    );
    final completed = await riderATaskProvider.updateTaskStatus(
      requestId: created.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.completed,
      completionProofPath: '/mock/proof/pod_photo.jpg',
    );
    expect(completed?.status, RiderTaskStatus.completed);

    // TEST 10 & 11: Customer sees Completed & submits rating; Admin/shared DB sees Completed
    customerRequestProvider.refreshFromBackend();
    expect(
      customerRequestProvider.getById(created.id)?.status,
      RequestStatus.completed,
    );
    await customerRequestProvider.submitReview(
      requestId: created.id,
      rating: 5,
      comment: 'Fast and safe delivery!',
    );
    expect(customerRequestProvider.getById(created.id)?.hasReview, isTrue);
  });

  test('Errand Service workflow completes without requiring package pickup step', () async {
    final apiClient = ApiClient();
    final customerRequestProvider = RequestProvider(
      requestService: RequestService(apiClient: apiClient),
    );
    final riderTaskProvider = RiderTaskProvider(
      taskService: TaskService(apiClient: apiClient),
    );

    customerRequestProvider.startErrandDraft(serviceName: 'Grocery Shopping');
    customerRequestProvider.updateErrandDetails(
      serviceName: 'Grocery Shopping',
      storeName: 'Puregold Kamuning',
      storeLocation: 'Kamuning Rd., Quezon City',
      deliveryAddress: '142 Mabini St., Quezon City',
      itemsList: '5kg Rice, Milk, Eggs',
      estimatedBudget: 850,
    );
    customerRequestProvider.setSchedule(
      date: DateTime.now().add(const Duration(days: 3)),
      timeSlot: '01:00 PM - 03:00 PM',
    );
    final errandReq = await customerRequestProvider.submitDraft(
      customerName: 'Juan Dela Cruz',
      customerPhone: '09171234567',
    );

    SharedMockBackend.instance.adminAssignRequest(
      requestId: errandReq.id,
      riderId: 'RDR-01',
    );

    await riderTaskProvider.loadTasks('RDR-01');
    await riderTaskProvider.acceptTask(
      requestId: errandReq.id,
      authenticatedRiderId: 'RDR-01',
    );
    await riderTaskProvider.updateTaskStatus(
      requestId: errandReq.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.arrivedAtPickup,
    );
    // Errand transitions directly from Arrived at Store -> In Progress (skipping parcel pickup)
    await riderTaskProvider.updateTaskStatus(
      requestId: errandReq.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.inProgress,
      receiptProofPath: '/mock/receipts/puregold_receipt.jpg',
    );
    await riderTaskProvider.updateTaskStatus(
      requestId: errandReq.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.arrivedAtDestination,
    );
    final done = await riderTaskProvider.updateTaskStatus(
      requestId: errandReq.id,
      authenticatedRiderId: 'RDR-01',
      nextStatus: RiderTaskStatus.completed,
      completionProofPath: '/mock/proof/errand_done.jpg',
    );
    expect(done?.status, RiderTaskStatus.completed);
  });
}
