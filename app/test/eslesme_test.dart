import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/features/kariyer/ilanlar/eslesme.dart';
import 'package:alc_program/features/kariyer/ilanlar/metin_araclari.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:flutter_test/flutter_test.dart';

Profil _profil({List<String> sekiller = const ['yerinde', 'hibrit', 'uzaktan']}) => Profil(
  id: 1,
  adSoyad: 'Deniz Yılmaz',
  unvan: '',
  eposta: '',
  telefon: '',
  konum: '',
  github: '',
  linkedin: '',
  webSitesi: '',
  ozetTr: '',
  ozetEn: '',
  hedefRoller: const ['Full Stack Developer'],
  calismaSekilleri: sekiller,
  sehirler: const [],
  sehirDegistirmeyeAcik: true,
  cvTr: '',
  cvEn: '',
);

const _beceriler = [
  Beceri(id: 1, ad: 'Flutter', seviye: 3, esAnlamlilar: [], sira: 0),
  Beceri(id: 2, ad: 'NestJS', seviye: 3, esAnlamlilar: ['Nest.js'], sira: 1),
  Beceri(id: 3, ad: 'Laravel', seviye: 3, esAnlamlilar: [], sira: 2),
  Beceri(id: 4, ad: 'PostgreSQL', seviye: 3, esAnlamlilar: ['Postgres'], sira: 3),
  Beceri(id: 5, ad: 'Java', seviye: 1, esAnlamlilar: [], sira: 4),
];

EslesmeHesaplayici _hesap({Profil? profil, List<Beceri> beceriler = _beceriler}) =>
    EslesmeHesaplayici(profil: profil ?? _profil(), beceriler: beceriler);

