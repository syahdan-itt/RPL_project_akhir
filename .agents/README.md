# Kanban Flutter AYOMACUL

Tim Anggrek, A11.43UG2. Acuan 28 Desember 2026. Kanban ini memecah kebutuhan bisnis G2 v2 menjadi 24 kartu Flutter. ID FE khusus frontend dan terpisah dari nomor K pada Kanban lintas tim.

## Persiapan repo

1. Ekstrak folder `.agents/` ke root repo Git. Jika sudah ada folder tersebut, gabungkan isinya secara selektif agar aturan lama tetap utuh. Pastikan `.agents/` ikut dilacak Git. Periksa `git check-ignore -v .agents/README.md` bila berkas tidak terlihat.
2. Ketua tim memasukkan paket ini satu kali melalui branch dokumentasi, misalnya `chore/kanban-flutter`, dan PR ke branch integrasi. Tinjau isi yang di-stage sebelum commit. Jangan push langsung ke branch bersama. Setelah PR awal digabung, collaborator bekerja dari dasar yang sama.
3. Tetapkan satu kartu per PR. Jalankan [prompt collaborator](PROMPT.md) dari root repo dengan ID yang benar. File di dalam folder ini tidak otomatis dibaca semua agent. Jika dibutuhkan, tambahkan kalimat ini ke aturan repo yang sudah ada tanpa mengganti isinya.

> Untuk tugas Flutter FE-xx yang ditugaskan, baca .agents/README.md dan .agents/PROMPT.md. Gunakan ID aktual di semua langkah. Jalankan publikasi hanya bila pengguna mengizinkan push serta PR untuk kartu tersebut. Dilarang push langsung ke branch bersama atau merge otomatis.

## Sumber status

| Lokasi | Arti | Tindakan |
|---|---|---|
| `not-started/` | Belum diklaim atau perlu pengecekan awal | Cari ID di PR terbuka sebelum mengambil tugas. |
| `in-progress/` | Sedang dikerjakan atau terhambat | PIC dan branch terisi. Buka Draft PR dan tulis hambatan di kartu. |
| `done/` | Kriteria lulus dengan bukti di branch tugas | Minta review pada PR yang sama. Di branch integrasi, kartu selesai baru terlihat setelah merge. |

Satu berkas hanya boleh ada di satu folder. Pindahkan dengan `git mv` dan pertahankan nama. Dua berkas `.gitkeep` menjaga direktori kosong tetap ada saat clone. Jangan menulis status kedua di tabel indeks ini.

Semua kartu dimulai di `not-started/` karena laporan mencatat uji SQL dan rancangan layar, sedangkan checkout aplikasi tidak tersedia saat penyusunan. Saat pertama dipakai, periksa kode dan bukti yang sudah ada. Jangan ulangi fitur yang sudah memenuhi kriteria. Jika seluruh implementasi sudah ada dan hanya bukti yang berubah, tulis `Implementasi terverifikasi SHA PATH.dart` dalam kartu dengan SHA commit asli dan path Dart yang telah diperiksa.

**Koordinasi antarbranch.** Perubahan folder di branch kerja tidak langsung muncul di branch integrasi. Cari judul `[FE-xx]` di daftar PR terbuka untuk melihat klaim aktif. Bila ada dua klaim serentak, koordinasikan dengan ketua sebelum melanjutkan. Klaim lewat PR tidak mengunci kartu secara atomik.

## Urutan kerja yang diusulkan

- Mulai dengan FE-01 untuk sesi dan akses empat peran. Sambil menunggu, anggota lain dapat menyusun widget atau pengujian terisolasi memakai data sintetis.
- Setelah sesi tersedia, bagi pekerjaan akun dan lahan, pedoman desa, tampilan penerima, serta privasi. Dependensi dalam kartu mengatur kebutuhan saat integrasi. UI penerima dapat diuji dengan izin yang sudah disiapkan.
- Jalur demo petani dimulai dari FE-03, FE-07, FE-08 dan FE-09. Lanjutkan ke FE-10, jurnal, perubahan tanggal, pembatalan atau panen. Uji pembatalan dan panen pada dua siklus berbeda.

## Indeks kartu

Kode Must dan Should mengikuti §1.3. Tanda — berarti dokumen tidak menetapkan prioritas. Nomor dependensi merujuk ke ID FE. Posisi berkas dapat berubah, jadi cari berdasarkan ID yang tetap.

