# FE-19 Baca estimasi panen yang dibagikan

**Tengkulak** — Saya ingin melihat kapan panen diperkirakan berlangsung tanpa mengakses data pribadi petani.

| Informasi | Rincian |
|---|---|
| Layar | SHR-01 dan SHR-01A |
| Kebutuhan | REQ-F-03 / UC-10 |
| Prioritas G2 v2 | Should |
| Rujukan | §1.3, §3.2, §6.1, diagram 11 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-19-tengkulak` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

RPC broker_estimates(). Gunakan hasil terbatas untuk siklus yang berjalan.

## Kriteria penerimaan

- [ ] Tampilkan hanya label lahan, kecamatan dan tanggal estimasi. Jelaskan bahwa tanggal masih dapat berubah.
- [ ] Jangan tampilkan kontak, jurnal, jadwal rinci, hasil atau tanggal aktual. Jangan sediakan perluasan izin oleh penerima.
- [ ] Tampilkan kondisi kosong saat belum ada izin dan tutup detail lama jika akses hilang.
- [ ] Uji estimasi yang tersedia lalu dicabut, serta siklus yang sudah berakhir. Pastikan data lama tidak tampak ketika kembali ke layar.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
