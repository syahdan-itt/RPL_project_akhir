# FE-15 Catat tanggal panen aktual

**Petani** — Saya ingin mencatat panen meskipun berat hasil panen belum diketahui.

| Informasi | Rincian |
|---|---|
| Layar | PTN-12 dan verifikasi PTN-14 |
| Kebutuhan | REQ-F-08 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §1.3, §4.3, §5.3, diagram 09 dan 20 |
| Dependensi integrasi Flutter | FE-10 |
| Usulan branch baru | `feat/fe-15-panen` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

Layanan penutupan siklus. Satu baris harvests per jadwal, estimasi terpisah dari realisasi.

## Kriteria penerimaan

- [x] Tampilkan estimasi terpisah dari tanggal aktual wajib. Hasil dalam kg dan catatan opsional. Tolak hasil negatif, bedakan kosong dari nol.
- [x] Minta konfirmasi dan cegah pengiriman ganda untuk jadwal aktif atau yang sudah disesuaikan.
- [x] Sesudah sukses tampilkan harvested sebagai Selesai panen, riwayat tetap tersedia, siklus hanya bisa dibaca dan pengingat tersisa berhenti.
- [x] Uji tanpa tanggal, tanggal saja, berat nol dan kegagalan simpan. Pastikan estimasi tidak ditimpa dan kalender pengingat diperbarui.

## Bukti pengerjaan

- Implementasi `harvest_page.dart`: ID jadwal nyata, tanggal aktual wajib, berat opsional (null berbeda dari nol), konfirmasi, cek revisi, cegah kirim ganda, dan error/reload. Estimasi tidak dikirim sebagai pembaruan.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 28 test lulus, termasuk tiga widget test panen (tanggal kosong, negatif/NaN, kosong/nol, batal, gagal, berhasil).
- Label harvested menjadi Selesai panen; detail jadwal tertutup tidak menyediakan aksi perubahan.
- Widget test terisolasi tidak diklaim sebagai uji sesi SDK nyata; verifikasi integrasi akhir masih diperlukan.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
