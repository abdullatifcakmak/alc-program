import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/features/kariyer/basvurular/basvuru_veri.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_puani.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_veri.dart';
import 'package:alc_program/features/kariyer/firmalar/site_inceleme.dart';
import 'package:alc_program/features/kariyer/ilanlar/eslesme.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/taslaklar/sabah_taslaklari.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_veri.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_yazimi.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ayarlari.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ureticiler.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:alc_program/main.dart' show turkceyiHazirla;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'yardimci.dart';

/// Uydurma ilanlar (gerçek firma ve adres değil).
const _ilanlar = [
  HamIlan(
    kaynakIlanId: '1',
    baslik: 'Flutter Geliştirici',
    firma: 'Acme Yazılım',
    aciklama: 'Flutter, NestJS ve PostgreSQL bilen, yeni mezun bir yazılım geliştirici arıyoruz. Başvuru: ik@acme.io',
  ),
  HamIlan(
    kaynakIlanId: '2',
    baslik: 'Backend Developer',
    firma: 'Beta Bilişim',
    aciklama: 'We are looking for a junior backend developer with NestJS and PostgreSQL experience. Remote friendly.',
  ),
  HamIlan(kaynakIlanId: '3', baslik: 'Mobil Geliştirici', firma: 'Acme Yazılım', aciklama: 'Flutter geliştirici arıyoruz. Başvuru: ik@acme.io'),
  HamIlan(kaynakIlanId: '4', baslik: 'Go Developer', firma: 'Gizli Firma', aciklama: 'Flutter, NestJS and PostgreSQL developer wanted.'),
  HamIlan(kaynakIlanId: '5', baslik: 'Satış Temsilcisi', firma: 'Delta Ticaret', aciklama: 'Saha satış temsilcisi arıyoruz. satis@delta.io'),
  HamIlan(
    kaynakIlanId: '7',
    baslik: 'Gizlenen Flutter İlanı',
    firma: 'Zeta',
    aciklama: 'Flutter, NestJS ve PostgreSQL bilen geliştirici. ik@zeta.io',
  ),
];

final _eskiIlan = HamIlan(
  kaynakIlanId: '6',
  baslik: 'Eski Flutter İlanı',
  firma: 'Eski Yazılım',
  aciklama: 'Flutter, NestJS ve PostgreSQL bilen geliştirici. ik@eski.io',
  yayinTarihi: sabitZaman.subtract(const Duration(days: 40)),
);

Future<void> _verileriYaz(Veritabani db) async {
  final ilanlar = IlanDeposu(db, () => sabitZaman);
  await ilanlar.kaydet('linkedin', [..._ilanlar, _eskiIlan]);
  await ilanlar.gizle((await ilanlar.tumu()).firstWhere((i) => i.baslik == 'Gizlenen Flutter İlanı').id);
  final firmalar = FirmaDeposu(db, () => sabitZaman);
  final beta = (await firmalar.elleEkle(ad: 'Beta Bilişim A.Ş.', webSitesi: 'beta.dev')).id;
  await firmalar.incelemeyiYaz(beta, const SiteBilgisi(epostalar: [FirmaEpostasi(adres: 'jobs@beta.dev', tur: 'kariyer', sayfa: 'https://beta.dev/kariyer')]));
}

