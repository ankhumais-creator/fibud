// Unit Tests for ErrorHandler
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fibud/core/utils/error_handler.dart';

void main() {
  group('ErrorHandler', () {
    setUp(() {
      ErrorHandler.clearLog();
    });

    test('init() does not throw', () {
      expect(() => ErrorHandler.init(), returnsNormally);
    });

    test('errorLog starts empty', () {
      expect(ErrorHandler.errorLog, isEmpty);
    });

    test('clearLog clears the error log', () {
      // Log would be populated by internal errors
      // After clearing, should be empty
      ErrorHandler.clearLog();
      expect(ErrorHandler.errorLog, isEmpty);
    });

    test('errorLog is unmodifiable', () {
      final log = ErrorHandler.errorLog;
      expect(() => log.add('test'), throwsUnsupportedError);
    });

    testWidgets('showErrorSnackBar shows red snackbar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  ErrorHandler.showErrorSnackBar(context, 'Test Error');
                },
                child: const Text('Show Error'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Error'));
      await tester.pump();

      expect(find.text('Test Error'), findsOneWidget);
    });

    testWidgets('showSuccessSnackBar shows green snackbar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  ErrorHandler.showSuccessSnackBar(context, 'Success!');
                },
                child: const Text('Show Success'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Success'));
      await tester.pump();

      expect(find.text('Success!'), findsOneWidget);
    });

    testWidgets('tryAsync returns value on success', (tester) async {
      late BuildContext testContext;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              testContext = context;
              return const Scaffold(body: Text('Test'));
            },
          ),
        ),
      );

      final result = await ErrorHandler.tryAsync(
        () async => 42,
        context: testContext,
      );

      expect(result, 42);
    });

    testWidgets('tryAsync returns null on error', (tester) async {
      late BuildContext testContext;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              testContext = context;
              return const Scaffold(body: Text('Test'));
            },
          ),
        ),
      );

      final result = await ErrorHandler.tryAsync(
        () async => throw Exception('Test error'),
        context: testContext,
        showError: false,
      );

      expect(result, isNull);
    });
  });
}
