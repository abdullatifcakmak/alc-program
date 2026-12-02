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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ayarlar,
    kariyerProfili,
    kariyerBecerileri,
    kariyerProjeleri,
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
}
