import 'dart:convert';
import 'dart:isolate';

import 'package:xml/xml.dart';

import '../metin_araclari.dart';
import 'kaynak_temeli.dart';

/// Gövdeyi indirir, ayrı iş parçacığında çözümler (büyük yanıtlarda arayüz donmasın).
Future<List<HamIlan>> _indirVeCozumle(TaramaBaglami b, Uri adres, String ad, List<HamIlan> Function(String) cozumle) async {
  final govde = await sayfaGetir(b.istemci, adres);
  try {
    return await Isolate.run(() => cozumle(govde), debugName: ad);
  } catch (e) {
    throw KaynakHatasi('$ad yanıtı okunamadı: $e');
  }
}

/// Remotive açık API'si. Koşulları: günde en fazla 4 istek, kaynak adı ve bağlantısı gösterilmeli.
class RemotiveKaynagi extends IlanKaynagi {
  const RemotiveKaynagi();

  @override
  String get kimlik => 'remotive';
  @override
  String get ad => 'Remotive';
  @override
  String get aciklama => 'Uzaktan yazılım ilanları (İngilizce). En sık 6 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 6);

  static final adres = Uri.parse('https://remotive.com/api/remote-jobs?category=software-dev');

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) => _indirVeCozumle(b, adres, ad, cozumle);

  static List<HamIlan> cozumle(String govde) {
    final veri = jsonDecode(govde) as Map<String, dynamic>;
    return [
      for (final j in (veri['jobs'] as List? ?? const []).cast<Map<String, dynamic>>())
        HamIlan(
          kaynakIlanId: '${j['id']}',
          baslik: '${j['title'] ?? ''}'.trim(),
          firma: '${j['company_name'] ?? ''}'.trim(),
          konum: '${j['candidate_required_location'] ?? ''}'.trim(),
          calismaSekli: 'uzaktan',
          baglanti: '${j['url'] ?? ''}',
          aciklama: MetinAraclari.htmlMetne('${j['description'] ?? ''}'),
          maas: '${j['salary'] ?? ''}'.trim(),
          etiketler: etiketListesi(j['tags']),
          yayinTarihi: isoTarih(j['publication_date']),
        ),
    ];
  }
}

/// Remote OK açık API'si. Koşulları: kaynak adı ve bağlantısı gösterilmeli. İlk öğe yasal nottur.
class RemoteOkKaynagi extends IlanKaynagi {
  const RemoteOkKaynagi();

  @override
  String get kimlik => 'remoteok';
  @override
  String get ad => 'Remote OK';
  @override
  String get aciklama => 'Uzaktan ilanlar (İngilizce). En sık 3 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 3);

  static final adres = Uri.parse('https://remoteok.com/api');

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) => _indirVeCozumle(b, adres, ad, cozumle);

  static List<HamIlan> cozumle(String govde) {
    final veri = jsonDecode(govde) as List;
    return [
      for (final j in veri.whereType<Map<String, dynamic>>().where((j) => j['id'] != null && j['position'] != null))
        HamIlan(
          kaynakIlanId: '${j['id']}',
          baslik: '${j['position']}'.trim(),
          firma: '${j['company'] ?? ''}'.trim(),
          konum: '${j['location'] ?? ''}'.trim(),
          calismaSekli: 'uzaktan',
          baglanti: '${j['url'] ?? ''}',
          aciklama: MetinAraclari.htmlMetne('${j['description'] ?? ''}'),
          maas: maasMetni(j['salary_min'], j['salary_max']),
          etiketler: etiketListesi(j['tags']),
          yayinTarihi: isoTarih(j['date']),
        ),
    ];
  }
}

/// We Work Remotely RSS akışları (full-stack, back-end, front-end).
class WwrKaynagi extends IlanKaynagi {
  const WwrKaynagi();

  @override
  String get kimlik => 'wwr';
  @override
  String get ad => 'We Work Remotely';
  @override
  String get aciklama => 'Uzaktan full-stack, back-end ve front-end ilanları (İngilizce). En sık 3 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 3);

