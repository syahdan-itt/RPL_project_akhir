# FE-12 Simpan catatan dan status kegiatan

**Petani** — Saya ingin mencatat kegiatan yang benar-benar sudah dilakukan atau ditunda.

| Informasi | Rincian |
|---|---|
| Layar | PTN-11 |
| Kebutuhan | REQ-F-01 / UC-08 |
| Prioritas G2 v2 | Must |
| Rujukan | §4.1.2, §5.3, diagram 07 dan 20 |
| Dependensi integrasi Flutter | FE-11 |
| Usulan branch baru | `feat/fe-12-isi-jurnal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/daily-journal |

## Kontrak data dan batas tugas

PostgREST PATCH activities. Periksa jumlah baris yang benar-benar berubah.

## Kriteria penerimaan

- [ ] Petakan Belum ke not_started, Selesai ke done dan Ditunda ke postponed. Sertakan journal_note.
- [ ] Minta konfirmasi untuk Selesai. Isi completed_at hanya untuk done dan kosongkan untuk status lain.
- [ ] Hanya respons satu baris target yang boleh ditampilkan sebagai sukses. Jika ditolak atau nol baris, simpan isian di layar dan tawarkan coba lagi.
- [ ] Uji batal konfirmasi, done ke postponed, catatan kosong dan PATCH nol baris. Periksa waktu selesai dan pesan yang tampil.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
