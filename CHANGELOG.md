# Riwayat perubahan

## Rencana ke depan

Seluruh cerita sudah bisa dimainkan dalam bahasa Indonesia sejak v0.5. Yang
dikerjakan setelah ini adalah **penghalusan bab per bab**: mengganti bagian yang
masih terasa kaku dengan dialog yang lebih hidup, satu babak per rilis.

| Versi | Rencana isi |
|---|---|
| v0.6 | Penghalusan Bab 4 (mulai dari *Malam Natal Lain*) |
| v0.7 | Penghalusan Bab 5 |
| v0.8 | Penghalusan Bab 6–7 |
| v0.9 | Penghalusan Bab 8–10, epilog, dan DLC Sofia |
| v1.0 | Semua bab sudah dihaluskan, sisa teks antarmuka beres |

Rilis kecil di antaranya (v0.5.1 dan seterusnya) dipakai untuk perbaikan bug
atau salah ketik. **Cara update: unduh rilis terbaru, jalankan pemasangnya
lagi.** Tidak perlu menghapus versi lama, dan file asli game tetap aman.

## v0.5.1 — 7 Desember 2026

Perbaikan pemasang, plus pemasang baru. **Isi terjemahannya sama persis dengan v0.5**, jadi kalau
v0.5 sudah terpasang di game-mu, tidak perlu memasang ulang.

- **Perbaikan:** `PasangPatch.bat` v0.5 langsung tertutup tanpa memasang apa pun
  kalau Steam terinstal di lokasi standar (`C:\Program Files (x86)\Steam`).
  Maaf untuk yang sempat kena. Sekarang sudah jalan.
- Folder game dicari otomatis di semua library Steam, di drive mana pun. Tidak
  perlu lagi mengedit file `.bat`. Kalau tidak ketemu, pemasang menanyakan
  alamat foldernya.
- Pemasang memeriksa hasilnya dulu sebelum mengganti file game. Kalau hasilnya
  tidak sesuai (misalnya ekstrak ZIP kurang lengkap), file game tidak disentuh.
- Backup lebih aman: backup file asli tidak pernah ditimpa, penyalinan selalu
  lewat file sementara (jadi tidak ada backup atau file game setengah jadi kalau
  prosesnya terputus), dan "kembalikan versi asli" menolak memakai backup lama
  kalau game-nya sudah update dari Steam.
- `KembalikanAsli.bat` ikut mencari folder game otomatis.
- **Baru:** pemasang berjendela `PemasangUntilThenID.exe`. Klik dua kali, klik
  **Pasang Bahasa Indonesia**, selesai. Ada juga tombol untuk kembali ke versi
  asli, pemeriksaan ruang disk, dan penunjuk kemajuan. Dua file `.bat` tetap ada
  sebagai cadangan.

## v0.5 — 17 Agustus 2026

Rilis publik pertama dalam bentuk patch yang bisa dipasang sendiri.

**Cakupan terjemahan**
- Seluruh cerita utama **Bab 1–10**, jalur epilog (`lo/`), dan DLC Sofia (`rdvt/`).
  (v0.4 baru mencakup Bab 1–3 penuh dan Bab 4 sebagian.)
- Teks antarmuka: **645 dari 692** string. Sisanya masih tampil dalam bahasa Inggris.
- Puisi pembuka, kartu disclaimer, dan layar peringatan konten sudah diterjemahkan.
  Layar peringatan krisis juga diberi nomor bantuan Indonesia (SEJIWA 119 ext 8,
  SAPA 129).

**Perbaikan teknis**
- Memperbaiki **502 penunjuk teks dan 125 byte** yang rusak di 82 file cerita.
  Kerusakan ini membuat perintah engine salah baca, sehingga karakter bisa
  menghilang, kamera meleset, atau adegan hujan crash. Terjemahannya sendiri
  tidak berubah sama sekali saat perbaikan ini.
- Seluruh 1206 file cerita diverifikasi ulang dengan pembanding tujuh bahasa resmi.

**Tambahan**
- Kartu splash penggemar saat game dibuka. Logo Polychroma dan FMOD tetap
  ditampilkan, hanya disusun ulang atas-bawah.
- Nama bahasa di menu Settings: "Bahasa Indonesia — lokalisasi by Bohan".
- Pemasang otomatis (`PasangPatch.bat`) dan pengembali versi asli
  (`KembalikanAsli.bat`).

**Yang belum selesai**
- Adegan **Malam Natal Lain (4/3a)** masih dalam tahap penghalusan dialog.
- Satu file pendek di epilog (`lo/11/Ripples`) masih bahasa Inggris.
- 47 string antarmuka belum terpetakan, jadi masih bahasa Inggris.

## v0.4 dan sebelumnya

Paket terjemahan pribadi, belum didistribusikan sebagai patch. Mencakup Bab 1–3
lengkap dan sebagian Bab 4.
