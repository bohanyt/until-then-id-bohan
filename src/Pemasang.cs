// Until Then - Pemasang Patch Bahasa Indonesia (versi .exe dari PasangPatch.bat / KembalikanAsli.bat)
//
// Dibangun dengan kompiler C# bawaan Windows (.NET Framework 4), lihat src/build.cmd. Karena itu
// sintaksnya sengaja C# 5: tanpa $"...", tanpa ?., tanpa nameof.
//
// Program ini TIDAK berisi file game maupun file terjemahan. Ia membaca VERSION.txt, overlay/ dan tools/
// yang ada di sebelahnya, lalu menggabungkan overlay ke UntilThen.pck milik pemain dengan GodotPCKExplorer.
// Program ini tidak mengirim data apa pun ke jaringan.
//
// Mode tanpa jendela (untuk pengujian):
//   PemasangUntilThenID.exe --auto cari       [--folder DIR | --steam-root DIR] [--log FILE]
//   PemasangUntilThenID.exe --auto pasang     --folder DIR [--terima-ukuran-lain] [--log FILE]
//   PemasangUntilThenID.exe --auto kembalikan --folder DIR [--log FILE]
// Kode keluar: 0 berhasil, 1 gagal, 2 folder game tidak ketemu, 3 butuh persetujuan (ukuran file tidak dikenal).

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Until Then - Pemasang Patch Bahasa Indonesia")]
[assembly: AssemblyDescription("Pemasang terjemahan Indonesia tidak resmi untuk Until Then")]
[assembly: AssemblyProduct("Until Then - Patch Bahasa Indonesia")]
[assembly: AssemblyCompany("Bohan")]
[assembly: AssemblyCopyright("Bohan")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace UntilThenId
{
    static class Teks
    {
        public const string Sumber = "https://github.com/bohanyt/until-then-id-bohan";
        public const string NamaPck = "UntilThen.pck";
        public const string NamaBackup = "UntilThen-ASLI-backup.pck";
        public const string NamaBackupLama = "UntilThen-ASLI-backup-lama.pck";
        public const string NamaManifes = "appmanifest_1574820.acf";
        public const string NamaBaru = "UntilThen-baru.pck";
        public const string NamaInfo = "patch-info-bohan.txt";
        public const string VersiPck = "2.4.1.4";
        public const string BuildSteam = "23785927";
        public const string VerifySteam =
            "klik kanan Until Then di Steam - Properties - Installed Files - \"Verify integrity of game files\"";
    }

    /// <summary>Isi paket di sebelah file .exe ini.</summary>
    static class Paket
    {
        public static string Folder;
        public static string Versi = "?";
        public static long UkuranHasil;
        public static long UkuranAsli;
        public static string Build = Teks.BuildSteam;
        public static string Alat;
        public static string Dll;
        public static string Overlay;

        /// <summary>Mengisi semua field. Mengembalikan pesan kesalahan, atau null kalau paket lengkap.</summary>
        public static string Muat()
        {
            Folder = Path.GetFullPath(AppDomain.CurrentDomain.BaseDirectory);
            if (Folder.Length > 3) Folder = Folder.TrimEnd('\\', '/'); // "E:\" dibiarkan utuh
            Alat = Path.Combine(Folder, "tools", "GodotPCKExplorer.Console.exe");
            Dll = Path.Combine(Folder, "tools", "mbedTLS", "win_x64", "mbedTLS_AES.dll");
            Overlay = Path.Combine(Folder, "overlay");
            string berkasVersi = Path.Combine(Folder, "VERSION.txt");

            string ekstrak = "Ekstrak SEMUA isi ZIP dulu ke satu folder, lalu jalankan pemasang dari folder itu "
                + "(jangan dari dalam ZIP).";
            if (!File.Exists(berkasVersi)) return "File VERSION.txt tidak ketemu di sebelah pemasang. " + ekstrak;
            foreach (string baris in File.ReadAllLines(berkasVersi))
            {
                int sama = baris.IndexOf('=');
                if (sama <= 0) continue;
                string kunci = baris.Substring(0, sama).Trim();
                string nilai = baris.Substring(sama + 1).Trim();
                if (kunci == "versi") Versi = nilai;
                else if (kunci == "ukuran_pck_hasil_patch") long.TryParse(nilai, out UkuranHasil);
                else if (kunci == "ukuran_pck_asli") long.TryParse(nilai, out UkuranAsli);
                else if (kunci == "untuk_build_steam" && nilai.Length > 0) Build = nilai;
            }
            if (UkuranHasil <= 0 || UkuranAsli <= 0)
                return "File VERSION.txt tidak lengkap (ukuran_pck_hasil_patch / ukuran_pck_asli). Unduh ulang paketnya.";
            if (!File.Exists(Alat)) return "Folder \"tools\" tidak ketemu di sebelah pemasang. " + ekstrak;
            if (!File.Exists(Dll)) return "File tools\\mbedTLS\\win_x64\\mbedTLS_AES.dll tidak ketemu. " + ekstrak;
            if (!File.Exists(Path.Combine(Overlay, "Constants.gd")))
                return "Folder \"overlay\" tidak ketemu atau tidak lengkap. " + ekstrak;
            return null;
        }
    }

    /// <summary>Pencarian folder game. Folder game = folder yang berisi UntilThen.pck.</summary>
    static class Pencari
    {
        static readonly Regex BarisVdf = new Regex("^\\s*\"(?:path|\\d+)\"\\s+\"([^\"]+)\"", RegexOptions.IgnoreCase);

        /// <summary>Menerima alamat folder game, atau alamat sebuah file di dalamnya. Null kalau bukan folder game.</summary>
        public static string Periksa(string alamat)
        {
            if (alamat == null) return null;
            alamat = alamat.Trim().Trim('"').Trim();
            if (alamat.Length == 0) return null;
            try
            {
                if (File.Exists(alamat)) alamat = Path.GetDirectoryName(Path.GetFullPath(alamat));
                if (alamat == null || !Directory.Exists(alamat)) return null;
                alamat = Path.GetFullPath(alamat);
                if (alamat.Length > 3) alamat = alamat.TrimEnd('\\', '/');
                return File.Exists(Path.Combine(alamat, Teks.NamaPck)) ? alamat : null;
            }
            catch (Exception)
            {
                return null; // alamat tidak sah (karakter terlarang, terlalu panjang, drive tidak siap)
            }
        }

        /// <summary>Folder game di dalam satu instalasi Steam: library utamanya, lalu semua library yang terdaftar.</summary>
        public static string CariDiSteam(string akarSteam)
        {
            if (string.IsNullOrEmpty(akarSteam)) return null;
            akarSteam = akarSteam.Replace('/', '\\');
            if (akarSteam.Length > 3) akarSteam = akarSteam.TrimEnd('\\');
            try
            {
                if (!Directory.Exists(Path.Combine(akarSteam, "steamapps"))) return null;
            }
            catch (Exception)
            {
                return null;
            }
            string ketemu = Periksa(Path.Combine(akarSteam, "steamapps", "common", "Until Then"));
            if (ketemu != null) return ketemu;
            string[] daftar =
            {
                Path.Combine(akarSteam, "steamapps", "libraryfolders.vdf"),
                Path.Combine(akarSteam, "config", "libraryfolders.vdf"),
            };
            foreach (string vdf in daftar)
            {
                foreach (string lib in BacaVdf(vdf))
                {
                    ketemu = Periksa(Path.Combine(lib, "steamapps", "common", "Until Then"));
                    if (ketemu != null) return ketemu;
                }
            }
            return null;
        }

        /// <summary>Alamat library dari libraryfolders.vdf (bentuk baru: "path" "D:\\Lib"; bentuk lama: "1" "D:\\Lib").</summary>
        public static List<string> BacaVdf(string vdf)
        {
            List<string> hasil = new List<string>();
            try
            {
                if (!File.Exists(vdf)) return hasil;
                foreach (string baris in File.ReadAllLines(vdf))
                {
                    Match m = BarisVdf.Match(baris);
                    if (!m.Success) continue;
                    string nilai = m.Groups[1].Value.Replace("\\\\", "\\");
                    if (nilai.Length > 2 && nilai[1] == ':') hasil.Add(nilai);
                }
            }
            catch (Exception)
            {
                // file tidak terbaca: anggap tidak ada library tambahan
            }
            return hasil;
        }

        static string BacaRegistry(RegistryHive hive, RegistryView view, string kunci, string nama)
        {
            try
            {
                using (RegistryKey dasar = RegistryKey.OpenBaseKey(hive, view))
                using (RegistryKey k = dasar.OpenSubKey(kunci))
                {
                    return k == null ? null : k.GetValue(nama) as string;
                }
            }
            catch (Exception)
            {
                return null;
            }
        }

        /// <summary>Pencarian otomatis di komputer ini. Null kalau tidak ketemu.</summary>
        public static string CariOtomatis()
        {
            // 1. pemasang ditaruh di dalam folder game
            string ketemu = Periksa(AppDomain.CurrentDomain.BaseDirectory);
            if (ketemu != null) return ketemu;

            // 2. Steam menurut registry, lalu semua library-nya
            string[] akar =
            {
                BacaRegistry(RegistryHive.CurrentUser, RegistryView.Default, "Software\\Valve\\Steam", "SteamPath"),
                BacaRegistry(RegistryHive.LocalMachine, RegistryView.Registry32, "SOFTWARE\\Valve\\Steam", "InstallPath"),
                BacaRegistry(RegistryHive.LocalMachine, RegistryView.Registry64, "SOFTWARE\\Valve\\Steam", "InstallPath"),
            };
            foreach (string a in akar)
            {
                ketemu = CariDiSteam(a);
                if (ketemu != null) return ketemu;
            }

            // 3. tempat yang umum di semua drive
            string[] umum =
            {
                "Program Files (x86)\\Steam", "Program Files\\Steam", "Steam", "SteamLibrary",
                "Games\\Steam", "Games\\SteamLibrary", "Game\\Steam", "Game\\SteamLibrary",
            };
            try
            {
                foreach (DriveInfo d in DriveInfo.GetDrives())
                {
                    if (d.DriveType != DriveType.Fixed && d.DriveType != DriveType.Removable) continue;
                    if (!d.IsReady) continue;
                    foreach (string u in umum)
                    {
                        ketemu = CariDiSteam(Path.Combine(d.RootDirectory.FullName, u));
                        if (ketemu != null) return ketemu;
                    }
                }
            }
            catch (Exception)
            {
                // daftar drive tidak terbaca: lanjut tanpa langkah ini
            }
            return null;
        }
    }

    enum Keadaan { Asli, Terpasang, TidakDikenal }

    class InfoGame
    {
        public string Folder;
        public string Pck;
        public string Backup;
        public string Baru;
        public string Info;
        public long UkuranSekarang;
        public Keadaan Keadaan;
        public string VersiTercatat = "";
        public bool AdaBackup;
        public string BackupLama;
        /// <summary>-1 kalau tidak ada backup</summary>
        public long UkuranBackup = -1;
        /// <summary>true kalau Steam mencatat game ini masih di build yang didukung patch</summary>
        public bool BuildSama;

        static readonly Regex BarisBuild = new Regex("^\\s*\"buildid\"\\s+\"(\\d+)\"", RegexOptions.IgnoreCase);

        /// <summary>buildid dari steamapps\appmanifest_1574820.acf (dua tingkat di atas folder game), atau null.</summary>
        static string BacaBuild(string folder)
        {
            try
            {
                string steamapps = Path.GetDirectoryName(Path.GetDirectoryName(folder));
                if (steamapps == null) return null;
                string acf = Path.Combine(steamapps, Teks.NamaManifes);
                if (!File.Exists(acf)) return null;
                foreach (string baris in File.ReadAllLines(acf))
                {
                    Match m = BarisBuild.Match(baris);
                    if (m.Success) return m.Groups[1].Value;
                }
            }
            catch (Exception)
            {
                // manifes tidak terbaca: anggap build tidak diketahui
            }
            return null;
        }

        public static InfoGame Baca(string folder)
        {
            InfoGame g = new InfoGame();
            g.Folder = folder;
            g.Pck = Path.Combine(folder, Teks.NamaPck);
            g.Backup = Path.Combine(folder, Teks.NamaBackup);
            g.Baru = Path.Combine(folder, Teks.NamaBaru);
            g.Info = Path.Combine(folder, Teks.NamaInfo);
            g.UkuranSekarang = new FileInfo(g.Pck).Length;
            g.BackupLama = Path.Combine(folder, Teks.NamaBackupLama);
            g.AdaBackup = File.Exists(g.Backup);
            if (g.AdaBackup) g.UkuranBackup = new FileInfo(g.Backup).Length;
            g.BuildSama = BacaBuild(folder) == Paket.Build;
            long tercatat = -1;
            if (File.Exists(g.Info))
            {
                try
                {
                    foreach (string baris in File.ReadAllLines(g.Info))
                    {
                        int sama = baris.IndexOf('=');
                        if (sama <= 0) continue;
                        string kunci = baris.Substring(0, sama).Trim();
                        string nilai = baris.Substring(sama + 1).Trim();
                        if (kunci == "patched_size") long.TryParse(nilai, out tercatat);
                        else if (kunci == "version") g.VersiTercatat = nilai;
                    }
                }
                catch (Exception)
                {
                    tercatat = -1;
                }
            }
            if (g.UkuranSekarang == tercatat || g.UkuranSekarang == Paket.UkuranHasil) g.Keadaan = Keadaan.Terpasang;
            else if (g.UkuranSekarang == Paket.UkuranAsli) g.Keadaan = Keadaan.Asli;
            else g.Keadaan = Keadaan.TidakDikenal;
            if (g.Keadaan != Keadaan.Terpasang) g.VersiTercatat = "";
            return g;
        }

        public string Kalimat()
        {
            if (Keadaan == Keadaan.Terpasang)
                return "Terjemahan Indonesia sudah terpasang"
                    + (VersiTercatat.Length > 0 ? " (versi " + VersiTercatat + ")." : ".");
            if (Keadaan == Keadaan.Asli) return "File game asli, belum dipatch.";
            if (UkuranBackup == Paket.UkuranAsli && BuildSama)
                return "File game tidak dikenal (mungkin rusak atau dipatch versi lain). Backup file asli tersedia.";
            return "Ukuran file game tidak dikenal. Mungkin game baru update dari Steam.";
        }
    }

    class Hasil
    {
        public bool Berhasil;
        public bool ButuhPersetujuan;
        public string Pesan;

        public static Hasil Ok(string pesan) { Hasil h = new Hasil(); h.Berhasil = true; h.Pesan = pesan; return h; }
        public static Hasil Gagal(string pesan) { Hasil h = new Hasil(); h.Pesan = pesan; return h; }
        public static Hasil Tanya(string pesan) { Hasil h = new Hasil(); h.ButuhPersetujuan = true; h.Pesan = pesan; return h; }
    }

    /// <summary>Pekerjaan memasang dan mengembalikan. Tidak menyentuh jendela; laporan lewat Catat dan Maju.</summary>
    class Mesin
    {
        public Action<string> Catat = delegate { };
        /// <summary>persen 0-100, atau -1 untuk "sedang bekerja, lamanya tidak diketahui"</summary>
        public Action<int, string> Maju = delegate { };

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        static extern bool MoveFileEx(string lama, string baru, int bendera);
        const int GantiYangAda = 0x1;
        const int TulisTuntas = 0x8;
        const int BatasPakMenit = 45;

        static bool GameJalan()
        {
            try
            {
                Process[] p = Process.GetProcessesByName("UntilThen");
                bool ada = p.Length > 0;
                foreach (Process x in p) x.Dispose();
                return ada;
            }
            catch (Exception)
            {
                return false;
            }
        }

        static long RuangKosong(string folder)
        {
            try
            {
                return new DriveInfo(Path.GetPathRoot(Path.GetFullPath(folder))).AvailableFreeSpace;
            }
            catch (Exception)
            {
                return -1; // tidak bisa diukur (mis. alamat jaringan): lewati pemeriksaan
            }
        }

        static string Gb(long bita)
        {
            return (bita / 1073741824.0).ToString("0.0") + " GB";
        }

        void Salin(string dari, string ke, string langkah)
        {
            byte[] penyangga = new byte[4 << 20];
            using (FileStream masuk = new FileStream(dari, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 16,
                FileOptions.SequentialScan))
            using (FileStream keluar = new FileStream(ke, FileMode.Create, FileAccess.Write, FileShare.None, 1 << 16,
                FileOptions.SequentialScan))
            {
                long total = Math.Max(1, masuk.Length), selesai = 0;
                int n, terakhir = -1;
                while ((n = masuk.Read(penyangga, 0, penyangga.Length)) > 0)
                {
                    keluar.Write(penyangga, 0, n);
                    selesai += n;
                    int persen = (int)(selesai * 100 / total);
                    if (persen != terakhir) { terakhir = persen; Maju(persen, langkah); }
                }
                keluar.Flush(true);
            }
        }

        static void Hapus(string berkas)
        {
            try { if (File.Exists(berkas)) File.Delete(berkas); }
            catch (Exception) { }
        }

        static void Ganti(string dari, string ke)
        {
            if (!MoveFileEx(dari, ke, GantiYangAda | TulisTuntas))
                throw new IOException("Windows menolak mengganti file (kode " + Marshal.GetLastWin32Error() + ").");
        }

        /// <summary>Menjalankan GodotPCKExplorer. Mengembalikan null kalau berhasil, atau keterangan kegagalan.</summary>
        string Pak(string dasar, string hasil)
        {
            ProcessStartInfo psi = new ProcessStartInfo();
            psi.FileName = Paket.Alat;
            psi.Arguments = "-pc \"" + dasar + "\" \"" + Paket.Overlay + "\" \"" + hasil + "\" " + Teks.VersiPck;
            psi.WorkingDirectory = Path.GetDirectoryName(Paket.Alat);
            psi.UseShellExecute = false;
            psi.CreateNoWindow = true;
            psi.RedirectStandardOutput = true;
            psi.RedirectStandardError = true;
            psi.RedirectStandardInput = true;
            Queue<string> ekor = new Queue<string>();
            DataReceivedEventHandler simpan = delegate(object s, DataReceivedEventArgs e)
            {
                if (string.IsNullOrEmpty(e.Data)) return;
                lock (ekor)
                {
                    ekor.Enqueue(e.Data);
                    while (ekor.Count > 12) ekor.Dequeue();
                }
            };
            using (Process p = new Process())
            {
                p.StartInfo = psi;
                p.OutputDataReceived += simpan;
                p.ErrorDataReceived += simpan;
                p.Start();
                p.StandardInput.Close();
                p.BeginOutputReadLine();
                p.BeginErrorReadLine();
                // Biasanya 2-5 menit. Kalau alatnya macet, jangan biarkan pemasang menunggu selamanya.
                if (!p.WaitForExit(BatasPakMenit * 60 * 1000))
                {
                    try { p.Kill(); }
                    catch (Exception) { }
                    p.WaitForExit(10000);
                    return "alat pak tidak selesai dalam " + BatasPakMenit + " menit, dihentikan";
                }
                p.WaitForExit(); // menunggu sisa keluaran selesai dibaca
                if (p.ExitCode == 0 && File.Exists(hasil)) return null;
                StringBuilder sb = new StringBuilder("kode keluar " + p.ExitCode);
                lock (ekor)
                {
                    foreach (string baris in ekor) sb.Append("\r\n    ").Append(baris);
                }
                return sb.ToString();
            }
        }

        static void BuangSisa(InfoGame g)
        {
            // sisa dari percobaan sebelumnya yang terputus (dari pemasang ini maupun dari PasangPatch.bat)
            Hapus(g.Baru);
            Hapus(g.Backup + ".sementara");
            Hapus(g.Pck + ".sementara");
        }

        /// <summary>
        /// Aturan dasar: backup yang ukurannya sama dengan file asli TIDAK PERNAH ditimpa.
        ///   Terpasang                              -> backup yang ada jadi dasar
        ///   Asli + backup asli sudah ada           -> tidak menyalin; file game sekarang jadi dasar
        ///   Tidak dikenal + backup asli + build sama -> backup jadi dasar (file game rusak / dipatch versi lain)
        ///   selain itu                             -> file game sekarang disalin jadi backup
        /// </summary>
        public Hasil Pasang(string folder, bool terimaUkuranLain)
        {
            InfoGame g;
            try
            {
                g = InfoGame.Baca(folder);
            }
            catch (Exception ex)
            {
                return Hasil.Gagal("File game tidak terbaca: " + ex.Message);
            }
            Catat("Folder game: " + g.Folder);
            Catat("Keadaan: " + g.Kalimat());

            if (GameJalan())
                return Hasil.Gagal("Game-nya masih jalan. Tutup dulu Until Then sampai benar-benar keluar, lalu coba lagi.");

            bool backupAsli = g.UkuranBackup == Paket.UkuranAsli;
            bool pakaiBackup = g.Keadaan == Keadaan.Terpasang
                || (g.Keadaan == Keadaan.TidakDikenal && backupAsli && g.BuildSama);
            bool sudahAda = g.Keadaan == Keadaan.Asli && backupAsli;
            // file game tidak dikenal dan backup seukuran itu sudah ada: tidak menyalin, dasarnya file game
            bool sama = !pakaiBackup && g.Keadaan == Keadaan.TidakDikenal && g.UkuranBackup == g.UkuranSekarang;
            bool salin = !pakaiBackup && !sudahAda && !sama;

            if (g.Keadaan == Keadaan.Terpasang && !g.AdaBackup)
                return Hasil.Gagal("File game sudah dipatch, tapi file backup aslinya hilang.\r\nBenerin dulu lewat Steam: "
                    + Teks.VerifySteam + ", lalu jalankan pemasang ini lagi.");
            // File game tidak dikenal, backup yang ada bukan seukuran file asli, dan tempat menyisihkannya sudah
            // terisi: berhenti, supaya tidak ada backup yang tertimpa.
            if (salin && g.Keadaan == Keadaan.TidakDikenal && g.AdaBackup && !backupAsli && File.Exists(g.BackupLama))
                return Hasil.Gagal("File game sekarang tidak dikenal, dan di folder game sudah ada dua file backup dari "
                    + "pemasangan sebelumnya. Supaya tidak ada backup yang tertimpa, pemasang berhenti di sini. "
                    + "Tidak ada yang diubah.\r\n\r\nRapikan dulu lewat Steam: " + Teks.VerifySteam
                    + ", lalu jalankan pemasang ini lagi.");
            if ((salin || sama) && g.Keadaan == Keadaan.TidakDikenal && !terimaUkuranLain)
                return Hasil.Tanya("Ukuran file game tidak sama dengan yang patch ini harapkan. Kemungkinan besar game-nya "
                    + "baru saja update dari Steam.\r\n\r\nPatch v" + Paket.Versi + " dibuat untuk build " + Paket.Build
                    + ". Kalau dilanjut, terjemahan mungkin tidak pas atau game error. Amannya: tunggu patch versi baru.");

            BuangSisa(g);
            long butuh = Paket.UkuranHasil + (salin ? g.UkuranSekarang : 0) + (200L << 20);
            long kosong = RuangKosong(folder);
            if (kosong >= 0 && kosong < butuh)
                return Hasil.Gagal("Ruang kosong di drive game tidak cukup: perlu sekitar " + Gb(butuh) + ", tersedia "
                    + Gb(kosong) + ". Kosongkan dulu, lalu coba lagi.");

            string sementara = g.Backup + ".sementara";
            try
            {
                if (salin)
                {
                    if (g.Keadaan == Keadaan.TidakDikenal && g.AdaBackup)
                    {
                        // Backup lama disisihkan, bukan ditimpa. Sampai di sini hanya kalau backup itu seukuran
                        // file asli atau belum ada backup-lama (keadaan lain sudah ditolak di atas).
                        Catat("Backup yang sudah ada disimpan sebagai " + Teks.NamaBackupLama);
                        Ganti(g.Backup, g.BackupLama);
                    }
                    Catat("[1/3] Membackup file asli game (sekitar " + Gb(g.UkuranSekarang) + ")...");
                    Salin(g.Pck, sementara, "Membackup file asli game");
                    Ganti(sementara, g.Backup);
                }
                else if (sudahAda)
                {
                    Catat("[1/3] Backup file asli sudah ada. Tidak perlu menyalin lagi.");
                }
                else if (sama)
                {
                    Catat("[1/3] Backup untuk file game ini sudah ada. Tidak perlu menyalin lagi.");
                }
                else if (g.Keadaan == Keadaan.Terpasang)
                {
                    Catat("[1/3] Game sudah pernah dipatch. Memakai backup asli yang sudah ada.");
                }
                else
                {
                    Catat("[1/3] File game sekarang tidak dikenal: mungkin rusak atau dipatch versi lain.");
                    Catat("      Backup file asli ada dan game belum update, jadi backup itu yang dipakai sebagai dasar.");
                }
            }
            catch (Exception ex)
            {
                Hapus(sementara);
                return Hasil.Gagal("Gagal membuat backup: " + ex.Message
                    + "\r\nFile game tidak diubah. Coba klik kanan pemasang - \"Run as administrator\".");
            }

            string dasar = (sudahAda || sama) ? g.Pck : g.Backup;
            long ukuranDasar = new FileInfo(dasar).Length;
            bool dasarAsli = ukuranDasar == Paket.UkuranAsli;
            Catat("[2/3] Memasang terjemahan Indonesia. Biasanya 2-5 menit...");
            Maju(-1, "Memasang terjemahan Indonesia (biasanya 2-5 menit)");
            string gagalPak;
            try
            {
                gagalPak = Pak(dasar, g.Baru);
            }
            catch (Exception ex)
            {
                gagalPak = ex.Message;
            }
            if (gagalPak != null)
            {
                Hapus(g.Baru);
                return Hasil.Gagal("Proses pemasangan gagal (" + gagalPak + ").\r\nFile game tidak diubah. "
                    + "Kalau terus gagal, verifikasi game lewat Steam (" + Teks.VerifySteam + "), lalu ulangi.");
            }

            long ukuranBaru = new FileInfo(g.Baru).Length;
            // Dasar asli yang dikenal: hasilnya harus persis seukuran yang sudah diuji.
            // Dasar lain: paling tidak hasilnya tidak boleh jauh lebih kecil dari dasarnya.
            if ((dasarAsli && ukuranBaru != Paket.UkuranHasil) || (!dasarAsli && ukuranBaru < ukuranDasar / 10 * 9))
            {
                Hapus(g.Baru);
                return Hasil.Gagal("Hasil pemasangan tidak sesuai yang diharapkan, jadi file game TIDAK diganti.\r\n"
                    + "Kemungkinan ZIP-nya rusak atau ekstraknya kurang lengkap. Unduh dan ekstrak ulang.");
            }

            Catat("[3/3] Mengganti file game...");
            Maju(-1, "Mengganti file game");
            try
            {
                Ganti(g.Baru, g.Pck);
            }
            catch (Exception ex)
            {
                Hapus(g.Baru);
                return Hasil.Gagal("Gagal mengganti file game: " + ex.Message
                    + "\r\nFile game tidak diubah. Coba klik kanan pemasang - \"Run as administrator\".");
            }
            try
            {
                File.WriteAllText(g.Info, "version=" + Paket.Versi + "\r\npatched_size=" + ukuranBaru + "\r\nsumber="
                    + Teks.Sumber + "\r\n", Encoding.ASCII);
            }
            catch (Exception ex)
            {
                Catat("Catatan: file " + Teks.NamaInfo + " tidak bisa ditulis (" + ex.Message + "). Patch tetap terpasang.");
            }
            Maju(100, "Selesai");
            return Hasil.Ok("SELESAI! Terjemahan Indonesia v" + Paket.Versi + " sudah terpasang.\r\n\r\n"
                + "Buka game - Settings - Language - pilih \"Bahasa Indonesia\".");
        }

        /// <summary>
        /// Backup hanya dikembalikan kalau file game sekarang memang hasil patch ini, atau kalau backup-nya file asli
        /// yang dikenal dan Steam mencatat game belum update. Selalu lewat file sementara.
        /// </summary>
        public Hasil Kembalikan(string folder)
        {
            InfoGame g;
            try
            {
                g = InfoGame.Baca(folder);
            }
            catch (Exception ex)
            {
                return Hasil.Gagal("File game tidak terbaca: " + ex.Message);
            }
            Catat("Folder game: " + g.Folder);
            Catat("Keadaan: " + g.Kalimat());
            if (g.Keadaan == Keadaan.Asli)
                return Hasil.Ok("Game ini sudah versi asli. Tidak ada yang perlu dikembalikan.");
            if (GameJalan()) return Hasil.Gagal("Game-nya masih jalan. Tutup dulu Until Then.");
            if (!g.AdaBackup)
                return Hasil.Gagal("File backup tidak ada di folder game.\r\nPakai cara Steam saja: " + Teks.VerifySteam
                    + ". Game otomatis balik ke versi asli.");
            bool boleh = g.Keadaan == Keadaan.Terpasang || (g.UkuranBackup == Paket.UkuranAsli && g.BuildSama);
            if (!boleh)
                return Hasil.Gagal("File game sekarang bukan hasil patch ini. Kemungkinan game-nya sudah update dari Steam, "
                    + "jadi backup lama tidak cocok lagi. Backup TIDAK dikembalikan dan tidak ada yang diubah.\r\n\r\n"
                    + "Kalau mau memastikan game-nya versi asli, pakai cara Steam: " + Teks.VerifySteam + ".");

            BuangSisa(g);
            long kosong = RuangKosong(folder);
            long butuh = g.UkuranBackup + (200L << 20);
            if (kosong >= 0 && kosong < butuh)
                return Hasil.Gagal("Ruang kosong di drive game tidak cukup: perlu sekitar " + Gb(butuh) + ", tersedia "
                    + Gb(kosong) + ".\r\nKosongkan dulu, atau pakai cara Steam: " + Teks.VerifySteam + ".");
            string sementara = g.Pck + ".sementara";
            Catat("Mengembalikan file asli (sekitar " + Gb(g.UkuranBackup) + ")...");
            try
            {
                Salin(g.Backup, sementara, "Mengembalikan file asli");
                Ganti(sementara, g.Pck);
            }
            catch (Exception ex)
            {
                Hapus(sementara);
                return Hasil.Gagal("Gagal menyalin: " + ex.Message
                    + "\r\nFile game tidak diubah. Coba klik kanan pemasang - \"Run as administrator\".");
            }
            Maju(100, "Selesai");
            return Hasil.Ok("SELESAI! Game kembali ke versi asli.\r\n\r\nFile backup tetap disimpan, jadi kamu bisa pasang "
                + "patch lagi kapan saja. Kalau mau menghemat ruang, hapus file ini:\r\n" + g.Backup);
        }
    }

    class Jendela : Form
    {
        readonly Label judul = new Label();
        readonly Label keterangan = new Label();
        readonly TextBox kotakFolder = new TextBox();
        readonly Button tombolPilih = new Button();
        readonly Label labelKeadaan = new Label();
        readonly Button tombolPasang = new Button();
        readonly Button tombolKembali = new Button();
        readonly ProgressBar batang = new ProgressBar();
        readonly Label labelLangkah = new Label();
        readonly TextBox catatan = new TextBox();
        readonly Button tombolSalin = new Button();
        readonly LinkLabel tautan = new LinkLabel();

        string folderGame;
        string galatPaket;
        bool sibuk;
        bool bisaKembali;
        readonly string folderAwal;
        readonly string potret;

        public Jendela(string folderAwal, string potret)
        {
            this.folderAwal = folderAwal;
            this.potret = potret;
            galatPaket = Paket.Muat();

            Text = "Until Then - Patch Bahasa Indonesia";
            Font = new Font("Segoe UI", 9.75f);
            // Semua ukuran di bawah ditulis untuk 96 DPI dan dibesarkan sendiri di akhir konstruktor.
            AutoScaleMode = AutoScaleMode.None;
            ClientSize = new Size(640, 560);
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            AllowDrop = true;
            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); }
            catch (Exception) { }

            judul.Text = "Until Then - Patch Bahasa Indonesia v" + Paket.Versi;
            judul.Font = new Font("Segoe UI", 15f, FontStyle.Bold);
            judul.SetBounds(20, 16, 600, 34);

            keterangan.Text = "Terjemahan tidak resmi buatan penggemar, gratis. Kamu perlu game aslinya di Steam.\r\n"
                + "File asli game dibackup otomatis, jadi bisa dikembalikan kapan saja.";
            keterangan.SetBounds(22, 54, 600, 40);

            Label labelFolder = new Label();
            labelFolder.Text = "Folder game:";
            labelFolder.SetBounds(22, 104, 200, 20);
            kotakFolder.ReadOnly = true;
            kotakFolder.SetBounds(22, 126, 478, 25);
            tombolPilih.Text = "Pilih folder...";
            tombolPilih.SetBounds(508, 124, 112, 29);
            tombolPilih.Click += delegate { PilihFolder(); };

            labelKeadaan.SetBounds(22, 160, 598, 40);
            labelKeadaan.Font = new Font("Segoe UI", 9.75f, FontStyle.Bold);

            tombolPasang.Text = "Pasang Bahasa Indonesia";
            tombolPasang.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
            tombolPasang.SetBounds(22, 206, 330, 46);
            tombolPasang.Click += delegate { Mulai(true, false); };
            tombolKembali.Text = "Kembalikan versi asli (English)";
            tombolKembali.SetBounds(362, 206, 258, 46);
            tombolKembali.Click += delegate { Mulai(false, false); };

            batang.SetBounds(22, 266, 598, 18);
            labelLangkah.SetBounds(22, 288, 598, 20);

            catatan.Multiline = true;
            catatan.ReadOnly = true;
            catatan.ScrollBars = ScrollBars.Vertical;
            catatan.BackColor = SystemColors.Window;
            catatan.Font = new Font("Consolas", 9f);
            catatan.SetBounds(22, 314, 598, 196);

            tombolSalin.Text = "Salin catatan";
            tombolSalin.SetBounds(22, 518, 120, 29);
            tombolSalin.Click += delegate
            {
                try { Clipboard.SetText(catatan.Text.Length > 0 ? catatan.Text : "(kosong)"); }
                catch (Exception) { }
            };
            tautan.Text = "Halaman patch di GitHub (panduan, laporan masalah)";
            tautan.AutoSize = true;
            tautan.Location = new Point(156, 524);
            tautan.LinkClicked += delegate
            {
                try { Process.Start(Teks.Sumber); }
                catch (Exception) { }
            };

            Controls.AddRange(new Control[]
            {
                judul, keterangan, labelFolder, kotakFolder, tombolPilih, labelKeadaan, tombolPasang, tombolKembali,
                batang, labelLangkah, catatan, tombolSalin, tautan,
            });

            // Layar 125% / 150%: huruf sudah membesar sendiri (ukurannya dalam poin), tata letaknya belum.
            float skala;
            using (Graphics gr = CreateGraphics()) skala = gr.DpiX / 96f;
            if (skala > 1.01f) Scale(new SizeF(skala, skala));

            // Seret-lepas diterima di seluruh jendela, bukan hanya di latarnya.
            DragEventHandler masuk = delegate(object s, DragEventArgs e)
            {
                if (!sibuk && e.Data.GetDataPresent(DataFormats.FileDrop)) e.Effect = DragDropEffects.Copy;
            };
            DragEventHandler lepas = delegate(object s, DragEventArgs e)
            {
                string[] f = e.Data.GetData(DataFormats.FileDrop) as string[];
                if (sibuk || f == null || f.Length == 0) return;
                string ketemu = Pencari.Periksa(f[0]);
                if (ketemu == null) Tulis("Di folder itu tidak ada file " + Teks.NamaPck + ".");
                else PakaiFolder(ketemu);
            };
            DragEnter += masuk;
            DragDrop += lepas;
            foreach (Control c in Controls)
            {
                c.AllowDrop = true;
                c.DragEnter += masuk;
                c.DragDrop += lepas;
            }
            Shown += delegate { Awal(); };
            FormClosing += delegate(object s, FormClosingEventArgs e)
            {
                if (!sibuk) return;
                e.Cancel = true;
                MessageBox.Show(this, "Pemasangan masih berjalan. Tunggu sampai selesai supaya file game tidak rusak.",
                    Text, MessageBoxButtons.OK, MessageBoxIcon.Information);
            };
        }

        void Tulis(string baris)
        {
            catatan.AppendText(baris.Replace("\r\n", "\n").Replace("\n", "\r\n") + "\r\n");
        }

        void Awal()
        {
            if (galatPaket != null)
            {
                labelKeadaan.Text = "Paket pemasang tidak lengkap.";
                Tulis("[ERROR] " + galatPaket);
                tombolPasang.Enabled = tombolKembali.Enabled = tombolPilih.Enabled = false;
                SelesaiPotret();
                return;
            }
            string ketemu = (folderAwal != null ? Pencari.Periksa(folderAwal) : null) ?? Pencari.CariOtomatis();
            if (ketemu != null)
            {
                PakaiFolder(ketemu);
            }
            else
            {
                labelKeadaan.Text = "Folder game belum ketemu. Klik \"Pilih folder...\".";
                Tulis("Folder game Until Then tidak ketemu otomatis.");
                Tulis("Caranya: buka Steam, klik kanan Until Then - Manage - Browse local files.");
                Tulis("Lalu klik \"Pilih folder...\" di atas dan pilih folder yang terbuka itu,");
                Tulis("atau seret file UntilThen.exe dari folder itu ke jendela ini.");
                AturTombol();
            }
            SelesaiPotret();
        }

        /// <summary>Hanya untuk pemeriksaan tampilan: simpan gambar jendela lalu keluar.</summary>
        void SelesaiPotret()
        {
            if (potret == null) return;
            System.Windows.Forms.Timer t = new System.Windows.Forms.Timer();
            t.Interval = 700;
            t.Tick += delegate
            {
                t.Stop();
                using (Bitmap b = new Bitmap(Width, Height))
                {
                    DrawToBitmap(b, new Rectangle(0, 0, Width, Height));
                    b.Save(potret, System.Drawing.Imaging.ImageFormat.Png);
                }
                Close();
            };
            t.Start();
        }

        void PakaiFolder(string folder)
        {
            folderGame = folder;
            kotakFolder.Text = folder;
            try
            {
                InfoGame g = InfoGame.Baca(folder);
                bisaKembali = g.AdaBackup && g.Keadaan != Keadaan.Asli;
                labelKeadaan.Text = g.Kalimat();
                Tulis("Folder game: " + folder);
                Tulis("Keadaan: " + g.Kalimat());
                tombolPasang.Text = g.Keadaan == Keadaan.Terpasang
                    ? "Pasang ulang / perbarui ke v" + Paket.Versi
                    : "Pasang Bahasa Indonesia";
            }
            catch (Exception ex)
            {
                bisaKembali = false;
                labelKeadaan.Text = "File game tidak terbaca.";
                Tulis("[ERROR] " + ex.Message);
            }
            AturTombol();
        }

        void AturTombol()
        {
            bool ada = folderGame != null && galatPaket == null;
            tombolPasang.Enabled = ada && !sibuk;
            tombolKembali.Enabled = ada && !sibuk && bisaKembali;
            tombolPilih.Enabled = !sibuk && galatPaket == null;
        }

        void PilihFolder()
        {
            using (FolderBrowserDialog d = new FolderBrowserDialog())
            {
                d.Description = "Pilih folder game Until Then (folder yang berisi UntilThen.exe).";
                d.ShowNewFolderButton = false;
                if (folderGame != null) d.SelectedPath = folderGame;
                if (d.ShowDialog(this) != DialogResult.OK) return;
                string ketemu = Pencari.Periksa(d.SelectedPath);
                if (ketemu == null)
                {
                    // mungkin yang dipilih folder Steam atau library-nya
                    ketemu = Pencari.CariDiSteam(d.SelectedPath);
                }
                if (ketemu == null)
                {
                    MessageBox.Show(this, "Di folder itu tidak ada file " + Teks.NamaPck + ".\r\n\r\nBuka Steam, klik kanan "
                        + "Until Then - Manage - Browse local files, lalu pilih folder yang terbuka itu.", Text,
                        MessageBoxButtons.OK, MessageBoxIcon.Warning);
                    return;
                }
                PakaiFolder(ketemu);
            }
        }

        void Mulai(bool pasang, bool terimaUkuranLain)
        {
            if (sibuk || folderGame == null) return;
            sibuk = true;
            AturTombol();
            batang.Style = ProgressBarStyle.Continuous;
            batang.Value = 0;
            Tulis("");
            string folder = folderGame;
            Thread kerja = new Thread(delegate()
            {
                Mesin m = new Mesin();
                m.Catat = delegate(string s) { BeginInvoke((MethodInvoker)delegate { Tulis(s); }); };
                m.Maju = delegate(int persen, string langkah)
                {
                    BeginInvoke((MethodInvoker)delegate
                    {
                        if (persen < 0)
                        {
                            batang.Style = ProgressBarStyle.Marquee;
                            labelLangkah.Text = langkah + "...";
                        }
                        else
                        {
                            batang.Style = ProgressBarStyle.Continuous;
                            batang.Value = Math.Min(100, persen);
                            labelLangkah.Text = langkah + (persen < 100 ? " " + persen + "%" : "");
                        }
                    });
                };
                Hasil h;
                try
                {
                    h = pasang ? m.Pasang(folder, terimaUkuranLain) : m.Kembalikan(folder);
                }
                catch (Exception ex)
                {
                    h = Hasil.Gagal("Kesalahan tak terduga: " + ex.Message);
                }
                BeginInvoke((MethodInvoker)delegate { Selesai(pasang, h); });
            });
            kerja.IsBackground = false;
            kerja.Start();
        }

        void Selesai(bool pasang, Hasil h)
        {
            sibuk = false;
            batang.Style = ProgressBarStyle.Continuous;
            if (h.ButuhPersetujuan)
            {
                batang.Value = 0;
                labelLangkah.Text = "";
                AturTombol();
                DialogResult jawab = MessageBox.Show(this, h.Pesan + "\r\n\r\nTetap lanjut?", Text, MessageBoxButtons.YesNo,
                    MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2);
                if (jawab == DialogResult.Yes) Mulai(true, true);
                else Tulis("Dibatalkan. Tidak ada yang diubah.");
                return;
            }
            if (h.Berhasil)
            {
                batang.Value = 100;
                Tulis(h.Pesan);
                PakaiFolder(folderGame);
                MessageBox.Show(this, h.Pesan, Text, MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            else
            {
                batang.Value = 0;
                labelLangkah.Text = "Gagal.";
                Tulis("[ERROR] " + h.Pesan);
                Tulis("Kalau bingung: klik \"Salin catatan\", lalu tempel ke AI chatbot mana pun atau ke halaman Issues di GitHub.");
                AturTombol();
                MessageBox.Show(this, h.Pesan, Text, MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }

    static class Program
    {
        static string Nilai(string[] args, string nama)
        {
            for (int i = 0; i < args.Length - 1; i++)
                if (string.Equals(args[i], nama, StringComparison.OrdinalIgnoreCase)) return args[i + 1];
            return null;
        }

        static bool Ada(string[] args, string nama)
        {
            foreach (string a in args)
                if (string.Equals(a, nama, StringComparison.OrdinalIgnoreCase)) return true;
            return false;
        }

        static int Otomatis(string[] args, string perintah)
        {
            string berkasLog = Nilai(args, "--log");
            StringBuilder log = new StringBuilder();
            Action<string> catat = delegate(string s) { log.AppendLine(s); };
            int kode = JalankanOtomatis(args, perintah, catat);
            catat("kode_keluar=" + kode);
            if (berkasLog != null)
            {
                try { File.WriteAllText(berkasLog, log.ToString(), new UTF8Encoding(false)); }
                catch (Exception) { }
            }
            return kode;
        }

        static int JalankanOtomatis(string[] args, string perintah, Action<string> catat)
        {
            string galat = Paket.Muat();
            string folderArg = Nilai(args, "--folder");
            string akarSteam = Nilai(args, "--steam-root");
            bool cari = string.Equals(perintah, "cari", StringComparison.OrdinalIgnoreCase);
            bool pasang = string.Equals(perintah, "pasang", StringComparison.OrdinalIgnoreCase);
            bool kembalikan = string.Equals(perintah, "kembalikan", StringComparison.OrdinalIgnoreCase);
            if (!cari && !pasang && !kembalikan)
            {
                catat("[ERROR] perintah --auto tidak dikenal: " + perintah);
                return 1;
            }
            // Tanpa jendela, memasang dan mengembalikan hanya boleh ke folder yang disebut terang-terangan.
            if (!cari && folderArg == null)
            {
                catat("[ERROR] --auto " + perintah + " wajib memakai --folder.");
                return 1;
            }
            string folder;
            if (folderArg != null) folder = Pencari.Periksa(folderArg);
            else if (akarSteam != null) folder = Pencari.CariDiSteam(akarSteam);
            else folder = Pencari.CariOtomatis();
            if (folder == null)
            {
                catat("[ERROR] Folder game tidak ketemu.");
                return 2;
            }
            if (galat != null)
            {
                catat("Folder game: " + folder);
                catat("[ERROR] " + galat);
                return 1;
            }
            if (cari)
            {
                catat("Folder game: " + folder);
                catat("Keadaan: " + InfoGame.Baca(folder).Kalimat());
                catat("Tidak ada yang diubah.");
                return 0;
            }
            Mesin m = new Mesin();
            m.Catat = catat;
            Hasil h = pasang ? m.Pasang(folder, Ada(args, "--terima-ukuran-lain")) : m.Kembalikan(folder);
            if (h.ButuhPersetujuan)
            {
                catat("[PERHATIAN] " + h.Pesan);
                return 3;
            }
            catat((h.Berhasil ? "" : "[ERROR] ") + h.Pesan);
            return h.Berhasil ? 0 : 1;
        }

        [STAThread]
        static int Main(string[] args)
        {
            string auto = Nilai(args, "--auto");
            if (auto != null)
            {
                try
                {
                    return Otomatis(args, auto);
                }
                catch (Exception ex)
                {
                    string berkasLog = Nilai(args, "--log");
                    if (berkasLog != null)
                    {
                        try { File.AppendAllText(berkasLog, "[ERROR] " + ex + "\r\nkode_keluar=1\r\n"); }
                        catch (Exception) { }
                    }
                    return 1;
                }
            }
            // Menyeret folder game (atau UntilThen.exe) ke file pemasang memberi alamatnya sebagai argumen pertama.
            string folderAwal = Nilai(args, "--folder");
            if (folderAwal == null && args.Length > 0 && !args[0].StartsWith("--")) folderAwal = args[0];
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new Jendela(folderAwal, Nilai(args, "--potret")));
            return 0;
        }
    }
}
