import 'dart:convert';
import 'dart:isolate';

import '../metin_araclari.dart';
import 'kaynak_temeli.dart';

/// Hacker News "Ask HN: Who is hiring?" aylık konusu (Algolia'nın açık HN API'si).
/// Her üst düzey yorum bir ilandır; ilk satır genellikle "Firma | Pozisyon | Yer | REMOTE | Maaş".
class HnKaynagi extends IlanKaynagi {
  const HnKaynagi();

  @override
  String get kimlik => 'hn';
  @override
  String get ad => 'HN Who is hiring';
  @override
  String get aciklama => 'Hacker News aylık "Who is hiring" konusu; uzaktan ve yerinde, ilanlarda e-posta sık. En sık 12 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 12);

  static final aramaAdresi = Uri.parse('https://hn.algolia.com/api/v1/search_by_date?tags=story,author_whoishiring&hitsPerPage=5');
  static Uri konuAdresi(String id) => Uri.parse('https://hn.algolia.com/api/v1/items/$id');

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) async {
    final id = sonKonu(await sayfaGetir(b.istemci, aramaAdresi));
    if (id == null) throw const KaynakHatasi('Bu ayın "Who is hiring?" konusu bulunamadı.');
    await b.nazikBekle(enAz: 500, enCok: 1000);
    b.ilerleme?.call('HN: konu okunuyor');
    final govde = await sayfaGetir(b.istemci, konuAdresi(id), zamanAsimi: const Duration(seconds: 60));
    try {
      return await Isolate.run(() => konuyuCozumle(govde), debugName: 'hn');
    } catch (e) {
      throw KaynakHatasi('HN yanıtı okunamadı: $e');
    }
  }

  /// En yeni "Who is hiring?" konusunun numarası.
  static String? sonKonu(String govde) {
    final veri = jsonDecode(govde) as Map<String, dynamic>;
    for (final h in (veri['hits'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      if ('${h['title']}'.toLowerCase().contains('who is hiring')) return '${h['objectID']}';
    }
    return null;
  }

  static final _uzaktan = RegExp(r'\bremote\b', caseSensitive: false);
  static final _hibrit = RegExp(r'\bhybrid\b', caseSensitive: false);
  static final _yerinde = RegExp(r'\b(on-?site|in-office|onsite)\b', caseSensitive: false);
  static final _maas = RegExp(r'[$€£]\s?\d|\d+\s?k\b', caseSensitive: false);
  static final _rol = RegExp(r'engineer|developer|programmer|architect|devops|sre\b|cto|lead|full[ -]?stack|backend|frontend|mobile|scientist|designer', caseSensitive: false);
  static final _calismaTuru = RegExp(r'^(full[ -]?time|part[ -]?time|contract(or)?|intern(ship)?|visa|equity)\b', caseSensitive: false);

  /// Yalnızca çalışma şekli yazan parça ("REMOTE", "ONSITE"): konum sayılmaz.
  static final _yalnizSekil = RegExp(r'^(remote|onsite|on-site|hybrid|in-office)( only)?$', caseSensitive: false);

  static List<HamIlan> konuyuCozumle(String govde) {
    final veri = jsonDecode(govde) as Map<String, dynamic>;
    final sonuc = <HamIlan>[];
    for (final c in (veri['children'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      final ham = '${c['text'] ?? ''}';
      if (ham.trim().isEmpty) continue; // silinmiş yorum
      final metin = MetinAraclari.htmlMetne(ham);
      // İlk paragraf başlık satırıdır.
      final ilkHam = ham.split(RegExp(r'<p>', caseSensitive: false)).first;
      final ilk = MetinAraclari.htmlMetne(ilkHam).replaceAll('\n', ' ');
      final parcalar = ilk.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (parcalar.length < 2) continue; // biçime uymayan (soru, yorum) atlanır

      // Sıra her ilanda aynı değil ("ONSITE | Firma | …", "Pozisyon | Firma | …"): firma, pozisyon ya da
      // çalışma şekli olmayan ilk parçadır; pozisyon, rol kelimesi geçen ilk parça.
      final adaylar = parcalar.where((p) => !_yalnizSekil.hasMatch(p)).toList();
      if (adaylar.isEmpty) continue;
      final rolIlk = _rol.hasMatch(adaylar.first) && adaylar.length > 1 && !_rol.hasMatch(adaylar[1]);
      final firma = rolIlk ? adaylar[1] : adaylar.first;
      final kalan = parcalar.where((p) => p != firma).toList();
      final baslik = kalan.firstWhere((p) => _rol.hasMatch(p), orElse: () => 'Birden çok pozisyon');
      String? konum;
      final maas = <String>[];
      for (final p in kalan) {
        if (p == baslik) continue;
        if (_maas.hasMatch(p)) {
          maas.add(p);
        } else if (konum == null && !p.contains('http') && !_calismaTuru.hasMatch(p) && !_yalnizSekil.hasMatch(p) && p.length <= 80) {
          konum = p;
        }
      }
      final sekil = _uzaktan.hasMatch(ilk)
          ? 'uzaktan'
          : _hibrit.hasMatch(ilk)
          ? 'hibrit'
          : _yerinde.hasMatch(ilk)
          ? 'yerinde'
          : '';

      sonuc.add(
        HamIlan(
          kaynakIlanId: '${c['id']}',
          baslik: baslik.length > 120 ? '${baslik.substring(0, 117)}…' : baslik,
          firma: firma.length > 80 ? '${firma.substring(0, 77)}…' : firma,
          konum: konum ?? '',
          calismaSekli: sekil,
          baglanti: 'https://news.ycombinator.com/item?id=${c['id']}',
          aciklama: metin,
          maas: maas.join(' · '),
          yayinTarihi: isoTarih(c['created_at']),
        ),
      );
    }
    return sonuc;
  }
}
