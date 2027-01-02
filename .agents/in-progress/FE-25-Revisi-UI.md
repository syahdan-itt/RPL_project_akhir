## FE-25 Revisi UI

| Informasi | Rincian |
|---|---|
| PIC GitHub | @syahdan-itt |
| Branch aktif | feat/fe-25-revisi-ui |

- Gunakan ukuran logis 390 × 844, khusus PTN-08 390 × 845. PNG diekspor 2×. File `-viewport.png` hanya memperlihatkan bagian yang tampak. Pertahankan seluruh konten di bawahnya, kemampuan gulir, SafeArea dan akses tombol saat keyboard terbuka.
- Ikuti spesifikasi untuk Plus Jakarta Sans 400/600/700, warna utama `#1B5E3B`, latar `#F7F8F4`, teks `#18251D`, margin 20, kartu radius 16, tombol utama tinggi 52 dan radius 12. Izinkan tinggi bertambah saat teks membesar. ZIP tidak memuat font. Gunakan aset berlisensi yang tersedia atau laporkan font pengganti dan selisihnya.
- Pakai tema dan widget bersama sesuai pola repo. Pertahankan struktur `part` Dart. Jangan mengganti data dinamis dengan nama, angka atau tanggal dari contoh. Pertahankan aksi, validasi, status memuat/kosong/gagal, batas akses tiap peran, sesi, persetujuan dan konfirmasi tindakan sensitif. Jangan mengubah kontrak Supabase, skema atau logika bisnis.
- Bila desain berbeda dari aturan akses, pertahankan aturan akses dan catat perbedaannya. Jangan menambahkan fitur baru demi meniru PNG.

## 4. Verifikasi dan serah terima

1. Catat hasil awal tes terkait sebelum mengubah kode. Sesudahnya jalankan `dart format` hanya pada file Dart yang diubah dan ulangi tes batch, misalnya `flutter test test/widget_test.dart test/session_test.dart`. Jika ada kegagalan lama, pisahkan dari regresi baru. Jangan melonggarkan assertion demi meluluskan tes.
2. Render setiap tampilan yang dikerjakan dengan data sintetis di ukuran acuan. Bandingkan dengan PNG dan catat bukti per ID. Uji juga 320 × 700 pada skala teks 125%, gulir, tombol, kembali dan dialog yang relevan. Tambah tes layout bila belum tercakup. `test/feature_layout_test.dart` hanya mencakup empat kasus awal.
3. Sebelum menutup kartu jalankan `flutter analyze`, `flutter test` dan `git diff --check`. Tinjau daftar perubahan. Hindari memasukkan ZIP, ekstraksi, kredensial, data pribadi, keluaran build dan edit orang lain. Bila publikasi diizinkan, gunakan commit kecil seperti `style(ui): align farmer land screens (FE-25)` dan satu PR FE-25 untuk semua batch. Jangan merge sendiri.

## Kriteria penerimaan

- [ ] Batch 0 selesai dan komponen bersama sudah diperiksa pada dua tampilan acuan.
- [ ] Batch 1–8 mencakup seluruh 38 tampilan aplikasi dengan bukti dan selisih per ID.
- [ ] Layout tetap terbaca tanpa overflow dan semua aksi dapat dijangkau pada kedua ukuran uji.
- [ ] Alur, validasi, pembatasan peran dan status data yang relevan tetap berfungsi.
- [ ] Analisis, tes lengkap dan pemeriksaan diff lulus. Tidak ada hambatan yang belum diselesaikan.

Pindahkan kartu ke `.agents/done/` hanya setelah semua kriteria terpenuhi. Selama masih ada yang tertunda, simpan progres di `.agents/in-progress/`.

## Bukti pengerjaan dan titik lanjut

Tambahkan satu baris per sesi. Tulis ID lengkap yang sudah diperiksa, termasuk varian, agar sesi berikutnya tidak mengulang pekerjaan.

