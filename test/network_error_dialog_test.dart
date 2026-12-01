import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibmat_portal/core/theme/app_theme.dart';
import 'package:hibmat_portal/shared/widgets/network_error_dialog.dart';

void main() {
  testWidgets('network request failures show a themed dialog', (tester) async {
    var wasNetworkError = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                wasNetworkError = showNetworkErrorDialogIfNeeded(
                  context,
                  TimeoutException('request timed out'),
                );
              },
              child: const Text('Send request'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(wasNetworkError, isTrue);
    expect(find.text('Connection problem'), findsOneWidget);
    expect(
      find.text(
        'We couldn’t complete that request. Check your internet connection and try again.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('non-network errors do not show the connection dialog', (
    tester,
  ) async {
    var wasNetworkError = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                wasNetworkError = showNetworkErrorDialogIfNeeded(
                  context,
                  Exception('invalid credentials'),
                );
              },
              child: const Text('Send request'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Send request'));
    await tester.pump();

    expect(wasNetworkError, isFalse);
    expect(find.text('Connection problem'), findsNothing);
  });
}
