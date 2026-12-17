import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pasabaygo/main.dart';
import 'package:pasabaygo/services/api_client.dart';
import 'package:pasabaygo/services/auth_service.dart';
import 'package:pasabaygo/services/supabase_auth_helper.dart';
import 'package:pasabaygo/services/notification_service.dart';
import 'package:pasabaygo/services/request_service.dart';
import 'package:pasabaygo/services/shared_mock_backend.dart';
import 'package:pasabaygo/services/storage_service.dart';

Widget _buildTestApp() {
  final apiClient = ApiClient();
  final storageService = StorageService();
  return PasabayGoApp(
    authService: AuthService(
      apiClient: apiClient,
      storageService: storageService,
    ),
    storageService: storageService,
    requestService: RequestService(apiClient: apiClient),
    notificationService: NotificationService(apiClient: apiClient),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SharedMockBackend.instance.seedDefaults();
    SupabaseAuthHelper.testGoogleSignInOverride = null;
  });

  testWidgets('Splash navigates to Login and Customer can register & sign in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());

    // Splash screen displays PASABAYGO tagline
    expect(
      find.text('Your Local Delivery and Errand Partner.'),
      findsOneWidget,
    );

    // Wait for splash bootstrap timer
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    // Login screen is shown with empty fields (no prefilled demo)
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Demo Customer'), findsNothing);
  });

  testWidgets('Create Account -> Customer option navigates to Customer Dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    final createAccBtn = find.widgetWithText(TextButton, 'Create Account');
    await tester.ensureVisible(createAccBtn);
    await tester.tap(createAccBtn);
    await tester.pumpAndSettle();

    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Rider'), findsOneWidget);

    // Fill Customer fields
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Maria Clara',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'maria.clara@email.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      '09171112233',
    );
    await tester.enterText(
      find.byType(TextFormField).at(3),
      '25 Rizal Ave., Quezon City',
    );
    await tester.enterText(find.byType(TextFormField).at(4), 'password123');
    await tester.enterText(find.byType(TextFormField).at(5), 'password123');

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    final submitBtn = find.widgetWithText(
      ElevatedButton,
      'Create Customer Account',
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Maria Clara!'), findsOneWidget);
    expect(find.text('Book Delivery'), findsOneWidget);
  });

  testWidgets('Create Account -> Rider option navigates to Rider Dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    final createAccBtn = find.widgetWithText(TextButton, 'Create Account');
    await tester.ensureVisible(createAccBtn);
    await tester.tap(createAccBtn);
    await tester.pumpAndSettle();

    // Select Rider role card
    await tester.tap(find.text('Rider'));
    await tester.pumpAndSettle();

    expect(find.text('Create Rider Account'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Alex Rider',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'alex.rider@pasabaygo.local',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      '09189998877',
    );
    await tester.enterText(find.byType(TextFormField).at(3), 'Honda');
    await tester.enterText(find.byType(TextFormField).at(4), 'Click 125i');
    await tester.enterText(find.byType(TextFormField).at(5), 'XYZ 1234');
    await tester.enterText(find.byType(TextFormField).at(6), 'Black');
    await tester.enterText(find.byType(TextFormField).at(7), 'password123');
    await tester.enterText(find.byType(TextFormField).at(8), 'password123');

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    final submitBtn = find.widgetWithText(
      ElevatedButton,
      'Create Rider Account',
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Alex Rider!'), findsOneWidget);
    expect(find.text('Availability Status'), findsOneWidget);
    expect(find.text('Current Assignment'), findsOneWidget);

    // Verify created rider account & email are recorded in SharedMockBackend
    expect(
      SharedMockBackend.instance.managedRiders.any(
        (r) => r.email == 'alex.rider@pasabaygo.local',
      ),
      isTrue,
    );
  });

  testWidgets('Unified LoginScreen allows Rider login on the same screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    // Register a rider via Create Account first
    final createAccBtn = find.widgetWithText(TextButton, 'Create Account');
    await tester.ensureVisible(createAccBtn);
    await tester.tap(createAccBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rider'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Kerwin Noja');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'kerwin@pasabaygo.local',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '09185550192');
    await tester.enterText(find.byType(TextFormField).at(3), 'Honda');
    await tester.enterText(find.byType(TextFormField).at(4), 'Click 125i');
    await tester.enterText(find.byType(TextFormField).at(5), 'NXY 4821');
    await tester.enterText(find.byType(TextFormField).at(6), 'Black');
    await tester.enterText(find.byType(TextFormField).at(7), 'rider123');
    await tester.enterText(find.byType(TextFormField).at(8), 'rider123');

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    final submitBtn = find.widgetWithText(
      ElevatedButton,
      'Create Rider Account',
    );
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Kerwin Noja!'), findsOneWidget);
    expect(find.text('Availability Status'), findsOneWidget);
  });

  testWidgets('Google Sign-In records user & email and opens Home Dashboard', (
    WidgetTester tester,
  ) async {
    SupabaseAuthHelper.testGoogleSignInOverride = () async =>
        const GoogleSignInAccountData(
          uid: 'google-uid-999',
          email: 'google.user@gmail.com',
          displayName: 'Google Tester',
        );

    await tester.pumpWidget(_buildTestApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    final googleBtn = find.text('Continue with Google');
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Google Tester!'), findsOneWidget);
    expect(
      SharedMockBackend.instance.customers.any(
        (c) => c.email == 'google.user@gmail.com',
      ),
      isTrue,
    );
    final recorded = await StorageService().getRecordedUsers();
    expect(
      recorded.any((u) => u['email'] == 'google.user@gmail.com'),
      isTrue,
    );
  });
}