| Batch dan ID | File dan perubahan | Render, ukuran dan selisih | Perintah tes dan hasil | Hambatan dan ID berikutnya |
|---|---|---|---|---|
| Batch 0 — token bersama | `lib/core/theme/app_theme.dart`, `lib/features/shared/presentation/pages/feature_widgets.dart`, `test/fe25_shared_theme_test.dart`; selaraskan token tema, latar, warna aksi, kartu, border dan input tanpa mengubah alur produk. | AUTH-01 dan PTN-02 diperiksa sebagai acuan. Komponen bersama dirender pada 390×844 dan 320×700/skala teks 125%; warna utama #1B5E3B, latar #F7F8F4, teks #18251D, kartu radius/padding 16, input radius 12. Plus Jakarta Sans tidak ada di ZIP; capture memakai Roboto SDK dan aplikasi tetap memakai font sistem. | Baseline `flutter test test/feature_layout_test.dart test/widget_test.dart`: 6 lulus, 2 gagal pada test login dan persetujuan (finder ambigu/tidak terlihat). Sesudah: `flutter test test/fe25_shared_theme_test.dart test/feature_layout_test.dart` lulus (7); `flutter analyze` tiga file lulus. | Batch 0 lulus; baseline dua kegagalan widget dicatat untuk ditinjau pada batch autentikasi. Lanjut batch 1 (AUTH-01–04). |
| Batch 1 — autentikasi | `lib/features/auth/presentation/pages/auth_pages.dart`, `test/widget_test.dart`, `test/fe25_auth_screens_test.dart`; selaraskan input, kartu persetujuan, reset password dan tombol ke token bersama. Reset posisi gulir saat berpindah layar; validasi, G2-v2, repository dan kontrak Supabase tetap utuh. Perbaiki finder/interaksi test yang gagal sejak baseline. | AUTH-01–04 dirender pada 390×844; AUTH-02 juga diuji pada 320×700/skala teks 125% beserta gulir dan tombol. Selisih: font capture Roboto SDK (Plus Jakarta Sans tidak ada di ZIP); tombol Lanjutkan tetap ditampilkan agar alur pendaftaran dapat diteruskan. Capture disimpan di `.dart_tool/fe25/render/` (diabaikan Git). | Baseline terkait: 7 lulus, 2 gagal pada test UI login/persetujuan. Sesudah: `flutter test test/widget_test.dart test/session_test.dart test/fe25_auth_screens_test.dart` lulus (11); `flutter analyze` file batch 1 lulus. | Batch 1 lulus. Lanjut batch 2 sesuai urutan panduan. |
| Batch 2 — beranda dan lahan | `lib/features/petani/presentation/pages/petani_pages.dart`, `land.dart`, `lib/features/shared/presentation/pages/feature_widgets.dart`, `test/land_test.dart`, `test/fe25_farmer_layout_test.dart`, `pubspec.yaml`/`pubspec.lock`; gunakan token kartu/input/tombol, susun aksi cepat agar responsif, tampilkan tanggal jadwal aktif yang memang tersedia, serta kelompokkan detail dan jadwal lahan. Validasi, rute, query dan penyimpanan Supabase tidak berubah. Perbaiki pembacaan list dinamis tanpa `firstOrNull` pada `dynamic`. | PTN-01, Beranda-Petani, PTN-02–04 dirender pada 390×844; PTN-02/03 juga diuji dan dirender pada 320×700/skala 125%, termasuk scroll, navigasi kembali dan CTA. Selisih: ringkasan beranda tidak menampilkan varietas, progres umur, estimasi panen atau ganti lahan karena query saat ini tidak memuat data itu; tidak di-hardcode. Detail tetap menampilkan koordinat yang tersedia. Roboto SDK menggantikan Plus Jakarta Sans yang tidak ada di ZIP. | Baseline `flutter test test/land_test.dart`: 2 lulus. Sesudah: `flutter test test/land_test.dart test/fe25_farmer_layout_test.dart` lulus (4); `flutter analyze` lima file batch 2 lulus. Mock Supabase memakai data sintetis; `http` ditambahkan sebagai dev dependency untuk transport test. | Batch 2 lulus. Lanjut batch 3 (PTN-05–09, PTN-08A). |