# FE-01 Masuk dan buka beranda sesuai peran

**Semua pengguna** — Saya ingin masuk dan melihat menu sesuai kewenangan saya.

| Informasi | Rincian |
|---|---|
| Layar | Login dan navigasi |
| Kebutuhan | Sesi dan peran |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3, §3.1.1, §3.2–3.3, diagram 01–03 |
| Dependensi integrasi Flutter | Dapat dimulai mandiri |
| Usulan branch baru | `feat/fe-01-sesi` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/authentication |

## Kontrak data dan batas tugas

Supabase Auth dan profil aplikasi. Relasi profil tersedia, login Flutter belum teruji.

## Kriteria penerimaan

- [ ] Pulihkan sesi yang masih sah. Arahkan petani, pemilik lahan, tengkulak dan perangkat desa ke beranda masing-masing.
- [ ] Jika profil atau peran belum siap, tampilkan status aktivasi. Jangan memberi peran petani secara otomatis.
- [ ] Tangani kredensial salah dan sesi kedaluwarsa. Saat keluar, kosongkan data pribadi dan cegah kembali ke halaman privat lewat tombol Kembali.
- [ ] Uji empat peran, akun tanpa peran dan logout lalu tekan Kembali. Pastikan layar milik akun sebelumnya tidak muncul.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
