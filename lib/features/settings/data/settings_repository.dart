import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/settings/domain/models/audit_log_model.dart';
import 'package:itqan/features/settings/domain/models/grade_scale_model.dart';
import 'package:itqan/features/settings/domain/models/holiday_model.dart';
import 'package:itqan/features/settings/domain/models/school_settings_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SettingsRepository {
  Future<SchoolSettingsModel> fetchSchoolSettings();
  Future<void> updateSchoolSettings(SchoolSettingsModel settings);
  Future<List<HolidayModel>> fetchHolidays();
  Future<void> addHoliday(DateTime date, String label);
  Future<void> saveHoliday(HolidayModel holiday);
  Future<void> deleteHoliday(DateTime date);
  Future<void> deleteHolidayModel(HolidayModel holiday);
  Future<List<GradeScaleModel>> fetchGradeScale();
  Future<void> updateGradeScale(GradeScaleModel model);
  Future<List<AuditLogModel>> fetchAuditLogs({
    int limit = 20,
    int offset = 0,
    String? tableName,
    DateTime? fromDate,
    DateTime? toDate,
  });
}

class SupabaseSettingsRepository implements SettingsRepository {
  final SupabaseClient _client;

  SupabaseSettingsRepository(this._client);

  @override
  Future<SchoolSettingsModel> fetchSchoolSettings() async {
    try {
      final res = await _client
          .from('school_settings')
          .select()
          .eq('id', 1)
          .maybeSingle();

      if (res == null) {
        return const SchoolSettingsModel(
          schoolName: 'مدرسة الشيخ الحاج عبدالحي داحيا',
          schoolDays: [6, 0, 1, 2, 3],
        );
      }
      return SchoolSettingsModel.fromMap(res);
    } catch (e) {
      throw Exception('فشل استرجاع إعدادات المدرسة: $e');
    }
  }

  @override
  Future<void> updateSchoolSettings(SchoolSettingsModel settings) async {
    try {
      await _client
          .from('school_settings')
          .update(settings.toMap())
          .eq('id', 1);
    } catch (e) {
      throw Exception('فشل حفظ إعدادات المدرسة: $e');
    }
  }

  @override
  Future<List<HolidayModel>> fetchHolidays() async {
    try {
      final res = await _client
          .from('holidays')
          .select()
          .order('start_date', ascending: false);

      final list = res as List<dynamic>;
      return list
          .map((item) => HolidayModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل استرجاع قائمة العطل: $e');
    }
  }

  @override
  Future<void> saveHoliday(HolidayModel holiday) async {
    try {
      final data = holiday.toMap();
      if (holiday.id.isNotEmpty) {
        await _client.from('holidays').upsert(data);
      } else {
        await _client.from('holidays').insert(data);
      }
    } catch (e) {
      throw Exception('فشل حفظ العطلة: $e');
    }
  }

  @override
  Future<void> addHoliday(DateTime date, String label) async {
    return saveHoliday(
      HolidayModel(label: label, startDate: date, endDate: date),
    );
  }

  @override
  Future<void> deleteHolidayModel(HolidayModel holiday) async {
    try {
      if (holiday.id.isNotEmpty) {
        await _client.from('holidays').delete().eq('id', holiday.id);
      } else {
        final y = holiday.startDate.year.toString().padLeft(4, '0');
        final m = holiday.startDate.month.toString().padLeft(2, '0');
        final d = holiday.startDate.day.toString().padLeft(2, '0');
        await _client.from('holidays').delete().eq('start_date', '$y-$m-$d');
      }
    } catch (e) {
      throw Exception('فشل حذف العطلة: $e');
    }
  }

  @override
  Future<void> deleteHoliday(DateTime date) async {
    return deleteHolidayModel(
      HolidayModel(label: '', startDate: date, endDate: date),
    );
  }

  @override
  Future<List<GradeScaleModel>> fetchGradeScale() async {
    try {
      final res = await _client
          .from('grade_scale')
          .select()
          .order('sort_order', ascending: true);

      final list = res as List<dynamic>;
      return list
          .map((item) => GradeScaleModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل استرجاع سلم التقييم: $e');
    }
  }

  @override
  Future<void> updateGradeScale(GradeScaleModel model) async {
    try {
      await _client
          .from('grade_scale')
          .update(model.toMap())
          .eq('code', model.code);
    } catch (e) {
      throw Exception('فشل تحديث مستوى التقييم: $e');
    }
  }

  @override
  Future<List<AuditLogModel>> fetchAuditLogs({
    int limit = 20,
    int offset = 0,
    String? tableName,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      String? formatDate(DateTime? d) {
        if (d == null) return null;
        return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      }

      final res = await _client.rpc(
        'get_audit_logs',
        params: {
          'p_limit': limit,
          'p_offset': offset,
          if (tableName != null && tableName.isNotEmpty)
            'p_table': tableName
          else
            'p_table': null,
          if (fromDate != null)
            'p_from': formatDate(fromDate)
          else
            'p_from': null,
          if (toDate != null) 'p_to': formatDate(toDate) else 'p_to': null,
        },
      );

      final list = res as List<dynamic>;
      return list
          .map((item) => AuditLogModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('فشل استرجاع سجل التدقيق: $e');
    }
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseSettingsRepository(client);
});
