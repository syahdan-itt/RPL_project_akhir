import 'package:supabase_flutter/supabase_flutter.dart';

typedef JsonMap = Map<String, dynamic>;

/// Uses the signed-in client's JWT. Never stores credentials or shared data.
class FeatureRepository {
  FeatureRepository({this.connection});
  final SupabaseClient? connection;
  SupabaseClient get client => connection ?? Supabase.instance.client;
  String get userId {
    final session = client.auth.currentSession;
    if (session == null || session.isExpired) {
      throw StateError('Sesi berakhir. Silakan masuk kembali.');
    }
    return session.user.id;
  }

  Future<JsonMap> schedule(String id) async {
    userId;
    final row = await client
        .from('planting_schedules')
        .select(
          '*,lands!inner(id,name,district_id),variety_guidelines(basis,maturity_days,rice_varieties(name)),harvests(*)',
        )
        .eq('id', id)
        .single();
    final activities = await client
        .from('activities')
        .select('id,name,planned_date,status,completed_at')
        .eq('schedule_id', id)
        .order('planned_date');
    return {'schedule': row, 'activities': activities};
  }

  Future<JsonMap> changeSchedule(JsonMap parameters) async {
    userId;
    return Map<String, dynamic>.from(
      await client.rpc('change_schedule_checked', params: parameters) as Map,
    );
  }
}

const cycleLabels = {
  'draft': 'Draf',
  'active': 'Aktif',
  'rescheduled': 'Disesuaikan',
  'cancelled': 'Dibatalkan',
  'harvested': 'Selesai panen',
};

String dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

String displayDate(Object? value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return 'Belum tersedia';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

JsonMap? harvestOf(JsonMap schedule) {
  final value = schedule['harvests'];
  return value is List
      ? (value.isEmpty ? null : JsonMap.from(value.first))
      : value is Map
      ? JsonMap.from(value)
      : null;
}
