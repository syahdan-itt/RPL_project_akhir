# FE-21 Tarik persetujuan penggunaan data

**Pemilik akun** — Saya ingin menghentikan penggunaan data berbasis persetujuan sambil mempertahankan akun.

| Informasi | Rincian |
|---|---|
| Layar | SHR-03A |
| Kebutuhan | REQ-D-01 / UC-01 |
| Prioritas G2 v2 | Must |
| Rujukan | §3.2, §4.1.3, §5.3, diagram 08 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-21-tarik-persetujuan` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

RPC withdraw_consent(). Penarikan pada SQL sudah diuji, alur Flutter perlu dibuktikan.

## Kriteria penerimaan

- [ ] Jelaskan bahwa seluruh izin masuk dan keluar dicabut serta akun tetap ada. Minta konfirmasi terpisah dari hapus akun.
- [ ] Saat sukses, hentikan pemrosesan terkait dan bersihkan data yang tidak lagi diizinkan dari tampilan, cache dan langganan.
- [ ] Saat gagal, tampilkan status yang terkonfirmasi dan langkah coba lagi. Jangan mengubah satu izin saja.
- [ ] Batalkan dialog lalu konfirmasi. Pastikan akses penerima dicabut setelah muat ulang dan akun pengguna masih ada.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
