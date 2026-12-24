import 'package:material_ui/material_ui.dart';

/// Alur UI dummy untuk meninjau rancangan 01-Authentication.
class AuthUiPreviewPage extends StatefulWidget {
  const AuthUiPreviewPage({super.key});

  static const routeName = '/preview/auth';

  @override
  State<AuthUiPreviewPage> createState() => _AuthUiPreviewPageState();
}

enum _Screen { login, register, consent, forgot }

class _AuthUiPreviewPageState extends State<AuthUiPreviewPage> {
  static const _green = Color(0xFF195D3D);
  static const _background = Color(0xFFFAFAF6);
  static const _ink = Color(0xFF101A15);
  static const _muted = Color(0xFF66706B);

  _Screen _screen = _Screen.login;
  bool _showPassword = false;
  bool _consent = false;

  void _go(_Screen screen) => setState(() => _screen = screen);

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
              child: switch (_screen) {
                _Screen.login => _login(),
                _Screen.register => _register(),
                _Screen.consent => _dataConsent(),
                _Screen.forgot => _forgot(),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _login() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      const Text(
        'Ayomacul',
        style: TextStyle(
          color: _green,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      _title('Masuk'),
      const SizedBox(height: 8),
      _description('Masuk untuk mengakses akun Anda.'),
      const SizedBox(height: 28),
      _field(
        'Email',
        'Masukkan email',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 18),
      _field('Kata sandi', 'Masukkan kata sandi', password: true),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => _go(_Screen.forgot),
          child: const Text(
            'Lupa kata sandi?',
            style: TextStyle(color: _green, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      const SizedBox(height: 12),
      _button(
        'Masuk',
        () => _message('Preview UI: masuk menggunakan data dummy.'),
      ),
      const SizedBox(height: 14),
      Center(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Belum punya akun? ', style: TextStyle(color: _muted)),
            TextButton(
              onPressed: () => _go(_Screen.register),
              child: const Text(
                'Daftar sebagai Petani',
                style: TextStyle(color: _green, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _register() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header('Daftar sebagai Petani', _Screen.login),
      const SizedBox(height: 28),
      _field('Nama lengkap *', 'Masukkan nama lengkap'),
      const SizedBox(height: 18),
      _field(
        'Email *',
        'Masukkan email',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 18),
      _field(
        'Nomor HP',
        'Contoh 081234567890',
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 18),
      _field('Kata sandi *', 'Buat kata sandi', password: true),
      const SizedBox(height: 28),
      _button('Lanjutkan', () => _go(_Screen.consent)),
    ],
  );

  Widget _dataConsent() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header('Penggunaan Data', _Screen.register),
      const SizedBox(height: 24),
      _description(
        'Pelajari bagaimana Ayomacul menggunakan dan menyimpan data Anda.',
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE4E7E2)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoSection(
              'Data yang dikumpulkan',
              '• Nama lengkap dan email.\n• Nomor HP dan alamat jika diisi.\n• Informasi lahan dan lokasi.\n• Jadwal tanam dan kegiatan pertanian.\n• Catatan jurnal dan hasil panen.\n• Informasi persetujuan dan izin berbagi.',
            ),
            Divider(height: 32),
            _InfoSection(
              'Tujuan penggunaan data',
              '• Mengelola akun pengguna.\n• Mengelola lahan dan jadwal tanam.\n• Memberikan rekomendasi waktu tanam.\n• Menghitung estimasi panen.\n• Mengirim pengingat kegiatan.',
            ),
            Divider(height: 32),
            _InfoSection(
              'Penyimpanan data',
              '[Durasi penyimpanan menunggu kebijakan tim]',
            ),
            Divider(height: 32),
            _InfoSection(
              'Hak Anda',
              'Anda dapat memperbarui data pribadi, mengatur izin berbagi, menarik persetujuan, dan meminta penghapusan akun melalui menu Profil.',
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      CheckboxListTile(
        value: _consent,
        onChanged: (value) => setState(() => _consent = value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        activeColor: _green,
        title: const Text(
          'Saya menyetujui pengumpulan dan penggunaan data sesuai penjelasan di atas.',
          style: TextStyle(fontSize: 15),
        ),
      ),
      const SizedBox(height: 16),
      _button(
        'Daftar sebagai Petani',
        _consent
            ? () => _message('Preview UI: pendaftaran menggunakan data dummy.')
            : null,
      ),
    ],
  );

  Widget _forgot() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconButton(
        onPressed: () => _go(_Screen.login),
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Kembali',
      ),
      const SizedBox(height: 32),
      _title('Lupa Kata Sandi'),
      const SizedBox(height: 22),
      _description(
        'Masukkan email yang digunakan untuk mendaftar. Kami akan mengirimkan tautan untuk mengatur ulang kata sandi.',
      ),
      const SizedBox(height: 28),
      _field(
        'Email *',
        'Masukkan email',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 18),
      _button(
        'Kirim Tautan Reset',
        () => _message('Preview UI: tautan reset tidak dikirim.'),
      ),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE2F4E8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Jika email terdaftar, tautan pengaturan ulang akan dikirim ke email tersebut.',
          style: TextStyle(height: 1.5),
        ),
      ),
      const SizedBox(height: 16),
      Center(
        child: TextButton(
          onPressed: () => _go(_Screen.login),
          child: const Text(
            'Kembali ke halaman masuk',
            style: TextStyle(color: _green, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ],
  );

  Widget _header(String title, _Screen back) => Row(
    children: [
      IconButton(
        onPressed: () => _go(back),
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Kembali',
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
      ),
    ],
  );

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: _ink,
    ),
  );
  Widget _description(String text) => Text(
    text,
    style: const TextStyle(fontSize: 17, height: 1.5, color: _muted),
  );

  Widget _field(
    String label,
    String hint, {
    bool password = false,
    TextInputType? keyboardType,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: _ink,
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        keyboardType: keyboardType,
        obscureText: password && !_showPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: _muted),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE1E4DF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE1E4DF)),
          ),
          suffixIcon: password
              ? IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  tooltip: _showPassword
                      ? 'Sembunyikan kata sandi'
                      : 'Tampilkan kata sandi',
                )
              : null,
        ),
      ),
    ],
  );

  Widget _button(String label, VoidCallback? onPressed) => SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class _InfoSection extends StatelessWidget {
  const _InfoSection(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 12),
      Text(
        body,
        style: const TextStyle(
          fontSize: 15,
          height: 1.65,
          color: Color(0xFF59635D),
        ),
      ),
    ],
  );
}
