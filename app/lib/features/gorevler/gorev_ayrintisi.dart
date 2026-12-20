import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/saat.dart';
import '../../core/tema/olculer.dart';
import '../../core/tema/renkler.dart';
import '../../core/tema/yazi.dart';
import '../../core/veritabani/veritabani.dart';
import '../../shared/alan.dart';
import '../../shared/diyaloglar.dart';
import '../../shared/dugmeler.dart';
import '../../shared/etiket_girisi.dart';
import '../../shared/hareket.dart';
import 'gorev_bilesenleri.dart';
import 'gorev_islemleri.dart';
import 'gorev_kurallari.dart';
import 'veri/gorev_deposu.dart';
import 'veri/gorev_tablolari.dart';

/// Dar pencerede ayrıntı diyalog olarak açılır.
Future<void> ayrintiDiyalogu(BuildContext context, int id) => showDialog<void>(
  context: context,
  builder: (c) => Dialog(
    insetPadding: const EdgeInsets.all(24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
      child: GorevAyrintisi(gorevId: id, kapat: () => Navigator.pop(c)),
    ),
  ),
);

/// Bir görevin bütün alanları: başlık, adımlar, tarih, hatırlatma, tekrar, öncelik, liste, etiketler, not.
/// Her değişiklik hemen kaydedilir.
class GorevAyrintisi extends ConsumerStatefulWidget {
  const GorevAyrintisi({super.key, required this.gorevId, required this.kapat});
  final int gorevId;
  final VoidCallback kapat;

  @override
  ConsumerState<GorevAyrintisi> createState() => _GorevAyrintisiState();
}

class _GorevAyrintisiState extends ConsumerState<GorevAyrintisi> {
  final _baslik = TextEditingController();
  final _notlar = TextEditingController();
  final _yeniAdim = TextEditingController();
  final _yeniAdimOdak = FocusNode();
  final _baslikOdak = FocusNode();
  int? _yuklenen;

  GorevDeposu get _depo => ref.read(gorevDeposuProvider);

