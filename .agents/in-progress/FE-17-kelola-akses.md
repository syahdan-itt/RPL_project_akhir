# FE-17 Ubah dan cabut izin satu penerima

**Petani** — Saya ingin menghentikan akses satu penerima tanpa mengganggu penerima lainnya.

| Informasi | Rincian |
|---|---|
| Layar | PTN-13 dan PTN-13B |
| Kebutuhan | REQ-D-02 / UC-02 |
| Prioritas G2 v2 | Must |
| Rujukan | §3.1.4, §4.1.3, diagram 08, 11 dan 18 |
| Dependensi integrasi Flutter | FE-16 |
| Usulan branch baru | `feat/fe-17-kelola-akses` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

access_permissions dengan kontrol akses server dan audit. Pencabutan per penerima berbeda dari withdraw_consent().

## Kriteria penerimaan

- [ ] Tampilkan lahan, penerima, status dan kategori aktif. Saat mengubah cakupan, batasi kategori sesuai peran.
- [ ] Pada konfirmasi pencabutan, sebut nama penerima dan lahan. Jangan menjalankan penarikan persetujuan akun.
- [ ] Setelah sukses, segarkan daftar. Kegagalan tidak boleh membuat izin tampak dicabut. Jurnal petani tetap dapat dipakai tanpa berbagi.
- [ ] Beri dua penerima akses lahan A, dan satu akses lahan B. Cabut satu pasangan saja. Pastikan pasangan lain tetap aktif.

## Bukti pengerjaan

- `manage_access_page.dart`: daftar server, status/kategori per penerima, edit sesuai role, konfirmasi nama penerima/lahan, cabut satu ID, refresh setelah sukses, status tetap saat gagal.
- RPC tambahan `my_access_permissions()` memproyeksikan hanya izin lahan milik petani; RLS profil tidak diperluas. Sumber `docs/backend/fe17-permission-projection.sql`.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 34 test lulus, termasuk tiga widget test kelola izin.
- `docs/backend/fe13-fe24-regression.sql`: 20 skenario SQL lulus dan rollback, termasuk tiga pasangan izin, isolasi proyeksi penerima, dan pencabutan satu pasangan.
- Widget dan SQL diuji terpisah; sesi SDK/perangkat nyata masih diperiksa pada validasi akhir.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
