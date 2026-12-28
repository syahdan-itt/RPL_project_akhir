# FE-22 Ajukan penghapusan akun secara terpisah

**Pemilik akun** — Saya ingin memahami akibat dan status permintaan penghapusan akun sebelum menyetujuinya.

| Informasi | Rincian |
|---|---|
| Layar | SHR-03B |
| Kebutuhan | Privasi akun |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §4.1.3, §5.2–5.3, diagram 12 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-22-hapus-akun` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

Layanan penghapusan dan penanganan data terkait masih dirancang. Gunakan akun sintetis dan lingkungan uji.

## Kriteria penerimaan

- [ ] Sediakan aksi serta konfirmasi tersendiri dengan penjelasan konsekuensi sesuai kontrak yang disetujui.
- [ ] Jangan memakai withdraw_consent() sebagai pengganti hapus akun. Jangan menghapus tabel atau identitas Auth langsung dari Flutter.
- [ ] Bedakan permintaan diterima, kegagalan dan penghapusan selesai sesuai respons. Bersihkan sesi saat layanan menyatakan akun sudah dihapus.
- [ ] Uji batal dialog, permintaan gagal dan permintaan diterima. Jangan menampilkan akun telah dihapus jika layanan baru menerima permintaan.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
