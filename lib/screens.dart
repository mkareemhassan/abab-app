import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';

const centers = ['بني سويف', 'الواسطى', 'ناصر', 'إهناسيا', 'ببا', 'سمسطا', 'الفشن'];
const shopTypes = ['بقالة', 'مجمدات', 'خضروات', 'صيدلية', 'مستحضرات تجميل'];
const typeIcons = {'منتزه': '🌳', 'بقالة': '🛒', 'مجمدات': '❄️', 'خضروات': '🥬', 'صيدلية': '💊', 'مستحضرات تجميل': '💄'};
// (عنوان القسم، الأنواع)
const groups = [
  ('المطاعم والمنتزهات', ['مطعم', 'منتزه']),
  ('🛒 بقالة', ['بقالة']),
  ('❄️ مجمدات', ['مجمدات']),
  ('🥬 خضروات', ['خضروات']),
  ('💊 صيدليات', ['صيدلية']),
  ('💄 مستحضرات تجميل', ['مستحضرات تجميل']),
];

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// صورة من لينك أو data: URI.
Widget netImg(String? s, {BoxFit fit = BoxFit.cover}) {
  if (s == null || s.isEmpty) return const SizedBox();
  if (s.startsWith('data:')) {
    try {
      return Image.memory(base64Decode(s.split(',').last), fit: fit);
    } catch (_) {
      return const SizedBox();
    }
  }
  final u = s.startsWith('http') ? s : '${Api.origin}/${s.replaceFirst(RegExp(r'^/'), '')}';
  return Image.network(u, fit: fit, errorBuilder: (_, __, ___) => const SizedBox());
}

Widget placeAvatar(Place p) => ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 48,
        height: 48,
        child: (p.logo != null && p.logo!.isNotEmpty)
            ? netImg(p.logo)
            : Center(child: Text(typeIcons[p.type] ?? '🍽️', style: const TextStyle(fontSize: 26))),
      ),
    );

// ---------------- الرئيسية ----------------
class HomeScreen extends StatefulWidget {
  final void Function(Place?) onOrder;
  const HomeScreen({super.key, required this.onOrder});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Place> all = [];
  List<Place>? found;
  bool loading = true;
  Timer? debounce;

  @override
  void initState() {
    super.initState();
    Api.places().then((p) {
      if (mounted) setState(() {
        all = p;
        loading = false;
      });
    });
  }

  void onSearch(String q) {
    debounce?.cancel();
    if (q.trim().isEmpty) return setState(() => found = null);
    debounce = Timer(const Duration(milliseconds: 300), () async {
      final r = await Api.find(q.trim());
      if (mounted) setState(() => found = r);
    });
  }

  void open(Place p) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => PlaceScreen(place: p, onOrder: widget.onOrder)));

  Widget row(Place p) => ListTile(
        leading: placeAvatar(p),
        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text([p.type, p.markaz].where((e) => e.isNotEmpty).join(' · ')),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => open(p),
      );

  @override
  Widget build(BuildContext context) {
    final list = <Widget>[
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0B1F3A), Color(0xFF13335C), Color(0xFF1D4A85)]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(children: [
          const Text('جعان؟ محتاج حاجة؟',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('اطلب أوردرك في أي مركز وتابعه لحد باب البيت',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xE6FFFFFF), fontSize: 14)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.white, foregroundColor: const Color(0xFFFF6B1A)),
              onPressed: () => widget.onOrder(null),
              child: const Text('اكتب أوردرك مباشرة'),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      TextField(
        onChanged: onSearch,
        decoration: const InputDecoration(
            hintText: 'دوّر على مطعم أو مكان', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
      ),
      const SizedBox(height: 12),
    ];
    if (found != null) {
      list.add(found!.isEmpty
          ? const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('مفيش نتايج للبحث ده')))
          : Column(children: found!.map(row).toList()));
    } else if (loading) {
      list.add(const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator())));
    } else {
      for (final g in groups) {
        final items = all.where((p) => g.$2.contains(p.type)).toList();
        if (items.isEmpty) continue;
        list.add(Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(g.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));
        list.addAll(items.map(row));
      }
    }
    list.addAll([
      const SizedBox(height: 16),
      FilledButton(onPressed: () => widget.onOrder(null), child: const Text('✍️ اكتب أوردرك مباشرة')),
    ]);
    return ListView(padding: const EdgeInsets.all(16), children: list);
  }
}

