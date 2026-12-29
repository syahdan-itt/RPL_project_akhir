import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_gate.dart';
import 'package:rpl_flutter/features/auth/presentation/pages/auth_pages.dart';

class _Session extends Fake implements Session {
  _Session(this.accessToken, {this.isExpired = false});
  @override
  final String accessToken;
  @override
  final bool isExpired;
  @override
  int? get expiresAt => null;
  @override
  User get user => User(
    id: accessToken,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2027-01-01',
  );
}

class _Auth extends Fake implements GoTrueClient {
  final events = StreamController<AuthState>.broadcast();
  @override
  Session? currentSession;
  @override
  Stream<AuthState> get onAuthStateChange => events.stream;
  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    currentSession = null;
    events.add(const AuthState(AuthChangeEvent.signedOut, null));
  }
}

class _Client extends Fake implements SupabaseClient {
  @override
  final _Auth auth = _Auth();
}

void main() {
  for (final entry in roleHomes.entries) {
    testWidgets('Pulihkan ${entry.key}, batasi rute, keluar dan kembali', (
      t,
    ) async {
      final db = _Client();
      addTearDown(db.auth.events.close);
      db.auth.currentSession = _Session('pemilik-sesi');
      await t.pumpWidget(
        AuthGate(
          client: db,
          resolveRole: (_, uid) async => entry.key,
          theme: ThemeData(),
          routes: {
            for (final h in roleHomes.values) h: (_) => Scaffold(body: Text(h)),
            '${entry.value}/uji': (_) => const Scaffold(body: Text('Privat')),
          },
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      nav.pushNamed(roleHomes.values.firstWhere((h) => h != entry.value));
      await t.pumpAndSettle();
      expect(find.text('Akses ditolak'), findsOneWidget);
      nav.pop();
      await t.pumpAndSettle();
      nav.pushNamed('${entry.value}/uji');
      await t.pumpAndSettle();
      expect(find.text('Privat'), findsOneWidget);
      await t.tap(find.byIcon(Icons.logout));
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(AuthPages), findsOneWidget);
      expect(find.text('Privat'), findsNothing);
      expect(find.text(entry.value), findsNothing);
    });
  }
  testWidgets('Tanpa peran lalu sesi kedaluwarsa', (t) async {
    final db = _Client();
    addTearDown(db.auth.events.close);
    db.auth.currentSession = _Session('baru');
    await t.pumpWidget(
      AuthGate(
        client: db,
        resolveRole: (_, uid) async => null,
        theme: ThemeData(),
        routes: const {},
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Aktivasi belum lengkap'), findsOneWidget);
    db.auth.currentSession = _Session('lama', isExpired: true);
    db.auth.events.add(
      AuthState(AuthChangeEvent.tokenRefreshed, db.auth.currentSession),
    );
    await t.pumpAndSettle();
    expect(find.byType(AuthPages), findsOneWidget);
  });
}
