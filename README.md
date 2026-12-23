# Until Then — Patch Bahasa Indonesia (fan translation)

**Versi 0.6** · untuk build Steam `23785927`

> **🇬🇧 In English —** This repository holds a free, unofficial **Indonesian
> translation patch** for the game *Until Then* by Polychroma Games. It contains
> the Indonesian text and one small loader script; **no game code, art or audio is
> included**, your game files are never modified, and you need to own the game on Steam for the patch to do anything. Not affiliated with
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

Tidak ada program yang perlu dijalankan. Cukup taruh filenya di folder game.

1. **Tutup game Until Then** kalau sedang terbuka.
2. Buka bagian **[Releases](https://github.com/bohanyt/until-then-id-bohan/releases/latest)**,
   lalu unduh `UntilThen-Bahasa-Indonesia-v0.6.zip`.
3. Di Steam: klik kanan **Until Then** → *Manage* → *Browse local files*.
   Folder game-nya terbuka.
4. Ekstrak isi ZIP ke folder itu. Hasilnya, `override.cfg` dan folder
   `lokalisasi-bohan` ada di sebelah `UntilThen.exe`.
5. Buka game dari Steam seperti biasa, lalu pilih **Settings → Language →
   Bahasa Indonesia (lokalisasi by Bohan)**. Game mulai ulang sendiri.

Pilihan bahasa ada di menu utama, bukan di menu pause. Di game yang baru pertama
kali dibuka, layar Settings muncul sendiri sebelum mulai.

**Sudah memasang v0.5 atau v0.5.1?** Langkahnya sama, langsung taruh saja.

### Pilihannya tidak muncul?

Biasanya karena filenya masuk satu folder terlalu dalam. Pastikan `override.cfg`
benar-benar di sebelah `UntilThen.exe`, bukan di dalam folder hasil ekstrak.
Kalau masih tidak muncul, laporkan di
**[Issues](https://github.com/bohanyt/until-then-id-bohan/issues)**.

---

## Lihat teks Inggrisnya sebentar

Tahan **F9**, atau **tombol samping mouse yang belakang**: teks di layar berubah
jadi Inggris. Lepas, dan kembali ke Indonesia. Berlaku untuk dialog, narasi, dan
chat cerita.

---

## Cara hapus

Kembalikan bahasanya di Settings, lalu hapus `override.cfg` dan folder
`lokalisasi-bohan`. File asli game tidak pernah diubah.

Kalau sebelumnya memasang v0.5 atau v0.5.1, file game-nya masih versi yang dipatch
waktu itu. Untuk mengembalikannya: Steam → klik kanan **Until Then** →
*Properties* → *Installed Files* → **Verify integrity of game files**.

## Cara update

Ekstrak ZIP versi baru ke tempat yang sama dan timpa yang lama.

Lokalisasi ini dibuat dan diuji untuk build Steam **23785927**. Kalau game-nya
update dan ada yang aneh, hapus dulu file di atas sampai ada versi baru.

---

## Isi paket ini

| Isi | Keterangan |
|---|---|
| `override.cfg` | File pengaturan yang dibaca sendiri oleh game-nya, isinya menunjuk ke skrip di bawah |
| `lokalisasi-bohan/LokalisasiBohan.gd` | Skrip kecil: memuat teks, menambah pilihan bahasa, dan tombol lihat Inggris. Bisa dibaca dengan Notepad |
| `lokalisasi-bohan/lokalisasi-bohan.pck` | Teks Indonesia: dialog, database dalam game (chat, medsos, email, berita), dan antarmuka |

Kode, gambar, dan suara game tidak ikut di sini. Teks Indonesianya memakai
susunan file yang sama dengan game-nya, dan beberapa bagian memang sama dengan
aslinya: nama orang, tag akun, dan sebagian gaya bahasa medsos.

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
