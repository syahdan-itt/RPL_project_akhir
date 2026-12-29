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
- Implementasi Flutter: `FeatureSessionController`, `FeatureSessionScope`, `FeatureAccessGuard`, dan invalidasi `RemoteContent`. Langganan notifications difilter user sesi aktif; event memicu pembacaan proyeksi, bukan sumber data lahan.
- Kanal dilepas pada pergantian sesi, logout, penarikan persetujuan, dan pause. Data disembunyikan selama validasi ulang; respons lama diabaikan. Reconnect/resume memvalidasi profil dan persetujuan, lalu memuat ulang proyeksi. Muat ulang manual dan pemeriksaan berkala tersedia.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 58 test lulus termasuk lima test sesi/invalidasi dan empat layout 320 px + teks 125%.
- `flutter test --no-pub test_live/remaining_features_test.dart`: delapan skenario SDK nyata lulus dengan enam akun sintetis, termasuk dua sesi WebSocket online/offline dan pencabutan satu pasangan. Percobaan awal timeout; pengiriman berhasil pada diagnosis terisolasi dan pengulangan lengkap fixture baru. Tidak diklaim sebagai jaminan exactly-once Realtime.
- Fixture SDK dan file kredensial sementara dibersihkan; verifikasi akun/lahan/audit sintetis tersisa 0. Pengiriman push OS terpisah dari invalidasi WebSocket dan belum diklaim diuji.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
