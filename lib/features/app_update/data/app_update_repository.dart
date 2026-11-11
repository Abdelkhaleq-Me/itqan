import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/supabase/supabase_client.dart';
import 'package:itqan/features/app_update/domain/models/app_release_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AppUpdateRepository {
  Future<AppReleaseModel?> fetchLatestRelease();
}

class SupabaseAppUpdateRepository implements AppUpdateRepository {
  final SupabaseClient _client;

  SupabaseAppUpdateRepository(this._client);

  @override
  Future<AppReleaseModel?> fetchLatestRelease() async {
    try {
      final res = await _client
          .from('app_releases')
          .select()
          .order('build_number', ascending: false)
          .limit(1)
          .maybeSingle();

      if (res == null) return null;
      return AppReleaseModel.fromMap(res);
    } catch (_) {
      // In-app update check failure shouldn't crash or block user
      return null;
    }
  }
}

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAppUpdateRepository(client);
});
