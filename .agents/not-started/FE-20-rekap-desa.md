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
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

RPC district_estimates(). Gunakan agregat server, jangan unduh lahan mentah.

## Kriteria penerimaan

- [ ] Tampilkan kecamatan, pilihan bulan, rekap setiap varietas dan keterangan bahwa data berasal dari lahan yang memberi izin.
- [ ] Hanya tampilkan jumlah lahan unik yang sah di wilayah petugas. Jangan menjumlah subtotal jika satu lahan dapat dihitung dua kali. Tampilkan total unik hanya jika didukung kontrak.
- [ ] Tangani bulan kosong, kegagalan dan perubahan bulan yang cepat. Jangan tampilkan identitas petani maupun baris per lahan.
- [ ] Uji lahan berulang untuk bulan dan varietas yang sama, satu tanpa izin dan satu di luar wilayah. Harapkan satu lahan pada rekap yang sesuai.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