void main() {
  group('eşleşme puanı', () {
    test('profile uyan junior uzaktan ilan yüksek puan alır ve nedeni yazılır', () {
      final s = _hesap().hesapla(
        const IlanMetni(
          baslik: 'Junior Flutter Developer',
          aciklama: 'We use Flutter and NestJS with Postgres. Remote position.',
          calismaSekli: 'uzaktan',
        ),
      );
      expect(s.eslesenler, ['Flutter', 'NestJS', 'PostgreSQL']);
      expect(s.eksikler, isEmpty);
      expect(s.kidem, 'junior');
      expect(s.calismaSekli, CalismaSekli.uzaktan);
      expect(s.puan, greaterThanOrEqualTo(90));
      expect(s.neden, 'Flutter, NestJS, PostgreSQL eşleşti · Junior / yeni mezun · Uzaktan');
    });

    test('eksik teknolojiler ve deneyim yılı puanı düşürür', () {
      final iyi = _hesap().hesapla(const IlanMetni(baslik: 'Backend Developer', aciklama: 'Laravel and PostgreSQL.'));
      final zor = _hesap().hesapla(
        const IlanMetni(
          baslik: 'Senior Backend Engineer',
          aciklama: 'Laravel, Kubernetes, Kafka and Go. At least 5 years of experience required.',
        ),
      );
      expect(zor.eksikler, containsAll(['Kubernetes', 'Kafka', 'Go']));
      expect(zor.deneyimYili, 5);
      expect(zor.puan, lessThan(iyi.puan));
      expect(zor.neden, contains('eksik: '));
      expect(zor.neden, contains('5+ yıl istiyor'));
    });

    test('Java, JavaScript\'in; Go, Google\'ın içinde bulunmaz', () {
      final s = _hesap().hesapla(const IlanMetni(baslik: 'Frontend Developer', aciklama: 'JavaScript at Google scale.'));
      expect(s.eslesenler, isNot(contains('Java')));
      expect(s.eksikler, contains('JavaScript'));
      expect(s.eksikler, isNot(contains('Go')));
    });

    test('başka yazılışla (Nest.js) geçen beceri eşleşir ve eksik sayılmaz', () {
      final s = _hesap().hesapla(const IlanMetni(baslik: 'Node developer', aciklama: 'Our API runs on Nest.js'));
      expect(s.eslesenler, contains('NestJS'));
      expect(s.eksikler, isNot(contains('NestJS')));
    });

    test('Türkçe ilanda deneyim yılı ve hibrit çalışma anlaşılır', () {
      final s = _hesap().hesapla(
        const IlanMetni(baslik: 'Yazılım Geliştirici', aciklama: 'En az 3 yıl deneyimli, Laravel bilen, hibrit çalışacak arkadaş arıyoruz.'),
      );
      expect(s.deneyimYili, 3);
      expect(s.calismaSekli, CalismaSekli.hibrit);
    });

    test('şirket yaşı gibi deneyim dışı yıllar sayılmaz', () {
      final s = _hesap().hesapla(const IlanMetni(baslik: 'Flutter Developer', aciklama: 'We have been building products for 12 years.'));
      expect(s.deneyimYili, isNull);
    });

    test('yalnızca ABD\'den başvurulabilen ilan 25 puanı geçmez', () {
      final s = _hesap().hesapla(
        const IlanMetni(baslik: 'Junior Flutter Developer', aciklama: 'Flutter, NestJS. US only, remote.', calismaSekli: 'uzaktan'),
      );
      expect(s.konumKisiti, 'Yalnızca ABD');
      expect(s.puan, lessThanOrEqualTo(25));
      expect(s.neden, contains('Yalnızca ABD'));
    });

    test('profilde seçilmeyen çalışma şekli puanı düşürür', () {
      final yalnizUzaktan = _hesap(profil: _profil(sekiller: ['uzaktan']));
      const ilan = IlanMetni(baslik: 'Flutter Developer', aciklama: 'Flutter', calismaSekli: 'yerinde');
      expect(yalnizUzaktan.hesapla(ilan).puan, lessThan(_hesap().hesapla(ilan).puan));
    });

    test('yazılım işi olmayan ilan tek beceri geçti diye yüksek puan almaz', () {
      final s = _hesap().hesapla(
        const IlanMetni(baslik: 'Payments Manager', aciklama: 'You will work with our Laravel team. Remote.', calismaSekli: 'uzaktan'),
      );
      expect(s.eslesenler, ['Laravel']);
      expect(s.puan, lessThanOrEqualTo(50));
      expect(s.neden, endsWith('başlık yazılım geliştirme işi gibi görünmüyor'));
    });

    test('yalnızca bir teknoloji adlayan ilan, üç teknolojide eşleşen ilandan düşük puan alır', () {
      final tek = _hesap().hesapla(const IlanMetni(baslik: 'Developer', aciklama: 'Flutter'));
      final uc = _hesap().hesapla(const IlanMetni(baslik: 'Developer', aciklama: 'Flutter, NestJS, Postgres'));
      expect(tek.puan, lessThan(uc.puan));
    });

    test('teknoloji adı geçmeyen ilan orta puan alır ve bunu söyler', () {
      final s = _hesap().hesapla(const IlanMetni(baslik: 'Software Engineer', aciklama: 'Join our team.'));
      expect(s.neden, startsWith('İlanda teknoloji adı geçmiyor'));
      expect(s.puan, inInclusiveRange(40, 75));
    });
  });

  group('ilgili ilan', () {
    test('beceri ya da yazılım başlığı içermeyen ilan alınmaz', () {
      final h = _hesap();
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Sales Manager', aciklama: 'Grow our customer base.')), isFalse);
      // Tek beceri yetmez (SQL, HTML gibi genel beceriler satış ilanında da geçer); iki beceri yeter.
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Sales Manager', aciklama: 'Our product is built with Flutter.')), isFalse);
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Implementation Specialist', aciklama: 'Flutter and NestJS APIs.')), isTrue);
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Yazılım Geliştirici')), isTrue);
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Senior Backend Engineer')), isTrue);
    });

    test('becerisi olmayan profilde yalnızca başlığa bakılır', () {
      final h = _hesap(beceriler: const []);
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Depo personeli', aciklama: 'Flutter')), isFalse);
      expect(h.ilgiliMi(const IlanMetni(baslik: 'Mobile Developer')), isTrue);
    });
  });

  group('metin araçları', () {
    test('HTML okunur düz metne çevrilir', () {
      expect(
        MetinAraclari.htmlMetne('<p>Merhaba&nbsp;dünya</p><ul><li>Flutter</li><li>Dart &amp; Go</li></ul><script>x()</script>'),
        'Merhaba dünya\n\n• Flutter\n\n• Dart & Go',
      );
      expect(MetinAraclari.htmlMetne('Tom &amp; Jerry'), 'Tom & Jerry');
      expect(MetinAraclari.htmlMetne('  düz   metin  '), 'düz metin');
    });

    test('e-postalar bulunur; görsel adları, noreply ve örnek adresler alınmaz', () {
      expect(
        MetinAraclari.epostalariBul('CV: IK@Firma.com.tr. Logo: logo@2x.png, noreply@firma.com, ad@example.com, jobs@firma.io.'),
        ['ik@firma.com.tr', 'jobs@firma.io'],
      );
    });

    test('Türkçe küçük harf', () {
      expect(MetinAraclari.kucukHarf('İSTANBUL IŞIK'), 'istanbul ışık');
    });

    test('kelime sınırı: C#, C++ ve Node.js', () {
      final m = MetinAraclari.kucukHarf('We use C# and Node.js, not C++.');
      expect(MetinAraclari.geciyorMu(m, 'C#'), isTrue);
      expect(MetinAraclari.geciyorMu(m, 'Node.js'), isTrue);
      expect(MetinAraclari.geciyorMu(m, 'C++'), isTrue);
      expect(MetinAraclari.geciyorMu(m, 'C'), isFalse);
      expect(MetinAraclari.geciyorMu(m, 'Node'), isTrue);
      expect(MetinAraclari.geciyorMu(m, ''), isFalse);
    });

    test('dil tahmini', () {
      expect(MetinAraclari.dilTahmini('Flutter bilen, en az 2 yıl deneyimli geliştirici aranıyor.'), 'tr');
      expect(MetinAraclari.dilTahmini('We are looking for a developer with experience in Flutter.'), 'en');
    });
  });
}
