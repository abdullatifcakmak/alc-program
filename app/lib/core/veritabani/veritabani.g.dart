// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'veritabani.dart';

// ignore_for_file: type=lint
class $AyarlarTable extends Ayarlar with TableInfo<$AyarlarTable, AyarSatiri> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyarlarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anahtarMeta = const VerificationMeta(
    'anahtar',
  );
  @override
  late final GeneratedColumn<String> anahtar = GeneratedColumn<String>(
    'anahtar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _degerMeta = const VerificationMeta('deger');
  @override
  late final GeneratedColumn<String> deger = GeneratedColumn<String>(
    'deger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [anahtar, deger];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayarlar';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyarSatiri> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anahtar')) {
      context.handle(
        _anahtarMeta,
        anahtar.isAcceptableOrUnknown(data['anahtar']!, _anahtarMeta),
      );
    } else if (isInserting) {
      context.missing(_anahtarMeta);
    }
    if (data.containsKey('deger')) {
      context.handle(
        _degerMeta,
        deger.isAcceptableOrUnknown(data['deger']!, _degerMeta),
      );
    } else if (isInserting) {
      context.missing(_degerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anahtar};
  @override
  AyarSatiri map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyarSatiri(
      anahtar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anahtar'],
      )!,
      deger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deger'],
      )!,
    );
  }

  @override
  $AyarlarTable createAlias(String alias) {
    return $AyarlarTable(attachedDatabase, alias);
  }
}

class AyarSatiri extends DataClass implements Insertable<AyarSatiri> {
  final String anahtar;
  final String deger;
  const AyarSatiri({required this.anahtar, required this.deger});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anahtar'] = Variable<String>(anahtar);
    map['deger'] = Variable<String>(deger);
    return map;
  }

  AyarlarCompanion toCompanion(bool nullToAbsent) {
    return AyarlarCompanion(anahtar: Value(anahtar), deger: Value(deger));
  }

  factory AyarSatiri.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyarSatiri(
      anahtar: serializer.fromJson<String>(json['anahtar']),
      deger: serializer.fromJson<String>(json['deger']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anahtar': serializer.toJson<String>(anahtar),
      'deger': serializer.toJson<String>(deger),
    };
  }

  AyarSatiri copyWith({String? anahtar, String? deger}) =>
      AyarSatiri(anahtar: anahtar ?? this.anahtar, deger: deger ?? this.deger);
  AyarSatiri copyWithCompanion(AyarlarCompanion data) {
    return AyarSatiri(
      anahtar: data.anahtar.present ? data.anahtar.value : this.anahtar,
      deger: data.deger.present ? data.deger.value : this.deger,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyarSatiri(')
          ..write('anahtar: $anahtar, ')
          ..write('deger: $deger')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anahtar, deger);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyarSatiri &&
          other.anahtar == this.anahtar &&
          other.deger == this.deger);
}

class AyarlarCompanion extends UpdateCompanion<AyarSatiri> {
  final Value<String> anahtar;
  final Value<String> deger;
  final Value<int> rowid;
  const AyarlarCompanion({
    this.anahtar = const Value.absent(),
    this.deger = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyarlarCompanion.insert({
    required String anahtar,
    required String deger,
    this.rowid = const Value.absent(),
  }) : anahtar = Value(anahtar),
       deger = Value(deger);
  static Insertable<AyarSatiri> custom({
    Expression<String>? anahtar,
    Expression<String>? deger,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anahtar != null) 'anahtar': anahtar,
      if (deger != null) 'deger': deger,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyarlarCompanion copyWith({
    Value<String>? anahtar,
    Value<String>? deger,
    Value<int>? rowid,
  }) {
    return AyarlarCompanion(
      anahtar: anahtar ?? this.anahtar,
      deger: deger ?? this.deger,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anahtar.present) {
      map['anahtar'] = Variable<String>(anahtar.value);
    }
    if (deger.present) {
      map['deger'] = Variable<String>(deger.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyarlarCompanion(')
          ..write('anahtar: $anahtar, ')
          ..write('deger: $deger, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KariyerProfiliTable extends KariyerProfili
    with TableInfo<$KariyerProfiliTable, Profil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerProfiliTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _adSoyadMeta = const VerificationMeta(
    'adSoyad',
  );
  @override
  late final GeneratedColumn<String> adSoyad = GeneratedColumn<String>(
    'ad_soyad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unvanMeta = const VerificationMeta('unvan');
  @override
  late final GeneratedColumn<String> unvan = GeneratedColumn<String>(
    'unvan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _epostaMeta = const VerificationMeta('eposta');
  @override
  late final GeneratedColumn<String> eposta = GeneratedColumn<String>(
    'eposta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _telefonMeta = const VerificationMeta(
    'telefon',
  );
  @override
  late final GeneratedColumn<String> telefon = GeneratedColumn<String>(
    'telefon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _konumMeta = const VerificationMeta('konum');
  @override
  late final GeneratedColumn<String> konum = GeneratedColumn<String>(
    'konum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _githubMeta = const VerificationMeta('github');
  @override
  late final GeneratedColumn<String> github = GeneratedColumn<String>(
    'github',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linkedinMeta = const VerificationMeta(
    'linkedin',
  );
  @override
  late final GeneratedColumn<String> linkedin = GeneratedColumn<String>(
    'linkedin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _webSitesiMeta = const VerificationMeta(
    'webSitesi',
  );
  @override
  late final GeneratedColumn<String> webSitesi = GeneratedColumn<String>(
    'web_sitesi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ozetTrMeta = const VerificationMeta('ozetTr');
  @override
  late final GeneratedColumn<String> ozetTr = GeneratedColumn<String>(
    'ozet_tr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ozetEnMeta = const VerificationMeta('ozetEn');
  @override
  late final GeneratedColumn<String> ozetEn = GeneratedColumn<String>(
    'ozet_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  hedefRoller = GeneratedColumn<String>(
    'hedef_roller',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($KariyerProfiliTable.$converterhedefRoller);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  calismaSekilleri =
      GeneratedColumn<String>(
        'calisma_sekilleri',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>(
        $KariyerProfiliTable.$convertercalismaSekilleri,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> sehirler =
      GeneratedColumn<String>(
        'sehirler',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($KariyerProfiliTable.$convertersehirler);
  static const VerificationMeta _sehirDegistirmeyeAcikMeta =
      const VerificationMeta('sehirDegistirmeyeAcik');
  @override
  late final GeneratedColumn<bool> sehirDegistirmeyeAcik =
      GeneratedColumn<bool>(
        'sehir_degistirmeye_acik',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sehir_degistirmeye_acik" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _cvTrMeta = const VerificationMeta('cvTr');
  @override
  late final GeneratedColumn<String> cvTr = GeneratedColumn<String>(
    'cv_tr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cvEnMeta = const VerificationMeta('cvEn');
  @override
  late final GeneratedColumn<String> cvEn = GeneratedColumn<String>(
    'cv_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    adSoyad,
    unvan,
    eposta,
    telefon,
    konum,
    github,
    linkedin,
    webSitesi,
    ozetTr,
    ozetEn,
    hedefRoller,
    calismaSekilleri,
    sehirler,
    sehirDegistirmeyeAcik,
    cvTr,
    cvEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_profil';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad_soyad')) {
      context.handle(
        _adSoyadMeta,
        adSoyad.isAcceptableOrUnknown(data['ad_soyad']!, _adSoyadMeta),
      );
    }
    if (data.containsKey('unvan')) {
      context.handle(
        _unvanMeta,
        unvan.isAcceptableOrUnknown(data['unvan']!, _unvanMeta),
      );
    }
    if (data.containsKey('eposta')) {
      context.handle(
        _epostaMeta,
        eposta.isAcceptableOrUnknown(data['eposta']!, _epostaMeta),
      );
    }
    if (data.containsKey('telefon')) {
      context.handle(
        _telefonMeta,
        telefon.isAcceptableOrUnknown(data['telefon']!, _telefonMeta),
      );
    }
    if (data.containsKey('konum')) {
      context.handle(
        _konumMeta,
        konum.isAcceptableOrUnknown(data['konum']!, _konumMeta),
      );
    }
    if (data.containsKey('github')) {
      context.handle(
        _githubMeta,
        github.isAcceptableOrUnknown(data['github']!, _githubMeta),
      );
    }
    if (data.containsKey('linkedin')) {
      context.handle(
        _linkedinMeta,
        linkedin.isAcceptableOrUnknown(data['linkedin']!, _linkedinMeta),
      );
    }
    if (data.containsKey('web_sitesi')) {
      context.handle(
        _webSitesiMeta,
        webSitesi.isAcceptableOrUnknown(data['web_sitesi']!, _webSitesiMeta),
      );
    }
    if (data.containsKey('ozet_tr')) {
      context.handle(
        _ozetTrMeta,
        ozetTr.isAcceptableOrUnknown(data['ozet_tr']!, _ozetTrMeta),
      );
    }
    if (data.containsKey('ozet_en')) {
      context.handle(
        _ozetEnMeta,
        ozetEn.isAcceptableOrUnknown(data['ozet_en']!, _ozetEnMeta),
      );
    }
    if (data.containsKey('sehir_degistirmeye_acik')) {
      context.handle(
        _sehirDegistirmeyeAcikMeta,
        sehirDegistirmeyeAcik.isAcceptableOrUnknown(
          data['sehir_degistirmeye_acik']!,
          _sehirDegistirmeyeAcikMeta,
        ),
      );
    }
    if (data.containsKey('cv_tr')) {
      context.handle(
        _cvTrMeta,
        cvTr.isAcceptableOrUnknown(data['cv_tr']!, _cvTrMeta),
      );
    }
    if (data.containsKey('cv_en')) {
      context.handle(
        _cvEnMeta,
        cvEn.isAcceptableOrUnknown(data['cv_en']!, _cvEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profil(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      adSoyad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad_soyad'],
      )!,
      unvan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unvan'],
      )!,
      eposta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eposta'],
      )!,
      telefon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefon'],
      )!,
      konum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konum'],
      )!,
      github: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}github'],
      )!,
      linkedin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linkedin'],
      )!,
      webSitesi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_sitesi'],
      )!,
      ozetTr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ozet_tr'],
      )!,
      ozetEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ozet_en'],
      )!,
      hedefRoller: $KariyerProfiliTable.$converterhedefRoller.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}hedef_roller'],
        )!,
      ),
      calismaSekilleri: $KariyerProfiliTable.$convertercalismaSekilleri.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}calisma_sekilleri'],
        )!,
      ),
      sehirler: $KariyerProfiliTable.$convertersehirler.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sehirler'],
        )!,
      ),
      sehirDegistirmeyeAcik: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sehir_degistirmeye_acik'],
      )!,
      cvTr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cv_tr'],
      )!,
      cvEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cv_en'],
      )!,
    );
  }

  @override
  $KariyerProfiliTable createAlias(String alias) {
    return $KariyerProfiliTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterhedefRoller =
      const MetinListesi();
  static TypeConverter<List<String>, String> $convertercalismaSekilleri =
      const MetinListesi();
  static TypeConverter<List<String>, String> $convertersehirler =
      const MetinListesi();
}

class Profil extends DataClass implements Insertable<Profil> {
  final int id;
  final String adSoyad;
  final String unvan;
  final String eposta;
  final String telefon;
  final String konum;
  final String github;
  final String linkedin;
  final String webSitesi;

  /// Mailde kullanılacak kısa tanıtım; ilan diline göre biri seçilir.
  final String ozetTr;
  final String ozetEn;
  final List<String> hedefRoller;

  /// [CalismaSekli] adları: yerinde, hibrit, uzaktan.
  final List<String> calismaSekilleri;

  /// Boşsa her şehir uygun.
  final List<String> sehirler;
  final bool sehirDegistirmeyeAcik;