// ---------------- صفحة المكان ----------------
class PlaceScreen extends StatefulWidget {
  final Place place;
  final void Function(Place?) onOrder;
  const PlaceScreen({super.key, required this.place, required this.onOrder});
  @override
  State<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<PlaceScreen> {
  List<String>? menu;

  @override
  void initState() {
    super.initState();
    final p = widget.place;
    if (!shopTypes.contains(p.type) && p.hasMenu) {
      Api.menu(p.id).then((m) {
        if (mounted) setState(() => menu = m);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.place;
    final isShop = shopTypes.contains(p.type);
    return Scaffold(
      appBar: AppBar(title: Text(p.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: SizedBox(width: 96, height: 96, child: placeAvatar(p))),
        if (p.markaz.isNotEmpty) Center(child: Padding(padding: const EdgeInsets.all(8), child: Text(p.markaz))),
        if (isShop)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(p.type == 'صيدلية'
                      ? 'اكتب اسم الدواء أو اللي محتاجه في خانة الأوردر.'
                      : p.type == 'مستحضرات تجميل'
                          ? 'اكتب اللي محتاجه في خانة الأوردر.'
                          : 'اكتب اللي محتاجه في خانة الأوردر (مثال: 2 كيلو طماطم، لبن، عيش) وهنبعتلك السعر والتأكيد.'))),
        if (!isShop && p.hasMenu) ...[
          const Text('المنيو', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (menu == null)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
          else
            for (final m in menu!)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: GestureDetector(
                  onTap: () => showDialog(
                      context: context,
                      builder: (_) => Dialog(child: InteractiveViewer(child: netImg(m, fit: BoxFit.contain)))),
                  child: netImg(m, fit: BoxFit.contain),
                ),
              ),
        ],
        const SizedBox(height: 16),
        FilledButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onOrder(p);
            },
            child: const Text('اطلب من هنا')),
      ]),
    );
  }
}

// ---------------- اطلب ----------------
class OrderScreen extends StatefulWidget {
  final Place? place;
  final void Function(String id, String phone) onDone;
  const OrderScreen({super.key, this.place, required this.onDone});
  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final phone = TextEditingController();
  final text = TextEditingController();
  String? markaz;
  Position? pos;
  bool busy = false;
  String locMsg = '';

  @override
  void initState() {
    super.initState();
    final m = widget.place?.markaz ?? '';
    if (centers.contains(m)) markaz = m;
  }

  Future<bool> getLocation() async {
    setState(() => locMsg = '⏳ بنحدد موقعك...');
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw 'شغّل الـ GPS الأول';
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        throw 'الموقع مرفوض، اسمح بيه من إعدادات التليفون';
      }
      final got = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 12)));
      setState(() {
        pos = got;
        locMsg = '✅ الموقع اتحفظ';
      });
      return true;
    } catch (e) {
      setState(() => locMsg = '❌ ${e is String ? e : 'مقدرناش نحدد موقعك'}');
      return false;
    }
  }

  Future<void> submit() async {
    if (markaz == null) return snack(context, Api.msg('markaz'));
    if (text.text.trim().isEmpty) return snack(context, Api.msg('order'));
    setState(() => busy = true);
    if (pos == null && !await getLocation()) {
      if (mounted) setState(() => busy = false);
      return snack(context, Api.msg('loc'));
    }
    final r = await Api.order(
      phone: phone.text,
      markaz: markaz!,
      order: text.text.trim(),
      placeId: widget.place?.id ?? '',
      lat: pos!.latitude,
      lon: pos!.longitude,
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (r['ok'] == true) {
      final id = r['id'].toString();
      final ph = Api.digits(phone.text);
      (await SharedPreferences.getInstance()).setStringList('last', [id, ph]);
      widget.onDone(id, ph);
    } else {
      snack(context, Api.msg(r['err']));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.place != null)
          Card(child: ListTile(leading: placeAvatar(widget.place!), title: Text('الطلب من: ${widget.place!.name}'))),
        const SizedBox(height: 8),
        TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'رقم موبايلك (01xxxxxxxxx)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: markaz,
          hint: const Text('اختار المركز'),
          items: [for (final c in centers) DropdownMenuItem(value: c, child: Text(c))],
          onChanged: (v) => setState(() => markaz = v),
          decoration: const InputDecoration(labelText: 'المركز', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: text,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'اكتب أوردرك', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
            onPressed: getLocation, icon: const Icon(Icons.my_location), label: const Text('📍 ابعت موقعي (إجباري)')),
        if (locMsg.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(locMsg)),
        const SizedBox(height: 16),
        FilledButton(
            onPressed: busy ? null : submit,
            child: busy
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('ابعت الأوردر')),
      ]);
}

