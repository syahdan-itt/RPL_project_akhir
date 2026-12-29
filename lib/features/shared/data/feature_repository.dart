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

  Future<List<JsonMap>> ownLands() async {
    final farmer = await client
        .from('farmers')
        .select('id')
        .eq('user_id', userId)
        .single();
    return await client
        .from('lands')
        .select('id,name')
        .eq('farmer_id', farmer['id'])
        .isFilter('archived_at', null)
        .order('name');
  }

  Future<List<JsonMap>> searchRecipient(
    String land,
    String role,
    String query,
  ) async {
    userId;
    return (await client.rpc(
      'search_recipient',
      params: {'p_land_id': land, 'p_role': role, 'p_query': query.trim()},
    ) as List).map((row) => JsonMap.from(row as Map)).toList();
  }

  Future<void> grantAccess(
    String land,
    JsonMap recipient,
    AccessScope scope,
  ) async {
    userId;
    final role = recipient['role'] as String;
    final allowed = scope.forRole(role);
    if (!allowed.any) {
      throw ArgumentError('Pilih kategori data yang sah.');
    }
    final existing = await client
        .from('access_permissions')
        .select('id')
        .eq('land_id', land)
        .eq('grantee_user_id', recipient['user_id'])
        .maybeSingle();
    final fields = {...allowed.toJson(), 'status': 'active'};
    if (existing == null) {
      await client
          .from('access_permissions')
          .insert({
            ...fields,
            'land_id': land,
            'grantee_user_id': recipient['user_id'],
          })
          .select('id')
          .single();
    } else {
      await client
          .from('access_permissions')
          .update(fields)
          .eq('id', existing['id'])
          .select('id')
          .single();
    }
  }

  Future<List<JsonMap>> permissions() async {
    userId;
    return (await client.rpc('my_access_permissions') as List)
        .map((row) => JsonMap.from(row as Map))
        .toList();
  }

  Future<List<JsonMap>> partnerLands() async {
    userId;
    return (await client.rpc('partner_lands') as List)
        .map((r) => JsonMap.from(r as Map))
        .toList();
  }

  Future<void> updateAccess(
    String id,
    AccessScope scope, {
    bool revoke = false,
  }) async {
    final row = (await permissions())
        .where((r) => r['permission_id'] == id)
        .firstOrNull;
    if (row == null || row['status'] != 'active') {
      throw StateError('Izin tidak aktif.');
    }
    final allowed = scope.forRole(row['recipient_role']);
    if (!revoke && !allowed.any) {
      throw ArgumentError('Kategori wajib.');
    }
    await client
        .from('access_permissions')
        .update(revoke ? {'status': 'revoked'} : allowed.toJson())
        .eq('id', id)
        .eq('status', 'active')
        .select('id')
        .single();
  }

  Future<List<JsonMap>> brokerEstimates() async {
    userId;
    return (await client.rpc('broker_estimates') as List)
        .map((r) => JsonMap.from(r as Map))
        .toList();
  }

  Future<JsonMap> districtSummary() async {
    final official = await client
        .from('village_officials')
        .select('districts(name)')
        .eq('user_id', userId)
        .single();
    final rows = await client.rpc('district_estimates');
    return {'district': official['districts']['name'], 'estimates': rows};
  }

  Future<JsonMap> consent() async =>
      await client
          .from('data_consents')
          .select('status,policy_version,consented_at,withdrawn_at')
          .eq('user_id', userId)
          .order('consented_at', ascending: false)
          .limit(1)
          .maybeSingle() ??
      {'status': 'unknown'};

  Future<void> withdrawConsent() async {
    userId;
    await client.rpc('withdraw_consent');
  }

  Future<void> signOut() async =>
      client.auth.signOut(scope: SignOutScope.local);

  Future<AccountDeletionResult> deleteAccount(
    String confirmation,
    String password,
  ) async {
    userId;
    final result = await client.functions.invoke(
      'delete-account',
      body: {'confirm': confirmation, 'password': password},
    );
    return deletionResult(result.status, result.data);
  }

  Future<List<JsonMap>> notifications() async => await client
      .from('notifications')
      .select(
        'id,title,message,event_type,schedule_id,reminder_id,created_at,read_at,reminders(activity_id,remind_at,sent_at)',
      )
      .eq('user_id', userId)
      .order('created_at', ascending: false);

  Future<void> markNotificationRead(String id) async {
    final uid = userId;
    final updated = await client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .eq('user_id', uid)
        .isFilter('read_at', null)
        .select('id');
    if (updated.isEmpty) {
      final current = await client
          .from('notifications')
          .select('read_at')
          .eq('id', id)
          .eq('user_id', uid)
          .single();
      if (current['read_at'] == null) {
        throw StateError('Belum terbaca');
      }
    }
  }

  Future<NoticeDestination?> notificationDestination(JsonMap notice) async {
    userId;
    if (notice['event_type'] == 'access_changed') {
      return const NoticeDestination('/petani/berbagi-data', null);
    }
    final reminder = notice['reminders'];
    if (reminder is Map && reminder['activity_id'] != null) {
      final activity = await client
          .from('activities')
          .select('id,schedule_id,planting_schedules!inner(status)')
          .eq('id', reminder['activity_id'])
          .maybeSingle();
      if (activity == null) {
        return null;
      }
      if ([
        'active',
        'rescheduled',
      ].contains(activity['planting_schedules']['status'])) {
        return NoticeDestination('/petani/detail-kegiatan', (
          schedule: activity['schedule_id'] as String,
          id: activity['id'] as String,
        ));
      }
      return NoticeDestination(
        '/petani/detail-jadwal',
        activity['schedule_id'],
      );
    }
    if (notice['schedule_id'] == null) {
      return null;
    }
    final schedule = await client
        .from('planting_schedules')
        .select('id')
        .eq('id', notice['schedule_id'])
        .maybeSingle();
    return schedule == null
        ? null
        : NoticeDestination('/petani/detail-jadwal', schedule['id']);
  }
}

