import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ironpulse/core/database/hive_service.dart';
import 'package:ironpulse/core/routes/app_routes.dart';
import 'package:ironpulse/features/auth/controllers/auth_controller.dart';
import 'package:ironpulse/main.dart';

void main() {
  setUpAll(() async {
    await Future.wait([
      Hive.openBox<dynamic>(HiveService.settingsBoxName, bytes: Uint8List(0)),
      Hive.openBox<dynamic>(HiveService.membersBoxName, bytes: Uint8List(0)),
      Hive.openBox<dynamic>(HiveService.paymentsBoxName, bytes: Uint8List(0)),
      Hive.openBox<dynamic>(HiveService.trainersBoxName, bytes: Uint8List(0)),
      Hive.openBox<dynamic>(HiveService.attendanceBoxName, bytes: Uint8List(0)),
      Hive.openBox<dynamic>(HiveService.expensesBoxName, bytes: Uint8List(0)),
    ]);
  });

  setUp(() async {
    await Future.wait([
      HiveService.settingsBox.clear(),
      HiveService.membersBox.clear(),
      HiveService.paymentsBox.clear(),
      HiveService.trainersBox.clear(),
    ]);
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('Renders dashboard smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.dashboard));

    expect(find.text('IRON PULSE GYM'), findsOneWidget);
    expect(find.text('0 Active Members • Offline'), findsOneWidget);
    expect(find.text('No fees expiring in the next 3 days'), findsOneWidget);
  });

  testWidgets('Dashboard handles large phone font scaling without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      const MyApp(initialRoute: AppRoutes.dashboard),
    );

    expect(find.text('Collect'), findsOneWidget);
    expect(find.text('Expiring\nin 3 Days'), findsOneWidget);
    expect(find.text('3-Mo\nRe-Admission'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(tester.getRect(find.text('Add Member')).top, lessThan(300));
    expect(tester.getRect(find.text('Members')).top, greaterThan(700));
  });

  testWidgets('Splash navigates based on isOnboardingDone and setup state', (
    WidgetTester tester,
  ) async {
    expect(await AuthController.checkInitialRoute(), AppRoutes.onboarding);

    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.splash));
    expect(find.text('IRON PULSE GYM'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Manage Your Gym Effortlessly'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await HiveService.setOnboardingDone(true);
    expect(await AuthController.checkInitialRoute(), AppRoutes.gymSetup);

    await tester.pumpWidget(
      MyApp(key: UniqueKey(), initialRoute: AppRoutes.splash),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Gym Setup'), findsOneWidget);
  });

  testWidgets('Onboarding 3 slides progress to Get Started and save Hive flag', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.onboarding));

    expect(find.text('Manage Your Gym Effortlessly'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Never Miss a Fee or Renewal'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('100% Offline & Secure'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(HiveService.isOnboardingDone, isTrue);
    expect(find.text('Gym Setup'), findsOneWidget);
    expect(find.text('Owner Name'), findsOneWidget);
  });

  testWidgets('Onboarding Skip saves flag and simplified Setup saves to Hive', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.onboarding));

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(HiveService.isOnboardingDone, isTrue);
    expect(find.text('Gym Setup'), findsOneWidget);
    expect(
      find.text('3-Month Non-Payment Re-Admission Rule'),
      findsNothing,
    );

    await tester.tap(find.text('Launch Gym Dashboard'));
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Owner name is required'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter owner name'),
      'Arjun Nair',
    );
    await tester.pump();
    await tester.ensureVisible(find.text('Launch Gym Dashboard'));
    await tester.pump();

    await tester.tap(find.text('Launch Gym Dashboard'));
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(HiveService.isRegistered, isTrue);
    expect(HiveService.ownerName, 'Arjun Nair');
    expect(HiveService.gymName, 'IRON PULSE GYM');
    expect(HiveService.defaultMonthlyRate, 1000.0);
    expect(HiveService.reAdmissionRule, isTrue);
    expect(await AuthController.checkInitialRoute(), AppRoutes.dashboard);
    expect(find.text('Gym Setup'), findsNothing);
    expect(find.text('0 Active Members • Offline'), findsOneWidget);
  });

  testWidgets('Dashboard reflects real Hive data reactively across boxes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.dashboard));

    // Empty state checks
    expect(find.text('0 Active Members • Offline'), findsOneWidget);
    expect(find.text('12-Mo: ₹0 ›'), findsOneWidget);
    expect(find.text('No fees expiring in the next 3 days'), findsOneWidget);
    expect(find.text('No expired memberships'), findsOneWidget);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final twoDaysLater = today.add(const Duration(days: 2, hours: 18));
    final fiveDaysAgo = today.subtract(const Duration(days: 5));
    final hundredDaysAgo = today.subtract(const Duration(days: 100));

    await HiveService.settingsBox.put('gym_name', 'APEX BARBELL');
    await HiveService.trainersBox.put('TR_1', {
      'id': 'TR_1',
      'name': 'Arjun Verma',
      'status': 'Active',
    });

    await HiveService.membersBox.put('MEM_1', {
      'id': 'MEM_1',
      'name': 'Rohan Kulkarni',
      'phone': '9876543210',
      'planType': 'Monthly',
      'totalFee': 1000.0,
      'amountPaid': 400.0,
      'balanceDue': 600.0,
      'expiryDate': twoDaysLater.toIso8601String(),
      'nextDueDate': twoDaysLater.toIso8601String(),
      'hasPersonalTrainer': true,
      'status': 'Active',
    });
    await HiveService.membersBox.put('MEM_2', {
      'id': 'MEM_2',
      'name': 'Ananya Sharma',
      'phone': '9876500001',
      'planType': 'Quarterly',
      'totalFee': 3000.0,
      'amountPaid': 2500.0,
      'balanceDue': 500.0,
      'expiryDate': fiveDaysAgo.toIso8601String(),
      'nextDueDate': fiveDaysAgo.toIso8601String(),
      'status': 'Active',
    });
    await HiveService.membersBox.put('MEM_3', {
      'id': 'MEM_3',
      'name': 'Vikram Nair',
      'phone': '9876500002',
      'planType': 'Monthly',
      'balanceDue': 0.0,
      'expiryDate': hundredDaysAgo.toIso8601String(),
      'nextDueDate': hundredDaysAgo.toIso8601String(),
      'status': 'Active',
    });
    await HiveService.membersBox.put('MEM_4', {
      'id': 'MEM_4',
      'name': 'Removed User',
      'phone': '9876500003',
      'balanceDue': 999.0,
      'expiryDate': fiveDaysAgo.toIso8601String(),
      'status': 'Removed',
    });

    final lastMonth = DateTime(now.year, now.month - 1, 10);
    final sixMonthsAgo = DateTime(now.year, now.month - 6, 10);
    final fifteenMonthsAgo = DateTime(now.year, now.month - 15, 10);
    await HiveService.paymentsBox.put('PAY_1', {
      'id': 'PAY_1',
      'amount': 2000.0,
      'date': now.toIso8601String(),
    });
    await HiveService.paymentsBox.put('PAY_2', {
      'id': 'PAY_2',
      'amount': 1500.0,
      'date': lastMonth.toIso8601String(),
    });
    await HiveService.paymentsBox.put('PAY_3', {
      'id': 'PAY_3',
      'amount': 3000.0,
      'date': sixMonthsAgo.toIso8601String(),
    });
    await HiveService.paymentsBox.put('PAY_OLD', {
      'id': 'PAY_OLD',
      'amount': 9000.0,
      'date': fifteenMonthsAgo.toIso8601String(),
    });

    await tester.pumpAndSettle();

    expect(find.text('APEX BARBELL'), findsOneWidget);
    expect(find.text('3 Active / 4 Total • 1 Trainers'), findsOneWidget);
    expect(find.text('₹1,100'), findsOneWidget);
    expect(find.text('₹2,000'), findsOneWidget);
    expect(find.text('₹1,500'), findsOneWidget);
    expect(find.text('12-Mo: ₹6,500 ›'), findsOneWidget);
    expect(find.text('Rohan Kulkarni'), findsOneWidget);
    expect(find.text('Monthly • PT • 2 Days Left'), findsOneWidget);
    expect(find.text('Ananya Sharma'), findsOneWidget);
    expect(find.text('Quarterly • Expired 5 Days Ago'), findsOneWidget);
    expect(find.text('No fees expiring in the next 3 days'), findsNothing);
    expect(find.text('No expired memberships'), findsNothing);
  });

  testWidgets(
      'Dashboard calculates this month revenue from member amountPaid when paymentsBox has no matching entry',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(initialRoute: AppRoutes.dashboard));

    final now = DateTime.now();
    await HiveService.membersBox.put('MEM_DIRECT', {
      'id': 'MEM_DIRECT',
      'name': 'Kiran Das',
      'phone': '9999999999',
      'amountPaid': 1250.0,
      'balanceDue': 0.0,
      'joinDate': now.toIso8601String(),
      'expiryDate': now.add(const Duration(days: 20)).toIso8601String(),
      'status': 'Active',
    });

    await tester.pumpAndSettle();

    expect(find.text('₹1,250'), findsOneWidget);
    expect(find.text('12-Mo: ₹1,250 ›'), findsOneWidget);
  });
}
