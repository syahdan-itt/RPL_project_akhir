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
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

Layanan penutupan siklus. Satu baris harvests per jadwal, estimasi terpisah dari realisasi.

## Kriteria penerimaan

- [ ] Tampilkan estimasi terpisah dari tanggal aktual wajib. Hasil dalam kg dan catatan opsional. Tolak hasil negatif, bedakan kosong dari nol.
- [ ] Minta konfirmasi dan cegah pengiriman ganda untuk jadwal aktif atau yang sudah disesuaikan.
- [ ] Sesudah sukses tampilkan harvested sebagai Selesai panen, riwayat tetap tersedia, siklus hanya bisa dibaca dan pengingat tersisa berhenti.
- [ ] Uji tanpa tanggal, tanggal saja, berat nol dan kegagalan simpan. Pastikan estimasi tidak ditimpa dan kalender pengingat diperbarui.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
