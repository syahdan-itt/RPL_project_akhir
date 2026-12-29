# Backend FE-14 dan FE-24

Perubahan diterapkan pada proyek Supabase yang cocok dengan konfigurasi lokal,
melalui plugin Supabase atas izin administrator pengguna pada 29 Desember 2026.
Dokumen ini mencatat bukti backend; kartu Flutter belum dinyatakan selesai.

| Migrasi server | Perubahan | Sumber SQL |
| --- | --- | --- |
| `20261229025010` | Draf tersimpan dapat dibatalkan tanpa baris panen | `fe14-draft-cancellation.sql` |
| `20261229025021` | Event generik saat izin berubah | `fe24-access-events.sql` |

## Kontrak Flutter

- Pembatalan tetap memakai `change_schedule` dengan `p_action: cancel`,
  `p_schedule_id`, alasan teks, dan `p_confirm`. Pratinjau tidak menyimpan data.
- Draf hanya mendapat tambahan aksi pembatalan. Panen dan penyesuaian tanggal
  tetap dibatasi pada jadwal aktif atau disesuaikan. Status akhir tidak dapat diubah.
- Draf tanpa panen mengembalikan `estimated_harvest_date: null`.
- Perubahan penerima, cakupan, atau status izin menghasilkan notifikasi
  `event_type: access_changed` untuk penerima terkait dan petani pengelola.
- Notifikasi hanya berisi pesan generik; tidak membawa ID lahan, ID izin,
  kategori akses, kontak, atau detail jadwal. Pembaruan tanpa perubahan nilai
  tidak menghasilkan notifikasi tambahan.
- Gunakan INSERT pada `notifications`, filter `user_id` sesi aktif, sebagai
  pemicu pembersihan data lama dan pemuatan ulang proyeksi RPC sesuai peran.
  Jangan memakai payload event sebagai sumber data lahan.
- Pencabutan persetujuan juga menghasilkan event untuk penerima lain melalui
  perubahan status izin. Klien yang menarik persetujuannya sendiri wajib
  membersihkan cache secara langsung: RLS memblokir notifikasi setelah
  persetujuan akun tersebut tidak aktif.
- Saat aplikasi kembali aktif atau koneksi pulih, validasi ulang izin dan
  baca proyeksi server. Event Realtime bukan jaminan pengiriman saat offline.

## Bukti aktual

`fe14-fe24-regression.sql` dijalankan di server: **13 skenario lulus, 0 gagal**.
Fixture adalah akun dan lahan sintetis dalam satu transaksi dengan `ROLLBACK`.
RPC dan DML yang relevan diuji menggunakan role PostgreSQL `authenticated`
dan klaim identitas sintetis; ini bukan bukti login Flutter atau WebSocket.

Skenario meliputi pratinjau tanpa penulisan, alasan spasi, larangan panen dan
penyesuaian draf, isolasi pemilik, status/riwayat/notifikasi pembatalan,
penolakan pembatalan ulang, penghentian pengingat pending, retensi estimasi
dan pengingat terkirim, event pemberian/perubahan/pencabutan izin, pembaruan
tanpa perubahan nilai, isolasi inbox setelah pencabutan, dan penarikan persetujuan.

Verifikasi sesudah rollback: akun sintetis tersisa **0**, lahan sintetis
tersisa **0**. Trigger aktif, publikasi `notifications` tetap aktif, dan
fungsi trigger tidak dapat dieksekusi langsung oleh `anon`/`authenticated`.

Pemeriksaan keamanan sesudah perubahan tidak menambah peringatan dibanding
baseline. Peringatan lama `Leaked Password Protection Disabled` masih ada;
pengaturan Auth tidak diubah dalam pekerjaan ini.

Pengujian Flutter, perangkat, dua sesi Realtime, dan pemulihan offline belum
dijalankan untuk perubahan ini. Tidak ada push atau PR pada tahap backend ini.
