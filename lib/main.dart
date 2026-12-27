import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kitab.dart';
import 'reader.dart';

void main() => runApp(const NadzhomApp());


class NadzhomApp extends StatelessWidget {
  const NadzhomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Majmu'at Nadzhom",
      debugShowCheckedModeBanner: false,
      // Izinkan geser halaman dengan mouse juga (web / laptop).
      scrollBehavior: const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet()),
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
          secondary: Colors.black,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const MenuAwal(),
    );
  }
}

class MenuAwal extends StatefulWidget {
  const MenuAwal({super.key});

  @override
  State<MenuAwal> createState() => _MenuAwalState();
}

class _MenuAwalState extends State<MenuAwal> {
  late final Future<List<Kitab>> _kitab = Kitab.muatSemua();
  SharedPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) => setState(() => _prefs = p));
  }

  Future<void> _buka(Kitab k) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => Pembaca(kitab: k)),
    );
    setState(() {}); // segarkan "terakhir dibaca"
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        // Latar kuning muda bergradasi lembut ke krem, hanya di menu awal.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE27A), Color(0xFFFFF1B8), Color(0xFFFFFAE6)],
            stops: [0, 0.38, 1],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<List<Kitab>>(
            future: _kitab,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Gagal memuat kitab: ${snap.error}'));
              }
              final daftar = snap.data;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 36, 20, 28),
                    children: [
                      const Text(
                        'مَجْمُوْعَةُ النَّظْمِ',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: 'Amiri', fontSize: 42, height: 1.4, color: Color(0xFF1A1A1A)),
                      ),
                      const Text(
                        "MAJMU'AT NADZHOM",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, letterSpacing: 5, fontWeight: FontWeight.w700, color: Color(0xFF3D3300)),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Kitab nadzhom pesantren untuk hafalan',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Color(0xFF6B5B1E)),
                      ),
                      const SizedBox(height: 22),
                      const _GarisGanda(),
                      const SizedBox(height: 22),
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 10),
                        child: Text('PILIH KITAB',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2, color: Color(0xFF3D3300))),
                      ),
                      if (daftar == null)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else
                        for (var i = 0; i < daftar.length; i++)
                          _KartuKitab(
                            nomor: i + 1,
                            kitab: daftar[i],
                            terakhir: _prefs?.getInt('hal_${daftar[i].id}'),
                            onTap: () => _buka(daftar[i]),
                          ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GarisGanda extends StatelessWidget {
  const _GarisGanda();

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Container(height: 1, color: const Color(0xFF3D3300))),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Text('❖', style: TextStyle(fontSize: 12, color: Color(0xFF3D3300))),
      ),
      Expanded(child: Container(height: 1, color: const Color(0xFF3D3300))),
    ]);
  }
}

class _KartuKitab extends StatelessWidget {
  const _KartuKitab({required this.nomor, required this.kitab, required this.terakhir, required this.onTap});

  final int nomor;
  final Kitab kitab;
  final int? terakhir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x1F7A5C00), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF1A1A1A), width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: const Color(0x33FFD23F),
            highlightColor: const Color(0x1AFFD23F),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: Color(0xFFFFE680), shape: BoxShape.circle),
                    child: Text(angkaArab(nomor),
                        style: const TextStyle(fontFamily: 'Amiri', fontSize: 17, fontWeight: FontWeight.w700, height: 1.1)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kitab.nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                        if (kitab.pengarang.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            kitab.pengarang,
                            style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: Color(0xFF5C5338)),
                          ),
                        ],
                        if (kitab.bidang.isNotEmpty || terakhir != null) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (kitab.bidang.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF8DC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0x406B5B1E), width: 0.8),
                                  ),
                                  child: Text(
                                    kitab.bidang,
                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: Color(0xFF6B5B1E)),
                                  ),
                                ),
                              if (terakhir != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: const Color(0xFFFFE680), borderRadius: BorderRadius.circular(6)),
                                  child: Text('Lanjut hal. $terakhir',
                                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF3D3300))),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    kitab.namaAr,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: 'Amiri', fontSize: 26, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
