import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rpl_flutter/features/shared/data/feature_session_controller.dart';
import 'package:rpl_flutter/features/shared/data/feature_repository.dart';

void main() {
  test('Synthetic recipient Realtime subscription', () async {
    final fixture = jsonDecode(
      await File('.dart_tool/fe_live_fixture.json').readAsString(),
    );
    final owner = fixture['accounts']['owner'];
    dotenv.testLoad(fileInput: await File('.env').readAsString());
    final client = SupabaseClient(
      dotenv.get('SUPABASE_URL'),
      dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
    );
    final session = SupabaseFeatureSession(client);
    final farmer = fixture['accounts']['farmer'];
    final sender = SupabaseClient(
      dotenv.get('SUPABASE_URL'),
      dotenv.get('SUPABASE_PUBLISHABLE_KEY'),
    );
    try {
      await sender.auth.signInWithPassword(
        email: farmer['email'],
        password: farmer['password'],
      );
      await sender.rpc(
        'renew_consent',
        params: {'p_agree': true, 'p_version': 'G2-v2'},
      );
      final repository = FeatureRepository(connection: sender);
      await repository.grantAccess(fixture['lands']['a'], {
        'user_id': owner['id'],
        'role': 'land_owner',
      }, const AccessScope(land: true));
      await client.auth.signInWithPassword(
        email: owner['email'],
        password: owner['password'],
      );
      final connected = Completer<void>();
      final received = Completer<void>();
      await session.listen(
        owner['id'],
        (_) {
          if (!received.isCompleted) {
            received.complete();
          }
        },
        (ok) {
          // Status only: do not log tokens, identity or event payloads.
          stdout.writeln('Realtime SDK status: ${session.lastStatus?.name}');
          if (ok && !connected.isCompleted) {
            connected.complete();
          }
        },
      );
      await connected.future.timeout(const Duration(seconds: 12));
      stdout.writeln('Realtime subscribed; revoking synthetic permission');
      final permission = (await repository.permissions()).singleWhere(
        (p) =>
            p['land_id'] == fixture['lands']['a'] &&
            p['recipient_id'] == owner['id'],
      );
      await repository.updateAccess(
        permission['permission_id'],
        const AccessScope(),
        revoke: true,
      );
      stdout.writeln('Synthetic permission revoked; waiting for event');
      await received.future.timeout(const Duration(seconds: 20));
      expect(
        await FeatureRepository(connection: client).partnerLands(),
        isEmpty,
      );
    } finally {
      await session.stop();
      await client.dispose();
      await sender.dispose();
    }
  }, timeout: const Timeout(Duration(seconds: 45)));
}
