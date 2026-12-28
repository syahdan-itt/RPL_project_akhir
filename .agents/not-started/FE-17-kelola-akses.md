# FE-17 Ubah dan cabut izin satu penerima

**Petani** — Saya ingin menghentikan akses satu penerima tanpa mengganggu penerima lainnya.

| Informasi | Rincian |
|---|---|
| Layar | PTN-13 dan PTN-13B |
| Kebutuhan | REQ-D-02 / UC-02 |
| Prioritas G2 v2 | Must |
| Rujukan | §3.1.4, §4.1.3, diagram 08, 11 dan 18 |
| Dependensi integrasi Flutter | FE-16 |
| Usulan branch baru | `feat/fe-17-kelola-akses` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

access_permissions dengan kontrol akses server dan audit. Pencabutan per penerima berbeda dari withdraw_consent().

## Kriteria penerimaan

- [ ] Tampilkan lahan, penerima, status dan kategori aktif. Saat mengubah cakupan, batasi kategori sesuai peran.
- [ ] Pada konfirmasi pencabutan, sebut nama penerima dan lahan. Jangan menjalankan penarikan persetujuan akun.
- [ ] Setelah sukses, segarkan daftar. Kegagalan tidak boleh membuat izin tampak dicabut. Jurnal petani tetap dapat dipakai tanpa berbagi.
- [ ] Beri dua penerima akses lahan A, dan satu akses lahan B. Cabut satu pasangan saja. Pastikan pasangan lain tetap aktif.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
