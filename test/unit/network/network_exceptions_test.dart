import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:itqan/core/errors/network_exceptions.dart';
import 'package:itqan/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Network Exceptions & NetworkErrorMapper', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('ar'));
    });

    test('NoInternetException maps to standard Arabic message', () {
      const ex = NoInternetException();
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals('لا يوجد اتصال بالإنترنت، يُرجى التحقق من الشبكة'));
      expect(msg, equals(l10n.errorNoInternet));
    });

    test('ServerTimeoutException maps to standard Arabic message', () {
      const ex = ServerTimeoutException();
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(
        msg,
        equals(
          'استغرق الخادم وقتاً أطول من المعتاد للاستجابة، جارٍ إعادة المحاولة...',
        ),
      );
      expect(msg, equals(l10n.errorServerTimeout));
    });

    test('DatabaseUnavailableException maps to standard Arabic message', () {
      const ex = DatabaseUnavailableException();
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals('تعذر الوصول إلى الخادم، يُرجى المحاولة لاحقاً'));
      expect(msg, equals(l10n.errorDatabaseUnavailable));
    });

    test('SocketException maps to no-internet message', () {
      const ex = SocketException('Failed host lookup');
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals(l10n.errorNoInternet));
    });

    test('TimeoutException maps to server timeout message', () {
      final ex = TimeoutException('Request exceeded deadline');
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals(l10n.errorServerTimeout));
    });

    test('ClientException with timeout or socket maps correctly', () {
      final timeoutClientEx = http.ClientException(
        'Connection timed out while sending request',
      );
      final socketClientEx = http.ClientException(
        'Failed host lookup: db.itqan.supabase.co',
      );

      expect(
        NetworkErrorMapper.toArabicMessage(timeoutClientEx, l10n: l10n),
        equals(l10n.errorServerTimeout),
      );
      expect(
        NetworkErrorMapper.toArabicMessage(socketClientEx, l10n: l10n),
        equals(l10n.errorNoInternet),
      );
    });

    test('PostgrestException with 5xx status maps to database unavailable', () {
      const ex500 = PostgrestException(
        message: 'Internal server error',
        code: '500',
      );
      const ex503 = PostgrestException(
        message: 'Service Unavailable',
        code: '503',
      );

      expect(
        NetworkErrorMapper.toArabicMessage(ex500, l10n: l10n),
        equals(l10n.errorDatabaseUnavailable),
      );
      expect(
        NetworkErrorMapper.toArabicMessage(ex503, l10n: l10n),
        equals(l10n.errorDatabaseUnavailable),
      );
    });

    test(
      'PostgrestException with future date rule maps to future date message',
      () {
        const ex = PostgrestException(
          message: 'لا يمكن تسجيل تاريخ مستقبلي في الحضور',
          code: 'P0001',
        );
        final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
        expect(msg, equals(l10n.errorFutureDate));
      },
    );

    test('PostgrestException with unauthorized/JWT maps to permission denied message', () {
      const ex = PostgrestException(
        message: 'JWT expired / permission denied for table recitations',
        code: '401',
      );
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals('غير مصرح لك بإتمام هذه العملية.'));
    });

    test(
      'PostgrestException with RLS policy violation maps to Arabic message',
      () {
        const ex = PostgrestException(
          message:
              'new row violates row-level security policy for table "students"',
          code: '42501',
        );
        final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
        expect(
          msg,
          equals(
            'غير مصرح بإجراء هذه العملية أو أن هذه الحلقة غير مسندة إلى حسابك.',
          ),
        );
      },
    );

    test('AuthException with same password maps to Arabic message', () {
      const ex = AuthException(
        'New password should be different from the old password.',
      );
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(
        msg,
        equals('كلمة السر الجديدة يجب أن تكون مختلفة عن كلمة السر السابقة.'),
      );
    });

    test('AuthException with short password maps to Arabic message', () {
      const ex = AuthException('Password should be at least 6 characters');
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(msg, equals('كلمة السر يجب ألا تقل عن 6 أحرف.'));
    });

    test('ProjectPausedException maps to Arabic inactivity notice', () {
      const ex = ProjectPausedException();
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(
        msg,
        equals(
          'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام. يرجى من المدير فتح لوحة Supabase والضغط على استئناف (Restore) لإعادة تفعيلها.',
        ),
      );
    });

    test('PostgrestException with paused project maps to Arabic notice', () {
      const ex = PostgrestException(
        message: 'Project is paused. Unpause it from the dashboard.',
        code: '503',
      );
      final msg = NetworkErrorMapper.toArabicMessage(ex, l10n: l10n);
      expect(
        msg,
        contains(
          'قاعدة البيانات متوقفة مؤقتاً بسبب عدم النشاط لأكثر من 7 أيام',
        ),
      );
    });

    test('isNetworkOrTimeout correctly detects network-related issues', () {
      expect(
        NetworkErrorMapper.isNetworkOrTimeout(const NoInternetException()),
        isTrue,
      );
      expect(
        NetworkErrorMapper.isNetworkOrTimeout(const ServerTimeoutException()),
        isTrue,
      );
      expect(
        NetworkErrorMapper.isNetworkOrTimeout(const SocketException('err')),
        isTrue,
      );
      expect(
        NetworkErrorMapper.isNetworkOrTimeout('Network is unreachable'),
        isTrue,
      );
      expect(
        NetworkErrorMapper.isNetworkOrTimeout('Connection refused by peer'),
        isTrue,
      );
      expect(
        NetworkErrorMapper.isNetworkOrTimeout('Error 502 Bad Gateway'),
        isTrue,
      );

      // Business error is NOT network issue
      expect(
        NetworkErrorMapper.isNetworkOrTimeout('اسم الطالب مطلوب'),
        isFalse,
      );
    });
  });
}
