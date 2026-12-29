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
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

Realtime masih direncanakan. Gunakan kanal yang telah disetujui dan muat ulang proyeksi sesuai peran.

## Kriteria penerimaan

- [ ] Mulai langganan hanya pada sesi yang sah. Gunakan kejadian sebagai pemicu pembacaan ulang sesuai izin, tanpa membocorkan data mentah.
- [ ] Lepas langganan dan bersihkan data privat saat izin dicabut, sesi berganti atau pengguna keluar.
- [ ] Setelah koneksi pulih, validasi ulang izin sebelum mengisi tampilan. Jika layanan belum tersedia, sediakan muat ulang manual dan tandai integrasi belum teruji.
- [ ] Uji dua sesi. Cabut izin di sesi pertama saat sesi penerima terhubung dan saat offline. Setelah tersambung kembali, data yang dicabut tetap tersembunyi.

## Bukti pengerjaan

- Backend diperbarui melalui plugin Supabase atas izin administrator pengguna.
- Migrasi `20261229025021`: trigger perubahan izin mengirim notifikasi generik `access_changed` kepada akun terkait. Publikasi Realtime yang digunakan tetap `notifications`; data izin mentah tidak dipublikasikan.
- Sumber: `docs/backend/fe24-access-events.sql`.
- Uji SQL aktual: `docs/backend/fe14-fe24-regression.sql`, 13 skenario gabungan lulus, 0 gagal. Termasuk event cakupan/pencabutan, isolasi inbox, penarikan persetujuan, dan pembaruan tanpa perubahan nilai; fixture di-rollback.
- Rincian kontrak dan batasan: `docs/backend/README.md`.
- Belum selesai: langganan Flutter, pembersihan cache, validasi ulang setelah reconnect/resume, dan uji dua sesi melalui WebSocket. Bukti SQL tidak membuktikan pengiriman Realtime ke perangkat. Checklist penerimaan tetap belum dicentang.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
