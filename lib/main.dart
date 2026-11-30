import 'package:flutter/material.dart';
import 'api.dart';
import 'screens.dart';

void main() => runApp(const AbabApp());

class AbabApp extends StatelessWidget {
  const AbabApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ع الباب',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B1F3A)),
        ),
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

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('ع الباب 🚚')),
        body: IndexedStack(index: tab, children: [
          HomeScreen(onOrder: startOrder),
          OrderScreen(key: ValueKey(place?.id ?? 'free'), place: place, onDone: orderDone),
          TrackScreen(key: ValueKey('$lastId$lastPhone'), initialId: lastId, initialPhone: lastPhone),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() {
            if (i == 1) place = null;
            tab = i;
          }),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.edit_note), label: 'اطلب'),
            NavigationDestination(icon: Icon(Icons.local_shipping_outlined), label: 'تابع أوردرك'),
          ],
        ),
      );
}
