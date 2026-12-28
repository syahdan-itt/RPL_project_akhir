# FE-02 Daftar sebagai petani dan beri persetujuan

**Calon petani** — Saya ingin membaca tujuan pemakaian data sebelum membuat akun petani.

| Informasi | Rincian |
|---|---|
| Layar | AUTH-02 dan AUTH-03 |
| Kebutuhan | REQ-D-01 / UC-01 |
| Prioritas G2 v2 | Must |
| Rujukan | §1.3, §4.1.3, §5.3, diagram 08 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-02-registrasi` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/authentication |

## Kontrak data dan batas tugas

Supabase Auth dan layanan aktivasi tepercaya. Pencatatan lengkap peran, profil dan persetujuan masih dirancang.

## Kriteria penerimaan

- [ ] Sediakan pendaftaran mandiri hanya untuk petani. Tampilkan tujuan dan versi kebijakan sebelum meminta persetujuan eksplisit.
- [ ] Jika ditolak, hentikan alur sebelum membuat akun. Jika setuju, kirim satu permintaan dan tampilkan langkah verifikasi.
- [ ] Setelah verifikasi, tunggu layanan mengonfirmasi profil petani, satu peran dan satu persetujuan aktif. Tampilkan cara melanjutkan bila aktivasi tertunda.
- [ ] Uji tolak, setuju, ketuk dua kali dan kegagalan aktivasi. Pastikan penolakan tidak memanggil registrasi dan kegagalan tidak membuka beranda.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
