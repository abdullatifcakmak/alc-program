import 'dart:convert';

import 'package:html/parser.dart' as html;

import '../metin_araclari.dart';
import 'kaynak_temeli.dart';

/// Sayfadaki schema.org `JobPosting` (JSON-LD) bilgisinden ilan çıkarır; yoksa null.
/// Çoğu ilan sitesi bunu arama motorları için sayfaya koyar; "Bağlantıdan doldur" ve
/// ilan ayrıntısı okuyan kaynaklar bunu kullanır.
HamIlan? jsonLdIlani(String govde, {required String baglanti}) {
  final belge = html.parse(govde);
  for (final s in belge.querySelectorAll('script[type="application/ld+json"]')) {
    final veri = _jsonCoz(s.text);
    if (veri == null) continue;
    final ilan = _ilaniBul(veri);
    if (ilan != null) return _ilanYap(ilan, baglanti);
  }
  return null;
}

/// Bazı siteler metin içinde ham satır sonu bırakıyor; JSON'u bozmadan boşluğa çevrilir.
Object? _jsonCoz(String metin) {
  for (final t in [metin, metin.replaceAll(RegExp(r'[\r\n\t]+'), ' ')]) {
    try {
      return jsonDecode(t.trim());
    } on FormatException {
      continue;
    }
  }
  return null;
}

Map<String, dynamic>? _ilaniBul(Object? v) {
  if (v is List) {
    for (final x in v) {
      final i = _ilaniBul(x);
      if (i != null) return i;
    }
  } else if (v is Map<String, dynamic>) {
    final tur = v['@type'];
    if (tur == 'JobPosting' || (tur is List && tur.contains('JobPosting'))) return v;
    if (v['@graph'] != null) return _ilaniBul(v['@graph']);
  }
  return null;
}

String _metin(Object? v) => v == null ? '' : MetinAraclari.htmlMetne('$v');

HamIlan _ilanYap(Map<String, dynamic> j, String baglanti) {
  final org = j['hiringOrganization'];
  final firma = org is Map ? _metin(org['name']) : _metin(org);

  final yerler = <String>[];
  for (final yer in _liste(j['jobLocation'])) {
    if (yer is! Map) continue;
    for (final a in _liste(yer['address'])) {
      if (a is Map) {
        final parca = [a['addressLocality'], a['addressRegion'], a['addressCountry']]
            .map((e) => e is Map ? '${e['name'] ?? ''}' : '${e ?? ''}')
            .expand((e) => e.split(','))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty);
        for (final p in parca) {
          if (!yerler.contains(p)) yerler.add(p);
        }
      } else if (a is String && a.trim().isNotEmpty) {
        yerler.add(a.trim());
      }
    }
  }

  final uzaktan = '${j['jobLocationType'] ?? ''}'.toUpperCase().contains('TELECOMMUTE');

  // Açıklama bazen HTML, bazen kaçışlı HTML ("&lt;br /&gt;"): iki kez düz metne çevrilir.
  final aciklama = MetinAraclari.htmlMetne(MetinAraclari.htmlMetne('${j['description'] ?? ''}'));

  return HamIlan(
    kaynakIlanId: baglanti,
    baslik: _metin(j['title']),
    firma: firma,
    konum: yerler.join(', '),
    calismaSekli: uzaktan ? 'uzaktan' : '',
    baglanti: baglanti,
    aciklama: aciklama,
    maas: _maas(j['baseSalary']),
    etiketler: etiketListesi(j['employmentType']),
    yayinTarihi: isoTarih(j['datePosted']),
  );
}

List<Object?> _liste(Object? v) => v is List ? v : (v == null ? const [] : [v]);

String _maas(Object? v) {
  if (v is! Map) return '';
  final para = switch ('${v['currency'] ?? ''}') {
    'TRY' => '₺',
    'EUR' => '€',
    'GBP' => '£',
    'USD' => r'$',
    _ => '',
  };
  final deger = v['value'];
  if (deger is! Map) return '';
  final donem = switch ('${deger['unitText'] ?? ''}'.toUpperCase()) {
    'MONTH' => 'ay',
    'HOUR' => 'saat',
    _ => 'yıl',
  };
  final m = maasMetni(deger['minValue'] ?? deger['value'], deger['maxValue'], para: para.isEmpty ? r'$' : para, donem: donem);
  return m;
}
