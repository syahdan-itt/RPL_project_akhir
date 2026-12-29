# FE-16 Pilih penerima dan berikan izin baca

**Petani** — Saya ingin memilih siapa yang bisa melihat kategori data tertentu pada satu lahan.

| Informasi | Rincian |
|---|---|
| Layar | PTN-13A, Beri Akses |
| Kebutuhan | REQ-D-02 / UC-02 |
| Prioritas G2 v2 | Must |
| Rujukan | §2.3, §4.1.3, §6.1, diagram 08 dan 11 |
| Dependensi integrasi Flutter | FE-03 |
| Usulan branch baru | `feat/fe-16-beri-akses` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

Pencarian penerima terbatas masih dirancang. Izin menggunakan access_permissions. Jangan unduh semua profil untuk pencarian lokal.

## Kriteria penerimaan

- [ ] Pilih lahan dan peran lalu cari penerima melalui email atau nomor HP sesuai desain. Tangani tidak ditemukan. Hapus pilihan lama ketika peran berganti.
- [ ] Pemilik boleh mendapat informasi lahan, jadwal atau estimasi. Tengkulak dan desa hanya boleh mendapat estimasi sesuai batas peran. Wajib ada kategori yang sah.
- [ ] Tampilkan ringkasan sebelum simpan. Satu pasangan lahan dan penerima memiliki satu izin. Jangan mengaktifkan akses sebelum server menyetujuinya.
- [ ] Uji perubahan peran pemilik ke tengkulak setelah memilih jadwal. Pastikan jadwal tidak terkirim dan pilihan kosong tidak dapat disimpan.

## Bukti pengerjaan

- `grant_access_page.dart` dan `FeatureRepository`: lahan server, RPC pencarian terbatas, pilihan penerima, mask kategori per role, ringkasan konfirmasi, insert/update pasangan unik dan penanganan gagal.
- Pergantian lahan/peran menghapus penerima, kategori, dan hasil pencarian lama; nomor generasi mengabaikan respons terlambat.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 31 test lulus, termasuk tiga test FE-16 untuk mask role, reset pilihan, hasil pencarian terlambat, dan gagal simpan.
- Uji widget terisolasi; verifikasi SDK/perangkat nyata dicatat terpisah pada pemeriksaan akhir. Belum dinyatakan selesai penuh.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
