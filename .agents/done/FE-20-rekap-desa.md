# FE-20 Lihat rekap estimasi wilayah

**Perangkat desa** — Saya ingin melihat jumlah lahan yang diperkirakan panen per bulan dan varietas di kecamatan saya.

| Informasi | Rincian |
|---|---|
| Layar | Beranda Desa dan Rekap |
| Kebutuhan | REQ-F-03 / UC-10 |
| Prioritas G2 v2 | Should |
| Rujukan | §2.3, §3.2, §6.1, diagram 11 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-20-rekap-desa` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

RPC district_estimates(). Gunakan agregat server, jangan unduh lahan mentah.

## Kriteria penerimaan

- [ ] Tampilkan kecamatan, pilihan bulan, rekap setiap varietas dan keterangan bahwa data berasal dari lahan yang memberi izin.
- [ ] Hanya tampilkan jumlah lahan unik yang sah di wilayah petugas. Jangan menjumlah subtotal jika satu lahan dapat dihitung dua kali. Tampilkan total unik hanya jika didukung kontrak.
- [ ] Tangani bulan kosong, kegagalan dan perubahan bulan yang cepat. Jangan tampilkan identitas petani maupun baris per lahan.
- [ ] Uji lahan berulang untuk bulan dan varietas yang sama, satu tanpa izin dan satu di luar wilayah. Harapkan satu lahan pada rekap yang sesuai.

## Bukti pengerjaan

- `district_summary_page.dart` dan repository membaca kecamatan petugas serta agregat `district_estimates()`; tidak mengambil lahan/petani mentah.
- Pemilih bulan memakai snapshot agregat yang sama sehingga perubahan cepat tidak menampilkan respons bulan yang terlambat. Subtotal varietas tidak dijumlahkan menjadi total unik.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 40 test lulus; dua test FE-20 mencakup bulan cepat/kosong, tanpa total palsu, error dan retry.
- Pengujian deduplikasi/isolasi agregat server dan SDK nyata masih dilengkapi pada pemeriksaan akhir.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