  static const kategoriler = ['remote-full-stack-programming-jobs', 'remote-back-end-programming-jobs', 'remote-front-end-programming-jobs'];

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) async {
    final sonuc = <String, HamIlan>{};
    for (final (i, k) in kategoriler.indexed) {
      if (i > 0) await b.nazikBekle(enAz: 800, enCok: 1600);
      final l = await _indirVeCozumle(b, Uri.parse('https://weworkremotely.com/categories/$k.rss'), ad, cozumle);
      for (final x in l) {
        sonuc[x.kaynakIlanId] = x;
      }
    }
    return sonuc.values.toList();
  }

  static List<HamIlan> cozumle(String govde) {
    final belge = XmlDocument.parse(govde);
    String alan(XmlElement e, String ad) => e.getElement(ad)?.innerText.trim() ?? '';
    return [
      for (final e in belge.findAllElements('item'))
        () {
          // Başlık "Firma: Pozisyon" biçiminde.
          final tam = alan(e, 'title');
          final ayrac = tam.indexOf(': ');
          final baglanti = alan(e, 'link').isNotEmpty ? alan(e, 'link') : alan(e, 'guid');
          return HamIlan(
            kaynakIlanId: baglanti,
            baslik: ayrac > 0 ? tam.substring(ayrac + 2) : tam,
            firma: ayrac > 0 ? tam.substring(0, ayrac) : '',
            konum: alan(e, 'region'),
            calismaSekli: 'uzaktan',
            baglanti: baglanti,
            aciklama: MetinAraclari.htmlMetne(alan(e, 'description')),
            etiketler: etiketListesi(alan(e, 'skills')),
            yayinTarihi: rssTarihi(alan(e, 'pubDate')),
          );
        }(),
    ];
  }
}

/// "Wed, 02 Dec 2026 13:40:20 +0000" → UTC tarih.
DateTime? rssTarihi(String s) {
  const aylar = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  final m = RegExp(r'(\d{1,2}) ([A-Za-z]{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2})').firstMatch(s);
  if (m == null) return null;
  final ay = aylar.indexOf(m.group(2)!.toLowerCase()) + 1;
  if (ay == 0) return null;
  return DateTime.utc(int.parse(m.group(3)!), ay, int.parse(m.group(1)!), int.parse(m.group(4)!), int.parse(m.group(5)!), int.parse(m.group(6)!));
}

/// Jobicy açık API'si (`/api/jobs`). Koşulları: kaynak adı ve bağlantısı gösterilmeli, başvuru ilan bağlantısından.
class JobicyKaynagi extends IlanKaynagi {
  const JobicyKaynagi();

  @override
  String get kimlik => 'jobicy';
  @override
  String get ad => 'Jobicy';
  @override
  String get aciklama => 'Uzaktan ilanlar (İngilizce). En sık 3 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 3);

  static final adres = Uri.parse('https://jobicy.com/api/jobs?count=100');

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) => _indirVeCozumle(b, adres, ad, cozumle);

  static List<HamIlan> cozumle(String govde) {
    final veri = jsonDecode(govde) as Map<String, dynamic>;
    return [
      for (final j in (veri['jobs'] as List? ?? const []).cast<Map<String, dynamic>>())
        HamIlan(
          kaynakIlanId: '${j['id']}',
          baslik: MetinAraclari.htmlMetne('${j['jobTitle'] ?? ''}'),
          firma: '${j['companyName'] ?? ''}'.trim(),
          konum: '${j['jobGeo'] ?? ''}'.trim(),
          calismaSekli: 'uzaktan',
          baglanti: '${j['url'] ?? ''}',
          aciklama: MetinAraclari.htmlMetne('${j['jobDescription'] ?? j['jobExcerpt'] ?? ''}'),
          maas: maasMetni(
            j['salaryMin'],
            j['salaryMax'],
            para: switch ('${j['salaryCurrency'] ?? 'USD'}') {
              'EUR' => '€',
              'GBP' => '£',
              _ => r'$',
            },
            donem: '${j['salaryPeriod']}' == 'monthly' ? 'ay' : 'yıl',
          ),
          etiketler: [...etiketListesi(j['jobLevel']), ...etiketListesi(j['jobType'])],
          yayinTarihi: isoTarih(j['pubDate']),
        ),
    ];
  }
}
