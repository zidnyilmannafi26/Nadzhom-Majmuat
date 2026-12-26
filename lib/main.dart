import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kitab.dart';
import 'reader.dart';

void main() => runApp(const NadzhomApp());

/// Aksen kuning hanya untuk menu awal; isi kitab tetap hitam-putih.
const kKuning = Color(0xFFF2C230);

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
      body: SafeArea(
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
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                  children: [
                    const Text(
                      'مَجْمُوْعَةُ النَّظْمِ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'Amiri', fontSize: 40, height: 1.4),
                    ),
                    const Text(
                      "MAJMU'AT NADZHOM",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, letterSpacing: 4, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 18),
                    const _GarisGanda(),
                    const SizedBox(height: 18),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(color: kKuning, borderRadius: BorderRadius.circular(20)),
                        child: const Text('Pilih kitab',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (daftar == null)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else
                      for (final k in daftar)
                        _KartuKitab(
                          kitab: k,
                          terakhir: _prefs?.getInt('hal_${k.id}'),
                          onTap: () => _buka(k),
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GarisGanda extends StatelessWidget {
  const _GarisGanda();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(height: 4, color: kKuning),
      const SizedBox(height: 3),
      Container(height: 0.6, color: Colors.black),
    ]);
  }
}

class _KartuKitab extends StatelessWidget {
  const _KartuKitab({required this.kitab, required this.terakhir, required this.onTap});

  final Kitab kitab;
  final int? terakhir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: const RoundedRectangleBorder(side: BorderSide(color: Colors.black, width: 1.2)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 0, 12),
            child: Row(
              children: [
                const Icon(Icons.chevron_left, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kitab.nama,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(kitab.keterangan,
                          style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      if (terakhir != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Terakhir dibaca: hal. $terakhir',
                              style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                        ),
                    ],
                  ),
                ),
                Text(
                  kitab.namaAr,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 26, height: 1.5),
                ),
                const SizedBox(width: 14),
                Container(width: 6, height: 56, color: kKuning),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
