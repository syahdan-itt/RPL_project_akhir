import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';
import 'grant_access_page.dart';

class PetaniShareDataPage extends StatelessWidget {
  const PetaniShareDataPage({super.key, this.repository});
  static const routeName = '/petani/berbagi-data';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Berbagi Data',
      child: RemoteContent<List<JsonMap>>(
        load: repo.permissions,
        builder: (rows, reload) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Anda memilih data yang dibagikan. Jurnal tetap dapat digunakan tanpa berbagi.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                await Navigator.pushNamed(
                  context,
                  PetaniGrantAccessPage.routeName,
                );
                await reload();
              },
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Beri Akses'),
            ),
            TextButton.icon(
              onPressed: reload,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat ulang izin'),
            ),
            if (rows.isEmpty)
              const FeatureMessage(
                'Belum ada penerima. Data lahan Anda belum dibagikan.',
              ),
            for (final row in rows)
              FeatureCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${row['recipient_name']} · ${recipientRoles[row['recipient_role']] ?? 'Penerima'}',
                  ),
                  subtitle: Text(
                    '${row['land_name']}\n${row['status'] == 'active' ? 'Aktif' : 'Dicabut'} · ${AccessScope.fromJson(row).description}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await Navigator.pushNamed(
                      context,
                      PetaniManageAccessPage.routeName,
                      arguments: row['permission_id'],
                    );
                    await reload();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PetaniManageAccessPage extends StatelessWidget {
  const PetaniManageAccessPage({super.key, this.repository});
  static const routeName = '/petani/kelola-akses';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Kelola Akses',
      child: RemoteContent<List<JsonMap>>(
        listenForChanges: false,
        load: repo.permissions,
        builder: (rows, reload) {
          final found = rows.where((r) => r['permission_id'] == id).firstOrNull;
          return found == null
              ? const Center(child: Text('Izin ini tidak lagi tersedia.'))
              : ManageAccessForm(
                  permission: found,
                  repository: repo,
                  onReload: reload,
                );
        },
      ),
    );
  }
}

class ManageAccessForm extends StatefulWidget {
  const ManageAccessForm({
    super.key,
    required this.permission,
    required this.repository,
    required this.onReload,
  });
  final JsonMap permission;
  final FeatureRepository repository;
  final Future<void> Function() onReload;
  @override
  State<ManageAccessForm> createState() => _ManageAccessFormState();
}

class _ManageAccessFormState extends State<ManageAccessForm> {
  late AccessScope scope = AccessScope.fromJson(widget.permission)
      .forRole(widget.permission['recipient_role']);
  bool busy = false;
  String? error;
  Future<void> save(bool revoke) async {
    if (busy) {
      return;
    }
    final p = widget.permission;
    final allowed = scope.forRole(p['recipient_role']);
    if (!revoke && !allowed.any) {
      setState(() => error = 'Pilih minimal satu kategori data yang sah.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (!await confirmFeature(
        context,
        revoke
            ? 'Cabut akses ${p['recipient_name']}?'
            : 'Simpan cakupan akses?',
        'Lahan: ${p['land_name']}\nPenerima: ${p['recipient_name']}\n${revoke ? 'Hanya akses penerima ini pada lahan tersebut yang dicabut. Izin lain tetap berlaku.' : 'Kategori: ${allowed.description}'}',
        confirmLabel: revoke ? 'Cabut akses' : 'Simpan',
      )) {
        return;
      }
      if (!mounted) {
        return;
      }
      await widget.repository.updateAccess(
        p['permission_id'],
        allowed,
        revoke: revoke,
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Perubahan izin belum tersimpan. Status terakhir tetap berlaku. Muat ulang dan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.permission;
    final active = p['status'] == 'active';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FeatureCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p['recipient_name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                ),
              ),
              Text(
                '${p['land_name']} · ${recipientRoles[p['recipient_role']] ?? 'Penerima'}',
              ),
              Text('Status: ${active ? 'Aktif' : 'Dicabut'}'),
            ],
          ),
        ),
        if (!active)
          const FeatureMessage(
            'Izin sudah dicabut. Gunakan Beri Akses untuk memberikan izin baru.',
          ),
        ScopeFields(
          role: p['recipient_role'],
          scope: scope,
          enabled: active && !busy,
          onChanged: (v) => setState(() => scope = v),
        ),
        if (error != null) FeatureMessage(error!, error: true),
        if (active) ...[
          FilledButton(
            onPressed: busy ? null : () => save(false),
            child: Text(busy ? 'Menyimpan…' : 'Simpan Cakupan'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: busy ? null : () => save(true),
            child: const Text('Cabut Akses'),
          ),
        ],
        TextButton(
          onPressed: busy ? null : widget.onReload,
          child: const Text('Muat ulang izin'),
        ),
      ],
    );
  }
}