// ---------------- تابع أوردرك ----------------
class TrackScreen extends StatefulWidget {
  final String initialId, initialPhone;
  const TrackScreen({super.key, this.initialId = '', this.initialPhone = ''});
  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  static const steps = ['جديد', 'تم التأكيد', 'في الطريق', 'تم التسليم'];
  static const labels = ['وصل', 'اتأكد', 'في الطريق', 'اتسلّم'];
  final id = TextEditingController();
  final phone = TextEditingController();
  Map<String, dynamic>? r;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    id.text = widget.initialId;
    phone.text = widget.initialPhone;
    if (id.text.isEmpty) {
      SharedPreferences.getInstance().then((p) {
        final l = p.getStringList('last');
        if (l != null && l.length == 2 && mounted) {
          id.text = l[0];
          phone.text = l[1];
        }
      });
    } else {
      check();
    }
  }

  Future<void> check() async {
    setState(() => busy = true);
    final res = await Api.track(id.text.trim(), phone.text);
    if (!mounted) return;
    setState(() => busy = false);
    if (res['ok'] == true) {
      setState(() => r = res);
    } else {
      setState(() => r = null);
      snack(context, Api.msg(res['err']));
    }
  }

  Future<void> cancel() async {
    final sure = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('متأكد إنك عايز تلغي الأوردر؟'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لأ')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('أيوه، الغي')),
              ],
            ));
    if (sure != true) return;
    final x = await Api.cancel(id.text.trim(), phone.text);
    if (!mounted) return;
    if (x['ok'] == true) {
      check();
    } else {
      snack(context, Api.msg(x['err']));
    }
  }

  Widget result() {
    final s = r!['status']?.toString() ?? '';
    if (s == 'ملغي') return const Padding(padding: EdgeInsets.all(16), child: Text('الأوردر ده اتلغى', style: TextStyle(color: Colors.red)));
    final n = steps.indexOf(s);
    final cphone = (r!['cphone'] ?? '').toString();
    final cname = (r!['cname'] ?? '').toString();
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (var i = 0; i < steps.length; i++)
          Column(children: [
            CircleAvatar(
                radius: 16,
                backgroundColor: i <= n ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                child: Text('${i + 1}', style: TextStyle(color: i <= n ? Colors.white : Colors.black54))),
            const SizedBox(height: 4),
            Text(labels[i], style: const TextStyle(fontSize: 12)),
          ]),
      ]),
      const SizedBox(height: 12),
      Text('${r!['markaz'] ?? ''} · ${r!['time'] ?? ''}'),
      if ((r!['place'] ?? '').toString().isNotEmpty) Text('من: ${r!['place']}'),
      const SizedBox(height: 8),
      if (cphone.isNotEmpty) ...[
        Text('رقم المندوب${cname.isNotEmpty ? ' ($cname)' : ''}: $cphone'),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextButton.icon(
              onPressed: () => launchUrl(Uri.parse('tel:$cphone')), icon: const Icon(Icons.call), label: const Text('اتصال')),
          TextButton.icon(
              onPressed: () => launchUrl(Uri.parse('https://wa.me/2$cphone'), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.chat),
              label: const Text('واتساب')),
        ]),
      ] else
        Text(s == 'جديد'
            ? 'رقم المندوب هيظهر هنا بعد ما الأوردر يتأكد ويتحدد مندوب'
            : 'لسه مفيش مندوب متعيّن على الأوردر.'),
      const SizedBox(height: 8),
      if (s == 'جديد')
        OutlinedButton(onPressed: cancel, child: const Text('إلغاء الأوردر', style: TextStyle(color: Colors.red)))
      else
        const Text('الأوردر اتأكد ومينفعش يتلغي'),
    ]);
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
            controller: id,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'رقم الأوردر', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'رقم موبايلك', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        FilledButton(onPressed: busy ? null : check, child: const Text('اعرف حالة الأوردر')),
        const SizedBox(height: 16),
        if (r != null) result(),
      ]);
}
