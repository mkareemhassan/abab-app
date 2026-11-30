import 'dart:convert';
import 'package:http/http.dart' as http;

/// نفس الـ endpoint بتاع الموقع: POST /api بجسم JSON فيه action.
class Api {
  static const origin = 'https://bns-delivery.pages.dev';

  static const errors = {
    'place': 'المكان ده مش متاح دلوقتي، اختار مكان تاني',
    'phone': 'رقم الموبايل لازم يبدأ بـ 01 ويكون 11 رقم',
    'markaz': 'اختار المركز',
    'order': 'اكتب الأوردر',
    'rate': 'طلبات كتير، جرّب بعد شوية',
    'nf': 'مفيش أوردر بالبيانات دي، راجع الرقم',
    'net': 'في مشكلة في الاتصال، جرّب تاني',
    'loc': 'لازم تفعّل الموقع وتسمح بتحديد مكانك عشان نوصلك',
    'locked': 'الأوردر اتأكد ومينفعش يتلغي',
  };
  static String msg(dynamic e) => errors[e] ?? errors['net']!;

  /// يشيل أي حاجة مش رقم ويحوّل الأرقام العربي لإنجليزي.
  static String digits(String s) => s
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 1632}')
      .replaceAll(RegExp(r'\D'), '');

  static Future<Map<String, dynamic>> _post(Map<String, dynamic> o) async {
    try {
      final r = await http
          .post(Uri.parse('$origin/api'),
              headers: {'Content-Type': 'text/plain;charset=utf-8'}, body: jsonEncode(o))
          .timeout(const Duration(seconds: 20));
      return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      return {'ok': false, 'err': 'net'};
    }
  }

  static Future<List<Place>> places() async {
    final r = await _post({'action': 'places'});
    if (r['ok'] != true || r['places'] == null) return [];
    return [for (final p in r['places']) Place.fromJson(p)];
  }

  static Future<List<Place>> find(String q) async {
    final r = await _post({'action': 'find', 'q': q});
    if (r['ok'] != true || r['places'] == null) return [];
    return [for (final p in r['places']) Place.fromJson(p)];
  }

  static Future<List<String>> menu(String id) async {
    final r = await _post({'action': 'menu', 'id': id});
    if (r['ok'] != true || r['imgs'] == null) return [];
    return [for (final x in r['imgs']) x['img'].toString()];
  }

  static Future<Map<String, dynamic>> order({
    required String phone,
    required String markaz,
    required String order,
    required String placeId,
    required double lat,
    required double lon,
  }) =>
      _post({
        'action': 'order',
        'phone': digits(phone),
        'markaz': markaz,
        'order': order,
        'place': placeId,
        'website': '', // honeypot ضد البوتات، لازم يفضل فاضي
        'lat': lat,
        'lon': lon,
      });

  static Future<Map<String, dynamic>> track(String id, String phone) =>
      _post({'action': 'track', 'id': id, 'phone': digits(phone)});

  static Future<Map<String, dynamic>> cancel(String id, String phone) =>
      _post({'action': 'cancel', 'id': id, 'phone': digits(phone)});
}

class Place {
  final String id, name, type, markaz;
  final String? logo;
  final bool hasMenu;
  Place({required this.id, required this.name, required this.type, required this.markaz, this.logo, required this.hasMenu});

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        id: j['id'].toString(),
        name: (j['name'] ?? '').toString(),
        type: (j['type'] ?? '').toString(),
        markaz: (j['markaz'] ?? '').toString(),
        logo: j['logo']?.toString(),
        hasMenu: j['hasMenu'] == true || j['hasMenu'] == 1,
      );
}
