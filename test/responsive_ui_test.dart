import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibmat_portal/core/theme/app_theme.dart';
import 'package:hibmat_portal/features/authentication/presentation/auth_widgets.dart';
import 'package:hibmat_portal/features/administrator/presentation/widgets/admin_dashboard_widgets.dart';
import 'package:hibmat_portal/features/administrator/presentation/widgets/admin_responsive_table.dart';
import 'package:hibmat_portal/shared/widgets/page_widgets.dart';
import 'package:hibmat_portal/shared/widgets/portal_shell.dart';

void main() {
  testWidgets('admin dashboard stat heights adapt to the available width', (
    tester,
  ) async {
    const counts = {
      'student_profiles': 32,
      'teacher_profiles': 8,
      'faculties': 3,
      'departments': 12,
      'courses': 40,
      'result_uploads': 5,
    };
    Widget buildStats() => MaterialApp(
      home: Scaffold(
        body: ListView(children: [AdminOverviewStats(counts: counts)]),
      ),
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(buildStats());

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(StatCard), findsNWidgets(6));
    expect(
      tester.getSize(find.byType(StatCard).first).height,
      inInclusiveRange(108, 120),
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(320, 844);
    await tester.pumpWidget(buildStats());
    expect(
      tester.getSize(find.byType(StatCard).first).height,
      inInclusiveRange(108, 120),
    );
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpWidget(buildStats());
    expect(tester.getSize(find.byType(StatCard).first).height, 112);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin data table fills desktop content width', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              AdminResponsiveDataTable(
                columns: const [
                  DataColumn(label: Text('Name')),
                  DataColumn(label: Text('Email')),
                ],
                rows: const [
                  DataRow(
                    cells: [
                      DataCell(Text('Student')),
                      DataCell(Text('student@example.com')),
                    ],
                  ),
                ],
                records: const [
                  {'name': 'Student'},
                ],
                mobileItemBuilder: (context, record) => AdminMobileRecordCard(
                  title: record['name'] as String,
                  subtitle: 'student@example.com',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(DataTable)).width, greaterThan(1300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin directory table uses record cards on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              AdminResponsiveDataTable(
                columns: const [DataColumn(label: Text('Name'))],
                rows: const [],
                records: const [
                  {'name': 'Alex Student'},
                ],
                mobileItemBuilder: (context, record) => AdminMobileRecordCard(
                  title: record['name'] as String,
                  subtitle: 'alex@example.com',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(DataTable), findsNothing);
    expect(find.byType(AdminMobileRecordCard), findsOneWidget);
    expect(find.text('Alex Student'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('data list tiles use the available phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              DataPanel(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ListTile(
                    key: const ValueKey('full-width-tile'),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    title: const Text('A full-width activity row'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('full-width-tile'))).width,
      closeTo(358, 1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('authentication form lays out on a phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const AuthScaffold(
          title: 'Welcome back',
          subtitle: 'Sign in to HIBMAT Portal',
          child: Text('Sign in form'),
        ),
      ),
    );

    expect(find.text('HIBMAT'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('authentication form lays out on a desktop viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const AuthScaffold(
          title: 'Welcome back',
          subtitle: 'Sign in to HIBMAT Portal',
          child: Text('Sign in form'),
        ),
      ),
    );

    expect(find.text('Your academic journey,\nin one place.'), findsOneWidget);
    expect(find.text('Sign in form'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('student navigation adapts to mobile and desktop', (
    tester,
  ) async {
    const destinations = [
      (Icons.dashboard_outlined, 'dashboard', 'Dashboard'),
      (Icons.assessment_outlined, 'results', 'My Results'),
      (Icons.person_outline, 'profile', 'My Profile'),
    ];

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const PortalShell(
          title: 'Student Portal',
          selected: 'dashboard',
          routePrefix: '/student',
          destinations: destinations,
          child: Center(child: Text('Student content')),
        ),
      ),
    );
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const PortalShell(
          title: 'Student Portal',
          selected: 'dashboard',
          routePrefix: '/student',
          destinations: destinations,
          child: Center(child: Text('Student content')),
        ),
      ),
    );
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('My Results'), findsOneWidget);
    expect(tester.getSize(find.byType(ListTile).first).width, greaterThan(220));
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher navigation uses phone-friendly bottom navigation', (
    tester,
  ) async {
    const destinations = [
      (Icons.dashboard_outlined, 'dashboard', 'Dashboard'),
      (Icons.upload_file_outlined, 'upload', 'Upload Results'),
      (Icons.history_outlined, 'history', 'Upload History'),
    ];

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const PortalShell(
          title: 'Teacher Portal',
          selected: 'dashboard',
          routePrefix: '/teacher',
          destinations: destinations,
          onLogout: _noOp,
          child: Center(child: Text('Teacher content')),
        ),
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDrawer), findsNothing);
    expect(find.text('Upload Results'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _noOp() async {}
