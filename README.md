# Majmu'at Nadzhom

Aplikasi kitab nadzhom pesantren (Android, iPhone, web) dengan **layout halaman tetap**:
setiap halaman punya jumlah baris yang sama seperti kitab cetak, dan seluruh halaman
diperbesar/diperkecil utuh, jadi posisi bait di halaman sama di HP mana pun. Cocok
untuk hafalan yang mengandalkan ingatan posisi baris.

Kitab: Alfiyyah Ibnu Malik, Imrithi, Jurumiyah, Tashrif (Amtsilah Tashrifiyah), Aqidatul Awwam.

## Fitur
- Menu awal pilih kitab, desain hitam-putih.
- Geser halaman seperti kitab Arab (halaman berikutnya di kiri).
- Kepala halaman (nomor dalam kapsul hitam + nama kitab) dan tab samping, mengikuti kitab cetak.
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

**Status isi** (perlu ditashih dengan kitab asli):
| Kitab | Isi sekarang |
|---|---|
| Alfiyyah | hal. 3–6, bait 1–51 |
| Imrithi | hal. 3–5, bait 1–32 |
| Jurumiyah | hal. 2–8, sampai bab al-af'al |
| Tashrif | hal. 2–5, bab 1–3 (istilahi) |
| Aqidatul Awwam | lengkap 57 bait |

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
