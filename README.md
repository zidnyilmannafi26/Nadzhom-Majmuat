# Majmu'at Nadzhom

Aplikasi kitab nadzhom pesantren (Android, iPhone, web) dengan **layout halaman tetap**:
setiap halaman punya jumlah baris yang sama seperti kitab cetak, dan seluruh halaman
diperbesar/diperkecil utuh, jadi posisi bait di halaman sama di HP mana pun. Cocok
untuk hafalan yang mengandalkan ingatan posisi baris.

Kitab: Alfiyyah Ibnu Malik, Imrithi, Jurumiyah, Tashrif (Amtsilah Tashrifiyah), Aqidatul Awwam.

## Fitur
- Menu awal pilih kitab, desain hitam-putih.
- Geser halaman seperti kitab Arab (halaman berikutnya di kiri).
- Kepala halaman (nomor dalam kapsul hitam + nama kitab), mengikuti kitab cetak.
- Animasi balik kertas saat pindah halaman.
- Layar lebar (tablet/laptop): dua halaman berhadapan; tabel tashrif tampil utuh kanan-kiri.
- Mode hafalan: tutup syathr kedua atau seluruh bait, ketuk baris untuk membuka.
- Ingat halaman terakhir tiap kitab, lompat ke halaman, slider halaman.
- Tanpa internet, tanpa backend.

## Menambah / membetulkan isi kitab
Isi kitab ada di `assets/kitab/<id>.txt`, teks biasa:

```
@basmalah
@bab بَابُ الْكَلَامِ
syathr awal | syathr tsani        <- satu bait
> baris natsr (rata kanan-kiri)
>| baris terakhir paragraf
#h kepala | tabel
# isi | tabel
@judul التَّصْرِيْفُ
@kosong                           <- baris kosong
@pb                               <- pindah halaman
```

`barisPerHalaman` di kepala file menentukan jumlah baris per halaman. Nomor bait
dihitung otomatis (tampil tiap kelipatan 5). Pakai `@pb` agar pergantian halaman
sama persis dengan kitabmu.

**Isi kitab** (tetap tashih dengan kitab asli):
| Kitab | Isi | Sumber teks |
|---|---|---|
| Alfiyyah | lengkap 1002 bait, hal. 3–80 | al-Khulashah, tahqiq Dr. Abdul Muhsin al-Qasim (Maktabah Syamilah no. 1091); bait 2 dan 10 disesuaikan cetakan pesantren |
| Imrithi | lengkap 254 bait | bait 1–32 diketik dari cetakan pesantren, sisanya ad-Durrah al-Bahiyyah (Maktabah Syamilah no. 2084) |
| Jurumiyah | lengkap | diberi harakat, dicocokkan dengan Matn al-Ajurrumiyyah (Maktabah Syamilah no. 11371) |
| Tashrif | lengkap istilahi + lughawi, hal. 2–59 | ditranskrip dari scan al-Amtsilah at-Tashrifiyah cetakan Salim Nabhan (pembagian halaman mengikuti cetakan ini) |
| Aqidatul Awwam | lengkap 57 bait | |

## Menjalankan
```
flutter pub get
flutter run -d chrome      # lihat di browser laptop
flutter test
```

## Instal ke HP
- **Android**: setiap push ke `master`, GitHub Actions membuat APK
  (tab *Actions* → run terbaru → artifact `nadzhom-android-apk`). Kirim file APK ke HP, buka, izinkan "instal dari sumber tak dikenal".
- **iPhone**: Apple tidak mengizinkan instal APK/IPA bebas. Pilihan termudah: host versi web
  (artifact `nadzhom-web`) di hosting statis gratis lalu di Safari pilih *Share → Add to Home Screen*.
  Bisa dipakai offline setelah dibuka sekali. Alternatif: TestFlight/App Store (butuh Mac + akun Apple Developer $99/tahun).
