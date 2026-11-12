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

/// Thrown when the Supabase database or server is unavailable (5xx, maintenance).
class DatabaseUnavailableException extends AppException {
  const DatabaseUnavailableException([
    super.message = 'تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً',
  ]);
}

/// Thrown when the Supabase project is paused due to 7 days of inactivity (free tier).
class ProjectPausedException extends AppException {
  const ProjectPausedException([
    super.message = 'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام. يرجى من المدير فتح لوحة Supabase والضغط على استئناف (Restore) لإعادة تفعيلها.',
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
  static const String defaultProjectPaused =
      'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام. يرجى من المدير فتح لوحة Supabase والضغط على استئناف (Restore) لإعادة تفعيلها.';
  static const String defaultUnauthorized = 'غير مصرح لك بإتمام هذه العملية.';

  /// Determines if an error is network-related (offline, socket, timeout, 5xx server down).
  static bool isNetworkOrTimeout(dynamic error) {
    if (error is NoInternetException ||
        error is ServerTimeoutException ||
        error is DatabaseUnavailableException ||
        error is ProjectPausedException ||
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
    if (error is ProjectPausedException) {
      return l10n?.errorProjectPaused ?? defaultProjectPaused;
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
      if (projectPausedCheck(msg)) {
        return l10n?.errorProjectPaused ?? defaultProjectPaused;
      }
      if (msg.contains('timed out') || msg.contains('timeout')) {
        return l10n?.errorServerTimeout ?? defaultTimeout;
      }
      return l10n?.errorNoInternet ?? defaultNoInternet;
    }

    // 3. Supabase AuthException
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (projectPausedCheck(msg)) {
        return l10n?.errorProjectPaused ?? defaultProjectPaused;
      }
      if (msg.contains('invalid login credentials') ||
          msg.contains('invalid_credentials')) {
        return 'اسم المستخدم أو كلمة السر غير صحيحة.';
      }
      if (msg.contains('different from the old password') ||
          msg.contains('same_password')) {
        return 'كلمة السر الجديدة يجب أن تكون مختلفة عن كلمة السر السابقة.';
      }
      if (msg.contains('password should be at least') ||
          msg.contains('should be at least')) {
        return 'كلمة السر يجب ألا تقل عن 6 أحرف.';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already exists')) {
        return 'هذا الحساب مسجل مسبقاً.';
      }
      if (msg.contains('user not found')) {
        return 'المستخدم غير موجود.';
      }
      if (msg.contains('email not confirmed')) {
        return 'الحساب غير مفعل.';
      }
      if (msg.contains('over_email_send_rate_limit') ||
          msg.contains('rate limit') ||
          msg.contains('too many requests')) {
        return 'تم تجاوز عدد المحاولات المسموح بها، يرجى الانتظار قليلاً.';
      }
      if (msg.contains('database error querying schema') ||
          msg.contains('unexpected_failure')) {
        return 'حدث خطأ في الاتصال بقاعدة البيانات، يرجى إعادة المحاولة لاحقاً.';
      }
    }

    // 4. Supabase PostgrestException
    if (error is PostgrestException) {
      final code = error.code ?? '';
      final msg = error.message.toLowerCase();

      // Check if project is paused (503 / paused)
      if (projectPausedCheck(msg) ||
          projectPausedCheck(error.message.toLowerCase())) {
        return l10n?.errorProjectPaused ?? defaultProjectPaused;
      }

      // Check HTTP status code (500-599)
      final status = int.tryParse(code);
      if (status != null && status >= 500 && status <= 599) {
        return l10n?.errorDatabaseUnavailable ?? defaultDbUnavailable;
      }

      // Future date trigger constraint
      if (error.message.contains('لا يمكن تسجيل تاريخ مستقبلي') ||
          msg.contains('future date') ||
          msg.contains('future_date')) {
        return l10n?.errorFutureDate ??
            'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.';
      }

      // Row level security / authorization
      if (msg.contains('row-level security') ||
          msg.contains('row_level_security') ||
          msg.contains('violates row-level security policy') ||
          error.message.contains('row-level security')) {
        return 'غير مصرح بإجراء هذه العملية أو أن هذه الحلقة غير مسندة إلى حسابك.';
      }

      // Unique constraint
      if (msg.contains('duplicate key') ||
          msg.contains('unique constraint') ||
          code == '23505') {
        return 'هذا السجل مسجل مسبقاً.';
      }

      // Foreign key constraint
      if (msg.contains('foreign key') || code == '23503') {
        return 'تعذر إتمام العملية لوجود بيانات مرتبطة بهذا السجل.';
      }

      // Schema / column missing
      if (msg.contains('does not exist') ||
          msg.contains('schema') ||
          code == '42703' ||
          code == '42P01') {
        return 'حدث خطأ في مزامنة قاعدة البيانات، يرجى إعادة المحاولة لاحقاً.';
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

      final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(error.message);
      if (hasArabic) {
        return error.message.trim();
      }
      return 'حدث خطأ غير متوقع في قاعدة البيانات. يرجى المحاولة لاحقاً.';
    }

    // 5. Raw string / unknown exceptions analysis
    final raw = error.toString();
    final lower = raw.toLowerCase();

    // Business checks
    if (raw.contains('لا يمكن تسجيل تاريخ مستقبلي') ||
        lower.contains('future date') ||
        lower.contains('future_date')) {
      return l10n?.errorFutureDate ??
          'لا يمكن تسجيل الحضور أو التسميع لتاريخ في المستقبل. يرجى اختيار تاريخ اليوم أو تاريخ سابق ضمن فترة السماح.';
    }

    // Row-level security
    if (lower.contains('row-level security') ||
        lower.contains('row_level_security') ||
        lower.contains('violates row-level security policy')) {
      return 'غير مصرح بإجراء هذه العملية أو أن هذه الحلقة غير مسندة إلى حسابك.';
    }

    // Password errors in raw string
    if (lower.contains('different from the old password') ||
        lower.contains('same_password')) {
      return 'كلمة السر الجديدة يجب أن تكون مختلفة عن كلمة السر السابقة.';
    }
    if (lower.contains('password should be at least') ||
        lower.contains('should be at least 6')) {
      return 'كلمة السر يجب ألا تقل عن 6 أحرف.';
    }
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid_credentials')) {
      return 'اسم المستخدم أو كلمة السر غير صحيحة.';
    }

    // Schema / missing columns
    if (lower.contains('does not exist') ||
        lower.contains('database error querying schema') ||
        lower.contains('unexpected_failure')) {
      return 'حدث خطأ في الاتصال بقاعدة البيانات، يرجى إعادة المحاولة لاحقاً.';
    }

    // Unique / duplicate
    if (lower.contains('duplicate key') ||
        lower.contains('unique constraint')) {
      return 'هذا السجل مسجل مسبقاً.';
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

    if (projectPausedCheck(lower)) {
      return l10n?.errorProjectPaused ?? defaultProjectPaused;
    }

    if (lower.contains('502') ||
        lower.contains('503') ||
        lower.contains('504') ||
        lower.contains('database unavailable')) {
      return l10n?.errorDatabaseUnavailable ?? defaultDbUnavailable;
    }

    // Clean up Exception: prefixes if present
    final clean = raw.replaceAll('Exception: ', '').trim();
    if (clean.isNotEmpty && !clean.contains('Instance of')) {
      final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(clean);
      if (hasArabic) {
        return clean;
      }
    }

    return l10n?.errorUnknown ?? 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.';
  }

  static bool projectPausedCheck(String lower) {
    return lower.contains('paused') ||
        lower.contains('project is paused') ||
        lower.contains('project_paused') ||
        lower.contains('unpause it from the dashboard');
  }
}
