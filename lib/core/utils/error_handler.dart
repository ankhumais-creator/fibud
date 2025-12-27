import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Global error handler for catching and logging errors
class ErrorHandler {
  ErrorHandler._();

  static final List<String> _errorLog = [];
  
  /// Get error log for debugging
  static List<String> get errorLog => List.unmodifiable(_errorLog);
  
  /// Clear error log
  static void clearLog() => _errorLog.clear();

  /// Initialize global error handlers
  static void init() {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _logError('Flutter Error', details.exception, details.stack);
      
      // In release mode, don't crash the app
      if (kReleaseMode) {
        // Log to analytics/crashlytics here in production
      } else {
        // In debug mode, also print to console
        FlutterError.presentError(details);
      }
    };
  }

  /// Run app in a guarded zone to catch async errors
  static void runGuarded(VoidCallback appRunner) {
    runZonedGuarded(
      appRunner,
      (error, stackTrace) {
        _logError('Async Error', error, stackTrace);
        
        if (!kReleaseMode) {
          debugPrint('Async error caught: $error');
          debugPrint('Stack trace: $stackTrace');
        }
      },
    );
  }

  /// Log an error
  static void _logError(String type, Object error, StackTrace? stack) {
    final timestamp = DateTime.now().toIso8601String();
    final logEntry = '[$timestamp] $type: $error';
    _errorLog.add(logEntry);
    
    // Keep only last 100 errors
    if (_errorLog.length > 100) {
      _errorLog.removeAt(0);
    }
  }

  /// Show user-friendly error snackbar
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFFF7675),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  /// Show success snackbar
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF00B894),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Execute async operation with error handling
  static Future<T?> tryAsync<T>(
    Future<T> Function() operation, {
    required BuildContext context,
    String? errorMessage,
    bool showError = true,
  }) async {
    try {
      return await operation();
    } catch (e, stack) {
      _logError('TryAsync', e, stack);
      
      if (showError && context.mounted) {
        showErrorSnackBar(
          context,
          errorMessage ?? 'Terjadi kesalahan. Silakan coba lagi.',
        );
      }
      return null;
    }
  }
}
