# FE-24 Perbarui tampilan ketika data atau izin berubah

**Pengguna aktif** — Saya ingin melihat perubahan terbaru tanpa tetap membaca data yang sudah dicabut.

| Informasi | Rincian |
|---|---|
| Layar | Notifikasi dan tampilan data bersama |
| Kebutuhan | Realtime, komponen target |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §3.3, §5.2, diagram 03 dan 11 |
| Dependensi integrasi Flutter | FE-01, FE-23 |
| Usulan branch baru | `feat/fe-24-realtime` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

Realtime masih direncanakan. Gunakan kanal yang telah disetujui dan muat ulang proyeksi sesuai peran.

## Kriteria penerimaan

- [ ] Mulai langganan hanya pada sesi yang sah. Gunakan kejadian sebagai pemicu pembacaan ulang sesuai izin, tanpa membocorkan data mentah.
- [ ] Lepas langganan dan bersihkan data privat saat izin dicabut, sesi berganti atau pengguna keluar.
- [ ] Setelah koneksi pulih, validasi ulang izin sebelum mengisi tampilan. Jika layanan belum tersedia, sediakan muat ulang manual dan tandai integrasi belum teruji.
- [ ] Uji dua sesi. Cabut izin di sesi pertama saat sesi penerima terhubung dan saat offline. Setelah tersambung kembali, data yang dicabut tetap tersembunyi.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
