import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/dto/entities/tracked_job_entity.dart';
import '../dto/models/tracked_job_model.dart';

class JobTrackingDatasource {
  const JobTrackingDatasource(this.preferences);

  static const storageKey = 'tracked_jobs_v1';

  final SharedPreferencesAsync preferences;

  Future<Map<String, TrackedJobEntity>> getAll() async {
    final raw = await preferences.getString(storageKey);

    if (raw == null || raw.isEmpty) {
      return {};
    }

    final json = jsonDecode(raw) as Map<String, dynamic>;

    return {
      for (final entry in json.entries)
        entry.key: TrackedJobModel.fromJson(
          entry.value as Map<String, dynamic>,
        ),
    };
  }

  Future<void> put(TrackedJobEntity entity) async {
    final all = await getAll();
    all[entity.job.id] = entity;
    await _write(all);
  }

  Future<void> remove(String jobId) async {
    final all = await getAll();
    all.remove(jobId);
    await _write(all);
  }

  Future<void> clear() async {
    await preferences.remove(storageKey);
  }

  Future<void> _write(Map<String, TrackedJobEntity> all) async {
    await preferences.setString(
      storageKey,
      jsonEncode({
        for (final entry in all.entries)
          entry.key: TrackedJobModel.fromEntity(entry.value).toJson(),
      }),
    );
  }
}