| ID | Kebutuhan pengguna | Aktor | Prioritas | Dependensi FE |
|---|---|---|---|---|
| FE-01 | Masuk dan buka beranda sesuai peran | Semua pengguna | — | — |
| FE-02 | Daftar sebagai petani dan beri persetujuan | Calon petani | Must | 01 |
| FE-03 | Tambah, pilih dan perbarui lahan | Petani | — | 01 |
| FE-04 | Kelola pedoman Katam per kecamatan | Perangkat desa | — | 01 |
| FE-05 | Atur umur dan versi acuan varietas | Perangkat desa | — | 01 |
| FE-06 | Susun tahap pemupukan varietas | Perangkat desa | — | 05 |
| FE-07 | Pilih lahan, acuan dan tanggal tanam | Petani | — | 03 |
| FE-08 | Tinjau estimasi panen dan kebutuhan pupuk | Petani | — | 07 |
| FE-09 | Simpan draf dan konfirmasi jadwal | Petani | — | 08 |
| FE-10 | Baca jadwal, estimasi dan riwayat | Petani | Should | 03 |
| FE-11 | Pilih kegiatan jurnal per lahan | Petani | Must | 10 |
| FE-12 | Simpan catatan dan status kegiatan | Petani | Must | 11 |
| FE-13 | Tinjau dan konfirmasi perubahan tanggal | Petani | Must | 08, 10 |
| FE-14 | Batalkan jadwal dengan alasan | Petani | — | 10 |
| FE-15 | Catat tanggal panen aktual | Petani | — | 10 |
| FE-16 | Pilih penerima dan berikan izin baca | Petani | Must | 03 |
| FE-17 | Ubah dan cabut izin satu penerima | Petani | Must | 16 |
| FE-18 | Pantau lahan mitra sesuai cakupan | Pemilik lahan | Must | 01 |
| FE-19 | Baca estimasi panen yang dibagikan | Tengkulak | Should | 01 |
| FE-20 | Lihat rekap estimasi wilayah | Perangkat desa | Should | 01 |
| FE-21 | Tarik persetujuan penggunaan data | Pemilik akun | Must | 01 |
| FE-22 | Ajukan penghapusan akun secara terpisah | Pemilik akun | — | 01 |
| FE-23 | Baca notifikasi dan buka kegiatan terkait | Petani | — | 01 |
| FE-24 | Perbarui tampilan ketika data atau izin berubah | Pengguna aktif | — | 01, 23 |

## Aturan implementasi dan pengujian

- Pertahankan pola kode, navigasi dan desain Flutter yang sudah ada. Gunakan Supabase Auth, PostgREST dan RPC sesuai kontrak. Jangan memakai kunci service_role di aplikasi. Pembatasan tampilan tetap memerlukan otorisasi server.
- Bedakan keadaan memuat, kosong, gagal dan sukses. Cegah simpan ganda. Pastikan label dapat dibaca, pesan validasi spesifik dan tombol utama tetap dapat dijangkau pada layar kecil.
- Sewa, pembayaran, persetujuan sewa dan jual beli hasil panen berada di luar G2 v2. Berbagi izin tidak mengubah pengelola lahan.
- Untuk tindakan lintas tabel, kirim permintaan ke layanan yang disepakati. Saat kontrak belum tersedia, catat hambatan pada kartu dan Draft PR. Jangan membuat endpoint rekaan atau menyimpulkan integrasi dari widget test saja.
- Catat pengujian aktual dan bukti yang disamarkan dalam kartu. Untuk kelulusan, gunakan analisis statis, tes Flutter dan bukti integrasi sesuai kriteria. Reviewer memeriksa diff dan CI sebelum merge.

## Cara kerja publikasi

Butuh repo GitHub yang sama dengan origin, izin push branch tugas, Git, Python 3.9+ dan GitHub CLI yang sudah masuk lewat `gh auth login`. Gunakan akun masing-masing. Untuk Windows, gunakan `py -3` jika `python3` tidak dikenali. Pastikan Git dapat mengakses origin. Gunakan Flutter SDK yang ditetapkan proyek.

Nama `dev-fe` adalah usulan branch integrasi. Jika tim memakai nama lain, ubah nilai base pada prompt dan kedua perintah. Script mendukung origin github.com satu repo melalui HTTPS atau SSH. Fork dan repo lintas akun dengan remote berbeda memerlukan penyesuaian alur. Nama branch aktif harus persis sama dengan kolom kartu. Gunakan format `| PIC GitHub | @username |` dan `| Branch aktif | feat/fe-01-sesi |`.

Contoh setelah commit, ganti OWNER/REPO dengan nama sebenarnya.

```bash
python3 .agents/pr.py FE-01 --repo OWNER/REPO --base dev-fe --check
python3 .agents/pr.py FE-01 --repo OWNER/REPO --base dev-fe
```

Opsi `--check` membaca GitHub dan memperbarui referensi lokal melalui fetch tanpa push atau perubahan PR. Perintah kedua mendorong branch aktif secara eksplisit dan membuat atau memperbarui Draft PR. Sesudah semua pemeriksaan lulus dan perpindahan ke done sudah dikomit, jalankan perintah berikut.

```bash
python3 .agents/pr.py FE-01 --repo OWNER/REPO --base dev-fe --ready
```

Script memeriksa branch, origin, kartu dan PR. Agent yang menjalankan tes, menilai bukti, membuat commit dan memanggil script. Script tidak berjalan di latar belakang, tidak melakukan merge dan tidak menjamin hasil CI. Bila PR gagal dibuat setelah push, cek daftar PR dan jalankan ulang perintah yang sama. Jangan paksa push.

Untuk melindungi repo dari push manual di luar script, pengelola dapat menerapkan aturan GitHub yang mewajibkan PR dan review pada branch utama serta integrasi. Paket ini tidak mengubah pengaturan GitHub.

## Rujukan

- `RPL20251_A11.43UG2_Anggrek_G2_v2.docx`, terutama §1.3, §2.3, §3.1–3.3, Bab IV, §5.2–5.3 dan §6.1.
- `RPL20251_A11.43UG2_Anggrek_G2_v2_diagram.zip`, diagram Mermaid 01–20 dan `ERD/AYOMACUL-G2-v2.dbml`.

Pembagian kartu, branch, urutan integrasi dan metode PR adalah usulan kerja tim. Nama layar tanpa kode merupakan deskripsi fungsi. Kartu tidak menambah ID layar fiktif.
