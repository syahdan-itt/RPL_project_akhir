import 'package:material_ui/material_ui.dart';

const _green = Color(0xFF195D3D);
const _background = Color(0xFFFAFAF6);
const _muted = Color(0xFF68736D);
const _border = Color(0xFFE2E5E0);

class SharedEstimateDetailPage extends StatelessWidget {
  const SharedEstimateDetailPage({super.key});
  static const routeName = '/shared/detail-estimasi-panen';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              ),
              const SizedBox(width: 8),
              const Text(
                'Detail Panen',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Lahan Blok A',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 10),
                Text(
                  'Padi IR64',
                  style: TextStyle(fontSize: 16, color: _muted),
                ),
                SizedBox(height: 8),
                Text(
                  'Tanggal tanam · 25 November 2026',
                  style: TextStyle(fontSize: 16, color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estimasi Panen',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                const Text(
                  '15 Maret 2027',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    Text(
                      'Panen Aktual',
                      style: TextStyle(fontSize: 16, color: _muted),
                    ),
                    _StatusBadge('Selesai Panen'),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  '16 Maret 2027',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class SharedChangePasswordPage extends StatefulWidget {
  const SharedChangePasswordPage({super.key});
  static const routeName = '/shared/ubah-kata-sandi';

  @override
  State<SharedChangePasswordPage> createState() =>
      _SharedChangePasswordPageState();
}

class _SharedChangePasswordPageState extends State<SharedChangePasswordPage> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _oldVisible = false;
  bool _newVisible = false;
  bool _confirmVisible = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _header(context, 'Ubah Kata Sandi'),
          const SizedBox(height: 26),
          _passwordField(
            'Kata sandi saat ini *',
            'Masukkan kata sandi saat ini',
            _old,
            _oldVisible,
            () => setState(() => _oldVisible = !_oldVisible),
          ),
          const SizedBox(height: 20),
          _passwordField(
            'Kata sandi baru *',
            'Buat kata sandi baru',
            _new,
            _newVisible,
            () => setState(() => _newVisible = !_newVisible),
          ),
          const SizedBox(height: 20),
          _passwordField(
            'Konfirmasi kata sandi baru *',
            'Masukkan kembali kata sandi baru',
            _confirm,
            _confirmVisible,
            () => setState(() => _confirmVisible = !_confirmVisible),
          ),
          const SizedBox(height: 16),
          const Text(
            'Masukkan kembali kata sandi baru Anda.',
            style: TextStyle(color: _muted),
          ),
          const SizedBox(height: 34),
          SizedBox(
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE8EBE7),
                foregroundColor: _green,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Perubahan kata sandi berhasil disimpan secara lokal.',
                    ),
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text(
                'Simpan Perubahan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class SharedPrivacyPage extends StatelessWidget {
  const SharedPrivacyPage({super.key});
  static const routeName = '/shared/privasi-data-akun';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _header(context, 'Privasi & Data Akun'),
          const SizedBox(height: 22),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Expanded(
                      child: Text(
                        'Persetujuan Penggunaan Data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _StatusBadge('Aktif'),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Disetujui pada 20 November 2026',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 18),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Lihat Persetujuan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Tarik Persetujuan',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showWithdrawDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hapus Akun',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Periksa kembali data pribadi dan informasi akun sebelum melanjutkan penghapusan.',
                  style: TextStyle(color: _muted, height: 1.5),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFB42335),
                      side: const BorderSide(color: Color(0xFFB42335)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _showDeleteDialog(context),
                    child: const Text(
                      'Hapus Akun',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void _showWithdrawDialog(BuildContext context) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFF0A800),
              size: 34,
            ),
            const SizedBox(height: 16),
            const Text(
              'Tarik persetujuan?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              'Penggunaan data yang bergantung pada persetujuan Anda akan dihentikan. Beberapa fitur mungkin tidak dapat digunakan.',
              style: TextStyle(color: _muted, height: 1.5),
            ),
            const SizedBox(height: 18),
            const Text(
              'Penarikan persetujuan tidak otomatis menghapus akun Anda.',
              style: TextStyle(color: _muted),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _green),
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Tarik Persetujuan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Kembali',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showDeleteDialog(BuildContext context) {
  bool understood = false;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.delete_outline,
                color: Color(0xFFB42335),
                size: 34,
              ),
              const SizedBox(height: 14),
              const Text(
                'Hapus akun Anda?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Anda akan kehilangan akses ke akun dan data yang terkait dengan akun ini.',
                style: TextStyle(color: _muted, height: 1.5),
              ),
              const SizedBox(height: 12),
              const Text(
                '• Data profil pribadi\n• Data lahan dan jadwal tanam terkait\n• Catatan kegiatan dan panen terkait\n• Izin berbagi data',
                style: TextStyle(color: _muted, height: 1.7),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: understood,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'Saya memahami konsekuensi penghapusan akun.',
                ),
                onChanged: (value) =>
                    setDialogState(() => understood = value ?? false),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: understood
                        ? const Color(0xFFB42335)
                        : const Color(0xFFE8EBE7),
                    foregroundColor: understood ? Colors.white : _muted,
                  ),
                  onPressed: understood
                      ? () => Navigator.pop(dialogContext)
                      : null,
                  child: const Text(
                    'Hapus Akun',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _header(BuildContext context, String title) => Row(
  children: [
    IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    ),
    const SizedBox(width: 8),
    Expanded(
      child: Text(
        title,
        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
      ),
    ),
  ],
);

Widget _card(Widget child) => Container(
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: Colors.white,
    border: Border.all(color: _border),
    borderRadius: BorderRadius.circular(18),
  ),
  child: child,
);

Widget _passwordField(
  String label,
  String hint,
  TextEditingController controller,
  bool visible,
  VoidCallback toggle,
) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      label,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 9),
    TextField(
      controller: controller,
      obscureText: !visible,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: toggle,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
      ),
    ),
  ],
);

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xFFE2F4E8),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      label,
      style: const TextStyle(color: _green, fontWeight: FontWeight.w700),
    ),
  );
}
