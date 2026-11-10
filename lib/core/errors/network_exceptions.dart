import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:itqan/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Base application exception.
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Thrown when device has no internet access or DNS/socket resolution fails.
class NoInternetException extends AppException {
  const NoInternetException([
    super.message = 'لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة',
  ]);
}

/// Thrown when an HTTP or database request exceeds the timeout deadline.
class ServerTimeoutException extends AppException {
  const ServerTimeoutException([
    super.message =
        'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...',
  ]);
}

/// Thrown when the Supabase database or server is unavailable (5xx, maintenance, paused).
class DatabaseUnavailableException extends AppException {
  const DatabaseUnavailableException([
    super.message = 'تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً',
  ]);
}

/// Centralized Arabic user-friendly error mapper for network and database errors.
class NetworkErrorMapper {
  static const String defaultNoInternet =
      'لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة';
  static const String defaultTimeout =
      'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...';
  static const String defaultDbUnavailable =
      'تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً';
  static const String defaultUnauthorized = 'غير مصرح لك بإتمام هذه العملية.';

  /// Determines if an error is network-related (offline, socket, timeout, 5xx server down).
  static bool isNetworkOrTimeout(dynamic error) {
    if (error is NoInternetException ||
        error is ServerTimeoutException ||
        error is DatabaseUnavailableException ||
        error is SocketException ||
        error is TimeoutException) {
      return true;
    }

    final raw = error?.toString().toLowerCase() ?? '';
    return raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('network is unreachable') ||
        raw.contains('connection refused') ||
        raw.contains('connection reset') ||
        raw.contains('connection timed out') ||
        raw.contains('timed out') ||
        raw.contains('timeout') ||
        raw.contains('clientexception') ||
        raw.contains('502') ||
        raw.contains('503') ||
        raw.contains('504');
  }

  /// Maps any caught exception, PostgrestException, or dynamic error to a user-friendly Arabic string.
  static String toArabicMessage(dynamic error, {AppLocalizations? l10n}) {
    if (error == null) {
      return l10n?.errorUnknown ?? 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
    }

    // 1. Direct typed exceptions
    if (error is NoInternetException) {
      return l10n?.errorNoInternet ?? error.message;
    }
    if (error is ServerTimeoutException) {
      return l10n?.errorServerTimeout ?? error.message;
    }
    if (error is DatabaseUnavailableException) {
      return l10n?.errorDatabaseUnavailable ?? error.message;
    }
    if (error is SocketException) {
      return l10n?.errorNoInternet ?? defaultNoInternet;
    }
    if (error is TimeoutException) {
      return l10n?.errorServerTimeout ?? defaultTimeout;
    }

    // 2. HTTP ClientException
    if (error is http.ClientException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('timed out') || msg.contains('timeout')) {
        return l10n?.errorServerTimeout ?? defaultTimeout;
      }
      return l10n?.errorNoInternet ?? defaultNoInternet;
    }

    // 3. Supabase PostgrestException
    if (error is PostgrestException) {
      final code = error.code ?? '';
      final msg = error.message.toLowerCase();

      // Check HTTP status code
      final status = int.tryParse(code);
      if (status != null && status >= 500) {
        return l10n?.errorDatabaseUnavailable ?? defaultDbUnavailable;
      }

      // Future date trigger constraint
      if (error.message.contains('لا يمكن تسجيل تاريخ مستقبلي') ||
          msg.contains('future date') ||
          msg.contains('future_date')) {
        return l10n?.errorFutureDate ??
            'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.';
      }

      // Permission / JWT
      if (msg.contains('permission denied') ||
          msg.contains('jwt') ||
          error.message.contains('غير مصرح')) {
        return defaultUnauthorized;
      }

      if (isNetworkOrTimeout(error)) {
        if (msg.contains('timeout') || msg.contains('timed out')) {
          return l10n?.errorServerTimeout ?? defaultTimeout;
        }
        return l10n?.errorNoInternet ?? defaultNoInternet;
      }

      if (error.message.trim().isNotEmpty) {
        return error.message.trim();
      }
    }

    // 4. Raw string / unknown exceptions analysis
    final raw = error.toString();
    final lower = raw.toLowerCase();

    // Business checks
    if (raw.contains('لا يمكن تسجيل تاريخ مستقبلي') ||
        lower.contains('future date') ||
        lower.contains('future_date')) {
      return l10n?.errorFutureDate ??
          'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.';
    }

    if (raw.contains('غير مصرح') ||
        lower.contains('jwt') ||
        lower.contains('permission denied')) {
      return defaultUnauthorized;
    }

    // Network inspection
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('network is unreachable') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset')) {
      return l10n?.errorNoInternet ?? defaultNoInternet;
    }

    if (lower.contains('timed out') ||
        lower.contains('timeout') ||
        lower.contains('deadline exceeded')) {
      return l10n?.errorServerTimeout ?? defaultTimeout;
    }

    if (lower.contains('502') ||
        projectPausedCheck(lower) ||
        lower.contains('503') ||
        lower.contains('504') ||
        lower.contains('database unavailable')) {
      return l10n?.errorDatabaseUnavailable ?? defaultDbUnavailable;
    }

    // Clean up Exception: prefixes if present
    final clean = raw.replaceAll('Exception: ', '').trim();
    if (clean.isNotEmpty && !clean.contains('Instance of')) {
      return clean;
    }

    return l10n?.errorUnknown ?? 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
  }

  static bool projectPausedCheck(String lower) {
    return lower.contains('paused') || lower.contains('project is paused');
  }
}
