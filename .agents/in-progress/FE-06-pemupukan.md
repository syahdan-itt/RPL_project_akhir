# FE-06 Susun tahap pemupukan varietas

**Perangkat desa** — Saya ingin menentukan kapan dan berapa banyak pupuk yang digunakan pada setiap tahap.

| Informasi | Rincian |
|---|---|
| Layar | DSA-05, Jadwal Pemupukan |
| Kebutuhan | Tahap pemupukan |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3.2, §3.1.2, §6.2, diagram 14 |
| Dependensi integrasi Flutter | FE-05 |
| Usulan branch baru | `feat/fe-06-pemupukan` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/agricultural-guidelines |

## Kontrak data dan batas tugas

fertilization_stages pada versi acuan terpilih. Satu tahap memuat satu hari, jenis dan dosis.

## Kriteria penerimaan

- [ ] Sediakan nomor tahap positif dan unik, hari sejak tanam mulai 0, jenis pupuk serta dosis positif dalam kg/ha.
- [ ] Tampilkan kesalahan di dekat isian. Pertahankan masukan valid ketika tahap lain bermasalah.
- [ ] Ikat tahap ke versi yang benar. Jangan mengubah contoh rentang hari atau pengamatan warna daun menjadi jadwal otomatis.
- [ ] Masukkan nomor ganda, hari negatif dan dosis nol. Simpan contoh hari ke-7 dengan 50 kg/ha, lalu buka kembali.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
