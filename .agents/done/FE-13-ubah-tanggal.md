# FE-13 Tinjau dan konfirmasi perubahan tanggal

**Petani** — Saya ingin melihat dampak perubahan tanggal sebelum memindahkan kegiatan yang belum selesai.

| Informasi | Rincian |
|---|---|
| Layar | PTN-09 |
| Kebutuhan | REQ-F-02 / UC-06 |
| Prioritas G2 v2 | Must |
| Rujukan | §2.3.2, §4.1.1, §5.3, diagram 06 dan 10 |
| Dependensi integrasi Flutter | FE-08, FE-10 |
| Usulan branch baru | `feat/fe-13-ubah-tanggal` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

Pratinjau dan transaksi penjadwalan ulang masih dirancang. Flutter tidak menjalankan transaksi lintas tabel sendiri.

## Kriteria penerimaan

- [x] Hanya izinkan active atau rescheduled. Tampilkan tanggal lama, tanggal baru, semai jika HSS dan alasan wajib. Tolak alasan kosong serta tanggal tidak sah sebelum konfirmasi.
- [x] Tampilkan perbandingan jadwal dan estimasi. Kegiatan selesai tidak bergeser. Hitung ulang yang tersisa serta pengingat sesuai tanggal tanam.
- [x] Kirim setelah konfirmasi. Jika data berubah atau transaksi gagal, jangan tampilkan perubahan parsial. Tawarkan muat ulang serta baca ulang riwayat saat berhasil.
- [x] Geser tanam 15 ke 20 Januari 2027. Contoh 110 HST bergeser 5 ke 10 Mei. Untuk 120 HSS dari 1 Januari, estimasi tetap 1 Mei. Simulasikan konflik.

## Bukti pengerjaan

- `schedule_change_page.dart` menyediakan validasi status, tanggal/alasan, pratinjau, konfirmasi RPC, expected revision, error konflik dan muat ulang.
- `test/schedule_change_test.dart` menguji HST/HSS, alasan spasi, batal, konflik, retry, pergeseran kegiatan belum selesai, dan siklus tertutup.
- Uji SDK/perangkat nyata masih perlu dijalankan saat kredensial Supabase dan environment Flutter tersedia.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
