import 'package:material_ui/material_ui.dart';

import '../../../shared/data/feature_repository.dart';
import '../../../shared/presentation/pages/feature_widgets.dart';

class PetaniGrantAccessPage extends StatelessWidget {
  const PetaniGrantAccessPage({super.key, this.repository});
  static const routeName = '/petani/beri-akses';
  final FeatureRepository? repository;
  @override
  Widget build(BuildContext context) {
    final repo = repository ?? FeatureRepository();
    return FeaturePage(
      title: 'Beri Akses',
      child: RemoteContent<List<JsonMap>>(
        listenForChanges: false,
        load: repo.ownLands,
        builder: (lands, reload) =>
            GrantAccessForm(lands: lands, repository: repo),
      ),
    );
  }
}

class ScopeFields extends StatelessWidget {
  const ScopeFields({
    super.key,
    required this.role,
    required this.scope,
    required this.onChanged,
    this.enabled = true,
  });
  final String role;
  final AccessScope scope;
  final ValueChanged<AccessScope> onChanged;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (role == 'land_owner') ...[
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Informasi lahan'),
          value: scope.land,
          onChanged: enabled
              ? (v) => onChanged(
                  AccessScope(
                    land: v!,
                    schedule: scope.schedule,
                    estimate: scope.estimate,
                  ),
                )
              : null,
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Jadwal tanam'),
          value: scope.schedule,
          onChanged: enabled
              ? (v) => onChanged(
                  AccessScope(
                    land: scope.land,
                    schedule: v!,
                    estimate: scope.estimate,
                  ),
                )
              : null,
        ),
      ],
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Estimasi panen'),
        value: scope.estimate,
        onChanged: enabled
            ? (v) => onChanged(
                AccessScope(
                  land: scope.land,
                  schedule: scope.schedule,
                  estimate: v!,
                ),
              )
            : null,
      ),
      const Text(
        'Tengkulak hanya menerima estimasi. Perangkat desa menerima estimasi untuk rekap wilayah. Penerima tidak dapat mengubah lahan.',
      ),
    ],
  );
}

class GrantAccessForm extends StatefulWidget {
  const GrantAccessForm({
    super.key,
    required this.lands,
    required this.repository,
  });
  final List<JsonMap> lands;
  final FeatureRepository repository;
  @override
  State<GrantAccessForm> createState() => _GrantAccessFormState();
}

class _GrantAccessFormState extends State<GrantAccessForm> {
  final query = TextEditingController();
  String? land;
  String role = 'land_owner';
  JsonMap? recipient;
  List<JsonMap> results = [];
  AccessScope scope = const AccessScope();
  int searchVersion = 0;
  bool searching = false;
  bool busy = false;
  bool searched = false;
  String? error;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void reset() {
    searchVersion++;
    recipient = null;
    results = [];
    searched = false;
    searching = false;
    error = null;
  }

  Future<void> search() async {
    if (land == null ||
        query.text.trim().length < 6 ||
        query.text.trim().length > 254) {
      setState(
        () => error = 'Pilih lahan dan isi email lengkap atau nomor HP penerima (6–254 karakter).',
      );
      return;
    }
    final current = ++searchVersion;
    setState(() {
      searching = true;
      recipient = null;
      results = [];
      error = null;
      searched = false;
    });
    try {
      final found = await widget.repository.searchRecipient(
        land!,
        role,
        query.text,
      );
      if (mounted && current == searchVersion) {
        setState(() {
          results = found.where((r) => r['role'] == role).toList();
          searched = true;
        });
      }
    } catch (_) {
      if (mounted && current == searchVersion) {
        setState(
          () => error = 'Pencarian gagal. Periksa email/HP, peran, atau coba lagi setelah satu menit.',
        );
      }
    } finally {
      if (mounted && current == searchVersion) {
        setState(() => searching = false);
      }
    }
  }

  Future<void> save() async {
    if (busy) {
      return;
    }
    if (land == null ||
        recipient == null ||
        recipient!['role'] != role ||
        !scope.forRole(role).any) {
      setState(
        () => error =
            'Pilih lahan, penerima, dan minimal satu kategori yang sah.',
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final name = widget.lands.firstWhere((r) => r['id'] == land)['name'];
      if (!await confirmFeature(
        context,
        'Berikan akses baca?',
        'Lahan: $name\nPenerima: ${recipient!['fullname']} (${recipientRoles[role]})\nKategori: ${scope.forRole(role).description}',
      )) {
        return;
      }
      if (!mounted) {
        return;
      }
      await widget.repository.grantAccess(
        land!,
        recipient!,
        scope.forRole(role),
      );
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Akses belum diberikan. Periksa koneksi dan izin penerima, lalu coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.lands.isEmpty
      ? const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Belum ada lahan aktif. Tambahkan lahan sebelum berbagi data.',
            ),
          ),
        )
      : ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<String>(
              key: const ValueKey('grant-land'),
              initialValue: land,
              isExpanded: true,
              decoration: featureInput('Lahan *'),
              items: [
                for (final row in widget.lands)
                  DropdownMenuItem(
                    value: row['id'] as String,
                    child: Text(row['name']),
                  ),
              ],
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      land = v;
                      reset();
                      scope = const AccessScope();
                    }),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              key: const ValueKey('grant-role'),
              initialValue: role,
              isExpanded: true,
              decoration: featureInput('Peran penerima *'),
              items: [
                for (final entry in recipientRoles.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      role = v!;
                      reset();
                      scope = const AccessScope();
                    }),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: query,
              enabled: !busy,
              decoration: featureInput('Email atau nomor HP *'),
              onChanged: (_) => setState(reset),
              onSubmitted: (_) => search(),
            ),
            TextButton.icon(
              onPressed: busy || searching ? null : search,
              icon: const Icon(Icons.search),
              label: Text(searching ? 'Mencari…' : 'Cari penerima'),
            ),
            if (searched && results.isEmpty)
              const FeatureMessage(
                'Penerima tidak ditemukan atau belum memenuhi syarat berbagi.',
              ),
            for (final row in results)
              FeatureCard(
                child: ListTile(
                  title: Text(row['fullname']),
                  subtitle: Text(recipientRoles[role]!),
                  selected: recipient?['user_id'] == row['user_id'],
                  leading: Icon(
                    recipient?['user_id'] == row['user_id']
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  onTap: busy ? null : () => setState(() => recipient = row),
                ),
              ),
            const Text(
              'Data yang dibagikan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            ScopeFields(
              role: role,
              scope: scope,
              enabled: !busy,
              onChanged: (value) => setState(() => scope = value),
            ),
            if (error != null) FeatureMessage(error!, error: true),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? 'Menyimpan…' : 'Beri Akses'),
            ),
          ],
        );
}