void main() {
  setUpAll(turkceyiHazirla);

  test('Claude Code ücretli API değişkenleri olmadan çalıştırılır', () {
    final o = abonelikOrtami({'PATH': r'C:\x', 'ANTHROPIC_API_KEY': 'k', 'anthropic_auth_token': 't', 'CLAUDE_CODE_USE_BEDROCK': '1', 'USERPROFILE': r'C:\u'});
    expect(o, {'PATH': r'C:\x', 'USERPROFILE': r'C:\u'});
  });

  group('ilan seçimi', () {
    late Veritabani db;
    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      await _verileriYaz(db);
    });
    tearDown(() => db.close());

    Future<List<SabahAdayi>> sec({List<Taslak> taslaklar = const [], List<Basvuru> basvurular = const [], int enAzPuan = 60}) async =>
        SabahSecimi.adaylar(
          ilanlar: await IlanDeposu(db, () => sabitZaman).tumu(),
          hesap: EslesmeHesaplayici(profil: await db.select(db.kariyerProfili).getSingle(), beceriler: await db.select(db.kariyerBecerileri).get()),
          dizin: FirmaDizini(await FirmaDeposu(db, () => sabitZaman).tumu()),
          taslaklar: taslaklar,
          basvurular: basvurular,
          simdi: sabitZaman.add(const Duration(hours: 13)),
          enAzPuan: enAzPuan,
        );

    test('adresi olan, yeni, gizlenmemiş ve puanı yeten ilanlar; her adrese bir; puana göre', () async {
      final a = await sec();
      expect(a.map((c) => (c.ilan.baslik, c.alici)), unorderedEquals([('Flutter Geliştirici', 'ik@acme.io'), ('Backend Developer', 'jobs@beta.dev')]));
      expect(a.first.puan >= a.last.puan, isTrue);
      expect(a.every((c) => c.puan >= 60), isTrue);
      // Puan sınırı düşünce satış ilanı da girer; eski, adressiz ve gizlenen ilan yine girmez.
      final hepsi = (await sec(enAzPuan: 0)).map((c) => c.ilan.baslik);
      expect(hepsi, containsAll(['Flutter Geliştirici', 'Backend Developer', 'Satış Temsilcisi']));
      expect(hepsi, isNot(anyOf(contains('Eski Flutter İlanı'), contains('Go Developer'), contains('Gizlenen Flutter İlanı'), contains('Mobil Geliştirici'))));
    });

    test('taslağı ya da başvurusu olan ilan ve adres atlanır; 90 günden eski başvurunun adresi yeniden açılır', () async {
      final ilanlar = await IlanDeposu(db, () => sabitZaman).tumu();
      final acme = ilanlar.firstWhere((i) => i.baslik == 'Flutter Geliştirici');
      final taslaklar = TaslakDeposu(db, () => sabitZaman);
      await taslaklar.ekle(
        KariyerTaslaklariCompanion.insert(tur: 'ilan', ilanId: Value(acme.id), alici: const Value('ik@acme.io'), olusturma: DateTime(0), guncelleme: DateTime(0)),
      );
      Future<List<Basvuru>> basvuru(int gunOnce) async {
        final d = BasvuruDeposu(db, () => sabitZaman);
        for (final b in await d.tumu()) {
          await d.sil(b.id);
        }
        await d.ekle(
          KariyerBasvurulariCompanion.insert(
            tur: 'ilan',
            yontem: 'eposta',
            alici: const Value('jobs@beta.dev'),
            tarih: sabitZaman.subtract(Duration(days: gunOnce)),
            durumTarihi: sabitZaman,
          ),
        );
        return d.tumu();
      }

      // Acme'nin iki ilanı da aynı adrese gittiği için ikisi de atlanır.
      expect((await sec(taslaklar: await taslaklar.tumu())).map((c) => c.ilan.baslik), ['Backend Developer']);
      expect(await sec(taslaklar: await taslaklar.tumu(), basvurular: await basvuru(10)), isEmpty);
      expect((await sec(taslaklar: await taslaklar.tumu(), basvurular: await basvuru(100))).map((c) => c.ilan.baslik), ['Backend Developer']);
    });
  });

  group('sabah taslakları', () {
    late Veritabani db;
    late ProviderContainer k;
    late DateTime simdi;

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      await _verileriYaz(db);
      simdi = DateTime(2026, 12, 3, 7, 30);
      k = ProviderContainer(
        overrides: [
          veritabaniProvider.overrideWithValue(db),
          saatProvider.overrideWithValue(() => simdi),
          claudeYoluProvider.overrideWith((ref) async => null),
          anahtarDeposuProvider.overrideWithValue(BellekAnahtarDeposu()),
          httpIstemciProvider.overrideWithValue(MockClient((_) async => http.Response('', 500))),
        ],
      );
      k.listen(taslakYaziciProvider, (_, _) {});
      k.listen(yaziAyarlariProvider, (_, _) {});
      k.listen(sabahTaslaklariProvider, (_, _) {});
    });

    tearDown(() async {
      k.dispose();
      await db.close();
    });

    SabahTaslaklari sabah() => k.read(sabahTaslaklariProvider.notifier);
    Future<List<Taslak>> taslaklar() => TaslakDeposu(db, () => simdi).tumu();

    test('08.00\'den önce yazmaz; sonra uygun ilanlara günde bir kez yazar', () async {
      expect(await sabah().calistir(), isNull);
      expect(await taslaklar(), isEmpty);

      simdi = DateTime(2026, 12, 3, 9);
      expect(await sabah().calistir(), 2);
      final t = await taslaklar();
      expect(t.map((x) => x.alici), unorderedEquals(['ik@acme.io', 'jobs@beta.dev']));
      expect(t.every((x) => x.ureten == 'sablon'), isTrue);
      final d = k.read(sabahTaslaklariProvider);
      expect((d.calisiyor, d.sonYazilan, d.sonCalisma, d.not), (false, 2, simdi, 'Uygun ilan 2 taneydi.'));

      simdi = DateTime(2026, 12, 3, 14);
      expect(await sabah().calistir(), isNull, reason: 'aynı gün ikinci kez yazılmaz');

      simdi = DateTime(2026, 12, 4, 9);
      expect(await sabah().calistir(), 0);
      expect(k.read(sabahTaslaklariProvider).not, startsWith('Uygun ilan yok'));
      expect(await taslaklar(), hasLength(2));
    });

    test('taslak sayısı ayardaki sayıya tamamlanır; zaten yeterliyse yazılmaz', () async {
      await k.read(yaziAyarlariProvider.notifier).sabahSayisiYaz(1);
      simdi = DateTime(2026, 12, 3, 9);
      expect(await sabah().calistir(), 1);
      expect(await taslaklar(), hasLength(1));
      expect(await sabah().calistir(elle: true), 0);
      expect(k.read(sabahTaslaklariProvider).not, 'Taslaklar\'da zaten 1 taslak var; yenisi yazılmadı.');
    });

    test('kapalıysa kendiliğinden yazmaz; "Şimdi hazırla" yine çalışır; ayar ve son çalışma saklanır', () async {
      await k.read(yaziAyarlariProvider.notifier).sabahAc(false);
      await k.read(yaziAyarlariProvider.notifier).sabahEnAzPuanYaz(75);
      simdi = DateTime(2026, 12, 3, 9);
      expect(await sabah().calistir(), isNull);
      expect(await taslaklar(), isEmpty);

      expect(await sabah().calistir(elle: true), greaterThan(0));
      final a = await k.read(yaziAyarlariProvider.future);
      expect((a.sabahAcik, a.sabahSayisi, a.sabahEnAzPuan), (false, 10, 75));
      expect(await db.ayarOku('kariyer.sabah.son_calisma'), simdi.toIso8601String());
    });

    test('profilde ad yoksa yazmaz ve gün işaretlenmez', () async {
      await (db.update(db.kariyerProfili)).write(const KariyerProfiliCompanion(adSoyad: Value('')));
      simdi = DateTime(2026, 12, 3, 9);
      expect(await sabah().calistir(), isNull);
      expect(k.read(sabahTaslaklariProvider).not, contains('ad soyad yok'));
      expect(await db.ayarOku('kariyer.sabah.son_calisma'), isNull);
    });
  });
}
