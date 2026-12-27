import 'package:flutter/services.dart' show rootBundle;

/// Satu kitab. Isi ditulis sebagai teks biasa di `assets/kitab/<id>.txt` lalu
/// dipecah menjadi halaman dengan jumlah baris tetap, supaya posisi tiap bait
/// selalu sama seperti di kitab cetak. Format file: lihat [Kitab.urai].
class Kitab {
  Kitab({
    required this.id,
    required this.nama,
    required this.namaAr,
    required this.judulHalaman,
    required this.pengarang,
    required this.bidang,
    required this.pengarangAr,
    required this.keteranganAr,
    required this.halamanAwal,
    required this.barisPerHalaman,
    required this.halaman,
  });

  final String id, nama, namaAr, judulHalaman, pengarang, bidang, pengarangAr, keteranganAr;
  final int halamanAwal, barisPerHalaman;
  final List<List<Map<String, dynamic>>> halaman;

  int get halamanAkhir => halamanAwal + halaman.length - 1;

  static const daftarId = [
    'alfiyyah',
    'imrithi',
    'jurumiyah',
    'tashrif',
    'aqidatul_awwam',
  ];

  static Future<List<Kitab>> muatSemua() => Future.wait(daftarId.map(muat));

  static Future<Kitab> muat(String id) async =>
      urai(id, await rootBundle.loadString('assets/kitab/$id.txt'));

  /// Format file kitab:
  ///
  ///   kunci: nilai            (bagian kepala, sampai baris `---`)
  ///   ---
  ///   @basmalah               بسم الله الرحمن الرحيم di tengah
  ///   @bab teks               judul bab di tengah, diapit ﴾ ﴿
  ///   @judul teks             judul besar rata kanan
  ///   @kosong                 baris kosong (tetap memakan satu baris)
  ///   @pb                     pindah halaman
  ///   syathr awal | syathr tsani      satu bait
  ///   > teks                  baris natsr, rata kanan-kiri
  ///   >| teks                 baris natsr terakhir paragraf (rata kanan)
  ///   #h a | b | c            kepala tabel
  ///   # a | b | c             baris tabel
  ///   // komentar             diabaikan
  static Kitab urai(String id, String teks) {
    final meta = <String, String>{};
    final baris = <Map<String, dynamic>>[];
    var badan = false;
    for (final mentah in teks.split('\n')) {
      final s = mentah.trim();
      if (s.isEmpty || s.startsWith('//')) continue;
      if (!badan) {
        if (s == '---') {
          badan = true;
        } else {
          final i = s.indexOf(':');
          meta[s.substring(0, i).trim()] = s.substring(i + 1).trim();
        }
        continue;
      }
      baris.add(_uraiBaris(s));
    }
    final per = int.parse(meta['barisPerHalaman']!);
    return Kitab(
      id: id,
      nama: meta['nama']!,
      namaAr: meta['namaAr']!,
      judulHalaman: meta['judulHalaman']!,
      pengarang: meta['pengarang'] ?? '',
      bidang: meta['bidang'] ?? '',
      pengarangAr: meta['pengarangAr'] ?? '',
      keteranganAr: meta['keteranganAr'] ?? '',
      halamanAwal: int.parse(meta['halamanAwal']!),
      barisPerHalaman: per,
      halaman: paginasi(baris, per),
    );
  }

  static List<String> _sel(String s) => s.split('|').map((e) => e.trim().replaceAll(r'\n', '\n')).toList();

  static Map<String, dynamic> _uraiBaris(String s) {
    if (s.startsWith('@')) {
      final i = s.indexOf(' ');
      final cmd = i < 0 ? s.substring(1) : s.substring(1, i);
      final isi = i < 0 ? '' : s.substring(i + 1).trim();
      return {'t': cmd, 'x': isi};
    }
    if (s.startsWith('>|')) return {'t': 'p', 'x': s.substring(2).trim(), 'akhir': true};
    if (s.startsWith('>')) return {'t': 'p', 'x': s.substring(1).trim()};
    if (s.startsWith('#h')) return {'t': 'tr', 'h': true, 'c': _sel(s.substring(2))};
    if (s.startsWith('#')) return {'t': 'tr', 'c': _sel(s.substring(1))};
    final c = _sel(s);
    if (c.length == 2) return {'t': 'bait', 'a': c[0], 'b': c[1]};
    return {'t': 'p', 'x': s};
  }

  static List<List<Map<String, dynamic>>> paginasi(List<Map<String, dynamic>> baris, int per) {
    final hasil = <List<Map<String, dynamic>>>[[]];
    var nomorBait = 0;
    for (final b in baris) {
      if (b['t'] == 'bait') b['n'] = ++nomorBait;
      if (b['t'] == 'pb') {
        if (hasil.last.isNotEmpty) hasil.add([]);
        continue;
      }
      if (hasil.last.length >= per) hasil.add([]);
      hasil.last.add(b);
    }
    if (hasil.last.isEmpty) hasil.removeLast();
    return hasil;
  }
}

const _angkaArab = '٠١٢٣٤٥٦٧٨٩';
String angkaArab(int n) => n.toString().split('').map((d) => _angkaArab[int.parse(d)]).join();
