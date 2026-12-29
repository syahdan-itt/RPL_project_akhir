import 'package:material_ui/material_ui.dart';

export 'estimate_detail_page.dart';
export 'privacy_page.dart';
export 'delete_account_page.dart';

const _green = Color(0xFF195D3D);
const _background = Color(0xFFFAFAF6);
const _muted = Color(0xFF68736D);
const _border = Color(0xFFE2E5E0);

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
