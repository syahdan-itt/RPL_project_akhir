# FE-18 Pantau lahan mitra sesuai cakupan

**Pemilik lahan** — Saya ingin membaca hanya informasi lahan yang telah dibagikan oleh petani.

| Informasi | Rincian |
|---|---|
| Layar | Pemantauan lahan mitra |
| Kebutuhan | REQ-D-02 / UC-02 |
| Prioritas G2 v2 | Must |
| Rujukan | §2.3, §3.2, §5.3, diagram 11 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-18-pemilik` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

RPC partner_lands(). Gunakan proyeksi server dengan izin uji yang telah disiapkan.

## Kriteria penerimaan

- [ ] Tampilkan label lahan dan kecamatan yang dikembalikan. Lokasi, luas, jadwal dan estimasi mengikuti izin masing-masing.
- [ ] Jangan tampilkan jurnal, hasil aktual, aksi edit atau persetujuan sewa. Bedakan kategori tanpa izin dari nilai nol.
- [ ] Segarkan tampilan ketika izin berubah atau ditarik dan kosongkan detail yang sudah tidak dapat diakses.
- [ ] Bagikan Blok A tanpa jadwal. Pastikan A muncul tanpa tanggal tanam, B tidak muncul dan setelah pencabutan A tidak bisa dibuka kembali.

## Bukti pengerjaan

- `partner_lands_pages.dart`: daftar/detail memakai `partner_lands()`, argumen ID lahan, baca ulang saat masuk/kembali, loading/kosong/gagal/retry. Alias estimasi pemilik didaftarkan ke halaman yang benar.
- Nilai null dibedakan dari nol. Tidak ada jurnal, hasil aktual, edit, atau sewa pada proyeksi UI.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 36 test lulus, termasuk dua widget test pemilik untuk cakupan/null/nol dan pembersihan daftar setelah pencabutan.
- Perangkat terdeteksi: Windows dan Edge; Android belum terhubung. Verifikasi sesi SDK dan Realtime menyusul pada FE-24.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
