import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/tema/renkler.dart';
import '../../../core/tema/yazi.dart';
import '../../../shared/alan.dart';
import '../../../shared/diyaloglar.dart';
import '../../../shared/dugmeler.dart';
import '../../../shared/sayfa.dart';
import 'sabah_taslaklari.dart';
import 'taslak_yazimi.dart';
import 'yazi_ayarlari.dart';
import 'yazi_ureticiler.dart';

/// Ayarlar → Mail yazımı (bölüm 4.6): üreticilerin sırası, açık/kapalı, Claude Code'un yeri,
/// Gemini anahtarı ve modeli; her üretici profille örnek bir mail yazdırılarak denenir.
class YaziAyarlariKarti extends ConsumerWidget {
  const YaziAyarlariKarti({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(yaziAyarlariProvider).value;
    final y = ref.read(yaziAyarlariProvider.notifier);
    if (a == null) return const SizedBox.shrink();
    final claude = ref.watch(claudeYoluProvider);

    String durum(String k) => switch (k) {
      'claude' => claude.isLoading
          ? 'Aranıyor…'
          : claude.value == null
          ? 'Bu bilgisayarda bulunamadı; atlanır. Kuruluysa "Yolunu gir" ile claude.exe\'yi göster.'
          : 'Bulundu: ${claude.value}',
      'gemini' => a.geminiAnahtariVar
          ? 'Anahtar kayıtlı (Windows\'un korumalı deposunda) · model ${a.geminiModel}'
          : 'Anahtar yok; atlanır. aistudio.google.com\'dan ücretsiz anahtar alıp "Anahtar gir" ile ekle.',
      _ => '',
    };

    return BolumKarti(
      baslik: 'Mail yazımı',
      aciklama: 'Üreticiler sırayla denenir, ilk çalışan kullanılır. Hiçbiri çalışmazsa internetsiz şablon yazar.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, k) in a.sira.indexed)
            _Satir(
              sira: i + 1,
              ad: ureticiAdlari[k]!,
              aciklama: k == 'claude'
                  ? 'Bilgisayardaki Claude Code, Claude aboneliğinle; ek ücret yok (ücretli API anahtarı tanımlı olsa da kullanılmaz). En kaliteli.'
                  : 'Google AI Studio\'nun ücretsiz katmanı.',
              durum: durum(k),
              acik: !a.kapali.contains(k),
              acikDegisti: (v) => y.ac(k, v),
              islemler: [
                SimgeDugmesi(
                  simge: i == 0 ? LucideIcons.arrowDown : LucideIcons.arrowUp,
                  ipucu: i == 0 ? 'Sırada aşağı al' : 'Sırada yukarı al',
                  boyut: 30,
                  onPressed: y.siraDegistir,
                ),
                if (k == 'claude') Dugme(metin: 'Yolunu gir', tur: DugmeTuru.sade, onPressed: () => _claudeYolu(context, ref, a.claudeYolu)),
                if (k == 'gemini') Dugme(metin: 'Anahtar gir', tur: DugmeTuru.sade, onPressed: () => _geminiAnahtari(context, ref, a)),
                Dugme(metin: 'Dene', tur: DugmeTuru.ikincil, onPressed: () => _dene(context, ref, k)),
              ],
            ),
          _Satir(
            sira: a.sira.length + 1,
            ad: ureticiAdlari['sablon']!,
            aciklama: 'İnternetsiz; profilindeki özet, ilanla eşleşen beceriler ve en uygun iki proje. Her zaman son çare.',
            durum: '',
            islemler: [Dugme(metin: 'Dene', tur: DugmeTuru.ikincil, onPressed: () => _dene(context, ref, 'sablon'))],
          ),
          Divider(color: Renk.cizgi, height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sabah taslakları', style: Yazi.govdeKalin),
                    const SizedBox(height: 2),
                    Text(
                      'Her gün ${SabahTaslaklari.baslamaSaati.toString().padLeft(2, '0')}.00\'den sonra program açıkken Taslaklar\'daki taslak '
                      'sayısı seçtiğin sayıya tamamlanır. Önce Türkçe ilanlara, sonra Türkiye\'deki uygun yazılım firmalarına Türkçe açık '
                      'başvuru, yer kalırsa yurt dışı İngilizce ilanlara; her grupta en yüksek puanlıdan başlayarak. Yalnızca e-posta adresi '
                      'bulunanlara ve her adrese bir taslak. Hiçbiri sen onaylamadan gitmez; beğenmediğin taslağı sil, ertesi sabah yerine '
                      'yenisi yazılır.',
                      style: Yazi.yardimci,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AcilirSecici<int>(
                          etiket: 'Taslak sayısı',
                          deger: a.sabahSayisi,
                          secenekler: [
                            for (final n in {...YaziAyarlariYonetici.sabahSayilari, a.sabahSayisi}.toList()..sort()) (n, '$n'),
                          ],
                          secildi: y.sabahSayisiYaz,
                        ),
                        AcilirSecici<int>(
                          etiket: 'En az puan',
                          deger: a.sabahEnAzPuan,
                          secenekler: [
                            for (final p in {...YaziAyarlariYonetici.sabahPuanlari, a.sabahEnAzPuan}.toList()..sort()) (p, '$p+'),
                          ],
                          secildi: y.sabahEnAzPuanYaz,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: 'Sabah taslakları',
                child: Switch(
                  value: a.sabahAcik,
                  activeThumbColor: Renk.vurguUstu,
                  activeTrackColor: Renk.vurgu,
                  onChanged: y.sabahAc,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.info, size: 16, color: Renk.soluk),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Yapay zekâya yalnızca profilin (unvan, özet, beceriler, projeler) ve ilan ya da firma bilgisi gider; '
                  'telefon ve e-posta gitmez, imzayı program ekler. Claude Code dosyalarına ve komutlara erişemeyecek şekilde çalıştırılır.',
                  style: Yazi.yardimci,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _claudeYolu(BuildContext context, WidgetRef ref, String simdiki) async {
    final c = TextEditingController(text: simdiki);
    final yeni = await showDialog<String>(
      context: context,
      builder: (context) => Diyalog(
        baslik: 'Claude Code\'un yeri',
        icerik: MetinAlani(
          etiket: 'claude.exe yolu',
          controller: c,
          ipucu: r'C:\Users\...\claude.exe',
          yardim: 'Boş bırakırsan program kendisi arar (PATH, yerel kurulum, npm, VS Code eklentisi).',
          otomatikOdak: true,
        ),
        islemler: [
          Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
          Dugme(metin: 'Kaydet', onPressed: () => Navigator.pop(context, c.text)),
        ],
      ),
    );
    c.dispose();
    if (yeni != null) await ref.read(yaziAyarlariProvider.notifier).claudeYoluYaz(yeni);
  }

  Future<void> _geminiAnahtari(BuildContext context, WidgetRef ref, YaziAyarlari a) async {
    final anahtar = TextEditingController();
    final model = TextEditingController(text: a.geminiModel);
    final sonuc = await showDialog<(String, String)>(
      context: context,
      builder: (context) => Diyalog(
        baslik: 'Gemini anahtarı',
        icerik: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MetinAlani(
              etiket: 'Anahtar',
              controller: anahtar,
              ipucu: a.geminiAnahtariVar ? 'Kayıtlı anahtar değişmesin diye boş bırak' : 'AIza…',
              yardim: 'aistudio.google.com → "Get API key". Windows\'un korumalı deposunda saklanır; veritabanına ve yedeğe girmez.',
              otomatikOdak: true,
            ),
            const SizedBox(height: 12),
            MetinAlani(etiket: 'Model', controller: model, yardim: 'Varsayılan ${GeminiUretici.varsayilanModel}.'),
          ],
        ),
        solIslem: a.geminiAnahtariVar
            ? Dugme(metin: 'Anahtarı sil', simge: LucideIcons.trash2, tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context, ('-', model.text)))
            : null,
        islemler: [
          Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
          Dugme(metin: 'Kaydet', onPressed: () => Navigator.pop(context, (anahtar.text, model.text))),
        ],
      ),
    );
    anahtar.dispose();
    model.dispose();
    if (sonuc == null) return;
    final y = ref.read(yaziAyarlariProvider.notifier);
    if (sonuc.$1 == '-') {
      await y.geminiAnahtariYaz('');
    } else if (sonuc.$1.trim().isNotEmpty) {
      await y.geminiAnahtariYaz(sonuc.$1);
    }
    if (sonuc.$2.trim() != a.geminiModel) await y.geminiModeliYaz(sonuc.$2);
  }

  Future<void> _dene(BuildContext context, WidgetRef ref, String kimlik) => showDialog<void>(
    context: context,
    builder: (context) => _Deneme(kimlik: kimlik, sonuc: ref.read(taslakYaziciProvider.notifier).dene(kimlik)),
  );
}

class _Satir extends StatelessWidget {
  const _Satir({
    required this.sira,
    required this.ad,
    required this.aciklama,
    required this.durum,
    required this.islemler,
    this.acik,
    this.acikDegisti,
  });

  final int sira;
  final String ad;
  final String aciklama;
  final String durum;
  final List<Widget> islemler;

  /// null: kapatılamaz.
  final bool? acik;
  final ValueChanged<bool>? acikDegisti;

  @override
  Widget build(BuildContext context) {
    final soluk = acik == false;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 24, child: Text('$sira.', style: Yazi.govdeKalin.copyWith(color: soluk ? Renk.soluk : Renk.vurgu))),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad, style: Yazi.govdeKalin.copyWith(color: soluk ? Renk.soluk : Renk.yazi)),
                const SizedBox(height: 2),
                Text(aciklama, style: Yazi.yardimci),
                if (durum.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(durum, style: Yazi.yardimci.copyWith(fontSize: 12)),
                ],
                const SizedBox(height: 6),
                Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: islemler),
              ],
            ),
          ),
          if (acik != null) ...[
            const SizedBox(width: 12),
            Semantics(
              label: '$ad üreticisi',
              child: Switch(
                value: acik!,
                activeThumbColor: Renk.vurguUstu,
                activeTrackColor: Renk.vurgu,
                onChanged: acikDegisti,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Deneme extends StatelessWidget {
  const _Deneme({required this.kimlik, required this.sonuc});
  final String kimlik;
  final Future<DenemeSonucu> sonuc;

  @override
  Widget build(BuildContext context) => FutureBuilder<DenemeSonucu>(
    future: sonuc,
    builder: (context, s) {
      final d = s.data;
      return Diyalog(
        baslik: '${ureticiAdlari[kimlik]} denemesi',
        genislik: 680,
        icerik: d == null
            ? Row(
                children: [
                  SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Renk.vurgu)),
                  const SizedBox(width: 12),
                  Text('Profilinle örnek bir ilana mail yazılıyor…', style: Yazi.govde),
                ],
              )
            : d.hata.isNotEmpty
            ? Text('Çalışmadı: ${d.hata}', style: Yazi.govde.copyWith(color: Renk.uyari))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Çalışıyor · örnek ilan · ${kelimeSayisi(d.metin)} kelime', style: Yazi.yardimci),
                  const SizedBox(height: 12),
                  SelectableText(d.metin, style: Yazi.govde.copyWith(height: 1.55)),
                ],
              ),
        islemler: [
          if (d != null && d.metin.isNotEmpty)
            Dugme(
              metin: 'Kopyala',
              simge: LucideIcons.copy,
              tur: DugmeTuru.sade,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: d.metin));
                bildir(context, 'Metin kopyalandı.');
              },
            ),
          Dugme(metin: 'Kapat', onPressed: () => Navigator.pop(context)),
        ],
      );
    },
  );
}
