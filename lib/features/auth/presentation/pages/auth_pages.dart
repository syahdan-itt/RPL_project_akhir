import '../../data/auth_repository.dart';

import 'package:rpl_flutter/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman UI autentikasi berdasarkan rancangan 01-Authentication.
class AuthPages extends StatefulWidget {
  const AuthPages({super.key, this.repository});
  final AuthRepository? repository;

  static const routeName = '/auth-pages';

  @override
  State<AuthPages> createState() => _AuthPagesState();
}

enum _Screen { login, register, consent, forgot }

class _AuthPagesState extends State<AuthPages> {
  static const _green = AppTheme.primary;
  static const _background = AppTheme.background;
  static const _ink = AppTheme.textPrimary;
  static const _muted = AppTheme.textSecondary;

  _Screen _screen = _Screen.login;
  bool _showPassword = false;
  bool _consent = false;
  final _scrollController = ScrollController();

  final email = TextEditingController(),
      passwordInput = TextEditingController(),
      name = TextEditingController(),
      phone = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    _scrollController.dispose();
    for (final field in [email, passwordInput, name, phone]) {
      field.dispose();
    }
    super.dispose();
  }

  void _go(_Screen screen) {
    if (busy) return;
    if (screen == _Screen.login ||
        screen == _Screen.register && _screen == _Screen.login) {
      passwordInput.clear();
      name.clear();
      phone.clear();
    }
    setState(() {
      _consent = false;
      _showPassword = false;
      _screen = screen;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });
  }

  Future<void> submit() async {
    if (busy) return;
    final address = email.text.trim(), secret = passwordInput.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(address)) {
      _message('Periksa alamat email.');
      return;
    }
    if (_screen != _Screen.forgot && secret.isEmpty) {
      _message('Masukkan kata sandi.');
      return;
    }
    if (_screen == _Screen.register) {
      if (name.text.trim().isEmpty ||
          name.text.trim().length > 100 ||
          phone.text.trim().length > 100 ||
          secret.length < 6) {
        _message(
          'Isi nama, maksimal 100 karakter per nama dan nomor HP. Kata sandi minimal 6 karakter.',
        );
        return;
      }
      _go(_Screen.consent);
      return;
    }
    setState(() => busy = true);
    try {
      if (_screen == _Screen.forgot) {
        final repo = widget.repository ?? AuthRepository.supabase();
        await repo.resetPassword(address);
        if (mounted) {
          _message('Periksa email Anda.');
        }
        return;
      }
      final repo = widget.repository ?? AuthRepository.supabase();
      if (_screen == _Screen.login) {
        await repo.signIn(email: address, password: secret);
        return;
      }
      if (!_consent) return;
      await repo.signUp(
        email: address,
        password: secret,
        fullname: name.text.trim(),
        contact: phone.text.trim(),
        consent: _consent,
      );
      if (mounted) {
        busy = false;
        _go(_Screen.login);
        _message('Periksa email untuk verifikasi, lalu masuk.');
      }
    } on AuthException catch (error) {
      if (mounted) {
        _message(
          _screen == _Screen.login
              ? _loginError(error)
              : 'Permintaan ditolak. Periksa data akun.',
        );
      }
    } catch (_) {
      if (mounted) {
        _message('Permintaan gagal. Periksa koneksi dan coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  String _loginError(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Periksa kotak masuk Anda.';
    }
    if (message.contains('invalid login credentials')) {
      return 'Email atau kata sandi salah.';
    }
    return 'Masuk gagal. Periksa email, kata sandi dan koneksi.';
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              controller: _scrollController,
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
      _button('Masuk', submit),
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
      _button('Lanjutkan', submit),
    ],
  );

  Widget _dataConsent() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _header('Penggunaan Data', _Screen.register),
      const SizedBox(height: 24),
      _description(
        'Kebijakan G2-v2. Pelajari bagaimana Ayomacul menggunakan dan menyimpan data Anda.',
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(16),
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
              'Durasi penyimpanan belum ditentukan.',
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
      TextButton(
        onPressed: () => _go(_Screen.login),
        child: const Text('Tolak dan kembali'),
      ),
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
      _button('Daftar sebagai Petani', _consent ? submit : null),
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
      _button('Kirim Tautan Reset', submit),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.successSurface,
          borderRadius: BorderRadius.circular(16),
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
      fontSize: 30,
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
        enabled: !busy,
        controller: password
            ? passwordInput
            : label.startsWith('Email')
            ? email
            : label.startsWith('Nama')
            ? name
            : phone,
        keyboardType: keyboardType,
        obscureText: password && !_showPassword,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: _muted),
          filled: true,
          fillColor: AppTheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.border),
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
    height: 52,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _green,
        foregroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
          color: AppTheme.textSecondary,
        ),
      ),
    ],
  );
}