  @override
  void initState() {
    super.initState();
    // Başlık boş bırakılırsa eski hâline döner.
    _baslikOdak.addListener(() {
      if (!_baslikOdak.hasFocus && _baslik.text.trim().isEmpty) _yuklenen = null;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _baslik.dispose();
    _notlar.dispose();
    _yeniAdim.dispose();
    _yeniAdimOdak.dispose();
    _baslikOdak.dispose();
    super.dispose();
  }

  void _yukle(Gorev g) {
    if (_yuklenen == g.id) return;
    _yuklenen = g.id;
    _baslik.text = g.baslik;
    _notlar.text = g.notlar;
    _yeniAdim.clear();
  }

  Future<void> _yaz(GorevlerCompanion c) => _depo.guncelle(widget.gorevId, c);

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(gorevlerProvider).value?.where((x) => x.id == widget.gorevId).firstOrNull;
    if (g == null) return const SizedBox.shrink();
    _yukle(g);
    final simdi = ref.watch(saatProvider)();
    final adimlar = ref.watch(gorevAdimlariProvider).value?[g.id] ?? const <GorevAdimi>[];
    final listeler = ref.watch(gorevListeleriProvider).value ?? const <GorevListesi>[];

    return Material(
      color: Renk.yuzey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst: kapat
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
            child: Row(
              children: [
                Text('AYRINTILAR', style: Yazi.ustEtiket),
                const Spacer(),
                SimgeDugmesi(simge: LucideIcons.x, ipucu: 'Kapat (Esc)', onPressed: widget.kapat),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
              children: [
                // Başlık
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 9),
                      child: GorevKutusu(
                        tamam: g.tamamlandi,
                        oncelik: g.oncelik,
                        ad: g.baslik,
                        degisti: (t) => GorevIslemleri.tamamla(context, ref, g, t),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _baslik,
                        focusNode: _baslikOdak,
                        style: Yazi.kartBasligi.copyWith(
                          decoration: g.tamamlandi ? TextDecoration.lineThrough : null,
                          color: g.tamamlandi ? Renk.soluk : Renk.yazi,
                        ),
                        maxLines: null,
                        inputFormatters: [FilteringTextInputFormatter.deny('\n')],
                        decoration: const InputDecoration(
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        ),
                        onChanged: (s) {
                          if (s.trim().isNotEmpty) _yaz(GorevlerCompanion(baslik: Value(s.trim())));
                        },
                        onSubmitted: (_) => _baslikOdak.unfocus(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Adımlar
                for (final a in adimlar) _AdimSatiri(key: ValueKey(a.id), adim: a),
                Padding(
                  padding: const EdgeInsets.only(left: 2),
                  child: Row(
                    children: [
                      Icon(LucideIcons.plus, size: 17, color: Renk.vurgu),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _yeniAdim,
                          focusNode: _yeniAdimOdak,
                          style: Yazi.govde,
                          decoration: InputDecoration(
                            hintText: adimlar.isEmpty ? 'Adım ekle' : 'Sonraki adım',
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          onSubmitted: (s) async {
                            if (s.trim().isEmpty) return;
                            _yeniAdim.clear();
                            _yeniAdimOdak.requestFocus();
                            await _depo.adimEkle(g.id, s);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Bugün
                _Kart(
                  children: [
                    _Satir(
                      simge: LucideIcons.sun,
                      metin: g.bugunePlanlandi(simdi) ? 'Bugünüm\'e eklendi' : 'Bugünüm\'e ekle',
                      etkin: g.bugunePlanlandi(simdi),
                      onTap: g.bugunePlanlandi(simdi) ? null : () => _depo.bugune(g.id, true),
                      temizle: g.bugunePlanlandi(simdi) ? () => _depo.bugune(g.id, false) : null,
                      temizleIpucu: 'Bugünüm\'den çıkar',
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Tarih, hatırlatma, tekrar
                _Kart(
                  children: [
                    _menuluSatir(
                      simge: LucideIcons.calendar,
                      metin: g.sonTarih == null ? 'Son tarih ekle' : 'Son tarih: ${tarihMetni(g.sonTarih!, g.saatVar, simdi)}',
                      etkin: g.sonTarih != null,
                      uyari: !g.tamamlandi && g.gecikmis(simdi),
                      secenekler: _tarihSecenekleri(g, simdi),
                      temizle: g.sonTarih == null ? null : () => _depo.tarihYaz(g.id, null, saatVar: false),
                      temizleIpucu: 'Tarihi kaldır',
                    ),
                    _menuluSatir(
                      simge: LucideIcons.bell,
                      metin: g.hatirlatma == null
                          ? 'Hatırlat'
                          : 'Hatırlatma: ${tarihMetni(g.hatirlatma!, true, simdi)}${g.hatirlatildi && !g.tamamlandi ? ' (geçti)' : ''}',
                      etkin: g.hatirlatma != null,
                      secenekler: _hatirlatmaSecenekleri(g, simdi),
                      temizle: g.hatirlatma == null ? null : () => _depo.hatirlatmaYaz(g.id, null),
                      temizleIpucu: 'Hatırlatmayı kaldır',
                    ),
                    _menuluSatir(
                      simge: LucideIcons.repeat,
                      metin: g.tekrari?.ad ?? 'Tekrarla',
                      etkin: g.tekrari != null,
                      secenekler: _tekrarSecenekleri(g, simdi),
                      temizle: g.tekrari == null ? null : () => _yaz(const GorevlerCompanion(tekrar: Value(''))),
                      temizleIpucu: 'Tekrarı kaldır',
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Öncelik
                Text('Öncelik', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in Oncelik.values)
                      _OncelikCipi(
                        oncelik: o,
                        secili: g.oncelik == o.index,
                        onTap: () => _yaz(GorevlerCompanion(oncelik: Value(o.index))),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // Liste
                Align(
                  alignment: Alignment.centerLeft,
                  child: AcilirSecici<int?>(
                    etiket: 'Liste',
                    deger: g.listeId,
                    secenekler: [(null, 'Gelen kutusu'), for (final l in listeler) (l.id, l.ad)],
                    secildi: (id) => _yaz(GorevlerCompanion(listeId: Value(id))),
                  ),
                ),
                const SizedBox(height: 18),

                // Etiketler
                EtiketGirisi(
                  etiket: 'Etiketler',
                  etiketler: g.etiketler,
                  ipucu: 'Etiket yazıp Enter',
                  degisti: (l) => _yaz(GorevlerCompanion(etiketler: Value(l))),
                ),
                const SizedBox(height: 18),

                // Notlar
                Text('Not', style: Yazi.yardimci.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notlar,
                  minLines: 4,
                  maxLines: 14,
                  style: Yazi.govde,
                  decoration: const InputDecoration(hintText: 'Not ekle: bağlantı, ayrıntı, fikir…'),
                  onChanged: (s) => _yaz(GorevlerCompanion(notlar: Value(s))),
                ),
              ],
            ),
          ),

          // Alt: tarih bilgisi ve sil
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: Renk.cizgi))),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      g.tamamlandi && g.tamamlanma != null
                          ? 'Tamamlandı: ${DateFormat('d MMMM y, HH:mm', 'tr').format(g.tamamlanma!)}'
                          : 'Oluşturuldu: ${DateFormat('d MMMM y', 'tr').format(g.olusturma)}',
                      style: Yazi.yardimci,
                    ),
                  ),
                  SimgeDugmesi(simge: LucideIcons.trash2, ipucu: 'Görevi sil', onPressed: () => GorevIslemleri.sil(context, ref, g)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Menüler

  Widget _menuluSatir({
    required IconData simge,
    required String metin,
    required bool etkin,
    required List<(String, Future<void> Function())> secenekler,
    bool uyari = false,
    VoidCallback? temizle,
    String temizleIpucu = '',
  }) => Builder(
    builder: (c) => _Satir(
      simge: simge,
      metin: metin,
      etkin: etkin,
      uyari: uyari,
      temizle: temizle,
      temizleIpucu: temizleIpucu,
      onTap: () async {
        final kutu = c.findRenderObject()! as RenderBox;
        final ust = kutu.localToGlobal(Offset.zero);
        final secim = await showMenu<int>(
          context: c,
          color: Renk.yuzey2,
          position: RelativeRect.fromLTRB(ust.dx + 40, ust.dy + kutu.size.height, ust.dx + kutu.size.width, 0),
          items: [
            for (final (i, (ad, _)) in secenekler.indexed)
              PopupMenuItem(value: i, height: 40, child: Text(ad, style: Yazi.govde)),
          ],
        );
        if (secim != null) await secenekler[secim].$2();
      },
    ),
  );

  Future<DateTime?> _gunSec(DateTime ilk) => showDatePicker(
    context: context,
    initialDate: ilk,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    locale: const Locale('tr', 'TR'),
  );

  Future<TimeOfDay?> _saatSec(TimeOfDay ilk) => showTimePicker(
    context: context,
    initialTime: ilk,
    builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: w!),
  );

  List<(String, Future<void> Function())> _tarihSecenekleri(Gorev g, DateTime simdi) {
    final bugun = Gun.basi(simdi);
    Future<void> gun(DateTime d) {
      final s = g.sonTarih;
      return _depo.tarihYaz(g.id, g.saatVar && s != null ? DateTime(d.year, d.month, d.day, s.hour, s.minute) : d, saatVar: g.saatVar);
    }

    final pazartesi = Gun.ekle(bugun, 8 - bugun.weekday);
    return [
      ('Bugün', () => gun(bugun)),
      ('Yarın', () => gun(Gun.ekle(bugun, 1))),
      ('Gelecek hafta (${Gun.ad(pazartesi, simdi)})', () => gun(pazartesi)),
      (
        'Tarih seç…',
        () async {
          final d = await _gunSec(g.sonTarih ?? bugun);
          if (d != null) await gun(d);
        },
      ),
      (
        g.saatVar ? 'Saati değiştir…' : 'Saat ekle…',
        () async {
          final s = g.sonTarih;
          final t = await _saatSec(s != null && g.saatVar ? TimeOfDay.fromDateTime(s) : const TimeOfDay(hour: 9, minute: 0));
          if (t == null) return;
          final d = s ?? (DateTime(bugun.year, bugun.month, bugun.day, t.hour, t.minute).isAfter(simdi) ? bugun : Gun.ekle(bugun, 1));
          await _depo.tarihYaz(g.id, DateTime(d.year, d.month, d.day, t.hour, t.minute), saatVar: true);
        },
      ),
      if (g.saatVar) ('Saati kaldır', () => _depo.tarihYaz(g.id, Gun.basi(g.sonTarih!), saatVar: false)),
    ];
  }

  List<(String, Future<void> Function())> _hatirlatmaSecenekleri(Gorev g, DateTime simdi) {
    final s = g.sonTarih;
    final yarin = Gun.ekle(Gun.basi(simdi), 1);
    Future<void> yaz(DateTime t) => _depo.hatirlatmaYaz(g.id, t);
    return [
      if (s != null && g.saatVar) ...[
        ('Zamanında (${Gun.saat(s)})', () => yaz(s)),
        ('10 dakika önce', () => yaz(s.subtract(const Duration(minutes: 10)))),
        ('1 saat önce', () => yaz(s.subtract(const Duration(hours: 1)))),
        ('1 gün önce', () => yaz(s.subtract(const Duration(days: 1)))),
      ] else if (s != null)
        ('O gün 09:00 (${Gun.ad(s, simdi)})', () => yaz(DateTime(s.year, s.month, s.day, 9))),
      ('1 saat sonra', () => yaz(simdi.add(const Duration(hours: 1)))),
      ('Yarın 09:00', () => yaz(DateTime(yarin.year, yarin.month, yarin.day, 9))),
      (
        'Tarih ve saat seç…',
        () async {
          final ilk = g.hatirlatma ?? s ?? simdi;
          final d = await _gunSec(Gun.basi(ilk));
          if (d == null || !mounted) return;
          final t = await _saatSec(TimeOfDay.fromDateTime(g.hatirlatma ?? (g.saatVar && s != null ? s : DateTime(0, 1, 1, 9))));
          if (t != null) await yaz(DateTime(d.year, d.month, d.day, t.hour, t.minute));
        },
      ),
    ];
  }

  List<(String, Future<void> Function())> _tekrarSecenekleri(Gorev g, DateTime simdi) {
    Future<void> yaz(Tekrar t) async {
      await _yaz(GorevlerCompanion(tekrar: Value(t.kod)));
      // Tarihsiz göreve tekrar verilince ilk tekrar günü son tarih olur.
      if (g.sonTarih == null) await _depo.tarihYaz(g.id, ilkTekrarGunu(t, simdi), saatVar: false);
    }

    final gun = (g.sonTarih ?? simdi).weekday;
    return [
      ('Her gün', () => yaz(Tekrar.gunluk)),
      ('Hafta içi her gün', () => yaz(Tekrar.haftaici)),
      ('Her hafta (${DateFormat('EEEE', 'tr').format(g.sonTarih ?? simdi)})', () => yaz(Tekrar(TekrarTuru.hafta, gunler: {gun}))),
      ('Her ay', () => yaz(Tekrar.aylik)),
      ('Her yıl', () => yaz(Tekrar.yillik)),
      (
        'Özel…',
        () async {
          final t = await showDialog<Tekrar>(context: context, builder: (_) => _OzelTekrar(ilk: g.tekrari, gun: gun));
          if (t != null) await yaz(t);
        },
      ),
    ];
  }
}

/// Tarihsiz göreve tekrar verilince ilk gün: bugün, ya da kurala uyan ilk gün.
DateTime ilkTekrarGunu(Tekrar t, DateTime simdi) {
  final bugun = Gun.basi(simdi);
  bool uyar(DateTime d) => switch (t.tur) {
    TekrarTuru.haftaici => d.weekday <= 5,
    TekrarTuru.hafta when t.gunler.isNotEmpty => t.gunler.contains(d.weekday),
    _ => true,
  };
  for (var i = 0; i < 7; i++) {
    final d = Gun.ekle(bugun, i);
    if (uyar(d)) return d;
  }
  return bugun;
}

/// Kenarlı kutu içinde alt alta satırlar.
class _Kart extends StatelessWidget {
  const _Kart({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Renk.zemin.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(Olcu.dugmeKosesi + 2),
      border: Border.all(color: Renk.cizgi),
    ),
    child: Column(
      children: [
        for (final (i, c) in children.indexed) ...[if (i > 0) Divider(height: 1, color: Renk.cizgi), c],
      ],
    ),
  );
}

class _Satir extends StatelessWidget {
  const _Satir({
    required this.simge,
    required this.metin,
    required this.etkin,
    required this.onTap,
    this.uyari = false,
    this.temizle,
    this.temizleIpucu = '',
  });

  final IconData simge;
  final String metin;
  final bool etkin;
  final bool uyari;
  final VoidCallback? onTap;
  final VoidCallback? temizle;
  final String temizleIpucu;

  @override
  Widget build(BuildContext context) {
    final renk = uyari ? Renk.uyari : (etkin ? Renk.vurgu : Renk.soluk);
    return Semantics(
      button: onTap != null,
      label: metin,
      child: Dokunulabilir(
        onTap: onTap,
        basincaKucul: false,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.hizli,
          padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
          constraints: const BoxConstraints(minHeight: 46),
          color: uzerinde ? Renk.yuzey2 : Colors.transparent,
          child: Row(
            children: [
              Icon(simge, size: 17, color: renk),
              const SizedBox(width: 12),
              Expanded(child: Text(metin, style: Yazi.govde.copyWith(color: etkin || uyari ? renk : Renk.yazi))),
              if (temizle != null) SimgeDugmesi(simge: LucideIcons.x, ipucu: temizleIpucu, onPressed: temizle, boyut: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _OncelikCipi extends StatelessWidget {
  const _OncelikCipi({required this.oncelik, required this.secili, required this.onTap});
  final Oncelik oncelik;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = Renk.oncelikRengi(oncelik.index);
    return Semantics(
      button: true,
      selected: secili,
      label: 'Öncelik: ${oncelik.ad}',
      excludeSemantics: true,
      child: Dokunulabilir(
        onTap: onTap,
        builder: (context, uzerinde, _) => AnimatedContainer(
          duration: Hareket.hizli,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: secili ? r.withValues(alpha: 0.16) : (uzerinde ? Renk.yuzey2 : Colors.transparent),
            borderRadius: BorderRadius.circular(Olcu.dugmeKosesi),
            border: Border.all(color: secili ? r : Renk.alanKenari),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.flag, size: 14, color: r, fill: oncelik == Oncelik.yok ? 0 : 1),
              const SizedBox(width: 6),
              Text(oncelik.ad, style: Yazi.govdeKalin.copyWith(color: secili ? r : Renk.yazi, fontSize: 13.5)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bir adım: kutu, düzenlenebilir ad, sil.
class _AdimSatiri extends ConsumerStatefulWidget {
  const _AdimSatiri({super.key, required this.adim});
  final GorevAdimi adim;

  @override
  ConsumerState<_AdimSatiri> createState() => _AdimSatiriState();
}

class _AdimSatiriState extends ConsumerState<_AdimSatiri> {
  late final _yazi = TextEditingController(text: widget.adim.baslik);
  bool _uzerinde = false;

  @override
  void dispose() {
    _yazi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.adim;
    final depo = ref.read(gorevDeposuProvider);
    return MouseRegion(
      onEnter: (_) => setState(() => _uzerinde = true),
      onExit: (_) => setState(() => _uzerinde = false),
      child: Row(
        children: [
          const SizedBox(width: 1),
          GorevKutusu(tamam: a.tamamlandi, oncelik: 0, boyut: 18, ad: a.baslik, degisti: (t) => depo.adimGuncelle(a.id, tamamlandi: t)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _yazi,
              style: Yazi.govde.copyWith(
                color: a.tamamlandi ? Renk.soluk : Renk.yazi,
                decoration: a.tamamlandi ? TextDecoration.lineThrough : null,
              ),
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 9),
              ),
              onChanged: (s) {
                if (s.trim().isNotEmpty) depo.adimGuncelle(a.id, baslik: s);
              },
            ),
          ),
          AnimatedOpacity(
            duration: Hareket.hizli,
            opacity: _uzerinde ? 1 : 0,
            child: SimgeDugmesi(simge: LucideIcons.x, ipucu: 'Adımı sil', boyut: 28, onPressed: () => depo.adimSil(a.id)),
          ),
        ],
      ),
    );
  }
}

/// "Her 2 haftada bir: Pzt, Per" gibi özel tekrar.
class _OzelTekrar extends StatefulWidget {
  const _OzelTekrar({required this.ilk, required this.gun});
  final Tekrar? ilk;
  final int gun;

  @override
  State<_OzelTekrar> createState() => _OzelTekrarState();
}

class _OzelTekrarState extends State<_OzelTekrar> {
  late final _aralik = TextEditingController(text: '${widget.ilk?.aralik ?? 1}');
  late TekrarTuru _tur = widget.ilk?.tur == TekrarTuru.haftaici ? TekrarTuru.hafta : (widget.ilk?.tur ?? TekrarTuru.hafta);
  late Set<int> _gunler = widget.ilk?.tur == TekrarTuru.haftaici ? {1, 2, 3, 4, 5} : {...?widget.ilk?.gunler, if (widget.ilk == null) widget.gun};

  @override
  void dispose() {
    _aralik.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aralik = (int.tryParse(_aralik.text) ?? 1).clamp(1, 365);
    final sonuc = Tekrar(_tur, aralik: aralik, gunler: _tur == TekrarTuru.hafta ? _gunler : const {});
    return Diyalog(
      baslik: 'Özel tekrar',
      genislik: 460,
      icerik: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Her', style: Yazi.govde),
              const SizedBox(width: 10),
              SizedBox(
                width: 72,
                child: TextField(
                  controller: _aralik,
                  textAlign: TextAlign.center,
                  style: Yazi.govde,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              AcilirSecici<TekrarTuru>(
                etiket: 'Birim',
                deger: _tur,
                secenekler: const [(TekrarTuru.gun, 'gün'), (TekrarTuru.hafta, 'hafta'), (TekrarTuru.ay, 'ay'), (TekrarTuru.yil, 'yıl')],
                secildi: (t) => setState(() => _tur = t),
              ),
            ],
          ),
          if (_tur == TekrarTuru.hafta) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 1; i <= 7; i++)
                  SecimCipi(
                    metin: Gun.kisaGunler[i - 1],
                    secili: _gunler.contains(i),
                    degisti: (s) => setState(() => _gunler = s ? ({..._gunler, i}) : ({..._gunler}..remove(i))),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(sonuc.ad, style: Yazi.yardimci.copyWith(color: Renk.vurgu)),
        ],
      ),
      islemler: [
        Dugme(metin: 'Vazgeç', tur: DugmeTuru.sade, onPressed: () => Navigator.pop(context)),
        Dugme(metin: 'Uygula', simge: LucideIcons.check, onPressed: () => Navigator.pop(context, sonuc)),
      ],
    );
  }
}
