# FE-18 Pantau lahan mitra sesuai cakupan

**Pemilik lahan** — Saya ingin membaca hanya informasi lahan yang telah dibagikan oleh petani.

| Informasi | Rincian |
|---|---|
| Layar | Pemantauan lahan mitra |
| Kebutuhan | REQ-D-02 / UC-02 |
| Prioritas G2 v2 | Must |
| Rujukan | §2.3, §3.2, §5.3, diagram 11 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-18-pemilik` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

RPC partner_lands(). Gunakan proyeksi server dengan izin uji yang telah disiapkan.

## Kriteria penerimaan

- [ ] Tampilkan label lahan dan kecamatan yang dikembalikan. Lokasi, luas, jadwal dan estimasi mengikuti izin masing-masing.
- [ ] Jangan tampilkan jurnal, hasil aktual, aksi edit atau persetujuan sewa. Bedakan kategori tanpa izin dari nilai nol.
- [ ] Segarkan tampilan ketika izin berubah atau ditarik dan kosongkan detail yang sudah tidak dapat diakses.
- [ ] Bagikan Blok A tanpa jadwal. Pastikan A muncul tanpa tanggal tanam, B tidak muncul dan setelah pencabutan A tidak bisa dibuka kembali.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
