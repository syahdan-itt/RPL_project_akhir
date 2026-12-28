# FE-05 Atur umur dan versi acuan varietas

**Perangkat desa** — Saya ingin menetapkan dasar umur agar estimasi dihitung dari tanggal yang benar.

| Informasi | Rincian |
|---|---|
| Layar | DSA-05, Edit Acuan |
| Kebutuhan | Acuan varietas |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3.2, §3.1.2, §6.1, diagram 14 dan 19 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-05-varietas` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/agricultural-guidelines |

## Kontrak data dan batas tugas

rice_varieties dan variety_guidelines. Pisahkan referensi publikasi dari pedoman operasional.

## Kriteria penerimaan

- [ ] Tampilkan varietas, umur dalam hari, versi dan pilihan Sejak semai (HSS) atau Sejak tanam (HST). Umur harus positif.
- [ ] Tampilkan status verifikasi dan arsip. Untuk perubahan pada acuan terpakai, buat versi baru dan pertahankan versi lama.
- [ ] Tampilkan penolakan versi ganda dari layanan. Pedoman baru tidak otomatis mengganti acuan pada siklus lama.
- [ ] Ubah basis pada acuan terverifikasi. Pastikan versi lama tetap dapat ditampilkan pada jadwal sebelumnya.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
