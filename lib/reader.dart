import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kitab.dart';

/// Ukuran logis satu halaman. Halaman selalu digambar di ukuran ini lalu
/// diperbesar/diperkecil utuh (FittedBox), jadi susunan baris tidak pernah
/// berubah walau layar HP berbeda-beda.
const double kLebar = 360, kTinggi = 500;

const _basmalah = 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ';

/// Mode hafalan: 0 = tampil semua, 1 = sembunyikan syathr tsani, 2 = sembunyikan bait.
const _labelHafalan = ['Mode baca', 'Hafalan: syathr kedua ditutup', 'Hafalan: bait ditutup'];

class Pembaca extends StatefulWidget {
  const Pembaca({super.key, required this.kitab});

  final Kitab kitab;

  @override
  State<Pembaca> createState() => _PembacaState();
}

class _PembacaState extends State<Pembaca> {
  Kitab get k => widget.kitab;

  late int _hal = k.halamanAwal;
  int _hafalan = 0;
  final _terbuka = <String>{};
  PageController? _ctrl;
  bool? _ctrlDuaHalaman;
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      _prefs = p;
      final h = p.getInt('hal_${k.id}');
      if (h != null && h >= k.halamanAwal && h <= k.halamanAkhir) _pergiKe(h);
    });
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  // --- pemetaan nomor halaman <-> indeks PageView ---
  int _indeks(int hal, bool dua) => dua ? hal ~/ 2 - k.halamanAwal ~/ 2 : hal - k.halamanAwal;
  int _jumlah(bool dua) => dua ? _indeks(k.halamanAkhir, true) + 1 : k.halaman.length;
  int _halDari(int i, bool dua) =>
      dua ? math.max(k.halamanAwal, (k.halamanAwal ~/ 2 + i) * 2) : k.halamanAwal + i;

  PageController _controller(bool dua) {
    if (_ctrlDuaHalaman != dua) {
      final lama = _ctrl;
      if (lama != null) WidgetsBinding.instance.addPostFrameCallback((_) => lama.dispose());
      _ctrl = PageController(initialPage: _indeks(_hal, dua));
      _ctrlDuaHalaman = dua;
    }
    return _ctrl!;
  }

  void _simpan(int hal) {
    setState(() => _hal = hal);
    _prefs?.setInt('hal_${k.id}', hal);
  }

  void _pergiKe(int hal) {
    _simpan(hal);
    final c = _ctrl;
    if (c != null && c.hasClients) c.jumpToPage(_indeks(hal, _ctrlDuaHalaman!));
  }

  Future<void> _dialogHalaman() async {
    final input = TextEditingController();
    final hasil = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: const RoundedRectangleBorder(),
        title: const Text('Buka halaman'),
        content: TextField(
          controller: input,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: '${k.halamanAwal} – ${k.halamanAkhir}'),
          onSubmitted: (v) => Navigator.pop(ctx, int.tryParse(v)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(input.text)),
            child: const Text('Buka'),
          ),
        ],
      ),
    );
    if (hasil != null) _pergiKe(hasil.clamp(k.halamanAwal, k.halamanAkhir));
  }

  void _gantiHafalan() {
    setState(() {
      _hafalan = (_hafalan + 1) % 3;
      _terbuka.clear();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(_hafalan == 0 ? _labelHafalan[0] : '${_labelHafalan[_hafalan]} — ketuk baris untuk membuka'),
        duration: const Duration(seconds: 2),
      ));
  }

  Widget _halaman(int? nomor) {
    if (nomor == null || nomor < k.halamanAwal || nomor > k.halamanAkhir) {
      return const SizedBox(width: kLebar, height: kTinggi, child: ColoredBox(color: Color(0xFFF4F4F4)));
    }
    return HalamanKitab(
      kitab: k,
      nomor: nomor,
      hafalan: _hafalan,
      terbuka: _terbuka,
      onTapBaris: (key) => setState(() => _terbuka.contains(key) ? _terbuka.remove(key) : _terbuka.add(key)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        title: Text('${k.nama}  ·  hal. $_hal', style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: _labelHafalan[_hafalan],
            onPressed: _gantiHafalan,
            icon: Icon([Icons.visibility_outlined, Icons.visibility_off_outlined, Icons.block][_hafalan]),
          ),
          IconButton(tooltip: 'Buka halaman', onPressed: _dialogHalaman, icon: const Icon(Icons.find_in_page_outlined)),
        ],
      ),
      body: LayoutBuilder(builder: (context, box) {
        // Layar lebar (tablet / laptop): tampilkan dua halaman berhadapan seperti kitab terbuka.
        final dua = box.maxWidth > box.maxHeight * 1.1 && MediaQuery.sizeOf(context).shortestSide >= 600;
        return PageView.builder(
          key: ValueKey(dua),
          controller: _controller(dua),
          reverse: true, // kitab Arab: halaman berikutnya di kiri
          itemCount: _jumlah(dua),
          onPageChanged: (i) => _simpan(_halDari(i, dua)),
          itemBuilder: (context, i) {
            final Widget isi;
            if (dua) {
              final genap = (k.halamanAwal ~/ 2 + i) * 2;
              isi = Directionality(
                textDirection: TextDirection.rtl,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _halaman(genap), // kanan
                  Container(width: 1, height: kTinggi, color: Colors.black26),
                  _halaman(genap + 1), // kiri
                ]),
              );
            } else {
              isi = _halaman(_halDari(i, false));
            }
            return _BalikKertas(
              ctrl: _ctrl!,
              index: i,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Center(child: FittedBox(child: isi)),
              ),
            );
          },
        );
      }),
      bottomNavigationBar: k.halaman.length < 2
          ? null
          : Container(
              color: Colors.black,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 44,
                  child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: SliderTheme(
                    data: const SliderThemeData(
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                      overlayColor: Colors.white10,
                      trackHeight: 1.5,
                    ),
                    child: Slider(
                      min: k.halamanAwal.toDouble(),
                      max: k.halamanAkhir.toDouble(),
                      divisions: k.halamanAkhir - k.halamanAwal,
                      value: _hal.toDouble(),
                      onChanged: (v) => _pergiKe(v.round()),
                    ),
                  ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Satu halaman kitab dengan ukuran logis tetap [kLebar] x [kTinggi].
class HalamanKitab extends StatelessWidget {
  const HalamanKitab({
    super.key,
    required this.kitab,
    required this.nomor,
    this.hafalan = 0,
    this.terbuka = const {},
    this.onTapBaris,
  });

  final Kitab kitab;
  final int nomor;
  final int hafalan;
  final Set<String> terbuka;
  final void Function(String key)? onTapBaris;

  bool get _genap => nomor.isEven; // halaman genap = halaman kanan

  @override
  Widget build(BuildContext context) {
    final baris = kitab.halaman[nomor - kitab.halamanAwal];
    final slot = math.max(kitab.barisPerHalaman, baris.length);
    return MediaQuery(
      // Abaikan pengaturan ukuran huruf sistem agar layout tetap.
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: kLebar,
          height: kTinggi,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Colors.white),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 16, 26, 20),
                child: baris.first['t'] == 'sampul' ? _sampul() : Column(children: [
                  _kepala(),
                  const SizedBox(height: 8),
                  Expanded(
                    child: LayoutBuilder(builder: (context, box) {
                      final h = box.maxHeight / slot;
                      return Column(children: [
                        for (var i = 0; i < baris.length; i++)
                          SizedBox(height: h, child: _baris(baris, i, h)),
                      ]);
                    }),
                  ),
                ]),
              ),
          ),
        ),
      ),
    );
  }

  /// Sampul kitab: kaligrafi judul dan nama pengarang, hitam-putih.
  Widget _sampul() {
    return Container(
      decoration: BoxDecoration(border: Border.all(width: 2.5)),
      padding: const EdgeInsets.all(5),
      child: Container(
        decoration: BoxDecoration(border: Border.all(width: 0.8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 26),
        child: Column(children: [
          Text(_basmalah, style: _gaya(15)),
          const Spacer(flex: 2),
          FittedBox(child: Text(kitab.namaAr, style: _gaya(54, tebal: true).copyWith(height: 1.6))),
          const SizedBox(height: 6),
          const Text('❖ ❖ ❖', style: TextStyle(fontSize: 12)),
          const Spacer(flex: 2),
          Text('تَأْلِيْفُ', style: _gaya(18)),
          const SizedBox(height: 6),
          FittedBox(child: Text(kitab.pengarangAr, style: _gaya(22, tebal: true))),
          const Spacer(flex: 3),
        ]),
      ),
    );
  }

  Widget _kepala() {
    final pil = Container(
      width: 40,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(11)),
      child: Text(angkaArab(nomor),
          style: const TextStyle(fontFamily: 'Amiri', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700, height: 1.1)),
    );
    final judul = Text(kitab.judulHalaman,
        style: const TextStyle(fontFamily: 'Amiri', fontSize: 15, fontWeight: FontWeight.w700, height: 1.1));
    return Column(children: [
      SizedBox(
        height: 24,
        child: Row(
          children: _genap
              ? [pil, const SizedBox(width: 10), judul, const Spacer()]
              : [const Spacer(), judul, const SizedBox(width: 10), pil],
        ),
      ),
      const SizedBox(height: 3),
      Container(height: 0.9, color: Colors.black),
    ]);
  }


  TextStyle _gaya(double size, {bool tebal = false}) => TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        height: 1.15,
        color: Colors.black,
        fontWeight: tebal ? FontWeight.w700 : FontWeight.w400,
      );

  Widget _baris(List<Map<String, dynamic>> baris, int i, double h) {
    final b = baris[i];
    final f = h * 0.56; // ukuran huruf mengikuti tinggi baris
    switch (b['t']) {
      case 'basmalah':
        return Center(child: FittedBox(child: Text(_basmalah, style: _gaya(f * 1.15))));
      case 'bab':
        return Center(
          child: FittedBox(child: Text('﴾ ${b['x']} ﴿', style: _gaya(f, tebal: true))),
        );
      case 'judul':
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(child: Text(b['x'], style: _gaya(f * 1.1, tebal: true))),
        );
      case 'bait':
        return _bait(b, '$nomor:$i', f);
      case 'p':
        return Garis(b['x'], gaya: _gaya(f * 0.92), rataKananKiri: b['akhir'] != true);
      case 'tr':
        return _tr(baris, i, f);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _bait(Map<String, dynamic> b, String key, double f) {
    final buka = terbuka.contains(key);
    final tutupA = hafalan == 2 && !buka;
    final tutupB = hafalan >= 1 && !buka;
    final n = b['n'] as int? ?? 0;
    Widget syathr(String s, bool tutup) => tutup
        ? Center(child: Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 6), color: Colors.black26))
        : Garis(s, gaya: _gaya(f));
    final row = Row(children: [
      Expanded(child: syathr(b['a'], tutupA)),
      SizedBox(
        width: 26,
        child: Center(
          child: n > 0 && n % 5 == 0 ? Text(angkaArab(n), style: _gaya(f * 0.62)) : null,
        ),
      ),
      Expanded(child: syathr(b['b'], tutupB)),
    ]);
    if (hafalan == 0 || onTapBaris == null) return row;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => onTapBaris!(key), child: row);
  }

  Widget _tr(List<Map<String, dynamic>> baris, int i, double f) {
    final b = baris[i];
    final kepala = b['h'] == true;
    final sebelumTr = i > 0 && baris[i - 1]['t'] == 'tr';
    final sesudahTr = i + 1 < baris.length && baris[i + 1]['t'] == 'tr';
    const tebal = BorderSide(width: 1.1);
    final sel = (b['c'] as List).cast<String>();
    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: tebal,
          right: tebal,
          top: sebelumTr ? const BorderSide(width: 0.5) : tebal,
          bottom: sesudahTr ? BorderSide.none : tebal,
        ),
      ),
      child: Row(children: [
        for (var j = 0; j < sel.length; j++)
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
              decoration: j == 0
                  ? null
                  : const BoxDecoration(border: BorderDirectional(start: BorderSide(width: 0.5))),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(sel[j],
                    textAlign: TextAlign.center,
                    style: _gaya(kepala ? f * 0.5 : f * 0.82).copyWith(height: kepala ? 1.0 : 1.15)),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Efek membalik kertas: halaman yang sedang digeser berputar pada sisi
/// tengah (seperti punggung kitab) dan sedikit menggelap.
class _BalikKertas extends StatelessWidget {
  const _BalikKertas({required this.ctrl, required this.index, required this.child});

  final PageController ctrl;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      child: child,
      builder: (context, child) {
        var d = 0.0;
        if (ctrl.hasClients && ctrl.position.hasContentDimensions) {
          d = ((ctrl.page ?? index.toDouble()) - index).clamp(-1.0, 1.0);
        }
        if (d == 0) return child!;
        // PageView dibalik (RTL): d > 0 berarti halaman ini bergeser ke kanan.
        return Transform(
          alignment: d > 0 ? Alignment.centerLeft : Alignment.centerRight,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(d * 1.3),
          child: Stack(fit: StackFit.passthrough, children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(color: Colors.black.withValues(alpha: d.abs() * 0.45)),
              ),
            ),
          ]),
        );
      },
    );
  }
}

/// Satu baris teks Arab. Bila muat, kata-kata direntangkan rata kanan-kiri
/// seperti cetakan kitab; bila kepanjangan, baris diperkecil agar tetap satu baris.
class Garis extends StatelessWidget {
  const Garis(this.teks, {super.key, required this.gaya, this.rataKananKiri = true});

  final String teks;
  final TextStyle gaya;
  final bool rataKananKiri;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final tp = TextPainter(
        text: TextSpan(text: teks, style: gaya),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout();
      final lebar = tp.width;
      tp.dispose();
      final kata = teks.split(' ');
      if (!rataKananKiri || lebar > box.maxWidth || kata.length < 2) {
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(teks, style: gaya, maxLines: 1)),
        );
      }
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [for (final w in kata) Text(w, style: gaya)],
      );
    });
  }
}
