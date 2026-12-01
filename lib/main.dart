import 'package:flutter/material.dart';
import 'api.dart';
import 'screens.dart';
// -------- ثيم ع الباب: نفس ستايل السايت --------
import 'package:google_fonts/google_fonts.dart';

const kOrange = Color(0xFFFF6B1A);
const kOrange2 = Color(0xFFFF8A3D);
const kNavy = Color(0xFF0B1F3A);
const kBg = Color(0xFFFFF7EE);
const kMuted = Color(0xFF7A6F60);
const kBorder = Color(0xFFEADFCE);
const kInputBg = Color(0xFFFFFDF9);

ThemeData ababTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: kOrange, primary: kOrange, secondary: kNavy, surface: Colors.white),
  );
  final r14 = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: kBorder, width: 2));
  return base.copyWith(
    scaffoldBackgroundColor: kBg,
    textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
    appBarTheme: AppBarTheme(
      backgroundColor: kNavy,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cairo(
          color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 3,
      shadowColor: kNavy.withOpacity(.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(top: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kInputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: r14,
      enabledBorder: r14,
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kOrange, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kOrange,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kOrange,
        side: const BorderSide(color: kOrange, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
          foregroundColor: kMuted,
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
    ),
    snackBarTheme:
        const SnackBarThemeData(backgroundColor: kNavy, behavior: SnackBarBehavior.floating),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: kOrange),
  );
}


void main() => runApp(const AbabApp());

class AbabApp extends StatelessWidget {
  const AbabApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ع الباب',
        debugShowCheckedModeBanner: false,
        theme: ababTheme(),
        builder: (context, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Shell(),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  Place? place;
  String lastId = '', lastPhone = '';

  void startOrder(Place? p) => setState(() {
        place = p;
        tab = 1;
      });

  void orderDone(String id, String phone) => setState(() {
        lastId = id;
        lastPhone = phone;
        place = null;
        tab = 2;
      });

  Widget _navBtn(int i, IconData icon, String label) {
    final on = tab == i;
    final c = on ? kOrange : kNavy;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() {
          if (i == 1) place = null;
          tab = i;
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: c),
            Text(label, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('ع الباب 🚚')),
        body: IndexedStack(index: tab, children: [
          HomeScreen(onOrder: startOrder),
          OrderScreen(key: ValueKey(place?.id ?? 'free'), place: place, onDone: orderDone),
          TrackScreen(key: ValueKey('$lastId$lastPhone'), initialId: lastId, initialPhone: lastPhone),
        ]),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [BoxShadow(color: kNavy.withOpacity(.18), blurRadius: 24, offset: const Offset(0, 6))],
            ),
            child: Row(children: [
              _navBtn(0, Icons.home_outlined, 'الرئيسية'),
              _navBtn(1, Icons.edit_note, 'اطلب'),
              _navBtn(2, Icons.local_shipping_outlined, 'تابع أوردرك'),
            ]),
          ),
        ),
      );
}
