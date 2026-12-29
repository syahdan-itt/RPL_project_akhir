# FE-21 Tarik persetujuan penggunaan data

**Pemilik akun** — Saya ingin menghentikan penggunaan data berbasis persetujuan sambil mempertahankan akun.

| Informasi | Rincian |
|---|---|
| Layar | SHR-03A |
| Kebutuhan | REQ-D-01 / UC-01 |
| Prioritas G2 v2 | Must |
| Rujukan | §3.2, §4.1.3, §5.3, diagram 08 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-21-tarik-persetujuan` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

RPC withdraw_consent(). Penarikan pada SQL sudah diuji, alur Flutter perlu dibuktikan.

## Kriteria penerimaan

- [ ] Jelaskan bahwa seluruh izin masuk dan keluar dicabut serta akun tetap ada. Minta konfirmasi terpisah dari hapus akun.
- [ ] Saat sukses, hentikan pemrosesan terkait dan bersihkan data yang tidak lagi diizinkan dari tampilan, cache dan langganan.
- [ ] Saat gagal, tampilkan status yang terkonfirmasi dan langkah coba lagi. Jangan mengubah satu izin saja.
- [ ] Batalkan dialog lalu konfirmasi. Pastikan akses penerima dicabut setelah muat ulang dan akun pengguna masih ada.

## Bukti pengerjaan

- `privacy_page.dart`, `FeatureRepository.withdrawConsent()` dan `FeatureAccessGuard`: status/versi/tanggal dari server, dialog terpisah, RPC penarikan, kegagalan mempertahankan status, sukses membuang subtree privat semua rute.
- Tidak menggunakan pencabutan satu izin sebagai pengganti penarikan persetujuan. Akun tetap ada dan opsi keluar tersedia.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 42 test lulus, termasuk batal/gagal/retry/sukses penarikan dan pembuangan subtree data privat.
- Bukti SQL penarikan dan retensi akun ada pada `docs/backend/fe13-fe24-regression.sql`; penghentian langganan sesi diintegrasikan pada FE-24. Verifikasi SDK nyata belum diklaim.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