class NoticeDestination {
  const NoticeDestination(this.route, this.arguments);
  final String route;
  final Object? arguments;
}

bool? reminderWithinTarget(Object? remindAt, Object? sentAt) {
  final remind = DateTime.tryParse(remindAt?.toString() ?? '');
  final sent = DateTime.tryParse(sentAt?.toString() ?? '');
  if (remind == null || sent == null) {
    return null;
  }
  return sent.difference(remind).inMilliseconds.abs() <= 60000;
}

enum AccountDeletionResult { accepted, deleted }

AccountDeletionResult deletionResult(int status, Object? data) {
  if (status == 200 && data is Map && data['message'] == 'Deleted') {
    return AccountDeletionResult.deleted;
  }
  if (status == 202) {
    return AccountDeletionResult.accepted;
  }
  throw StateError('Server belum mengonfirmasi penghapusan.');
}

class EstimateReference {
  const EstimateReference(this.land, this.district, this.estimate);
  final String land;
  final String district;
  final String estimate;
  bool matches(JsonMap row) =>
      row['land_name'] == land &&
      row['district'] == district &&
      row['estimate'] == estimate;
}

const recipientRoles = {
  'land_owner': 'Pemilik Lahan',
  'broker': 'Tengkulak',
  'village_official': 'Perangkat Desa',
};

class AccessScope {
  const AccessScope({
    this.land = false,
    this.schedule = false,
    this.estimate = false,
  });
  final bool land;
  final bool schedule;
  final bool estimate;
  bool get any => land || schedule || estimate;
  AccessScope forRole(String role) => role == 'land_owner'
      ? this
      : ['broker', 'village_official'].contains(role)
      ? AccessScope(estimate: estimate)
      : const AccessScope();
  JsonMap toJson() => {
    'share_land': land,
    'share_schedule': schedule,
    'share_estimate': estimate,
  };
  static AccessScope fromJson(JsonMap row) => AccessScope(
    land: row['share_land'] == true,
    schedule: row['share_schedule'] == true,
    estimate: row['share_estimate'] == true,
  );
  String get description => [
    if (land) 'Informasi lahan',
    if (schedule) 'Jadwal tanam',
    if (estimate) 'Estimasi panen',
  ].join(', ');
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
