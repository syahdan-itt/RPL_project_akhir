import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_pages.dart';

const roleHomes = {
  'farmer': '/petani',
  'broker': '/tengkulak',
  'land_owner': '/pemilik-lahan',
  'village_official': '/desa',
};
bool allowed(String role, String path) {
  final home = roleHomes[role];
  return home != null &&
      (path == home ||
          path.startsWith('$home/') ||
          path.startsWith('/shared/'));
}

Future<String?> activeRole(SupabaseClient db, String uid) async {
  final profile = await db
      .from('profiles')
      .select('id')
      .eq('id', uid)
      .isFilter('deleted_at', null)
      .maybeSingle();
  if (profile == null) return null;
  final rows = await db
      .from('user_roles')
      .select('roles(name)')
      .eq('user_id', uid);
  if (rows.length != 1) return null;
  final role = rows.single['roles']?['name'] as String?;
  final table = const {
    'farmer': 'farmers',
    'broker': 'brokers',
    'land_owner': 'land_owners',
    'village_official': 'village_officials',
  }[role];
  if (table == null) return null;
  final specific = await db.from(table).select('id').eq('user_id', uid);
  if (specific.length != 1) return null;
  if (role == 'farmer') {
    final consent = await db
        .from('data_consents')
        .select('policy_version')
        .eq('user_id', uid)
        .eq('status', 'granted')
        .isFilter('withdrawn_at', null);
    if (consent.length != 1 || consent.single['policy_version'] != 'G2-v2') {
      return null;
    }
  }
  return role;
}

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.routes,
    required this.theme,
    this.client,
    this.resolveRole = activeRole,
  });
  final Map<String, WidgetBuilder> routes;
  final ThemeData theme;
  final SupabaseClient? client;
  final Future<String?> Function(SupabaseClient, String) resolveRole;
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final db = widget.client ?? Supabase.instance.client;
  late final events = db.auth.onAuthStateChange;
  Future<String?>? lookup;
  String? token;
  Timer? expiry;
  @override
  void dispose() {
    expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: events,
    builder: (context, event) {
      final session = db.auth.currentSession;
      if (session == null || event.hasError || session.isExpired) {
        token = null;
        lookup = null;
        return MaterialApp(
          key: const ValueKey('signed-out'),
          theme: widget.theme,
          home: const AuthPages(),
        );
      }
      if (token != session.accessToken) {
        token = session.accessToken;
        expiry?.cancel();
        if (session.expiresAt case final int seconds) {
          expiry = Timer(
            DateTime.fromMillisecondsSinceEpoch(seconds * 1000)
                .difference(DateTime.now()),
            () {
              if (mounted) {
                setState(() {});
              }
            },
          );
        }
        lookup = widget.resolveRole(db, session.user.id);
      }
      return FutureBuilder<String?>(
        future: lookup,
        builder: (context, state) {
          final role = state.connectionState == ConnectionState.done
              ? state.data
              : null;
          final home = roleHomes[role];
          return MaterialApp(
            key: ValueKey((session.user.id, role)),
            theme: widget.theme,
            routes: {
              if (role != null)
                for (final entry in widget.routes.entries)
                  if (allowed(role, entry.key)) entry.key: entry.value,
            },
            onUnknownRoute: (_) => MaterialPageRoute(
              builder: (_) =>
                  const Scaffold(body: Center(child: Text('Akses ditolak'))),
            ),
            home: home != null
                ? Builder(builder: widget.routes[home]!)
                : Scaffold(
                    body: Center(
                      child: state.connectionState != ConnectionState.done
                          ? const CircularProgressIndicator()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  state.hasError
                                      ? 'Gagal memeriksa akun. Periksa koneksi.'
                                      : 'Aktivasi belum lengkap. Verifikasi email atau hubungi pengelola.',
                                ),
                                TextButton(
                                  onPressed: () => setState(() {
                                    lookup = widget.resolveRole(
                                      db,
                                      session.user.id,
                                    );
                                  }),
                                  child: const Text('Periksa lagi'),
                                ),
                              ],
                            ),
                    ),
                  ),
            builder: (context, child) => ColoredBox(
              color: const Color(0xfff7f8f4),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: SafeArea(
                      bottom: false,
                      child: Material(
                        type: MaterialType.circle,
                        color: Colors.white,
                        child: IconButton(
                          icon: const Icon(
                            Icons.logout,
                            semanticLabel: 'Keluar',
                          ),
                          onPressed: () async {
                            try {
                              await db.auth.signOut(scope: SignOutScope.local);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Gagal keluar. Coba lagi.'),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: child!),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
