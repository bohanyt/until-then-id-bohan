# Until Then — Patch Bahasa Indonesia (fan translation)

**Versi 0.5** · untuk build Steam `23785927`

> **🇬🇧 In English —** This repository holds a free, unofficial **Indonesian
> translation patch** for the game *Until Then* by Polychroma Games. It contains
> only translation files and an installer; **no game files are included**, and you
> need to own the game on Steam for the patch to do anything. Not affiliated with
> Polychroma Games or Maximum Entertainment. The installation guide below is in
> Indonesian, since that's who the patch is for.
>
> **Developers / Polychroma:** while translating I found several bugs that affect
> the vanilla game and all seven official localizations — including engine
> commands (`$ flip_h`, `$ F`) that exist in the English scripts but are missing
> from every localized one. Details, repro steps and screenshots are in
> **[FOR-DEVELOPERS.md](FOR-DEVELOPERS.md)**. If you'd rather this patch didn't
> exist, tell me and I'll take it down.

Terjemahan Bahasa Indonesia tidak resmi untuk game **Until Then**, dibuat oleh
seorang fans. Gratis, dan akan selalu gratis.

> **Kamu butuh game aslinya.** Patch ini **tidak berisi game-nya**. Beli Until Then
> di Steam dulu, baru pasang patch ini. Kalau kamu belum punya gamenya, patch ini
> tidak ada gunanya.

Dibuat oleh **Bohan** — [youtube.com/@bohanyt](https://youtube.com/@bohanyt)

---

## Cara pasang (Windows)

Ikuti pelan-pelan, tidak perlu paham komputer.

1. **Tutup game Until Then** kalau sedang terbuka. Pastikan benar-benar keluar,
   bukan cuma diminimalkan.
2. Unduh patch-nya. Lihat bagian **Releases** di sisi kanan halaman ini, klik
   rilis paling atas, lalu unduh file `UntilThen-Bahasa-Indonesia-v0.5.zip`.
   Itu versi yang sudah diuji.
   *(Tombol hijau **Code → Download ZIP** juga bisa, tapi itu mengambil versi
   yang sedang dikerjakan, jadi utamakan Releases.)*
3. **Ekstrak ZIP-nya** ke folder mana saja, misalnya Desktop.
   Klik kanan file ZIP → *Extract All* → *Extract*.
   ⚠️ Jangan dijalankan langsung dari dalam ZIP, harus diekstrak dulu.
4. Buka foldernya, lalu **klik dua kali `PasangPatch.bat`**.
5. Kalau muncul layar biru bertuliskan *"Windows protected your PC"*,
   klik **More info** → **Run anyway**. Itu muncul karena file `.bat` bukan
   aplikasi bersertifikat, bukan karena virus. (Isinya bisa kamu baca sendiri
   pakai Notepad — cuma perintah salin file biasa.)
6. Tunggu sampai muncul tulisan **SELESAI**. Prosesnya menyalin file besar
   (sekitar 3.5 GB), jadi wajar kalau butuh 2–5 menit.
7. Buka game → **Settings** → **Language** → pilih **Bahasa Indonesia**.

Selesai. Selamat main!

### Kalau muncul pesan error dan kamu bingung

Salin semua tulisan yang muncul di layar hitam itu, lalu tanyakan ke AI chatbot
mana pun dengan kalimat seperti ini:

> Aku mau pasang patch bahasa Indonesia untuk game Until Then di Steam, tapi
> muncul pesan ini: *(tempel pesannya di sini)*. Tolong bantu aku langkah demi
> langkah, aku awam soal komputer.

Atau laporkan lewat tab
**[Issues](https://github.com/bohanyt/until-then-id-bohan/issues)**, sertakan
pesan errornya.

### Game-ku tidak terinstal di drive C

Buka Steam → klik kanan **Until Then** → *Manage* → *Browse local files*.
Salin alamat folder yang terbuka. Lalu klik kanan `PasangPatch.bat` →
*Show more options* → *Edit* (atau buka pakai Notepad), ganti alamat di baris
`GAMEDIR` dengan alamat tadi, simpan, lalu jalankan lagi.

---

## Cara balikin ke English / uninstall

Klik dua kali **`KembalikanAsli.bat`**.

Cara lain yang selalu berhasil: di Steam klik kanan **Until Then** →
*Properties* → *Installed Files* → **Verify integrity of game files**.

Saat memasang, file asli game otomatis dibackup jadi
`UntilThen-ASLI-backup.pck` di folder game, jadi versi English-mu tidak hilang.

---

## Cara update ke versi patch berikutnya

Terjemahan ini masih terus diperbaiki bab per bab (lihat
[CHANGELOG.md](CHANGELOG.md)). Kalau ada versi baru:

1. Unduh ZIP rilis terbaru dari bagian **Releases**.
2. Ekstrak, lalu jalankan `PasangPatch.bat` seperti biasa.

Tidak perlu menghapus versi lama dan tidak perlu Verify di Steam. Pemasang sudah
tahu bedanya file game asli dan file yang sudah dipatch, jadi backup aslimu tidak
akan tertimpa versi patch. Versi yang sedang terpasang bisa dilihat di file
`patch-info-bohan.txt` di dalam folder game.

## Kalau game-nya update dari Steam

Update dari Steam akan menimpa terjemahannya. Tinggal jalankan
`PasangPatch.bat` lagi. Kalau setelah update patch-nya bikin error, jalankan
`KembalikanAsli.bat` dulu dan tunggu patch versi baru.

Patch ini dibuat dan diuji untuk build Steam **23785927**.

---

## Isi paket ini

| Isi | Keterangan |
|---|---|
| `overlay/` | File terjemahan: dialog, teks antarmuka, dan skrip kecil supaya bahasa Indonesia muncul di daftar bahasa |
| `tools/` | [GodotPCKExplorer](https://github.com/DmitriySalnikov/GodotPCKExplorer) oleh Dmitriy Salnikov (lisensi MIT), dipakai untuk menggabungkan terjemahan ke file game **milikmu sendiri** |
| `PasangPatch.bat` | Pemasang otomatis |
| `KembalikanAsli.bat` | Pengembali versi asli |

Tidak ada satu pun file game asli di dalam paket ini. Patch bekerja dengan
menggabungkan file terjemahan ke file game yang **sudah ada di komputermu**.

---

## Catatan hukum & etika

- Ini karya penggemar, **tidak resmi** dan **tidak berafiliasi** dengan
  Polychroma Games maupun Maximum Entertainment.
- Until Then, seluruh cerita, karakter, dan asetnya adalah milik pemegang haknya.
- Patch ini **gratis** dan tidak boleh diperjualbelikan, dijadikan konten
  berbayar, atau dipaketkan bersama salinan gamenya.
- Kalau pemegang hak meminta patch ini diturunkan, patch ini akan diturunkan.
- Dukung developernya: beli gamenya, dan mainkan versi aslinya juga kalau bisa.

## Terima kasih

Untuk Polychroma Games, yang bikin game ini. Saya sedalam ini mengoprek filenya
cuma karena ingin teman-teman saya yang tidak baca bahasa Inggris bisa ikut
merasakannya.
