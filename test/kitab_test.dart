import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nadzhom/kitab.dart';

void main() {
  test('urai: jenis baris, nomor bait, dan pindah halaman', () {
    final k = Kitab.urai('x', '''
nama: X
namaAr: س
judulHalaman: س
halamanAwal: 3
barisPerHalaman: 2
---
// komentar
@basmalah
a1 | b1
@pb
a2 | b2
> natsr
>| akhir
#h k1 | k2
# s1 | s2
''');
    expect(k.halaman.length, 4);
    expect(k.halaman[0].map((b) => b['t']), ['basmalah', 'bait']);
    expect(k.halaman[1][0]['n'], 2);
    expect(k.halaman[1][1]['t'], 'p');
    expect(k.halaman[2][0]['akhir'], true);
    expect(k.halaman[2][1]['h'], true);
    expect(k.halaman[3][0]['c'], ['s1', 's2']);
    expect(k.halamanAkhir, 6);
  });

  test('semua file kitab terurai dan halaman tidak melebihi batas baris', () {
    for (final id in Kitab.daftarId) {
      final k = Kitab.urai(id, File('assets/kitab/$id.txt').readAsStringSync());
      expect(k.halaman, isNotEmpty, reason: id);
      for (final h in k.halaman) {
        expect(h.length, lessThanOrEqualTo(k.barisPerHalaman), reason: id);
      }
    }
  });

  test('jumlah bait Aqidatul Awwam = 57', () {
    final k = Kitab.urai('aqidatul_awwam', File('assets/kitab/aqidatul_awwam.txt').readAsStringSync());
    expect(k.halaman.expand((h) => h).where((b) => b['t'] == 'bait').length, 57);
  });

  test('angkaArab', () => expect(angkaArab(1002), '١٠٠٢'));
}