  /// CV dosyalarının yolu (bölüm 6).
  final String cvTr;
  final String cvEn;
  const Profil({
    required this.id,
    required this.adSoyad,
    required this.unvan,
    required this.eposta,
    required this.telefon,
    required this.konum,
    required this.github,
    required this.linkedin,
    required this.webSitesi,
    required this.ozetTr,
    required this.ozetEn,
    required this.hedefRoller,
    required this.calismaSekilleri,
    required this.sehirler,
    required this.sehirDegistirmeyeAcik,
    required this.cvTr,
    required this.cvEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad_soyad'] = Variable<String>(adSoyad);
    map['unvan'] = Variable<String>(unvan);
    map['eposta'] = Variable<String>(eposta);
    map['telefon'] = Variable<String>(telefon);
    map['konum'] = Variable<String>(konum);
    map['github'] = Variable<String>(github);
    map['linkedin'] = Variable<String>(linkedin);
    map['web_sitesi'] = Variable<String>(webSitesi);
    map['ozet_tr'] = Variable<String>(ozetTr);
    map['ozet_en'] = Variable<String>(ozetEn);
    {
      map['hedef_roller'] = Variable<String>(
        $KariyerProfiliTable.$converterhedefRoller.toSql(hedefRoller),
      );
    }
    {
      map['calisma_sekilleri'] = Variable<String>(
        $KariyerProfiliTable.$convertercalismaSekilleri.toSql(calismaSekilleri),
      );
    }
    {
      map['sehirler'] = Variable<String>(
        $KariyerProfiliTable.$convertersehirler.toSql(sehirler),
      );
    }
    map['sehir_degistirmeye_acik'] = Variable<bool>(sehirDegistirmeyeAcik);
    map['cv_tr'] = Variable<String>(cvTr);
    map['cv_en'] = Variable<String>(cvEn);
    return map;
  }

  KariyerProfiliCompanion toCompanion(bool nullToAbsent) {
    return KariyerProfiliCompanion(
      id: Value(id),
      adSoyad: Value(adSoyad),
      unvan: Value(unvan),
      eposta: Value(eposta),
      telefon: Value(telefon),
      konum: Value(konum),
      github: Value(github),
      linkedin: Value(linkedin),
      webSitesi: Value(webSitesi),
      ozetTr: Value(ozetTr),
      ozetEn: Value(ozetEn),
      hedefRoller: Value(hedefRoller),
      calismaSekilleri: Value(calismaSekilleri),
      sehirler: Value(sehirler),
      sehirDegistirmeyeAcik: Value(sehirDegistirmeyeAcik),
      cvTr: Value(cvTr),
      cvEn: Value(cvEn),
    );
  }

  factory Profil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profil(
      id: serializer.fromJson<int>(json['id']),
      adSoyad: serializer.fromJson<String>(json['adSoyad']),
      unvan: serializer.fromJson<String>(json['unvan']),
      eposta: serializer.fromJson<String>(json['eposta']),
      telefon: serializer.fromJson<String>(json['telefon']),
      konum: serializer.fromJson<String>(json['konum']),
      github: serializer.fromJson<String>(json['github']),
      linkedin: serializer.fromJson<String>(json['linkedin']),
      webSitesi: serializer.fromJson<String>(json['webSitesi']),
      ozetTr: serializer.fromJson<String>(json['ozetTr']),
      ozetEn: serializer.fromJson<String>(json['ozetEn']),
      hedefRoller: serializer.fromJson<List<String>>(json['hedefRoller']),
      calismaSekilleri: serializer.fromJson<List<String>>(
        json['calismaSekilleri'],
      ),
      sehirler: serializer.fromJson<List<String>>(json['sehirler']),
      sehirDegistirmeyeAcik: serializer.fromJson<bool>(
        json['sehirDegistirmeyeAcik'],
      ),
      cvTr: serializer.fromJson<String>(json['cvTr']),
      cvEn: serializer.fromJson<String>(json['cvEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'adSoyad': serializer.toJson<String>(adSoyad),
      'unvan': serializer.toJson<String>(unvan),
      'eposta': serializer.toJson<String>(eposta),
      'telefon': serializer.toJson<String>(telefon),
      'konum': serializer.toJson<String>(konum),
      'github': serializer.toJson<String>(github),
      'linkedin': serializer.toJson<String>(linkedin),
      'webSitesi': serializer.toJson<String>(webSitesi),
      'ozetTr': serializer.toJson<String>(ozetTr),
      'ozetEn': serializer.toJson<String>(ozetEn),
      'hedefRoller': serializer.toJson<List<String>>(hedefRoller),
      'calismaSekilleri': serializer.toJson<List<String>>(calismaSekilleri),
      'sehirler': serializer.toJson<List<String>>(sehirler),
      'sehirDegistirmeyeAcik': serializer.toJson<bool>(sehirDegistirmeyeAcik),
      'cvTr': serializer.toJson<String>(cvTr),
      'cvEn': serializer.toJson<String>(cvEn),
    };
  }

  Profil copyWith({
    int? id,
    String? adSoyad,
    String? unvan,
    String? eposta,
    String? telefon,
    String? konum,
    String? github,
    String? linkedin,
    String? webSitesi,
    String? ozetTr,
    String? ozetEn,
    List<String>? hedefRoller,
    List<String>? calismaSekilleri,
    List<String>? sehirler,
    bool? sehirDegistirmeyeAcik,
    String? cvTr,
    String? cvEn,
  }) => Profil(
    id: id ?? this.id,
    adSoyad: adSoyad ?? this.adSoyad,
    unvan: unvan ?? this.unvan,
    eposta: eposta ?? this.eposta,
    telefon: telefon ?? this.telefon,
    konum: konum ?? this.konum,
    github: github ?? this.github,
    linkedin: linkedin ?? this.linkedin,
    webSitesi: webSitesi ?? this.webSitesi,
    ozetTr: ozetTr ?? this.ozetTr,
    ozetEn: ozetEn ?? this.ozetEn,
    hedefRoller: hedefRoller ?? this.hedefRoller,
    calismaSekilleri: calismaSekilleri ?? this.calismaSekilleri,
    sehirler: sehirler ?? this.sehirler,
    sehirDegistirmeyeAcik: sehirDegistirmeyeAcik ?? this.sehirDegistirmeyeAcik,
    cvTr: cvTr ?? this.cvTr,
    cvEn: cvEn ?? this.cvEn,
  );
  Profil copyWithCompanion(KariyerProfiliCompanion data) {
    return Profil(
      id: data.id.present ? data.id.value : this.id,
      adSoyad: data.adSoyad.present ? data.adSoyad.value : this.adSoyad,
      unvan: data.unvan.present ? data.unvan.value : this.unvan,
      eposta: data.eposta.present ? data.eposta.value : this.eposta,
      telefon: data.telefon.present ? data.telefon.value : this.telefon,
      konum: data.konum.present ? data.konum.value : this.konum,
      github: data.github.present ? data.github.value : this.github,
      linkedin: data.linkedin.present ? data.linkedin.value : this.linkedin,
      webSitesi: data.webSitesi.present ? data.webSitesi.value : this.webSitesi,
      ozetTr: data.ozetTr.present ? data.ozetTr.value : this.ozetTr,
      ozetEn: data.ozetEn.present ? data.ozetEn.value : this.ozetEn,
      hedefRoller: data.hedefRoller.present
          ? data.hedefRoller.value
          : this.hedefRoller,
      calismaSekilleri: data.calismaSekilleri.present
          ? data.calismaSekilleri.value
          : this.calismaSekilleri,
      sehirler: data.sehirler.present ? data.sehirler.value : this.sehirler,
      sehirDegistirmeyeAcik: data.sehirDegistirmeyeAcik.present
          ? data.sehirDegistirmeyeAcik.value
          : this.sehirDegistirmeyeAcik,
      cvTr: data.cvTr.present ? data.cvTr.value : this.cvTr,
      cvEn: data.cvEn.present ? data.cvEn.value : this.cvEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profil(')
          ..write('id: $id, ')
          ..write('adSoyad: $adSoyad, ')
          ..write('unvan: $unvan, ')
          ..write('eposta: $eposta, ')
          ..write('telefon: $telefon, ')
          ..write('konum: $konum, ')
          ..write('github: $github, ')
          ..write('linkedin: $linkedin, ')
          ..write('webSitesi: $webSitesi, ')
          ..write('ozetTr: $ozetTr, ')
          ..write('ozetEn: $ozetEn, ')
          ..write('hedefRoller: $hedefRoller, ')
          ..write('calismaSekilleri: $calismaSekilleri, ')
          ..write('sehirler: $sehirler, ')
          ..write('sehirDegistirmeyeAcik: $sehirDegistirmeyeAcik, ')
          ..write('cvTr: $cvTr, ')
          ..write('cvEn: $cvEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    adSoyad,
    unvan,
    eposta,
    telefon,
    konum,
    github,
    linkedin,
    webSitesi,
    ozetTr,
    ozetEn,
    hedefRoller,
    calismaSekilleri,
    sehirler,
    sehirDegistirmeyeAcik,
    cvTr,
    cvEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profil &&
          other.id == this.id &&
          other.adSoyad == this.adSoyad &&
          other.unvan == this.unvan &&
          other.eposta == this.eposta &&
          other.telefon == this.telefon &&
          other.konum == this.konum &&
          other.github == this.github &&
          other.linkedin == this.linkedin &&
          other.webSitesi == this.webSitesi &&
          other.ozetTr == this.ozetTr &&
          other.ozetEn == this.ozetEn &&
          other.hedefRoller == this.hedefRoller &&
          other.calismaSekilleri == this.calismaSekilleri &&
          other.sehirler == this.sehirler &&
          other.sehirDegistirmeyeAcik == this.sehirDegistirmeyeAcik &&
          other.cvTr == this.cvTr &&
          other.cvEn == this.cvEn);
}

class KariyerProfiliCompanion extends UpdateCompanion<Profil> {
  final Value<int> id;
  final Value<String> adSoyad;
  final Value<String> unvan;
  final Value<String> eposta;
  final Value<String> telefon;
  final Value<String> konum;
  final Value<String> github;
  final Value<String> linkedin;
  final Value<String> webSitesi;
  final Value<String> ozetTr;
  final Value<String> ozetEn;
  final Value<List<String>> hedefRoller;
  final Value<List<String>> calismaSekilleri;
  final Value<List<String>> sehirler;
  final Value<bool> sehirDegistirmeyeAcik;
  final Value<String> cvTr;
  final Value<String> cvEn;
  const KariyerProfiliCompanion({
    this.id = const Value.absent(),
    this.adSoyad = const Value.absent(),
    this.unvan = const Value.absent(),
    this.eposta = const Value.absent(),
    this.telefon = const Value.absent(),
    this.konum = const Value.absent(),
    this.github = const Value.absent(),
    this.linkedin = const Value.absent(),
    this.webSitesi = const Value.absent(),
    this.ozetTr = const Value.absent(),
    this.ozetEn = const Value.absent(),
    this.hedefRoller = const Value.absent(),
    this.calismaSekilleri = const Value.absent(),
    this.sehirler = const Value.absent(),
    this.sehirDegistirmeyeAcik = const Value.absent(),
    this.cvTr = const Value.absent(),
    this.cvEn = const Value.absent(),
  });
  KariyerProfiliCompanion.insert({
    this.id = const Value.absent(),
    this.adSoyad = const Value.absent(),
    this.unvan = const Value.absent(),
    this.eposta = const Value.absent(),
    this.telefon = const Value.absent(),
    this.konum = const Value.absent(),
    this.github = const Value.absent(),
    this.linkedin = const Value.absent(),
    this.webSitesi = const Value.absent(),
    this.ozetTr = const Value.absent(),
    this.ozetEn = const Value.absent(),
    this.hedefRoller = const Value.absent(),
    this.calismaSekilleri = const Value.absent(),
    this.sehirler = const Value.absent(),
    this.sehirDegistirmeyeAcik = const Value.absent(),
    this.cvTr = const Value.absent(),
    this.cvEn = const Value.absent(),
  });
  static Insertable<Profil> custom({
    Expression<int>? id,
    Expression<String>? adSoyad,
    Expression<String>? unvan,
    Expression<String>? eposta,
    Expression<String>? telefon,
    Expression<String>? konum,
    Expression<String>? github,
    Expression<String>? linkedin,
    Expression<String>? webSitesi,
    Expression<String>? ozetTr,
    Expression<String>? ozetEn,
    Expression<String>? hedefRoller,
    Expression<String>? calismaSekilleri,
    Expression<String>? sehirler,
    Expression<bool>? sehirDegistirmeyeAcik,
    Expression<String>? cvTr,
    Expression<String>? cvEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (adSoyad != null) 'ad_soyad': adSoyad,
      if (unvan != null) 'unvan': unvan,
      if (eposta != null) 'eposta': eposta,
      if (telefon != null) 'telefon': telefon,
      if (konum != null) 'konum': konum,
      if (github != null) 'github': github,
      if (linkedin != null) 'linkedin': linkedin,
      if (webSitesi != null) 'web_sitesi': webSitesi,
      if (ozetTr != null) 'ozet_tr': ozetTr,
      if (ozetEn != null) 'ozet_en': ozetEn,
      if (hedefRoller != null) 'hedef_roller': hedefRoller,
      if (calismaSekilleri != null) 'calisma_sekilleri': calismaSekilleri,
      if (sehirler != null) 'sehirler': sehirler,
      if (sehirDegistirmeyeAcik != null)
        'sehir_degistirmeye_acik': sehirDegistirmeyeAcik,
      if (cvTr != null) 'cv_tr': cvTr,
      if (cvEn != null) 'cv_en': cvEn,
    });
  }

  KariyerProfiliCompanion copyWith({
    Value<int>? id,
    Value<String>? adSoyad,
    Value<String>? unvan,
    Value<String>? eposta,
    Value<String>? telefon,
    Value<String>? konum,
    Value<String>? github,
    Value<String>? linkedin,
    Value<String>? webSitesi,
    Value<String>? ozetTr,
    Value<String>? ozetEn,
    Value<List<String>>? hedefRoller,
    Value<List<String>>? calismaSekilleri,
    Value<List<String>>? sehirler,
    Value<bool>? sehirDegistirmeyeAcik,
    Value<String>? cvTr,
    Value<String>? cvEn,
  }) {
    return KariyerProfiliCompanion(
      id: id ?? this.id,
      adSoyad: adSoyad ?? this.adSoyad,
      unvan: unvan ?? this.unvan,
      eposta: eposta ?? this.eposta,
      telefon: telefon ?? this.telefon,
      konum: konum ?? this.konum,
      github: github ?? this.github,
      linkedin: linkedin ?? this.linkedin,
      webSitesi: webSitesi ?? this.webSitesi,
      ozetTr: ozetTr ?? this.ozetTr,
      ozetEn: ozetEn ?? this.ozetEn,
      hedefRoller: hedefRoller ?? this.hedefRoller,
      calismaSekilleri: calismaSekilleri ?? this.calismaSekilleri,
      sehirler: sehirler ?? this.sehirler,
      sehirDegistirmeyeAcik:
          sehirDegistirmeyeAcik ?? this.sehirDegistirmeyeAcik,
      cvTr: cvTr ?? this.cvTr,
      cvEn: cvEn ?? this.cvEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (adSoyad.present) {
      map['ad_soyad'] = Variable<String>(adSoyad.value);
    }
    if (unvan.present) {
      map['unvan'] = Variable<String>(unvan.value);
    }
    if (eposta.present) {
      map['eposta'] = Variable<String>(eposta.value);
    }
    if (telefon.present) {
      map['telefon'] = Variable<String>(telefon.value);
    }
    if (konum.present) {
      map['konum'] = Variable<String>(konum.value);
    }
    if (github.present) {
      map['github'] = Variable<String>(github.value);
    }
    if (linkedin.present) {
      map['linkedin'] = Variable<String>(linkedin.value);
    }
    if (webSitesi.present) {
      map['web_sitesi'] = Variable<String>(webSitesi.value);
    }
    if (ozetTr.present) {
      map['ozet_tr'] = Variable<String>(ozetTr.value);
    }
    if (ozetEn.present) {
      map['ozet_en'] = Variable<String>(ozetEn.value);
    }
    if (hedefRoller.present) {
      map['hedef_roller'] = Variable<String>(
        $KariyerProfiliTable.$converterhedefRoller.toSql(hedefRoller.value),
      );
    }
    if (calismaSekilleri.present) {
      map['calisma_sekilleri'] = Variable<String>(
        $KariyerProfiliTable.$convertercalismaSekilleri.toSql(
          calismaSekilleri.value,
        ),
      );
    }
    if (sehirler.present) {
      map['sehirler'] = Variable<String>(
        $KariyerProfiliTable.$convertersehirler.toSql(sehirler.value),
      );
    }
    if (sehirDegistirmeyeAcik.present) {
      map['sehir_degistirmeye_acik'] = Variable<bool>(
        sehirDegistirmeyeAcik.value,
      );
    }
    if (cvTr.present) {
      map['cv_tr'] = Variable<String>(cvTr.value);
    }
    if (cvEn.present) {
      map['cv_en'] = Variable<String>(cvEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerProfiliCompanion(')
          ..write('id: $id, ')
          ..write('adSoyad: $adSoyad, ')
          ..write('unvan: $unvan, ')
          ..write('eposta: $eposta, ')
          ..write('telefon: $telefon, ')
          ..write('konum: $konum, ')
          ..write('github: $github, ')
          ..write('linkedin: $linkedin, ')
          ..write('webSitesi: $webSitesi, ')
          ..write('ozetTr: $ozetTr, ')
          ..write('ozetEn: $ozetEn, ')
          ..write('hedefRoller: $hedefRoller, ')
          ..write('calismaSekilleri: $calismaSekilleri, ')
          ..write('sehirler: $sehirler, ')
          ..write('sehirDegistirmeyeAcik: $sehirDegistirmeyeAcik, ')
          ..write('cvTr: $cvTr, ')
          ..write('cvEn: $cvEn')
          ..write(')'))
        .toString();
  }
}

class $KariyerBecerileriTable extends KariyerBecerileri
    with TableInfo<$KariyerBecerileriTable, Beceri> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerBecerileriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seviyeMeta = const VerificationMeta('seviye');
  @override
  late final GeneratedColumn<int> seviye = GeneratedColumn<int>(
    'seviye',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  esAnlamlilar = GeneratedColumn<String>(
    'es_anlamlilar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($KariyerBecerileriTable.$converteresAnlamlilar);
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, ad, seviye, esAnlamlilar, sira];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_beceri';
  @override
  VerificationContext validateIntegrity(
    Insertable<Beceri> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('seviye')) {
      context.handle(
        _seviyeMeta,
        seviye.isAcceptableOrUnknown(data['seviye']!, _seviyeMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Beceri map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Beceri(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      seviye: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seviye'],
      )!,
      esAnlamlilar: $KariyerBecerileriTable.$converteresAnlamlilar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}es_anlamlilar'],
        )!,
      ),
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $KariyerBecerileriTable createAlias(String alias) {
    return $KariyerBecerileriTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteresAnlamlilar =
      const MetinListesi();
}

class Beceri extends DataClass implements Insertable<Beceri> {
  final int id;
  final String ad;

  /// [BeceriSeviyesi] değeri: 1 temel, 2 iyi, 3 çok iyi.
  final int seviye;

  /// İlanlarda geçebilecek başka yazılışlar ("Nest.js", "Postgres").
  final List<String> esAnlamlilar;
  final int sira;
  const Beceri({
    required this.id,
    required this.ad,
    required this.seviye,
    required this.esAnlamlilar,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad'] = Variable<String>(ad);
    map['seviye'] = Variable<int>(seviye);
    {
      map['es_anlamlilar'] = Variable<String>(
        $KariyerBecerileriTable.$converteresAnlamlilar.toSql(esAnlamlilar),
      );
    }
    map['sira'] = Variable<int>(sira);
    return map;
  }

  KariyerBecerileriCompanion toCompanion(bool nullToAbsent) {
    return KariyerBecerileriCompanion(
      id: Value(id),
      ad: Value(ad),
      seviye: Value(seviye),
      esAnlamlilar: Value(esAnlamlilar),
      sira: Value(sira),
    );
  }

  factory Beceri.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Beceri(
      id: serializer.fromJson<int>(json['id']),
      ad: serializer.fromJson<String>(json['ad']),
      seviye: serializer.fromJson<int>(json['seviye']),
      esAnlamlilar: serializer.fromJson<List<String>>(json['esAnlamlilar']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ad': serializer.toJson<String>(ad),
      'seviye': serializer.toJson<int>(seviye),
      'esAnlamlilar': serializer.toJson<List<String>>(esAnlamlilar),
      'sira': serializer.toJson<int>(sira),
    };
  }

  Beceri copyWith({
    int? id,
    String? ad,
    int? seviye,
    List<String>? esAnlamlilar,
    int? sira,
  }) => Beceri(
    id: id ?? this.id,
    ad: ad ?? this.ad,
    seviye: seviye ?? this.seviye,
    esAnlamlilar: esAnlamlilar ?? this.esAnlamlilar,
    sira: sira ?? this.sira,
  );
  Beceri copyWithCompanion(KariyerBecerileriCompanion data) {
    return Beceri(
      id: data.id.present ? data.id.value : this.id,
      ad: data.ad.present ? data.ad.value : this.ad,
      seviye: data.seviye.present ? data.seviye.value : this.seviye,
      esAnlamlilar: data.esAnlamlilar.present
          ? data.esAnlamlilar.value
          : this.esAnlamlilar,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Beceri(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('seviye: $seviye, ')
          ..write('esAnlamlilar: $esAnlamlilar, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ad, seviye, esAnlamlilar, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Beceri &&
          other.id == this.id &&
          other.ad == this.ad &&
          other.seviye == this.seviye &&
          other.esAnlamlilar == this.esAnlamlilar &&
          other.sira == this.sira);
}

class KariyerBecerileriCompanion extends UpdateCompanion<Beceri> {
  final Value<int> id;
  final Value<String> ad;
  final Value<int> seviye;
  final Value<List<String>> esAnlamlilar;
  final Value<int> sira;
  const KariyerBecerileriCompanion({
    this.id = const Value.absent(),
    this.ad = const Value.absent(),
    this.seviye = const Value.absent(),
    this.esAnlamlilar = const Value.absent(),
    this.sira = const Value.absent(),
  });
  KariyerBecerileriCompanion.insert({
    this.id = const Value.absent(),
    required String ad,
    this.seviye = const Value.absent(),
    this.esAnlamlilar = const Value.absent(),
    this.sira = const Value.absent(),
  }) : ad = Value(ad);
  static Insertable<Beceri> custom({
    Expression<int>? id,
    Expression<String>? ad,
    Expression<int>? seviye,
    Expression<String>? esAnlamlilar,
    Expression<int>? sira,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ad != null) 'ad': ad,
      if (seviye != null) 'seviye': seviye,
      if (esAnlamlilar != null) 'es_anlamlilar': esAnlamlilar,
      if (sira != null) 'sira': sira,
    });
  }

  KariyerBecerileriCompanion copyWith({
    Value<int>? id,
    Value<String>? ad,
    Value<int>? seviye,
    Value<List<String>>? esAnlamlilar,
    Value<int>? sira,
  }) {
    return KariyerBecerileriCompanion(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      seviye: seviye ?? this.seviye,
      esAnlamlilar: esAnlamlilar ?? this.esAnlamlilar,
      sira: sira ?? this.sira,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (seviye.present) {
      map['seviye'] = Variable<int>(seviye.value);
    }
    if (esAnlamlilar.present) {
      map['es_anlamlilar'] = Variable<String>(
        $KariyerBecerileriTable.$converteresAnlamlilar.toSql(
          esAnlamlilar.value,
        ),
      );
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerBecerileriCompanion(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('seviye: $seviye, ')
          ..write('esAnlamlilar: $esAnlamlilar, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }
}

class $KariyerProjeleriTable extends KariyerProjeleri
    with TableInfo<$KariyerProjeleriTable, Proje> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerProjeleriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baglantiMeta = const VerificationMeta(
    'baglanti',
  );
  @override
  late final GeneratedColumn<String> baglanti = GeneratedColumn<String>(
    'baglanti',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  teknolojiler = GeneratedColumn<String>(
    'teknolojiler',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($KariyerProjeleriTable.$converterteknolojiler);
  static const VerificationMeta _anlatimTrMeta = const VerificationMeta(
    'anlatimTr',
  );
  @override
  late final GeneratedColumn<String> anlatimTr = GeneratedColumn<String>(
    'anlatim_tr',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _anlatimEnMeta = const VerificationMeta(
    'anlatimEn',
  );
  @override
  late final GeneratedColumn<String> anlatimEn = GeneratedColumn<String>(
    'anlatim_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ad,
    baglanti,
    teknolojiler,
    anlatimTr,
    anlatimEn,
    sira,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_proje';
  @override
  VerificationContext validateIntegrity(
    Insertable<Proje> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('baglanti')) {
      context.handle(
        _baglantiMeta,
        baglanti.isAcceptableOrUnknown(data['baglanti']!, _baglantiMeta),
      );
    }
    if (data.containsKey('anlatim_tr')) {
      context.handle(
        _anlatimTrMeta,
        anlatimTr.isAcceptableOrUnknown(data['anlatim_tr']!, _anlatimTrMeta),
      );
    }
    if (data.containsKey('anlatim_en')) {
      context.handle(
        _anlatimEnMeta,
        anlatimEn.isAcceptableOrUnknown(data['anlatim_en']!, _anlatimEnMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Proje map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Proje(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      baglanti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baglanti'],
      )!,
      teknolojiler: $KariyerProjeleriTable.$converterteknolojiler.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}teknolojiler'],
        )!,
      ),
      anlatimTr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anlatim_tr'],
      )!,
      anlatimEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anlatim_en'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $KariyerProjeleriTable createAlias(String alias) {
    return $KariyerProjeleriTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterteknolojiler =
      const MetinListesi();
}

class Proje extends DataClass implements Insertable<Proje> {
  final int id;
  final String ad;
  final String baglanti;
  final List<String> teknolojiler;
  final String anlatimTr;
  final String anlatimEn;
  final int sira;
  const Proje({
    required this.id,
    required this.ad,
    required this.baglanti,
    required this.teknolojiler,
    required this.anlatimTr,
    required this.anlatimEn,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad'] = Variable<String>(ad);
    map['baglanti'] = Variable<String>(baglanti);
    {
      map['teknolojiler'] = Variable<String>(
        $KariyerProjeleriTable.$converterteknolojiler.toSql(teknolojiler),
      );
    }
    map['anlatim_tr'] = Variable<String>(anlatimTr);
    map['anlatim_en'] = Variable<String>(anlatimEn);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  KariyerProjeleriCompanion toCompanion(bool nullToAbsent) {
    return KariyerProjeleriCompanion(
      id: Value(id),
      ad: Value(ad),
      baglanti: Value(baglanti),
      teknolojiler: Value(teknolojiler),
      anlatimTr: Value(anlatimTr),
      anlatimEn: Value(anlatimEn),
      sira: Value(sira),
    );
  }

  factory Proje.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Proje(
      id: serializer.fromJson<int>(json['id']),
      ad: serializer.fromJson<String>(json['ad']),
      baglanti: serializer.fromJson<String>(json['baglanti']),
      teknolojiler: serializer.fromJson<List<String>>(json['teknolojiler']),
      anlatimTr: serializer.fromJson<String>(json['anlatimTr']),
      anlatimEn: serializer.fromJson<String>(json['anlatimEn']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ad': serializer.toJson<String>(ad),
      'baglanti': serializer.toJson<String>(baglanti),
      'teknolojiler': serializer.toJson<List<String>>(teknolojiler),
      'anlatimTr': serializer.toJson<String>(anlatimTr),
      'anlatimEn': serializer.toJson<String>(anlatimEn),
      'sira': serializer.toJson<int>(sira),
    };
  }

  Proje copyWith({
    int? id,
    String? ad,
    String? baglanti,
    List<String>? teknolojiler,
    String? anlatimTr,
    String? anlatimEn,
    int? sira,
  }) => Proje(
    id: id ?? this.id,
    ad: ad ?? this.ad,
    baglanti: baglanti ?? this.baglanti,
    teknolojiler: teknolojiler ?? this.teknolojiler,
    anlatimTr: anlatimTr ?? this.anlatimTr,
    anlatimEn: anlatimEn ?? this.anlatimEn,
    sira: sira ?? this.sira,
  );
  Proje copyWithCompanion(KariyerProjeleriCompanion data) {
    return Proje(
      id: data.id.present ? data.id.value : this.id,
      ad: data.ad.present ? data.ad.value : this.ad,
      baglanti: data.baglanti.present ? data.baglanti.value : this.baglanti,
      teknolojiler: data.teknolojiler.present
          ? data.teknolojiler.value
          : this.teknolojiler,
      anlatimTr: data.anlatimTr.present ? data.anlatimTr.value : this.anlatimTr,
      anlatimEn: data.anlatimEn.present ? data.anlatimEn.value : this.anlatimEn,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Proje(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('baglanti: $baglanti, ')
          ..write('teknolojiler: $teknolojiler, ')
          ..write('anlatimTr: $anlatimTr, ')
          ..write('anlatimEn: $anlatimEn, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ad, baglanti, teknolojiler, anlatimTr, anlatimEn, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Proje &&
          other.id == this.id &&
          other.ad == this.ad &&
          other.baglanti == this.baglanti &&
          other.teknolojiler == this.teknolojiler &&
          other.anlatimTr == this.anlatimTr &&
          other.anlatimEn == this.anlatimEn &&
          other.sira == this.sira);
}

class KariyerProjeleriCompanion extends UpdateCompanion<Proje> {
  final Value<int> id;
  final Value<String> ad;
  final Value<String> baglanti;
  final Value<List<String>> teknolojiler;
  final Value<String> anlatimTr;
  final Value<String> anlatimEn;
  final Value<int> sira;
  const KariyerProjeleriCompanion({
    this.id = const Value.absent(),
    this.ad = const Value.absent(),
    this.baglanti = const Value.absent(),
    this.teknolojiler = const Value.absent(),
    this.anlatimTr = const Value.absent(),
    this.anlatimEn = const Value.absent(),
    this.sira = const Value.absent(),
  });
  KariyerProjeleriCompanion.insert({
    this.id = const Value.absent(),
    required String ad,
    this.baglanti = const Value.absent(),
    this.teknolojiler = const Value.absent(),
    this.anlatimTr = const Value.absent(),
    this.anlatimEn = const Value.absent(),
    this.sira = const Value.absent(),
  }) : ad = Value(ad);
  static Insertable<Proje> custom({
    Expression<int>? id,
    Expression<String>? ad,
    Expression<String>? baglanti,
    Expression<String>? teknolojiler,
    Expression<String>? anlatimTr,
    Expression<String>? anlatimEn,
    Expression<int>? sira,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ad != null) 'ad': ad,
      if (baglanti != null) 'baglanti': baglanti,
      if (teknolojiler != null) 'teknolojiler': teknolojiler,
      if (anlatimTr != null) 'anlatim_tr': anlatimTr,
      if (anlatimEn != null) 'anlatim_en': anlatimEn,
      if (sira != null) 'sira': sira,
    });
  }

  KariyerProjeleriCompanion copyWith({
    Value<int>? id,
    Value<String>? ad,
    Value<String>? baglanti,
    Value<List<String>>? teknolojiler,
    Value<String>? anlatimTr,
    Value<String>? anlatimEn,
    Value<int>? sira,
  }) {
    return KariyerProjeleriCompanion(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      baglanti: baglanti ?? this.baglanti,
      teknolojiler: teknolojiler ?? this.teknolojiler,
      anlatimTr: anlatimTr ?? this.anlatimTr,
      anlatimEn: anlatimEn ?? this.anlatimEn,
      sira: sira ?? this.sira,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (baglanti.present) {
      map['baglanti'] = Variable<String>(baglanti.value);
    }
    if (teknolojiler.present) {
      map['teknolojiler'] = Variable<String>(
        $KariyerProjeleriTable.$converterteknolojiler.toSql(teknolojiler.value),
      );
    }
    if (anlatimTr.present) {
      map['anlatim_tr'] = Variable<String>(anlatimTr.value);
    }
    if (anlatimEn.present) {
      map['anlatim_en'] = Variable<String>(anlatimEn.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerProjeleriCompanion(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('baglanti: $baglanti, ')
          ..write('teknolojiler: $teknolojiler, ')
          ..write('anlatimTr: $anlatimTr, ')
          ..write('anlatimEn: $anlatimEn, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }
}

class $KariyerIlanlariTable extends KariyerIlanlari
    with TableInfo<$KariyerIlanlariTable, Ilan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerIlanlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kaynakMeta = const VerificationMeta('kaynak');
  @override
  late final GeneratedColumn<String> kaynak = GeneratedColumn<String>(
    'kaynak',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kaynakIlanIdMeta = const VerificationMeta(
    'kaynakIlanId',
  );
  @override
  late final GeneratedColumn<String> kaynakIlanId = GeneratedColumn<String>(
    'kaynak_ilan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baslikMeta = const VerificationMeta('baslik');
  @override
  late final GeneratedColumn<String> baslik = GeneratedColumn<String>(
    'baslik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firmaMeta = const VerificationMeta('firma');
  @override
  late final GeneratedColumn<String> firma = GeneratedColumn<String>(
    'firma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _konumMeta = const VerificationMeta('konum');
  @override
  late final GeneratedColumn<String> konum = GeneratedColumn<String>(
    'konum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _calismaSekliMeta = const VerificationMeta(
    'calismaSekli',
  );
  @override
  late final GeneratedColumn<String> calismaSekli = GeneratedColumn<String>(
    'calisma_sekli',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _baglantiMeta = const VerificationMeta(
    'baglanti',
  );
  @override
  late final GeneratedColumn<String> baglanti = GeneratedColumn<String>(
    'baglanti',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aciklamaMeta = const VerificationMeta(
    'aciklama',
  );
  @override
  late final GeneratedColumn<String> aciklama = GeneratedColumn<String>(
    'aciklama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _maasMeta = const VerificationMeta('maas');
  @override
  late final GeneratedColumn<String> maas = GeneratedColumn<String>(
    'maas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> etiketler =
      GeneratedColumn<String>(
        'etiketler',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($KariyerIlanlariTable.$converteretiketler);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> epostalar =
      GeneratedColumn<String>(
        'epostalar',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($KariyerIlanlariTable.$converterepostalar);
  static const VerificationMeta _yayinTarihiMeta = const VerificationMeta(
    'yayinTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> yayinTarihi = GeneratedColumn<DateTime>(
    'yayin_tarihi',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bulunmaTarihiMeta = const VerificationMeta(
    'bulunmaTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> bulunmaTarihi =
      GeneratedColumn<DateTime>(
        'bulunma_tarihi',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _gizliMeta = const VerificationMeta('gizli');
  @override
  late final GeneratedColumn<bool> gizli = GeneratedColumn<bool>(
    'gizli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gizli" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kaynak,
    kaynakIlanId,
    baslik,
    firma,
    konum,
    calismaSekli,
    baglanti,
    aciklama,
    maas,
    etiketler,
    epostalar,
    yayinTarihi,
    bulunmaTarihi,
    gizli,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_ilan';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ilan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kaynak')) {
      context.handle(
        _kaynakMeta,
        kaynak.isAcceptableOrUnknown(data['kaynak']!, _kaynakMeta),
      );
    } else if (isInserting) {
      context.missing(_kaynakMeta);
    }
    if (data.containsKey('kaynak_ilan_id')) {
      context.handle(
        _kaynakIlanIdMeta,
        kaynakIlanId.isAcceptableOrUnknown(
          data['kaynak_ilan_id']!,
          _kaynakIlanIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_kaynakIlanIdMeta);
    }
    if (data.containsKey('baslik')) {
      context.handle(
        _baslikMeta,
        baslik.isAcceptableOrUnknown(data['baslik']!, _baslikMeta),
      );
    } else if (isInserting) {
      context.missing(_baslikMeta);
    }
    if (data.containsKey('firma')) {
      context.handle(
        _firmaMeta,
        firma.isAcceptableOrUnknown(data['firma']!, _firmaMeta),
      );
    }
    if (data.containsKey('konum')) {
      context.handle(
        _konumMeta,
        konum.isAcceptableOrUnknown(data['konum']!, _konumMeta),
      );
    }
    if (data.containsKey('calisma_sekli')) {
      context.handle(
        _calismaSekliMeta,
        calismaSekli.isAcceptableOrUnknown(
          data['calisma_sekli']!,
          _calismaSekliMeta,
        ),
      );
    }
    if (data.containsKey('baglanti')) {
      context.handle(
        _baglantiMeta,
        baglanti.isAcceptableOrUnknown(data['baglanti']!, _baglantiMeta),
      );
    }
    if (data.containsKey('aciklama')) {
      context.handle(
        _aciklamaMeta,
        aciklama.isAcceptableOrUnknown(data['aciklama']!, _aciklamaMeta),
      );
    }
    if (data.containsKey('maas')) {
      context.handle(
        _maasMeta,
        maas.isAcceptableOrUnknown(data['maas']!, _maasMeta),
      );
    }
    if (data.containsKey('yayin_tarihi')) {
      context.handle(
        _yayinTarihiMeta,
        yayinTarihi.isAcceptableOrUnknown(
          data['yayin_tarihi']!,
          _yayinTarihiMeta,
        ),
      );
    }
    if (data.containsKey('bulunma_tarihi')) {
      context.handle(
        _bulunmaTarihiMeta,
        bulunmaTarihi.isAcceptableOrUnknown(
          data['bulunma_tarihi']!,
          _bulunmaTarihiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bulunmaTarihiMeta);
    }
    if (data.containsKey('gizli')) {
      context.handle(
        _gizliMeta,
        gizli.isAcceptableOrUnknown(data['gizli']!, _gizliMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kaynak, kaynakIlanId},
  ];
  @override
  Ilan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ilan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kaynak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kaynak'],
      )!,
      kaynakIlanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kaynak_ilan_id'],
      )!,
      baslik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baslik'],
      )!,
      firma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firma'],
      )!,
      konum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konum'],
      )!,
      calismaSekli: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calisma_sekli'],
      )!,
      baglanti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baglanti'],
      )!,
      aciklama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aciklama'],
      )!,
      maas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maas'],
      )!,
      etiketler: $KariyerIlanlariTable.$converteretiketler.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}etiketler'],
        )!,
      ),
      epostalar: $KariyerIlanlariTable.$converterepostalar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}epostalar'],
        )!,
      ),
      yayinTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}yayin_tarihi'],
      ),
      bulunmaTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bulunma_tarihi'],
      )!,
      gizli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gizli'],
      )!,
    );
  }

  @override
  $KariyerIlanlariTable createAlias(String alias) {
    return $KariyerIlanlariTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteretiketler =
      const MetinListesi();
  static TypeConverter<List<String>, String> $converterepostalar =
      const MetinListesi();
}

class Ilan extends DataClass implements Insertable<Ilan> {
  final int id;

  /// Kaynağın kimliği (`remotive`, `linkedin`, `elle`…).
  final String kaynak;

  /// Kaynağın kendi ilan numarası; yoksa bağlantı.
  final String kaynakIlanId;
  final String baslik;
  final String firma;
  final String konum;

  /// Kaynağın bildirdiği çalışma şekli ([CalismaSekli] adı) ya da boş.
  final String calismaSekli;

  /// İlanın kaynaktaki sayfası; başvuru buradan yapılır.
  final String baglanti;

  /// Düz metin açıklama.
  final String aciklama;
  final String maas;
  final List<String> etiketler;

  /// İlan metninde geçen e-posta adresleri.
  final List<String> epostalar;
  final DateTime? yayinTarihi;
  final DateTime bulunmaTarihi;

  /// "Uygun değil" diye gizlendi mi.
  final bool gizli;
  const Ilan({
    required this.id,
    required this.kaynak,
    required this.kaynakIlanId,
    required this.baslik,
    required this.firma,
    required this.konum,
    required this.calismaSekli,
    required this.baglanti,
    required this.aciklama,
    required this.maas,
    required this.etiketler,
    required this.epostalar,
    this.yayinTarihi,
    required this.bulunmaTarihi,
    required this.gizli,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kaynak'] = Variable<String>(kaynak);
    map['kaynak_ilan_id'] = Variable<String>(kaynakIlanId);
    map['baslik'] = Variable<String>(baslik);
    map['firma'] = Variable<String>(firma);
    map['konum'] = Variable<String>(konum);
    map['calisma_sekli'] = Variable<String>(calismaSekli);
    map['baglanti'] = Variable<String>(baglanti);
    map['aciklama'] = Variable<String>(aciklama);
    map['maas'] = Variable<String>(maas);
    {
      map['etiketler'] = Variable<String>(
        $KariyerIlanlariTable.$converteretiketler.toSql(etiketler),
      );
    }
    {
      map['epostalar'] = Variable<String>(
        $KariyerIlanlariTable.$converterepostalar.toSql(epostalar),
      );
    }
    if (!nullToAbsent || yayinTarihi != null) {
      map['yayin_tarihi'] = Variable<DateTime>(yayinTarihi);
    }
    map['bulunma_tarihi'] = Variable<DateTime>(bulunmaTarihi);
    map['gizli'] = Variable<bool>(gizli);
    return map;
  }

  KariyerIlanlariCompanion toCompanion(bool nullToAbsent) {
    return KariyerIlanlariCompanion(
      id: Value(id),
      kaynak: Value(kaynak),
      kaynakIlanId: Value(kaynakIlanId),
      baslik: Value(baslik),
      firma: Value(firma),
      konum: Value(konum),
      calismaSekli: Value(calismaSekli),
      baglanti: Value(baglanti),
      aciklama: Value(aciklama),
      maas: Value(maas),
      etiketler: Value(etiketler),
      epostalar: Value(epostalar),
      yayinTarihi: yayinTarihi == null && nullToAbsent
          ? const Value.absent()
          : Value(yayinTarihi),
      bulunmaTarihi: Value(bulunmaTarihi),
      gizli: Value(gizli),
    );
  }

  factory Ilan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ilan(
      id: serializer.fromJson<int>(json['id']),
      kaynak: serializer.fromJson<String>(json['kaynak']),
      kaynakIlanId: serializer.fromJson<String>(json['kaynakIlanId']),
      baslik: serializer.fromJson<String>(json['baslik']),
      firma: serializer.fromJson<String>(json['firma']),
      konum: serializer.fromJson<String>(json['konum']),
      calismaSekli: serializer.fromJson<String>(json['calismaSekli']),
      baglanti: serializer.fromJson<String>(json['baglanti']),
      aciklama: serializer.fromJson<String>(json['aciklama']),
      maas: serializer.fromJson<String>(json['maas']),
      etiketler: serializer.fromJson<List<String>>(json['etiketler']),
      epostalar: serializer.fromJson<List<String>>(json['epostalar']),
      yayinTarihi: serializer.fromJson<DateTime?>(json['yayinTarihi']),
      bulunmaTarihi: serializer.fromJson<DateTime>(json['bulunmaTarihi']),
      gizli: serializer.fromJson<bool>(json['gizli']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kaynak': serializer.toJson<String>(kaynak),
      'kaynakIlanId': serializer.toJson<String>(kaynakIlanId),
      'baslik': serializer.toJson<String>(baslik),
      'firma': serializer.toJson<String>(firma),
      'konum': serializer.toJson<String>(konum),
      'calismaSekli': serializer.toJson<String>(calismaSekli),
      'baglanti': serializer.toJson<String>(baglanti),
      'aciklama': serializer.toJson<String>(aciklama),
      'maas': serializer.toJson<String>(maas),
      'etiketler': serializer.toJson<List<String>>(etiketler),
      'epostalar': serializer.toJson<List<String>>(epostalar),
      'yayinTarihi': serializer.toJson<DateTime?>(yayinTarihi),
      'bulunmaTarihi': serializer.toJson<DateTime>(bulunmaTarihi),
      'gizli': serializer.toJson<bool>(gizli),
    };
  }

  Ilan copyWith({
    int? id,
    String? kaynak,
    String? kaynakIlanId,
    String? baslik,
    String? firma,
    String? konum,
    String? calismaSekli,
    String? baglanti,
    String? aciklama,
    String? maas,
    List<String>? etiketler,
    List<String>? epostalar,
    Value<DateTime?> yayinTarihi = const Value.absent(),
    DateTime? bulunmaTarihi,
    bool? gizli,
  }) => Ilan(
    id: id ?? this.id,
    kaynak: kaynak ?? this.kaynak,
    kaynakIlanId: kaynakIlanId ?? this.kaynakIlanId,
    baslik: baslik ?? this.baslik,
    firma: firma ?? this.firma,
    konum: konum ?? this.konum,
    calismaSekli: calismaSekli ?? this.calismaSekli,
    baglanti: baglanti ?? this.baglanti,
    aciklama: aciklama ?? this.aciklama,
    maas: maas ?? this.maas,
    etiketler: etiketler ?? this.etiketler,
    epostalar: epostalar ?? this.epostalar,
    yayinTarihi: yayinTarihi.present ? yayinTarihi.value : this.yayinTarihi,
    bulunmaTarihi: bulunmaTarihi ?? this.bulunmaTarihi,
    gizli: gizli ?? this.gizli,
  );
  Ilan copyWithCompanion(KariyerIlanlariCompanion data) {
    return Ilan(
      id: data.id.present ? data.id.value : this.id,
      kaynak: data.kaynak.present ? data.kaynak.value : this.kaynak,
      kaynakIlanId: data.kaynakIlanId.present
          ? data.kaynakIlanId.value
          : this.kaynakIlanId,
      baslik: data.baslik.present ? data.baslik.value : this.baslik,
      firma: data.firma.present ? data.firma.value : this.firma,
      konum: data.konum.present ? data.konum.value : this.konum,
      calismaSekli: data.calismaSekli.present
          ? data.calismaSekli.value
          : this.calismaSekli,
      baglanti: data.baglanti.present ? data.baglanti.value : this.baglanti,
      aciklama: data.aciklama.present ? data.aciklama.value : this.aciklama,
      maas: data.maas.present ? data.maas.value : this.maas,
      etiketler: data.etiketler.present ? data.etiketler.value : this.etiketler,
      epostalar: data.epostalar.present ? data.epostalar.value : this.epostalar,
      yayinTarihi: data.yayinTarihi.present
          ? data.yayinTarihi.value
          : this.yayinTarihi,
      bulunmaTarihi: data.bulunmaTarihi.present
          ? data.bulunmaTarihi.value
          : this.bulunmaTarihi,
      gizli: data.gizli.present ? data.gizli.value : this.gizli,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ilan(')
          ..write('id: $id, ')
          ..write('kaynak: $kaynak, ')
          ..write('kaynakIlanId: $kaynakIlanId, ')
          ..write('baslik: $baslik, ')
          ..write('firma: $firma, ')
          ..write('konum: $konum, ')
          ..write('calismaSekli: $calismaSekli, ')
          ..write('baglanti: $baglanti, ')
          ..write('aciklama: $aciklama, ')
          ..write('maas: $maas, ')
          ..write('etiketler: $etiketler, ')
          ..write('epostalar: $epostalar, ')
          ..write('yayinTarihi: $yayinTarihi, ')
          ..write('bulunmaTarihi: $bulunmaTarihi, ')
          ..write('gizli: $gizli')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kaynak,
    kaynakIlanId,
    baslik,
    firma,
    konum,
    calismaSekli,
    baglanti,
    aciklama,
    maas,
    etiketler,
    epostalar,
    yayinTarihi,
    bulunmaTarihi,
    gizli,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ilan &&
          other.id == this.id &&
          other.kaynak == this.kaynak &&
          other.kaynakIlanId == this.kaynakIlanId &&
          other.baslik == this.baslik &&
          other.firma == this.firma &&
          other.konum == this.konum &&
          other.calismaSekli == this.calismaSekli &&
          other.baglanti == this.baglanti &&
          other.aciklama == this.aciklama &&
          other.maas == this.maas &&
          other.etiketler == this.etiketler &&
          other.epostalar == this.epostalar &&
          other.yayinTarihi == this.yayinTarihi &&
          other.bulunmaTarihi == this.bulunmaTarihi &&
          other.gizli == this.gizli);
}

class KariyerIlanlariCompanion extends UpdateCompanion<Ilan> {
  final Value<int> id;
  final Value<String> kaynak;
  final Value<String> kaynakIlanId;
  final Value<String> baslik;
  final Value<String> firma;
  final Value<String> konum;
  final Value<String> calismaSekli;
  final Value<String> baglanti;
  final Value<String> aciklama;
  final Value<String> maas;
  final Value<List<String>> etiketler;
  final Value<List<String>> epostalar;
  final Value<DateTime?> yayinTarihi;
  final Value<DateTime> bulunmaTarihi;
  final Value<bool> gizli;
  const KariyerIlanlariCompanion({
    this.id = const Value.absent(),
    this.kaynak = const Value.absent(),
    this.kaynakIlanId = const Value.absent(),
    this.baslik = const Value.absent(),
    this.firma = const Value.absent(),
    this.konum = const Value.absent(),
    this.calismaSekli = const Value.absent(),
    this.baglanti = const Value.absent(),
    this.aciklama = const Value.absent(),
    this.maas = const Value.absent(),
    this.etiketler = const Value.absent(),
    this.epostalar = const Value.absent(),
    this.yayinTarihi = const Value.absent(),
    this.bulunmaTarihi = const Value.absent(),
    this.gizli = const Value.absent(),
  });
  KariyerIlanlariCompanion.insert({
    this.id = const Value.absent(),
    required String kaynak,
    required String kaynakIlanId,
    required String baslik,
    this.firma = const Value.absent(),
    this.konum = const Value.absent(),
    this.calismaSekli = const Value.absent(),
    this.baglanti = const Value.absent(),
    this.aciklama = const Value.absent(),
    this.maas = const Value.absent(),
    this.etiketler = const Value.absent(),
    this.epostalar = const Value.absent(),
    this.yayinTarihi = const Value.absent(),
    required DateTime bulunmaTarihi,
    this.gizli = const Value.absent(),
  }) : kaynak = Value(kaynak),
       kaynakIlanId = Value(kaynakIlanId),
       baslik = Value(baslik),
       bulunmaTarihi = Value(bulunmaTarihi);
  static Insertable<Ilan> custom({
    Expression<int>? id,
    Expression<String>? kaynak,
    Expression<String>? kaynakIlanId,
    Expression<String>? baslik,
    Expression<String>? firma,
    Expression<String>? konum,
    Expression<String>? calismaSekli,
    Expression<String>? baglanti,
    Expression<String>? aciklama,
    Expression<String>? maas,
    Expression<String>? etiketler,
    Expression<String>? epostalar,
    Expression<DateTime>? yayinTarihi,
    Expression<DateTime>? bulunmaTarihi,
    Expression<bool>? gizli,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kaynak != null) 'kaynak': kaynak,
      if (kaynakIlanId != null) 'kaynak_ilan_id': kaynakIlanId,
      if (baslik != null) 'baslik': baslik,
      if (firma != null) 'firma': firma,
      if (konum != null) 'konum': konum,
      if (calismaSekli != null) 'calisma_sekli': calismaSekli,
      if (baglanti != null) 'baglanti': baglanti,
      if (aciklama != null) 'aciklama': aciklama,
      if (maas != null) 'maas': maas,
      if (etiketler != null) 'etiketler': etiketler,
      if (epostalar != null) 'epostalar': epostalar,
      if (yayinTarihi != null) 'yayin_tarihi': yayinTarihi,
      if (bulunmaTarihi != null) 'bulunma_tarihi': bulunmaTarihi,
      if (gizli != null) 'gizli': gizli,
    });
  }

  KariyerIlanlariCompanion copyWith({
    Value<int>? id,
    Value<String>? kaynak,
    Value<String>? kaynakIlanId,
    Value<String>? baslik,
    Value<String>? firma,
    Value<String>? konum,
    Value<String>? calismaSekli,
    Value<String>? baglanti,
    Value<String>? aciklama,
    Value<String>? maas,
    Value<List<String>>? etiketler,
    Value<List<String>>? epostalar,
    Value<DateTime?>? yayinTarihi,
    Value<DateTime>? bulunmaTarihi,
    Value<bool>? gizli,
  }) {
    return KariyerIlanlariCompanion(
      id: id ?? this.id,
      kaynak: kaynak ?? this.kaynak,
      kaynakIlanId: kaynakIlanId ?? this.kaynakIlanId,
      baslik: baslik ?? this.baslik,
      firma: firma ?? this.firma,
      konum: konum ?? this.konum,
      calismaSekli: calismaSekli ?? this.calismaSekli,
      baglanti: baglanti ?? this.baglanti,
      aciklama: aciklama ?? this.aciklama,
      maas: maas ?? this.maas,
      etiketler: etiketler ?? this.etiketler,
      epostalar: epostalar ?? this.epostalar,
      yayinTarihi: yayinTarihi ?? this.yayinTarihi,
      bulunmaTarihi: bulunmaTarihi ?? this.bulunmaTarihi,
      gizli: gizli ?? this.gizli,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kaynak.present) {
      map['kaynak'] = Variable<String>(kaynak.value);
    }
    if (kaynakIlanId.present) {
      map['kaynak_ilan_id'] = Variable<String>(kaynakIlanId.value);
    }
    if (baslik.present) {
      map['baslik'] = Variable<String>(baslik.value);
    }
    if (firma.present) {
      map['firma'] = Variable<String>(firma.value);
    }
    if (konum.present) {
      map['konum'] = Variable<String>(konum.value);
    }
    if (calismaSekli.present) {
      map['calisma_sekli'] = Variable<String>(calismaSekli.value);
    }
    if (baglanti.present) {
      map['baglanti'] = Variable<String>(baglanti.value);
    }
    if (aciklama.present) {
      map['aciklama'] = Variable<String>(aciklama.value);
    }
    if (maas.present) {
      map['maas'] = Variable<String>(maas.value);
    }
    if (etiketler.present) {
      map['etiketler'] = Variable<String>(
        $KariyerIlanlariTable.$converteretiketler.toSql(etiketler.value),
      );
    }
    if (epostalar.present) {
      map['epostalar'] = Variable<String>(
        $KariyerIlanlariTable.$converterepostalar.toSql(epostalar.value),
      );
    }
    if (yayinTarihi.present) {
      map['yayin_tarihi'] = Variable<DateTime>(yayinTarihi.value);
    }
    if (bulunmaTarihi.present) {
      map['bulunma_tarihi'] = Variable<DateTime>(bulunmaTarihi.value);
    }
    if (gizli.present) {
      map['gizli'] = Variable<bool>(gizli.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerIlanlariCompanion(')
          ..write('id: $id, ')
          ..write('kaynak: $kaynak, ')
          ..write('kaynakIlanId: $kaynakIlanId, ')
          ..write('baslik: $baslik, ')
          ..write('firma: $firma, ')
          ..write('konum: $konum, ')
          ..write('calismaSekli: $calismaSekli, ')
          ..write('baglanti: $baglanti, ')
          ..write('aciklama: $aciklama, ')
          ..write('maas: $maas, ')
          ..write('etiketler: $etiketler, ')
          ..write('epostalar: $epostalar, ')
          ..write('yayinTarihi: $yayinTarihi, ')
          ..write('bulunmaTarihi: $bulunmaTarihi, ')
          ..write('gizli: $gizli')
          ..write(')'))
        .toString();
  }
}

class $KariyerKaynaklariTable extends KariyerKaynaklari
    with TableInfo<$KariyerKaynaklariTable, KaynakDurumu> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerKaynaklariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kimlikMeta = const VerificationMeta('kimlik');
  @override
  late final GeneratedColumn<String> kimlik = GeneratedColumn<String>(
    'kimlik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acikMeta = const VerificationMeta('acik');
  @override
  late final GeneratedColumn<bool> acik = GeneratedColumn<bool>(
    'acik',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acik" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sonTaramaMeta = const VerificationMeta(
    'sonTarama',
  );
  @override
  late final GeneratedColumn<DateTime> sonTarama = GeneratedColumn<DateTime>(
    'son_tarama',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sonHataMeta = const VerificationMeta(
    'sonHata',
  );
  @override
  late final GeneratedColumn<String> sonHata = GeneratedColumn<String>(
    'son_hata',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sonBulunanMeta = const VerificationMeta(
    'sonBulunan',
  );
  @override
  late final GeneratedColumn<int> sonBulunan = GeneratedColumn<int>(
    'son_bulunan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    kimlik,
    acik,
    sonTarama,
    sonHata,
    sonBulunan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_kaynak';
  @override
  VerificationContext validateIntegrity(
    Insertable<KaynakDurumu> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kimlik')) {
      context.handle(
        _kimlikMeta,
        kimlik.isAcceptableOrUnknown(data['kimlik']!, _kimlikMeta),
      );
    } else if (isInserting) {
      context.missing(_kimlikMeta);
    }
    if (data.containsKey('acik')) {
      context.handle(
        _acikMeta,
        acik.isAcceptableOrUnknown(data['acik']!, _acikMeta),
      );
    }
    if (data.containsKey('son_tarama')) {
      context.handle(
        _sonTaramaMeta,
        sonTarama.isAcceptableOrUnknown(data['son_tarama']!, _sonTaramaMeta),
      );
    }
    if (data.containsKey('son_hata')) {
      context.handle(
        _sonHataMeta,
        sonHata.isAcceptableOrUnknown(data['son_hata']!, _sonHataMeta),
      );
    }
    if (data.containsKey('son_bulunan')) {
      context.handle(
        _sonBulunanMeta,
        sonBulunan.isAcceptableOrUnknown(data['son_bulunan']!, _sonBulunanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kimlik};
  @override
  KaynakDurumu map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KaynakDurumu(
      kimlik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimlik'],
      )!,
      acik: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acik'],
      )!,
      sonTarama: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}son_tarama'],
      ),
      sonHata: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}son_hata'],
      )!,
      sonBulunan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}son_bulunan'],
      )!,
    );
  }

  @override
  $KariyerKaynaklariTable createAlias(String alias) {
    return $KariyerKaynaklariTable(attachedDatabase, alias);
  }
}

class KaynakDurumu extends DataClass implements Insertable<KaynakDurumu> {
  final String kimlik;
  final bool acik;
  final DateTime? sonTarama;
  final String sonHata;
  final int sonBulunan;
  const KaynakDurumu({
    required this.kimlik,
    required this.acik,
    this.sonTarama,
    required this.sonHata,
    required this.sonBulunan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kimlik'] = Variable<String>(kimlik);
    map['acik'] = Variable<bool>(acik);
    if (!nullToAbsent || sonTarama != null) {
      map['son_tarama'] = Variable<DateTime>(sonTarama);
    }
    map['son_hata'] = Variable<String>(sonHata);
    map['son_bulunan'] = Variable<int>(sonBulunan);
    return map;
  }

  KariyerKaynaklariCompanion toCompanion(bool nullToAbsent) {
    return KariyerKaynaklariCompanion(
      kimlik: Value(kimlik),
      acik: Value(acik),
      sonTarama: sonTarama == null && nullToAbsent
          ? const Value.absent()
          : Value(sonTarama),
      sonHata: Value(sonHata),
      sonBulunan: Value(sonBulunan),
    );
  }

  factory KaynakDurumu.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KaynakDurumu(
      kimlik: serializer.fromJson<String>(json['kimlik']),
      acik: serializer.fromJson<bool>(json['acik']),
      sonTarama: serializer.fromJson<DateTime?>(json['sonTarama']),
      sonHata: serializer.fromJson<String>(json['sonHata']),
      sonBulunan: serializer.fromJson<int>(json['sonBulunan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kimlik': serializer.toJson<String>(kimlik),
      'acik': serializer.toJson<bool>(acik),
      'sonTarama': serializer.toJson<DateTime?>(sonTarama),
      'sonHata': serializer.toJson<String>(sonHata),
      'sonBulunan': serializer.toJson<int>(sonBulunan),
    };
  }

  KaynakDurumu copyWith({
    String? kimlik,
    bool? acik,
    Value<DateTime?> sonTarama = const Value.absent(),
    String? sonHata,
    int? sonBulunan,
  }) => KaynakDurumu(
    kimlik: kimlik ?? this.kimlik,
    acik: acik ?? this.acik,
    sonTarama: sonTarama.present ? sonTarama.value : this.sonTarama,
    sonHata: sonHata ?? this.sonHata,
    sonBulunan: sonBulunan ?? this.sonBulunan,
  );
  KaynakDurumu copyWithCompanion(KariyerKaynaklariCompanion data) {
    return KaynakDurumu(
      kimlik: data.kimlik.present ? data.kimlik.value : this.kimlik,
      acik: data.acik.present ? data.acik.value : this.acik,
      sonTarama: data.sonTarama.present ? data.sonTarama.value : this.sonTarama,
      sonHata: data.sonHata.present ? data.sonHata.value : this.sonHata,
      sonBulunan: data.sonBulunan.present
          ? data.sonBulunan.value
          : this.sonBulunan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KaynakDurumu(')
          ..write('kimlik: $kimlik, ')
          ..write('acik: $acik, ')
          ..write('sonTarama: $sonTarama, ')
          ..write('sonHata: $sonHata, ')
          ..write('sonBulunan: $sonBulunan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kimlik, acik, sonTarama, sonHata, sonBulunan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KaynakDurumu &&
          other.kimlik == this.kimlik &&
          other.acik == this.acik &&
          other.sonTarama == this.sonTarama &&
          other.sonHata == this.sonHata &&
          other.sonBulunan == this.sonBulunan);
}

class KariyerKaynaklariCompanion extends UpdateCompanion<KaynakDurumu> {
  final Value<String> kimlik;
  final Value<bool> acik;
  final Value<DateTime?> sonTarama;
  final Value<String> sonHata;
  final Value<int> sonBulunan;
  final Value<int> rowid;
  const KariyerKaynaklariCompanion({
    this.kimlik = const Value.absent(),
    this.acik = const Value.absent(),
    this.sonTarama = const Value.absent(),
    this.sonHata = const Value.absent(),
    this.sonBulunan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KariyerKaynaklariCompanion.insert({
    required String kimlik,
    this.acik = const Value.absent(),
    this.sonTarama = const Value.absent(),
    this.sonHata = const Value.absent(),
    this.sonBulunan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kimlik = Value(kimlik);
  static Insertable<KaynakDurumu> custom({
    Expression<String>? kimlik,
    Expression<bool>? acik,
    Expression<DateTime>? sonTarama,
    Expression<String>? sonHata,
    Expression<int>? sonBulunan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kimlik != null) 'kimlik': kimlik,
      if (acik != null) 'acik': acik,
      if (sonTarama != null) 'son_tarama': sonTarama,
      if (sonHata != null) 'son_hata': sonHata,
      if (sonBulunan != null) 'son_bulunan': sonBulunan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KariyerKaynaklariCompanion copyWith({
    Value<String>? kimlik,
    Value<bool>? acik,
    Value<DateTime?>? sonTarama,
    Value<String>? sonHata,
    Value<int>? sonBulunan,
    Value<int>? rowid,
  }) {
    return KariyerKaynaklariCompanion(
      kimlik: kimlik ?? this.kimlik,
      acik: acik ?? this.acik,
      sonTarama: sonTarama ?? this.sonTarama,
      sonHata: sonHata ?? this.sonHata,
      sonBulunan: sonBulunan ?? this.sonBulunan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kimlik.present) {
      map['kimlik'] = Variable<String>(kimlik.value);
    }
    if (acik.present) {
      map['acik'] = Variable<bool>(acik.value);
    }
    if (sonTarama.present) {
      map['son_tarama'] = Variable<DateTime>(sonTarama.value);
    }
    if (sonHata.present) {
      map['son_hata'] = Variable<String>(sonHata.value);
    }
    if (sonBulunan.present) {
      map['son_bulunan'] = Variable<int>(sonBulunan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerKaynaklariCompanion(')
          ..write('kimlik: $kimlik, ')
          ..write('acik: $acik, ')
          ..write('sonTarama: $sonTarama, ')
          ..write('sonHata: $sonHata, ')
          ..write('sonBulunan: $sonBulunan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KariyerFirmalariTable extends KariyerFirmalari
    with TableInfo<$KariyerFirmalariTable, Firma> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerFirmalariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalAdMeta = const VerificationMeta(
    'normalAd',
  );
  @override
  late final GeneratedColumn<String> normalAd = GeneratedColumn<String>(
    'normal_ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _webSitesiMeta = const VerificationMeta(
    'webSitesi',
  );
  @override
  late final GeneratedColumn<String> webSitesi = GeneratedColumn<String>(
    'web_sitesi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alanAdiMeta = const VerificationMeta(
    'alanAdi',
  );
  @override
  late final GeneratedColumn<String> alanAdi = GeneratedColumn<String>(
    'alan_adi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sehirMeta = const VerificationMeta('sehir');
  @override
  late final GeneratedColumn<String> sehir = GeneratedColumn<String>(
    'sehir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sektorMeta = const VerificationMeta('sektor');
  @override
  late final GeneratedColumn<String> sektor = GeneratedColumn<String>(
    'sektor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aciklamaMeta = const VerificationMeta(
    'aciklama',
  );
  @override
  late final GeneratedColumn<String> aciklama = GeneratedColumn<String>(
    'aciklama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> kaynaklar =
      GeneratedColumn<String>(
        'kaynaklar',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($KariyerFirmalariTable.$converterkaynaklar);
  static const VerificationMeta _rehberAyrintisiMeta = const VerificationMeta(
    'rehberAyrintisi',
  );
  @override
  late final GeneratedColumn<String> rehberAyrintisi = GeneratedColumn<String>(
    'rehber_ayrintisi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _durumMeta = const VerificationMeta('durum');
  @override
  late final GeneratedColumn<String> durum = GeneratedColumn<String>(
    'durum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yeni'),
  );
  static const VerificationMeta _eklenmeTarihiMeta = const VerificationMeta(
    'eklenmeTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> eklenmeTarihi =
      GeneratedColumn<DateTime>(
        'eklenme_tarihi',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _incelemeTarihiMeta = const VerificationMeta(
    'incelemeTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> incelemeTarihi =
      GeneratedColumn<DateTime>(
        'inceleme_tarihi',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _incelemeHatasiMeta = const VerificationMeta(
    'incelemeHatasi',
  );
  @override
  late final GeneratedColumn<String> incelemeHatasi = GeneratedColumn<String>(
    'inceleme_hatasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<FirmaEpostasi>, String>
  epostalar =
      GeneratedColumn<String>(
        'epostalar',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<FirmaEpostasi>>(
        $KariyerFirmalariTable.$converterepostalar,
      );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  teknolojiler = GeneratedColumn<String>(
    'teknolojiler',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($KariyerFirmalariTable.$converterteknolojiler);
  static const VerificationMeta _yazilimFirmasiMeta = const VerificationMeta(
    'yazilimFirmasi',
  );
  @override
  late final GeneratedColumn<bool> yazilimFirmasi = GeneratedColumn<bool>(
    'yazilim_firmasi',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("yazilim_firmasi" IN (0, 1))',
    ),
  );
  static const VerificationMeta _kariyerSayfasiMeta = const VerificationMeta(
    'kariyerSayfasi',
  );
  @override
  late final GeneratedColumn<String> kariyerSayfasi = GeneratedColumn<String>(
    'kariyer_sayfasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _acikPozisyonMeta = const VerificationMeta(
    'acikPozisyon',
  );
  @override
  late final GeneratedColumn<bool> acikPozisyon = GeneratedColumn<bool>(
    'acik_pozisyon',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acik_pozisyon" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ad,
    normalAd,
    webSitesi,
    alanAdi,
    sehir,
    sektor,
    aciklama,
    kaynaklar,
    rehberAyrintisi,
    durum,
    eklenmeTarihi,
    incelemeTarihi,
    incelemeHatasi,
    epostalar,
    teknolojiler,
    yazilimFirmasi,
    kariyerSayfasi,
    acikPozisyon,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_firma';
  @override
  VerificationContext validateIntegrity(
    Insertable<Firma> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('normal_ad')) {
      context.handle(
        _normalAdMeta,
        normalAd.isAcceptableOrUnknown(data['normal_ad']!, _normalAdMeta),
      );
    } else if (isInserting) {
      context.missing(_normalAdMeta);
    }
    if (data.containsKey('web_sitesi')) {
      context.handle(
        _webSitesiMeta,
        webSitesi.isAcceptableOrUnknown(data['web_sitesi']!, _webSitesiMeta),
      );
    }
    if (data.containsKey('alan_adi')) {
      context.handle(
        _alanAdiMeta,
        alanAdi.isAcceptableOrUnknown(data['alan_adi']!, _alanAdiMeta),
      );
    }
    if (data.containsKey('sehir')) {
      context.handle(
        _sehirMeta,
        sehir.isAcceptableOrUnknown(data['sehir']!, _sehirMeta),
      );
    }
    if (data.containsKey('sektor')) {
      context.handle(
        _sektorMeta,
        sektor.isAcceptableOrUnknown(data['sektor']!, _sektorMeta),
      );
    }
    if (data.containsKey('aciklama')) {
      context.handle(
        _aciklamaMeta,
        aciklama.isAcceptableOrUnknown(data['aciklama']!, _aciklamaMeta),
      );
    }
    if (data.containsKey('rehber_ayrintisi')) {
      context.handle(
        _rehberAyrintisiMeta,
        rehberAyrintisi.isAcceptableOrUnknown(
          data['rehber_ayrintisi']!,
          _rehberAyrintisiMeta,
        ),
      );
    }
    if (data.containsKey('durum')) {
      context.handle(
        _durumMeta,
        durum.isAcceptableOrUnknown(data['durum']!, _durumMeta),
      );
    }
    if (data.containsKey('eklenme_tarihi')) {
      context.handle(
        _eklenmeTarihiMeta,
        eklenmeTarihi.isAcceptableOrUnknown(
          data['eklenme_tarihi']!,
          _eklenmeTarihiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_eklenmeTarihiMeta);
    }
    if (data.containsKey('inceleme_tarihi')) {
      context.handle(
        _incelemeTarihiMeta,
        incelemeTarihi.isAcceptableOrUnknown(
          data['inceleme_tarihi']!,
          _incelemeTarihiMeta,
        ),
      );
    }
    if (data.containsKey('inceleme_hatasi')) {
      context.handle(
        _incelemeHatasiMeta,
        incelemeHatasi.isAcceptableOrUnknown(
          data['inceleme_hatasi']!,
          _incelemeHatasiMeta,
        ),
      );
    }
    if (data.containsKey('yazilim_firmasi')) {
      context.handle(
        _yazilimFirmasiMeta,
        yazilimFirmasi.isAcceptableOrUnknown(
          data['yazilim_firmasi']!,
          _yazilimFirmasiMeta,
        ),
      );
    }
    if (data.containsKey('kariyer_sayfasi')) {
      context.handle(
        _kariyerSayfasiMeta,
        kariyerSayfasi.isAcceptableOrUnknown(
          data['kariyer_sayfasi']!,
          _kariyerSayfasiMeta,
        ),
      );
    }
    if (data.containsKey('acik_pozisyon')) {
      context.handle(
        _acikPozisyonMeta,
        acikPozisyon.isAcceptableOrUnknown(
          data['acik_pozisyon']!,
          _acikPozisyonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Firma map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Firma(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      normalAd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normal_ad'],
      )!,
      webSitesi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_sitesi'],
      )!,
      alanAdi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan_adi'],
      )!,
      sehir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sehir'],
      )!,
      sektor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sektor'],
      )!,
      aciklama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aciklama'],
      )!,
      kaynaklar: $KariyerFirmalariTable.$converterkaynaklar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kaynaklar'],
        )!,
      ),
      rehberAyrintisi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rehber_ayrintisi'],
      )!,
      durum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durum'],
      )!,
      eklenmeTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eklenme_tarihi'],
      )!,
      incelemeTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}inceleme_tarihi'],
      ),
      incelemeHatasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inceleme_hatasi'],
      )!,
      epostalar: $KariyerFirmalariTable.$converterepostalar.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}epostalar'],
        )!,
      ),
      teknolojiler: $KariyerFirmalariTable.$converterteknolojiler.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}teknolojiler'],
        )!,
      ),
      yazilimFirmasi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}yazilim_firmasi'],
      ),
      kariyerSayfasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kariyer_sayfasi'],
      )!,
      acikPozisyon: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acik_pozisyon'],
      )!,
    );
  }

  @override
  $KariyerFirmalariTable createAlias(String alias) {
    return $KariyerFirmalariTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterkaynaklar =
      const MetinListesi();
  static TypeConverter<List<FirmaEpostasi>, String> $converterepostalar =
      const EpostaListesi();
  static TypeConverter<List<String>, String> $converterteknolojiler =
      const MetinListesi();
}

class Firma extends DataClass implements Insertable<Firma> {
  final int id;
  final String ad;

  /// Aynı firmayı bulmak için sadeleştirilmiş ad ("alfa trend teknoloji").
  final String normalAd;

  /// "https://alfatrend.com.tr" biçiminde; bilinmiyorsa boş.
  final String webSitesi;

  /// "alfatrend.com.tr"; aynı firmayı bulmak için.
  final String alanAdi;
  final String sehir;
  final String sektor;

  /// Rehberdeki ya da sitedeki kısa tanıtım (düz metin).
  final String aciklama;

  /// Firmanın bulunduğu yerler: rehber kimlikleri, `ilan`, `elle`.
  final List<String> kaynaklar;

  /// Rehberdeki ayrıntı adresi ya da numarası (web sitesi orada yazıyorsa).
  final String rehberAyrintisi;

  /// [FirmaDurumu] adı.
  final String durum;
  final DateTime eklenmeTarihi;

  /// Sitesi en son ne zaman incelendi; hiç incelenmediyse boş.
  final DateTime? incelemeTarihi;
  final String incelemeHatasi;
  final List<FirmaEpostasi> epostalar;

  /// Sitesinde geçen teknolojiler.
  final List<String> teknolojiler;

  /// Sitesinden anlaşılan: yazılım geliştiriyor mu? Bilinmiyorsa boş.
  final bool? yazilimFirmasi;
  final String kariyerSayfasi;

  /// Kariyer sayfasında açık pozisyon belirtisi var mı.
  final bool acikPozisyon;
  const Firma({
    required this.id,
    required this.ad,
    required this.normalAd,
    required this.webSitesi,
    required this.alanAdi,
    required this.sehir,
    required this.sektor,
    required this.aciklama,
    required this.kaynaklar,
    required this.rehberAyrintisi,
    required this.durum,
    required this.eklenmeTarihi,
    this.incelemeTarihi,
    required this.incelemeHatasi,
    required this.epostalar,
    required this.teknolojiler,
    this.yazilimFirmasi,
    required this.kariyerSayfasi,
    required this.acikPozisyon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad'] = Variable<String>(ad);
    map['normal_ad'] = Variable<String>(normalAd);
    map['web_sitesi'] = Variable<String>(webSitesi);
    map['alan_adi'] = Variable<String>(alanAdi);
    map['sehir'] = Variable<String>(sehir);
    map['sektor'] = Variable<String>(sektor);
    map['aciklama'] = Variable<String>(aciklama);
    {
      map['kaynaklar'] = Variable<String>(
        $KariyerFirmalariTable.$converterkaynaklar.toSql(kaynaklar),
      );
    }
    map['rehber_ayrintisi'] = Variable<String>(rehberAyrintisi);
    map['durum'] = Variable<String>(durum);
    map['eklenme_tarihi'] = Variable<DateTime>(eklenmeTarihi);
    if (!nullToAbsent || incelemeTarihi != null) {
      map['inceleme_tarihi'] = Variable<DateTime>(incelemeTarihi);
    }
    map['inceleme_hatasi'] = Variable<String>(incelemeHatasi);
    {
      map['epostalar'] = Variable<String>(
        $KariyerFirmalariTable.$converterepostalar.toSql(epostalar),
      );
    }
    {
      map['teknolojiler'] = Variable<String>(
        $KariyerFirmalariTable.$converterteknolojiler.toSql(teknolojiler),
      );
    }
    if (!nullToAbsent || yazilimFirmasi != null) {
      map['yazilim_firmasi'] = Variable<bool>(yazilimFirmasi);
    }
    map['kariyer_sayfasi'] = Variable<String>(kariyerSayfasi);
    map['acik_pozisyon'] = Variable<bool>(acikPozisyon);
    return map;
  }

  KariyerFirmalariCompanion toCompanion(bool nullToAbsent) {
    return KariyerFirmalariCompanion(
      id: Value(id),
      ad: Value(ad),
      normalAd: Value(normalAd),
      webSitesi: Value(webSitesi),
      alanAdi: Value(alanAdi),
      sehir: Value(sehir),
      sektor: Value(sektor),
      aciklama: Value(aciklama),
      kaynaklar: Value(kaynaklar),
      rehberAyrintisi: Value(rehberAyrintisi),
      durum: Value(durum),
      eklenmeTarihi: Value(eklenmeTarihi),
      incelemeTarihi: incelemeTarihi == null && nullToAbsent
          ? const Value.absent()
          : Value(incelemeTarihi),
      incelemeHatasi: Value(incelemeHatasi),
      epostalar: Value(epostalar),
      teknolojiler: Value(teknolojiler),
      yazilimFirmasi: yazilimFirmasi == null && nullToAbsent
          ? const Value.absent()
          : Value(yazilimFirmasi),
      kariyerSayfasi: Value(kariyerSayfasi),
      acikPozisyon: Value(acikPozisyon),
    );
  }

  factory Firma.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Firma(
      id: serializer.fromJson<int>(json['id']),
      ad: serializer.fromJson<String>(json['ad']),
      normalAd: serializer.fromJson<String>(json['normalAd']),
      webSitesi: serializer.fromJson<String>(json['webSitesi']),
      alanAdi: serializer.fromJson<String>(json['alanAdi']),
      sehir: serializer.fromJson<String>(json['sehir']),
      sektor: serializer.fromJson<String>(json['sektor']),
      aciklama: serializer.fromJson<String>(json['aciklama']),
      kaynaklar: serializer.fromJson<List<String>>(json['kaynaklar']),
      rehberAyrintisi: serializer.fromJson<String>(json['rehberAyrintisi']),
      durum: serializer.fromJson<String>(json['durum']),
      eklenmeTarihi: serializer.fromJson<DateTime>(json['eklenmeTarihi']),
      incelemeTarihi: serializer.fromJson<DateTime?>(json['incelemeTarihi']),
      incelemeHatasi: serializer.fromJson<String>(json['incelemeHatasi']),
      epostalar: serializer.fromJson<List<FirmaEpostasi>>(json['epostalar']),
      teknolojiler: serializer.fromJson<List<String>>(json['teknolojiler']),
      yazilimFirmasi: serializer.fromJson<bool?>(json['yazilimFirmasi']),
      kariyerSayfasi: serializer.fromJson<String>(json['kariyerSayfasi']),
      acikPozisyon: serializer.fromJson<bool>(json['acikPozisyon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ad': serializer.toJson<String>(ad),
      'normalAd': serializer.toJson<String>(normalAd),
      'webSitesi': serializer.toJson<String>(webSitesi),
      'alanAdi': serializer.toJson<String>(alanAdi),
      'sehir': serializer.toJson<String>(sehir),
      'sektor': serializer.toJson<String>(sektor),
      'aciklama': serializer.toJson<String>(aciklama),
      'kaynaklar': serializer.toJson<List<String>>(kaynaklar),
      'rehberAyrintisi': serializer.toJson<String>(rehberAyrintisi),
      'durum': serializer.toJson<String>(durum),
      'eklenmeTarihi': serializer.toJson<DateTime>(eklenmeTarihi),
      'incelemeTarihi': serializer.toJson<DateTime?>(incelemeTarihi),
      'incelemeHatasi': serializer.toJson<String>(incelemeHatasi),
      'epostalar': serializer.toJson<List<FirmaEpostasi>>(epostalar),
      'teknolojiler': serializer.toJson<List<String>>(teknolojiler),
      'yazilimFirmasi': serializer.toJson<bool?>(yazilimFirmasi),
      'kariyerSayfasi': serializer.toJson<String>(kariyerSayfasi),
      'acikPozisyon': serializer.toJson<bool>(acikPozisyon),
    };
  }

  Firma copyWith({
    int? id,
    String? ad,
    String? normalAd,
    String? webSitesi,
    String? alanAdi,
    String? sehir,
    String? sektor,
    String? aciklama,
    List<String>? kaynaklar,
    String? rehberAyrintisi,
    String? durum,
    DateTime? eklenmeTarihi,
    Value<DateTime?> incelemeTarihi = const Value.absent(),
    String? incelemeHatasi,
    List<FirmaEpostasi>? epostalar,
    List<String>? teknolojiler,
    Value<bool?> yazilimFirmasi = const Value.absent(),
    String? kariyerSayfasi,
    bool? acikPozisyon,
  }) => Firma(
    id: id ?? this.id,
    ad: ad ?? this.ad,
    normalAd: normalAd ?? this.normalAd,
    webSitesi: webSitesi ?? this.webSitesi,
    alanAdi: alanAdi ?? this.alanAdi,
    sehir: sehir ?? this.sehir,
    sektor: sektor ?? this.sektor,
    aciklama: aciklama ?? this.aciklama,
    kaynaklar: kaynaklar ?? this.kaynaklar,
    rehberAyrintisi: rehberAyrintisi ?? this.rehberAyrintisi,
    durum: durum ?? this.durum,
    eklenmeTarihi: eklenmeTarihi ?? this.eklenmeTarihi,
    incelemeTarihi: incelemeTarihi.present
        ? incelemeTarihi.value
        : this.incelemeTarihi,
    incelemeHatasi: incelemeHatasi ?? this.incelemeHatasi,
    epostalar: epostalar ?? this.epostalar,
    teknolojiler: teknolojiler ?? this.teknolojiler,
    yazilimFirmasi: yazilimFirmasi.present
        ? yazilimFirmasi.value
        : this.yazilimFirmasi,
    kariyerSayfasi: kariyerSayfasi ?? this.kariyerSayfasi,
    acikPozisyon: acikPozisyon ?? this.acikPozisyon,
  );
  Firma copyWithCompanion(KariyerFirmalariCompanion data) {
    return Firma(
      id: data.id.present ? data.id.value : this.id,
      ad: data.ad.present ? data.ad.value : this.ad,
      normalAd: data.normalAd.present ? data.normalAd.value : this.normalAd,
      webSitesi: data.webSitesi.present ? data.webSitesi.value : this.webSitesi,
      alanAdi: data.alanAdi.present ? data.alanAdi.value : this.alanAdi,
      sehir: data.sehir.present ? data.sehir.value : this.sehir,
      sektor: data.sektor.present ? data.sektor.value : this.sektor,
      aciklama: data.aciklama.present ? data.aciklama.value : this.aciklama,
      kaynaklar: data.kaynaklar.present ? data.kaynaklar.value : this.kaynaklar,
      rehberAyrintisi: data.rehberAyrintisi.present
          ? data.rehberAyrintisi.value
          : this.rehberAyrintisi,
      durum: data.durum.present ? data.durum.value : this.durum,
      eklenmeTarihi: data.eklenmeTarihi.present
          ? data.eklenmeTarihi.value
          : this.eklenmeTarihi,
      incelemeTarihi: data.incelemeTarihi.present
          ? data.incelemeTarihi.value
          : this.incelemeTarihi,
      incelemeHatasi: data.incelemeHatasi.present
          ? data.incelemeHatasi.value
          : this.incelemeHatasi,
      epostalar: data.epostalar.present ? data.epostalar.value : this.epostalar,
      teknolojiler: data.teknolojiler.present
          ? data.teknolojiler.value
          : this.teknolojiler,
      yazilimFirmasi: data.yazilimFirmasi.present
          ? data.yazilimFirmasi.value
          : this.yazilimFirmasi,
      kariyerSayfasi: data.kariyerSayfasi.present
          ? data.kariyerSayfasi.value
          : this.kariyerSayfasi,
      acikPozisyon: data.acikPozisyon.present
          ? data.acikPozisyon.value
          : this.acikPozisyon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Firma(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('normalAd: $normalAd, ')
          ..write('webSitesi: $webSitesi, ')
          ..write('alanAdi: $alanAdi, ')
          ..write('sehir: $sehir, ')
          ..write('sektor: $sektor, ')
          ..write('aciklama: $aciklama, ')
          ..write('kaynaklar: $kaynaklar, ')
          ..write('rehberAyrintisi: $rehberAyrintisi, ')
          ..write('durum: $durum, ')
          ..write('eklenmeTarihi: $eklenmeTarihi, ')
          ..write('incelemeTarihi: $incelemeTarihi, ')
          ..write('incelemeHatasi: $incelemeHatasi, ')
          ..write('epostalar: $epostalar, ')
          ..write('teknolojiler: $teknolojiler, ')
          ..write('yazilimFirmasi: $yazilimFirmasi, ')
          ..write('kariyerSayfasi: $kariyerSayfasi, ')
          ..write('acikPozisyon: $acikPozisyon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ad,
    normalAd,
    webSitesi,
    alanAdi,
    sehir,
    sektor,
    aciklama,
    kaynaklar,
    rehberAyrintisi,
    durum,
    eklenmeTarihi,
    incelemeTarihi,
    incelemeHatasi,
    epostalar,
    teknolojiler,
    yazilimFirmasi,
    kariyerSayfasi,
    acikPozisyon,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Firma &&
          other.id == this.id &&
          other.ad == this.ad &&
          other.normalAd == this.normalAd &&
          other.webSitesi == this.webSitesi &&
          other.alanAdi == this.alanAdi &&
          other.sehir == this.sehir &&
          other.sektor == this.sektor &&
          other.aciklama == this.aciklama &&
          other.kaynaklar == this.kaynaklar &&
          other.rehberAyrintisi == this.rehberAyrintisi &&
          other.durum == this.durum &&
          other.eklenmeTarihi == this.eklenmeTarihi &&
          other.incelemeTarihi == this.incelemeTarihi &&
          other.incelemeHatasi == this.incelemeHatasi &&
          other.epostalar == this.epostalar &&
          other.teknolojiler == this.teknolojiler &&
          other.yazilimFirmasi == this.yazilimFirmasi &&
          other.kariyerSayfasi == this.kariyerSayfasi &&
          other.acikPozisyon == this.acikPozisyon);
}

class KariyerFirmalariCompanion extends UpdateCompanion<Firma> {
  final Value<int> id;
  final Value<String> ad;
  final Value<String> normalAd;
  final Value<String> webSitesi;
  final Value<String> alanAdi;
  final Value<String> sehir;
  final Value<String> sektor;
  final Value<String> aciklama;
  final Value<List<String>> kaynaklar;
  final Value<String> rehberAyrintisi;
  final Value<String> durum;
  final Value<DateTime> eklenmeTarihi;
  final Value<DateTime?> incelemeTarihi;
  final Value<String> incelemeHatasi;
  final Value<List<FirmaEpostasi>> epostalar;
  final Value<List<String>> teknolojiler;
  final Value<bool?> yazilimFirmasi;
  final Value<String> kariyerSayfasi;
  final Value<bool> acikPozisyon;
  const KariyerFirmalariCompanion({
    this.id = const Value.absent(),
    this.ad = const Value.absent(),
    this.normalAd = const Value.absent(),
    this.webSitesi = const Value.absent(),
    this.alanAdi = const Value.absent(),
    this.sehir = const Value.absent(),
    this.sektor = const Value.absent(),
    this.aciklama = const Value.absent(),
    this.kaynaklar = const Value.absent(),
    this.rehberAyrintisi = const Value.absent(),
    this.durum = const Value.absent(),
    this.eklenmeTarihi = const Value.absent(),
    this.incelemeTarihi = const Value.absent(),
    this.incelemeHatasi = const Value.absent(),
    this.epostalar = const Value.absent(),
    this.teknolojiler = const Value.absent(),
    this.yazilimFirmasi = const Value.absent(),
    this.kariyerSayfasi = const Value.absent(),
    this.acikPozisyon = const Value.absent(),
  });
  KariyerFirmalariCompanion.insert({
    this.id = const Value.absent(),
    required String ad,
    required String normalAd,
    this.webSitesi = const Value.absent(),
    this.alanAdi = const Value.absent(),
    this.sehir = const Value.absent(),
    this.sektor = const Value.absent(),
    this.aciklama = const Value.absent(),
    this.kaynaklar = const Value.absent(),
    this.rehberAyrintisi = const Value.absent(),
    this.durum = const Value.absent(),
    required DateTime eklenmeTarihi,
    this.incelemeTarihi = const Value.absent(),
    this.incelemeHatasi = const Value.absent(),
    this.epostalar = const Value.absent(),
    this.teknolojiler = const Value.absent(),
    this.yazilimFirmasi = const Value.absent(),
    this.kariyerSayfasi = const Value.absent(),
    this.acikPozisyon = const Value.absent(),
  }) : ad = Value(ad),
       normalAd = Value(normalAd),
       eklenmeTarihi = Value(eklenmeTarihi);
  static Insertable<Firma> custom({
    Expression<int>? id,
    Expression<String>? ad,
    Expression<String>? normalAd,
    Expression<String>? webSitesi,
    Expression<String>? alanAdi,
    Expression<String>? sehir,
    Expression<String>? sektor,
    Expression<String>? aciklama,
    Expression<String>? kaynaklar,
    Expression<String>? rehberAyrintisi,
    Expression<String>? durum,
    Expression<DateTime>? eklenmeTarihi,
    Expression<DateTime>? incelemeTarihi,
    Expression<String>? incelemeHatasi,
    Expression<String>? epostalar,
    Expression<String>? teknolojiler,
    Expression<bool>? yazilimFirmasi,
    Expression<String>? kariyerSayfasi,
    Expression<bool>? acikPozisyon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ad != null) 'ad': ad,
      if (normalAd != null) 'normal_ad': normalAd,
      if (webSitesi != null) 'web_sitesi': webSitesi,
      if (alanAdi != null) 'alan_adi': alanAdi,
      if (sehir != null) 'sehir': sehir,
      if (sektor != null) 'sektor': sektor,
      if (aciklama != null) 'aciklama': aciklama,
      if (kaynaklar != null) 'kaynaklar': kaynaklar,
      if (rehberAyrintisi != null) 'rehber_ayrintisi': rehberAyrintisi,
      if (durum != null) 'durum': durum,
      if (eklenmeTarihi != null) 'eklenme_tarihi': eklenmeTarihi,
      if (incelemeTarihi != null) 'inceleme_tarihi': incelemeTarihi,
      if (incelemeHatasi != null) 'inceleme_hatasi': incelemeHatasi,
      if (epostalar != null) 'epostalar': epostalar,
      if (teknolojiler != null) 'teknolojiler': teknolojiler,
      if (yazilimFirmasi != null) 'yazilim_firmasi': yazilimFirmasi,
      if (kariyerSayfasi != null) 'kariyer_sayfasi': kariyerSayfasi,
      if (acikPozisyon != null) 'acik_pozisyon': acikPozisyon,
    });
  }

  KariyerFirmalariCompanion copyWith({
    Value<int>? id,
    Value<String>? ad,
    Value<String>? normalAd,
    Value<String>? webSitesi,
    Value<String>? alanAdi,
    Value<String>? sehir,
    Value<String>? sektor,
    Value<String>? aciklama,
    Value<List<String>>? kaynaklar,
    Value<String>? rehberAyrintisi,
    Value<String>? durum,
    Value<DateTime>? eklenmeTarihi,
    Value<DateTime?>? incelemeTarihi,
    Value<String>? incelemeHatasi,
    Value<List<FirmaEpostasi>>? epostalar,
    Value<List<String>>? teknolojiler,
    Value<bool?>? yazilimFirmasi,
    Value<String>? kariyerSayfasi,
    Value<bool>? acikPozisyon,
  }) {
    return KariyerFirmalariCompanion(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      normalAd: normalAd ?? this.normalAd,
      webSitesi: webSitesi ?? this.webSitesi,
      alanAdi: alanAdi ?? this.alanAdi,
      sehir: sehir ?? this.sehir,
      sektor: sektor ?? this.sektor,
      aciklama: aciklama ?? this.aciklama,
      kaynaklar: kaynaklar ?? this.kaynaklar,
      rehberAyrintisi: rehberAyrintisi ?? this.rehberAyrintisi,
      durum: durum ?? this.durum,
      eklenmeTarihi: eklenmeTarihi ?? this.eklenmeTarihi,
      incelemeTarihi: incelemeTarihi ?? this.incelemeTarihi,
      incelemeHatasi: incelemeHatasi ?? this.incelemeHatasi,
      epostalar: epostalar ?? this.epostalar,
      teknolojiler: teknolojiler ?? this.teknolojiler,
      yazilimFirmasi: yazilimFirmasi ?? this.yazilimFirmasi,
      kariyerSayfasi: kariyerSayfasi ?? this.kariyerSayfasi,
      acikPozisyon: acikPozisyon ?? this.acikPozisyon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (normalAd.present) {
      map['normal_ad'] = Variable<String>(normalAd.value);
    }
    if (webSitesi.present) {
      map['web_sitesi'] = Variable<String>(webSitesi.value);
    }
    if (alanAdi.present) {
      map['alan_adi'] = Variable<String>(alanAdi.value);
    }
    if (sehir.present) {
      map['sehir'] = Variable<String>(sehir.value);
    }
    if (sektor.present) {
      map['sektor'] = Variable<String>(sektor.value);
    }
    if (aciklama.present) {
      map['aciklama'] = Variable<String>(aciklama.value);
    }
    if (kaynaklar.present) {
      map['kaynaklar'] = Variable<String>(
        $KariyerFirmalariTable.$converterkaynaklar.toSql(kaynaklar.value),
      );
    }
    if (rehberAyrintisi.present) {
      map['rehber_ayrintisi'] = Variable<String>(rehberAyrintisi.value);
    }
    if (durum.present) {
      map['durum'] = Variable<String>(durum.value);
    }
    if (eklenmeTarihi.present) {
      map['eklenme_tarihi'] = Variable<DateTime>(eklenmeTarihi.value);
    }
    if (incelemeTarihi.present) {
      map['inceleme_tarihi'] = Variable<DateTime>(incelemeTarihi.value);
    }
    if (incelemeHatasi.present) {
      map['inceleme_hatasi'] = Variable<String>(incelemeHatasi.value);
    }
    if (epostalar.present) {
      map['epostalar'] = Variable<String>(
        $KariyerFirmalariTable.$converterepostalar.toSql(epostalar.value),
      );
    }
    if (teknolojiler.present) {
      map['teknolojiler'] = Variable<String>(
        $KariyerFirmalariTable.$converterteknolojiler.toSql(teknolojiler.value),
      );
    }
    if (yazilimFirmasi.present) {
      map['yazilim_firmasi'] = Variable<bool>(yazilimFirmasi.value);
    }
    if (kariyerSayfasi.present) {
      map['kariyer_sayfasi'] = Variable<String>(kariyerSayfasi.value);
    }
    if (acikPozisyon.present) {
      map['acik_pozisyon'] = Variable<bool>(acikPozisyon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerFirmalariCompanion(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('normalAd: $normalAd, ')
          ..write('webSitesi: $webSitesi, ')
          ..write('alanAdi: $alanAdi, ')
          ..write('sehir: $sehir, ')
          ..write('sektor: $sektor, ')
          ..write('aciklama: $aciklama, ')
          ..write('kaynaklar: $kaynaklar, ')
          ..write('rehberAyrintisi: $rehberAyrintisi, ')
          ..write('durum: $durum, ')
          ..write('eklenmeTarihi: $eklenmeTarihi, ')
          ..write('incelemeTarihi: $incelemeTarihi, ')
          ..write('incelemeHatasi: $incelemeHatasi, ')
          ..write('epostalar: $epostalar, ')
          ..write('teknolojiler: $teknolojiler, ')
          ..write('yazilimFirmasi: $yazilimFirmasi, ')
          ..write('kariyerSayfasi: $kariyerSayfasi, ')
          ..write('acikPozisyon: $acikPozisyon')
          ..write(')'))
        .toString();
  }
}

class $KariyerTaslaklariTable extends KariyerTaslaklari
    with TableInfo<$KariyerTaslaklariTable, Taslak> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerTaslaklariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ilanIdMeta = const VerificationMeta('ilanId');
  @override
  late final GeneratedColumn<int> ilanId = GeneratedColumn<int>(
    'ilan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firmaIdMeta = const VerificationMeta(
    'firmaId',
  );
  @override
  late final GeneratedColumn<int> firmaId = GeneratedColumn<int>(
    'firma_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pozisyonMeta = const VerificationMeta(
    'pozisyon',
  );
  @override
  late final GeneratedColumn<String> pozisyon = GeneratedColumn<String>(
    'pozisyon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _firmaAdiMeta = const VerificationMeta(
    'firmaAdi',
  );
  @override
  late final GeneratedColumn<String> firmaAdi = GeneratedColumn<String>(
    'firma_adi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aliciMeta = const VerificationMeta('alici');
  @override
  late final GeneratedColumn<String> alici = GeneratedColumn<String>(
    'alici',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aliciKaynagiMeta = const VerificationMeta(
    'aliciKaynagi',
  );
  @override
  late final GeneratedColumn<String> aliciKaynagi = GeneratedColumn<String>(
    'alici_kaynagi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _govdeMeta = const VerificationMeta('govde');
  @override
  late final GeneratedColumn<String> govde = GeneratedColumn<String>(
    'govde',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dilMeta = const VerificationMeta('dil');
  @override
  late final GeneratedColumn<String> dil = GeneratedColumn<String>(
    'dil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tr'),
  );
  static const VerificationMeta _cvDiliMeta = const VerificationMeta('cvDili');
  @override
  late final GeneratedColumn<String> cvDili = GeneratedColumn<String>(
    'cv_dili',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tr'),
  );
  static const VerificationMeta _uretenMeta = const VerificationMeta('ureten');
  @override
  late final GeneratedColumn<String> ureten = GeneratedColumn<String>(
    'ureten',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _uretimNotuMeta = const VerificationMeta(
    'uretimNotu',
  );
  @override
  late final GeneratedColumn<String> uretimNotu = GeneratedColumn<String>(
    'uretim_notu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _elleDegistiMeta = const VerificationMeta(
    'elleDegisti',
  );
  @override
  late final GeneratedColumn<bool> elleDegisti = GeneratedColumn<bool>(
    'elle_degisti',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("elle_degisti" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _basvuruIdMeta = const VerificationMeta(
    'basvuruId',
  );
  @override
  late final GeneratedColumn<int> basvuruId = GeneratedColumn<int>(
    'basvuru_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _olusturmaMeta = const VerificationMeta(
    'olusturma',
  );
  @override
  late final GeneratedColumn<DateTime> olusturma = GeneratedColumn<DateTime>(
    'olusturma',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellemeMeta = const VerificationMeta(
    'guncelleme',
  );
  @override
  late final GeneratedColumn<DateTime> guncelleme = GeneratedColumn<DateTime>(
    'guncelleme',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tur,
    ilanId,
    firmaId,
    pozisyon,
    firmaAdi,
    alici,
    aliciKaynagi,
    konu,
    govde,
    dil,
    cvDili,
    ureten,
    uretimNotu,
    elleDegisti,
    basvuruId,
    olusturma,
    guncelleme,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_taslak';
  @override
  VerificationContext validateIntegrity(
    Insertable<Taslak> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('ilan_id')) {
      context.handle(
        _ilanIdMeta,
        ilanId.isAcceptableOrUnknown(data['ilan_id']!, _ilanIdMeta),
      );
    }
    if (data.containsKey('firma_id')) {
      context.handle(
        _firmaIdMeta,
        firmaId.isAcceptableOrUnknown(data['firma_id']!, _firmaIdMeta),
      );
    }
    if (data.containsKey('pozisyon')) {
      context.handle(
        _pozisyonMeta,
        pozisyon.isAcceptableOrUnknown(data['pozisyon']!, _pozisyonMeta),
      );
    }
    if (data.containsKey('firma_adi')) {
      context.handle(
        _firmaAdiMeta,
        firmaAdi.isAcceptableOrUnknown(data['firma_adi']!, _firmaAdiMeta),
      );
    }
    if (data.containsKey('alici')) {
      context.handle(
        _aliciMeta,
        alici.isAcceptableOrUnknown(data['alici']!, _aliciMeta),
      );
    }
    if (data.containsKey('alici_kaynagi')) {
      context.handle(
        _aliciKaynagiMeta,
        aliciKaynagi.isAcceptableOrUnknown(
          data['alici_kaynagi']!,
          _aliciKaynagiMeta,
        ),
      );
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    }
    if (data.containsKey('govde')) {
      context.handle(
        _govdeMeta,
        govde.isAcceptableOrUnknown(data['govde']!, _govdeMeta),
      );
    }
    if (data.containsKey('dil')) {
      context.handle(
        _dilMeta,
        dil.isAcceptableOrUnknown(data['dil']!, _dilMeta),
      );
    }
    if (data.containsKey('cv_dili')) {
      context.handle(
        _cvDiliMeta,
        cvDili.isAcceptableOrUnknown(data['cv_dili']!, _cvDiliMeta),
      );
    }
    if (data.containsKey('ureten')) {
      context.handle(
        _uretenMeta,
        ureten.isAcceptableOrUnknown(data['ureten']!, _uretenMeta),
      );
    }
    if (data.containsKey('uretim_notu')) {
      context.handle(
        _uretimNotuMeta,
        uretimNotu.isAcceptableOrUnknown(data['uretim_notu']!, _uretimNotuMeta),
      );
    }
    if (data.containsKey('elle_degisti')) {
      context.handle(
        _elleDegistiMeta,
        elleDegisti.isAcceptableOrUnknown(
          data['elle_degisti']!,
          _elleDegistiMeta,
        ),
      );
    }
    if (data.containsKey('basvuru_id')) {
      context.handle(
        _basvuruIdMeta,
        basvuruId.isAcceptableOrUnknown(data['basvuru_id']!, _basvuruIdMeta),
      );
    }
    if (data.containsKey('olusturma')) {
      context.handle(
        _olusturmaMeta,
        olusturma.isAcceptableOrUnknown(data['olusturma']!, _olusturmaMeta),
      );
    } else if (isInserting) {
      context.missing(_olusturmaMeta);
    }
    if (data.containsKey('guncelleme')) {
      context.handle(
        _guncellemeMeta,
        guncelleme.isAcceptableOrUnknown(data['guncelleme']!, _guncellemeMeta),
      );
    } else if (isInserting) {
      context.missing(_guncellemeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Taslak map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Taslak(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      ilanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ilan_id'],
      ),
      firmaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}firma_id'],
      ),
      pozisyon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pozisyon'],
      )!,
      firmaAdi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firma_adi'],
      )!,
      alici: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alici'],
      )!,
      aliciKaynagi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alici_kaynagi'],
      )!,
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      )!,
      govde: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}govde'],
      )!,
      dil: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dil'],
      )!,
      cvDili: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cv_dili'],
      )!,
      ureten: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ureten'],
      )!,
      uretimNotu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uretim_notu'],
      )!,
      elleDegisti: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}elle_degisti'],
      )!,
      basvuruId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}basvuru_id'],
      ),
      olusturma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}olusturma'],
      )!,
      guncelleme: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncelleme'],
      )!,
    );
  }

  @override
  $KariyerTaslaklariTable createAlias(String alias) {
    return $KariyerTaslaklariTable(attachedDatabase, alias);
  }
}

class Taslak extends DataClass implements Insertable<Taslak> {
  final int id;

  /// [TaslakTuru] adı.
  final String tur;

  /// İlan ya da firma silinse de taslak kalır; başlık ve firma adı ayrıca saklanır.
  final int? ilanId;
  final int? firmaId;

  /// Pozisyon (ilan başlığı) ya da açık başvurudaki unvan.
  final String pozisyon;
  final String firmaAdi;

  /// Boşsa e-posta adresi bulunamadı: "Linkten başvur".
  final String alici;

  /// Adresin nereden bulunduğu: "İlan metninde" ya da firmanın sayfası.
  final String aliciKaynagi;
  final String konu;

  /// İmzasız metin; imza gönderirken profilden eklenir.
  final String govde;

  /// `tr` ya da `en`: mailin dili.
  final String dil;

  /// Eklenecek CV'nin dili.
  final String cvDili;

  /// Yazan üretici (`claude`, `gemini`, `sablon`) ya da elle değiştirildiyse de ilk yazan.
  final String ureten;

  /// Önceki üreticiler çalışmadıysa nedeni ("Claude Code bulunamadı").
  final String uretimNotu;
  final bool elleDegisti;

  /// Hatırlatma taslağında: hatırlatılan başvuru.
  final int? basvuruId;
  final DateTime olusturma;
  final DateTime guncelleme;
  const Taslak({
    required this.id,
    required this.tur,
    this.ilanId,
    this.firmaId,
    required this.pozisyon,
    required this.firmaAdi,
    required this.alici,
    required this.aliciKaynagi,
    required this.konu,
    required this.govde,
    required this.dil,
    required this.cvDili,
    required this.ureten,
    required this.uretimNotu,
    required this.elleDegisti,
    this.basvuruId,
    required this.olusturma,
    required this.guncelleme,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tur'] = Variable<String>(tur);
    if (!nullToAbsent || ilanId != null) {
      map['ilan_id'] = Variable<int>(ilanId);
    }
    if (!nullToAbsent || firmaId != null) {
      map['firma_id'] = Variable<int>(firmaId);
    }
    map['pozisyon'] = Variable<String>(pozisyon);
    map['firma_adi'] = Variable<String>(firmaAdi);
    map['alici'] = Variable<String>(alici);
    map['alici_kaynagi'] = Variable<String>(aliciKaynagi);
    map['konu'] = Variable<String>(konu);
    map['govde'] = Variable<String>(govde);
    map['dil'] = Variable<String>(dil);
    map['cv_dili'] = Variable<String>(cvDili);
    map['ureten'] = Variable<String>(ureten);
    map['uretim_notu'] = Variable<String>(uretimNotu);
    map['elle_degisti'] = Variable<bool>(elleDegisti);
    if (!nullToAbsent || basvuruId != null) {
      map['basvuru_id'] = Variable<int>(basvuruId);
    }
    map['olusturma'] = Variable<DateTime>(olusturma);
    map['guncelleme'] = Variable<DateTime>(guncelleme);
    return map;
  }

  KariyerTaslaklariCompanion toCompanion(bool nullToAbsent) {
    return KariyerTaslaklariCompanion(
      id: Value(id),
      tur: Value(tur),
      ilanId: ilanId == null && nullToAbsent
          ? const Value.absent()
          : Value(ilanId),
      firmaId: firmaId == null && nullToAbsent
          ? const Value.absent()
          : Value(firmaId),
      pozisyon: Value(pozisyon),
      firmaAdi: Value(firmaAdi),
      alici: Value(alici),
      aliciKaynagi: Value(aliciKaynagi),
      konu: Value(konu),
      govde: Value(govde),
      dil: Value(dil),
      cvDili: Value(cvDili),
      ureten: Value(ureten),
      uretimNotu: Value(uretimNotu),
      elleDegisti: Value(elleDegisti),
      basvuruId: basvuruId == null && nullToAbsent
          ? const Value.absent()
          : Value(basvuruId),
      olusturma: Value(olusturma),
      guncelleme: Value(guncelleme),
    );
  }

  factory Taslak.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Taslak(
      id: serializer.fromJson<int>(json['id']),
      tur: serializer.fromJson<String>(json['tur']),
      ilanId: serializer.fromJson<int?>(json['ilanId']),
      firmaId: serializer.fromJson<int?>(json['firmaId']),
      pozisyon: serializer.fromJson<String>(json['pozisyon']),
      firmaAdi: serializer.fromJson<String>(json['firmaAdi']),
      alici: serializer.fromJson<String>(json['alici']),
      aliciKaynagi: serializer.fromJson<String>(json['aliciKaynagi']),
      konu: serializer.fromJson<String>(json['konu']),
      govde: serializer.fromJson<String>(json['govde']),
      dil: serializer.fromJson<String>(json['dil']),
      cvDili: serializer.fromJson<String>(json['cvDili']),
      ureten: serializer.fromJson<String>(json['ureten']),
      uretimNotu: serializer.fromJson<String>(json['uretimNotu']),
      elleDegisti: serializer.fromJson<bool>(json['elleDegisti']),
      basvuruId: serializer.fromJson<int?>(json['basvuruId']),
      olusturma: serializer.fromJson<DateTime>(json['olusturma']),
      guncelleme: serializer.fromJson<DateTime>(json['guncelleme']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tur': serializer.toJson<String>(tur),
      'ilanId': serializer.toJson<int?>(ilanId),
      'firmaId': serializer.toJson<int?>(firmaId),
      'pozisyon': serializer.toJson<String>(pozisyon),
      'firmaAdi': serializer.toJson<String>(firmaAdi),
      'alici': serializer.toJson<String>(alici),
      'aliciKaynagi': serializer.toJson<String>(aliciKaynagi),
      'konu': serializer.toJson<String>(konu),
      'govde': serializer.toJson<String>(govde),
      'dil': serializer.toJson<String>(dil),
      'cvDili': serializer.toJson<String>(cvDili),
      'ureten': serializer.toJson<String>(ureten),
      'uretimNotu': serializer.toJson<String>(uretimNotu),
      'elleDegisti': serializer.toJson<bool>(elleDegisti),
      'basvuruId': serializer.toJson<int?>(basvuruId),
      'olusturma': serializer.toJson<DateTime>(olusturma),
      'guncelleme': serializer.toJson<DateTime>(guncelleme),
    };
  }

  Taslak copyWith({
    int? id,
    String? tur,
    Value<int?> ilanId = const Value.absent(),
    Value<int?> firmaId = const Value.absent(),
    String? pozisyon,
    String? firmaAdi,
    String? alici,
    String? aliciKaynagi,
    String? konu,
    String? govde,
    String? dil,
    String? cvDili,
    String? ureten,
    String? uretimNotu,
    bool? elleDegisti,
    Value<int?> basvuruId = const Value.absent(),
    DateTime? olusturma,
    DateTime? guncelleme,
  }) => Taslak(
    id: id ?? this.id,
    tur: tur ?? this.tur,
    ilanId: ilanId.present ? ilanId.value : this.ilanId,
    firmaId: firmaId.present ? firmaId.value : this.firmaId,
    pozisyon: pozisyon ?? this.pozisyon,
    firmaAdi: firmaAdi ?? this.firmaAdi,
    alici: alici ?? this.alici,
    aliciKaynagi: aliciKaynagi ?? this.aliciKaynagi,
    konu: konu ?? this.konu,
    govde: govde ?? this.govde,
    dil: dil ?? this.dil,
    cvDili: cvDili ?? this.cvDili,
    ureten: ureten ?? this.ureten,
    uretimNotu: uretimNotu ?? this.uretimNotu,
    elleDegisti: elleDegisti ?? this.elleDegisti,
    basvuruId: basvuruId.present ? basvuruId.value : this.basvuruId,
    olusturma: olusturma ?? this.olusturma,
    guncelleme: guncelleme ?? this.guncelleme,
  );
  Taslak copyWithCompanion(KariyerTaslaklariCompanion data) {
    return Taslak(
      id: data.id.present ? data.id.value : this.id,
      tur: data.tur.present ? data.tur.value : this.tur,
      ilanId: data.ilanId.present ? data.ilanId.value : this.ilanId,
      firmaId: data.firmaId.present ? data.firmaId.value : this.firmaId,
      pozisyon: data.pozisyon.present ? data.pozisyon.value : this.pozisyon,
      firmaAdi: data.firmaAdi.present ? data.firmaAdi.value : this.firmaAdi,
      alici: data.alici.present ? data.alici.value : this.alici,
      aliciKaynagi: data.aliciKaynagi.present
          ? data.aliciKaynagi.value
          : this.aliciKaynagi,
      konu: data.konu.present ? data.konu.value : this.konu,
      govde: data.govde.present ? data.govde.value : this.govde,
      dil: data.dil.present ? data.dil.value : this.dil,
      cvDili: data.cvDili.present ? data.cvDili.value : this.cvDili,
      ureten: data.ureten.present ? data.ureten.value : this.ureten,
      uretimNotu: data.uretimNotu.present
          ? data.uretimNotu.value
          : this.uretimNotu,
      elleDegisti: data.elleDegisti.present
          ? data.elleDegisti.value
          : this.elleDegisti,
      basvuruId: data.basvuruId.present ? data.basvuruId.value : this.basvuruId,
      olusturma: data.olusturma.present ? data.olusturma.value : this.olusturma,
      guncelleme: data.guncelleme.present
          ? data.guncelleme.value
          : this.guncelleme,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Taslak(')
          ..write('id: $id, ')
          ..write('tur: $tur, ')
          ..write('ilanId: $ilanId, ')
          ..write('firmaId: $firmaId, ')
          ..write('pozisyon: $pozisyon, ')
          ..write('firmaAdi: $firmaAdi, ')
          ..write('alici: $alici, ')
          ..write('aliciKaynagi: $aliciKaynagi, ')
          ..write('konu: $konu, ')
          ..write('govde: $govde, ')
          ..write('dil: $dil, ')
          ..write('cvDili: $cvDili, ')
          ..write('ureten: $ureten, ')
          ..write('uretimNotu: $uretimNotu, ')
          ..write('elleDegisti: $elleDegisti, ')
          ..write('basvuruId: $basvuruId, ')
          ..write('olusturma: $olusturma, ')
          ..write('guncelleme: $guncelleme')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tur,
    ilanId,
    firmaId,
    pozisyon,
    firmaAdi,
    alici,
    aliciKaynagi,
    konu,
    govde,
    dil,
    cvDili,
    ureten,
    uretimNotu,
    elleDegisti,
    basvuruId,
    olusturma,
    guncelleme,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Taslak &&
          other.id == this.id &&
          other.tur == this.tur &&
          other.ilanId == this.ilanId &&
          other.firmaId == this.firmaId &&
          other.pozisyon == this.pozisyon &&
          other.firmaAdi == this.firmaAdi &&
          other.alici == this.alici &&
          other.aliciKaynagi == this.aliciKaynagi &&
          other.konu == this.konu &&
          other.govde == this.govde &&
          other.dil == this.dil &&
          other.cvDili == this.cvDili &&
          other.ureten == this.ureten &&
          other.uretimNotu == this.uretimNotu &&
          other.elleDegisti == this.elleDegisti &&
          other.basvuruId == this.basvuruId &&
          other.olusturma == this.olusturma &&
          other.guncelleme == this.guncelleme);
}

class KariyerTaslaklariCompanion extends UpdateCompanion<Taslak> {
  final Value<int> id;
  final Value<String> tur;
  final Value<int?> ilanId;
  final Value<int?> firmaId;
  final Value<String> pozisyon;
  final Value<String> firmaAdi;
  final Value<String> alici;
  final Value<String> aliciKaynagi;
  final Value<String> konu;
  final Value<String> govde;
  final Value<String> dil;
  final Value<String> cvDili;
  final Value<String> ureten;
  final Value<String> uretimNotu;
  final Value<bool> elleDegisti;
  final Value<int?> basvuruId;
  final Value<DateTime> olusturma;
  final Value<DateTime> guncelleme;
  const KariyerTaslaklariCompanion({
    this.id = const Value.absent(),
    this.tur = const Value.absent(),
    this.ilanId = const Value.absent(),
    this.firmaId = const Value.absent(),
    this.pozisyon = const Value.absent(),
    this.firmaAdi = const Value.absent(),
    this.alici = const Value.absent(),
    this.aliciKaynagi = const Value.absent(),
    this.konu = const Value.absent(),
    this.govde = const Value.absent(),
    this.dil = const Value.absent(),
    this.cvDili = const Value.absent(),
    this.ureten = const Value.absent(),
    this.uretimNotu = const Value.absent(),
    this.elleDegisti = const Value.absent(),
    this.basvuruId = const Value.absent(),
    this.olusturma = const Value.absent(),
    this.guncelleme = const Value.absent(),
  });
  KariyerTaslaklariCompanion.insert({
    this.id = const Value.absent(),
    required String tur,
    this.ilanId = const Value.absent(),
    this.firmaId = const Value.absent(),
    this.pozisyon = const Value.absent(),
    this.firmaAdi = const Value.absent(),
    this.alici = const Value.absent(),
    this.aliciKaynagi = const Value.absent(),
    this.konu = const Value.absent(),
    this.govde = const Value.absent(),
    this.dil = const Value.absent(),
    this.cvDili = const Value.absent(),
    this.ureten = const Value.absent(),
    this.uretimNotu = const Value.absent(),
    this.elleDegisti = const Value.absent(),
    this.basvuruId = const Value.absent(),
    required DateTime olusturma,
    required DateTime guncelleme,
  }) : tur = Value(tur),
       olusturma = Value(olusturma),
       guncelleme = Value(guncelleme);
  static Insertable<Taslak> custom({
    Expression<int>? id,
    Expression<String>? tur,
    Expression<int>? ilanId,
    Expression<int>? firmaId,
    Expression<String>? pozisyon,
    Expression<String>? firmaAdi,
    Expression<String>? alici,
    Expression<String>? aliciKaynagi,
    Expression<String>? konu,
    Expression<String>? govde,
    Expression<String>? dil,
    Expression<String>? cvDili,
    Expression<String>? ureten,
    Expression<String>? uretimNotu,
    Expression<bool>? elleDegisti,
    Expression<int>? basvuruId,
    Expression<DateTime>? olusturma,
    Expression<DateTime>? guncelleme,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tur != null) 'tur': tur,
      if (ilanId != null) 'ilan_id': ilanId,
      if (firmaId != null) 'firma_id': firmaId,
      if (pozisyon != null) 'pozisyon': pozisyon,
      if (firmaAdi != null) 'firma_adi': firmaAdi,
      if (alici != null) 'alici': alici,
      if (aliciKaynagi != null) 'alici_kaynagi': aliciKaynagi,
      if (konu != null) 'konu': konu,
      if (govde != null) 'govde': govde,
      if (dil != null) 'dil': dil,
      if (cvDili != null) 'cv_dili': cvDili,
      if (ureten != null) 'ureten': ureten,
      if (uretimNotu != null) 'uretim_notu': uretimNotu,
      if (elleDegisti != null) 'elle_degisti': elleDegisti,
      if (basvuruId != null) 'basvuru_id': basvuruId,
      if (olusturma != null) 'olusturma': olusturma,
      if (guncelleme != null) 'guncelleme': guncelleme,
    });
  }

  KariyerTaslaklariCompanion copyWith({
    Value<int>? id,
    Value<String>? tur,
    Value<int?>? ilanId,
    Value<int?>? firmaId,
    Value<String>? pozisyon,
    Value<String>? firmaAdi,
    Value<String>? alici,
    Value<String>? aliciKaynagi,
    Value<String>? konu,
    Value<String>? govde,
    Value<String>? dil,
    Value<String>? cvDili,
    Value<String>? ureten,
    Value<String>? uretimNotu,
    Value<bool>? elleDegisti,
    Value<int?>? basvuruId,
    Value<DateTime>? olusturma,
    Value<DateTime>? guncelleme,
  }) {
    return KariyerTaslaklariCompanion(
      id: id ?? this.id,
      tur: tur ?? this.tur,
      ilanId: ilanId ?? this.ilanId,
      firmaId: firmaId ?? this.firmaId,
      pozisyon: pozisyon ?? this.pozisyon,
      firmaAdi: firmaAdi ?? this.firmaAdi,
      alici: alici ?? this.alici,
      aliciKaynagi: aliciKaynagi ?? this.aliciKaynagi,
      konu: konu ?? this.konu,
      govde: govde ?? this.govde,
      dil: dil ?? this.dil,
      cvDili: cvDili ?? this.cvDili,
      ureten: ureten ?? this.ureten,
      uretimNotu: uretimNotu ?? this.uretimNotu,
      elleDegisti: elleDegisti ?? this.elleDegisti,
      basvuruId: basvuruId ?? this.basvuruId,
      olusturma: olusturma ?? this.olusturma,
      guncelleme: guncelleme ?? this.guncelleme,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (ilanId.present) {
      map['ilan_id'] = Variable<int>(ilanId.value);
    }
    if (firmaId.present) {
      map['firma_id'] = Variable<int>(firmaId.value);
    }
    if (pozisyon.present) {
      map['pozisyon'] = Variable<String>(pozisyon.value);
    }
    if (firmaAdi.present) {
      map['firma_adi'] = Variable<String>(firmaAdi.value);
    }
    if (alici.present) {
      map['alici'] = Variable<String>(alici.value);
    }
    if (aliciKaynagi.present) {
      map['alici_kaynagi'] = Variable<String>(aliciKaynagi.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (govde.present) {
      map['govde'] = Variable<String>(govde.value);
    }
    if (dil.present) {
      map['dil'] = Variable<String>(dil.value);
    }
    if (cvDili.present) {
      map['cv_dili'] = Variable<String>(cvDili.value);
    }
    if (ureten.present) {
      map['ureten'] = Variable<String>(ureten.value);
    }
    if (uretimNotu.present) {
      map['uretim_notu'] = Variable<String>(uretimNotu.value);
    }
    if (elleDegisti.present) {
      map['elle_degisti'] = Variable<bool>(elleDegisti.value);
    }
    if (basvuruId.present) {
      map['basvuru_id'] = Variable<int>(basvuruId.value);
    }
    if (olusturma.present) {
      map['olusturma'] = Variable<DateTime>(olusturma.value);
    }
    if (guncelleme.present) {
      map['guncelleme'] = Variable<DateTime>(guncelleme.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerTaslaklariCompanion(')
          ..write('id: $id, ')
          ..write('tur: $tur, ')
          ..write('ilanId: $ilanId, ')
          ..write('firmaId: $firmaId, ')
          ..write('pozisyon: $pozisyon, ')
          ..write('firmaAdi: $firmaAdi, ')
          ..write('alici: $alici, ')
          ..write('aliciKaynagi: $aliciKaynagi, ')
          ..write('konu: $konu, ')
          ..write('govde: $govde, ')
          ..write('dil: $dil, ')
          ..write('cvDili: $cvDili, ')
          ..write('ureten: $ureten, ')
          ..write('uretimNotu: $uretimNotu, ')
          ..write('elleDegisti: $elleDegisti, ')
          ..write('basvuruId: $basvuruId, ')
          ..write('olusturma: $olusturma, ')
          ..write('guncelleme: $guncelleme')
          ..write(')'))
        .toString();
  }
}

class $KariyerBasvurulariTable extends KariyerBasvurulari
    with TableInfo<$KariyerBasvurulariTable, Basvuru> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerBasvurulariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yontemMeta = const VerificationMeta('yontem');
  @override
  late final GeneratedColumn<String> yontem = GeneratedColumn<String>(
    'yontem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ilanIdMeta = const VerificationMeta('ilanId');
  @override
  late final GeneratedColumn<int> ilanId = GeneratedColumn<int>(
    'ilan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firmaIdMeta = const VerificationMeta(
    'firmaId',
  );
  @override
  late final GeneratedColumn<int> firmaId = GeneratedColumn<int>(
    'firma_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pozisyonMeta = const VerificationMeta(
    'pozisyon',
  );
  @override
  late final GeneratedColumn<String> pozisyon = GeneratedColumn<String>(
    'pozisyon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _firmaAdiMeta = const VerificationMeta(
    'firmaAdi',
  );
  @override
  late final GeneratedColumn<String> firmaAdi = GeneratedColumn<String>(
    'firma_adi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _baglantiMeta = const VerificationMeta(
    'baglanti',
  );
  @override
  late final GeneratedColumn<String> baglanti = GeneratedColumn<String>(
    'baglanti',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _aliciMeta = const VerificationMeta('alici');
  @override
  late final GeneratedColumn<String> alici = GeneratedColumn<String>(
    'alici',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _govdeMeta = const VerificationMeta('govde');
  @override
  late final GeneratedColumn<String> govde = GeneratedColumn<String>(
    'govde',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ekMeta = const VerificationMeta('ek');
  @override
  late final GeneratedColumn<String> ek = GeneratedColumn<String>(
    'ek',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mesajKimligiMeta = const VerificationMeta(
    'mesajKimligi',
  );
  @override
  late final GeneratedColumn<String> mesajKimligi = GeneratedColumn<String>(
    'mesaj_kimligi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _durumMeta = const VerificationMeta('durum');
  @override
  late final GeneratedColumn<String> durum = GeneratedColumn<String>(
    'durum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('gonderildi'),
  );
  static const VerificationMeta _notlarMeta = const VerificationMeta('notlar');
  @override
  late final GeneratedColumn<String> notlar = GeneratedColumn<String>(
    'notlar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tarihMeta = const VerificationMeta('tarih');
  @override
  late final GeneratedColumn<DateTime> tarih = GeneratedColumn<DateTime>(
    'tarih',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durumTarihiMeta = const VerificationMeta(
    'durumTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> durumTarihi = GeneratedColumn<DateTime>(
    'durum_tarihi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hatirlatmaTarihiMeta = const VerificationMeta(
    'hatirlatmaTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> hatirlatmaTarihi =
      GeneratedColumn<DateTime>(
        'hatirlatma_tarihi',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hatirlatmaGonderildiMeta =
      const VerificationMeta('hatirlatmaGonderildi');
  @override
  late final GeneratedColumn<DateTime> hatirlatmaGonderildi =
      GeneratedColumn<DateTime>(
        'hatirlatma_gonderildi',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tur,
    yontem,
    ilanId,
    firmaId,
    pozisyon,
    firmaAdi,
    baglanti,
    alici,
    konu,
    govde,
    ek,
    mesajKimligi,
    durum,
    notlar,
    tarih,
    durumTarihi,
    hatirlatmaTarihi,
    hatirlatmaGonderildi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_basvuru';
  @override
  VerificationContext validateIntegrity(
    Insertable<Basvuru> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('yontem')) {
      context.handle(
        _yontemMeta,
        yontem.isAcceptableOrUnknown(data['yontem']!, _yontemMeta),
      );
    } else if (isInserting) {
      context.missing(_yontemMeta);
    }
    if (data.containsKey('ilan_id')) {
      context.handle(
        _ilanIdMeta,
        ilanId.isAcceptableOrUnknown(data['ilan_id']!, _ilanIdMeta),
      );
    }
    if (data.containsKey('firma_id')) {
      context.handle(
        _firmaIdMeta,
        firmaId.isAcceptableOrUnknown(data['firma_id']!, _firmaIdMeta),
      );
    }
    if (data.containsKey('pozisyon')) {
      context.handle(
        _pozisyonMeta,
        pozisyon.isAcceptableOrUnknown(data['pozisyon']!, _pozisyonMeta),
      );
    }
    if (data.containsKey('firma_adi')) {
      context.handle(
        _firmaAdiMeta,
        firmaAdi.isAcceptableOrUnknown(data['firma_adi']!, _firmaAdiMeta),
      );
    }
    if (data.containsKey('baglanti')) {
      context.handle(
        _baglantiMeta,
        baglanti.isAcceptableOrUnknown(data['baglanti']!, _baglantiMeta),
      );
    }
    if (data.containsKey('alici')) {
      context.handle(
        _aliciMeta,
        alici.isAcceptableOrUnknown(data['alici']!, _aliciMeta),
      );
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    }
    if (data.containsKey('govde')) {
      context.handle(
        _govdeMeta,
        govde.isAcceptableOrUnknown(data['govde']!, _govdeMeta),
      );
    }
    if (data.containsKey('ek')) {
      context.handle(_ekMeta, ek.isAcceptableOrUnknown(data['ek']!, _ekMeta));
    }
    if (data.containsKey('mesaj_kimligi')) {
      context.handle(
        _mesajKimligiMeta,
        mesajKimligi.isAcceptableOrUnknown(
          data['mesaj_kimligi']!,
          _mesajKimligiMeta,
        ),
      );
    }
    if (data.containsKey('durum')) {
      context.handle(
        _durumMeta,
        durum.isAcceptableOrUnknown(data['durum']!, _durumMeta),
      );
    }
    if (data.containsKey('notlar')) {
      context.handle(
        _notlarMeta,
        notlar.isAcceptableOrUnknown(data['notlar']!, _notlarMeta),
      );
    }
    if (data.containsKey('tarih')) {
      context.handle(
        _tarihMeta,
        tarih.isAcceptableOrUnknown(data['tarih']!, _tarihMeta),
      );
    } else if (isInserting) {
      context.missing(_tarihMeta);
    }
    if (data.containsKey('durum_tarihi')) {
      context.handle(
        _durumTarihiMeta,
        durumTarihi.isAcceptableOrUnknown(
          data['durum_tarihi']!,
          _durumTarihiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durumTarihiMeta);
    }
    if (data.containsKey('hatirlatma_tarihi')) {
      context.handle(
        _hatirlatmaTarihiMeta,
        hatirlatmaTarihi.isAcceptableOrUnknown(
          data['hatirlatma_tarihi']!,
          _hatirlatmaTarihiMeta,
        ),
      );
    }
    if (data.containsKey('hatirlatma_gonderildi')) {
      context.handle(
        _hatirlatmaGonderildiMeta,
        hatirlatmaGonderildi.isAcceptableOrUnknown(
          data['hatirlatma_gonderildi']!,
          _hatirlatmaGonderildiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Basvuru map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Basvuru(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      yontem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yontem'],
      )!,
      ilanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ilan_id'],
      ),
      firmaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}firma_id'],
      ),
      pozisyon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pozisyon'],
      )!,
      firmaAdi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firma_adi'],
      )!,
      baglanti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baglanti'],
      )!,
      alici: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alici'],
      )!,
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      )!,
      govde: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}govde'],
      )!,
      ek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ek'],
      )!,
      mesajKimligi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mesaj_kimligi'],
      )!,
      durum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durum'],
      )!,
      notlar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notlar'],
      )!,
      tarih: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tarih'],
      )!,
      durumTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}durum_tarihi'],
      )!,
      hatirlatmaTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hatirlatma_tarihi'],
      ),
      hatirlatmaGonderildi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hatirlatma_gonderildi'],
      ),
    );
  }

  @override
  $KariyerBasvurulariTable createAlias(String alias) {
    return $KariyerBasvurulariTable(attachedDatabase, alias);
  }
}

class Basvuru extends DataClass implements Insertable<Basvuru> {
  final int id;

  /// [TaslakTuru] adı: `ilan` ya da `acikBasvuru`.
  final String tur;

  /// [BasvuruYontemi] adı.
  final String yontem;
  final int? ilanId;
  final int? firmaId;
  final String pozisyon;
  final String firmaAdi;

  /// Linkten başvuruda ilanın bağlantısı.
  final String baglanti;
  final String alici;
  final String konu;

  /// Gönderilen metin (imza dahil).
  final String govde;

  /// Eklenen CV dosyasının adı.
  final String ek;

  /// Gönderilen mailin kimliği; hatırlatma aynı yazışmaya bağlanır.
  final String mesajKimligi;

  /// [BasvuruDurumu] adı.
  final String durum;
  final String notlar;
  final DateTime tarih;
  final DateTime durumTarihi;

  /// Bu tarihe kadar cevap gelmezse hatırlatma önerilir; null ise önerilmez.
  final DateTime? hatirlatmaTarihi;
  final DateTime? hatirlatmaGonderildi;
  const Basvuru({
    required this.id,
    required this.tur,
    required this.yontem,
    this.ilanId,
    this.firmaId,
    required this.pozisyon,
    required this.firmaAdi,
    required this.baglanti,
    required this.alici,
    required this.konu,
    required this.govde,
    required this.ek,
    required this.mesajKimligi,
    required this.durum,
    required this.notlar,
    required this.tarih,
    required this.durumTarihi,
    this.hatirlatmaTarihi,
    this.hatirlatmaGonderildi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tur'] = Variable<String>(tur);
    map['yontem'] = Variable<String>(yontem);
    if (!nullToAbsent || ilanId != null) {
      map['ilan_id'] = Variable<int>(ilanId);
    }
    if (!nullToAbsent || firmaId != null) {
      map['firma_id'] = Variable<int>(firmaId);
    }
    map['pozisyon'] = Variable<String>(pozisyon);
    map['firma_adi'] = Variable<String>(firmaAdi);
    map['baglanti'] = Variable<String>(baglanti);
    map['alici'] = Variable<String>(alici);
    map['konu'] = Variable<String>(konu);
    map['govde'] = Variable<String>(govde);
    map['ek'] = Variable<String>(ek);
    map['mesaj_kimligi'] = Variable<String>(mesajKimligi);
    map['durum'] = Variable<String>(durum);
    map['notlar'] = Variable<String>(notlar);
    map['tarih'] = Variable<DateTime>(tarih);
    map['durum_tarihi'] = Variable<DateTime>(durumTarihi);
    if (!nullToAbsent || hatirlatmaTarihi != null) {
      map['hatirlatma_tarihi'] = Variable<DateTime>(hatirlatmaTarihi);
    }
    if (!nullToAbsent || hatirlatmaGonderildi != null) {
      map['hatirlatma_gonderildi'] = Variable<DateTime>(hatirlatmaGonderildi);
    }
    return map;
  }

  KariyerBasvurulariCompanion toCompanion(bool nullToAbsent) {
    return KariyerBasvurulariCompanion(
      id: Value(id),
      tur: Value(tur),
      yontem: Value(yontem),
      ilanId: ilanId == null && nullToAbsent
          ? const Value.absent()
          : Value(ilanId),
      firmaId: firmaId == null && nullToAbsent
          ? const Value.absent()
          : Value(firmaId),
      pozisyon: Value(pozisyon),
      firmaAdi: Value(firmaAdi),
      baglanti: Value(baglanti),
      alici: Value(alici),
      konu: Value(konu),
      govde: Value(govde),
      ek: Value(ek),
      mesajKimligi: Value(mesajKimligi),
      durum: Value(durum),
      notlar: Value(notlar),
      tarih: Value(tarih),
      durumTarihi: Value(durumTarihi),
      hatirlatmaTarihi: hatirlatmaTarihi == null && nullToAbsent
          ? const Value.absent()
          : Value(hatirlatmaTarihi),
      hatirlatmaGonderildi: hatirlatmaGonderildi == null && nullToAbsent
          ? const Value.absent()
          : Value(hatirlatmaGonderildi),
    );
  }

  factory Basvuru.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Basvuru(
      id: serializer.fromJson<int>(json['id']),
      tur: serializer.fromJson<String>(json['tur']),
      yontem: serializer.fromJson<String>(json['yontem']),
      ilanId: serializer.fromJson<int?>(json['ilanId']),
      firmaId: serializer.fromJson<int?>(json['firmaId']),
      pozisyon: serializer.fromJson<String>(json['pozisyon']),
      firmaAdi: serializer.fromJson<String>(json['firmaAdi']),
      baglanti: serializer.fromJson<String>(json['baglanti']),
      alici: serializer.fromJson<String>(json['alici']),
      konu: serializer.fromJson<String>(json['konu']),
      govde: serializer.fromJson<String>(json['govde']),
      ek: serializer.fromJson<String>(json['ek']),
      mesajKimligi: serializer.fromJson<String>(json['mesajKimligi']),
      durum: serializer.fromJson<String>(json['durum']),
      notlar: serializer.fromJson<String>(json['notlar']),
      tarih: serializer.fromJson<DateTime>(json['tarih']),
      durumTarihi: serializer.fromJson<DateTime>(json['durumTarihi']),
      hatirlatmaTarihi: serializer.fromJson<DateTime?>(
        json['hatirlatmaTarihi'],
      ),
      hatirlatmaGonderildi: serializer.fromJson<DateTime?>(
        json['hatirlatmaGonderildi'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tur': serializer.toJson<String>(tur),
      'yontem': serializer.toJson<String>(yontem),
      'ilanId': serializer.toJson<int?>(ilanId),
      'firmaId': serializer.toJson<int?>(firmaId),
      'pozisyon': serializer.toJson<String>(pozisyon),
      'firmaAdi': serializer.toJson<String>(firmaAdi),
      'baglanti': serializer.toJson<String>(baglanti),
      'alici': serializer.toJson<String>(alici),
      'konu': serializer.toJson<String>(konu),
      'govde': serializer.toJson<String>(govde),
      'ek': serializer.toJson<String>(ek),
      'mesajKimligi': serializer.toJson<String>(mesajKimligi),
      'durum': serializer.toJson<String>(durum),
      'notlar': serializer.toJson<String>(notlar),
      'tarih': serializer.toJson<DateTime>(tarih),
      'durumTarihi': serializer.toJson<DateTime>(durumTarihi),
      'hatirlatmaTarihi': serializer.toJson<DateTime?>(hatirlatmaTarihi),
      'hatirlatmaGonderildi': serializer.toJson<DateTime?>(
        hatirlatmaGonderildi,
      ),
    };
  }

  Basvuru copyWith({
    int? id,
    String? tur,
    String? yontem,
    Value<int?> ilanId = const Value.absent(),
    Value<int?> firmaId = const Value.absent(),
    String? pozisyon,
    String? firmaAdi,
    String? baglanti,
    String? alici,
    String? konu,
    String? govde,
    String? ek,
    String? mesajKimligi,
    String? durum,
    String? notlar,
    DateTime? tarih,
    DateTime? durumTarihi,
    Value<DateTime?> hatirlatmaTarihi = const Value.absent(),
    Value<DateTime?> hatirlatmaGonderildi = const Value.absent(),
  }) => Basvuru(
    id: id ?? this.id,
    tur: tur ?? this.tur,
    yontem: yontem ?? this.yontem,
    ilanId: ilanId.present ? ilanId.value : this.ilanId,
    firmaId: firmaId.present ? firmaId.value : this.firmaId,
    pozisyon: pozisyon ?? this.pozisyon,
    firmaAdi: firmaAdi ?? this.firmaAdi,
    baglanti: baglanti ?? this.baglanti,
    alici: alici ?? this.alici,
    konu: konu ?? this.konu,
    govde: govde ?? this.govde,
    ek: ek ?? this.ek,
    mesajKimligi: mesajKimligi ?? this.mesajKimligi,
    durum: durum ?? this.durum,
    notlar: notlar ?? this.notlar,
    tarih: tarih ?? this.tarih,
    durumTarihi: durumTarihi ?? this.durumTarihi,
    hatirlatmaTarihi: hatirlatmaTarihi.present
        ? hatirlatmaTarihi.value
        : this.hatirlatmaTarihi,
    hatirlatmaGonderildi: hatirlatmaGonderildi.present
        ? hatirlatmaGonderildi.value
        : this.hatirlatmaGonderildi,
  );
  Basvuru copyWithCompanion(KariyerBasvurulariCompanion data) {
    return Basvuru(
      id: data.id.present ? data.id.value : this.id,
      tur: data.tur.present ? data.tur.value : this.tur,
      yontem: data.yontem.present ? data.yontem.value : this.yontem,
      ilanId: data.ilanId.present ? data.ilanId.value : this.ilanId,
      firmaId: data.firmaId.present ? data.firmaId.value : this.firmaId,
      pozisyon: data.pozisyon.present ? data.pozisyon.value : this.pozisyon,
      firmaAdi: data.firmaAdi.present ? data.firmaAdi.value : this.firmaAdi,
      baglanti: data.baglanti.present ? data.baglanti.value : this.baglanti,
      alici: data.alici.present ? data.alici.value : this.alici,
      konu: data.konu.present ? data.konu.value : this.konu,
      govde: data.govde.present ? data.govde.value : this.govde,
      ek: data.ek.present ? data.ek.value : this.ek,
      mesajKimligi: data.mesajKimligi.present
          ? data.mesajKimligi.value
          : this.mesajKimligi,
      durum: data.durum.present ? data.durum.value : this.durum,
      notlar: data.notlar.present ? data.notlar.value : this.notlar,
      tarih: data.tarih.present ? data.tarih.value : this.tarih,
      durumTarihi: data.durumTarihi.present
          ? data.durumTarihi.value
          : this.durumTarihi,
      hatirlatmaTarihi: data.hatirlatmaTarihi.present
          ? data.hatirlatmaTarihi.value
          : this.hatirlatmaTarihi,
      hatirlatmaGonderildi: data.hatirlatmaGonderildi.present
          ? data.hatirlatmaGonderildi.value
          : this.hatirlatmaGonderildi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Basvuru(')
          ..write('id: $id, ')
          ..write('tur: $tur, ')
          ..write('yontem: $yontem, ')
          ..write('ilanId: $ilanId, ')
          ..write('firmaId: $firmaId, ')
          ..write('pozisyon: $pozisyon, ')
          ..write('firmaAdi: $firmaAdi, ')
          ..write('baglanti: $baglanti, ')
          ..write('alici: $alici, ')
          ..write('konu: $konu, ')
          ..write('govde: $govde, ')
          ..write('ek: $ek, ')
          ..write('mesajKimligi: $mesajKimligi, ')
          ..write('durum: $durum, ')
          ..write('notlar: $notlar, ')
          ..write('tarih: $tarih, ')
          ..write('durumTarihi: $durumTarihi, ')
          ..write('hatirlatmaTarihi: $hatirlatmaTarihi, ')
          ..write('hatirlatmaGonderildi: $hatirlatmaGonderildi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tur,
    yontem,
    ilanId,
    firmaId,
    pozisyon,
    firmaAdi,
    baglanti,
    alici,
    konu,
    govde,
    ek,
    mesajKimligi,
    durum,
    notlar,
    tarih,
    durumTarihi,
    hatirlatmaTarihi,
    hatirlatmaGonderildi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Basvuru &&
          other.id == this.id &&
          other.tur == this.tur &&
          other.yontem == this.yontem &&
          other.ilanId == this.ilanId &&
          other.firmaId == this.firmaId &&
          other.pozisyon == this.pozisyon &&
          other.firmaAdi == this.firmaAdi &&
          other.baglanti == this.baglanti &&
          other.alici == this.alici &&
          other.konu == this.konu &&
          other.govde == this.govde &&
          other.ek == this.ek &&
          other.mesajKimligi == this.mesajKimligi &&
          other.durum == this.durum &&
          other.notlar == this.notlar &&
          other.tarih == this.tarih &&
          other.durumTarihi == this.durumTarihi &&
          other.hatirlatmaTarihi == this.hatirlatmaTarihi &&
          other.hatirlatmaGonderildi == this.hatirlatmaGonderildi);
}

class KariyerBasvurulariCompanion extends UpdateCompanion<Basvuru> {
  final Value<int> id;
  final Value<String> tur;
  final Value<String> yontem;
  final Value<int?> ilanId;
  final Value<int?> firmaId;
  final Value<String> pozisyon;
  final Value<String> firmaAdi;
  final Value<String> baglanti;
  final Value<String> alici;
  final Value<String> konu;
  final Value<String> govde;
  final Value<String> ek;
  final Value<String> mesajKimligi;
  final Value<String> durum;
  final Value<String> notlar;
  final Value<DateTime> tarih;
  final Value<DateTime> durumTarihi;
  final Value<DateTime?> hatirlatmaTarihi;
  final Value<DateTime?> hatirlatmaGonderildi;
  const KariyerBasvurulariCompanion({
    this.id = const Value.absent(),
    this.tur = const Value.absent(),
    this.yontem = const Value.absent(),
    this.ilanId = const Value.absent(),
    this.firmaId = const Value.absent(),
    this.pozisyon = const Value.absent(),
    this.firmaAdi = const Value.absent(),
    this.baglanti = const Value.absent(),
    this.alici = const Value.absent(),
    this.konu = const Value.absent(),
    this.govde = const Value.absent(),
    this.ek = const Value.absent(),
    this.mesajKimligi = const Value.absent(),
    this.durum = const Value.absent(),
    this.notlar = const Value.absent(),
    this.tarih = const Value.absent(),
    this.durumTarihi = const Value.absent(),
    this.hatirlatmaTarihi = const Value.absent(),
    this.hatirlatmaGonderildi = const Value.absent(),
  });
  KariyerBasvurulariCompanion.insert({
    this.id = const Value.absent(),
    required String tur,
    required String yontem,
    this.ilanId = const Value.absent(),
    this.firmaId = const Value.absent(),
    this.pozisyon = const Value.absent(),
    this.firmaAdi = const Value.absent(),
    this.baglanti = const Value.absent(),
    this.alici = const Value.absent(),
    this.konu = const Value.absent(),
    this.govde = const Value.absent(),
    this.ek = const Value.absent(),
    this.mesajKimligi = const Value.absent(),
    this.durum = const Value.absent(),
    this.notlar = const Value.absent(),
    required DateTime tarih,
    required DateTime durumTarihi,
    this.hatirlatmaTarihi = const Value.absent(),
    this.hatirlatmaGonderildi = const Value.absent(),
  }) : tur = Value(tur),
       yontem = Value(yontem),
       tarih = Value(tarih),
       durumTarihi = Value(durumTarihi);
  static Insertable<Basvuru> custom({
    Expression<int>? id,
    Expression<String>? tur,
    Expression<String>? yontem,
    Expression<int>? ilanId,
    Expression<int>? firmaId,
    Expression<String>? pozisyon,
    Expression<String>? firmaAdi,
    Expression<String>? baglanti,
    Expression<String>? alici,
    Expression<String>? konu,
    Expression<String>? govde,
    Expression<String>? ek,
    Expression<String>? mesajKimligi,
    Expression<String>? durum,
    Expression<String>? notlar,
    Expression<DateTime>? tarih,
    Expression<DateTime>? durumTarihi,
    Expression<DateTime>? hatirlatmaTarihi,
    Expression<DateTime>? hatirlatmaGonderildi,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tur != null) 'tur': tur,
      if (yontem != null) 'yontem': yontem,
      if (ilanId != null) 'ilan_id': ilanId,
      if (firmaId != null) 'firma_id': firmaId,
      if (pozisyon != null) 'pozisyon': pozisyon,
      if (firmaAdi != null) 'firma_adi': firmaAdi,
      if (baglanti != null) 'baglanti': baglanti,
      if (alici != null) 'alici': alici,
      if (konu != null) 'konu': konu,
      if (govde != null) 'govde': govde,
      if (ek != null) 'ek': ek,
      if (mesajKimligi != null) 'mesaj_kimligi': mesajKimligi,
      if (durum != null) 'durum': durum,
      if (notlar != null) 'notlar': notlar,
      if (tarih != null) 'tarih': tarih,
      if (durumTarihi != null) 'durum_tarihi': durumTarihi,
      if (hatirlatmaTarihi != null) 'hatirlatma_tarihi': hatirlatmaTarihi,
      if (hatirlatmaGonderildi != null)
        'hatirlatma_gonderildi': hatirlatmaGonderildi,
    });
  }

  KariyerBasvurulariCompanion copyWith({
    Value<int>? id,
    Value<String>? tur,
    Value<String>? yontem,
    Value<int?>? ilanId,
    Value<int?>? firmaId,
    Value<String>? pozisyon,
    Value<String>? firmaAdi,
    Value<String>? baglanti,
    Value<String>? alici,
    Value<String>? konu,
    Value<String>? govde,
    Value<String>? ek,
    Value<String>? mesajKimligi,
    Value<String>? durum,
    Value<String>? notlar,
    Value<DateTime>? tarih,
    Value<DateTime>? durumTarihi,
    Value<DateTime?>? hatirlatmaTarihi,
    Value<DateTime?>? hatirlatmaGonderildi,
  }) {
    return KariyerBasvurulariCompanion(
      id: id ?? this.id,
      tur: tur ?? this.tur,
      yontem: yontem ?? this.yontem,
      ilanId: ilanId ?? this.ilanId,
      firmaId: firmaId ?? this.firmaId,
      pozisyon: pozisyon ?? this.pozisyon,
      firmaAdi: firmaAdi ?? this.firmaAdi,
      baglanti: baglanti ?? this.baglanti,
      alici: alici ?? this.alici,
      konu: konu ?? this.konu,
      govde: govde ?? this.govde,
      ek: ek ?? this.ek,
      mesajKimligi: mesajKimligi ?? this.mesajKimligi,
      durum: durum ?? this.durum,
      notlar: notlar ?? this.notlar,
      tarih: tarih ?? this.tarih,
      durumTarihi: durumTarihi ?? this.durumTarihi,
      hatirlatmaTarihi: hatirlatmaTarihi ?? this.hatirlatmaTarihi,
      hatirlatmaGonderildi: hatirlatmaGonderildi ?? this.hatirlatmaGonderildi,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (yontem.present) {
      map['yontem'] = Variable<String>(yontem.value);
    }
    if (ilanId.present) {
      map['ilan_id'] = Variable<int>(ilanId.value);
    }
    if (firmaId.present) {
      map['firma_id'] = Variable<int>(firmaId.value);
    }
    if (pozisyon.present) {
      map['pozisyon'] = Variable<String>(pozisyon.value);
    }
    if (firmaAdi.present) {
      map['firma_adi'] = Variable<String>(firmaAdi.value);
    }
    if (baglanti.present) {
      map['baglanti'] = Variable<String>(baglanti.value);
    }
    if (alici.present) {
      map['alici'] = Variable<String>(alici.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (govde.present) {
      map['govde'] = Variable<String>(govde.value);
    }
    if (ek.present) {
      map['ek'] = Variable<String>(ek.value);
    }
    if (mesajKimligi.present) {
      map['mesaj_kimligi'] = Variable<String>(mesajKimligi.value);
    }
    if (durum.present) {
      map['durum'] = Variable<String>(durum.value);
    }
    if (notlar.present) {
      map['notlar'] = Variable<String>(notlar.value);
    }
    if (tarih.present) {
      map['tarih'] = Variable<DateTime>(tarih.value);
    }
    if (durumTarihi.present) {
      map['durum_tarihi'] = Variable<DateTime>(durumTarihi.value);
    }
    if (hatirlatmaTarihi.present) {
      map['hatirlatma_tarihi'] = Variable<DateTime>(hatirlatmaTarihi.value);
    }
    if (hatirlatmaGonderildi.present) {
      map['hatirlatma_gonderildi'] = Variable<DateTime>(
        hatirlatmaGonderildi.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerBasvurulariCompanion(')
          ..write('id: $id, ')
          ..write('tur: $tur, ')
          ..write('yontem: $yontem, ')
          ..write('ilanId: $ilanId, ')
          ..write('firmaId: $firmaId, ')
          ..write('pozisyon: $pozisyon, ')
          ..write('firmaAdi: $firmaAdi, ')
          ..write('baglanti: $baglanti, ')
          ..write('alici: $alici, ')
          ..write('konu: $konu, ')
          ..write('govde: $govde, ')
          ..write('ek: $ek, ')
          ..write('mesajKimligi: $mesajKimligi, ')
          ..write('durum: $durum, ')
          ..write('notlar: $notlar, ')
          ..write('tarih: $tarih, ')
          ..write('durumTarihi: $durumTarihi, ')
          ..write('hatirlatmaTarihi: $hatirlatmaTarihi, ')
          ..write('hatirlatmaGonderildi: $hatirlatmaGonderildi')
          ..write(')'))
        .toString();
  }
}

class $KariyerCevaplariTable extends KariyerCevaplari
    with TableInfo<$KariyerCevaplariTable, Cevap> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KariyerCevaplariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _basvuruIdMeta = const VerificationMeta(
    'basvuruId',
  );
  @override
  late final GeneratedColumn<int> basvuruId = GeneratedColumn<int>(
    'basvuru_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kimdenMeta = const VerificationMeta('kimden');
  @override
  late final GeneratedColumn<String> kimden = GeneratedColumn<String>(
    'kimden',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kimdenAdiMeta = const VerificationMeta(
    'kimdenAdi',
  );
  @override
  late final GeneratedColumn<String> kimdenAdi = GeneratedColumn<String>(
    'kimden_adi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tarihMeta = const VerificationMeta('tarih');
  @override
  late final GeneratedColumn<DateTime> tarih = GeneratedColumn<DateTime>(
    'tarih',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mesajKimligiMeta = const VerificationMeta(
    'mesajKimligi',
  );
  @override
  late final GeneratedColumn<String> mesajKimligi = GeneratedColumn<String>(
    'mesaj_kimligi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _eslesmeMeta = const VerificationMeta(
    'eslesme',
  );
  @override
  late final GeneratedColumn<String> eslesme = GeneratedColumn<String>(
    'eslesme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gorulduMeta = const VerificationMeta(
    'goruldu',
  );
  @override
  late final GeneratedColumn<bool> goruldu = GeneratedColumn<bool>(
    'goruldu',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("goruldu" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _durumuDegistirdiMeta = const VerificationMeta(
    'durumuDegistirdi',
  );
  @override
  late final GeneratedColumn<bool> durumuDegistirdi = GeneratedColumn<bool>(
    'durumu_degistirdi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("durumu_degistirdi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _bulunmaMeta = const VerificationMeta(
    'bulunma',
  );
  @override
  late final GeneratedColumn<DateTime> bulunma = GeneratedColumn<DateTime>(
    'bulunma',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    basvuruId,
    kimden,
    kimdenAdi,
    konu,
    tarih,
    mesajKimligi,
    eslesme,
    goruldu,
    durumuDegistirdi,
    bulunma,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kariyer_cevap';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cevap> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('basvuru_id')) {
      context.handle(
        _basvuruIdMeta,
        basvuruId.isAcceptableOrUnknown(data['basvuru_id']!, _basvuruIdMeta),
      );
    } else if (isInserting) {
      context.missing(_basvuruIdMeta);
    }
    if (data.containsKey('kimden')) {
      context.handle(
        _kimdenMeta,
        kimden.isAcceptableOrUnknown(data['kimden']!, _kimdenMeta),
      );
    } else if (isInserting) {
      context.missing(_kimdenMeta);
    }
    if (data.containsKey('kimden_adi')) {
      context.handle(
        _kimdenAdiMeta,
        kimdenAdi.isAcceptableOrUnknown(data['kimden_adi']!, _kimdenAdiMeta),
      );
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    }
    if (data.containsKey('tarih')) {
      context.handle(
        _tarihMeta,
        tarih.isAcceptableOrUnknown(data['tarih']!, _tarihMeta),
      );
    } else if (isInserting) {
      context.missing(_tarihMeta);
    }
    if (data.containsKey('mesaj_kimligi')) {
      context.handle(
        _mesajKimligiMeta,
        mesajKimligi.isAcceptableOrUnknown(
          data['mesaj_kimligi']!,
          _mesajKimligiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mesajKimligiMeta);
    }
    if (data.containsKey('eslesme')) {
      context.handle(
        _eslesmeMeta,
        eslesme.isAcceptableOrUnknown(data['eslesme']!, _eslesmeMeta),
      );
    } else if (isInserting) {
      context.missing(_eslesmeMeta);
    }
    if (data.containsKey('goruldu')) {
      context.handle(
        _gorulduMeta,
        goruldu.isAcceptableOrUnknown(data['goruldu']!, _gorulduMeta),
      );
    }
    if (data.containsKey('durumu_degistirdi')) {
      context.handle(
        _durumuDegistirdiMeta,
        durumuDegistirdi.isAcceptableOrUnknown(
          data['durumu_degistirdi']!,
          _durumuDegistirdiMeta,
        ),
      );
    }
    if (data.containsKey('bulunma')) {
      context.handle(
        _bulunmaMeta,
        bulunma.isAcceptableOrUnknown(data['bulunma']!, _bulunmaMeta),
      );
    } else if (isInserting) {
      context.missing(_bulunmaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cevap map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cevap(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      basvuruId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}basvuru_id'],
      )!,
      kimden: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimden'],
      )!,
      kimdenAdi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kimden_adi'],
      )!,
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      )!,
      tarih: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tarih'],
      )!,
      mesajKimligi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mesaj_kimligi'],
      )!,
      eslesme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eslesme'],
      )!,
      goruldu: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}goruldu'],
      )!,
      durumuDegistirdi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}durumu_degistirdi'],
      )!,
      bulunma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bulunma'],
      )!,
    );
  }

  @override
  $KariyerCevaplariTable createAlias(String alias) {
    return $KariyerCevaplariTable(attachedDatabase, alias);
  }
}

class Cevap extends DataClass implements Insertable<Cevap> {
  final int id;
  final int basvuruId;
  final String kimden;
  final String kimdenAdi;
  final String konu;
  final DateTime tarih;

  /// Mailin Message-ID'si (yoksa gelen kutusundaki kimliği); aynı mail iki kez kaydedilmez.
  final String mesajKimligi;

  /// [CevapEslesmesi] adı: neden bu başvuruya bağlandığı.
  final String eslesme;

  /// Proje sahibi gördü mü (Başvurularım'da açtı mı).
  final bool goruldu;

  /// Başvurunun durumunu bu cevap mı "cevap geldi" yaptı (yanlış eşleşme silinince geri alınır).
  final bool durumuDegistirdi;
  final DateTime bulunma;
  const Cevap({
    required this.id,
    required this.basvuruId,
    required this.kimden,
    required this.kimdenAdi,
    required this.konu,
    required this.tarih,
    required this.mesajKimligi,
    required this.eslesme,
    required this.goruldu,
    required this.durumuDegistirdi,
    required this.bulunma,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['basvuru_id'] = Variable<int>(basvuruId);
    map['kimden'] = Variable<String>(kimden);
    map['kimden_adi'] = Variable<String>(kimdenAdi);
    map['konu'] = Variable<String>(konu);
    map['tarih'] = Variable<DateTime>(tarih);
    map['mesaj_kimligi'] = Variable<String>(mesajKimligi);
    map['eslesme'] = Variable<String>(eslesme);
    map['goruldu'] = Variable<bool>(goruldu);
    map['durumu_degistirdi'] = Variable<bool>(durumuDegistirdi);
    map['bulunma'] = Variable<DateTime>(bulunma);
    return map;
  }

  KariyerCevaplariCompanion toCompanion(bool nullToAbsent) {
    return KariyerCevaplariCompanion(
      id: Value(id),
      basvuruId: Value(basvuruId),
      kimden: Value(kimden),
      kimdenAdi: Value(kimdenAdi),
      konu: Value(konu),
      tarih: Value(tarih),
      mesajKimligi: Value(mesajKimligi),
      eslesme: Value(eslesme),
      goruldu: Value(goruldu),
      durumuDegistirdi: Value(durumuDegistirdi),
      bulunma: Value(bulunma),
    );
  }

  factory Cevap.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cevap(
      id: serializer.fromJson<int>(json['id']),
      basvuruId: serializer.fromJson<int>(json['basvuruId']),
      kimden: serializer.fromJson<String>(json['kimden']),
      kimdenAdi: serializer.fromJson<String>(json['kimdenAdi']),
      konu: serializer.fromJson<String>(json['konu']),
      tarih: serializer.fromJson<DateTime>(json['tarih']),
      mesajKimligi: serializer.fromJson<String>(json['mesajKimligi']),
      eslesme: serializer.fromJson<String>(json['eslesme']),
      goruldu: serializer.fromJson<bool>(json['goruldu']),
      durumuDegistirdi: serializer.fromJson<bool>(json['durumuDegistirdi']),
      bulunma: serializer.fromJson<DateTime>(json['bulunma']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'basvuruId': serializer.toJson<int>(basvuruId),
      'kimden': serializer.toJson<String>(kimden),
      'kimdenAdi': serializer.toJson<String>(kimdenAdi),
      'konu': serializer.toJson<String>(konu),
      'tarih': serializer.toJson<DateTime>(tarih),
      'mesajKimligi': serializer.toJson<String>(mesajKimligi),
      'eslesme': serializer.toJson<String>(eslesme),
      'goruldu': serializer.toJson<bool>(goruldu),
      'durumuDegistirdi': serializer.toJson<bool>(durumuDegistirdi),
      'bulunma': serializer.toJson<DateTime>(bulunma),
    };
  }

  Cevap copyWith({
    int? id,
    int? basvuruId,
    String? kimden,
    String? kimdenAdi,
    String? konu,
    DateTime? tarih,
    String? mesajKimligi,
    String? eslesme,
    bool? goruldu,
    bool? durumuDegistirdi,
    DateTime? bulunma,
  }) => Cevap(
    id: id ?? this.id,
    basvuruId: basvuruId ?? this.basvuruId,
    kimden: kimden ?? this.kimden,
    kimdenAdi: kimdenAdi ?? this.kimdenAdi,
    konu: konu ?? this.konu,
    tarih: tarih ?? this.tarih,
    mesajKimligi: mesajKimligi ?? this.mesajKimligi,
    eslesme: eslesme ?? this.eslesme,
    goruldu: goruldu ?? this.goruldu,
    durumuDegistirdi: durumuDegistirdi ?? this.durumuDegistirdi,
    bulunma: bulunma ?? this.bulunma,
  );
  Cevap copyWithCompanion(KariyerCevaplariCompanion data) {
    return Cevap(
      id: data.id.present ? data.id.value : this.id,
      basvuruId: data.basvuruId.present ? data.basvuruId.value : this.basvuruId,
      kimden: data.kimden.present ? data.kimden.value : this.kimden,
      kimdenAdi: data.kimdenAdi.present ? data.kimdenAdi.value : this.kimdenAdi,
      konu: data.konu.present ? data.konu.value : this.konu,
      tarih: data.tarih.present ? data.tarih.value : this.tarih,
      mesajKimligi: data.mesajKimligi.present
          ? data.mesajKimligi.value
          : this.mesajKimligi,
      eslesme: data.eslesme.present ? data.eslesme.value : this.eslesme,
      goruldu: data.goruldu.present ? data.goruldu.value : this.goruldu,
      durumuDegistirdi: data.durumuDegistirdi.present
          ? data.durumuDegistirdi.value
          : this.durumuDegistirdi,
      bulunma: data.bulunma.present ? data.bulunma.value : this.bulunma,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cevap(')
          ..write('id: $id, ')
          ..write('basvuruId: $basvuruId, ')
          ..write('kimden: $kimden, ')
          ..write('kimdenAdi: $kimdenAdi, ')
          ..write('konu: $konu, ')
          ..write('tarih: $tarih, ')
          ..write('mesajKimligi: $mesajKimligi, ')
          ..write('eslesme: $eslesme, ')
          ..write('goruldu: $goruldu, ')
          ..write('durumuDegistirdi: $durumuDegistirdi, ')
          ..write('bulunma: $bulunma')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    basvuruId,
    kimden,
    kimdenAdi,
    konu,
    tarih,
    mesajKimligi,
    eslesme,
    goruldu,
    durumuDegistirdi,
    bulunma,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cevap &&
          other.id == this.id &&
          other.basvuruId == this.basvuruId &&
          other.kimden == this.kimden &&
          other.kimdenAdi == this.kimdenAdi &&
          other.konu == this.konu &&
          other.tarih == this.tarih &&
          other.mesajKimligi == this.mesajKimligi &&
          other.eslesme == this.eslesme &&
          other.goruldu == this.goruldu &&
          other.durumuDegistirdi == this.durumuDegistirdi &&
          other.bulunma == this.bulunma);
}

class KariyerCevaplariCompanion extends UpdateCompanion<Cevap> {
  final Value<int> id;
  final Value<int> basvuruId;
  final Value<String> kimden;
  final Value<String> kimdenAdi;
  final Value<String> konu;
  final Value<DateTime> tarih;
  final Value<String> mesajKimligi;
  final Value<String> eslesme;
  final Value<bool> goruldu;
  final Value<bool> durumuDegistirdi;
  final Value<DateTime> bulunma;
  const KariyerCevaplariCompanion({
    this.id = const Value.absent(),
    this.basvuruId = const Value.absent(),
    this.kimden = const Value.absent(),
    this.kimdenAdi = const Value.absent(),
    this.konu = const Value.absent(),
    this.tarih = const Value.absent(),
    this.mesajKimligi = const Value.absent(),
    this.eslesme = const Value.absent(),
    this.goruldu = const Value.absent(),
    this.durumuDegistirdi = const Value.absent(),
    this.bulunma = const Value.absent(),
  });
  KariyerCevaplariCompanion.insert({
    this.id = const Value.absent(),
    required int basvuruId,
    required String kimden,
    this.kimdenAdi = const Value.absent(),
    this.konu = const Value.absent(),
    required DateTime tarih,
    required String mesajKimligi,
    required String eslesme,
    this.goruldu = const Value.absent(),
    this.durumuDegistirdi = const Value.absent(),
    required DateTime bulunma,
  }) : basvuruId = Value(basvuruId),
       kimden = Value(kimden),
       tarih = Value(tarih),
       mesajKimligi = Value(mesajKimligi),
       eslesme = Value(eslesme),
       bulunma = Value(bulunma);
  static Insertable<Cevap> custom({
    Expression<int>? id,
    Expression<int>? basvuruId,
    Expression<String>? kimden,
    Expression<String>? kimdenAdi,
    Expression<String>? konu,
    Expression<DateTime>? tarih,
    Expression<String>? mesajKimligi,
    Expression<String>? eslesme,
    Expression<bool>? goruldu,
    Expression<bool>? durumuDegistirdi,
    Expression<DateTime>? bulunma,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (basvuruId != null) 'basvuru_id': basvuruId,
      if (kimden != null) 'kimden': kimden,
      if (kimdenAdi != null) 'kimden_adi': kimdenAdi,
      if (konu != null) 'konu': konu,
      if (tarih != null) 'tarih': tarih,
      if (mesajKimligi != null) 'mesaj_kimligi': mesajKimligi,
      if (eslesme != null) 'eslesme': eslesme,
      if (goruldu != null) 'goruldu': goruldu,
      if (durumuDegistirdi != null) 'durumu_degistirdi': durumuDegistirdi,
      if (bulunma != null) 'bulunma': bulunma,
    });
  }

  KariyerCevaplariCompanion copyWith({
    Value<int>? id,
    Value<int>? basvuruId,
    Value<String>? kimden,
    Value<String>? kimdenAdi,
    Value<String>? konu,
    Value<DateTime>? tarih,
    Value<String>? mesajKimligi,
    Value<String>? eslesme,
    Value<bool>? goruldu,
    Value<bool>? durumuDegistirdi,
    Value<DateTime>? bulunma,
  }) {
    return KariyerCevaplariCompanion(
      id: id ?? this.id,
      basvuruId: basvuruId ?? this.basvuruId,
      kimden: kimden ?? this.kimden,
      kimdenAdi: kimdenAdi ?? this.kimdenAdi,
      konu: konu ?? this.konu,
      tarih: tarih ?? this.tarih,
      mesajKimligi: mesajKimligi ?? this.mesajKimligi,
      eslesme: eslesme ?? this.eslesme,
      goruldu: goruldu ?? this.goruldu,
      durumuDegistirdi: durumuDegistirdi ?? this.durumuDegistirdi,
      bulunma: bulunma ?? this.bulunma,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (basvuruId.present) {
      map['basvuru_id'] = Variable<int>(basvuruId.value);
    }
    if (kimden.present) {
      map['kimden'] = Variable<String>(kimden.value);
    }
    if (kimdenAdi.present) {
      map['kimden_adi'] = Variable<String>(kimdenAdi.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (tarih.present) {
      map['tarih'] = Variable<DateTime>(tarih.value);
    }
    if (mesajKimligi.present) {
      map['mesaj_kimligi'] = Variable<String>(mesajKimligi.value);
    }
    if (eslesme.present) {
      map['eslesme'] = Variable<String>(eslesme.value);
    }
    if (goruldu.present) {
      map['goruldu'] = Variable<bool>(goruldu.value);
    }
    if (durumuDegistirdi.present) {
      map['durumu_degistirdi'] = Variable<bool>(durumuDegistirdi.value);
    }
    if (bulunma.present) {
      map['bulunma'] = Variable<DateTime>(bulunma.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KariyerCevaplariCompanion(')
          ..write('id: $id, ')
          ..write('basvuruId: $basvuruId, ')
          ..write('kimden: $kimden, ')
          ..write('kimdenAdi: $kimdenAdi, ')
          ..write('konu: $konu, ')
          ..write('tarih: $tarih, ')
          ..write('mesajKimligi: $mesajKimligi, ')
          ..write('eslesme: $eslesme, ')
          ..write('goruldu: $goruldu, ')
          ..write('durumuDegistirdi: $durumuDegistirdi, ')
          ..write('bulunma: $bulunma')
          ..write(')'))
        .toString();
  }
}

class $GorevListeleriTable extends GorevListeleri
    with TableInfo<$GorevListeleriTable, GorevListesi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevListeleriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renkMeta = const VerificationMeta('renk');
  @override
  late final GeneratedColumn<int> renk = GeneratedColumn<int>(
    'renk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _simgeMeta = const VerificationMeta('simge');
  @override
  late final GeneratedColumn<String> simge = GeneratedColumn<String>(
    'simge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('liste'),
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _olusturmaMeta = const VerificationMeta(
    'olusturma',
  );
  @override
  late final GeneratedColumn<DateTime> olusturma = GeneratedColumn<DateTime>(
    'olusturma',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ad, renk, simge, sira, olusturma];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorev_liste';
  @override
  VerificationContext validateIntegrity(
    Insertable<GorevListesi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('renk')) {
      context.handle(
        _renkMeta,
        renk.isAcceptableOrUnknown(data['renk']!, _renkMeta),
      );
    }
    if (data.containsKey('simge')) {
      context.handle(
        _simgeMeta,
        simge.isAcceptableOrUnknown(data['simge']!, _simgeMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    if (data.containsKey('olusturma')) {
      context.handle(
        _olusturmaMeta,
        olusturma.isAcceptableOrUnknown(data['olusturma']!, _olusturmaMeta),
      );
    } else if (isInserting) {
      context.missing(_olusturmaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GorevListesi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GorevListesi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      renk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}renk'],
      )!,
      simge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}simge'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
      olusturma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}olusturma'],
      )!,
    );
  }

  @override
  $GorevListeleriTable createAlias(String alias) {
    return $GorevListeleriTable(attachedDatabase, alias);
  }
}

class GorevListesi extends DataClass implements Insertable<GorevListesi> {
  final int id;
  final String ad;

  /// `Renk.listeRenkleri` içindeki sıra.
  final int renk;

  /// `listeSimgeleri` içindeki ad.
  final String simge;
  final int sira;
  final DateTime olusturma;
  const GorevListesi({
    required this.id,
    required this.ad,
    required this.renk,
    required this.simge,
    required this.sira,
    required this.olusturma,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ad'] = Variable<String>(ad);
    map['renk'] = Variable<int>(renk);
    map['simge'] = Variable<String>(simge);
    map['sira'] = Variable<int>(sira);
    map['olusturma'] = Variable<DateTime>(olusturma);
    return map;
  }

  GorevListeleriCompanion toCompanion(bool nullToAbsent) {
    return GorevListeleriCompanion(
      id: Value(id),
      ad: Value(ad),
      renk: Value(renk),
      simge: Value(simge),
      sira: Value(sira),
      olusturma: Value(olusturma),
    );
  }

  factory GorevListesi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GorevListesi(
      id: serializer.fromJson<int>(json['id']),
      ad: serializer.fromJson<String>(json['ad']),
      renk: serializer.fromJson<int>(json['renk']),
      simge: serializer.fromJson<String>(json['simge']),
      sira: serializer.fromJson<int>(json['sira']),
      olusturma: serializer.fromJson<DateTime>(json['olusturma']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ad': serializer.toJson<String>(ad),
      'renk': serializer.toJson<int>(renk),
      'simge': serializer.toJson<String>(simge),
      'sira': serializer.toJson<int>(sira),
      'olusturma': serializer.toJson<DateTime>(olusturma),
    };
  }

  GorevListesi copyWith({
    int? id,
    String? ad,
    int? renk,
    String? simge,
    int? sira,
    DateTime? olusturma,
  }) => GorevListesi(
    id: id ?? this.id,
    ad: ad ?? this.ad,
    renk: renk ?? this.renk,
    simge: simge ?? this.simge,
    sira: sira ?? this.sira,
    olusturma: olusturma ?? this.olusturma,
  );
  GorevListesi copyWithCompanion(GorevListeleriCompanion data) {
    return GorevListesi(
      id: data.id.present ? data.id.value : this.id,
      ad: data.ad.present ? data.ad.value : this.ad,
      renk: data.renk.present ? data.renk.value : this.renk,
      simge: data.simge.present ? data.simge.value : this.simge,
      sira: data.sira.present ? data.sira.value : this.sira,
      olusturma: data.olusturma.present ? data.olusturma.value : this.olusturma,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GorevListesi(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('simge: $simge, ')
          ..write('sira: $sira, ')
          ..write('olusturma: $olusturma')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ad, renk, simge, sira, olusturma);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GorevListesi &&
          other.id == this.id &&
          other.ad == this.ad &&
          other.renk == this.renk &&
          other.simge == this.simge &&
          other.sira == this.sira &&
          other.olusturma == this.olusturma);
}

class GorevListeleriCompanion extends UpdateCompanion<GorevListesi> {
  final Value<int> id;
  final Value<String> ad;
  final Value<int> renk;
  final Value<String> simge;
  final Value<int> sira;
  final Value<DateTime> olusturma;
  const GorevListeleriCompanion({
    this.id = const Value.absent(),
    this.ad = const Value.absent(),
    this.renk = const Value.absent(),
    this.simge = const Value.absent(),
    this.sira = const Value.absent(),
    this.olusturma = const Value.absent(),
  });
  GorevListeleriCompanion.insert({
    this.id = const Value.absent(),
    required String ad,
    this.renk = const Value.absent(),
    this.simge = const Value.absent(),
    this.sira = const Value.absent(),
    required DateTime olusturma,
  }) : ad = Value(ad),
       olusturma = Value(olusturma);
  static Insertable<GorevListesi> custom({
    Expression<int>? id,
    Expression<String>? ad,
    Expression<int>? renk,
    Expression<String>? simge,
    Expression<int>? sira,
    Expression<DateTime>? olusturma,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ad != null) 'ad': ad,
      if (renk != null) 'renk': renk,
      if (simge != null) 'simge': simge,
      if (sira != null) 'sira': sira,
      if (olusturma != null) 'olusturma': olusturma,
    });
  }

  GorevListeleriCompanion copyWith({
    Value<int>? id,
    Value<String>? ad,
    Value<int>? renk,
    Value<String>? simge,
    Value<int>? sira,
    Value<DateTime>? olusturma,
  }) {
    return GorevListeleriCompanion(
      id: id ?? this.id,
      ad: ad ?? this.ad,
      renk: renk ?? this.renk,
      simge: simge ?? this.simge,
      sira: sira ?? this.sira,
      olusturma: olusturma ?? this.olusturma,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (renk.present) {
      map['renk'] = Variable<int>(renk.value);
    }
    if (simge.present) {
      map['simge'] = Variable<String>(simge.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    if (olusturma.present) {
      map['olusturma'] = Variable<DateTime>(olusturma.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevListeleriCompanion(')
          ..write('id: $id, ')
          ..write('ad: $ad, ')
          ..write('renk: $renk, ')
          ..write('simge: $simge, ')
          ..write('sira: $sira, ')
          ..write('olusturma: $olusturma')
          ..write(')'))
        .toString();
  }
}

class $GorevlerTable extends Gorevler with TableInfo<$GorevlerTable, Gorev> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _listeIdMeta = const VerificationMeta(
    'listeId',
  );
  @override
  late final GeneratedColumn<int> listeId = GeneratedColumn<int>(
    'liste_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baslikMeta = const VerificationMeta('baslik');
  @override
  late final GeneratedColumn<String> baslik = GeneratedColumn<String>(
    'baslik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notlarMeta = const VerificationMeta('notlar');
  @override
  late final GeneratedColumn<String> notlar = GeneratedColumn<String>(
    'notlar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _oncelikMeta = const VerificationMeta(
    'oncelik',
  );
  @override
  late final GeneratedColumn<int> oncelik = GeneratedColumn<int>(
    'oncelik',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sonTarihMeta = const VerificationMeta(
    'sonTarih',
  );
  @override
  late final GeneratedColumn<DateTime> sonTarih = GeneratedColumn<DateTime>(
    'son_tarih',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saatVarMeta = const VerificationMeta(
    'saatVar',
  );
  @override
  late final GeneratedColumn<bool> saatVar = GeneratedColumn<bool>(
    'saat_var',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("saat_var" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hatirlatmaMeta = const VerificationMeta(
    'hatirlatma',
  );
  @override
  late final GeneratedColumn<DateTime> hatirlatma = GeneratedColumn<DateTime>(
    'hatirlatma',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hatirlatildiMeta = const VerificationMeta(
    'hatirlatildi',
  );
  @override
  late final GeneratedColumn<bool> hatirlatildi = GeneratedColumn<bool>(
    'hatirlatildi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hatirlatildi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tekrarMeta = const VerificationMeta('tekrar');
  @override
  late final GeneratedColumn<String> tekrar = GeneratedColumn<String>(
    'tekrar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> etiketler =
      GeneratedColumn<String>(
        'etiketler',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($GorevlerTable.$converteretiketler);
  static const VerificationMeta _bugunTarihiMeta = const VerificationMeta(
    'bugunTarihi',
  );
  @override
  late final GeneratedColumn<DateTime> bugunTarihi = GeneratedColumn<DateTime>(
    'bugun_tarihi',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tamamlandiMeta = const VerificationMeta(
    'tamamlandi',
  );
  @override
  late final GeneratedColumn<bool> tamamlandi = GeneratedColumn<bool>(
    'tamamlandi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tamamlandi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tamamlanmaMeta = const VerificationMeta(
    'tamamlanma',
  );
  @override
  late final GeneratedColumn<DateTime> tamamlanma = GeneratedColumn<DateTime>(
    'tamamlanma',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oncekiIdMeta = const VerificationMeta(
    'oncekiId',
  );
  @override
  late final GeneratedColumn<int> oncekiId = GeneratedColumn<int>(
    'onceki_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _olusturmaMeta = const VerificationMeta(
    'olusturma',
  );
  @override
  late final GeneratedColumn<DateTime> olusturma = GeneratedColumn<DateTime>(
    'olusturma',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellemeMeta = const VerificationMeta(
    'guncelleme',
  );
  @override
  late final GeneratedColumn<DateTime> guncelleme = GeneratedColumn<DateTime>(
    'guncelleme',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    listeId,
    baslik,
    notlar,
    oncelik,
    sonTarih,
    saatVar,
    hatirlatma,
    hatirlatildi,
    tekrar,
    etiketler,
    bugunTarihi,
    tamamlandi,
    tamamlanma,
    oncekiId,
    olusturma,
    guncelleme,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorev';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gorev> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('liste_id')) {
      context.handle(
        _listeIdMeta,
        listeId.isAcceptableOrUnknown(data['liste_id']!, _listeIdMeta),
      );
    }
    if (data.containsKey('baslik')) {
      context.handle(
        _baslikMeta,
        baslik.isAcceptableOrUnknown(data['baslik']!, _baslikMeta),
      );
    } else if (isInserting) {
      context.missing(_baslikMeta);
    }
    if (data.containsKey('notlar')) {
      context.handle(
        _notlarMeta,
        notlar.isAcceptableOrUnknown(data['notlar']!, _notlarMeta),
      );
    }
    if (data.containsKey('oncelik')) {
      context.handle(
        _oncelikMeta,
        oncelik.isAcceptableOrUnknown(data['oncelik']!, _oncelikMeta),
      );
    }
    if (data.containsKey('son_tarih')) {
      context.handle(
        _sonTarihMeta,
        sonTarih.isAcceptableOrUnknown(data['son_tarih']!, _sonTarihMeta),
      );
    }
    if (data.containsKey('saat_var')) {
      context.handle(
        _saatVarMeta,
        saatVar.isAcceptableOrUnknown(data['saat_var']!, _saatVarMeta),
      );
    }
    if (data.containsKey('hatirlatma')) {
      context.handle(
        _hatirlatmaMeta,
        hatirlatma.isAcceptableOrUnknown(data['hatirlatma']!, _hatirlatmaMeta),
      );
    }
    if (data.containsKey('hatirlatildi')) {
      context.handle(
        _hatirlatildiMeta,
        hatirlatildi.isAcceptableOrUnknown(
          data['hatirlatildi']!,
          _hatirlatildiMeta,
        ),
      );
    }
    if (data.containsKey('tekrar')) {
      context.handle(
        _tekrarMeta,
        tekrar.isAcceptableOrUnknown(data['tekrar']!, _tekrarMeta),
      );
    }
    if (data.containsKey('bugun_tarihi')) {
      context.handle(
        _bugunTarihiMeta,
        bugunTarihi.isAcceptableOrUnknown(
          data['bugun_tarihi']!,
          _bugunTarihiMeta,
        ),
      );
    }
    if (data.containsKey('tamamlandi')) {
      context.handle(
        _tamamlandiMeta,
        tamamlandi.isAcceptableOrUnknown(data['tamamlandi']!, _tamamlandiMeta),
      );
    }
    if (data.containsKey('tamamlanma')) {
      context.handle(
        _tamamlanmaMeta,
        tamamlanma.isAcceptableOrUnknown(data['tamamlanma']!, _tamamlanmaMeta),
      );
    }
    if (data.containsKey('onceki_id')) {
      context.handle(
        _oncekiIdMeta,
        oncekiId.isAcceptableOrUnknown(data['onceki_id']!, _oncekiIdMeta),
      );
    }
    if (data.containsKey('olusturma')) {
      context.handle(
        _olusturmaMeta,
        olusturma.isAcceptableOrUnknown(data['olusturma']!, _olusturmaMeta),
      );
    } else if (isInserting) {
      context.missing(_olusturmaMeta);
    }
    if (data.containsKey('guncelleme')) {
      context.handle(
        _guncellemeMeta,
        guncelleme.isAcceptableOrUnknown(data['guncelleme']!, _guncellemeMeta),
      );
    } else if (isInserting) {
      context.missing(_guncellemeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gorev map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gorev(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      listeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}liste_id'],
      ),
      baslik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baslik'],
      )!,
      notlar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notlar'],
      )!,
      oncelik: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}oncelik'],
      )!,
      sonTarih: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}son_tarih'],
      ),
      saatVar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}saat_var'],
      )!,
      hatirlatma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}hatirlatma'],
      ),
      hatirlatildi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hatirlatildi'],
      )!,
      tekrar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tekrar'],
      )!,
      etiketler: $GorevlerTable.$converteretiketler.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}etiketler'],
        )!,
      ),
      bugunTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bugun_tarihi'],
      ),
      tamamlandi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tamamlandi'],
      )!,
      tamamlanma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tamamlanma'],
      ),
      oncekiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}onceki_id'],
      ),
      olusturma: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}olusturma'],
      )!,
      guncelleme: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncelleme'],
      )!,
    );
  }

  @override
  $GorevlerTable createAlias(String alias) {
    return $GorevlerTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converteretiketler =
      const MetinListesi();
}

class Gorev extends DataClass implements Insertable<Gorev> {
  final int id;

  /// Boşsa "Gelen kutusu".
  final int? listeId;
  final String baslik;
  final String notlar;

  /// [Oncelik] değeri: 0 yok, 1 düşük, 2 orta, 3 yüksek.
  final int oncelik;

  /// Son tarih; [saatVar] değilse yalnızca günü anlamlıdır (saat 00.00 yazılır).
  final DateTime? sonTarih;
  final bool saatVar;
  final DateTime? hatirlatma;

  /// Hatırlatma kartı kapatıldı ya da görev tamamlandı.
  final bool hatirlatildi;

  /// [Tekrar] kodu; boşsa tekrarlamaz.
  final String tekrar;
  final List<String> etiketler;

  /// "Bugün'e ekle" denen gün; ertesi gün kendiliğinden düşer.
  final DateTime? bugunTarihi;
  final bool tamamlandi;
  final DateTime? tamamlanma;

  /// Tekrarlayan görev tamamlanınca oluşturulan sonraki görevde, tamamlanan görevin kimliği
  /// (tamamlama geri alınırsa sonraki görev silinir).
  final int? oncekiId;
  final DateTime olusturma;
  final DateTime guncelleme;
  const Gorev({
    required this.id,
    this.listeId,
    required this.baslik,
    required this.notlar,
    required this.oncelik,
    this.sonTarih,
    required this.saatVar,
    this.hatirlatma,
    required this.hatirlatildi,
    required this.tekrar,
    required this.etiketler,
    this.bugunTarihi,
    required this.tamamlandi,
    this.tamamlanma,
    this.oncekiId,
    required this.olusturma,
    required this.guncelleme,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || listeId != null) {
      map['liste_id'] = Variable<int>(listeId);
    }
    map['baslik'] = Variable<String>(baslik);
    map['notlar'] = Variable<String>(notlar);
    map['oncelik'] = Variable<int>(oncelik);
    if (!nullToAbsent || sonTarih != null) {
      map['son_tarih'] = Variable<DateTime>(sonTarih);
    }
    map['saat_var'] = Variable<bool>(saatVar);
    if (!nullToAbsent || hatirlatma != null) {
      map['hatirlatma'] = Variable<DateTime>(hatirlatma);
    }
    map['hatirlatildi'] = Variable<bool>(hatirlatildi);
    map['tekrar'] = Variable<String>(tekrar);
    {
      map['etiketler'] = Variable<String>(
        $GorevlerTable.$converteretiketler.toSql(etiketler),
      );
    }
    if (!nullToAbsent || bugunTarihi != null) {
      map['bugun_tarihi'] = Variable<DateTime>(bugunTarihi);
    }
    map['tamamlandi'] = Variable<bool>(tamamlandi);
    if (!nullToAbsent || tamamlanma != null) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma);
    }
    if (!nullToAbsent || oncekiId != null) {
      map['onceki_id'] = Variable<int>(oncekiId);
    }
    map['olusturma'] = Variable<DateTime>(olusturma);
    map['guncelleme'] = Variable<DateTime>(guncelleme);
    return map;
  }

  GorevlerCompanion toCompanion(bool nullToAbsent) {
    return GorevlerCompanion(
      id: Value(id),
      listeId: listeId == null && nullToAbsent
          ? const Value.absent()
          : Value(listeId),
      baslik: Value(baslik),
      notlar: Value(notlar),
      oncelik: Value(oncelik),
      sonTarih: sonTarih == null && nullToAbsent
          ? const Value.absent()
          : Value(sonTarih),
      saatVar: Value(saatVar),
      hatirlatma: hatirlatma == null && nullToAbsent
          ? const Value.absent()
          : Value(hatirlatma),
      hatirlatildi: Value(hatirlatildi),
      tekrar: Value(tekrar),
      etiketler: Value(etiketler),
      bugunTarihi: bugunTarihi == null && nullToAbsent
          ? const Value.absent()
          : Value(bugunTarihi),
      tamamlandi: Value(tamamlandi),
      tamamlanma: tamamlanma == null && nullToAbsent
          ? const Value.absent()
          : Value(tamamlanma),
      oncekiId: oncekiId == null && nullToAbsent
          ? const Value.absent()
          : Value(oncekiId),
      olusturma: Value(olusturma),
      guncelleme: Value(guncelleme),
    );
  }

  factory Gorev.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gorev(
      id: serializer.fromJson<int>(json['id']),
      listeId: serializer.fromJson<int?>(json['listeId']),
      baslik: serializer.fromJson<String>(json['baslik']),
      notlar: serializer.fromJson<String>(json['notlar']),
      oncelik: serializer.fromJson<int>(json['oncelik']),
      sonTarih: serializer.fromJson<DateTime?>(json['sonTarih']),
      saatVar: serializer.fromJson<bool>(json['saatVar']),
      hatirlatma: serializer.fromJson<DateTime?>(json['hatirlatma']),
      hatirlatildi: serializer.fromJson<bool>(json['hatirlatildi']),
      tekrar: serializer.fromJson<String>(json['tekrar']),
      etiketler: serializer.fromJson<List<String>>(json['etiketler']),
      bugunTarihi: serializer.fromJson<DateTime?>(json['bugunTarihi']),
      tamamlandi: serializer.fromJson<bool>(json['tamamlandi']),
      tamamlanma: serializer.fromJson<DateTime?>(json['tamamlanma']),
      oncekiId: serializer.fromJson<int?>(json['oncekiId']),
      olusturma: serializer.fromJson<DateTime>(json['olusturma']),
      guncelleme: serializer.fromJson<DateTime>(json['guncelleme']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'listeId': serializer.toJson<int?>(listeId),
      'baslik': serializer.toJson<String>(baslik),
      'notlar': serializer.toJson<String>(notlar),
      'oncelik': serializer.toJson<int>(oncelik),
      'sonTarih': serializer.toJson<DateTime?>(sonTarih),
      'saatVar': serializer.toJson<bool>(saatVar),
      'hatirlatma': serializer.toJson<DateTime?>(hatirlatma),
      'hatirlatildi': serializer.toJson<bool>(hatirlatildi),
      'tekrar': serializer.toJson<String>(tekrar),
      'etiketler': serializer.toJson<List<String>>(etiketler),
      'bugunTarihi': serializer.toJson<DateTime?>(bugunTarihi),
      'tamamlandi': serializer.toJson<bool>(tamamlandi),
      'tamamlanma': serializer.toJson<DateTime?>(tamamlanma),
      'oncekiId': serializer.toJson<int?>(oncekiId),
      'olusturma': serializer.toJson<DateTime>(olusturma),
      'guncelleme': serializer.toJson<DateTime>(guncelleme),
    };
  }

  Gorev copyWith({
    int? id,
    Value<int?> listeId = const Value.absent(),
    String? baslik,
    String? notlar,
    int? oncelik,
    Value<DateTime?> sonTarih = const Value.absent(),
    bool? saatVar,
    Value<DateTime?> hatirlatma = const Value.absent(),
    bool? hatirlatildi,
    String? tekrar,
    List<String>? etiketler,
    Value<DateTime?> bugunTarihi = const Value.absent(),
    bool? tamamlandi,
    Value<DateTime?> tamamlanma = const Value.absent(),
    Value<int?> oncekiId = const Value.absent(),
    DateTime? olusturma,
    DateTime? guncelleme,
  }) => Gorev(
    id: id ?? this.id,
    listeId: listeId.present ? listeId.value : this.listeId,
    baslik: baslik ?? this.baslik,
    notlar: notlar ?? this.notlar,
    oncelik: oncelik ?? this.oncelik,
    sonTarih: sonTarih.present ? sonTarih.value : this.sonTarih,
    saatVar: saatVar ?? this.saatVar,
    hatirlatma: hatirlatma.present ? hatirlatma.value : this.hatirlatma,
    hatirlatildi: hatirlatildi ?? this.hatirlatildi,
    tekrar: tekrar ?? this.tekrar,
    etiketler: etiketler ?? this.etiketler,
    bugunTarihi: bugunTarihi.present ? bugunTarihi.value : this.bugunTarihi,
    tamamlandi: tamamlandi ?? this.tamamlandi,
    tamamlanma: tamamlanma.present ? tamamlanma.value : this.tamamlanma,
    oncekiId: oncekiId.present ? oncekiId.value : this.oncekiId,
    olusturma: olusturma ?? this.olusturma,
    guncelleme: guncelleme ?? this.guncelleme,
  );
  Gorev copyWithCompanion(GorevlerCompanion data) {
    return Gorev(
      id: data.id.present ? data.id.value : this.id,
      listeId: data.listeId.present ? data.listeId.value : this.listeId,
      baslik: data.baslik.present ? data.baslik.value : this.baslik,
      notlar: data.notlar.present ? data.notlar.value : this.notlar,
      oncelik: data.oncelik.present ? data.oncelik.value : this.oncelik,
      sonTarih: data.sonTarih.present ? data.sonTarih.value : this.sonTarih,
      saatVar: data.saatVar.present ? data.saatVar.value : this.saatVar,
      hatirlatma: data.hatirlatma.present
          ? data.hatirlatma.value
          : this.hatirlatma,
      hatirlatildi: data.hatirlatildi.present
          ? data.hatirlatildi.value
          : this.hatirlatildi,
      tekrar: data.tekrar.present ? data.tekrar.value : this.tekrar,
      etiketler: data.etiketler.present ? data.etiketler.value : this.etiketler,
      bugunTarihi: data.bugunTarihi.present
          ? data.bugunTarihi.value
          : this.bugunTarihi,
      tamamlandi: data.tamamlandi.present
          ? data.tamamlandi.value
          : this.tamamlandi,
      tamamlanma: data.tamamlanma.present
          ? data.tamamlanma.value
          : this.tamamlanma,
      oncekiId: data.oncekiId.present ? data.oncekiId.value : this.oncekiId,
      olusturma: data.olusturma.present ? data.olusturma.value : this.olusturma,
      guncelleme: data.guncelleme.present
          ? data.guncelleme.value
          : this.guncelleme,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gorev(')
          ..write('id: $id, ')
          ..write('listeId: $listeId, ')
          ..write('baslik: $baslik, ')
          ..write('notlar: $notlar, ')
          ..write('oncelik: $oncelik, ')
          ..write('sonTarih: $sonTarih, ')
          ..write('saatVar: $saatVar, ')
          ..write('hatirlatma: $hatirlatma, ')
          ..write('hatirlatildi: $hatirlatildi, ')
          ..write('tekrar: $tekrar, ')
          ..write('etiketler: $etiketler, ')
          ..write('bugunTarihi: $bugunTarihi, ')
          ..write('tamamlandi: $tamamlandi, ')
          ..write('tamamlanma: $tamamlanma, ')
          ..write('oncekiId: $oncekiId, ')
          ..write('olusturma: $olusturma, ')
          ..write('guncelleme: $guncelleme')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    listeId,
    baslik,
    notlar,
    oncelik,
    sonTarih,
    saatVar,
    hatirlatma,
    hatirlatildi,
    tekrar,
    etiketler,
    bugunTarihi,
    tamamlandi,
    tamamlanma,
    oncekiId,
    olusturma,
    guncelleme,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gorev &&
          other.id == this.id &&
          other.listeId == this.listeId &&
          other.baslik == this.baslik &&
          other.notlar == this.notlar &&
          other.oncelik == this.oncelik &&
          other.sonTarih == this.sonTarih &&
          other.saatVar == this.saatVar &&
          other.hatirlatma == this.hatirlatma &&
          other.hatirlatildi == this.hatirlatildi &&
          other.tekrar == this.tekrar &&
          other.etiketler == this.etiketler &&
          other.bugunTarihi == this.bugunTarihi &&
          other.tamamlandi == this.tamamlandi &&
          other.tamamlanma == this.tamamlanma &&
          other.oncekiId == this.oncekiId &&
          other.olusturma == this.olusturma &&
          other.guncelleme == this.guncelleme);
}

class GorevlerCompanion extends UpdateCompanion<Gorev> {
  final Value<int> id;
  final Value<int?> listeId;
  final Value<String> baslik;
  final Value<String> notlar;
  final Value<int> oncelik;
  final Value<DateTime?> sonTarih;
  final Value<bool> saatVar;
  final Value<DateTime?> hatirlatma;
  final Value<bool> hatirlatildi;
  final Value<String> tekrar;
  final Value<List<String>> etiketler;
  final Value<DateTime?> bugunTarihi;
  final Value<bool> tamamlandi;
  final Value<DateTime?> tamamlanma;
  final Value<int?> oncekiId;
  final Value<DateTime> olusturma;
  final Value<DateTime> guncelleme;
  const GorevlerCompanion({
    this.id = const Value.absent(),
    this.listeId = const Value.absent(),
    this.baslik = const Value.absent(),
    this.notlar = const Value.absent(),
    this.oncelik = const Value.absent(),
    this.sonTarih = const Value.absent(),
    this.saatVar = const Value.absent(),
    this.hatirlatma = const Value.absent(),
    this.hatirlatildi = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.etiketler = const Value.absent(),
    this.bugunTarihi = const Value.absent(),
    this.tamamlandi = const Value.absent(),
    this.tamamlanma = const Value.absent(),
    this.oncekiId = const Value.absent(),
    this.olusturma = const Value.absent(),
    this.guncelleme = const Value.absent(),
  });
  GorevlerCompanion.insert({
    this.id = const Value.absent(),
    this.listeId = const Value.absent(),
    required String baslik,
    this.notlar = const Value.absent(),
    this.oncelik = const Value.absent(),
    this.sonTarih = const Value.absent(),
    this.saatVar = const Value.absent(),
    this.hatirlatma = const Value.absent(),
    this.hatirlatildi = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.etiketler = const Value.absent(),
    this.bugunTarihi = const Value.absent(),
    this.tamamlandi = const Value.absent(),
    this.tamamlanma = const Value.absent(),
    this.oncekiId = const Value.absent(),
    required DateTime olusturma,
    required DateTime guncelleme,
  }) : baslik = Value(baslik),
       olusturma = Value(olusturma),
       guncelleme = Value(guncelleme);
  static Insertable<Gorev> custom({
    Expression<int>? id,
    Expression<int>? listeId,
    Expression<String>? baslik,
    Expression<String>? notlar,
    Expression<int>? oncelik,
    Expression<DateTime>? sonTarih,
    Expression<bool>? saatVar,
    Expression<DateTime>? hatirlatma,
    Expression<bool>? hatirlatildi,
    Expression<String>? tekrar,
    Expression<String>? etiketler,
    Expression<DateTime>? bugunTarihi,
    Expression<bool>? tamamlandi,
    Expression<DateTime>? tamamlanma,
    Expression<int>? oncekiId,
    Expression<DateTime>? olusturma,
    Expression<DateTime>? guncelleme,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (listeId != null) 'liste_id': listeId,
      if (baslik != null) 'baslik': baslik,
      if (notlar != null) 'notlar': notlar,
      if (oncelik != null) 'oncelik': oncelik,
      if (sonTarih != null) 'son_tarih': sonTarih,
      if (saatVar != null) 'saat_var': saatVar,
      if (hatirlatma != null) 'hatirlatma': hatirlatma,
      if (hatirlatildi != null) 'hatirlatildi': hatirlatildi,
      if (tekrar != null) 'tekrar': tekrar,
      if (etiketler != null) 'etiketler': etiketler,
      if (bugunTarihi != null) 'bugun_tarihi': bugunTarihi,
      if (tamamlandi != null) 'tamamlandi': tamamlandi,
      if (tamamlanma != null) 'tamamlanma': tamamlanma,
      if (oncekiId != null) 'onceki_id': oncekiId,
      if (olusturma != null) 'olusturma': olusturma,
      if (guncelleme != null) 'guncelleme': guncelleme,
    });
  }

  GorevlerCompanion copyWith({
    Value<int>? id,
    Value<int?>? listeId,
    Value<String>? baslik,
    Value<String>? notlar,
    Value<int>? oncelik,
    Value<DateTime?>? sonTarih,
    Value<bool>? saatVar,
    Value<DateTime?>? hatirlatma,
    Value<bool>? hatirlatildi,
    Value<String>? tekrar,
    Value<List<String>>? etiketler,
    Value<DateTime?>? bugunTarihi,
    Value<bool>? tamamlandi,
    Value<DateTime?>? tamamlanma,
    Value<int?>? oncekiId,
    Value<DateTime>? olusturma,
    Value<DateTime>? guncelleme,
  }) {
    return GorevlerCompanion(
      id: id ?? this.id,
      listeId: listeId ?? this.listeId,
      baslik: baslik ?? this.baslik,
      notlar: notlar ?? this.notlar,
      oncelik: oncelik ?? this.oncelik,
      sonTarih: sonTarih ?? this.sonTarih,
      saatVar: saatVar ?? this.saatVar,
      hatirlatma: hatirlatma ?? this.hatirlatma,
      hatirlatildi: hatirlatildi ?? this.hatirlatildi,
      tekrar: tekrar ?? this.tekrar,
      etiketler: etiketler ?? this.etiketler,
      bugunTarihi: bugunTarihi ?? this.bugunTarihi,
      tamamlandi: tamamlandi ?? this.tamamlandi,
      tamamlanma: tamamlanma ?? this.tamamlanma,
      oncekiId: oncekiId ?? this.oncekiId,
      olusturma: olusturma ?? this.olusturma,
      guncelleme: guncelleme ?? this.guncelleme,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (listeId.present) {
      map['liste_id'] = Variable<int>(listeId.value);
    }
    if (baslik.present) {
      map['baslik'] = Variable<String>(baslik.value);
    }
    if (notlar.present) {
      map['notlar'] = Variable<String>(notlar.value);
    }
    if (oncelik.present) {
      map['oncelik'] = Variable<int>(oncelik.value);
    }
    if (sonTarih.present) {
      map['son_tarih'] = Variable<DateTime>(sonTarih.value);
    }
    if (saatVar.present) {
      map['saat_var'] = Variable<bool>(saatVar.value);
    }
    if (hatirlatma.present) {
      map['hatirlatma'] = Variable<DateTime>(hatirlatma.value);
    }
    if (hatirlatildi.present) {
      map['hatirlatildi'] = Variable<bool>(hatirlatildi.value);
    }
    if (tekrar.present) {
      map['tekrar'] = Variable<String>(tekrar.value);
    }
    if (etiketler.present) {
      map['etiketler'] = Variable<String>(
        $GorevlerTable.$converteretiketler.toSql(etiketler.value),
      );
    }
    if (bugunTarihi.present) {
      map['bugun_tarihi'] = Variable<DateTime>(bugunTarihi.value);
    }
    if (tamamlandi.present) {
      map['tamamlandi'] = Variable<bool>(tamamlandi.value);
    }
    if (tamamlanma.present) {
      map['tamamlanma'] = Variable<DateTime>(tamamlanma.value);
    }
    if (oncekiId.present) {
      map['onceki_id'] = Variable<int>(oncekiId.value);
    }
    if (olusturma.present) {
      map['olusturma'] = Variable<DateTime>(olusturma.value);
    }
    if (guncelleme.present) {
      map['guncelleme'] = Variable<DateTime>(guncelleme.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevlerCompanion(')
          ..write('id: $id, ')
          ..write('listeId: $listeId, ')
          ..write('baslik: $baslik, ')
          ..write('notlar: $notlar, ')
          ..write('oncelik: $oncelik, ')
          ..write('sonTarih: $sonTarih, ')
          ..write('saatVar: $saatVar, ')
          ..write('hatirlatma: $hatirlatma, ')
          ..write('hatirlatildi: $hatirlatildi, ')
          ..write('tekrar: $tekrar, ')
          ..write('etiketler: $etiketler, ')
          ..write('bugunTarihi: $bugunTarihi, ')
          ..write('tamamlandi: $tamamlandi, ')
          ..write('tamamlanma: $tamamlanma, ')
          ..write('oncekiId: $oncekiId, ')
          ..write('olusturma: $olusturma, ')
          ..write('guncelleme: $guncelleme')
          ..write(')'))
        .toString();
  }
}

class $GorevAdimlariTable extends GorevAdimlari
    with TableInfo<$GorevAdimlariTable, GorevAdimi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevAdimlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _gorevIdMeta = const VerificationMeta(
    'gorevId',
  );
  @override
  late final GeneratedColumn<int> gorevId = GeneratedColumn<int>(
    'gorev_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baslikMeta = const VerificationMeta('baslik');
  @override
  late final GeneratedColumn<String> baslik = GeneratedColumn<String>(
    'baslik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tamamlandiMeta = const VerificationMeta(
    'tamamlandi',
  );
  @override
  late final GeneratedColumn<bool> tamamlandi = GeneratedColumn<bool>(
    'tamamlandi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tamamlandi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _siraMeta = const VerificationMeta('sira');
  @override
  late final GeneratedColumn<int> sira = GeneratedColumn<int>(
    'sira',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, gorevId, baslik, tamamlandi, sira];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorev_adim';
  @override
  VerificationContext validateIntegrity(
    Insertable<GorevAdimi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('gorev_id')) {
      context.handle(
        _gorevIdMeta,
        gorevId.isAcceptableOrUnknown(data['gorev_id']!, _gorevIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gorevIdMeta);
    }
    if (data.containsKey('baslik')) {
      context.handle(
        _baslikMeta,
        baslik.isAcceptableOrUnknown(data['baslik']!, _baslikMeta),
      );
    } else if (isInserting) {
      context.missing(_baslikMeta);
    }
    if (data.containsKey('tamamlandi')) {
      context.handle(
        _tamamlandiMeta,
        tamamlandi.isAcceptableOrUnknown(data['tamamlandi']!, _tamamlandiMeta),
      );
    }
    if (data.containsKey('sira')) {
      context.handle(
        _siraMeta,
        sira.isAcceptableOrUnknown(data['sira']!, _siraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GorevAdimi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GorevAdimi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gorevId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gorev_id'],
      )!,
      baslik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baslik'],
      )!,
      tamamlandi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tamamlandi'],
      )!,
      sira: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sira'],
      )!,
    );
  }

  @override
  $GorevAdimlariTable createAlias(String alias) {
    return $GorevAdimlariTable(attachedDatabase, alias);
  }
}

class GorevAdimi extends DataClass implements Insertable<GorevAdimi> {
  final int id;
  final int gorevId;
  final String baslik;
  final bool tamamlandi;
  final int sira;
  const GorevAdimi({
    required this.id,
    required this.gorevId,
    required this.baslik,
    required this.tamamlandi,
    required this.sira,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['gorev_id'] = Variable<int>(gorevId);
    map['baslik'] = Variable<String>(baslik);
    map['tamamlandi'] = Variable<bool>(tamamlandi);
    map['sira'] = Variable<int>(sira);
    return map;
  }

  GorevAdimlariCompanion toCompanion(bool nullToAbsent) {
    return GorevAdimlariCompanion(
      id: Value(id),
      gorevId: Value(gorevId),
      baslik: Value(baslik),
      tamamlandi: Value(tamamlandi),
      sira: Value(sira),
    );
  }

  factory GorevAdimi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GorevAdimi(
      id: serializer.fromJson<int>(json['id']),
      gorevId: serializer.fromJson<int>(json['gorevId']),
      baslik: serializer.fromJson<String>(json['baslik']),
      tamamlandi: serializer.fromJson<bool>(json['tamamlandi']),
      sira: serializer.fromJson<int>(json['sira']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gorevId': serializer.toJson<int>(gorevId),
      'baslik': serializer.toJson<String>(baslik),
      'tamamlandi': serializer.toJson<bool>(tamamlandi),
      'sira': serializer.toJson<int>(sira),
    };
  }

  GorevAdimi copyWith({
    int? id,
    int? gorevId,
    String? baslik,
    bool? tamamlandi,
    int? sira,
  }) => GorevAdimi(
    id: id ?? this.id,
    gorevId: gorevId ?? this.gorevId,
    baslik: baslik ?? this.baslik,
    tamamlandi: tamamlandi ?? this.tamamlandi,
    sira: sira ?? this.sira,
  );
  GorevAdimi copyWithCompanion(GorevAdimlariCompanion data) {
    return GorevAdimi(
      id: data.id.present ? data.id.value : this.id,
      gorevId: data.gorevId.present ? data.gorevId.value : this.gorevId,
      baslik: data.baslik.present ? data.baslik.value : this.baslik,
      tamamlandi: data.tamamlandi.present
          ? data.tamamlandi.value
          : this.tamamlandi,
      sira: data.sira.present ? data.sira.value : this.sira,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GorevAdimi(')
          ..write('id: $id, ')
          ..write('gorevId: $gorevId, ')
          ..write('baslik: $baslik, ')
          ..write('tamamlandi: $tamamlandi, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, gorevId, baslik, tamamlandi, sira);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GorevAdimi &&
          other.id == this.id &&
          other.gorevId == this.gorevId &&
          other.baslik == this.baslik &&
          other.tamamlandi == this.tamamlandi &&
          other.sira == this.sira);
}

class GorevAdimlariCompanion extends UpdateCompanion<GorevAdimi> {
  final Value<int> id;
  final Value<int> gorevId;
  final Value<String> baslik;
  final Value<bool> tamamlandi;
  final Value<int> sira;
  const GorevAdimlariCompanion({
    this.id = const Value.absent(),
    this.gorevId = const Value.absent(),
    this.baslik = const Value.absent(),
    this.tamamlandi = const Value.absent(),
    this.sira = const Value.absent(),
  });
  GorevAdimlariCompanion.insert({
    this.id = const Value.absent(),
    required int gorevId,
    required String baslik,
    this.tamamlandi = const Value.absent(),
    this.sira = const Value.absent(),
  }) : gorevId = Value(gorevId),
       baslik = Value(baslik);
  static Insertable<GorevAdimi> custom({
    Expression<int>? id,
    Expression<int>? gorevId,
    Expression<String>? baslik,
    Expression<bool>? tamamlandi,
    Expression<int>? sira,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gorevId != null) 'gorev_id': gorevId,
      if (baslik != null) 'baslik': baslik,
      if (tamamlandi != null) 'tamamlandi': tamamlandi,
      if (sira != null) 'sira': sira,
    });
  }

  GorevAdimlariCompanion copyWith({
    Value<int>? id,
    Value<int>? gorevId,
    Value<String>? baslik,
    Value<bool>? tamamlandi,
    Value<int>? sira,
  }) {
    return GorevAdimlariCompanion(
      id: id ?? this.id,
      gorevId: gorevId ?? this.gorevId,
      baslik: baslik ?? this.baslik,
      tamamlandi: tamamlandi ?? this.tamamlandi,
      sira: sira ?? this.sira,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gorevId.present) {
      map['gorev_id'] = Variable<int>(gorevId.value);
    }
    if (baslik.present) {
      map['baslik'] = Variable<String>(baslik.value);
    }
    if (tamamlandi.present) {
      map['tamamlandi'] = Variable<bool>(tamamlandi.value);
    }
    if (sira.present) {
      map['sira'] = Variable<int>(sira.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevAdimlariCompanion(')
          ..write('id: $id, ')
          ..write('gorevId: $gorevId, ')
          ..write('baslik: $baslik, ')
          ..write('tamamlandi: $tamamlandi, ')
          ..write('sira: $sira')
          ..write(')'))
        .toString();
  }
}

abstract class _$Veritabani extends GeneratedDatabase {
  _$Veritabani(QueryExecutor e) : super(e);
  $VeritabaniManager get managers => $VeritabaniManager(this);
  late final $AyarlarTable ayarlar = $AyarlarTable(this);
  late final $KariyerProfiliTable kariyerProfili = $KariyerProfiliTable(this);
  late final $KariyerBecerileriTable kariyerBecerileri =
      $KariyerBecerileriTable(this);
  late final $KariyerProjeleriTable kariyerProjeleri = $KariyerProjeleriTable(
    this,
  );
  late final $KariyerIlanlariTable kariyerIlanlari = $KariyerIlanlariTable(
    this,
  );
  late final $KariyerKaynaklariTable kariyerKaynaklari =
      $KariyerKaynaklariTable(this);
  late final $KariyerFirmalariTable kariyerFirmalari = $KariyerFirmalariTable(
    this,
  );
  late final $KariyerTaslaklariTable kariyerTaslaklari =
      $KariyerTaslaklariTable(this);
  late final $KariyerBasvurulariTable kariyerBasvurulari =
      $KariyerBasvurulariTable(this);
  late final $KariyerCevaplariTable kariyerCevaplari = $KariyerCevaplariTable(
    this,
  );
  late final $GorevListeleriTable gorevListeleri = $GorevListeleriTable(this);
  late final $GorevlerTable gorevler = $GorevlerTable(this);
  late final $GorevAdimlariTable gorevAdimlari = $GorevAdimlariTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ayarlar,
    kariyerProfili,
    kariyerBecerileri,
    kariyerProjeleri,
    kariyerIlanlari,
    kariyerKaynaklari,
    kariyerFirmalari,
    kariyerTaslaklari,
    kariyerBasvurulari,
    kariyerCevaplari,
    gorevListeleri,
    gorevler,
    gorevAdimlari,
  ];
}

typedef $$AyarlarTableCreateCompanionBuilder = AyarlarCompanion Function({
  required String anahtar,
  required String deger,
  Value<int> rowid,
});
typedef $$AyarlarTableUpdateCompanionBuilder = AyarlarCompanion Function({
  Value<String> anahtar,
  Value<String> deger,
  Value<int> rowid,
});

class $$AyarlarTableFilterComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyarlarTableOrderingComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyarlarTableAnnotationComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get anahtar =>
      $composableBuilder(column: $table.anahtar, builder: (column) => column);

  GeneratedColumn<String> get deger =>
      $composableBuilder(column: $table.deger, builder: (column) => column);
}

class $$AyarlarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $AyarlarTable,
          AyarSatiri,
          $$AyarlarTableFilterComposer,
          $$AyarlarTableOrderingComposer,
          $$AyarlarTableAnnotationComposer,
          $$AyarlarTableCreateCompanionBuilder,
          $$AyarlarTableUpdateCompanionBuilder,
          (AyarSatiri, BaseReferences<_$Veritabani, $AyarlarTable, AyarSatiri>),
          AyarSatiri,
          PrefetchHooks Function()
        > {
  $$AyarlarTableTableManager(_$Veritabani db, $AyarlarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyarlarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyarlarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyarlarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> anahtar = const Value.absent(),
            Value<String> deger = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AyarlarCompanion(anahtar: anahtar, deger: deger, rowid: rowid),
          createCompanionCallback:
              ({
                required String anahtar,
                required String deger,
                Value<int> rowid = const Value.absent(),
              }) => AyarlarCompanion.insert(
                anahtar: anahtar,
                deger: deger,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyarlarTable, AyarSatiri>(table),
                  BaseReferences<_$Veritabani, $AyarlarTable, AyarSatiri>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyarlarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $AyarlarTable,
      AyarSatiri,
      $$AyarlarTableFilterComposer,
      $$AyarlarTableOrderingComposer,
      $$AyarlarTableAnnotationComposer,
      $$AyarlarTableCreateCompanionBuilder,
      $$AyarlarTableUpdateCompanionBuilder,
      (AyarSatiri, BaseReferences<_$Veritabani, $AyarlarTable, AyarSatiri>),
      AyarSatiri,
      PrefetchHooks Function()
    >;
typedef $$KariyerProfiliTableCreateCompanionBuilder =
    KariyerProfiliCompanion Function({
      Value<int> id,
      Value<String> adSoyad,
      Value<String> unvan,
      Value<String> eposta,
      Value<String> telefon,
      Value<String> konum,
      Value<String> github,
      Value<String> linkedin,
      Value<String> webSitesi,
      Value<String> ozetTr,
      Value<String> ozetEn,
      Value<List<String>> hedefRoller,
      Value<List<String>> calismaSekilleri,
      Value<List<String>> sehirler,
      Value<bool> sehirDegistirmeyeAcik,
      Value<String> cvTr,
      Value<String> cvEn,
    });
typedef $$KariyerProfiliTableUpdateCompanionBuilder =
    KariyerProfiliCompanion Function({
      Value<int> id,
      Value<String> adSoyad,
      Value<String> unvan,
      Value<String> eposta,
      Value<String> telefon,
      Value<String> konum,
      Value<String> github,
      Value<String> linkedin,
      Value<String> webSitesi,
      Value<String> ozetTr,
      Value<String> ozetEn,
      Value<List<String>> hedefRoller,
      Value<List<String>> calismaSekilleri,
      Value<List<String>> sehirler,
      Value<bool> sehirDegistirmeyeAcik,
      Value<String> cvTr,
      Value<String> cvEn,
    });

class $$KariyerProfiliTableFilterComposer
    extends Composer<_$Veritabani, $KariyerProfiliTable> {
  $$KariyerProfiliTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adSoyad => $composableBuilder(
    column: $table.adSoyad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unvan => $composableBuilder(
    column: $table.unvan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eposta => $composableBuilder(
    column: $table.eposta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefon => $composableBuilder(
    column: $table.telefon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konum => $composableBuilder(
    column: $table.konum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get github => $composableBuilder(
    column: $table.github,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedin => $composableBuilder(
    column: $table.linkedin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webSitesi => $composableBuilder(
    column: $table.webSitesi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ozetTr => $composableBuilder(
    column: $table.ozetTr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ozetEn => $composableBuilder(
    column: $table.ozetEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get hedefRoller => $composableBuilder(
    column: $table.hedefRoller,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get calismaSekilleri => $composableBuilder(
    column: $table.calismaSekilleri,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get sehirler => $composableBuilder(
    column: $table.sehirler,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get sehirDegistirmeyeAcik => $composableBuilder(
    column: $table.sehirDegistirmeyeAcik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cvTr => $composableBuilder(
    column: $table.cvTr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cvEn => $composableBuilder(
    column: $table.cvEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerProfiliTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerProfiliTable> {
  $$KariyerProfiliTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adSoyad => $composableBuilder(
    column: $table.adSoyad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unvan => $composableBuilder(
    column: $table.unvan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eposta => $composableBuilder(
    column: $table.eposta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefon => $composableBuilder(
    column: $table.telefon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konum => $composableBuilder(
    column: $table.konum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get github => $composableBuilder(
    column: $table.github,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedin => $composableBuilder(
    column: $table.linkedin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webSitesi => $composableBuilder(
    column: $table.webSitesi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ozetTr => $composableBuilder(
    column: $table.ozetTr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ozetEn => $composableBuilder(
    column: $table.ozetEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hedefRoller => $composableBuilder(
    column: $table.hedefRoller,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calismaSekilleri => $composableBuilder(
    column: $table.calismaSekilleri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sehirler => $composableBuilder(
    column: $table.sehirler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sehirDegistirmeyeAcik => $composableBuilder(
    column: $table.sehirDegistirmeyeAcik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cvTr => $composableBuilder(
    column: $table.cvTr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cvEn => $composableBuilder(
    column: $table.cvEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerProfiliTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerProfiliTable> {
  $$KariyerProfiliTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get adSoyad =>
      $composableBuilder(column: $table.adSoyad, builder: (column) => column);

  GeneratedColumn<String> get unvan =>
      $composableBuilder(column: $table.unvan, builder: (column) => column);

  GeneratedColumn<String> get eposta =>
      $composableBuilder(column: $table.eposta, builder: (column) => column);

  GeneratedColumn<String> get telefon =>
      $composableBuilder(column: $table.telefon, builder: (column) => column);

  GeneratedColumn<String> get konum =>
      $composableBuilder(column: $table.konum, builder: (column) => column);

  GeneratedColumn<String> get github =>
      $composableBuilder(column: $table.github, builder: (column) => column);

  GeneratedColumn<String> get linkedin =>
      $composableBuilder(column: $table.linkedin, builder: (column) => column);

  GeneratedColumn<String> get webSitesi =>
      $composableBuilder(column: $table.webSitesi, builder: (column) => column);

  GeneratedColumn<String> get ozetTr =>
      $composableBuilder(column: $table.ozetTr, builder: (column) => column);

  GeneratedColumn<String> get ozetEn =>
      $composableBuilder(column: $table.ozetEn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get hedefRoller =>
      $composableBuilder(
        column: $table.hedefRoller,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get calismaSekilleri =>
      $composableBuilder(
        column: $table.calismaSekilleri,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get sehirler =>
      $composableBuilder(column: $table.sehirler, builder: (column) => column);

  GeneratedColumn<bool> get sehirDegistirmeyeAcik => $composableBuilder(
    column: $table.sehirDegistirmeyeAcik,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cvTr =>
      $composableBuilder(column: $table.cvTr, builder: (column) => column);

  GeneratedColumn<String> get cvEn =>
      $composableBuilder(column: $table.cvEn, builder: (column) => column);
}

class $$KariyerProfiliTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerProfiliTable,
          Profil,
          $$KariyerProfiliTableFilterComposer,
          $$KariyerProfiliTableOrderingComposer,
          $$KariyerProfiliTableAnnotationComposer,
          $$KariyerProfiliTableCreateCompanionBuilder,
          $$KariyerProfiliTableUpdateCompanionBuilder,
          (Profil, BaseReferences<_$Veritabani, $KariyerProfiliTable, Profil>),
          Profil,
          PrefetchHooks Function()
        > {
  $$KariyerProfiliTableTableManager(_$Veritabani db, $KariyerProfiliTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerProfiliTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerProfiliTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerProfiliTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> adSoyad = const Value.absent(),
                Value<String> unvan = const Value.absent(),
                Value<String> eposta = const Value.absent(),
                Value<String> telefon = const Value.absent(),
                Value<String> konum = const Value.absent(),
                Value<String> github = const Value.absent(),
                Value<String> linkedin = const Value.absent(),
                Value<String> webSitesi = const Value.absent(),
                Value<String> ozetTr = const Value.absent(),
                Value<String> ozetEn = const Value.absent(),
                Value<List<String>> hedefRoller = const Value.absent(),
                Value<List<String>> calismaSekilleri = const Value.absent(),
                Value<List<String>> sehirler = const Value.absent(),
                Value<bool> sehirDegistirmeyeAcik = const Value.absent(),
                Value<String> cvTr = const Value.absent(),
                Value<String> cvEn = const Value.absent(),
              }) => KariyerProfiliCompanion(
                id: id,
                adSoyad: adSoyad,
                unvan: unvan,
                eposta: eposta,
                telefon: telefon,
                konum: konum,
                github: github,
                linkedin: linkedin,
                webSitesi: webSitesi,
                ozetTr: ozetTr,
                ozetEn: ozetEn,
                hedefRoller: hedefRoller,
                calismaSekilleri: calismaSekilleri,
                sehirler: sehirler,
                sehirDegistirmeyeAcik: sehirDegistirmeyeAcik,
                cvTr: cvTr,
                cvEn: cvEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> adSoyad = const Value.absent(),
                Value<String> unvan = const Value.absent(),
                Value<String> eposta = const Value.absent(),
                Value<String> telefon = const Value.absent(),
                Value<String> konum = const Value.absent(),
                Value<String> github = const Value.absent(),
                Value<String> linkedin = const Value.absent(),
                Value<String> webSitesi = const Value.absent(),
                Value<String> ozetTr = const Value.absent(),
                Value<String> ozetEn = const Value.absent(),
                Value<List<String>> hedefRoller = const Value.absent(),
                Value<List<String>> calismaSekilleri = const Value.absent(),
                Value<List<String>> sehirler = const Value.absent(),
                Value<bool> sehirDegistirmeyeAcik = const Value.absent(),
                Value<String> cvTr = const Value.absent(),
                Value<String> cvEn = const Value.absent(),
              }) => KariyerProfiliCompanion.insert(
                id: id,
                adSoyad: adSoyad,
                unvan: unvan,
                eposta: eposta,
                telefon: telefon,
                konum: konum,
                github: github,
                linkedin: linkedin,
                webSitesi: webSitesi,
                ozetTr: ozetTr,
                ozetEn: ozetEn,
                hedefRoller: hedefRoller,
                calismaSekilleri: calismaSekilleri,
                sehirler: sehirler,
                sehirDegistirmeyeAcik: sehirDegistirmeyeAcik,
                cvTr: cvTr,
                cvEn: cvEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerProfiliTable, Profil>(table),
                  BaseReferences<_$Veritabani, $KariyerProfiliTable, Profil>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerProfiliTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerProfiliTable,
      Profil,
      $$KariyerProfiliTableFilterComposer,
      $$KariyerProfiliTableOrderingComposer,
      $$KariyerProfiliTableAnnotationComposer,
      $$KariyerProfiliTableCreateCompanionBuilder,
      $$KariyerProfiliTableUpdateCompanionBuilder,
      (Profil, BaseReferences<_$Veritabani, $KariyerProfiliTable, Profil>),
      Profil,
      PrefetchHooks Function()
    >;
typedef $$KariyerBecerileriTableCreateCompanionBuilder =
    KariyerBecerileriCompanion Function({
      Value<int> id,
      required String ad,
      Value<int> seviye,
      Value<List<String>> esAnlamlilar,
      Value<int> sira,
    });
typedef $$KariyerBecerileriTableUpdateCompanionBuilder =
    KariyerBecerileriCompanion Function({
      Value<int> id,
      Value<String> ad,
      Value<int> seviye,
      Value<List<String>> esAnlamlilar,
      Value<int> sira,
    });

class $$KariyerBecerileriTableFilterComposer
    extends Composer<_$Veritabani, $KariyerBecerileriTable> {
  $$KariyerBecerileriTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seviye => $composableBuilder(
    column: $table.seviye,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get esAnlamlilar => $composableBuilder(
    column: $table.esAnlamlilar,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerBecerileriTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerBecerileriTable> {
  $$KariyerBecerileriTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seviye => $composableBuilder(
    column: $table.seviye,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get esAnlamlilar => $composableBuilder(
    column: $table.esAnlamlilar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerBecerileriTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerBecerileriTable> {
  $$KariyerBecerileriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<int> get seviye =>
      $composableBuilder(column: $table.seviye, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get esAnlamlilar =>
      $composableBuilder(
        column: $table.esAnlamlilar,
        builder: (column) => column,
      );

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);
}

class $$KariyerBecerileriTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerBecerileriTable,
          Beceri,
          $$KariyerBecerileriTableFilterComposer,
          $$KariyerBecerileriTableOrderingComposer,
          $$KariyerBecerileriTableAnnotationComposer,
          $$KariyerBecerileriTableCreateCompanionBuilder,
          $$KariyerBecerileriTableUpdateCompanionBuilder,
          (
            Beceri,
            BaseReferences<_$Veritabani, $KariyerBecerileriTable, Beceri>,
          ),
          Beceri,
          PrefetchHooks Function()
        > {
  $$KariyerBecerileriTableTableManager(
    _$Veritabani db,
    $KariyerBecerileriTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerBecerileriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerBecerileriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerBecerileriTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<int> seviye = const Value.absent(),
                Value<List<String>> esAnlamlilar = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => KariyerBecerileriCompanion(
                id: id,
                ad: ad,
                seviye: seviye,
                esAnlamlilar: esAnlamlilar,
                sira: sira,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ad,
                Value<int> seviye = const Value.absent(),
                Value<List<String>> esAnlamlilar = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => KariyerBecerileriCompanion.insert(
                id: id,
                ad: ad,
                seviye: seviye,
                esAnlamlilar: esAnlamlilar,
                sira: sira,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerBecerileriTable, Beceri>(table),
                  BaseReferences<_$Veritabani, $KariyerBecerileriTable, Beceri>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerBecerileriTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerBecerileriTable,
      Beceri,
      $$KariyerBecerileriTableFilterComposer,
      $$KariyerBecerileriTableOrderingComposer,
      $$KariyerBecerileriTableAnnotationComposer,
      $$KariyerBecerileriTableCreateCompanionBuilder,
      $$KariyerBecerileriTableUpdateCompanionBuilder,
      (Beceri, BaseReferences<_$Veritabani, $KariyerBecerileriTable, Beceri>),
      Beceri,
      PrefetchHooks Function()
    >;
typedef $$KariyerProjeleriTableCreateCompanionBuilder =
    KariyerProjeleriCompanion Function({
      Value<int> id,
      required String ad,
      Value<String> baglanti,
      Value<List<String>> teknolojiler,
      Value<String> anlatimTr,
      Value<String> anlatimEn,
      Value<int> sira,
    });
typedef $$KariyerProjeleriTableUpdateCompanionBuilder =
    KariyerProjeleriCompanion Function({
      Value<int> id,
      Value<String> ad,
      Value<String> baglanti,
      Value<List<String>> teknolojiler,
      Value<String> anlatimTr,
      Value<String> anlatimEn,
      Value<int> sira,
    });

class $$KariyerProjeleriTableFilterComposer
    extends Composer<_$Veritabani, $KariyerProjeleriTable> {
  $$KariyerProjeleriTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get teknolojiler => $composableBuilder(
    column: $table.teknolojiler,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get anlatimTr => $composableBuilder(
    column: $table.anlatimTr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anlatimEn => $composableBuilder(
    column: $table.anlatimEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerProjeleriTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerProjeleriTable> {
  $$KariyerProjeleriTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teknolojiler => $composableBuilder(
    column: $table.teknolojiler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anlatimTr => $composableBuilder(
    column: $table.anlatimTr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anlatimEn => $composableBuilder(
    column: $table.anlatimEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerProjeleriTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerProjeleriTable> {
  $$KariyerProjeleriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get baglanti =>
      $composableBuilder(column: $table.baglanti, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get teknolojiler =>
      $composableBuilder(
        column: $table.teknolojiler,
        builder: (column) => column,
      );

  GeneratedColumn<String> get anlatimTr =>
      $composableBuilder(column: $table.anlatimTr, builder: (column) => column);

  GeneratedColumn<String> get anlatimEn =>
      $composableBuilder(column: $table.anlatimEn, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);
}

class $$KariyerProjeleriTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerProjeleriTable,
          Proje,
          $$KariyerProjeleriTableFilterComposer,
          $$KariyerProjeleriTableOrderingComposer,
          $$KariyerProjeleriTableAnnotationComposer,
          $$KariyerProjeleriTableCreateCompanionBuilder,
          $$KariyerProjeleriTableUpdateCompanionBuilder,
          (Proje, BaseReferences<_$Veritabani, $KariyerProjeleriTable, Proje>),
          Proje,
          PrefetchHooks Function()
        > {
  $$KariyerProjeleriTableTableManager(
    _$Veritabani db,
    $KariyerProjeleriTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerProjeleriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerProjeleriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerProjeleriTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> baglanti = const Value.absent(),
                Value<List<String>> teknolojiler = const Value.absent(),
                Value<String> anlatimTr = const Value.absent(),
                Value<String> anlatimEn = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => KariyerProjeleriCompanion(
                id: id,
                ad: ad,
                baglanti: baglanti,
                teknolojiler: teknolojiler,
                anlatimTr: anlatimTr,
                anlatimEn: anlatimEn,
                sira: sira,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ad,
                Value<String> baglanti = const Value.absent(),
                Value<List<String>> teknolojiler = const Value.absent(),
                Value<String> anlatimTr = const Value.absent(),
                Value<String> anlatimEn = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => KariyerProjeleriCompanion.insert(
                id: id,
                ad: ad,
                baglanti: baglanti,
                teknolojiler: teknolojiler,
                anlatimTr: anlatimTr,
                anlatimEn: anlatimEn,
                sira: sira,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerProjeleriTable, Proje>(table),
                  BaseReferences<_$Veritabani, $KariyerProjeleriTable, Proje>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerProjeleriTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerProjeleriTable,
      Proje,
      $$KariyerProjeleriTableFilterComposer,
      $$KariyerProjeleriTableOrderingComposer,
      $$KariyerProjeleriTableAnnotationComposer,
      $$KariyerProjeleriTableCreateCompanionBuilder,
      $$KariyerProjeleriTableUpdateCompanionBuilder,
      (Proje, BaseReferences<_$Veritabani, $KariyerProjeleriTable, Proje>),
      Proje,
      PrefetchHooks Function()
    >;
typedef $$KariyerIlanlariTableCreateCompanionBuilder =
    KariyerIlanlariCompanion Function({
      Value<int> id,
      required String kaynak,
      required String kaynakIlanId,
      required String baslik,
      Value<String> firma,
      Value<String> konum,
      Value<String> calismaSekli,
      Value<String> baglanti,
      Value<String> aciklama,
      Value<String> maas,
      Value<List<String>> etiketler,
      Value<List<String>> epostalar,
      Value<DateTime?> yayinTarihi,
      required DateTime bulunmaTarihi,
      Value<bool> gizli,
    });
typedef $$KariyerIlanlariTableUpdateCompanionBuilder =
    KariyerIlanlariCompanion Function({
      Value<int> id,
      Value<String> kaynak,
      Value<String> kaynakIlanId,
      Value<String> baslik,
      Value<String> firma,
      Value<String> konum,
      Value<String> calismaSekli,
      Value<String> baglanti,
      Value<String> aciklama,
      Value<String> maas,
      Value<List<String>> etiketler,
      Value<List<String>> epostalar,
      Value<DateTime?> yayinTarihi,
      Value<DateTime> bulunmaTarihi,
      Value<bool> gizli,
    });

class $$KariyerIlanlariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerIlanlariTable> {
  $$KariyerIlanlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kaynak => $composableBuilder(
    column: $table.kaynak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kaynakIlanId => $composableBuilder(
    column: $table.kaynakIlanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firma => $composableBuilder(
    column: $table.firma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konum => $composableBuilder(
    column: $table.konum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calismaSekli => $composableBuilder(
    column: $table.calismaSekli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aciklama => $composableBuilder(
    column: $table.aciklama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get maas => $composableBuilder(
    column: $table.maas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get etiketler => $composableBuilder(
    column: $table.etiketler,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get epostalar => $composableBuilder(
    column: $table.epostalar,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get yayinTarihi => $composableBuilder(
    column: $table.yayinTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bulunmaTarihi => $composableBuilder(
    column: $table.bulunmaTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gizli => $composableBuilder(
    column: $table.gizli,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerIlanlariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerIlanlariTable> {
  $$KariyerIlanlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kaynak => $composableBuilder(
    column: $table.kaynak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kaynakIlanId => $composableBuilder(
    column: $table.kaynakIlanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firma => $composableBuilder(
    column: $table.firma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konum => $composableBuilder(
    column: $table.konum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calismaSekli => $composableBuilder(
    column: $table.calismaSekli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aciklama => $composableBuilder(
    column: $table.aciklama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get maas => $composableBuilder(
    column: $table.maas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiketler => $composableBuilder(
    column: $table.etiketler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epostalar => $composableBuilder(
    column: $table.epostalar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get yayinTarihi => $composableBuilder(
    column: $table.yayinTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bulunmaTarihi => $composableBuilder(
    column: $table.bulunmaTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gizli => $composableBuilder(
    column: $table.gizli,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerIlanlariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerIlanlariTable> {
  $$KariyerIlanlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kaynak =>
      $composableBuilder(column: $table.kaynak, builder: (column) => column);

  GeneratedColumn<String> get kaynakIlanId => $composableBuilder(
    column: $table.kaynakIlanId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baslik =>
      $composableBuilder(column: $table.baslik, builder: (column) => column);

  GeneratedColumn<String> get firma =>
      $composableBuilder(column: $table.firma, builder: (column) => column);

  GeneratedColumn<String> get konum =>
      $composableBuilder(column: $table.konum, builder: (column) => column);

  GeneratedColumn<String> get calismaSekli => $composableBuilder(
    column: $table.calismaSekli,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baglanti =>
      $composableBuilder(column: $table.baglanti, builder: (column) => column);

  GeneratedColumn<String> get aciklama =>
      $composableBuilder(column: $table.aciklama, builder: (column) => column);

  GeneratedColumn<String> get maas =>
      $composableBuilder(column: $table.maas, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get etiketler =>
      $composableBuilder(column: $table.etiketler, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get epostalar =>
      $composableBuilder(column: $table.epostalar, builder: (column) => column);

  GeneratedColumn<DateTime> get yayinTarihi => $composableBuilder(
    column: $table.yayinTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bulunmaTarihi => $composableBuilder(
    column: $table.bulunmaTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gizli =>
      $composableBuilder(column: $table.gizli, builder: (column) => column);
}

class $$KariyerIlanlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerIlanlariTable,
          Ilan,
          $$KariyerIlanlariTableFilterComposer,
          $$KariyerIlanlariTableOrderingComposer,
          $$KariyerIlanlariTableAnnotationComposer,
          $$KariyerIlanlariTableCreateCompanionBuilder,
          $$KariyerIlanlariTableUpdateCompanionBuilder,
          (Ilan, BaseReferences<_$Veritabani, $KariyerIlanlariTable, Ilan>),
          Ilan,
          PrefetchHooks Function()
        > {
  $$KariyerIlanlariTableTableManager(
    _$Veritabani db,
    $KariyerIlanlariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerIlanlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerIlanlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerIlanlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kaynak = const Value.absent(),
                Value<String> kaynakIlanId = const Value.absent(),
                Value<String> baslik = const Value.absent(),
                Value<String> firma = const Value.absent(),
                Value<String> konum = const Value.absent(),
                Value<String> calismaSekli = const Value.absent(),
                Value<String> baglanti = const Value.absent(),
                Value<String> aciklama = const Value.absent(),
                Value<String> maas = const Value.absent(),
                Value<List<String>> etiketler = const Value.absent(),
                Value<List<String>> epostalar = const Value.absent(),
                Value<DateTime?> yayinTarihi = const Value.absent(),
                Value<DateTime> bulunmaTarihi = const Value.absent(),
                Value<bool> gizli = const Value.absent(),
              }) => KariyerIlanlariCompanion(
                id: id,
                kaynak: kaynak,
                kaynakIlanId: kaynakIlanId,
                baslik: baslik,
                firma: firma,
                konum: konum,
                calismaSekli: calismaSekli,
                baglanti: baglanti,
                aciklama: aciklama,
                maas: maas,
                etiketler: etiketler,
                epostalar: epostalar,
                yayinTarihi: yayinTarihi,
                bulunmaTarihi: bulunmaTarihi,
                gizli: gizli,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kaynak,
                required String kaynakIlanId,
                required String baslik,
                Value<String> firma = const Value.absent(),
                Value<String> konum = const Value.absent(),
                Value<String> calismaSekli = const Value.absent(),
                Value<String> baglanti = const Value.absent(),
                Value<String> aciklama = const Value.absent(),
                Value<String> maas = const Value.absent(),
                Value<List<String>> etiketler = const Value.absent(),
                Value<List<String>> epostalar = const Value.absent(),
                Value<DateTime?> yayinTarihi = const Value.absent(),
                required DateTime bulunmaTarihi,
                Value<bool> gizli = const Value.absent(),
              }) => KariyerIlanlariCompanion.insert(
                id: id,
                kaynak: kaynak,
                kaynakIlanId: kaynakIlanId,
                baslik: baslik,
                firma: firma,
                konum: konum,
                calismaSekli: calismaSekli,
                baglanti: baglanti,
                aciklama: aciklama,
                maas: maas,
                etiketler: etiketler,
                epostalar: epostalar,
                yayinTarihi: yayinTarihi,
                bulunmaTarihi: bulunmaTarihi,
                gizli: gizli,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerIlanlariTable, Ilan>(table),
                  BaseReferences<_$Veritabani, $KariyerIlanlariTable, Ilan>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerIlanlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerIlanlariTable,
      Ilan,
      $$KariyerIlanlariTableFilterComposer,
      $$KariyerIlanlariTableOrderingComposer,
      $$KariyerIlanlariTableAnnotationComposer,
      $$KariyerIlanlariTableCreateCompanionBuilder,
      $$KariyerIlanlariTableUpdateCompanionBuilder,
      (Ilan, BaseReferences<_$Veritabani, $KariyerIlanlariTable, Ilan>),
      Ilan,
      PrefetchHooks Function()
    >;
typedef $$KariyerKaynaklariTableCreateCompanionBuilder =
    KariyerKaynaklariCompanion Function({
      required String kimlik,
      Value<bool> acik,
      Value<DateTime?> sonTarama,
      Value<String> sonHata,
      Value<int> sonBulunan,
      Value<int> rowid,
    });
typedef $$KariyerKaynaklariTableUpdateCompanionBuilder =
    KariyerKaynaklariCompanion Function({
      Value<String> kimlik,
      Value<bool> acik,
      Value<DateTime?> sonTarama,
      Value<String> sonHata,
      Value<int> sonBulunan,
      Value<int> rowid,
    });

class $$KariyerKaynaklariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerKaynaklariTable> {
  $$KariyerKaynaklariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acik => $composableBuilder(
    column: $table.acik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sonTarama => $composableBuilder(
    column: $table.sonTarama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sonHata => $composableBuilder(
    column: $table.sonHata,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sonBulunan => $composableBuilder(
    column: $table.sonBulunan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerKaynaklariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerKaynaklariTable> {
  $$KariyerKaynaklariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kimlik => $composableBuilder(
    column: $table.kimlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acik => $composableBuilder(
    column: $table.acik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sonTarama => $composableBuilder(
    column: $table.sonTarama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sonHata => $composableBuilder(
    column: $table.sonHata,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sonBulunan => $composableBuilder(
    column: $table.sonBulunan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerKaynaklariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerKaynaklariTable> {
  $$KariyerKaynaklariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kimlik =>
      $composableBuilder(column: $table.kimlik, builder: (column) => column);

  GeneratedColumn<bool> get acik =>
      $composableBuilder(column: $table.acik, builder: (column) => column);

  GeneratedColumn<DateTime> get sonTarama =>
      $composableBuilder(column: $table.sonTarama, builder: (column) => column);

  GeneratedColumn<String> get sonHata =>
      $composableBuilder(column: $table.sonHata, builder: (column) => column);

  GeneratedColumn<int> get sonBulunan => $composableBuilder(
    column: $table.sonBulunan,
    builder: (column) => column,
  );
}

class $$KariyerKaynaklariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerKaynaklariTable,
          KaynakDurumu,
          $$KariyerKaynaklariTableFilterComposer,
          $$KariyerKaynaklariTableOrderingComposer,
          $$KariyerKaynaklariTableAnnotationComposer,
          $$KariyerKaynaklariTableCreateCompanionBuilder,
          $$KariyerKaynaklariTableUpdateCompanionBuilder,
          (
            KaynakDurumu,
            BaseReferences<_$Veritabani, $KariyerKaynaklariTable, KaynakDurumu>,
          ),
          KaynakDurumu,
          PrefetchHooks Function()
        > {
  $$KariyerKaynaklariTableTableManager(
    _$Veritabani db,
    $KariyerKaynaklariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerKaynaklariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerKaynaklariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerKaynaklariTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> kimlik = const Value.absent(),
                Value<bool> acik = const Value.absent(),
                Value<DateTime?> sonTarama = const Value.absent(),
                Value<String> sonHata = const Value.absent(),
                Value<int> sonBulunan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KariyerKaynaklariCompanion(
                kimlik: kimlik,
                acik: acik,
                sonTarama: sonTarama,
                sonHata: sonHata,
                sonBulunan: sonBulunan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kimlik,
                Value<bool> acik = const Value.absent(),
                Value<DateTime?> sonTarama = const Value.absent(),
                Value<String> sonHata = const Value.absent(),
                Value<int> sonBulunan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KariyerKaynaklariCompanion.insert(
                kimlik: kimlik,
                acik: acik,
                sonTarama: sonTarama,
                sonHata: sonHata,
                sonBulunan: sonBulunan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerKaynaklariTable, KaynakDurumu>(table),
                  BaseReferences<
                    _$Veritabani,
                    $KariyerKaynaklariTable,
                    KaynakDurumu
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerKaynaklariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerKaynaklariTable,
      KaynakDurumu,
      $$KariyerKaynaklariTableFilterComposer,
      $$KariyerKaynaklariTableOrderingComposer,
      $$KariyerKaynaklariTableAnnotationComposer,
      $$KariyerKaynaklariTableCreateCompanionBuilder,
      $$KariyerKaynaklariTableUpdateCompanionBuilder,
      (
        KaynakDurumu,
        BaseReferences<_$Veritabani, $KariyerKaynaklariTable, KaynakDurumu>,
      ),
      KaynakDurumu,
      PrefetchHooks Function()
    >;
typedef $$KariyerFirmalariTableCreateCompanionBuilder =
    KariyerFirmalariCompanion Function({
      Value<int> id,
      required String ad,
      required String normalAd,
      Value<String> webSitesi,
      Value<String> alanAdi,
      Value<String> sehir,
      Value<String> sektor,
      Value<String> aciklama,
      Value<List<String>> kaynaklar,
      Value<String> rehberAyrintisi,
      Value<String> durum,
      required DateTime eklenmeTarihi,
      Value<DateTime?> incelemeTarihi,
      Value<String> incelemeHatasi,
      Value<List<FirmaEpostasi>> epostalar,
      Value<List<String>> teknolojiler,
      Value<bool?> yazilimFirmasi,
      Value<String> kariyerSayfasi,
      Value<bool> acikPozisyon,
    });
typedef $$KariyerFirmalariTableUpdateCompanionBuilder =
    KariyerFirmalariCompanion Function({
      Value<int> id,
      Value<String> ad,
      Value<String> normalAd,
      Value<String> webSitesi,
      Value<String> alanAdi,
      Value<String> sehir,
      Value<String> sektor,
      Value<String> aciklama,
      Value<List<String>> kaynaklar,
      Value<String> rehberAyrintisi,
      Value<String> durum,
      Value<DateTime> eklenmeTarihi,
      Value<DateTime?> incelemeTarihi,
      Value<String> incelemeHatasi,
      Value<List<FirmaEpostasi>> epostalar,
      Value<List<String>> teknolojiler,
      Value<bool?> yazilimFirmasi,
      Value<String> kariyerSayfasi,
      Value<bool> acikPozisyon,
    });

class $$KariyerFirmalariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerFirmalariTable> {
  $$KariyerFirmalariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalAd => $composableBuilder(
    column: $table.normalAd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webSitesi => $composableBuilder(
    column: $table.webSitesi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alanAdi => $composableBuilder(
    column: $table.alanAdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sehir => $composableBuilder(
    column: $table.sehir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sektor => $composableBuilder(
    column: $table.sektor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aciklama => $composableBuilder(
    column: $table.aciklama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get kaynaklar => $composableBuilder(
    column: $table.kaynaklar,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get rehberAyrintisi => $composableBuilder(
    column: $table.rehberAyrintisi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get eklenmeTarihi => $composableBuilder(
    column: $table.eklenmeTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get incelemeTarihi => $composableBuilder(
    column: $table.incelemeTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incelemeHatasi => $composableBuilder(
    column: $table.incelemeHatasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<FirmaEpostasi>,
    List<FirmaEpostasi>,
    String
  >
  get epostalar => $composableBuilder(
    column: $table.epostalar,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get teknolojiler => $composableBuilder(
    column: $table.teknolojiler,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get yazilimFirmasi => $composableBuilder(
    column: $table.yazilimFirmasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kariyerSayfasi => $composableBuilder(
    column: $table.kariyerSayfasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acikPozisyon => $composableBuilder(
    column: $table.acikPozisyon,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerFirmalariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerFirmalariTable> {
  $$KariyerFirmalariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalAd => $composableBuilder(
    column: $table.normalAd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webSitesi => $composableBuilder(
    column: $table.webSitesi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alanAdi => $composableBuilder(
    column: $table.alanAdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sehir => $composableBuilder(
    column: $table.sehir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sektor => $composableBuilder(
    column: $table.sektor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aciklama => $composableBuilder(
    column: $table.aciklama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kaynaklar => $composableBuilder(
    column: $table.kaynaklar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rehberAyrintisi => $composableBuilder(
    column: $table.rehberAyrintisi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get eklenmeTarihi => $composableBuilder(
    column: $table.eklenmeTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get incelemeTarihi => $composableBuilder(
    column: $table.incelemeTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incelemeHatasi => $composableBuilder(
    column: $table.incelemeHatasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epostalar => $composableBuilder(
    column: $table.epostalar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get teknolojiler => $composableBuilder(
    column: $table.teknolojiler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get yazilimFirmasi => $composableBuilder(
    column: $table.yazilimFirmasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kariyerSayfasi => $composableBuilder(
    column: $table.kariyerSayfasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acikPozisyon => $composableBuilder(
    column: $table.acikPozisyon,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerFirmalariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerFirmalariTable> {
  $$KariyerFirmalariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get normalAd =>
      $composableBuilder(column: $table.normalAd, builder: (column) => column);

  GeneratedColumn<String> get webSitesi =>
      $composableBuilder(column: $table.webSitesi, builder: (column) => column);

  GeneratedColumn<String> get alanAdi =>
      $composableBuilder(column: $table.alanAdi, builder: (column) => column);

  GeneratedColumn<String> get sehir =>
      $composableBuilder(column: $table.sehir, builder: (column) => column);

  GeneratedColumn<String> get sektor =>
      $composableBuilder(column: $table.sektor, builder: (column) => column);

  GeneratedColumn<String> get aciklama =>
      $composableBuilder(column: $table.aciklama, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get kaynaklar =>
      $composableBuilder(column: $table.kaynaklar, builder: (column) => column);

  GeneratedColumn<String> get rehberAyrintisi => $composableBuilder(
    column: $table.rehberAyrintisi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);

  GeneratedColumn<DateTime> get eklenmeTarihi => $composableBuilder(
    column: $table.eklenmeTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get incelemeTarihi => $composableBuilder(
    column: $table.incelemeTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incelemeHatasi => $composableBuilder(
    column: $table.incelemeHatasi,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<FirmaEpostasi>, String> get epostalar =>
      $composableBuilder(column: $table.epostalar, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get teknolojiler =>
      $composableBuilder(
        column: $table.teknolojiler,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get yazilimFirmasi => $composableBuilder(
    column: $table.yazilimFirmasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kariyerSayfasi => $composableBuilder(
    column: $table.kariyerSayfasi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get acikPozisyon => $composableBuilder(
    column: $table.acikPozisyon,
    builder: (column) => column,
  );
}

class $$KariyerFirmalariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerFirmalariTable,
          Firma,
          $$KariyerFirmalariTableFilterComposer,
          $$KariyerFirmalariTableOrderingComposer,
          $$KariyerFirmalariTableAnnotationComposer,
          $$KariyerFirmalariTableCreateCompanionBuilder,
          $$KariyerFirmalariTableUpdateCompanionBuilder,
          (Firma, BaseReferences<_$Veritabani, $KariyerFirmalariTable, Firma>),
          Firma,
          PrefetchHooks Function()
        > {
  $$KariyerFirmalariTableTableManager(
    _$Veritabani db,
    $KariyerFirmalariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerFirmalariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerFirmalariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerFirmalariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> normalAd = const Value.absent(),
                Value<String> webSitesi = const Value.absent(),
                Value<String> alanAdi = const Value.absent(),
                Value<String> sehir = const Value.absent(),
                Value<String> sektor = const Value.absent(),
                Value<String> aciklama = const Value.absent(),
                Value<List<String>> kaynaklar = const Value.absent(),
                Value<String> rehberAyrintisi = const Value.absent(),
                Value<String> durum = const Value.absent(),
                Value<DateTime> eklenmeTarihi = const Value.absent(),
                Value<DateTime?> incelemeTarihi = const Value.absent(),
                Value<String> incelemeHatasi = const Value.absent(),
                Value<List<FirmaEpostasi>> epostalar = const Value.absent(),
                Value<List<String>> teknolojiler = const Value.absent(),
                Value<bool?> yazilimFirmasi = const Value.absent(),
                Value<String> kariyerSayfasi = const Value.absent(),
                Value<bool> acikPozisyon = const Value.absent(),
              }) => KariyerFirmalariCompanion(
                id: id,
                ad: ad,
                normalAd: normalAd,
                webSitesi: webSitesi,
                alanAdi: alanAdi,
                sehir: sehir,
                sektor: sektor,
                aciklama: aciklama,
                kaynaklar: kaynaklar,
                rehberAyrintisi: rehberAyrintisi,
                durum: durum,
                eklenmeTarihi: eklenmeTarihi,
                incelemeTarihi: incelemeTarihi,
                incelemeHatasi: incelemeHatasi,
                epostalar: epostalar,
                teknolojiler: teknolojiler,
                yazilimFirmasi: yazilimFirmasi,
                kariyerSayfasi: kariyerSayfasi,
                acikPozisyon: acikPozisyon,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ad,
                required String normalAd,
                Value<String> webSitesi = const Value.absent(),
                Value<String> alanAdi = const Value.absent(),
                Value<String> sehir = const Value.absent(),
                Value<String> sektor = const Value.absent(),
                Value<String> aciklama = const Value.absent(),
                Value<List<String>> kaynaklar = const Value.absent(),
                Value<String> rehberAyrintisi = const Value.absent(),
                Value<String> durum = const Value.absent(),
                required DateTime eklenmeTarihi,
                Value<DateTime?> incelemeTarihi = const Value.absent(),
                Value<String> incelemeHatasi = const Value.absent(),
                Value<List<FirmaEpostasi>> epostalar = const Value.absent(),
                Value<List<String>> teknolojiler = const Value.absent(),
                Value<bool?> yazilimFirmasi = const Value.absent(),
                Value<String> kariyerSayfasi = const Value.absent(),
                Value<bool> acikPozisyon = const Value.absent(),
              }) => KariyerFirmalariCompanion.insert(
                id: id,
                ad: ad,
                normalAd: normalAd,
                webSitesi: webSitesi,
                alanAdi: alanAdi,
                sehir: sehir,
                sektor: sektor,
                aciklama: aciklama,
                kaynaklar: kaynaklar,
                rehberAyrintisi: rehberAyrintisi,
                durum: durum,
                eklenmeTarihi: eklenmeTarihi,
                incelemeTarihi: incelemeTarihi,
                incelemeHatasi: incelemeHatasi,
                epostalar: epostalar,
                teknolojiler: teknolojiler,
                yazilimFirmasi: yazilimFirmasi,
                kariyerSayfasi: kariyerSayfasi,
                acikPozisyon: acikPozisyon,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerFirmalariTable, Firma>(table),
                  BaseReferences<_$Veritabani, $KariyerFirmalariTable, Firma>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerFirmalariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerFirmalariTable,
      Firma,
      $$KariyerFirmalariTableFilterComposer,
      $$KariyerFirmalariTableOrderingComposer,
      $$KariyerFirmalariTableAnnotationComposer,
      $$KariyerFirmalariTableCreateCompanionBuilder,
      $$KariyerFirmalariTableUpdateCompanionBuilder,
      (Firma, BaseReferences<_$Veritabani, $KariyerFirmalariTable, Firma>),
      Firma,
      PrefetchHooks Function()
    >;
typedef $$KariyerTaslaklariTableCreateCompanionBuilder =
    KariyerTaslaklariCompanion Function({
      Value<int> id,
      required String tur,
      Value<int?> ilanId,
      Value<int?> firmaId,
      Value<String> pozisyon,
      Value<String> firmaAdi,
      Value<String> alici,
      Value<String> aliciKaynagi,
      Value<String> konu,
      Value<String> govde,
      Value<String> dil,
      Value<String> cvDili,
      Value<String> ureten,
      Value<String> uretimNotu,
      Value<bool> elleDegisti,
      Value<int?> basvuruId,
      required DateTime olusturma,
      required DateTime guncelleme,
    });
typedef $$KariyerTaslaklariTableUpdateCompanionBuilder =
    KariyerTaslaklariCompanion Function({
      Value<int> id,
      Value<String> tur,
      Value<int?> ilanId,
      Value<int?> firmaId,
      Value<String> pozisyon,
      Value<String> firmaAdi,
      Value<String> alici,
      Value<String> aliciKaynagi,
      Value<String> konu,
      Value<String> govde,
      Value<String> dil,
      Value<String> cvDili,
      Value<String> ureten,
      Value<String> uretimNotu,
      Value<bool> elleDegisti,
      Value<int?> basvuruId,
      Value<DateTime> olusturma,
      Value<DateTime> guncelleme,
    });

class $$KariyerTaslaklariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerTaslaklariTable> {
  $$KariyerTaslaklariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ilanId => $composableBuilder(
    column: $table.ilanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firmaId => $composableBuilder(
    column: $table.firmaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pozisyon => $composableBuilder(
    column: $table.pozisyon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firmaAdi => $composableBuilder(
    column: $table.firmaAdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alici => $composableBuilder(
    column: $table.alici,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliciKaynagi => $composableBuilder(
    column: $table.aliciKaynagi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dil => $composableBuilder(
    column: $table.dil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cvDili => $composableBuilder(
    column: $table.cvDili,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ureten => $composableBuilder(
    column: $table.ureten,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uretimNotu => $composableBuilder(
    column: $table.uretimNotu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get elleDegisti => $composableBuilder(
    column: $table.elleDegisti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get basvuruId => $composableBuilder(
    column: $table.basvuruId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerTaslaklariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerTaslaklariTable> {
  $$KariyerTaslaklariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ilanId => $composableBuilder(
    column: $table.ilanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firmaId => $composableBuilder(
    column: $table.firmaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pozisyon => $composableBuilder(
    column: $table.pozisyon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firmaAdi => $composableBuilder(
    column: $table.firmaAdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alici => $composableBuilder(
    column: $table.alici,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliciKaynagi => $composableBuilder(
    column: $table.aliciKaynagi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dil => $composableBuilder(
    column: $table.dil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cvDili => $composableBuilder(
    column: $table.cvDili,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ureten => $composableBuilder(
    column: $table.ureten,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uretimNotu => $composableBuilder(
    column: $table.uretimNotu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get elleDegisti => $composableBuilder(
    column: $table.elleDegisti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get basvuruId => $composableBuilder(
    column: $table.basvuruId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerTaslaklariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerTaslaklariTable> {
  $$KariyerTaslaklariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<int> get ilanId =>
      $composableBuilder(column: $table.ilanId, builder: (column) => column);

  GeneratedColumn<int> get firmaId =>
      $composableBuilder(column: $table.firmaId, builder: (column) => column);

  GeneratedColumn<String> get pozisyon =>
      $composableBuilder(column: $table.pozisyon, builder: (column) => column);

  GeneratedColumn<String> get firmaAdi =>
      $composableBuilder(column: $table.firmaAdi, builder: (column) => column);

  GeneratedColumn<String> get alici =>
      $composableBuilder(column: $table.alici, builder: (column) => column);

  GeneratedColumn<String> get aliciKaynagi => $composableBuilder(
    column: $table.aliciKaynagi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<String> get govde =>
      $composableBuilder(column: $table.govde, builder: (column) => column);

  GeneratedColumn<String> get dil =>
      $composableBuilder(column: $table.dil, builder: (column) => column);

  GeneratedColumn<String> get cvDili =>
      $composableBuilder(column: $table.cvDili, builder: (column) => column);

  GeneratedColumn<String> get ureten =>
      $composableBuilder(column: $table.ureten, builder: (column) => column);

  GeneratedColumn<String> get uretimNotu => $composableBuilder(
    column: $table.uretimNotu,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get elleDegisti => $composableBuilder(
    column: $table.elleDegisti,
    builder: (column) => column,
  );

  GeneratedColumn<int> get basvuruId =>
      $composableBuilder(column: $table.basvuruId, builder: (column) => column);

  GeneratedColumn<DateTime> get olusturma =>
      $composableBuilder(column: $table.olusturma, builder: (column) => column);

  GeneratedColumn<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => column,
  );
}

class $$KariyerTaslaklariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerTaslaklariTable,
          Taslak,
          $$KariyerTaslaklariTableFilterComposer,
          $$KariyerTaslaklariTableOrderingComposer,
          $$KariyerTaslaklariTableAnnotationComposer,
          $$KariyerTaslaklariTableCreateCompanionBuilder,
          $$KariyerTaslaklariTableUpdateCompanionBuilder,
          (
            Taslak,
            BaseReferences<_$Veritabani, $KariyerTaslaklariTable, Taslak>,
          ),
          Taslak,
          PrefetchHooks Function()
        > {
  $$KariyerTaslaklariTableTableManager(
    _$Veritabani db,
    $KariyerTaslaklariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerTaslaklariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerTaslaklariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerTaslaklariTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<int?> ilanId = const Value.absent(),
                Value<int?> firmaId = const Value.absent(),
                Value<String> pozisyon = const Value.absent(),
                Value<String> firmaAdi = const Value.absent(),
                Value<String> alici = const Value.absent(),
                Value<String> aliciKaynagi = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<String> govde = const Value.absent(),
                Value<String> dil = const Value.absent(),
                Value<String> cvDili = const Value.absent(),
                Value<String> ureten = const Value.absent(),
                Value<String> uretimNotu = const Value.absent(),
                Value<bool> elleDegisti = const Value.absent(),
                Value<int?> basvuruId = const Value.absent(),
                Value<DateTime> olusturma = const Value.absent(),
                Value<DateTime> guncelleme = const Value.absent(),
              }) => KariyerTaslaklariCompanion(
                id: id,
                tur: tur,
                ilanId: ilanId,
                firmaId: firmaId,
                pozisyon: pozisyon,
                firmaAdi: firmaAdi,
                alici: alici,
                aliciKaynagi: aliciKaynagi,
                konu: konu,
                govde: govde,
                dil: dil,
                cvDili: cvDili,
                ureten: ureten,
                uretimNotu: uretimNotu,
                elleDegisti: elleDegisti,
                basvuruId: basvuruId,
                olusturma: olusturma,
                guncelleme: guncelleme,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tur,
                Value<int?> ilanId = const Value.absent(),
                Value<int?> firmaId = const Value.absent(),
                Value<String> pozisyon = const Value.absent(),
                Value<String> firmaAdi = const Value.absent(),
                Value<String> alici = const Value.absent(),
                Value<String> aliciKaynagi = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<String> govde = const Value.absent(),
                Value<String> dil = const Value.absent(),
                Value<String> cvDili = const Value.absent(),
                Value<String> ureten = const Value.absent(),
                Value<String> uretimNotu = const Value.absent(),
                Value<bool> elleDegisti = const Value.absent(),
                Value<int?> basvuruId = const Value.absent(),
                required DateTime olusturma,
                required DateTime guncelleme,
              }) => KariyerTaslaklariCompanion.insert(
                id: id,
                tur: tur,
                ilanId: ilanId,
                firmaId: firmaId,
                pozisyon: pozisyon,
                firmaAdi: firmaAdi,
                alici: alici,
                aliciKaynagi: aliciKaynagi,
                konu: konu,
                govde: govde,
                dil: dil,
                cvDili: cvDili,
                ureten: ureten,
                uretimNotu: uretimNotu,
                elleDegisti: elleDegisti,
                basvuruId: basvuruId,
                olusturma: olusturma,
                guncelleme: guncelleme,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerTaslaklariTable, Taslak>(table),
                  BaseReferences<_$Veritabani, $KariyerTaslaklariTable, Taslak>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerTaslaklariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerTaslaklariTable,
      Taslak,
      $$KariyerTaslaklariTableFilterComposer,
      $$KariyerTaslaklariTableOrderingComposer,
      $$KariyerTaslaklariTableAnnotationComposer,
      $$KariyerTaslaklariTableCreateCompanionBuilder,
      $$KariyerTaslaklariTableUpdateCompanionBuilder,
      (Taslak, BaseReferences<_$Veritabani, $KariyerTaslaklariTable, Taslak>),
      Taslak,
      PrefetchHooks Function()
    >;
typedef $$KariyerBasvurulariTableCreateCompanionBuilder =
    KariyerBasvurulariCompanion Function({
      Value<int> id,
      required String tur,
      required String yontem,
      Value<int?> ilanId,
      Value<int?> firmaId,
      Value<String> pozisyon,
      Value<String> firmaAdi,
      Value<String> baglanti,
      Value<String> alici,
      Value<String> konu,
      Value<String> govde,
      Value<String> ek,
      Value<String> mesajKimligi,
      Value<String> durum,
      Value<String> notlar,
      required DateTime tarih,
      required DateTime durumTarihi,
      Value<DateTime?> hatirlatmaTarihi,
      Value<DateTime?> hatirlatmaGonderildi,
    });
typedef $$KariyerBasvurulariTableUpdateCompanionBuilder =
    KariyerBasvurulariCompanion Function({
      Value<int> id,
      Value<String> tur,
      Value<String> yontem,
      Value<int?> ilanId,
      Value<int?> firmaId,
      Value<String> pozisyon,
      Value<String> firmaAdi,
      Value<String> baglanti,
      Value<String> alici,
      Value<String> konu,
      Value<String> govde,
      Value<String> ek,
      Value<String> mesajKimligi,
      Value<String> durum,
      Value<String> notlar,
      Value<DateTime> tarih,
      Value<DateTime> durumTarihi,
      Value<DateTime?> hatirlatmaTarihi,
      Value<DateTime?> hatirlatmaGonderildi,
    });

class $$KariyerBasvurulariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerBasvurulariTable> {
  $$KariyerBasvurulariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yontem => $composableBuilder(
    column: $table.yontem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ilanId => $composableBuilder(
    column: $table.ilanId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firmaId => $composableBuilder(
    column: $table.firmaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pozisyon => $composableBuilder(
    column: $table.pozisyon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firmaAdi => $composableBuilder(
    column: $table.firmaAdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alici => $composableBuilder(
    column: $table.alici,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ek => $composableBuilder(
    column: $table.ek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notlar => $composableBuilder(
    column: $table.notlar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get durumTarihi => $composableBuilder(
    column: $table.durumTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get hatirlatmaTarihi => $composableBuilder(
    column: $table.hatirlatmaTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get hatirlatmaGonderildi => $composableBuilder(
    column: $table.hatirlatmaGonderildi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerBasvurulariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerBasvurulariTable> {
  $$KariyerBasvurulariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yontem => $composableBuilder(
    column: $table.yontem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ilanId => $composableBuilder(
    column: $table.ilanId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firmaId => $composableBuilder(
    column: $table.firmaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pozisyon => $composableBuilder(
    column: $table.pozisyon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firmaAdi => $composableBuilder(
    column: $table.firmaAdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baglanti => $composableBuilder(
    column: $table.baglanti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alici => $composableBuilder(
    column: $table.alici,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get govde => $composableBuilder(
    column: $table.govde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ek => $composableBuilder(
    column: $table.ek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notlar => $composableBuilder(
    column: $table.notlar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get durumTarihi => $composableBuilder(
    column: $table.durumTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get hatirlatmaTarihi => $composableBuilder(
    column: $table.hatirlatmaTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get hatirlatmaGonderildi => $composableBuilder(
    column: $table.hatirlatmaGonderildi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerBasvurulariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerBasvurulariTable> {
  $$KariyerBasvurulariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<String> get yontem =>
      $composableBuilder(column: $table.yontem, builder: (column) => column);

  GeneratedColumn<int> get ilanId =>
      $composableBuilder(column: $table.ilanId, builder: (column) => column);

  GeneratedColumn<int> get firmaId =>
      $composableBuilder(column: $table.firmaId, builder: (column) => column);

  GeneratedColumn<String> get pozisyon =>
      $composableBuilder(column: $table.pozisyon, builder: (column) => column);

  GeneratedColumn<String> get firmaAdi =>
      $composableBuilder(column: $table.firmaAdi, builder: (column) => column);

  GeneratedColumn<String> get baglanti =>
      $composableBuilder(column: $table.baglanti, builder: (column) => column);

  GeneratedColumn<String> get alici =>
      $composableBuilder(column: $table.alici, builder: (column) => column);

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<String> get govde =>
      $composableBuilder(column: $table.govde, builder: (column) => column);

  GeneratedColumn<String> get ek =>
      $composableBuilder(column: $table.ek, builder: (column) => column);

  GeneratedColumn<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);

  GeneratedColumn<String> get notlar =>
      $composableBuilder(column: $table.notlar, builder: (column) => column);

  GeneratedColumn<DateTime> get tarih =>
      $composableBuilder(column: $table.tarih, builder: (column) => column);

  GeneratedColumn<DateTime> get durumTarihi => $composableBuilder(
    column: $table.durumTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get hatirlatmaTarihi => $composableBuilder(
    column: $table.hatirlatmaTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get hatirlatmaGonderildi => $composableBuilder(
    column: $table.hatirlatmaGonderildi,
    builder: (column) => column,
  );
}

class $$KariyerBasvurulariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerBasvurulariTable,
          Basvuru,
          $$KariyerBasvurulariTableFilterComposer,
          $$KariyerBasvurulariTableOrderingComposer,
          $$KariyerBasvurulariTableAnnotationComposer,
          $$KariyerBasvurulariTableCreateCompanionBuilder,
          $$KariyerBasvurulariTableUpdateCompanionBuilder,
          (
            Basvuru,
            BaseReferences<_$Veritabani, $KariyerBasvurulariTable, Basvuru>,
          ),
          Basvuru,
          PrefetchHooks Function()
        > {
  $$KariyerBasvurulariTableTableManager(
    _$Veritabani db,
    $KariyerBasvurulariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerBasvurulariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerBasvurulariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerBasvurulariTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<String> yontem = const Value.absent(),
                Value<int?> ilanId = const Value.absent(),
                Value<int?> firmaId = const Value.absent(),
                Value<String> pozisyon = const Value.absent(),
                Value<String> firmaAdi = const Value.absent(),
                Value<String> baglanti = const Value.absent(),
                Value<String> alici = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<String> govde = const Value.absent(),
                Value<String> ek = const Value.absent(),
                Value<String> mesajKimligi = const Value.absent(),
                Value<String> durum = const Value.absent(),
                Value<String> notlar = const Value.absent(),
                Value<DateTime> tarih = const Value.absent(),
                Value<DateTime> durumTarihi = const Value.absent(),
                Value<DateTime?> hatirlatmaTarihi = const Value.absent(),
                Value<DateTime?> hatirlatmaGonderildi = const Value.absent(),
              }) => KariyerBasvurulariCompanion(
                id: id,
                tur: tur,
                yontem: yontem,
                ilanId: ilanId,
                firmaId: firmaId,
                pozisyon: pozisyon,
                firmaAdi: firmaAdi,
                baglanti: baglanti,
                alici: alici,
                konu: konu,
                govde: govde,
                ek: ek,
                mesajKimligi: mesajKimligi,
                durum: durum,
                notlar: notlar,
                tarih: tarih,
                durumTarihi: durumTarihi,
                hatirlatmaTarihi: hatirlatmaTarihi,
                hatirlatmaGonderildi: hatirlatmaGonderildi,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tur,
                required String yontem,
                Value<int?> ilanId = const Value.absent(),
                Value<int?> firmaId = const Value.absent(),
                Value<String> pozisyon = const Value.absent(),
                Value<String> firmaAdi = const Value.absent(),
                Value<String> baglanti = const Value.absent(),
                Value<String> alici = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<String> govde = const Value.absent(),
                Value<String> ek = const Value.absent(),
                Value<String> mesajKimligi = const Value.absent(),
                Value<String> durum = const Value.absent(),
                Value<String> notlar = const Value.absent(),
                required DateTime tarih,
                required DateTime durumTarihi,
                Value<DateTime?> hatirlatmaTarihi = const Value.absent(),
                Value<DateTime?> hatirlatmaGonderildi = const Value.absent(),
              }) => KariyerBasvurulariCompanion.insert(
                id: id,
                tur: tur,
                yontem: yontem,
                ilanId: ilanId,
                firmaId: firmaId,
                pozisyon: pozisyon,
                firmaAdi: firmaAdi,
                baglanti: baglanti,
                alici: alici,
                konu: konu,
                govde: govde,
                ek: ek,
                mesajKimligi: mesajKimligi,
                durum: durum,
                notlar: notlar,
                tarih: tarih,
                durumTarihi: durumTarihi,
                hatirlatmaTarihi: hatirlatmaTarihi,
                hatirlatmaGonderildi: hatirlatmaGonderildi,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerBasvurulariTable, Basvuru>(table),
                  BaseReferences<
                    _$Veritabani,
                    $KariyerBasvurulariTable,
                    Basvuru
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerBasvurulariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerBasvurulariTable,
      Basvuru,
      $$KariyerBasvurulariTableFilterComposer,
      $$KariyerBasvurulariTableOrderingComposer,
      $$KariyerBasvurulariTableAnnotationComposer,
      $$KariyerBasvurulariTableCreateCompanionBuilder,
      $$KariyerBasvurulariTableUpdateCompanionBuilder,
      (
        Basvuru,
        BaseReferences<_$Veritabani, $KariyerBasvurulariTable, Basvuru>,
      ),
      Basvuru,
      PrefetchHooks Function()
    >;
typedef $$KariyerCevaplariTableCreateCompanionBuilder =
    KariyerCevaplariCompanion Function({
      Value<int> id,
      required int basvuruId,
      required String kimden,
      Value<String> kimdenAdi,
      Value<String> konu,
      required DateTime tarih,
      required String mesajKimligi,
      required String eslesme,
      Value<bool> goruldu,
      Value<bool> durumuDegistirdi,
      required DateTime bulunma,
    });
typedef $$KariyerCevaplariTableUpdateCompanionBuilder =
    KariyerCevaplariCompanion Function({
      Value<int> id,
      Value<int> basvuruId,
      Value<String> kimden,
      Value<String> kimdenAdi,
      Value<String> konu,
      Value<DateTime> tarih,
      Value<String> mesajKimligi,
      Value<String> eslesme,
      Value<bool> goruldu,
      Value<bool> durumuDegistirdi,
      Value<DateTime> bulunma,
    });

class $$KariyerCevaplariTableFilterComposer
    extends Composer<_$Veritabani, $KariyerCevaplariTable> {
  $$KariyerCevaplariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get basvuruId => $composableBuilder(
    column: $table.basvuruId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kimden => $composableBuilder(
    column: $table.kimden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kimdenAdi => $composableBuilder(
    column: $table.kimdenAdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eslesme => $composableBuilder(
    column: $table.eslesme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get goruldu => $composableBuilder(
    column: $table.goruldu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get durumuDegistirdi => $composableBuilder(
    column: $table.durumuDegistirdi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bulunma => $composableBuilder(
    column: $table.bulunma,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KariyerCevaplariTableOrderingComposer
    extends Composer<_$Veritabani, $KariyerCevaplariTable> {
  $$KariyerCevaplariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get basvuruId => $composableBuilder(
    column: $table.basvuruId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kimden => $composableBuilder(
    column: $table.kimden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kimdenAdi => $composableBuilder(
    column: $table.kimdenAdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eslesme => $composableBuilder(
    column: $table.eslesme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get goruldu => $composableBuilder(
    column: $table.goruldu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get durumuDegistirdi => $composableBuilder(
    column: $table.durumuDegistirdi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bulunma => $composableBuilder(
    column: $table.bulunma,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KariyerCevaplariTableAnnotationComposer
    extends Composer<_$Veritabani, $KariyerCevaplariTable> {
  $$KariyerCevaplariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get basvuruId =>
      $composableBuilder(column: $table.basvuruId, builder: (column) => column);

  GeneratedColumn<String> get kimden =>
      $composableBuilder(column: $table.kimden, builder: (column) => column);

  GeneratedColumn<String> get kimdenAdi =>
      $composableBuilder(column: $table.kimdenAdi, builder: (column) => column);

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<DateTime> get tarih =>
      $composableBuilder(column: $table.tarih, builder: (column) => column);

  GeneratedColumn<String> get mesajKimligi => $composableBuilder(
    column: $table.mesajKimligi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eslesme =>
      $composableBuilder(column: $table.eslesme, builder: (column) => column);

  GeneratedColumn<bool> get goruldu =>
      $composableBuilder(column: $table.goruldu, builder: (column) => column);

  GeneratedColumn<bool> get durumuDegistirdi => $composableBuilder(
    column: $table.durumuDegistirdi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bulunma =>
      $composableBuilder(column: $table.bulunma, builder: (column) => column);
}

class $$KariyerCevaplariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KariyerCevaplariTable,
          Cevap,
          $$KariyerCevaplariTableFilterComposer,
          $$KariyerCevaplariTableOrderingComposer,
          $$KariyerCevaplariTableAnnotationComposer,
          $$KariyerCevaplariTableCreateCompanionBuilder,
          $$KariyerCevaplariTableUpdateCompanionBuilder,
          (Cevap, BaseReferences<_$Veritabani, $KariyerCevaplariTable, Cevap>),
          Cevap,
          PrefetchHooks Function()
        > {
  $$KariyerCevaplariTableTableManager(
    _$Veritabani db,
    $KariyerCevaplariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KariyerCevaplariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KariyerCevaplariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KariyerCevaplariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> basvuruId = const Value.absent(),
                Value<String> kimden = const Value.absent(),
                Value<String> kimdenAdi = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<DateTime> tarih = const Value.absent(),
                Value<String> mesajKimligi = const Value.absent(),
                Value<String> eslesme = const Value.absent(),
                Value<bool> goruldu = const Value.absent(),
                Value<bool> durumuDegistirdi = const Value.absent(),
                Value<DateTime> bulunma = const Value.absent(),
              }) => KariyerCevaplariCompanion(
                id: id,
                basvuruId: basvuruId,
                kimden: kimden,
                kimdenAdi: kimdenAdi,
                konu: konu,
                tarih: tarih,
                mesajKimligi: mesajKimligi,
                eslesme: eslesme,
                goruldu: goruldu,
                durumuDegistirdi: durumuDegistirdi,
                bulunma: bulunma,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int basvuruId,
                required String kimden,
                Value<String> kimdenAdi = const Value.absent(),
                Value<String> konu = const Value.absent(),
                required DateTime tarih,
                required String mesajKimligi,
                required String eslesme,
                Value<bool> goruldu = const Value.absent(),
                Value<bool> durumuDegistirdi = const Value.absent(),
                required DateTime bulunma,
              }) => KariyerCevaplariCompanion.insert(
                id: id,
                basvuruId: basvuruId,
                kimden: kimden,
                kimdenAdi: kimdenAdi,
                konu: konu,
                tarih: tarih,
                mesajKimligi: mesajKimligi,
                eslesme: eslesme,
                goruldu: goruldu,
                durumuDegistirdi: durumuDegistirdi,
                bulunma: bulunma,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KariyerCevaplariTable, Cevap>(table),
                  BaseReferences<_$Veritabani, $KariyerCevaplariTable, Cevap>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KariyerCevaplariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KariyerCevaplariTable,
      Cevap,
      $$KariyerCevaplariTableFilterComposer,
      $$KariyerCevaplariTableOrderingComposer,
      $$KariyerCevaplariTableAnnotationComposer,
      $$KariyerCevaplariTableCreateCompanionBuilder,
      $$KariyerCevaplariTableUpdateCompanionBuilder,
      (Cevap, BaseReferences<_$Veritabani, $KariyerCevaplariTable, Cevap>),
      Cevap,
      PrefetchHooks Function()
    >;
typedef $$GorevListeleriTableCreateCompanionBuilder =
    GorevListeleriCompanion Function({
      Value<int> id,
      required String ad,
      Value<int> renk,
      Value<String> simge,
      Value<int> sira,
      required DateTime olusturma,
    });
typedef $$GorevListeleriTableUpdateCompanionBuilder =
    GorevListeleriCompanion Function({
      Value<int> id,
      Value<String> ad,
      Value<int> renk,
      Value<String> simge,
      Value<int> sira,
      Value<DateTime> olusturma,
    });

class $$GorevListeleriTableFilterComposer
    extends Composer<_$Veritabani, $GorevListeleriTable> {
  $$GorevListeleriTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get simge => $composableBuilder(
    column: $table.simge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GorevListeleriTableOrderingComposer
    extends Composer<_$Veritabani, $GorevListeleriTable> {
  $$GorevListeleriTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get simge => $composableBuilder(
    column: $table.simge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GorevListeleriTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevListeleriTable> {
  $$GorevListeleriTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<int> get renk =>
      $composableBuilder(column: $table.renk, builder: (column) => column);

  GeneratedColumn<String> get simge =>
      $composableBuilder(column: $table.simge, builder: (column) => column);

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);

  GeneratedColumn<DateTime> get olusturma =>
      $composableBuilder(column: $table.olusturma, builder: (column) => column);
}

class $$GorevListeleriTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevListeleriTable,
          GorevListesi,
          $$GorevListeleriTableFilterComposer,
          $$GorevListeleriTableOrderingComposer,
          $$GorevListeleriTableAnnotationComposer,
          $$GorevListeleriTableCreateCompanionBuilder,
          $$GorevListeleriTableUpdateCompanionBuilder,
          (
            GorevListesi,
            BaseReferences<_$Veritabani, $GorevListeleriTable, GorevListesi>,
          ),
          GorevListesi,
          PrefetchHooks Function()
        > {
  $$GorevListeleriTableTableManager(_$Veritabani db, $GorevListeleriTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevListeleriTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevListeleriTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevListeleriTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<int> renk = const Value.absent(),
                Value<String> simge = const Value.absent(),
                Value<int> sira = const Value.absent(),
                Value<DateTime> olusturma = const Value.absent(),
              }) => GorevListeleriCompanion(
                id: id,
                ad: ad,
                renk: renk,
                simge: simge,
                sira: sira,
                olusturma: olusturma,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ad,
                Value<int> renk = const Value.absent(),
                Value<String> simge = const Value.absent(),
                Value<int> sira = const Value.absent(),
                required DateTime olusturma,
              }) => GorevListeleriCompanion.insert(
                id: id,
                ad: ad,
                renk: renk,
                simge: simge,
                sira: sira,
                olusturma: olusturma,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevListeleriTable, GorevListesi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $GorevListeleriTable,
                    GorevListesi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GorevListeleriTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevListeleriTable,
      GorevListesi,
      $$GorevListeleriTableFilterComposer,
      $$GorevListeleriTableOrderingComposer,
      $$GorevListeleriTableAnnotationComposer,
      $$GorevListeleriTableCreateCompanionBuilder,
      $$GorevListeleriTableUpdateCompanionBuilder,
      (
        GorevListesi,
        BaseReferences<_$Veritabani, $GorevListeleriTable, GorevListesi>,
      ),
      GorevListesi,
      PrefetchHooks Function()
    >;
typedef $$GorevlerTableCreateCompanionBuilder = GorevlerCompanion Function({
  Value<int> id,
  Value<int?> listeId,
  required String baslik,
  Value<String> notlar,
  Value<int> oncelik,
  Value<DateTime?> sonTarih,
  Value<bool> saatVar,
  Value<DateTime?> hatirlatma,
  Value<bool> hatirlatildi,
  Value<String> tekrar,
  Value<List<String>> etiketler,
  Value<DateTime?> bugunTarihi,
  Value<bool> tamamlandi,
  Value<DateTime?> tamamlanma,
  Value<int?> oncekiId,
  required DateTime olusturma,
  required DateTime guncelleme,
});
typedef $$GorevlerTableUpdateCompanionBuilder = GorevlerCompanion Function({
  Value<int> id,
  Value<int?> listeId,
  Value<String> baslik,
  Value<String> notlar,
  Value<int> oncelik,
  Value<DateTime?> sonTarih,
  Value<bool> saatVar,
  Value<DateTime?> hatirlatma,
  Value<bool> hatirlatildi,
  Value<String> tekrar,
  Value<List<String>> etiketler,
  Value<DateTime?> bugunTarihi,
  Value<bool> tamamlandi,
  Value<DateTime?> tamamlanma,
  Value<int?> oncekiId,
  Value<DateTime> olusturma,
  Value<DateTime> guncelleme,
});

class $$GorevlerTableFilterComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeId => $composableBuilder(
    column: $table.listeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notlar => $composableBuilder(
    column: $table.notlar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oncelik => $composableBuilder(
    column: $table.oncelik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sonTarih => $composableBuilder(
    column: $table.sonTarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get saatVar => $composableBuilder(
    column: $table.saatVar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get hatirlatma => $composableBuilder(
    column: $table.hatirlatma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hatirlatildi => $composableBuilder(
    column: $table.hatirlatildi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tekrar => $composableBuilder(
    column: $table.tekrar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get etiketler => $composableBuilder(
    column: $table.etiketler,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get bugunTarihi => $composableBuilder(
    column: $table.bugunTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oncekiId => $composableBuilder(
    column: $table.oncekiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GorevlerTableOrderingComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeId => $composableBuilder(
    column: $table.listeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notlar => $composableBuilder(
    column: $table.notlar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oncelik => $composableBuilder(
    column: $table.oncelik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sonTarih => $composableBuilder(
    column: $table.sonTarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get saatVar => $composableBuilder(
    column: $table.saatVar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get hatirlatma => $composableBuilder(
    column: $table.hatirlatma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hatirlatildi => $composableBuilder(
    column: $table.hatirlatildi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tekrar => $composableBuilder(
    column: $table.tekrar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiketler => $composableBuilder(
    column: $table.etiketler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bugunTarihi => $composableBuilder(
    column: $table.bugunTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oncekiId => $composableBuilder(
    column: $table.oncekiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get olusturma => $composableBuilder(
    column: $table.olusturma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GorevlerTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get listeId =>
      $composableBuilder(column: $table.listeId, builder: (column) => column);

  GeneratedColumn<String> get baslik =>
      $composableBuilder(column: $table.baslik, builder: (column) => column);

  GeneratedColumn<String> get notlar =>
      $composableBuilder(column: $table.notlar, builder: (column) => column);

  GeneratedColumn<int> get oncelik =>
      $composableBuilder(column: $table.oncelik, builder: (column) => column);

  GeneratedColumn<DateTime> get sonTarih =>
      $composableBuilder(column: $table.sonTarih, builder: (column) => column);

  GeneratedColumn<bool> get saatVar =>
      $composableBuilder(column: $table.saatVar, builder: (column) => column);

  GeneratedColumn<DateTime> get hatirlatma => $composableBuilder(
    column: $table.hatirlatma,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hatirlatildi => $composableBuilder(
    column: $table.hatirlatildi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tekrar =>
      $composableBuilder(column: $table.tekrar, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get etiketler =>
      $composableBuilder(column: $table.etiketler, builder: (column) => column);

  GeneratedColumn<DateTime> get bugunTarihi => $composableBuilder(
    column: $table.bugunTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tamamlanma => $composableBuilder(
    column: $table.tamamlanma,
    builder: (column) => column,
  );

  GeneratedColumn<int> get oncekiId =>
      $composableBuilder(column: $table.oncekiId, builder: (column) => column);

  GeneratedColumn<DateTime> get olusturma =>
      $composableBuilder(column: $table.olusturma, builder: (column) => column);

  GeneratedColumn<DateTime> get guncelleme => $composableBuilder(
    column: $table.guncelleme,
    builder: (column) => column,
  );
}

class $$GorevlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevlerTable,
          Gorev,
          $$GorevlerTableFilterComposer,
          $$GorevlerTableOrderingComposer,
          $$GorevlerTableAnnotationComposer,
          $$GorevlerTableCreateCompanionBuilder,
          $$GorevlerTableUpdateCompanionBuilder,
          (Gorev, BaseReferences<_$Veritabani, $GorevlerTable, Gorev>),
          Gorev,
          PrefetchHooks Function()
        > {
  $$GorevlerTableTableManager(_$Veritabani db, $GorevlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> listeId = const Value.absent(),
                Value<String> baslik = const Value.absent(),
                Value<String> notlar = const Value.absent(),
                Value<int> oncelik = const Value.absent(),
                Value<DateTime?> sonTarih = const Value.absent(),
                Value<bool> saatVar = const Value.absent(),
                Value<DateTime?> hatirlatma = const Value.absent(),
                Value<bool> hatirlatildi = const Value.absent(),
                Value<String> tekrar = const Value.absent(),
                Value<List<String>> etiketler = const Value.absent(),
                Value<DateTime?> bugunTarihi = const Value.absent(),
                Value<bool> tamamlandi = const Value.absent(),
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<int?> oncekiId = const Value.absent(),
                Value<DateTime> olusturma = const Value.absent(),
                Value<DateTime> guncelleme = const Value.absent(),
              }) => GorevlerCompanion(
                id: id,
                listeId: listeId,
                baslik: baslik,
                notlar: notlar,
                oncelik: oncelik,
                sonTarih: sonTarih,
                saatVar: saatVar,
                hatirlatma: hatirlatma,
                hatirlatildi: hatirlatildi,
                tekrar: tekrar,
                etiketler: etiketler,
                bugunTarihi: bugunTarihi,
                tamamlandi: tamamlandi,
                tamamlanma: tamamlanma,
                oncekiId: oncekiId,
                olusturma: olusturma,
                guncelleme: guncelleme,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> listeId = const Value.absent(),
                required String baslik,
                Value<String> notlar = const Value.absent(),
                Value<int> oncelik = const Value.absent(),
                Value<DateTime?> sonTarih = const Value.absent(),
                Value<bool> saatVar = const Value.absent(),
                Value<DateTime?> hatirlatma = const Value.absent(),
                Value<bool> hatirlatildi = const Value.absent(),
                Value<String> tekrar = const Value.absent(),
                Value<List<String>> etiketler = const Value.absent(),
                Value<DateTime?> bugunTarihi = const Value.absent(),
                Value<bool> tamamlandi = const Value.absent(),
                Value<DateTime?> tamamlanma = const Value.absent(),
                Value<int?> oncekiId = const Value.absent(),
                required DateTime olusturma,
                required DateTime guncelleme,
              }) => GorevlerCompanion.insert(
                id: id,
                listeId: listeId,
                baslik: baslik,
                notlar: notlar,
                oncelik: oncelik,
                sonTarih: sonTarih,
                saatVar: saatVar,
                hatirlatma: hatirlatma,
                hatirlatildi: hatirlatildi,
                tekrar: tekrar,
                etiketler: etiketler,
                bugunTarihi: bugunTarihi,
                tamamlandi: tamamlandi,
                tamamlanma: tamamlanma,
                oncekiId: oncekiId,
                olusturma: olusturma,
                guncelleme: guncelleme,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevlerTable, Gorev>(table),
                  BaseReferences<_$Veritabani, $GorevlerTable, Gorev>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GorevlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevlerTable,
      Gorev,
      $$GorevlerTableFilterComposer,
      $$GorevlerTableOrderingComposer,
      $$GorevlerTableAnnotationComposer,
      $$GorevlerTableCreateCompanionBuilder,
      $$GorevlerTableUpdateCompanionBuilder,
      (Gorev, BaseReferences<_$Veritabani, $GorevlerTable, Gorev>),
      Gorev,
      PrefetchHooks Function()
    >;
typedef $$GorevAdimlariTableCreateCompanionBuilder =
    GorevAdimlariCompanion Function({
      Value<int> id,
      required int gorevId,
      required String baslik,
      Value<bool> tamamlandi,
      Value<int> sira,
    });
typedef $$GorevAdimlariTableUpdateCompanionBuilder =
    GorevAdimlariCompanion Function({
      Value<int> id,
      Value<int> gorevId,
      Value<String> baslik,
      Value<bool> tamamlandi,
      Value<int> sira,
    });

class $$GorevAdimlariTableFilterComposer
    extends Composer<_$Veritabani, $GorevAdimlariTable> {
  $$GorevAdimlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gorevId => $composableBuilder(
    column: $table.gorevId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GorevAdimlariTableOrderingComposer
    extends Composer<_$Veritabani, $GorevAdimlariTable> {
  $$GorevAdimlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gorevId => $composableBuilder(
    column: $table.gorevId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sira => $composableBuilder(
    column: $table.sira,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GorevAdimlariTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevAdimlariTable> {
  $$GorevAdimlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get gorevId =>
      $composableBuilder(column: $table.gorevId, builder: (column) => column);

  GeneratedColumn<String> get baslik =>
      $composableBuilder(column: $table.baslik, builder: (column) => column);

  GeneratedColumn<bool> get tamamlandi => $composableBuilder(
    column: $table.tamamlandi,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sira =>
      $composableBuilder(column: $table.sira, builder: (column) => column);
}

class $$GorevAdimlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevAdimlariTable,
          GorevAdimi,
          $$GorevAdimlariTableFilterComposer,
          $$GorevAdimlariTableOrderingComposer,
          $$GorevAdimlariTableAnnotationComposer,
          $$GorevAdimlariTableCreateCompanionBuilder,
          $$GorevAdimlariTableUpdateCompanionBuilder,
          (
            GorevAdimi,
            BaseReferences<_$Veritabani, $GorevAdimlariTable, GorevAdimi>,
          ),
          GorevAdimi,
          PrefetchHooks Function()
        > {
  $$GorevAdimlariTableTableManager(_$Veritabani db, $GorevAdimlariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevAdimlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevAdimlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevAdimlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> gorevId = const Value.absent(),
                Value<String> baslik = const Value.absent(),
                Value<bool> tamamlandi = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => GorevAdimlariCompanion(
                id: id,
                gorevId: gorevId,
                baslik: baslik,
                tamamlandi: tamamlandi,
                sira: sira,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int gorevId,
                required String baslik,
                Value<bool> tamamlandi = const Value.absent(),
                Value<int> sira = const Value.absent(),
              }) => GorevAdimlariCompanion.insert(
                id: id,
                gorevId: gorevId,
                baslik: baslik,
                tamamlandi: tamamlandi,
                sira: sira,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevAdimlariTable, GorevAdimi>(table),
                  BaseReferences<_$Veritabani, $GorevAdimlariTable, GorevAdimi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GorevAdimlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevAdimlariTable,
      GorevAdimi,
      $$GorevAdimlariTableFilterComposer,
      $$GorevAdimlariTableOrderingComposer,
      $$GorevAdimlariTableAnnotationComposer,
      $$GorevAdimlariTableCreateCompanionBuilder,
      $$GorevAdimlariTableUpdateCompanionBuilder,
      (
        GorevAdimi,
        BaseReferences<_$Veritabani, $GorevAdimlariTable, GorevAdimi>,
      ),
      GorevAdimi,
      PrefetchHooks Function()
    >;

class $VeritabaniManager {
  final _$Veritabani _db;
  $VeritabaniManager(this._db);
  $$AyarlarTableTableManager get ayarlar =>
      $$AyarlarTableTableManager(_db, _db.ayarlar);
  $$KariyerProfiliTableTableManager get kariyerProfili =>
      $$KariyerProfiliTableTableManager(_db, _db.kariyerProfili);
  $$KariyerBecerileriTableTableManager get kariyerBecerileri =>
      $$KariyerBecerileriTableTableManager(_db, _db.kariyerBecerileri);
  $$KariyerProjeleriTableTableManager get kariyerProjeleri =>
      $$KariyerProjeleriTableTableManager(_db, _db.kariyerProjeleri);
  $$KariyerIlanlariTableTableManager get kariyerIlanlari =>
      $$KariyerIlanlariTableTableManager(_db, _db.kariyerIlanlari);
  $$KariyerKaynaklariTableTableManager get kariyerKaynaklari =>
      $$KariyerKaynaklariTableTableManager(_db, _db.kariyerKaynaklari);
  $$KariyerFirmalariTableTableManager get kariyerFirmalari =>
      $$KariyerFirmalariTableTableManager(_db, _db.kariyerFirmalari);
  $$KariyerTaslaklariTableTableManager get kariyerTaslaklari =>
      $$KariyerTaslaklariTableTableManager(_db, _db.kariyerTaslaklari);
  $$KariyerBasvurulariTableTableManager get kariyerBasvurulari =>
      $$KariyerBasvurulariTableTableManager(_db, _db.kariyerBasvurulari);
  $$KariyerCevaplariTableTableManager get kariyerCevaplari =>
      $$KariyerCevaplariTableTableManager(_db, _db.kariyerCevaplari);
  $$GorevListeleriTableTableManager get gorevListeleri =>
      $$GorevListeleriTableTableManager(_db, _db.gorevListeleri);
  $$GorevlerTableTableManager get gorevler =>
      $$GorevlerTableTableManager(_db, _db.gorevler);
  $$GorevAdimlariTableTableManager get gorevAdimlari =>
      $$GorevAdimlariTableTableManager(_db, _db.gorevAdimlari);
}
