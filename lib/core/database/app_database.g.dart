// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HealthEntriesTable extends HealthEntries
    with TableInfo<$HealthEntriesTable, HealthEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('—'),
  );
  static const VerificationMeta _waterIntakeMlMeta = const VerificationMeta(
    'waterIntakeMl',
  );
  @override
  late final GeneratedColumn<int> waterIntakeMl = GeneratedColumn<int>(
    'water_intake_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasTakenPillTodayMeta = const VerificationMeta(
    'hasTakenPillToday',
  );
  @override
  late final GeneratedColumn<bool> hasTakenPillToday = GeneratedColumn<bool>(
    'has_taken_pill_today',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_taken_pill_today" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _menstrualCycleJsonMeta =
      const VerificationMeta('menstrualCycleJson');
  @override
  late final GeneratedColumn<String> menstrualCycleJson =
      GeneratedColumn<String>(
        'menstrual_cycle_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    docId,
    mood,
    waterIntakeMl,
    hasTakenPillToday,
    menstrualCycleJson,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('water_intake_ml')) {
      context.handle(
        _waterIntakeMlMeta,
        waterIntakeMl.isAcceptableOrUnknown(
          data['water_intake_ml']!,
          _waterIntakeMlMeta,
        ),
      );
    }
    if (data.containsKey('has_taken_pill_today')) {
      context.handle(
        _hasTakenPillTodayMeta,
        hasTakenPillToday.isAcceptableOrUnknown(
          data['has_taken_pill_today']!,
          _hasTakenPillTodayMeta,
        ),
      );
    }
    if (data.containsKey('menstrual_cycle_json')) {
      context.handle(
        _menstrualCycleJsonMeta,
        menstrualCycleJson.isAcceptableOrUnknown(
          data['menstrual_cycle_json']!,
          _menstrualCycleJsonMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {docId};
  @override
  HealthEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthEntry(
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      waterIntakeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_intake_ml'],
      )!,
      hasTakenPillToday: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_taken_pill_today'],
      )!,
      menstrualCycleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}menstrual_cycle_json'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $HealthEntriesTable createAlias(String alias) {
    return $HealthEntriesTable(attachedDatabase, alias);
  }
}

class HealthEntry extends DataClass implements Insertable<HealthEntry> {
  /// Identificador único do registro diário.
  ///
  /// Formato esperado:
  /// yyyy-MM-dd
  ///
  /// Exemplo:
  /// 2026-07-08
  ///
  /// O docId funciona como chave primária para garantir que exista
  /// apenas um registro de saúde por dia.
  final String docId;

  /// Humor registrado pelo usuário no dia.
  ///
  /// Valor padrão utilizado quando nenhum humor foi informado.
  final String mood;

  /// Quantidade de água ingerida no dia, em mililitros.
  ///
  /// Valor inicial padrão: 0 ml.
  final int waterIntakeMl;

  /// Indica se o medicamento/pílula diária foi marcado como tomado.
  ///
  /// Valor inicial padrão: false.
  final bool hasTakenPillToday;

  /// Configurações/dados do ciclo menstrual serializados em JSON.
  ///
  /// O armazenamento como TEXT permite manter uma estrutura flexível
  /// sem criar várias colunas para os dados do ciclo.
  ///
  /// A conversão JSON <-> Map é responsabilidade do HealthRepository.
  final String? menstrualCycleJson;

  /// Data/hora associada ao registro.
  ///
  /// O valor é fornecido explicitamente pelo repository em todas as
  /// operações de escrita.
  final DateTime date;
  const HealthEntry({
    required this.docId,
    required this.mood,
    required this.waterIntakeMl,
    required this.hasTakenPillToday,
    this.menstrualCycleJson,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['doc_id'] = Variable<String>(docId);
    map['mood'] = Variable<String>(mood);
    map['water_intake_ml'] = Variable<int>(waterIntakeMl);
    map['has_taken_pill_today'] = Variable<bool>(hasTakenPillToday);
    if (!nullToAbsent || menstrualCycleJson != null) {
      map['menstrual_cycle_json'] = Variable<String>(menstrualCycleJson);
    }
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  HealthEntriesCompanion toCompanion(bool nullToAbsent) {
    return HealthEntriesCompanion(
      docId: Value(docId),
      mood: Value(mood),
      waterIntakeMl: Value(waterIntakeMl),
      hasTakenPillToday: Value(hasTakenPillToday),
      menstrualCycleJson: menstrualCycleJson == null && nullToAbsent
          ? const Value.absent()
          : Value(menstrualCycleJson),
      date: Value(date),
    );
  }

  factory HealthEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthEntry(
      docId: serializer.fromJson<String>(json['docId']),
      mood: serializer.fromJson<String>(json['mood']),
      waterIntakeMl: serializer.fromJson<int>(json['waterIntakeMl']),
      hasTakenPillToday: serializer.fromJson<bool>(json['hasTakenPillToday']),
      menstrualCycleJson: serializer.fromJson<String?>(
        json['menstrualCycleJson'],
      ),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'docId': serializer.toJson<String>(docId),
      'mood': serializer.toJson<String>(mood),
      'waterIntakeMl': serializer.toJson<int>(waterIntakeMl),
      'hasTakenPillToday': serializer.toJson<bool>(hasTakenPillToday),
      'menstrualCycleJson': serializer.toJson<String?>(menstrualCycleJson),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  HealthEntry copyWith({
    String? docId,
    String? mood,
    int? waterIntakeMl,
    bool? hasTakenPillToday,
    Value<String?> menstrualCycleJson = const Value.absent(),
    DateTime? date,
  }) => HealthEntry(
    docId: docId ?? this.docId,
    mood: mood ?? this.mood,
    waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
    hasTakenPillToday: hasTakenPillToday ?? this.hasTakenPillToday,
    menstrualCycleJson: menstrualCycleJson.present
        ? menstrualCycleJson.value
        : this.menstrualCycleJson,
    date: date ?? this.date,
  );
  HealthEntry copyWithCompanion(HealthEntriesCompanion data) {
    return HealthEntry(
      docId: data.docId.present ? data.docId.value : this.docId,
      mood: data.mood.present ? data.mood.value : this.mood,
      waterIntakeMl: data.waterIntakeMl.present
          ? data.waterIntakeMl.value
          : this.waterIntakeMl,
      hasTakenPillToday: data.hasTakenPillToday.present
          ? data.hasTakenPillToday.value
          : this.hasTakenPillToday,
      menstrualCycleJson: data.menstrualCycleJson.present
          ? data.menstrualCycleJson.value
          : this.menstrualCycleJson,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthEntry(')
          ..write('docId: $docId, ')
          ..write('mood: $mood, ')
          ..write('waterIntakeMl: $waterIntakeMl, ')
          ..write('hasTakenPillToday: $hasTakenPillToday, ')
          ..write('menstrualCycleJson: $menstrualCycleJson, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    docId,
    mood,
    waterIntakeMl,
    hasTakenPillToday,
    menstrualCycleJson,
    date,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthEntry &&
          other.docId == this.docId &&
          other.mood == this.mood &&
          other.waterIntakeMl == this.waterIntakeMl &&
          other.hasTakenPillToday == this.hasTakenPillToday &&
          other.menstrualCycleJson == this.menstrualCycleJson &&
          other.date == this.date);
}

class HealthEntriesCompanion extends UpdateCompanion<HealthEntry> {
  final Value<String> docId;
  final Value<String> mood;
  final Value<int> waterIntakeMl;
  final Value<bool> hasTakenPillToday;
  final Value<String?> menstrualCycleJson;
  final Value<DateTime> date;
  final Value<int> rowid;
  const HealthEntriesCompanion({
    this.docId = const Value.absent(),
    this.mood = const Value.absent(),
    this.waterIntakeMl = const Value.absent(),
    this.hasTakenPillToday = const Value.absent(),
    this.menstrualCycleJson = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthEntriesCompanion.insert({
    required String docId,
    this.mood = const Value.absent(),
    this.waterIntakeMl = const Value.absent(),
    this.hasTakenPillToday = const Value.absent(),
    this.menstrualCycleJson = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : docId = Value(docId),
       date = Value(date);
  static Insertable<HealthEntry> custom({
    Expression<String>? docId,
    Expression<String>? mood,
    Expression<int>? waterIntakeMl,
    Expression<bool>? hasTakenPillToday,
    Expression<String>? menstrualCycleJson,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (docId != null) 'doc_id': docId,
      if (mood != null) 'mood': mood,
      if (waterIntakeMl != null) 'water_intake_ml': waterIntakeMl,
      if (hasTakenPillToday != null) 'has_taken_pill_today': hasTakenPillToday,
      if (menstrualCycleJson != null)
        'menstrual_cycle_json': menstrualCycleJson,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthEntriesCompanion copyWith({
    Value<String>? docId,
    Value<String>? mood,
    Value<int>? waterIntakeMl,
    Value<bool>? hasTakenPillToday,
    Value<String?>? menstrualCycleJson,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return HealthEntriesCompanion(
      docId: docId ?? this.docId,
      mood: mood ?? this.mood,
      waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
      hasTakenPillToday: hasTakenPillToday ?? this.hasTakenPillToday,
      menstrualCycleJson: menstrualCycleJson ?? this.menstrualCycleJson,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (waterIntakeMl.present) {
      map['water_intake_ml'] = Variable<int>(waterIntakeMl.value);
    }
    if (hasTakenPillToday.present) {
      map['has_taken_pill_today'] = Variable<bool>(hasTakenPillToday.value);
    }
    if (menstrualCycleJson.present) {
      map['menstrual_cycle_json'] = Variable<String>(menstrualCycleJson.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthEntriesCompanion(')
          ..write('docId: $docId, ')
          ..write('mood: $mood, ')
          ..write('waterIntakeMl: $waterIntakeMl, ')
          ..write('hasTakenPillToday: $hasTakenPillToday, ')
          ..write('menstrualCycleJson: $menstrualCycleJson, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationsTable extends Medications
    with TableInfo<$MedicationsTable, Medication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firestoreIdMeta = const VerificationMeta(
    'firestoreId',
  );
  @override
  late final GeneratedColumn<String> firestoreId = GeneratedColumn<String>(
    'firestore_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationDaysMeta = const VerificationMeta(
    'durationDays',
  );
  @override
  late final GeneratedColumn<int> durationDays = GeneratedColumn<int>(
    'duration_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firestoreId,
    name,
    startDate,
    durationDays,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medications';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('firestore_id')) {
      context.handle(
        _firestoreIdMeta,
        firestoreId.isAcceptableOrUnknown(
          data['firestore_id']!,
          _firestoreIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firestoreIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('duration_days')) {
      context.handle(
        _durationDaysMeta,
        durationDays.isAcceptableOrUnknown(
          data['duration_days']!,
          _durationDaysMeta,
        ),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firestoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firestore_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      durationDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_days'],
      ),
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
    );
  }

  @override
  $MedicationsTable createAlias(String alias) {
    return $MedicationsTable(attachedDatabase, alias);
  }
}

class Medication extends DataClass implements Insertable<Medication> {
  /// Identificador local autoincrementável.
  ///
  /// Usado pelo Drift/UI para operações locais.
  final int id;

  /// Identificador definitivo do medicamento no Firebase.
  ///
  /// O HealthRepository gera esse UUID antes de salvar o medicamento
  /// localmente e utiliza o mesmo valor como ID do documento no Firestore.
  ///
  /// Deve ser único para impedir que o mesmo medicamento seja
  /// duplicado durante sincronizações.
  final String firestoreId;

  /// Nome do medicamento.
  final String name;

  /// Data/hora de início do medicamento.
  final DateTime startDate;

  /// Duração do tratamento em dias.
  ///
  /// Null significa que não foi definida uma duração.
  final int? durationDays;

  /// Data/hora de término do tratamento.
  ///
  /// Null quando o tratamento não possui data de término.
  final DateTime? endDate;
  const Medication({
    required this.id,
    required this.firestoreId,
    required this.name,
    required this.startDate,
    this.durationDays,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['firestore_id'] = Variable<String>(firestoreId);
    map['name'] = Variable<String>(name);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || durationDays != null) {
      map['duration_days'] = Variable<int>(durationDays);
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    return map;
  }

  MedicationsCompanion toCompanion(bool nullToAbsent) {
    return MedicationsCompanion(
      id: Value(id),
      firestoreId: Value(firestoreId),
      name: Value(name),
      startDate: Value(startDate),
      durationDays: durationDays == null && nullToAbsent
          ? const Value.absent()
          : Value(durationDays),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory Medication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medication(
      id: serializer.fromJson<int>(json['id']),
      firestoreId: serializer.fromJson<String>(json['firestoreId']),
      name: serializer.fromJson<String>(json['name']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      durationDays: serializer.fromJson<int?>(json['durationDays']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firestoreId': serializer.toJson<String>(firestoreId),
      'name': serializer.toJson<String>(name),
      'startDate': serializer.toJson<DateTime>(startDate),
      'durationDays': serializer.toJson<int?>(durationDays),
      'endDate': serializer.toJson<DateTime?>(endDate),
    };
  }

  Medication copyWith({
    int? id,
    String? firestoreId,
    String? name,
    DateTime? startDate,
    Value<int?> durationDays = const Value.absent(),
    Value<DateTime?> endDate = const Value.absent(),
  }) => Medication(
    id: id ?? this.id,
    firestoreId: firestoreId ?? this.firestoreId,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    durationDays: durationDays.present ? durationDays.value : this.durationDays,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  Medication copyWithCompanion(MedicationsCompanion data) {
    return Medication(
      id: data.id.present ? data.id.value : this.id,
      firestoreId: data.firestoreId.present
          ? data.firestoreId.value
          : this.firestoreId,
      name: data.name.present ? data.name.value : this.name,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      durationDays: data.durationDays.present
          ? data.durationDays.value
          : this.durationDays,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medication(')
          ..write('id: $id, ')
          ..write('firestoreId: $firestoreId, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('durationDays: $durationDays, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, firestoreId, name, startDate, durationDays, endDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medication &&
          other.id == this.id &&
          other.firestoreId == this.firestoreId &&
          other.name == this.name &&
          other.startDate == this.startDate &&
          other.durationDays == this.durationDays &&
          other.endDate == this.endDate);
}

class MedicationsCompanion extends UpdateCompanion<Medication> {
  final Value<int> id;
  final Value<String> firestoreId;
  final Value<String> name;
  final Value<DateTime> startDate;
  final Value<int?> durationDays;
  final Value<DateTime?> endDate;
  const MedicationsCompanion({
    this.id = const Value.absent(),
    this.firestoreId = const Value.absent(),
    this.name = const Value.absent(),
    this.startDate = const Value.absent(),
    this.durationDays = const Value.absent(),
    this.endDate = const Value.absent(),
  });
  MedicationsCompanion.insert({
    this.id = const Value.absent(),
    required String firestoreId,
    required String name,
    required DateTime startDate,
    this.durationDays = const Value.absent(),
    this.endDate = const Value.absent(),
  }) : firestoreId = Value(firestoreId),
       name = Value(name),
       startDate = Value(startDate);
  static Insertable<Medication> custom({
    Expression<int>? id,
    Expression<String>? firestoreId,
    Expression<String>? name,
    Expression<DateTime>? startDate,
    Expression<int>? durationDays,
    Expression<DateTime>? endDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firestoreId != null) 'firestore_id': firestoreId,
      if (name != null) 'name': name,
      if (startDate != null) 'start_date': startDate,
      if (durationDays != null) 'duration_days': durationDays,
      if (endDate != null) 'end_date': endDate,
    });
  }

  MedicationsCompanion copyWith({
    Value<int>? id,
    Value<String>? firestoreId,
    Value<String>? name,
    Value<DateTime>? startDate,
    Value<int?>? durationDays,
    Value<DateTime?>? endDate,
  }) {
    return MedicationsCompanion(
      id: id ?? this.id,
      firestoreId: firestoreId ?? this.firestoreId,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      durationDays: durationDays ?? this.durationDays,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firestoreId.present) {
      map['firestore_id'] = Variable<String>(firestoreId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (durationDays.present) {
      map['duration_days'] = Variable<int>(durationDays.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicationsCompanion(')
          ..write('id: $id, ')
          ..write('firestoreId: $firestoreId, ')
          ..write('name: $name, ')
          ..write('startDate: $startDate, ')
          ..write('durationDays: $durationDays, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firestoreIdMeta = const VerificationMeta(
    'firestoreId',
  );
  @override
  late final GeneratedColumn<String> firestoreId = GeneratedColumn<String>(
    'firestore_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firestoreId,
    title,
    amount,
    type,
    category,
    date,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('firestore_id')) {
      context.handle(
        _firestoreIdMeta,
        firestoreId.isAcceptableOrUnknown(
          data['firestore_id']!,
          _firestoreIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firestoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firestore_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;
  final String? firestoreId;
  final String title;
  final double amount;
  final String type;
  final String category;
  final DateTime date;
  final bool isDeleted;
  const Transaction({
    required this.id,
    this.firestoreId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || firestoreId != null) {
      map['firestore_id'] = Variable<String>(firestoreId);
    }
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<double>(amount);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['date'] = Variable<DateTime>(date);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      firestoreId: firestoreId == null && nullToAbsent
          ? const Value.absent()
          : Value(firestoreId),
      title: Value(title),
      amount: Value(amount),
      type: Value(type),
      category: Value(category),
      date: Value(date),
      isDeleted: Value(isDeleted),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      firestoreId: serializer.fromJson<String?>(json['firestoreId']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<double>(json['amount']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      date: serializer.fromJson<DateTime>(json['date']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firestoreId': serializer.toJson<String?>(firestoreId),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<double>(amount),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(category),
      'date': serializer.toJson<DateTime>(date),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  Transaction copyWith({
    int? id,
    Value<String?> firestoreId = const Value.absent(),
    String? title,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    bool? isDeleted,
  }) => Transaction(
    id: id ?? this.id,
    firestoreId: firestoreId.present ? firestoreId.value : this.firestoreId,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    type: type ?? this.type,
    category: category ?? this.category,
    date: date ?? this.date,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      firestoreId: data.firestoreId.present
          ? data.firestoreId.value
          : this.firestoreId,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      date: data.date.present ? data.date.value : this.date,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('firestoreId: $firestoreId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    firestoreId,
    title,
    amount,
    type,
    category,
    date,
    isDeleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.firestoreId == this.firestoreId &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.type == this.type &&
          other.category == this.category &&
          other.date == this.date &&
          other.isDeleted == this.isDeleted);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<String?> firestoreId;
  final Value<String> title;
  final Value<double> amount;
  final Value<String> type;
  final Value<String> category;
  final Value<DateTime> date;
  final Value<bool> isDeleted;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.firestoreId = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.date = const Value.absent(),
    this.isDeleted = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    this.firestoreId = const Value.absent(),
    required String title,
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    this.isDeleted = const Value.absent(),
  }) : title = Value(title),
       amount = Value(amount),
       type = Value(type),
       category = Value(category),
       date = Value(date);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<String>? firestoreId,
    Expression<String>? title,
    Expression<double>? amount,
    Expression<String>? type,
    Expression<String>? category,
    Expression<DateTime>? date,
    Expression<bool>? isDeleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firestoreId != null) 'firestore_id': firestoreId,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (date != null) 'date': date,
      if (isDeleted != null) 'is_deleted': isDeleted,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<String?>? firestoreId,
    Value<String>? title,
    Value<double>? amount,
    Value<String>? type,
    Value<String>? category,
    Value<DateTime>? date,
    Value<bool>? isDeleted,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      firestoreId: firestoreId ?? this.firestoreId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firestoreId.present) {
      map['firestore_id'] = Variable<String>(firestoreId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('firestoreId: $firestoreId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('date: $date, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }
}

class $TaskTableTable extends TaskTable
    with TableInfo<$TaskTableTable, TaskTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    priority,
    isCompleted,
    date,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaskTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaskTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaskTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $TaskTableTable createAlias(String alias) {
    return $TaskTableTable(attachedDatabase, alias);
  }
}

class TaskTableData extends DataClass implements Insertable<TaskTableData> {
  final String id;
  final String title;
  final String priority;
  final bool isCompleted;
  final DateTime date;
  const TaskTableData({
    required this.id,
    required this.title,
    required this.priority,
    required this.isCompleted,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['priority'] = Variable<String>(priority);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  TaskTableCompanion toCompanion(bool nullToAbsent) {
    return TaskTableCompanion(
      id: Value(id),
      title: Value(title),
      priority: Value(priority),
      isCompleted: Value(isCompleted),
      date: Value(date),
    );
  }

  factory TaskTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaskTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      priority: serializer.fromJson<String>(json['priority']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'priority': serializer.toJson<String>(priority),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  TaskTableData copyWith({
    String? id,
    String? title,
    String? priority,
    bool? isCompleted,
    DateTime? date,
  }) => TaskTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    priority: priority ?? this.priority,
    isCompleted: isCompleted ?? this.isCompleted,
    date: date ?? this.date,
  );
  TaskTableData copyWithCompanion(TaskTableCompanion data) {
    return TaskTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      priority: data.priority.present ? data.priority.value : this.priority,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaskTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('priority: $priority, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, priority, isCompleted, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaskTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.priority == this.priority &&
          other.isCompleted == this.isCompleted &&
          other.date == this.date);
}

class TaskTableCompanion extends UpdateCompanion<TaskTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> priority;
  final Value<bool> isCompleted;
  final Value<DateTime> date;
  final Value<int> rowid;
  const TaskTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.priority = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskTableCompanion.insert({
    required String id,
    required String title,
    required String priority,
    this.isCompleted = const Value.absent(),
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       priority = Value(priority),
       date = Value(date);
  static Insertable<TaskTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? priority,
    Expression<bool>? isCompleted,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (priority != null) 'priority': priority,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? priority,
    Value<bool>? isCompleted,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return TaskTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('priority: $priority, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabitsTable extends Habits with TableInfo<$HabitsTable, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedDatesMeta = const VerificationMeta(
    'completedDates',
  );
  @override
  late final GeneratedColumn<String> completedDates = GeneratedColumn<String>(
    'completed_dates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, completedDates];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('completed_dates')) {
      context.handle(
        _completedDatesMeta,
        completedDates.isAcceptableOrUnknown(
          data['completed_dates']!,
          _completedDatesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedDatesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      completedDates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_dates'],
      )!,
    );
  }

  @override
  $HabitsTable createAlias(String alias) {
    return $HabitsTable(attachedDatabase, alias);
  }
}

class Habit extends DataClass implements Insertable<Habit> {
  final String id;
  final String title;
  final String completedDates;
  const Habit({
    required this.id,
    required this.title,
    required this.completedDates,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['completed_dates'] = Variable<String>(completedDates);
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      title: Value(title),
      completedDates: Value(completedDates),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      completedDates: serializer.fromJson<String>(json['completedDates']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'completedDates': serializer.toJson<String>(completedDates),
    };
  }

  Habit copyWith({String? id, String? title, String? completedDates}) => Habit(
    id: id ?? this.id,
    title: title ?? this.title,
    completedDates: completedDates ?? this.completedDates,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      completedDates: data.completedDates.present
          ? data.completedDates.value
          : this.completedDates,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('completedDates: $completedDates')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, completedDates);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.title == this.title &&
          other.completedDates == this.completedDates);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> completedDates;
  final Value<int> rowid;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.completedDates = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitsCompanion.insert({
    required String id,
    required String title,
    required String completedDates,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       completedDates = Value(completedDates);
  static Insertable<Habit> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? completedDates,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (completedDates != null) 'completed_dates': completedDates,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? completedDates,
    Value<int>? rowid,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      completedDates: completedDates ?? this.completedDates,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (completedDates.present) {
      map['completed_dates'] = Variable<String>(completedDates.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('completedDates: $completedDates, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyStatsTable extends StudyStats
    with TableInfo<$StudyStatsTable, StudyStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakMeta = const VerificationMeta('streak');
  @override
  late final GeneratedColumn<int> streak = GeneratedColumn<int>(
    'streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewQueueMeta = const VerificationMeta(
    'reviewQueue',
  );
  @override
  late final GeneratedColumn<int> reviewQueue = GeneratedColumn<int>(
    'review_queue',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastStudyDateMeta = const VerificationMeta(
    'lastStudyDate',
  );
  @override
  late final GeneratedColumn<int> lastStudyDate = GeneratedColumn<int>(
    'last_study_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    streak,
    reviewQueue,
    progress,
    lastStudyDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('streak')) {
      context.handle(
        _streakMeta,
        streak.isAcceptableOrUnknown(data['streak']!, _streakMeta),
      );
    } else if (isInserting) {
      context.missing(_streakMeta);
    }
    if (data.containsKey('review_queue')) {
      context.handle(
        _reviewQueueMeta,
        reviewQueue.isAcceptableOrUnknown(
          data['review_queue']!,
          _reviewQueueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewQueueMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('last_study_date')) {
      context.handle(
        _lastStudyDateMeta,
        lastStudyDate.isAcceptableOrUnknown(
          data['last_study_date']!,
          _lastStudyDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyStat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      streak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak'],
      )!,
      reviewQueue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_queue'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      lastStudyDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_study_date'],
      ),
    );
  }

  @override
  $StudyStatsTable createAlias(String alias) {
    return $StudyStatsTable(attachedDatabase, alias);
  }
}

class StudyStat extends DataClass implements Insertable<StudyStat> {
  final String id;
  final int streak;
  final int reviewQueue;
  final double progress;
  final int? lastStudyDate;
  const StudyStat({
    required this.id,
    required this.streak,
    required this.reviewQueue,
    required this.progress,
    this.lastStudyDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['streak'] = Variable<int>(streak);
    map['review_queue'] = Variable<int>(reviewQueue);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || lastStudyDate != null) {
      map['last_study_date'] = Variable<int>(lastStudyDate);
    }
    return map;
  }

  StudyStatsCompanion toCompanion(bool nullToAbsent) {
    return StudyStatsCompanion(
      id: Value(id),
      streak: Value(streak),
      reviewQueue: Value(reviewQueue),
      progress: Value(progress),
      lastStudyDate: lastStudyDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastStudyDate),
    );
  }

  factory StudyStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyStat(
      id: serializer.fromJson<String>(json['id']),
      streak: serializer.fromJson<int>(json['streak']),
      reviewQueue: serializer.fromJson<int>(json['reviewQueue']),
      progress: serializer.fromJson<double>(json['progress']),
      lastStudyDate: serializer.fromJson<int?>(json['lastStudyDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'streak': serializer.toJson<int>(streak),
      'reviewQueue': serializer.toJson<int>(reviewQueue),
      'progress': serializer.toJson<double>(progress),
      'lastStudyDate': serializer.toJson<int?>(lastStudyDate),
    };
  }

  StudyStat copyWith({
    String? id,
    int? streak,
    int? reviewQueue,
    double? progress,
    Value<int?> lastStudyDate = const Value.absent(),
  }) => StudyStat(
    id: id ?? this.id,
    streak: streak ?? this.streak,
    reviewQueue: reviewQueue ?? this.reviewQueue,
    progress: progress ?? this.progress,
    lastStudyDate: lastStudyDate.present
        ? lastStudyDate.value
        : this.lastStudyDate,
  );
  StudyStat copyWithCompanion(StudyStatsCompanion data) {
    return StudyStat(
      id: data.id.present ? data.id.value : this.id,
      streak: data.streak.present ? data.streak.value : this.streak,
      reviewQueue: data.reviewQueue.present
          ? data.reviewQueue.value
          : this.reviewQueue,
      progress: data.progress.present ? data.progress.value : this.progress,
      lastStudyDate: data.lastStudyDate.present
          ? data.lastStudyDate.value
          : this.lastStudyDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyStat(')
          ..write('id: $id, ')
          ..write('streak: $streak, ')
          ..write('reviewQueue: $reviewQueue, ')
          ..write('progress: $progress, ')
          ..write('lastStudyDate: $lastStudyDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, streak, reviewQueue, progress, lastStudyDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyStat &&
          other.id == this.id &&
          other.streak == this.streak &&
          other.reviewQueue == this.reviewQueue &&
          other.progress == this.progress &&
          other.lastStudyDate == this.lastStudyDate);
}

class StudyStatsCompanion extends UpdateCompanion<StudyStat> {
  final Value<String> id;
  final Value<int> streak;
  final Value<int> reviewQueue;
  final Value<double> progress;
  final Value<int?> lastStudyDate;
  final Value<int> rowid;
  const StudyStatsCompanion({
    this.id = const Value.absent(),
    this.streak = const Value.absent(),
    this.reviewQueue = const Value.absent(),
    this.progress = const Value.absent(),
    this.lastStudyDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyStatsCompanion.insert({
    required String id,
    required int streak,
    required int reviewQueue,
    required double progress,
    this.lastStudyDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       streak = Value(streak),
       reviewQueue = Value(reviewQueue),
       progress = Value(progress);
  static Insertable<StudyStat> custom({
    Expression<String>? id,
    Expression<int>? streak,
    Expression<int>? reviewQueue,
    Expression<double>? progress,
    Expression<int>? lastStudyDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (streak != null) 'streak': streak,
      if (reviewQueue != null) 'review_queue': reviewQueue,
      if (progress != null) 'progress': progress,
      if (lastStudyDate != null) 'last_study_date': lastStudyDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyStatsCompanion copyWith({
    Value<String>? id,
    Value<int>? streak,
    Value<int>? reviewQueue,
    Value<double>? progress,
    Value<int?>? lastStudyDate,
    Value<int>? rowid,
  }) {
    return StudyStatsCompanion(
      id: id ?? this.id,
      streak: streak ?? this.streak,
      reviewQueue: reviewQueue ?? this.reviewQueue,
      progress: progress ?? this.progress,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (streak.present) {
      map['streak'] = Variable<int>(streak.value);
    }
    if (reviewQueue.present) {
      map['review_queue'] = Variable<int>(reviewQueue.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (lastStudyDate.present) {
      map['last_study_date'] = Variable<int>(lastStudyDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyStatsCompanion(')
          ..write('id: $id, ')
          ..write('streak: $streak, ')
          ..write('reviewQueue: $reviewQueue, ')
          ..write('progress: $progress, ')
          ..write('lastStudyDate: $lastStudyDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubjectsTable extends Subjects with TableInfo<$SubjectsTable, Subject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardsToReviewMeta = const VerificationMeta(
    'cardsToReview',
  );
  @override
  late final GeneratedColumn<int> cardsToReview = GeneratedColumn<int>(
    'cards_to_review',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hasExamMeta = const VerificationMeta(
    'hasExam',
  );
  @override
  late final GeneratedColumn<bool> hasExam = GeneratedColumn<bool>(
    'has_exam',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_exam" IN (0, 1))',
    ),
  );
  static const VerificationMeta _examDateMeta = const VerificationMeta(
    'examDate',
  );
  @override
  late final GeneratedColumn<int> examDate = GeneratedColumn<int>(
    'exam_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    cardsToReview,
    streakDays,
    progress,
    hasExam,
    examDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subjects';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subject> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('cards_to_review')) {
      context.handle(
        _cardsToReviewMeta,
        cardsToReview.isAcceptableOrUnknown(
          data['cards_to_review']!,
          _cardsToReviewMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cardsToReviewMeta);
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_streakDaysMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('has_exam')) {
      context.handle(
        _hasExamMeta,
        hasExam.isAcceptableOrUnknown(data['has_exam']!, _hasExamMeta),
      );
    } else if (isInserting) {
      context.missing(_hasExamMeta);
    }
    if (data.containsKey('exam_date')) {
      context.handle(
        _examDateMeta,
        examDate.isAcceptableOrUnknown(data['exam_date']!, _examDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      cardsToReview: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cards_to_review'],
      )!,
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      hasExam: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_exam'],
      )!,
      examDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exam_date'],
      ),
    );
  }

  @override
  $SubjectsTable createAlias(String alias) {
    return $SubjectsTable(attachedDatabase, alias);
  }
}

class Subject extends DataClass implements Insertable<Subject> {
  final String id;
  final String title;
  final int cardsToReview;
  final int streakDays;
  final double progress;
  final bool hasExam;
  final int? examDate;
  const Subject({
    required this.id,
    required this.title,
    required this.cardsToReview,
    required this.streakDays,
    required this.progress,
    required this.hasExam,
    this.examDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['cards_to_review'] = Variable<int>(cardsToReview);
    map['streak_days'] = Variable<int>(streakDays);
    map['progress'] = Variable<double>(progress);
    map['has_exam'] = Variable<bool>(hasExam);
    if (!nullToAbsent || examDate != null) {
      map['exam_date'] = Variable<int>(examDate);
    }
    return map;
  }

  SubjectsCompanion toCompanion(bool nullToAbsent) {
    return SubjectsCompanion(
      id: Value(id),
      title: Value(title),
      cardsToReview: Value(cardsToReview),
      streakDays: Value(streakDays),
      progress: Value(progress),
      hasExam: Value(hasExam),
      examDate: examDate == null && nullToAbsent
          ? const Value.absent()
          : Value(examDate),
    );
  }

  factory Subject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subject(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      cardsToReview: serializer.fromJson<int>(json['cardsToReview']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      progress: serializer.fromJson<double>(json['progress']),
      hasExam: serializer.fromJson<bool>(json['hasExam']),
      examDate: serializer.fromJson<int?>(json['examDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'cardsToReview': serializer.toJson<int>(cardsToReview),
      'streakDays': serializer.toJson<int>(streakDays),
      'progress': serializer.toJson<double>(progress),
      'hasExam': serializer.toJson<bool>(hasExam),
      'examDate': serializer.toJson<int?>(examDate),
    };
  }

  Subject copyWith({
    String? id,
    String? title,
    int? cardsToReview,
    int? streakDays,
    double? progress,
    bool? hasExam,
    Value<int?> examDate = const Value.absent(),
  }) => Subject(
    id: id ?? this.id,
    title: title ?? this.title,
    cardsToReview: cardsToReview ?? this.cardsToReview,
    streakDays: streakDays ?? this.streakDays,
    progress: progress ?? this.progress,
    hasExam: hasExam ?? this.hasExam,
    examDate: examDate.present ? examDate.value : this.examDate,
  );
  Subject copyWithCompanion(SubjectsCompanion data) {
    return Subject(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      cardsToReview: data.cardsToReview.present
          ? data.cardsToReview.value
          : this.cardsToReview,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      progress: data.progress.present ? data.progress.value : this.progress,
      hasExam: data.hasExam.present ? data.hasExam.value : this.hasExam,
      examDate: data.examDate.present ? data.examDate.value : this.examDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subject(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('cardsToReview: $cardsToReview, ')
          ..write('streakDays: $streakDays, ')
          ..write('progress: $progress, ')
          ..write('hasExam: $hasExam, ')
          ..write('examDate: $examDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    cardsToReview,
    streakDays,
    progress,
    hasExam,
    examDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subject &&
          other.id == this.id &&
          other.title == this.title &&
          other.cardsToReview == this.cardsToReview &&
          other.streakDays == this.streakDays &&
          other.progress == this.progress &&
          other.hasExam == this.hasExam &&
          other.examDate == this.examDate);
}

class SubjectsCompanion extends UpdateCompanion<Subject> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> cardsToReview;
  final Value<int> streakDays;
  final Value<double> progress;
  final Value<bool> hasExam;
  final Value<int?> examDate;
  final Value<int> rowid;
  const SubjectsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.cardsToReview = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.progress = const Value.absent(),
    this.hasExam = const Value.absent(),
    this.examDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubjectsCompanion.insert({
    required String id,
    required String title,
    required int cardsToReview,
    required int streakDays,
    required double progress,
    required bool hasExam,
    this.examDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       cardsToReview = Value(cardsToReview),
       streakDays = Value(streakDays),
       progress = Value(progress),
       hasExam = Value(hasExam);
  static Insertable<Subject> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? cardsToReview,
    Expression<int>? streakDays,
    Expression<double>? progress,
    Expression<bool>? hasExam,
    Expression<int>? examDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (cardsToReview != null) 'cards_to_review': cardsToReview,
      if (streakDays != null) 'streak_days': streakDays,
      if (progress != null) 'progress': progress,
      if (hasExam != null) 'has_exam': hasExam,
      if (examDate != null) 'exam_date': examDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? cardsToReview,
    Value<int>? streakDays,
    Value<double>? progress,
    Value<bool>? hasExam,
    Value<int?>? examDate,
    Value<int>? rowid,
  }) {
    return SubjectsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      cardsToReview: cardsToReview ?? this.cardsToReview,
      streakDays: streakDays ?? this.streakDays,
      progress: progress ?? this.progress,
      hasExam: hasExam ?? this.hasExam,
      examDate: examDate ?? this.examDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (cardsToReview.present) {
      map['cards_to_review'] = Variable<int>(cardsToReview.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (hasExam.present) {
      map['has_exam'] = Variable<bool>(hasExam.value);
    }
    if (examDate.present) {
      map['exam_date'] = Variable<int>(examDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubjectsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('cardsToReview: $cardsToReview, ')
          ..write('streakDays: $streakDays, ')
          ..write('progress: $progress, ')
          ..write('hasExam: $hasExam, ')
          ..write('examDate: $examDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FlashcardsTable extends Flashcards
    with TableInfo<$FlashcardsTable, Flashcard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlashcardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectIdMeta = const VerificationMeta(
    'subjectId',
  );
  @override
  late final GeneratedColumn<String> subjectId = GeneratedColumn<String>(
    'subject_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES subjects (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionMeta = const VerificationMeta(
    'question',
  );
  @override
  late final GeneratedColumn<String> question = GeneratedColumn<String>(
    'question',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedMeta = const VerificationMeta(
    'lastReviewed',
  );
  @override
  late final GeneratedColumn<int> lastReviewed = GeneratedColumn<int>(
    'last_reviewed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectId,
    question,
    answer,
    lastReviewed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flashcards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Flashcard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('question')) {
      context.handle(
        _questionMeta,
        question.isAcceptableOrUnknown(data['question']!, _questionMeta),
      );
    } else if (isInserting) {
      context.missing(_questionMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('last_reviewed')) {
      context.handle(
        _lastReviewedMeta,
        lastReviewed.isAcceptableOrUnknown(
          data['last_reviewed']!,
          _lastReviewedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Flashcard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Flashcard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      question: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      lastReviewed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed'],
      ),
    );
  }

  @override
  $FlashcardsTable createAlias(String alias) {
    return $FlashcardsTable(attachedDatabase, alias);
  }
}

class Flashcard extends DataClass implements Insertable<Flashcard> {
  final String id;
  final String subjectId;
  final String question;
  final String answer;
  final int? lastReviewed;
  const Flashcard({
    required this.id,
    required this.subjectId,
    required this.question,
    required this.answer,
    this.lastReviewed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_id'] = Variable<String>(subjectId);
    map['question'] = Variable<String>(question);
    map['answer'] = Variable<String>(answer);
    if (!nullToAbsent || lastReviewed != null) {
      map['last_reviewed'] = Variable<int>(lastReviewed);
    }
    return map;
  }

  FlashcardsCompanion toCompanion(bool nullToAbsent) {
    return FlashcardsCompanion(
      id: Value(id),
      subjectId: Value(subjectId),
      question: Value(question),
      answer: Value(answer),
      lastReviewed: lastReviewed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewed),
    );
  }

  factory Flashcard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Flashcard(
      id: serializer.fromJson<String>(json['id']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      question: serializer.fromJson<String>(json['question']),
      answer: serializer.fromJson<String>(json['answer']),
      lastReviewed: serializer.fromJson<int?>(json['lastReviewed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectId': serializer.toJson<String>(subjectId),
      'question': serializer.toJson<String>(question),
      'answer': serializer.toJson<String>(answer),
      'lastReviewed': serializer.toJson<int?>(lastReviewed),
    };
  }

  Flashcard copyWith({
    String? id,
    String? subjectId,
    String? question,
    String? answer,
    Value<int?> lastReviewed = const Value.absent(),
  }) => Flashcard(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    lastReviewed: lastReviewed.present ? lastReviewed.value : this.lastReviewed,
  );
  Flashcard copyWithCompanion(FlashcardsCompanion data) {
    return Flashcard(
      id: data.id.present ? data.id.value : this.id,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      question: data.question.present ? data.question.value : this.question,
      answer: data.answer.present ? data.answer.value : this.answer,
      lastReviewed: data.lastReviewed.present
          ? data.lastReviewed.value
          : this.lastReviewed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Flashcard(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('lastReviewed: $lastReviewed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subjectId, question, answer, lastReviewed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Flashcard &&
          other.id == this.id &&
          other.subjectId == this.subjectId &&
          other.question == this.question &&
          other.answer == this.answer &&
          other.lastReviewed == this.lastReviewed);
}

class FlashcardsCompanion extends UpdateCompanion<Flashcard> {
  final Value<String> id;
  final Value<String> subjectId;
  final Value<String> question;
  final Value<String> answer;
  final Value<int?> lastReviewed;
  final Value<int> rowid;
  const FlashcardsCompanion({
    this.id = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.question = const Value.absent(),
    this.answer = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FlashcardsCompanion.insert({
    required String id,
    required String subjectId,
    required String question,
    required String answer,
    this.lastReviewed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectId = Value(subjectId),
       question = Value(question),
       answer = Value(answer);
  static Insertable<Flashcard> custom({
    Expression<String>? id,
    Expression<String>? subjectId,
    Expression<String>? question,
    Expression<String>? answer,
    Expression<int>? lastReviewed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectId != null) 'subject_id': subjectId,
      if (question != null) 'question': question,
      if (answer != null) 'answer': answer,
      if (lastReviewed != null) 'last_reviewed': lastReviewed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FlashcardsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectId,
    Value<String>? question,
    Value<String>? answer,
    Value<int?>? lastReviewed,
    Value<int>? rowid,
  }) {
    return FlashcardsCompanion(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (question.present) {
      map['question'] = Variable<String>(question.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (lastReviewed.present) {
      map['last_reviewed'] = Variable<int>(lastReviewed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardsCompanion(')
          ..write('id: $id, ')
          ..write('subjectId: $subjectId, ')
          ..write('question: $question, ')
          ..write('answer: $answer, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>(
    'period',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentValueMeta = const VerificationMeta(
    'currentValue',
  );
  @override
  late final GeneratedColumn<int> currentValue = GeneratedColumn<int>(
    'current_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastResetMeta = const VerificationMeta(
    'lastReset',
  );
  @override
  late final GeneratedColumn<int> lastReset = GeneratedColumn<int>(
    'last_reset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    period,
    currentValue,
    targetValue,
    createdAt,
    lastReset,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('period')) {
      context.handle(
        _periodMeta,
        period.isAcceptableOrUnknown(data['period']!, _periodMeta),
      );
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('current_value')) {
      context.handle(
        _currentValueMeta,
        currentValue.isAcceptableOrUnknown(
          data['current_value']!,
          _currentValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentValueMeta);
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_reset')) {
      context.handle(
        _lastResetMeta,
        lastReset.isAcceptableOrUnknown(data['last_reset']!, _lastResetMeta),
      );
    } else if (isInserting) {
      context.missing(_lastResetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      period: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period'],
      )!,
      currentValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_value'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      lastReset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reset'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final String id;
  final String title;
  final String period;
  final int currentValue;
  final int targetValue;
  final int createdAt;
  final int lastReset;
  const Goal({
    required this.id,
    required this.title,
    required this.period,
    required this.currentValue,
    required this.targetValue,
    required this.createdAt,
    required this.lastReset,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['period'] = Variable<String>(period);
    map['current_value'] = Variable<int>(currentValue);
    map['target_value'] = Variable<int>(targetValue);
    map['created_at'] = Variable<int>(createdAt);
    map['last_reset'] = Variable<int>(lastReset);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      title: Value(title),
      period: Value(period),
      currentValue: Value(currentValue),
      targetValue: Value(targetValue),
      createdAt: Value(createdAt),
      lastReset: Value(lastReset),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      period: serializer.fromJson<String>(json['period']),
      currentValue: serializer.fromJson<int>(json['currentValue']),
      targetValue: serializer.fromJson<int>(json['targetValue']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      lastReset: serializer.fromJson<int>(json['lastReset']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'period': serializer.toJson<String>(period),
      'currentValue': serializer.toJson<int>(currentValue),
      'targetValue': serializer.toJson<int>(targetValue),
      'createdAt': serializer.toJson<int>(createdAt),
      'lastReset': serializer.toJson<int>(lastReset),
    };
  }

  Goal copyWith({
    String? id,
    String? title,
    String? period,
    int? currentValue,
    int? targetValue,
    int? createdAt,
    int? lastReset,
  }) => Goal(
    id: id ?? this.id,
    title: title ?? this.title,
    period: period ?? this.period,
    currentValue: currentValue ?? this.currentValue,
    targetValue: targetValue ?? this.targetValue,
    createdAt: createdAt ?? this.createdAt,
    lastReset: lastReset ?? this.lastReset,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      period: data.period.present ? data.period.value : this.period,
      currentValue: data.currentValue.present
          ? data.currentValue.value
          : this.currentValue,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastReset: data.lastReset.present ? data.lastReset.value : this.lastReset,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('period: $period, ')
          ..write('currentValue: $currentValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastReset: $lastReset')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    period,
    currentValue,
    targetValue,
    createdAt,
    lastReset,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.title == this.title &&
          other.period == this.period &&
          other.currentValue == this.currentValue &&
          other.targetValue == this.targetValue &&
          other.createdAt == this.createdAt &&
          other.lastReset == this.lastReset);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> period;
  final Value<int> currentValue;
  final Value<int> targetValue;
  final Value<int> createdAt;
  final Value<int> lastReset;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.period = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastReset = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String title,
    required String period,
    required int currentValue,
    required int targetValue,
    required int createdAt,
    required int lastReset,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       period = Value(period),
       currentValue = Value(currentValue),
       targetValue = Value(targetValue),
       createdAt = Value(createdAt),
       lastReset = Value(lastReset);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? period,
    Expression<int>? currentValue,
    Expression<int>? targetValue,
    Expression<int>? createdAt,
    Expression<int>? lastReset,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (period != null) 'period': period,
      if (currentValue != null) 'current_value': currentValue,
      if (targetValue != null) 'target_value': targetValue,
      if (createdAt != null) 'created_at': createdAt,
      if (lastReset != null) 'last_reset': lastReset,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? period,
    Value<int>? currentValue,
    Value<int>? targetValue,
    Value<int>? createdAt,
    Value<int>? lastReset,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      period: period ?? this.period,
      currentValue: currentValue ?? this.currentValue,
      targetValue: targetValue ?? this.targetValue,
      createdAt: createdAt ?? this.createdAt,
      lastReset: lastReset ?? this.lastReset,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (currentValue.present) {
      map['current_value'] = Variable<int>(currentValue.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (lastReset.present) {
      map['last_reset'] = Variable<int>(lastReset.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('period: $period, ')
          ..write('currentValue: $currentValue, ')
          ..write('targetValue: $targetValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastReset: $lastReset, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FocusLogsTable extends FocusLogs
    with TableInfo<$FocusLogsTable, FocusLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FocusLogsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<int> timestamp = GeneratedColumn<int>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    targetId,
    targetType,
    durationSeconds,
    timestamp,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'focus_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FocusLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTypeMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FocusLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FocusLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp'],
      )!,
    );
  }

  @override
  $FocusLogsTable createAlias(String alias) {
    return $FocusLogsTable(attachedDatabase, alias);
  }
}

class FocusLog extends DataClass implements Insertable<FocusLog> {
  /// ID local autoincremental.
  final int id;

  /// ID da entidade relacionada ao foco.
  final String targetId;

  /// Tipo da entidade relacionada.
  ///
  /// Exemplos:
  /// - task
  /// - habit
  /// - study
  /// - goal
  final String targetType;

  /// Duração da sessão em segundos.
  final int durationSeconds;

  /// Timestamp Unix da sessão.
  final int timestamp;
  const FocusLog({
    required this.id,
    required this.targetId,
    required this.targetType,
    required this.durationSeconds,
    required this.timestamp,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_id'] = Variable<String>(targetId);
    map['target_type'] = Variable<String>(targetType);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['timestamp'] = Variable<int>(timestamp);
    return map;
  }

  FocusLogsCompanion toCompanion(bool nullToAbsent) {
    return FocusLogsCompanion(
      id: Value(id),
      targetId: Value(targetId),
      targetType: Value(targetType),
      durationSeconds: Value(durationSeconds),
      timestamp: Value(timestamp),
    );
  }

  factory FocusLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FocusLog(
      id: serializer.fromJson<int>(json['id']),
      targetId: serializer.fromJson<String>(json['targetId']),
      targetType: serializer.fromJson<String>(json['targetType']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      timestamp: serializer.fromJson<int>(json['timestamp']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'targetId': serializer.toJson<String>(targetId),
      'targetType': serializer.toJson<String>(targetType),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'timestamp': serializer.toJson<int>(timestamp),
    };
  }

  FocusLog copyWith({
    int? id,
    String? targetId,
    String? targetType,
    int? durationSeconds,
    int? timestamp,
  }) => FocusLog(
    id: id ?? this.id,
    targetId: targetId ?? this.targetId,
    targetType: targetType ?? this.targetType,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    timestamp: timestamp ?? this.timestamp,
  );
  FocusLog copyWithCompanion(FocusLogsCompanion data) {
    return FocusLog(
      id: data.id.present ? data.id.value : this.id,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FocusLog(')
          ..write('id: $id, ')
          ..write('targetId: $targetId, ')
          ..write('targetType: $targetType, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, targetId, targetType, durationSeconds, timestamp);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FocusLog &&
          other.id == this.id &&
          other.targetId == this.targetId &&
          other.targetType == this.targetType &&
          other.durationSeconds == this.durationSeconds &&
          other.timestamp == this.timestamp);
}

class FocusLogsCompanion extends UpdateCompanion<FocusLog> {
  final Value<int> id;
  final Value<String> targetId;
  final Value<String> targetType;
  final Value<int> durationSeconds;
  final Value<int> timestamp;
  const FocusLogsCompanion({
    this.id = const Value.absent(),
    this.targetId = const Value.absent(),
    this.targetType = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.timestamp = const Value.absent(),
  });
  FocusLogsCompanion.insert({
    this.id = const Value.absent(),
    required String targetId,
    required String targetType,
    required int durationSeconds,
    required int timestamp,
  }) : targetId = Value(targetId),
       targetType = Value(targetType),
       durationSeconds = Value(durationSeconds),
       timestamp = Value(timestamp);
  static Insertable<FocusLog> custom({
    Expression<int>? id,
    Expression<String>? targetId,
    Expression<String>? targetType,
    Expression<int>? durationSeconds,
    Expression<int>? timestamp,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetId != null) 'target_id': targetId,
      if (targetType != null) 'target_type': targetType,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (timestamp != null) 'timestamp': timestamp,
    });
  }

  FocusLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? targetId,
    Value<String>? targetType,
    Value<int>? durationSeconds,
    Value<int>? timestamp,
  }) {
    return FocusLogsCompanion(
      id: id ?? this.id,
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<int>(timestamp.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FocusLogsCompanion(')
          ..write('id: $id, ')
          ..write('targetId: $targetId, ')
          ..write('targetType: $targetType, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('timestamp: $timestamp')
          ..write(')'))
        .toString();
  }
}

class $CheckInTableTable extends CheckInTable
    with TableInfo<$CheckInTableTable, CheckInEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _energyMeta = const VerificationMeta('energy');
  @override
  late final GeneratedColumn<double> energy = GeneratedColumn<double>(
    'energy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<double> focus = GeneratedColumn<double>(
    'focus',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motivationMeta = const VerificationMeta(
    'motivation',
  );
  @override
  late final GeneratedColumn<double> motivation = GeneratedColumn<double>(
    'motivation',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    energy,
    focus,
    motivation,
    createdAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_in_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckInEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('energy')) {
      context.handle(
        _energyMeta,
        energy.isAcceptableOrUnknown(data['energy']!, _energyMeta),
      );
    } else if (isInserting) {
      context.missing(_energyMeta);
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    } else if (isInserting) {
      context.missing(_focusMeta);
    }
    if (data.containsKey('motivation')) {
      context.handle(
        _motivationMeta,
        motivation.isAcceptableOrUnknown(data['motivation']!, _motivationMeta),
      );
    } else if (isInserting) {
      context.missing(_motivationMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckInEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckInEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      energy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}energy'],
      )!,
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}focus'],
      )!,
      motivation: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}motivation'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
    );
  }

  @override
  $CheckInTableTable createAlias(String alias) {
    return $CheckInTableTable(attachedDatabase, alias);
  }
}

class CheckInEntry extends DataClass implements Insertable<CheckInEntry> {
  final String id;
  final double energy;
  final double focus;
  final double motivation;
  final DateTime createdAt;
  final bool isSynced;
  const CheckInEntry({
    required this.id,
    required this.energy,
    required this.focus,
    required this.motivation,
    required this.createdAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['energy'] = Variable<double>(energy);
    map['focus'] = Variable<double>(focus);
    map['motivation'] = Variable<double>(motivation);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  CheckInTableCompanion toCompanion(bool nullToAbsent) {
    return CheckInTableCompanion(
      id: Value(id),
      energy: Value(energy),
      focus: Value(focus),
      motivation: Value(motivation),
      createdAt: Value(createdAt),
      isSynced: Value(isSynced),
    );
  }

  factory CheckInEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckInEntry(
      id: serializer.fromJson<String>(json['id']),
      energy: serializer.fromJson<double>(json['energy']),
      focus: serializer.fromJson<double>(json['focus']),
      motivation: serializer.fromJson<double>(json['motivation']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'energy': serializer.toJson<double>(energy),
      'focus': serializer.toJson<double>(focus),
      'motivation': serializer.toJson<double>(motivation),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  CheckInEntry copyWith({
    String? id,
    double? energy,
    double? focus,
    double? motivation,
    DateTime? createdAt,
    bool? isSynced,
  }) => CheckInEntry(
    id: id ?? this.id,
    energy: energy ?? this.energy,
    focus: focus ?? this.focus,
    motivation: motivation ?? this.motivation,
    createdAt: createdAt ?? this.createdAt,
    isSynced: isSynced ?? this.isSynced,
  );
  CheckInEntry copyWithCompanion(CheckInTableCompanion data) {
    return CheckInEntry(
      id: data.id.present ? data.id.value : this.id,
      energy: data.energy.present ? data.energy.value : this.energy,
      focus: data.focus.present ? data.focus.value : this.focus,
      motivation: data.motivation.present
          ? data.motivation.value
          : this.motivation,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckInEntry(')
          ..write('id: $id, ')
          ..write('energy: $energy, ')
          ..write('focus: $focus, ')
          ..write('motivation: $motivation, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, energy, focus, motivation, createdAt, isSynced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckInEntry &&
          other.id == this.id &&
          other.energy == this.energy &&
          other.focus == this.focus &&
          other.motivation == this.motivation &&
          other.createdAt == this.createdAt &&
          other.isSynced == this.isSynced);
}

class CheckInTableCompanion extends UpdateCompanion<CheckInEntry> {
  final Value<String> id;
  final Value<double> energy;
  final Value<double> focus;
  final Value<double> motivation;
  final Value<DateTime> createdAt;
  final Value<bool> isSynced;
  final Value<int> rowid;
  const CheckInTableCompanion({
    this.id = const Value.absent(),
    this.energy = const Value.absent(),
    this.focus = const Value.absent(),
    this.motivation = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInTableCompanion.insert({
    required String id,
    required double energy,
    required double focus,
    required double motivation,
    required DateTime createdAt,
    this.isSynced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       energy = Value(energy),
       focus = Value(focus),
       motivation = Value(motivation),
       createdAt = Value(createdAt);
  static Insertable<CheckInEntry> custom({
    Expression<String>? id,
    Expression<double>? energy,
    Expression<double>? focus,
    Expression<double>? motivation,
    Expression<DateTime>? createdAt,
    Expression<bool>? isSynced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (energy != null) 'energy': energy,
      if (focus != null) 'focus': focus,
      if (motivation != null) 'motivation': motivation,
      if (createdAt != null) 'created_at': createdAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInTableCompanion copyWith({
    Value<String>? id,
    Value<double>? energy,
    Value<double>? focus,
    Value<double>? motivation,
    Value<DateTime>? createdAt,
    Value<bool>? isSynced,
    Value<int>? rowid,
  }) {
    return CheckInTableCompanion(
      id: id ?? this.id,
      energy: energy ?? this.energy,
      focus: focus ?? this.focus,
      motivation: motivation ?? this.motivation,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (energy.present) {
      map['energy'] = Variable<double>(energy.value);
    }
    if (focus.present) {
      map['focus'] = Variable<double>(focus.value);
    }
    if (motivation.present) {
      map['motivation'] = Variable<double>(motivation.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInTableCompanion(')
          ..write('id: $id, ')
          ..write('energy: $energy, ')
          ..write('focus: $focus, ')
          ..write('motivation: $motivation, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTableTable extends NotificationsTable
    with TableInfo<$NotificationsTableTable, NotificationsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleTypeMeta = const VerificationMeta(
    'moduleType',
  );
  @override
  late final GeneratedColumn<String> moduleType = GeneratedColumn<String>(
    'module_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeMeta = const VerificationMeta('route');
  @override
  late final GeneratedColumn<String> route = GeneratedColumn<String>(
    'route',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
    'is_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    description,
    priority,
    moduleType,
    route,
    isRead,
    isCompleted,
    dueDate,
    createdAt,
    occurrenceKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('module_type')) {
      context.handle(
        _moduleTypeMeta,
        moduleType.isAcceptableOrUnknown(data['module_type']!, _moduleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_moduleTypeMeta);
    }
    if (data.containsKey('route')) {
      context.handle(
        _routeMeta,
        route.isAcceptableOrUnknown(data['route']!, _routeMeta),
      );
    } else if (isInserting) {
      context.missing(_routeMeta);
    }
    if (data.containsKey('is_read')) {
      context.handle(
        _isReadMeta,
        isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      moduleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_type'],
      )!,
      route: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route'],
      )!,
      isRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_read'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      ),
    );
  }

  @override
  $NotificationsTableTable createAlias(String alias) {
    return $NotificationsTableTable(attachedDatabase, alias);
  }
}

class NotificationsTableData extends DataClass
    implements Insertable<NotificationsTableData> {
  final String id;
  final String title;
  final String description;
  final String priority;
  final String moduleType;
  final String route;
  final bool isRead;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime createdAt;
  final String? occurrenceKey;
  const NotificationsTableData({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.moduleType,
    required this.route,
    required this.isRead,
    required this.isCompleted,
    this.dueDate,
    required this.createdAt,
    this.occurrenceKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['priority'] = Variable<String>(priority);
    map['module_type'] = Variable<String>(moduleType);
    map['route'] = Variable<String>(route);
    map['is_read'] = Variable<bool>(isRead);
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || occurrenceKey != null) {
      map['occurrence_key'] = Variable<String>(occurrenceKey);
    }
    return map;
  }

  NotificationsTableCompanion toCompanion(bool nullToAbsent) {
    return NotificationsTableCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      priority: Value(priority),
      moduleType: Value(moduleType),
      route: Value(route),
      isRead: Value(isRead),
      isCompleted: Value(isCompleted),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      createdAt: Value(createdAt),
      occurrenceKey: occurrenceKey == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceKey),
    );
  }

  factory NotificationsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      priority: serializer.fromJson<String>(json['priority']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      route: serializer.fromJson<String>(json['route']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      occurrenceKey: serializer.fromJson<String?>(json['occurrenceKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'priority': serializer.toJson<String>(priority),
      'moduleType': serializer.toJson<String>(moduleType),
      'route': serializer.toJson<String>(route),
      'isRead': serializer.toJson<bool>(isRead),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'occurrenceKey': serializer.toJson<String?>(occurrenceKey),
    };
  }

  NotificationsTableData copyWith({
    String? id,
    String? title,
    String? description,
    String? priority,
    String? moduleType,
    String? route,
    bool? isRead,
    bool? isCompleted,
    Value<DateTime?> dueDate = const Value.absent(),
    DateTime? createdAt,
    Value<String?> occurrenceKey = const Value.absent(),
  }) => NotificationsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    moduleType: moduleType ?? this.moduleType,
    route: route ?? this.route,
    isRead: isRead ?? this.isRead,
    isCompleted: isCompleted ?? this.isCompleted,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    createdAt: createdAt ?? this.createdAt,
    occurrenceKey: occurrenceKey.present
        ? occurrenceKey.value
        : this.occurrenceKey,
  );
  NotificationsTableData copyWithCompanion(NotificationsTableCompanion data) {
    return NotificationsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      priority: data.priority.present ? data.priority.value : this.priority,
      moduleType: data.moduleType.present
          ? data.moduleType.value
          : this.moduleType,
      route: data.route.present ? data.route.value : this.route,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('moduleType: $moduleType, ')
          ..write('route: $route, ')
          ..write('isRead: $isRead, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('occurrenceKey: $occurrenceKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    priority,
    moduleType,
    route,
    isRead,
    isCompleted,
    dueDate,
    createdAt,
    occurrenceKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.description == this.description &&
          other.priority == this.priority &&
          other.moduleType == this.moduleType &&
          other.route == this.route &&
          other.isRead == this.isRead &&
          other.isCompleted == this.isCompleted &&
          other.dueDate == this.dueDate &&
          other.createdAt == this.createdAt &&
          other.occurrenceKey == this.occurrenceKey);
}

class NotificationsTableCompanion
    extends UpdateCompanion<NotificationsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> description;
  final Value<String> priority;
  final Value<String> moduleType;
  final Value<String> route;
  final Value<bool> isRead;
  final Value<bool> isCompleted;
  final Value<DateTime?> dueDate;
  final Value<DateTime> createdAt;
  final Value<String?> occurrenceKey;
  final Value<int> rowid;
  const NotificationsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.priority = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.route = const Value.absent(),
    this.isRead = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsTableCompanion.insert({
    required String id,
    required String title,
    required String description,
    required String priority,
    required String moduleType,
    required String route,
    this.isRead = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.dueDate = const Value.absent(),
    required DateTime createdAt,
    this.occurrenceKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       description = Value(description),
       priority = Value(priority),
       moduleType = Value(moduleType),
       route = Value(route),
       createdAt = Value(createdAt);
  static Insertable<NotificationsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? priority,
    Expression<String>? moduleType,
    Expression<String>? route,
    Expression<bool>? isRead,
    Expression<bool>? isCompleted,
    Expression<DateTime>? dueDate,
    Expression<DateTime>? createdAt,
    Expression<String>? occurrenceKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (moduleType != null) 'module_type': moduleType,
      if (route != null) 'route': route,
      if (isRead != null) 'is_read': isRead,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (dueDate != null) 'due_date': dueDate,
      if (createdAt != null) 'created_at': createdAt,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? description,
    Value<String>? priority,
    Value<String>? moduleType,
    Value<String>? route,
    Value<bool>? isRead,
    Value<bool>? isCompleted,
    Value<DateTime?>? dueDate,
    Value<DateTime>? createdAt,
    Value<String?>? occurrenceKey,
    Value<int>? rowid,
  }) {
    return NotificationsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      moduleType: moduleType ?? this.moduleType,
      route: route ?? this.route,
      isRead: isRead ?? this.isRead,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (moduleType.present) {
      map['module_type'] = Variable<String>(moduleType.value);
    }
    if (route.present) {
      map['route'] = Variable<String>(route.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('priority: $priority, ')
          ..write('moduleType: $moduleType, ')
          ..write('route: $route, ')
          ..write('isRead: $isRead, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('dueDate: $dueDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationDismissalsTable extends NotificationDismissals
    with TableInfo<$NotificationDismissalsTable, NotificationDismissal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationDismissalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<String> notificationId = GeneratedColumn<String>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dismissedAtMeta = const VerificationMeta(
    'dismissedAt',
  );
  @override
  late final GeneratedColumn<DateTime> dismissedAt = GeneratedColumn<DateTime>(
    'dismissed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    notificationId,
    occurrenceKey,
    dismissedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_dismissals';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationDismissal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceKeyMeta);
    }
    if (data.containsKey('dismissed_at')) {
      context.handle(
        _dismissedAtMeta,
        dismissedAt.isAcceptableOrUnknown(
          data['dismissed_at']!,
          _dismissedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dismissedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {notificationId, occurrenceKey};
  @override
  NotificationDismissal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationDismissal(
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_id'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      )!,
      dismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dismissed_at'],
      )!,
    );
  }

  @override
  $NotificationDismissalsTable createAlias(String alias) {
    return $NotificationDismissalsTable(attachedDatabase, alias);
  }
}

class NotificationDismissal extends DataClass
    implements Insertable<NotificationDismissal> {
  final String notificationId;
  final String occurrenceKey;
  final DateTime dismissedAt;
  const NotificationDismissal({
    required this.notificationId,
    required this.occurrenceKey,
    required this.dismissedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['notification_id'] = Variable<String>(notificationId);
    map['occurrence_key'] = Variable<String>(occurrenceKey);
    map['dismissed_at'] = Variable<DateTime>(dismissedAt);
    return map;
  }

  NotificationDismissalsCompanion toCompanion(bool nullToAbsent) {
    return NotificationDismissalsCompanion(
      notificationId: Value(notificationId),
      occurrenceKey: Value(occurrenceKey),
      dismissedAt: Value(dismissedAt),
    );
  }

  factory NotificationDismissal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationDismissal(
      notificationId: serializer.fromJson<String>(json['notificationId']),
      occurrenceKey: serializer.fromJson<String>(json['occurrenceKey']),
      dismissedAt: serializer.fromJson<DateTime>(json['dismissedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'notificationId': serializer.toJson<String>(notificationId),
      'occurrenceKey': serializer.toJson<String>(occurrenceKey),
      'dismissedAt': serializer.toJson<DateTime>(dismissedAt),
    };
  }

  NotificationDismissal copyWith({
    String? notificationId,
    String? occurrenceKey,
    DateTime? dismissedAt,
  }) => NotificationDismissal(
    notificationId: notificationId ?? this.notificationId,
    occurrenceKey: occurrenceKey ?? this.occurrenceKey,
    dismissedAt: dismissedAt ?? this.dismissedAt,
  );
  NotificationDismissal copyWithCompanion(
    NotificationDismissalsCompanion data,
  ) {
    return NotificationDismissal(
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
      dismissedAt: data.dismissedAt.present
          ? data.dismissedAt.value
          : this.dismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDismissal(')
          ..write('notificationId: $notificationId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('dismissedAt: $dismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(notificationId, occurrenceKey, dismissedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationDismissal &&
          other.notificationId == this.notificationId &&
          other.occurrenceKey == this.occurrenceKey &&
          other.dismissedAt == this.dismissedAt);
}

class NotificationDismissalsCompanion
    extends UpdateCompanion<NotificationDismissal> {
  final Value<String> notificationId;
  final Value<String> occurrenceKey;
  final Value<DateTime> dismissedAt;
  final Value<int> rowid;
  const NotificationDismissalsCompanion({
    this.notificationId = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.dismissedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationDismissalsCompanion.insert({
    required String notificationId,
    required String occurrenceKey,
    required DateTime dismissedAt,
    this.rowid = const Value.absent(),
  }) : notificationId = Value(notificationId),
       occurrenceKey = Value(occurrenceKey),
       dismissedAt = Value(dismissedAt);
  static Insertable<NotificationDismissal> custom({
    Expression<String>? notificationId,
    Expression<String>? occurrenceKey,
    Expression<DateTime>? dismissedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (notificationId != null) 'notification_id': notificationId,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (dismissedAt != null) 'dismissed_at': dismissedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationDismissalsCompanion copyWith({
    Value<String>? notificationId,
    Value<String>? occurrenceKey,
    Value<DateTime>? dismissedAt,
    Value<int>? rowid,
  }) {
    return NotificationDismissalsCompanion(
      notificationId: notificationId ?? this.notificationId,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      dismissedAt: dismissedAt ?? this.dismissedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (notificationId.present) {
      map['notification_id'] = Variable<String>(notificationId.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (dismissedAt.present) {
      map['dismissed_at'] = Variable<DateTime>(dismissedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDismissalsCompanion(')
          ..write('notificationId: $notificationId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('dismissedAt: $dismissedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTableTable extends SyncQueueTable
    with TableInfo<$SyncQueueTableTable, SyncQueueTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ownerUidMeta = const VerificationMeta(
    'ownerUid',
  );
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
    'owner_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectionMeta = const VerificationMeta(
    'collection',
  );
  @override
  late final GeneratedColumn<String> collection = GeneratedColumn<String>(
    'collection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationTypeMeta = const VerificationMeta(
    'operationType',
  );
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
    'operation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncQueuePersistenceStatus.pending),
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<int> lastAttemptAt = GeneratedColumn<int>(
    'last_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerUid,
    collection,
    docId,
    operationType,
    payloadJson,
    createdAt,
    isSynced,
    status,
    lastErrorCode,
    attemptCount,
    lastAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncQueueTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_uid')) {
      context.handle(
        _ownerUidMeta,
        ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta),
      );
    }
    if (data.containsKey('collection')) {
      context.handle(
        _collectionMeta,
        collection.isAcceptableOrUnknown(data['collection']!, _collectionMeta),
      );
    } else if (isInserting) {
      context.missing(_collectionMeta);
    }
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    if (data.containsKey('operation_type')) {
      context.handle(
        _operationTypeMeta,
        operationType.isAcceptableOrUnknown(
          data['operation_type']!,
          _operationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_uid'],
      ),
      collection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
      operationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_attempt_at'],
      ),
    );
  }

  @override
  $SyncQueueTableTable createAlias(String alias) {
    return $SyncQueueTableTable(attachedDatabase, alias);
  }
}

class SyncQueueTableData extends DataClass
    implements Insertable<SyncQueueTableData> {
  /// ID local da operação de sincronização.
  ///
  /// Autoincremental para preservar a ordem FIFO.
  final int id;

  /// UID autenticado que originou a operação.
  ///
  /// Nullable somente para preservar e quarentenar linhas legadas, cujo
  /// ownership não pode ser inferido de forma segura durante a migração.
  final String? ownerUid;

  /// Coleção lógica do Firebase.
  ///
  /// Exemplos:
  /// - medications
  /// - health_info
  /// - transactions
  /// - habits
  final String collection;

  /// ID do documento no Firebase.
  final String docId;

  /// Tipo da operação.
  ///
  /// Valores esperados:
  /// - create
  /// - update
  /// - delete
  final String operationType;

  /// Dados necessários para executar a operação.
  ///
  /// Deve ser JSON válido.
  final String payloadJson;

  /// Timestamp Unix em milissegundos.
  ///
  /// Utilizado para ordenação e auditoria.
  final int createdAt;

  /// Indica se a operação já foi processada com sucesso.
  final bool isSynced;

  /// Estado persistente da entrega remota.
  final String status;

  /// Código estável da última falha, sem mensagem ou payload sensível.
  final String? lastErrorCode;

  /// Quantidade de tentativas remotas realizadas.
  final int attemptCount;

  /// Timestamp Unix da última tentativa, em milissegundos.
  final int? lastAttemptAt;
  const SyncQueueTableData({
    required this.id,
    this.ownerUid,
    required this.collection,
    required this.docId,
    required this.operationType,
    required this.payloadJson,
    required this.createdAt,
    required this.isSynced,
    required this.status,
    this.lastErrorCode,
    required this.attemptCount,
    this.lastAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ownerUid != null) {
      map['owner_uid'] = Variable<String>(ownerUid);
    }
    map['collection'] = Variable<String>(collection);
    map['doc_id'] = Variable<String>(docId);
    map['operation_type'] = Variable<String>(operationType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    map['is_synced'] = Variable<bool>(isSynced);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<int>(lastAttemptAt);
    }
    return map;
  }

  SyncQueueTableCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueTableCompanion(
      id: Value(id),
      ownerUid: ownerUid == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUid),
      collection: Value(collection),
      docId: Value(docId),
      operationType: Value(operationType),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      isSynced: Value(isSynced),
      status: Value(status),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      attemptCount: Value(attemptCount),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
    );
  }

  factory SyncQueueTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueTableData(
      id: serializer.fromJson<int>(json['id']),
      ownerUid: serializer.fromJson<String?>(json['ownerUid']),
      collection: serializer.fromJson<String>(json['collection']),
      docId: serializer.fromJson<String>(json['docId']),
      operationType: serializer.fromJson<String>(json['operationType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      status: serializer.fromJson<String>(json['status']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      lastAttemptAt: serializer.fromJson<int?>(json['lastAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerUid': serializer.toJson<String?>(ownerUid),
      'collection': serializer.toJson<String>(collection),
      'docId': serializer.toJson<String>(docId),
      'operationType': serializer.toJson<String>(operationType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'isSynced': serializer.toJson<bool>(isSynced),
      'status': serializer.toJson<String>(status),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'lastAttemptAt': serializer.toJson<int?>(lastAttemptAt),
    };
  }

  SyncQueueTableData copyWith({
    int? id,
    Value<String?> ownerUid = const Value.absent(),
    String? collection,
    String? docId,
    String? operationType,
    String? payloadJson,
    int? createdAt,
    bool? isSynced,
    String? status,
    Value<String?> lastErrorCode = const Value.absent(),
    int? attemptCount,
    Value<int?> lastAttemptAt = const Value.absent(),
  }) => SyncQueueTableData(
    id: id ?? this.id,
    ownerUid: ownerUid.present ? ownerUid.value : this.ownerUid,
    collection: collection ?? this.collection,
    docId: docId ?? this.docId,
    operationType: operationType ?? this.operationType,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    isSynced: isSynced ?? this.isSynced,
    status: status ?? this.status,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    attemptCount: attemptCount ?? this.attemptCount,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
  );
  SyncQueueTableData copyWithCompanion(SyncQueueTableCompanion data) {
    return SyncQueueTableData(
      id: data.id.present ? data.id.value : this.id,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      collection: data.collection.present
          ? data.collection.value
          : this.collection,
      docId: data.docId.present ? data.docId.value : this.docId,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      status: data.status.present ? data.status.value : this.status,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableData(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('collection: $collection, ')
          ..write('docId: $docId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('status: $status, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAt: $lastAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerUid,
    collection,
    docId,
    operationType,
    payloadJson,
    createdAt,
    isSynced,
    status,
    lastErrorCode,
    attemptCount,
    lastAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueTableData &&
          other.id == this.id &&
          other.ownerUid == this.ownerUid &&
          other.collection == this.collection &&
          other.docId == this.docId &&
          other.operationType == this.operationType &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.isSynced == this.isSynced &&
          other.status == this.status &&
          other.lastErrorCode == this.lastErrorCode &&
          other.attemptCount == this.attemptCount &&
          other.lastAttemptAt == this.lastAttemptAt);
}

class SyncQueueTableCompanion extends UpdateCompanion<SyncQueueTableData> {
  final Value<int> id;
  final Value<String?> ownerUid;
  final Value<String> collection;
  final Value<String> docId;
  final Value<String> operationType;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<bool> isSynced;
  final Value<String> status;
  final Value<String?> lastErrorCode;
  final Value<int> attemptCount;
  final Value<int?> lastAttemptAt;
  const SyncQueueTableCompanion({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.collection = const Value.absent(),
    this.docId = const Value.absent(),
    this.operationType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.status = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
  });
  SyncQueueTableCompanion.insert({
    this.id = const Value.absent(),
    this.ownerUid = const Value.absent(),
    required String collection,
    required String docId,
    required String operationType,
    required String payloadJson,
    required int createdAt,
    this.isSynced = const Value.absent(),
    this.status = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
  }) : collection = Value(collection),
       docId = Value(docId),
       operationType = Value(operationType),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt);
  static Insertable<SyncQueueTableData> custom({
    Expression<int>? id,
    Expression<String>? ownerUid,
    Expression<String>? collection,
    Expression<String>? docId,
    Expression<String>? operationType,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<bool>? isSynced,
    Expression<String>? status,
    Expression<String>? lastErrorCode,
    Expression<int>? attemptCount,
    Expression<int>? lastAttemptAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (collection != null) 'collection': collection,
      if (docId != null) 'doc_id': docId,
      if (operationType != null) 'operation_type': operationType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (status != null) 'status': status,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
    });
  }

  SyncQueueTableCompanion copyWith({
    Value<int>? id,
    Value<String?>? ownerUid,
    Value<String>? collection,
    Value<String>? docId,
    Value<String>? operationType,
    Value<String>? payloadJson,
    Value<int>? createdAt,
    Value<bool>? isSynced,
    Value<String>? status,
    Value<String?>? lastErrorCode,
    Value<int>? attemptCount,
    Value<int?>? lastAttemptAt,
  }) {
    return SyncQueueTableCompanion(
      id: id ?? this.id,
      ownerUid: ownerUid ?? this.ownerUid,
      collection: collection ?? this.collection,
      docId: docId ?? this.docId,
      operationType: operationType ?? this.operationType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      status: status ?? this.status,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      attemptCount: attemptCount ?? this.attemptCount,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (collection.present) {
      map['collection'] = Variable<String>(collection.value);
    }
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<int>(lastAttemptAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableCompanion(')
          ..write('id: $id, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('collection: $collection, ')
          ..write('docId: $docId, ')
          ..write('operationType: $operationType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('status: $status, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('lastAttemptAt: $lastAttemptAt')
          ..write(')'))
        .toString();
  }
}

class $WaterV2DailyStatesTable extends WaterV2DailyStates
    with TableInfo<$WaterV2DailyStatesTable, WaterV2DailyState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterV2DailyStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUidMeta = const VerificationMeta(
    'ownerUid',
  );
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
    'owner_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthDayMeta = const VerificationMeta(
    'healthDay',
  );
  @override
  late final GeneratedColumn<String> healthDay = GeneratedColumn<String>(
    'health_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _epochMeta = const VerificationMeta('epoch');
  @override
  late final GeneratedColumn<String> epoch = GeneratedColumn<String>(
    'epoch',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confirmedWaterIntakeMlMeta =
      const VerificationMeta('confirmedWaterIntakeMl');
  @override
  late final GeneratedColumn<int> confirmedWaterIntakeMl = GeneratedColumn<int>(
    'confirmed_water_intake_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reconciledAtUtcMeta = const VerificationMeta(
    'reconciledAtUtc',
  );
  @override
  late final GeneratedColumn<String> reconciledAtUtc = GeneratedColumn<String>(
    'reconciled_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUid,
    healthDay,
    epoch,
    revision,
    confirmedWaterIntakeMl,
    reconciledAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_v2_daily_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterV2DailyState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_uid')) {
      context.handle(
        _ownerUidMeta,
        ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('health_day')) {
      context.handle(
        _healthDayMeta,
        healthDay.isAcceptableOrUnknown(data['health_day']!, _healthDayMeta),
      );
    } else if (isInserting) {
      context.missing(_healthDayMeta);
    }
    if (data.containsKey('epoch')) {
      context.handle(
        _epochMeta,
        epoch.isAcceptableOrUnknown(data['epoch']!, _epochMeta),
      );
    } else if (isInserting) {
      context.missing(_epochMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    if (data.containsKey('confirmed_water_intake_ml')) {
      context.handle(
        _confirmedWaterIntakeMlMeta,
        confirmedWaterIntakeMl.isAcceptableOrUnknown(
          data['confirmed_water_intake_ml']!,
          _confirmedWaterIntakeMlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_confirmedWaterIntakeMlMeta);
    }
    if (data.containsKey('reconciled_at_utc')) {
      context.handle(
        _reconciledAtUtcMeta,
        reconciledAtUtc.isAcceptableOrUnknown(
          data['reconciled_at_utc']!,
          _reconciledAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reconciledAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUid, healthDay};
  @override
  WaterV2DailyState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterV2DailyState(
      ownerUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_uid'],
      )!,
      healthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_day'],
      )!,
      epoch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epoch'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      confirmedWaterIntakeMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confirmed_water_intake_ml'],
      )!,
      reconciledAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reconciled_at_utc'],
      )!,
    );
  }

  @override
  $WaterV2DailyStatesTable createAlias(String alias) {
    return $WaterV2DailyStatesTable(attachedDatabase, alias);
  }
}

class WaterV2DailyState extends DataClass
    implements Insertable<WaterV2DailyState> {
  final String ownerUid;
  final String healthDay;
  final String epoch;
  final int revision;
  final int confirmedWaterIntakeMl;

  /// Canonical UTC text retains milliseconds and records snapshot freshness.
  final String reconciledAtUtc;
  const WaterV2DailyState({
    required this.ownerUid,
    required this.healthDay,
    required this.epoch,
    required this.revision,
    required this.confirmedWaterIntakeMl,
    required this.reconciledAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_uid'] = Variable<String>(ownerUid);
    map['health_day'] = Variable<String>(healthDay);
    map['epoch'] = Variable<String>(epoch);
    map['revision'] = Variable<int>(revision);
    map['confirmed_water_intake_ml'] = Variable<int>(confirmedWaterIntakeMl);
    map['reconciled_at_utc'] = Variable<String>(reconciledAtUtc);
    return map;
  }

  WaterV2DailyStatesCompanion toCompanion(bool nullToAbsent) {
    return WaterV2DailyStatesCompanion(
      ownerUid: Value(ownerUid),
      healthDay: Value(healthDay),
      epoch: Value(epoch),
      revision: Value(revision),
      confirmedWaterIntakeMl: Value(confirmedWaterIntakeMl),
      reconciledAtUtc: Value(reconciledAtUtc),
    );
  }

  factory WaterV2DailyState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterV2DailyState(
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      healthDay: serializer.fromJson<String>(json['healthDay']),
      epoch: serializer.fromJson<String>(json['epoch']),
      revision: serializer.fromJson<int>(json['revision']),
      confirmedWaterIntakeMl: serializer.fromJson<int>(
        json['confirmedWaterIntakeMl'],
      ),
      reconciledAtUtc: serializer.fromJson<String>(json['reconciledAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUid': serializer.toJson<String>(ownerUid),
      'healthDay': serializer.toJson<String>(healthDay),
      'epoch': serializer.toJson<String>(epoch),
      'revision': serializer.toJson<int>(revision),
      'confirmedWaterIntakeMl': serializer.toJson<int>(confirmedWaterIntakeMl),
      'reconciledAtUtc': serializer.toJson<String>(reconciledAtUtc),
    };
  }

  WaterV2DailyState copyWith({
    String? ownerUid,
    String? healthDay,
    String? epoch,
    int? revision,
    int? confirmedWaterIntakeMl,
    String? reconciledAtUtc,
  }) => WaterV2DailyState(
    ownerUid: ownerUid ?? this.ownerUid,
    healthDay: healthDay ?? this.healthDay,
    epoch: epoch ?? this.epoch,
    revision: revision ?? this.revision,
    confirmedWaterIntakeMl:
        confirmedWaterIntakeMl ?? this.confirmedWaterIntakeMl,
    reconciledAtUtc: reconciledAtUtc ?? this.reconciledAtUtc,
  );
  WaterV2DailyState copyWithCompanion(WaterV2DailyStatesCompanion data) {
    return WaterV2DailyState(
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      healthDay: data.healthDay.present ? data.healthDay.value : this.healthDay,
      epoch: data.epoch.present ? data.epoch.value : this.epoch,
      revision: data.revision.present ? data.revision.value : this.revision,
      confirmedWaterIntakeMl: data.confirmedWaterIntakeMl.present
          ? data.confirmedWaterIntakeMl.value
          : this.confirmedWaterIntakeMl,
      reconciledAtUtc: data.reconciledAtUtc.present
          ? data.reconciledAtUtc.value
          : this.reconciledAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2DailyState(')
          ..write('ownerUid: $ownerUid, ')
          ..write('healthDay: $healthDay, ')
          ..write('epoch: $epoch, ')
          ..write('revision: $revision, ')
          ..write('confirmedWaterIntakeMl: $confirmedWaterIntakeMl, ')
          ..write('reconciledAtUtc: $reconciledAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUid,
    healthDay,
    epoch,
    revision,
    confirmedWaterIntakeMl,
    reconciledAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterV2DailyState &&
          other.ownerUid == this.ownerUid &&
          other.healthDay == this.healthDay &&
          other.epoch == this.epoch &&
          other.revision == this.revision &&
          other.confirmedWaterIntakeMl == this.confirmedWaterIntakeMl &&
          other.reconciledAtUtc == this.reconciledAtUtc);
}

class WaterV2DailyStatesCompanion extends UpdateCompanion<WaterV2DailyState> {
  final Value<String> ownerUid;
  final Value<String> healthDay;
  final Value<String> epoch;
  final Value<int> revision;
  final Value<int> confirmedWaterIntakeMl;
  final Value<String> reconciledAtUtc;
  final Value<int> rowid;
  const WaterV2DailyStatesCompanion({
    this.ownerUid = const Value.absent(),
    this.healthDay = const Value.absent(),
    this.epoch = const Value.absent(),
    this.revision = const Value.absent(),
    this.confirmedWaterIntakeMl = const Value.absent(),
    this.reconciledAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterV2DailyStatesCompanion.insert({
    required String ownerUid,
    required String healthDay,
    required String epoch,
    required int revision,
    required int confirmedWaterIntakeMl,
    required String reconciledAtUtc,
    this.rowid = const Value.absent(),
  }) : ownerUid = Value(ownerUid),
       healthDay = Value(healthDay),
       epoch = Value(epoch),
       revision = Value(revision),
       confirmedWaterIntakeMl = Value(confirmedWaterIntakeMl),
       reconciledAtUtc = Value(reconciledAtUtc);
  static Insertable<WaterV2DailyState> custom({
    Expression<String>? ownerUid,
    Expression<String>? healthDay,
    Expression<String>? epoch,
    Expression<int>? revision,
    Expression<int>? confirmedWaterIntakeMl,
    Expression<String>? reconciledAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (healthDay != null) 'health_day': healthDay,
      if (epoch != null) 'epoch': epoch,
      if (revision != null) 'revision': revision,
      if (confirmedWaterIntakeMl != null)
        'confirmed_water_intake_ml': confirmedWaterIntakeMl,
      if (reconciledAtUtc != null) 'reconciled_at_utc': reconciledAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterV2DailyStatesCompanion copyWith({
    Value<String>? ownerUid,
    Value<String>? healthDay,
    Value<String>? epoch,
    Value<int>? revision,
    Value<int>? confirmedWaterIntakeMl,
    Value<String>? reconciledAtUtc,
    Value<int>? rowid,
  }) {
    return WaterV2DailyStatesCompanion(
      ownerUid: ownerUid ?? this.ownerUid,
      healthDay: healthDay ?? this.healthDay,
      epoch: epoch ?? this.epoch,
      revision: revision ?? this.revision,
      confirmedWaterIntakeMl:
          confirmedWaterIntakeMl ?? this.confirmedWaterIntakeMl,
      reconciledAtUtc: reconciledAtUtc ?? this.reconciledAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (healthDay.present) {
      map['health_day'] = Variable<String>(healthDay.value);
    }
    if (epoch.present) {
      map['epoch'] = Variable<String>(epoch.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (confirmedWaterIntakeMl.present) {
      map['confirmed_water_intake_ml'] = Variable<int>(
        confirmedWaterIntakeMl.value,
      );
    }
    if (reconciledAtUtc.present) {
      map['reconciled_at_utc'] = Variable<String>(reconciledAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2DailyStatesCompanion(')
          ..write('ownerUid: $ownerUid, ')
          ..write('healthDay: $healthDay, ')
          ..write('epoch: $epoch, ')
          ..write('revision: $revision, ')
          ..write('confirmedWaterIntakeMl: $confirmedWaterIntakeMl, ')
          ..write('reconciledAtUtc: $reconciledAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterV2IntentsTable extends WaterV2Intents
    with TableInfo<$WaterV2IntentsTable, WaterV2Intent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterV2IntentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerUidMeta = const VerificationMeta(
    'ownerUid',
  );
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
    'owner_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthDayMeta = const VerificationMeta(
    'healthDay',
  );
  @override
  late final GeneratedColumn<String> healthDay = GeneratedColumn<String>(
    'health_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deltaMlMeta = const VerificationMeta(
    'deltaMl',
  );
  @override
  late final GeneratedColumn<int> deltaMl = GeneratedColumn<int>(
    'delta_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<String> occurredAtUtc = GeneratedColumn<String>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneOffsetMinutesMeta =
      const VerificationMeta('timeZoneOffsetMinutes');
  @override
  late final GeneratedColumn<int> timeZoneOffsetMinutes = GeneratedColumn<int>(
    'time_zone_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originEpochMeta = const VerificationMeta(
    'originEpoch',
  );
  @override
  late final GeneratedColumn<String> originEpoch = GeneratedColumn<String>(
    'origin_epoch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localStatusMeta = const VerificationMeta(
    'localStatus',
  );
  @override
  late final GeneratedColumn<String> localStatus = GeneratedColumn<String>(
    'local_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(WaterV2IntentStatus.notSent),
  );
  static const VerificationMeta _syncQueueIdMeta = const VerificationMeta(
    'syncQueueId',
  );
  @override
  late final GeneratedColumn<int> syncQueueId = GeneratedColumn<int>(
    'sync_queue_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerUid,
    mutationId,
    healthDay,
    deltaMl,
    occurredAtUtc,
    timeZoneOffsetMinutes,
    originEpoch,
    localStatus,
    syncQueueId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_v2_intents';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterV2Intent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_uid')) {
      context.handle(
        _ownerUidMeta,
        ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('health_day')) {
      context.handle(
        _healthDayMeta,
        healthDay.isAcceptableOrUnknown(data['health_day']!, _healthDayMeta),
      );
    } else if (isInserting) {
      context.missing(_healthDayMeta);
    }
    if (data.containsKey('delta_ml')) {
      context.handle(
        _deltaMlMeta,
        deltaMl.isAcceptableOrUnknown(data['delta_ml']!, _deltaMlMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMlMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('time_zone_offset_minutes')) {
      context.handle(
        _timeZoneOffsetMinutesMeta,
        timeZoneOffsetMinutes.isAcceptableOrUnknown(
          data['time_zone_offset_minutes']!,
          _timeZoneOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timeZoneOffsetMinutesMeta);
    }
    if (data.containsKey('origin_epoch')) {
      context.handle(
        _originEpochMeta,
        originEpoch.isAcceptableOrUnknown(
          data['origin_epoch']!,
          _originEpochMeta,
        ),
      );
    }
    if (data.containsKey('local_status')) {
      context.handle(
        _localStatusMeta,
        localStatus.isAcceptableOrUnknown(
          data['local_status']!,
          _localStatusMeta,
        ),
      );
    }
    if (data.containsKey('sync_queue_id')) {
      context.handle(
        _syncQueueIdMeta,
        syncQueueId.isAcceptableOrUnknown(
          data['sync_queue_id']!,
          _syncQueueIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUid, mutationId};
  @override
  WaterV2Intent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterV2Intent(
      ownerUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_uid'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      healthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_day'],
      )!,
      deltaMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta_ml'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      timeZoneOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_zone_offset_minutes'],
      )!,
      originEpoch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_epoch'],
      ),
      localStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_status'],
      )!,
      syncQueueId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_queue_id'],
      ),
    );
  }

  @override
  $WaterV2IntentsTable createAlias(String alias) {
    return $WaterV2IntentsTable(attachedDatabase, alias);
  }
}

class WaterV2Intent extends DataClass implements Insertable<WaterV2Intent> {
  final String ownerUid;
  final String mutationId;
  final String healthDay;
  final int deltaMl;
  final String occurredAtUtc;
  final int timeZoneOffsetMinutes;

  /// Null means unprovisioned/quarantined, never permission to adopt an epoch.
  final String? originEpoch;
  final String localStatus;

  /// Reserved logical link. No FK: succeeded queue rows have a shorter lifetime
  /// than durable identities. This round neither enqueues nor assigns this link.
  final int? syncQueueId;
  const WaterV2Intent({
    required this.ownerUid,
    required this.mutationId,
    required this.healthDay,
    required this.deltaMl,
    required this.occurredAtUtc,
    required this.timeZoneOffsetMinutes,
    this.originEpoch,
    required this.localStatus,
    this.syncQueueId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_uid'] = Variable<String>(ownerUid);
    map['mutation_id'] = Variable<String>(mutationId);
    map['health_day'] = Variable<String>(healthDay);
    map['delta_ml'] = Variable<int>(deltaMl);
    map['occurred_at_utc'] = Variable<String>(occurredAtUtc);
    map['time_zone_offset_minutes'] = Variable<int>(timeZoneOffsetMinutes);
    if (!nullToAbsent || originEpoch != null) {
      map['origin_epoch'] = Variable<String>(originEpoch);
    }
    map['local_status'] = Variable<String>(localStatus);
    if (!nullToAbsent || syncQueueId != null) {
      map['sync_queue_id'] = Variable<int>(syncQueueId);
    }
    return map;
  }

  WaterV2IntentsCompanion toCompanion(bool nullToAbsent) {
    return WaterV2IntentsCompanion(
      ownerUid: Value(ownerUid),
      mutationId: Value(mutationId),
      healthDay: Value(healthDay),
      deltaMl: Value(deltaMl),
      occurredAtUtc: Value(occurredAtUtc),
      timeZoneOffsetMinutes: Value(timeZoneOffsetMinutes),
      originEpoch: originEpoch == null && nullToAbsent
          ? const Value.absent()
          : Value(originEpoch),
      localStatus: Value(localStatus),
      syncQueueId: syncQueueId == null && nullToAbsent
          ? const Value.absent()
          : Value(syncQueueId),
    );
  }

  factory WaterV2Intent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterV2Intent(
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      healthDay: serializer.fromJson<String>(json['healthDay']),
      deltaMl: serializer.fromJson<int>(json['deltaMl']),
      occurredAtUtc: serializer.fromJson<String>(json['occurredAtUtc']),
      timeZoneOffsetMinutes: serializer.fromJson<int>(
        json['timeZoneOffsetMinutes'],
      ),
      originEpoch: serializer.fromJson<String?>(json['originEpoch']),
      localStatus: serializer.fromJson<String>(json['localStatus']),
      syncQueueId: serializer.fromJson<int?>(json['syncQueueId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ownerUid': serializer.toJson<String>(ownerUid),
      'mutationId': serializer.toJson<String>(mutationId),
      'healthDay': serializer.toJson<String>(healthDay),
      'deltaMl': serializer.toJson<int>(deltaMl),
      'occurredAtUtc': serializer.toJson<String>(occurredAtUtc),
      'timeZoneOffsetMinutes': serializer.toJson<int>(timeZoneOffsetMinutes),
      'originEpoch': serializer.toJson<String?>(originEpoch),
      'localStatus': serializer.toJson<String>(localStatus),
      'syncQueueId': serializer.toJson<int?>(syncQueueId),
    };
  }

  WaterV2Intent copyWith({
    String? ownerUid,
    String? mutationId,
    String? healthDay,
    int? deltaMl,
    String? occurredAtUtc,
    int? timeZoneOffsetMinutes,
    Value<String?> originEpoch = const Value.absent(),
    String? localStatus,
    Value<int?> syncQueueId = const Value.absent(),
  }) => WaterV2Intent(
    ownerUid: ownerUid ?? this.ownerUid,
    mutationId: mutationId ?? this.mutationId,
    healthDay: healthDay ?? this.healthDay,
    deltaMl: deltaMl ?? this.deltaMl,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    timeZoneOffsetMinutes: timeZoneOffsetMinutes ?? this.timeZoneOffsetMinutes,
    originEpoch: originEpoch.present ? originEpoch.value : this.originEpoch,
    localStatus: localStatus ?? this.localStatus,
    syncQueueId: syncQueueId.present ? syncQueueId.value : this.syncQueueId,
  );
  WaterV2Intent copyWithCompanion(WaterV2IntentsCompanion data) {
    return WaterV2Intent(
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      healthDay: data.healthDay.present ? data.healthDay.value : this.healthDay,
      deltaMl: data.deltaMl.present ? data.deltaMl.value : this.deltaMl,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      timeZoneOffsetMinutes: data.timeZoneOffsetMinutes.present
          ? data.timeZoneOffsetMinutes.value
          : this.timeZoneOffsetMinutes,
      originEpoch: data.originEpoch.present
          ? data.originEpoch.value
          : this.originEpoch,
      localStatus: data.localStatus.present
          ? data.localStatus.value
          : this.localStatus,
      syncQueueId: data.syncQueueId.present
          ? data.syncQueueId.value
          : this.syncQueueId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2Intent(')
          ..write('ownerUid: $ownerUid, ')
          ..write('mutationId: $mutationId, ')
          ..write('healthDay: $healthDay, ')
          ..write('deltaMl: $deltaMl, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('timeZoneOffsetMinutes: $timeZoneOffsetMinutes, ')
          ..write('originEpoch: $originEpoch, ')
          ..write('localStatus: $localStatus, ')
          ..write('syncQueueId: $syncQueueId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerUid,
    mutationId,
    healthDay,
    deltaMl,
    occurredAtUtc,
    timeZoneOffsetMinutes,
    originEpoch,
    localStatus,
    syncQueueId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterV2Intent &&
          other.ownerUid == this.ownerUid &&
          other.mutationId == this.mutationId &&
          other.healthDay == this.healthDay &&
          other.deltaMl == this.deltaMl &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.timeZoneOffsetMinutes == this.timeZoneOffsetMinutes &&
          other.originEpoch == this.originEpoch &&
          other.localStatus == this.localStatus &&
          other.syncQueueId == this.syncQueueId);
}

class WaterV2IntentsCompanion extends UpdateCompanion<WaterV2Intent> {
  final Value<String> ownerUid;
  final Value<String> mutationId;
  final Value<String> healthDay;
  final Value<int> deltaMl;
  final Value<String> occurredAtUtc;
  final Value<int> timeZoneOffsetMinutes;
  final Value<String?> originEpoch;
  final Value<String> localStatus;
  final Value<int?> syncQueueId;
  final Value<int> rowid;
  const WaterV2IntentsCompanion({
    this.ownerUid = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.healthDay = const Value.absent(),
    this.deltaMl = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.timeZoneOffsetMinutes = const Value.absent(),
    this.originEpoch = const Value.absent(),
    this.localStatus = const Value.absent(),
    this.syncQueueId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterV2IntentsCompanion.insert({
    required String ownerUid,
    required String mutationId,
    required String healthDay,
    required int deltaMl,
    required String occurredAtUtc,
    required int timeZoneOffsetMinutes,
    this.originEpoch = const Value.absent(),
    this.localStatus = const Value.absent(),
    this.syncQueueId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerUid = Value(ownerUid),
       mutationId = Value(mutationId),
       healthDay = Value(healthDay),
       deltaMl = Value(deltaMl),
       occurredAtUtc = Value(occurredAtUtc),
       timeZoneOffsetMinutes = Value(timeZoneOffsetMinutes);
  static Insertable<WaterV2Intent> custom({
    Expression<String>? ownerUid,
    Expression<String>? mutationId,
    Expression<String>? healthDay,
    Expression<int>? deltaMl,
    Expression<String>? occurredAtUtc,
    Expression<int>? timeZoneOffsetMinutes,
    Expression<String>? originEpoch,
    Expression<String>? localStatus,
    Expression<int>? syncQueueId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (mutationId != null) 'mutation_id': mutationId,
      if (healthDay != null) 'health_day': healthDay,
      if (deltaMl != null) 'delta_ml': deltaMl,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (timeZoneOffsetMinutes != null)
        'time_zone_offset_minutes': timeZoneOffsetMinutes,
      if (originEpoch != null) 'origin_epoch': originEpoch,
      if (localStatus != null) 'local_status': localStatus,
      if (syncQueueId != null) 'sync_queue_id': syncQueueId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterV2IntentsCompanion copyWith({
    Value<String>? ownerUid,
    Value<String>? mutationId,
    Value<String>? healthDay,
    Value<int>? deltaMl,
    Value<String>? occurredAtUtc,
    Value<int>? timeZoneOffsetMinutes,
    Value<String?>? originEpoch,
    Value<String>? localStatus,
    Value<int?>? syncQueueId,
    Value<int>? rowid,
  }) {
    return WaterV2IntentsCompanion(
      ownerUid: ownerUid ?? this.ownerUid,
      mutationId: mutationId ?? this.mutationId,
      healthDay: healthDay ?? this.healthDay,
      deltaMl: deltaMl ?? this.deltaMl,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      timeZoneOffsetMinutes:
          timeZoneOffsetMinutes ?? this.timeZoneOffsetMinutes,
      originEpoch: originEpoch ?? this.originEpoch,
      localStatus: localStatus ?? this.localStatus,
      syncQueueId: syncQueueId ?? this.syncQueueId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (healthDay.present) {
      map['health_day'] = Variable<String>(healthDay.value);
    }
    if (deltaMl.present) {
      map['delta_ml'] = Variable<int>(deltaMl.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<String>(occurredAtUtc.value);
    }
    if (timeZoneOffsetMinutes.present) {
      map['time_zone_offset_minutes'] = Variable<int>(
        timeZoneOffsetMinutes.value,
      );
    }
    if (originEpoch.present) {
      map['origin_epoch'] = Variable<String>(originEpoch.value);
    }
    if (localStatus.present) {
      map['local_status'] = Variable<String>(localStatus.value);
    }
    if (syncQueueId.present) {
      map['sync_queue_id'] = Variable<int>(syncQueueId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2IntentsCompanion(')
          ..write('ownerUid: $ownerUid, ')
          ..write('mutationId: $mutationId, ')
          ..write('healthDay: $healthDay, ')
          ..write('deltaMl: $deltaMl, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('timeZoneOffsetMinutes: $timeZoneOffsetMinutes, ')
          ..write('originEpoch: $originEpoch, ')
          ..write('localStatus: $localStatus, ')
          ..write('syncQueueId: $syncQueueId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterV2PreferencesTable extends WaterV2Preferences
    with TableInfo<$WaterV2PreferencesTable, WaterV2Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterV2PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _initialHealthDayMeta = const VerificationMeta(
    'initialHealthDay',
  );
  @override
  late final GeneratedColumn<String> initialHealthDay = GeneratedColumn<String>(
    'initial_health_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _epochMeta = const VerificationMeta('epoch');
  @override
  late final GeneratedColumn<String> epoch = GeneratedColumn<String>(
    'epoch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerUidMeta = const VerificationMeta(
    'ownerUid',
  );
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
    'owner_uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMlMeta = const VerificationMeta('goalMl');
  @override
  late final GeneratedColumn<int> goalMl = GeneratedColumn<int>(
    'goal_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3000),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    initialHealthDay,
    epoch,
    ownerUid,
    goalMl,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_v2_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterV2Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('initial_health_day')) {
      context.handle(
        _initialHealthDayMeta,
        initialHealthDay.isAcceptableOrUnknown(
          data['initial_health_day']!,
          _initialHealthDayMeta,
        ),
      );
    }
    if (data.containsKey('epoch')) {
      context.handle(
        _epochMeta,
        epoch.isAcceptableOrUnknown(data['epoch']!, _epochMeta),
      );
    }
    if (data.containsKey('owner_uid')) {
      context.handle(
        _ownerUidMeta,
        ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerUidMeta);
    }
    if (data.containsKey('goal_ml')) {
      context.handle(
        _goalMlMeta,
        goalMl.isAcceptableOrUnknown(data['goal_ml']!, _goalMlMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerUid};
  @override
  WaterV2Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterV2Preference(
      initialHealthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}initial_health_day'],
      ),
      epoch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}epoch'],
      ),
      ownerUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_uid'],
      )!,
      goalMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_ml'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WaterV2PreferencesTable createAlias(String alias) {
    return $WaterV2PreferencesTable(attachedDatabase, alias);
  }
}

class WaterV2Preference extends DataClass
    implements Insertable<WaterV2Preference> {
  final String? initialHealthDay;
  final String? epoch;
  final String ownerUid;
  final int goalMl;
  final int revision;
  const WaterV2Preference({
    this.initialHealthDay,
    this.epoch,
    required this.ownerUid,
    required this.goalMl,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || initialHealthDay != null) {
      map['initial_health_day'] = Variable<String>(initialHealthDay);
    }
    if (!nullToAbsent || epoch != null) {
      map['epoch'] = Variable<String>(epoch);
    }
    map['owner_uid'] = Variable<String>(ownerUid);
    map['goal_ml'] = Variable<int>(goalMl);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WaterV2PreferencesCompanion toCompanion(bool nullToAbsent) {
    return WaterV2PreferencesCompanion(
      initialHealthDay: initialHealthDay == null && nullToAbsent
          ? const Value.absent()
          : Value(initialHealthDay),
      epoch: epoch == null && nullToAbsent
          ? const Value.absent()
          : Value(epoch),
      ownerUid: Value(ownerUid),
      goalMl: Value(goalMl),
      revision: Value(revision),
    );
  }

  factory WaterV2Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterV2Preference(
      initialHealthDay: serializer.fromJson<String?>(json['initialHealthDay']),
      epoch: serializer.fromJson<String?>(json['epoch']),
      ownerUid: serializer.fromJson<String>(json['ownerUid']),
      goalMl: serializer.fromJson<int>(json['goalMl']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'initialHealthDay': serializer.toJson<String?>(initialHealthDay),
      'epoch': serializer.toJson<String?>(epoch),
      'ownerUid': serializer.toJson<String>(ownerUid),
      'goalMl': serializer.toJson<int>(goalMl),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WaterV2Preference copyWith({
    Value<String?> initialHealthDay = const Value.absent(),
    Value<String?> epoch = const Value.absent(),
    String? ownerUid,
    int? goalMl,
    int? revision,
  }) => WaterV2Preference(
    initialHealthDay: initialHealthDay.present
        ? initialHealthDay.value
        : this.initialHealthDay,
    epoch: epoch.present ? epoch.value : this.epoch,
    ownerUid: ownerUid ?? this.ownerUid,
    goalMl: goalMl ?? this.goalMl,
    revision: revision ?? this.revision,
  );
  WaterV2Preference copyWithCompanion(WaterV2PreferencesCompanion data) {
    return WaterV2Preference(
      initialHealthDay: data.initialHealthDay.present
          ? data.initialHealthDay.value
          : this.initialHealthDay,
      epoch: data.epoch.present ? data.epoch.value : this.epoch,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
      goalMl: data.goalMl.present ? data.goalMl.value : this.goalMl,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2Preference(')
          ..write('initialHealthDay: $initialHealthDay, ')
          ..write('epoch: $epoch, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('goalMl: $goalMl, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(initialHealthDay, epoch, ownerUid, goalMl, revision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterV2Preference &&
          other.initialHealthDay == this.initialHealthDay &&
          other.epoch == this.epoch &&
          other.ownerUid == this.ownerUid &&
          other.goalMl == this.goalMl &&
          other.revision == this.revision);
}

class WaterV2PreferencesCompanion extends UpdateCompanion<WaterV2Preference> {
  final Value<String?> initialHealthDay;
  final Value<String?> epoch;
  final Value<String> ownerUid;
  final Value<int> goalMl;
  final Value<int> revision;
  final Value<int> rowid;
  const WaterV2PreferencesCompanion({
    this.initialHealthDay = const Value.absent(),
    this.epoch = const Value.absent(),
    this.ownerUid = const Value.absent(),
    this.goalMl = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterV2PreferencesCompanion.insert({
    this.initialHealthDay = const Value.absent(),
    this.epoch = const Value.absent(),
    required String ownerUid,
    this.goalMl = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ownerUid = Value(ownerUid);
  static Insertable<WaterV2Preference> custom({
    Expression<String>? initialHealthDay,
    Expression<String>? epoch,
    Expression<String>? ownerUid,
    Expression<int>? goalMl,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (initialHealthDay != null) 'initial_health_day': initialHealthDay,
      if (epoch != null) 'epoch': epoch,
      if (ownerUid != null) 'owner_uid': ownerUid,
      if (goalMl != null) 'goal_ml': goalMl,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterV2PreferencesCompanion copyWith({
    Value<String?>? initialHealthDay,
    Value<String?>? epoch,
    Value<String>? ownerUid,
    Value<int>? goalMl,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WaterV2PreferencesCompanion(
      initialHealthDay: initialHealthDay ?? this.initialHealthDay,
      epoch: epoch ?? this.epoch,
      ownerUid: ownerUid ?? this.ownerUid,
      goalMl: goalMl ?? this.goalMl,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (initialHealthDay.present) {
      map['initial_health_day'] = Variable<String>(initialHealthDay.value);
    }
    if (epoch.present) {
      map['epoch'] = Variable<String>(epoch.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    if (goalMl.present) {
      map['goal_ml'] = Variable<int>(goalMl.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterV2PreferencesCompanion(')
          ..write('initialHealthDay: $initialHealthDay, ')
          ..write('epoch: $epoch, ')
          ..write('ownerUid: $ownerUid, ')
          ..write('goalMl: $goalMl, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MarketPurchasesTable extends MarketPurchases
    with TableInfo<$MarketPurchasesTable, MarketPurchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarketPurchasesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _financeTransactionIdMeta =
      const VerificationMeta('financeTransactionId');
  @override
  late final GeneratedColumn<int> financeTransactionId = GeneratedColumn<int>(
    'finance_transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES transactions (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchasedAt,
    totalCents,
    financeTransactionId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'market_purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketPurchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchasedAtMeta);
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_totalCentsMeta);
    }
    if (data.containsKey('finance_transaction_id')) {
      context.handle(
        _financeTransactionIdMeta,
        financeTransactionId.isAcceptableOrUnknown(
          data['finance_transaction_id']!,
          _financeTransactionIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MarketPurchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketPurchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      )!,
      financeTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}finance_transaction_id'],
      ),
    );
  }

  @override
  $MarketPurchasesTable createAlias(String alias) {
    return $MarketPurchasesTable(attachedDatabase, alias);
  }
}

class MarketPurchase extends DataClass implements Insertable<MarketPurchase> {
  final int id;
  final DateTime purchasedAt;
  final int totalCents;
  final int? financeTransactionId;
  const MarketPurchase({
    required this.id,
    required this.purchasedAt,
    required this.totalCents,
    this.financeTransactionId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purchased_at'] = Variable<DateTime>(purchasedAt);
    map['total_cents'] = Variable<int>(totalCents);
    if (!nullToAbsent || financeTransactionId != null) {
      map['finance_transaction_id'] = Variable<int>(financeTransactionId);
    }
    return map;
  }

  MarketPurchasesCompanion toCompanion(bool nullToAbsent) {
    return MarketPurchasesCompanion(
      id: Value(id),
      purchasedAt: Value(purchasedAt),
      totalCents: Value(totalCents),
      financeTransactionId: financeTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(financeTransactionId),
    );
  }

  factory MarketPurchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketPurchase(
      id: serializer.fromJson<int>(json['id']),
      purchasedAt: serializer.fromJson<DateTime>(json['purchasedAt']),
      totalCents: serializer.fromJson<int>(json['totalCents']),
      financeTransactionId: serializer.fromJson<int?>(
        json['financeTransactionId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchasedAt': serializer.toJson<DateTime>(purchasedAt),
      'totalCents': serializer.toJson<int>(totalCents),
      'financeTransactionId': serializer.toJson<int?>(financeTransactionId),
    };
  }

  MarketPurchase copyWith({
    int? id,
    DateTime? purchasedAt,
    int? totalCents,
    Value<int?> financeTransactionId = const Value.absent(),
  }) => MarketPurchase(
    id: id ?? this.id,
    purchasedAt: purchasedAt ?? this.purchasedAt,
    totalCents: totalCents ?? this.totalCents,
    financeTransactionId: financeTransactionId.present
        ? financeTransactionId.value
        : this.financeTransactionId,
  );
  MarketPurchase copyWithCompanion(MarketPurchasesCompanion data) {
    return MarketPurchase(
      id: data.id.present ? data.id.value : this.id,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      financeTransactionId: data.financeTransactionId.present
          ? data.financeTransactionId.value
          : this.financeTransactionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketPurchase(')
          ..write('id: $id, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('totalCents: $totalCents, ')
          ..write('financeTransactionId: $financeTransactionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, purchasedAt, totalCents, financeTransactionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketPurchase &&
          other.id == this.id &&
          other.purchasedAt == this.purchasedAt &&
          other.totalCents == this.totalCents &&
          other.financeTransactionId == this.financeTransactionId);
}

class MarketPurchasesCompanion extends UpdateCompanion<MarketPurchase> {
  final Value<int> id;
  final Value<DateTime> purchasedAt;
  final Value<int> totalCents;
  final Value<int?> financeTransactionId;
  const MarketPurchasesCompanion({
    this.id = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.financeTransactionId = const Value.absent(),
  });
  MarketPurchasesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime purchasedAt,
    required int totalCents,
    this.financeTransactionId = const Value.absent(),
  }) : purchasedAt = Value(purchasedAt),
       totalCents = Value(totalCents);
  static Insertable<MarketPurchase> custom({
    Expression<int>? id,
    Expression<DateTime>? purchasedAt,
    Expression<int>? totalCents,
    Expression<int>? financeTransactionId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (totalCents != null) 'total_cents': totalCents,
      if (financeTransactionId != null)
        'finance_transaction_id': financeTransactionId,
    });
  }

  MarketPurchasesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? purchasedAt,
    Value<int>? totalCents,
    Value<int?>? financeTransactionId,
  }) {
    return MarketPurchasesCompanion(
      id: id ?? this.id,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      totalCents: totalCents ?? this.totalCents,
      financeTransactionId: financeTransactionId ?? this.financeTransactionId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (financeTransactionId.present) {
      map['finance_transaction_id'] = Variable<int>(financeTransactionId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketPurchasesCompanion(')
          ..write('id: $id, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('totalCents: $totalCents, ')
          ..write('financeTransactionId: $financeTransactionId')
          ..write(')'))
        .toString();
  }
}

class $MarketListsTable extends MarketLists
    with TableInfo<$MarketListsTable, MarketList> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarketListsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usableOnFreeMeta = const VerificationMeta(
    'usableOnFree',
  );
  @override
  late final GeneratedColumn<bool> usableOnFree = GeneratedColumn<bool>(
    'usable_on_free',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("usable_on_free" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, usableOnFree];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'market_lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketList> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('usable_on_free')) {
      context.handle(
        _usableOnFreeMeta,
        usableOnFree.isAcceptableOrUnknown(
          data['usable_on_free']!,
          _usableOnFreeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MarketList map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketList(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      usableOnFree: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}usable_on_free'],
      )!,
    );
  }

  @override
  $MarketListsTable createAlias(String alias) {
    return $MarketListsTable(attachedDatabase, alias);
  }
}

class MarketList extends DataClass implements Insertable<MarketList> {
  final int id;
  final String name;
  final bool usableOnFree;
  const MarketList({
    required this.id,
    required this.name,
    required this.usableOnFree,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['usable_on_free'] = Variable<bool>(usableOnFree);
    return map;
  }

  MarketListsCompanion toCompanion(bool nullToAbsent) {
    return MarketListsCompanion(
      id: Value(id),
      name: Value(name),
      usableOnFree: Value(usableOnFree),
    );
  }

  factory MarketList.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketList(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      usableOnFree: serializer.fromJson<bool>(json['usableOnFree']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'usableOnFree': serializer.toJson<bool>(usableOnFree),
    };
  }

  MarketList copyWith({int? id, String? name, bool? usableOnFree}) =>
      MarketList(
        id: id ?? this.id,
        name: name ?? this.name,
        usableOnFree: usableOnFree ?? this.usableOnFree,
      );
  MarketList copyWithCompanion(MarketListsCompanion data) {
    return MarketList(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      usableOnFree: data.usableOnFree.present
          ? data.usableOnFree.value
          : this.usableOnFree,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketList(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('usableOnFree: $usableOnFree')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, usableOnFree);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketList &&
          other.id == this.id &&
          other.name == this.name &&
          other.usableOnFree == this.usableOnFree);
}

class MarketListsCompanion extends UpdateCompanion<MarketList> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> usableOnFree;
  const MarketListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.usableOnFree = const Value.absent(),
  });
  MarketListsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.usableOnFree = const Value.absent(),
  }) : name = Value(name);
  static Insertable<MarketList> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? usableOnFree,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (usableOnFree != null) 'usable_on_free': usableOnFree,
    });
  }

  MarketListsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? usableOnFree,
  }) {
    return MarketListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      usableOnFree: usableOnFree ?? this.usableOnFree,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (usableOnFree.present) {
      map['usable_on_free'] = Variable<bool>(usableOnFree.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('usableOnFree: $usableOnFree')
          ..write(')'))
        .toString();
  }
}

class $MarketItemsTable extends MarketItems
    with TableInfo<$MarketItemsTable, MarketItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarketItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedMeta = const VerificationMeta(
    'checked',
  );
  @override
  late final GeneratedColumn<bool> checked = GeneratedColumn<bool>(
    'checked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("checked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<int> listId = GeneratedColumn<int>(
    'list_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES market_lists (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<int> purchaseId = GeneratedColumn<int>(
    'purchase_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES market_purchases (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    quantity,
    checked,
    listId,
    position,
    unitPriceCents,
    purchaseId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'market_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarketItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('checked')) {
      context.handle(
        _checkedMeta,
        checked.isAcceptableOrUnknown(data['checked']!, _checkedMeta),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MarketItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarketItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      checked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}checked'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      ),
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_id'],
      ),
    );
  }

  @override
  $MarketItemsTable createAlias(String alias) {
    return $MarketItemsTable(attachedDatabase, alias);
  }
}

class MarketItem extends DataClass implements Insertable<MarketItem> {
  final int id;
  final String name;
  final int quantity;
  final bool checked;
  final int? listId;
  final int position;
  final int? unitPriceCents;
  final int? purchaseId;
  const MarketItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.checked,
    this.listId,
    required this.position,
    this.unitPriceCents,
    this.purchaseId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<int>(quantity);
    map['checked'] = Variable<bool>(checked);
    if (!nullToAbsent || listId != null) {
      map['list_id'] = Variable<int>(listId);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || unitPriceCents != null) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents);
    }
    if (!nullToAbsent || purchaseId != null) {
      map['purchase_id'] = Variable<int>(purchaseId);
    }
    return map;
  }

  MarketItemsCompanion toCompanion(bool nullToAbsent) {
    return MarketItemsCompanion(
      id: Value(id),
      name: Value(name),
      quantity: Value(quantity),
      checked: Value(checked),
      listId: listId == null && nullToAbsent
          ? const Value.absent()
          : Value(listId),
      position: Value(position),
      unitPriceCents: unitPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPriceCents),
      purchaseId: purchaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseId),
    );
  }

  factory MarketItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarketItem(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<int>(json['quantity']),
      checked: serializer.fromJson<bool>(json['checked']),
      listId: serializer.fromJson<int?>(json['listId']),
      position: serializer.fromJson<int>(json['position']),
      unitPriceCents: serializer.fromJson<int?>(json['unitPriceCents']),
      purchaseId: serializer.fromJson<int?>(json['purchaseId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<int>(quantity),
      'checked': serializer.toJson<bool>(checked),
      'listId': serializer.toJson<int?>(listId),
      'position': serializer.toJson<int>(position),
      'unitPriceCents': serializer.toJson<int?>(unitPriceCents),
      'purchaseId': serializer.toJson<int?>(purchaseId),
    };
  }

  MarketItem copyWith({
    int? id,
    String? name,
    int? quantity,
    bool? checked,
    Value<int?> listId = const Value.absent(),
    int? position,
    Value<int?> unitPriceCents = const Value.absent(),
    Value<int?> purchaseId = const Value.absent(),
  }) => MarketItem(
    id: id ?? this.id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    checked: checked ?? this.checked,
    listId: listId.present ? listId.value : this.listId,
    position: position ?? this.position,
    unitPriceCents: unitPriceCents.present
        ? unitPriceCents.value
        : this.unitPriceCents,
    purchaseId: purchaseId.present ? purchaseId.value : this.purchaseId,
  );
  MarketItem copyWithCompanion(MarketItemsCompanion data) {
    return MarketItem(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      checked: data.checked.present ? data.checked.value : this.checked,
      listId: data.listId.present ? data.listId.value : this.listId,
      position: data.position.present ? data.position.value : this.position,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarketItem(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('checked: $checked, ')
          ..write('listId: $listId, ')
          ..write('position: $position, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('purchaseId: $purchaseId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    quantity,
    checked,
    listId,
    position,
    unitPriceCents,
    purchaseId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarketItem &&
          other.id == this.id &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.checked == this.checked &&
          other.listId == this.listId &&
          other.position == this.position &&
          other.unitPriceCents == this.unitPriceCents &&
          other.purchaseId == this.purchaseId);
}

class MarketItemsCompanion extends UpdateCompanion<MarketItem> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> quantity;
  final Value<bool> checked;
  final Value<int?> listId;
  final Value<int> position;
  final Value<int?> unitPriceCents;
  final Value<int?> purchaseId;
  const MarketItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.checked = const Value.absent(),
    this.listId = const Value.absent(),
    this.position = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.purchaseId = const Value.absent(),
  });
  MarketItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int quantity,
    this.checked = const Value.absent(),
    this.listId = const Value.absent(),
    this.position = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.purchaseId = const Value.absent(),
  }) : name = Value(name),
       quantity = Value(quantity);
  static Insertable<MarketItem> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? quantity,
    Expression<bool>? checked,
    Expression<int>? listId,
    Expression<int>? position,
    Expression<int>? unitPriceCents,
    Expression<int>? purchaseId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (checked != null) 'checked': checked,
      if (listId != null) 'list_id': listId,
      if (position != null) 'position': position,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (purchaseId != null) 'purchase_id': purchaseId,
    });
  }

  MarketItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? quantity,
    Value<bool>? checked,
    Value<int?>? listId,
    Value<int>? position,
    Value<int?>? unitPriceCents,
    Value<int?>? purchaseId,
  }) {
    return MarketItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      checked: checked ?? this.checked,
      listId: listId ?? this.listId,
      position: position ?? this.position,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      purchaseId: purchaseId ?? this.purchaseId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (checked.present) {
      map['checked'] = Variable<bool>(checked.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<int>(listId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<int>(purchaseId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarketItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('checked: $checked, ')
          ..write('listId: $listId, ')
          ..write('position: $position, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('purchaseId: $purchaseId')
          ..write(')'))
        .toString();
  }
}

class $StudyReviewEventsTable extends StudyReviewEvents
    with TableInfo<$StudyReviewEventsTable, StudyReviewEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyReviewEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES flashcards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<int> reviewedAt = GeneratedColumn<int>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cardId, reviewedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_review_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyReviewEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId, reviewedAt};
  @override
  StudyReviewEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyReviewEvent(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $StudyReviewEventsTable createAlias(String alias) {
    return $StudyReviewEventsTable(attachedDatabase, alias);
  }
}

class StudyReviewEvent extends DataClass
    implements Insertable<StudyReviewEvent> {
  final String cardId;
  final int reviewedAt;
  const StudyReviewEvent({required this.cardId, required this.reviewedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['reviewed_at'] = Variable<int>(reviewedAt);
    return map;
  }

  StudyReviewEventsCompanion toCompanion(bool nullToAbsent) {
    return StudyReviewEventsCompanion(
      cardId: Value(cardId),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory StudyReviewEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyReviewEvent(
      cardId: serializer.fromJson<String>(json['cardId']),
      reviewedAt: serializer.fromJson<int>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'reviewedAt': serializer.toJson<int>(reviewedAt),
    };
  }

  StudyReviewEvent copyWith({String? cardId, int? reviewedAt}) =>
      StudyReviewEvent(
        cardId: cardId ?? this.cardId,
        reviewedAt: reviewedAt ?? this.reviewedAt,
      );
  StudyReviewEvent copyWithCompanion(StudyReviewEventsCompanion data) {
    return StudyReviewEvent(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyReviewEvent(')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cardId, reviewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyReviewEvent &&
          other.cardId == this.cardId &&
          other.reviewedAt == this.reviewedAt);
}

class StudyReviewEventsCompanion extends UpdateCompanion<StudyReviewEvent> {
  final Value<String> cardId;
  final Value<int> reviewedAt;
  final Value<int> rowid;
  const StudyReviewEventsCompanion({
    this.cardId = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyReviewEventsCompanion.insert({
    required String cardId,
    required int reviewedAt,
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       reviewedAt = Value(reviewedAt);
  static Insertable<StudyReviewEvent> custom({
    Expression<String>? cardId,
    Expression<int>? reviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyReviewEventsCompanion copyWith({
    Value<String>? cardId,
    Value<int>? reviewedAt,
    Value<int>? rowid,
  }) {
    return StudyReviewEventsCompanion(
      cardId: cardId ?? this.cardId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(reviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyReviewEventsCompanion(')
          ..write('cardId: $cardId, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthSymptomsTable extends HealthSymptoms
    with TableInfo<$HealthSymptomsTable, HealthSymptom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthSymptomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES health_entries (doc_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _symptomsMeta = const VerificationMeta(
    'symptoms',
  );
  @override
  late final GeneratedColumn<String> symptoms = GeneratedColumn<String>(
    'symptoms',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 500,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, symptoms];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_symptoms';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthSymptom> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('symptoms')) {
      context.handle(
        _symptomsMeta,
        symptoms.isAcceptableOrUnknown(data['symptoms']!, _symptomsMeta),
      );
    } else if (isInserting) {
      context.missing(_symptomsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  HealthSymptom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthSymptom(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      symptoms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptoms'],
      )!,
    );
  }

  @override
  $HealthSymptomsTable createAlias(String alias) {
    return $HealthSymptomsTable(attachedDatabase, alias);
  }
}

class HealthSymptom extends DataClass implements Insertable<HealthSymptom> {
  final String day;
  final String symptoms;
  const HealthSymptom({required this.day, required this.symptoms});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['symptoms'] = Variable<String>(symptoms);
    return map;
  }

  HealthSymptomsCompanion toCompanion(bool nullToAbsent) {
    return HealthSymptomsCompanion(day: Value(day), symptoms: Value(symptoms));
  }

  factory HealthSymptom.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthSymptom(
      day: serializer.fromJson<String>(json['day']),
      symptoms: serializer.fromJson<String>(json['symptoms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'symptoms': serializer.toJson<String>(symptoms),
    };
  }

  HealthSymptom copyWith({String? day, String? symptoms}) =>
      HealthSymptom(day: day ?? this.day, symptoms: symptoms ?? this.symptoms);
  HealthSymptom copyWithCompanion(HealthSymptomsCompanion data) {
    return HealthSymptom(
      day: data.day.present ? data.day.value : this.day,
      symptoms: data.symptoms.present ? data.symptoms.value : this.symptoms,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthSymptom(')
          ..write('day: $day, ')
          ..write('symptoms: $symptoms')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, symptoms);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthSymptom &&
          other.day == this.day &&
          other.symptoms == this.symptoms);
}

class HealthSymptomsCompanion extends UpdateCompanion<HealthSymptom> {
  final Value<String> day;
  final Value<String> symptoms;
  final Value<int> rowid;
  const HealthSymptomsCompanion({
    this.day = const Value.absent(),
    this.symptoms = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthSymptomsCompanion.insert({
    required String day,
    required String symptoms,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       symptoms = Value(symptoms);
  static Insertable<HealthSymptom> custom({
    Expression<String>? day,
    Expression<String>? symptoms,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (symptoms != null) 'symptoms': symptoms,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthSymptomsCompanion copyWith({
    Value<String>? day,
    Value<String>? symptoms,
    Value<int>? rowid,
  }) {
    return HealthSymptomsCompanion(
      day: day ?? this.day,
      symptoms: symptoms ?? this.symptoms,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (symptoms.present) {
      map['symptoms'] = Variable<String>(symptoms.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthSymptomsCompanion(')
          ..write('day: $day, ')
          ..write('symptoms: $symptoms, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleConfigurationsTable extends CycleConfigurations
    with TableInfo<$CycleConfigurationsTable, CycleConfiguration> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleConfigurationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _protectedMeta = const VerificationMeta(
    'protected',
  );
  @override
  late final GeneratedColumn<bool> protected = GeneratedColumn<bool>(
    'protected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("protected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _usualCycleDaysMeta = const VerificationMeta(
    'usualCycleDays',
  );
  @override
  late final GeneratedColumn<int> usualCycleDays = GeneratedColumn<int>(
    'usual_cycle_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usualPeriodDaysMeta = const VerificationMeta(
    'usualPeriodDays',
  );
  @override
  late final GeneratedColumn<int> usualPeriodDays = GeneratedColumn<int>(
    'usual_period_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contraceptiveMeta = const VerificationMeta(
    'contraceptive',
  );
  @override
  late final GeneratedColumn<bool> contraceptive = GeneratedColumn<bool>(
    'contraceptive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("contraceptive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    enabled,
    protected,
    usualCycleDays,
    usualPeriodDays,
    contraceptive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_configurations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleConfiguration> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('protected')) {
      context.handle(
        _protectedMeta,
        protected.isAcceptableOrUnknown(data['protected']!, _protectedMeta),
      );
    }
    if (data.containsKey('usual_cycle_days')) {
      context.handle(
        _usualCycleDaysMeta,
        usualCycleDays.isAcceptableOrUnknown(
          data['usual_cycle_days']!,
          _usualCycleDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usualCycleDaysMeta);
    }
    if (data.containsKey('usual_period_days')) {
      context.handle(
        _usualPeriodDaysMeta,
        usualPeriodDays.isAcceptableOrUnknown(
          data['usual_period_days']!,
          _usualPeriodDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_usualPeriodDaysMeta);
    }
    if (data.containsKey('contraceptive')) {
      context.handle(
        _contraceptiveMeta,
        contraceptive.isAcceptableOrUnknown(
          data['contraceptive']!,
          _contraceptiveMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleConfiguration map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleConfiguration(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      protected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}protected'],
      )!,
      usualCycleDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_cycle_days'],
      )!,
      usualPeriodDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_period_days'],
      )!,
      contraceptive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}contraceptive'],
      )!,
    );
  }

  @override
  $CycleConfigurationsTable createAlias(String alias) {
    return $CycleConfigurationsTable(attachedDatabase, alias);
  }
}

class CycleConfiguration extends DataClass
    implements Insertable<CycleConfiguration> {
  final int id;
  final bool enabled;
  final bool protected;
  final int usualCycleDays;
  final int usualPeriodDays;
  final bool contraceptive;
  const CycleConfiguration({
    required this.id,
    required this.enabled,
    required this.protected,
    required this.usualCycleDays,
    required this.usualPeriodDays,
    required this.contraceptive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['enabled'] = Variable<bool>(enabled);
    map['protected'] = Variable<bool>(protected);
    map['usual_cycle_days'] = Variable<int>(usualCycleDays);
    map['usual_period_days'] = Variable<int>(usualPeriodDays);
    map['contraceptive'] = Variable<bool>(contraceptive);
    return map;
  }

  CycleConfigurationsCompanion toCompanion(bool nullToAbsent) {
    return CycleConfigurationsCompanion(
      id: Value(id),
      enabled: Value(enabled),
      protected: Value(protected),
      usualCycleDays: Value(usualCycleDays),
      usualPeriodDays: Value(usualPeriodDays),
      contraceptive: Value(contraceptive),
    );
  }

  factory CycleConfiguration.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleConfiguration(
      id: serializer.fromJson<int>(json['id']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      protected: serializer.fromJson<bool>(json['protected']),
      usualCycleDays: serializer.fromJson<int>(json['usualCycleDays']),
      usualPeriodDays: serializer.fromJson<int>(json['usualPeriodDays']),
      contraceptive: serializer.fromJson<bool>(json['contraceptive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'enabled': serializer.toJson<bool>(enabled),
      'protected': serializer.toJson<bool>(protected),
      'usualCycleDays': serializer.toJson<int>(usualCycleDays),
      'usualPeriodDays': serializer.toJson<int>(usualPeriodDays),
      'contraceptive': serializer.toJson<bool>(contraceptive),
    };
  }

  CycleConfiguration copyWith({
    int? id,
    bool? enabled,
    bool? protected,
    int? usualCycleDays,
    int? usualPeriodDays,
    bool? contraceptive,
  }) => CycleConfiguration(
    id: id ?? this.id,
    enabled: enabled ?? this.enabled,
    protected: protected ?? this.protected,
    usualCycleDays: usualCycleDays ?? this.usualCycleDays,
    usualPeriodDays: usualPeriodDays ?? this.usualPeriodDays,
    contraceptive: contraceptive ?? this.contraceptive,
  );
  CycleConfiguration copyWithCompanion(CycleConfigurationsCompanion data) {
    return CycleConfiguration(
      id: data.id.present ? data.id.value : this.id,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      protected: data.protected.present ? data.protected.value : this.protected,
      usualCycleDays: data.usualCycleDays.present
          ? data.usualCycleDays.value
          : this.usualCycleDays,
      usualPeriodDays: data.usualPeriodDays.present
          ? data.usualPeriodDays.value
          : this.usualPeriodDays,
      contraceptive: data.contraceptive.present
          ? data.contraceptive.value
          : this.contraceptive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleConfiguration(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('protected: $protected, ')
          ..write('usualCycleDays: $usualCycleDays, ')
          ..write('usualPeriodDays: $usualPeriodDays, ')
          ..write('contraceptive: $contraceptive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    enabled,
    protected,
    usualCycleDays,
    usualPeriodDays,
    contraceptive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleConfiguration &&
          other.id == this.id &&
          other.enabled == this.enabled &&
          other.protected == this.protected &&
          other.usualCycleDays == this.usualCycleDays &&
          other.usualPeriodDays == this.usualPeriodDays &&
          other.contraceptive == this.contraceptive);
}

class CycleConfigurationsCompanion extends UpdateCompanion<CycleConfiguration> {
  final Value<int> id;
  final Value<bool> enabled;
  final Value<bool> protected;
  final Value<int> usualCycleDays;
  final Value<int> usualPeriodDays;
  final Value<bool> contraceptive;
  const CycleConfigurationsCompanion({
    this.id = const Value.absent(),
    this.enabled = const Value.absent(),
    this.protected = const Value.absent(),
    this.usualCycleDays = const Value.absent(),
    this.usualPeriodDays = const Value.absent(),
    this.contraceptive = const Value.absent(),
  });
  CycleConfigurationsCompanion.insert({
    this.id = const Value.absent(),
    required bool enabled,
    this.protected = const Value.absent(),
    required int usualCycleDays,
    required int usualPeriodDays,
    this.contraceptive = const Value.absent(),
  }) : enabled = Value(enabled),
       usualCycleDays = Value(usualCycleDays),
       usualPeriodDays = Value(usualPeriodDays);
  static Insertable<CycleConfiguration> custom({
    Expression<int>? id,
    Expression<bool>? enabled,
    Expression<bool>? protected,
    Expression<int>? usualCycleDays,
    Expression<int>? usualPeriodDays,
    Expression<bool>? contraceptive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enabled != null) 'enabled': enabled,
      if (protected != null) 'protected': protected,
      if (usualCycleDays != null) 'usual_cycle_days': usualCycleDays,
      if (usualPeriodDays != null) 'usual_period_days': usualPeriodDays,
      if (contraceptive != null) 'contraceptive': contraceptive,
    });
  }

  CycleConfigurationsCompanion copyWith({
    Value<int>? id,
    Value<bool>? enabled,
    Value<bool>? protected,
    Value<int>? usualCycleDays,
    Value<int>? usualPeriodDays,
    Value<bool>? contraceptive,
  }) {
    return CycleConfigurationsCompanion(
      id: id ?? this.id,
      enabled: enabled ?? this.enabled,
      protected: protected ?? this.protected,
      usualCycleDays: usualCycleDays ?? this.usualCycleDays,
      usualPeriodDays: usualPeriodDays ?? this.usualPeriodDays,
      contraceptive: contraceptive ?? this.contraceptive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (protected.present) {
      map['protected'] = Variable<bool>(protected.value);
    }
    if (usualCycleDays.present) {
      map['usual_cycle_days'] = Variable<int>(usualCycleDays.value);
    }
    if (usualPeriodDays.present) {
      map['usual_period_days'] = Variable<int>(usualPeriodDays.value);
    }
    if (contraceptive.present) {
      map['contraceptive'] = Variable<bool>(contraceptive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleConfigurationsCompanion(')
          ..write('id: $id, ')
          ..write('enabled: $enabled, ')
          ..write('protected: $protected, ')
          ..write('usualCycleDays: $usualCycleDays, ')
          ..write('usualPeriodDays: $usualPeriodDays, ')
          ..write('contraceptive: $contraceptive')
          ..write(')'))
        .toString();
  }
}

class $CyclePeriodsTable extends CyclePeriods
    with TableInfo<$CyclePeriodsTable, CyclePeriod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclePeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<String> startDay = GeneratedColumn<String>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDayMeta = const VerificationMeta('endDay');
  @override
  late final GeneratedColumn<String> endDay = GeneratedColumn<String>(
    'end_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [startDay, endDay];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<CyclePeriod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('end_day')) {
      context.handle(
        _endDayMeta,
        endDay.isAcceptableOrUnknown(data['end_day']!, _endDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {startDay};
  @override
  CyclePeriod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CyclePeriod(
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_day'],
      )!,
      endDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_day'],
      ),
    );
  }

  @override
  $CyclePeriodsTable createAlias(String alias) {
    return $CyclePeriodsTable(attachedDatabase, alias);
  }
}

class CyclePeriod extends DataClass implements Insertable<CyclePeriod> {
  final String startDay;
  final String? endDay;
  const CyclePeriod({required this.startDay, this.endDay});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['start_day'] = Variable<String>(startDay);
    if (!nullToAbsent || endDay != null) {
      map['end_day'] = Variable<String>(endDay);
    }
    return map;
  }

  CyclePeriodsCompanion toCompanion(bool nullToAbsent) {
    return CyclePeriodsCompanion(
      startDay: Value(startDay),
      endDay: endDay == null && nullToAbsent
          ? const Value.absent()
          : Value(endDay),
    );
  }

  factory CyclePeriod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CyclePeriod(
      startDay: serializer.fromJson<String>(json['startDay']),
      endDay: serializer.fromJson<String?>(json['endDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startDay': serializer.toJson<String>(startDay),
      'endDay': serializer.toJson<String?>(endDay),
    };
  }

  CyclePeriod copyWith({
    String? startDay,
    Value<String?> endDay = const Value.absent(),
  }) => CyclePeriod(
    startDay: startDay ?? this.startDay,
    endDay: endDay.present ? endDay.value : this.endDay,
  );
  CyclePeriod copyWithCompanion(CyclePeriodsCompanion data) {
    return CyclePeriod(
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      endDay: data.endDay.present ? data.endDay.value : this.endDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CyclePeriod(')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(startDay, endDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CyclePeriod &&
          other.startDay == this.startDay &&
          other.endDay == this.endDay);
}

class CyclePeriodsCompanion extends UpdateCompanion<CyclePeriod> {
  final Value<String> startDay;
  final Value<String?> endDay;
  final Value<int> rowid;
  const CyclePeriodsCompanion({
    this.startDay = const Value.absent(),
    this.endDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CyclePeriodsCompanion.insert({
    required String startDay,
    this.endDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : startDay = Value(startDay);
  static Insertable<CyclePeriod> custom({
    Expression<String>? startDay,
    Expression<String>? endDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (startDay != null) 'start_day': startDay,
      if (endDay != null) 'end_day': endDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CyclePeriodsCompanion copyWith({
    Value<String>? startDay,
    Value<String?>? endDay,
    Value<int>? rowid,
  }) {
    return CyclePeriodsCompanion(
      startDay: startDay ?? this.startDay,
      endDay: endDay ?? this.endDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startDay.present) {
      map['start_day'] = Variable<String>(startDay.value);
    }
    if (endDay.present) {
      map['end_day'] = Variable<String>(endDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclePeriodsCompanion(')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleDailyRecordsTable extends CycleDailyRecords
    with TableInfo<$CycleDailyRecordsTable, CycleDailyRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleDailyRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flowMeta = const VerificationMeta('flow');
  @override
  late final GeneratedColumn<String> flow = GeneratedColumn<String>(
    'flow',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symptomsMeta = const VerificationMeta(
    'symptoms',
  );
  @override
  late final GeneratedColumn<String> symptoms = GeneratedColumn<String>(
    'symptoms',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contraceptiveTakenMeta =
      const VerificationMeta('contraceptiveTaken');
  @override
  late final GeneratedColumn<bool> contraceptiveTaken = GeneratedColumn<bool>(
    'contraceptive_taken',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("contraceptive_taken" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    flow,
    symptoms,
    mood,
    contraceptiveTaken,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_daily_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleDailyRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('flow')) {
      context.handle(
        _flowMeta,
        flow.isAcceptableOrUnknown(data['flow']!, _flowMeta),
      );
    }
    if (data.containsKey('symptoms')) {
      context.handle(
        _symptomsMeta,
        symptoms.isAcceptableOrUnknown(data['symptoms']!, _symptomsMeta),
      );
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    }
    if (data.containsKey('contraceptive_taken')) {
      context.handle(
        _contraceptiveTakenMeta,
        contraceptiveTaken.isAcceptableOrUnknown(
          data['contraceptive_taken']!,
          _contraceptiveTakenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  CycleDailyRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleDailyRecord(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      flow: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow'],
      ),
      symptoms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptoms'],
      ),
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      ),
      contraceptiveTaken: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}contraceptive_taken'],
      )!,
    );
  }

  @override
  $CycleDailyRecordsTable createAlias(String alias) {
    return $CycleDailyRecordsTable(attachedDatabase, alias);
  }
}

class CycleDailyRecord extends DataClass
    implements Insertable<CycleDailyRecord> {
  final String day;
  final String? flow;
  final String? symptoms;
  final String? mood;
  final bool contraceptiveTaken;
  const CycleDailyRecord({
    required this.day,
    this.flow,
    this.symptoms,
    this.mood,
    required this.contraceptiveTaken,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || flow != null) {
      map['flow'] = Variable<String>(flow);
    }
    if (!nullToAbsent || symptoms != null) {
      map['symptoms'] = Variable<String>(symptoms);
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<String>(mood);
    }
    map['contraceptive_taken'] = Variable<bool>(contraceptiveTaken);
    return map;
  }

  CycleDailyRecordsCompanion toCompanion(bool nullToAbsent) {
    return CycleDailyRecordsCompanion(
      day: Value(day),
      flow: flow == null && nullToAbsent ? const Value.absent() : Value(flow),
      symptoms: symptoms == null && nullToAbsent
          ? const Value.absent()
          : Value(symptoms),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      contraceptiveTaken: Value(contraceptiveTaken),
    );
  }

  factory CycleDailyRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleDailyRecord(
      day: serializer.fromJson<String>(json['day']),
      flow: serializer.fromJson<String?>(json['flow']),
      symptoms: serializer.fromJson<String?>(json['symptoms']),
      mood: serializer.fromJson<String?>(json['mood']),
      contraceptiveTaken: serializer.fromJson<bool>(json['contraceptiveTaken']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'flow': serializer.toJson<String?>(flow),
      'symptoms': serializer.toJson<String?>(symptoms),
      'mood': serializer.toJson<String?>(mood),
      'contraceptiveTaken': serializer.toJson<bool>(contraceptiveTaken),
    };
  }

  CycleDailyRecord copyWith({
    String? day,
    Value<String?> flow = const Value.absent(),
    Value<String?> symptoms = const Value.absent(),
    Value<String?> mood = const Value.absent(),
    bool? contraceptiveTaken,
  }) => CycleDailyRecord(
    day: day ?? this.day,
    flow: flow.present ? flow.value : this.flow,
    symptoms: symptoms.present ? symptoms.value : this.symptoms,
    mood: mood.present ? mood.value : this.mood,
    contraceptiveTaken: contraceptiveTaken ?? this.contraceptiveTaken,
  );
  CycleDailyRecord copyWithCompanion(CycleDailyRecordsCompanion data) {
    return CycleDailyRecord(
      day: data.day.present ? data.day.value : this.day,
      flow: data.flow.present ? data.flow.value : this.flow,
      symptoms: data.symptoms.present ? data.symptoms.value : this.symptoms,
      mood: data.mood.present ? data.mood.value : this.mood,
      contraceptiveTaken: data.contraceptiveTaken.present
          ? data.contraceptiveTaken.value
          : this.contraceptiveTaken,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleDailyRecord(')
          ..write('day: $day, ')
          ..write('flow: $flow, ')
          ..write('symptoms: $symptoms, ')
          ..write('mood: $mood, ')
          ..write('contraceptiveTaken: $contraceptiveTaken')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(day, flow, symptoms, mood, contraceptiveTaken);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleDailyRecord &&
          other.day == this.day &&
          other.flow == this.flow &&
          other.symptoms == this.symptoms &&
          other.mood == this.mood &&
          other.contraceptiveTaken == this.contraceptiveTaken);
}

class CycleDailyRecordsCompanion extends UpdateCompanion<CycleDailyRecord> {
  final Value<String> day;
  final Value<String?> flow;
  final Value<String?> symptoms;
  final Value<String?> mood;
  final Value<bool> contraceptiveTaken;
  final Value<int> rowid;
  const CycleDailyRecordsCompanion({
    this.day = const Value.absent(),
    this.flow = const Value.absent(),
    this.symptoms = const Value.absent(),
    this.mood = const Value.absent(),
    this.contraceptiveTaken = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleDailyRecordsCompanion.insert({
    required String day,
    this.flow = const Value.absent(),
    this.symptoms = const Value.absent(),
    this.mood = const Value.absent(),
    this.contraceptiveTaken = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<CycleDailyRecord> custom({
    Expression<String>? day,
    Expression<String>? flow,
    Expression<String>? symptoms,
    Expression<String>? mood,
    Expression<bool>? contraceptiveTaken,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (flow != null) 'flow': flow,
      if (symptoms != null) 'symptoms': symptoms,
      if (mood != null) 'mood': mood,
      if (contraceptiveTaken != null) 'contraceptive_taken': contraceptiveTaken,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleDailyRecordsCompanion copyWith({
    Value<String>? day,
    Value<String?>? flow,
    Value<String?>? symptoms,
    Value<String?>? mood,
    Value<bool>? contraceptiveTaken,
    Value<int>? rowid,
  }) {
    return CycleDailyRecordsCompanion(
      day: day ?? this.day,
      flow: flow ?? this.flow,
      symptoms: symptoms ?? this.symptoms,
      mood: mood ?? this.mood,
      contraceptiveTaken: contraceptiveTaken ?? this.contraceptiveTaken,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (flow.present) {
      map['flow'] = Variable<String>(flow.value);
    }
    if (symptoms.present) {
      map['symptoms'] = Variable<String>(symptoms.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (contraceptiveTaken.present) {
      map['contraceptive_taken'] = Variable<bool>(contraceptiveTaken.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleDailyRecordsCompanion(')
          ..write('day: $day, ')
          ..write('flow: $flow, ')
          ..write('symptoms: $symptoms, ')
          ..write('mood: $mood, ')
          ..write('contraceptiveTaken: $contraceptiveTaken, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CycleReminderEntriesTable extends CycleReminderEntries
    with TableInfo<$CycleReminderEntriesTable, CycleReminderEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleReminderEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _opaqueIdMeta = const VerificationMeta(
    'opaqueId',
  );
  @override
  late final GeneratedColumn<String> opaqueId = GeneratedColumn<String>(
    'opaque_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _minuteMeta = const VerificationMeta('minute');
  @override
  late final GeneratedColumn<int> minute = GeneratedColumn<int>(
    'minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [purpose, opaqueId, minute, message];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_reminder_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleReminderEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('opaque_id')) {
      context.handle(
        _opaqueIdMeta,
        opaqueId.isAcceptableOrUnknown(data['opaque_id']!, _opaqueIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opaqueIdMeta);
    }
    if (data.containsKey('minute')) {
      context.handle(
        _minuteMeta,
        minute.isAcceptableOrUnknown(data['minute']!, _minuteMeta),
      );
    } else if (isInserting) {
      context.missing(_minuteMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {purpose};
  @override
  CycleReminderEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleReminderEntry(
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      opaqueId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opaque_id'],
      )!,
      minute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
    );
  }

  @override
  $CycleReminderEntriesTable createAlias(String alias) {
    return $CycleReminderEntriesTable(attachedDatabase, alias);
  }
}

class CycleReminderEntry extends DataClass
    implements Insertable<CycleReminderEntry> {
  final String purpose;
  final String opaqueId;
  final int minute;
  final String message;
  const CycleReminderEntry({
    required this.purpose,
    required this.opaqueId,
    required this.minute,
    required this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['purpose'] = Variable<String>(purpose);
    map['opaque_id'] = Variable<String>(opaqueId);
    map['minute'] = Variable<int>(minute);
    map['message'] = Variable<String>(message);
    return map;
  }

  CycleReminderEntriesCompanion toCompanion(bool nullToAbsent) {
    return CycleReminderEntriesCompanion(
      purpose: Value(purpose),
      opaqueId: Value(opaqueId),
      minute: Value(minute),
      message: Value(message),
    );
  }

  factory CycleReminderEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleReminderEntry(
      purpose: serializer.fromJson<String>(json['purpose']),
      opaqueId: serializer.fromJson<String>(json['opaqueId']),
      minute: serializer.fromJson<int>(json['minute']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'purpose': serializer.toJson<String>(purpose),
      'opaqueId': serializer.toJson<String>(opaqueId),
      'minute': serializer.toJson<int>(minute),
      'message': serializer.toJson<String>(message),
    };
  }

  CycleReminderEntry copyWith({
    String? purpose,
    String? opaqueId,
    int? minute,
    String? message,
  }) => CycleReminderEntry(
    purpose: purpose ?? this.purpose,
    opaqueId: opaqueId ?? this.opaqueId,
    minute: minute ?? this.minute,
    message: message ?? this.message,
  );
  CycleReminderEntry copyWithCompanion(CycleReminderEntriesCompanion data) {
    return CycleReminderEntry(
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      opaqueId: data.opaqueId.present ? data.opaqueId.value : this.opaqueId,
      minute: data.minute.present ? data.minute.value : this.minute,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleReminderEntry(')
          ..write('purpose: $purpose, ')
          ..write('opaqueId: $opaqueId, ')
          ..write('minute: $minute, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(purpose, opaqueId, minute, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleReminderEntry &&
          other.purpose == this.purpose &&
          other.opaqueId == this.opaqueId &&
          other.minute == this.minute &&
          other.message == this.message);
}

class CycleReminderEntriesCompanion
    extends UpdateCompanion<CycleReminderEntry> {
  final Value<String> purpose;
  final Value<String> opaqueId;
  final Value<int> minute;
  final Value<String> message;
  final Value<int> rowid;
  const CycleReminderEntriesCompanion({
    this.purpose = const Value.absent(),
    this.opaqueId = const Value.absent(),
    this.minute = const Value.absent(),
    this.message = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleReminderEntriesCompanion.insert({
    required String purpose,
    required String opaqueId,
    required int minute,
    required String message,
    this.rowid = const Value.absent(),
  }) : purpose = Value(purpose),
       opaqueId = Value(opaqueId),
       minute = Value(minute),
       message = Value(message);
  static Insertable<CycleReminderEntry> custom({
    Expression<String>? purpose,
    Expression<String>? opaqueId,
    Expression<int>? minute,
    Expression<String>? message,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (purpose != null) 'purpose': purpose,
      if (opaqueId != null) 'opaque_id': opaqueId,
      if (minute != null) 'minute': minute,
      if (message != null) 'message': message,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleReminderEntriesCompanion copyWith({
    Value<String>? purpose,
    Value<String>? opaqueId,
    Value<int>? minute,
    Value<String>? message,
    Value<int>? rowid,
  }) {
    return CycleReminderEntriesCompanion(
      purpose: purpose ?? this.purpose,
      opaqueId: opaqueId ?? this.opaqueId,
      minute: minute ?? this.minute,
      message: message ?? this.message,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (opaqueId.present) {
      map['opaque_id'] = Variable<String>(opaqueId.value);
    }
    if (minute.present) {
      map['minute'] = Variable<int>(minute.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleReminderEntriesCompanion(')
          ..write('purpose: $purpose, ')
          ..write('opaqueId: $opaqueId, ')
          ..write('minute: $minute, ')
          ..write('message: $message, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HealthEntriesTable healthEntries = $HealthEntriesTable(this);
  late final $MedicationsTable medications = $MedicationsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $TaskTableTable taskTable = $TaskTableTable(this);
  late final $HabitsTable habits = $HabitsTable(this);
  late final $StudyStatsTable studyStats = $StudyStatsTable(this);
  late final $SubjectsTable subjects = $SubjectsTable(this);
  late final $FlashcardsTable flashcards = $FlashcardsTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $FocusLogsTable focusLogs = $FocusLogsTable(this);
  late final $CheckInTableTable checkInTable = $CheckInTableTable(this);
  late final $NotificationsTableTable notificationsTable =
      $NotificationsTableTable(this);
  late final $NotificationDismissalsTable notificationDismissals =
      $NotificationDismissalsTable(this);
  late final $SyncQueueTableTable syncQueueTable = $SyncQueueTableTable(this);
  late final $WaterV2DailyStatesTable waterV2DailyStates =
      $WaterV2DailyStatesTable(this);
  late final $WaterV2IntentsTable waterV2Intents = $WaterV2IntentsTable(this);
  late final $WaterV2PreferencesTable waterV2Preferences =
      $WaterV2PreferencesTable(this);
  late final $MarketPurchasesTable marketPurchases = $MarketPurchasesTable(
    this,
  );
  late final $MarketListsTable marketLists = $MarketListsTable(this);
  late final $MarketItemsTable marketItems = $MarketItemsTable(this);
  late final $StudyReviewEventsTable studyReviewEvents =
      $StudyReviewEventsTable(this);
  late final $HealthSymptomsTable healthSymptoms = $HealthSymptomsTable(this);
  late final $CycleConfigurationsTable cycleConfigurations =
      $CycleConfigurationsTable(this);
  late final $CyclePeriodsTable cyclePeriods = $CyclePeriodsTable(this);
  late final $CycleDailyRecordsTable cycleDailyRecords =
      $CycleDailyRecordsTable(this);
  late final $CycleReminderEntriesTable cycleReminderEntries =
      $CycleReminderEntriesTable(this);
  late final Index idxTransactionsDate = Index(
    'idx_transactions_date',
    'CREATE INDEX idx_transactions_date ON transactions (date)',
  );
  late final Index idxTransactionsCategory = Index(
    'idx_transactions_category',
    'CREATE INDEX idx_transactions_category ON transactions (category)',
  );
  late final Index idxTransactionsType = Index(
    'idx_transactions_type',
    'CREATE INDEX idx_transactions_type ON transactions (type)',
  );
  late final Index idxTasksDate = Index(
    'idx_tasks_date',
    'CREATE INDEX idx_tasks_date ON task_table (date)',
  );
  late final Index idxTasksCompleted = Index(
    'idx_tasks_completed',
    'CREATE INDEX idx_tasks_completed ON task_table (is_completed)',
  );
  late final Index idxCheckinCreatedAt = Index(
    'idx_checkin_created_at',
    'CREATE INDEX idx_checkin_created_at ON check_in_table (created_at)',
  );
  late final Index idxCheckinIsSynced = Index(
    'idx_checkin_is_synced',
    'CREATE INDEX idx_checkin_is_synced ON check_in_table (is_synced)',
  );
  late final NotificationDao notificationDao = NotificationDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    healthEntries,
    medications,
    transactions,
    taskTable,
    habits,
    studyStats,
    subjects,
    flashcards,
    goals,
    focusLogs,
    checkInTable,
    notificationsTable,
    notificationDismissals,
    syncQueueTable,
    waterV2DailyStates,
    waterV2Intents,
    waterV2Preferences,
    marketPurchases,
    marketLists,
    marketItems,
    studyReviewEvents,
    healthSymptoms,
    cycleConfigurations,
    cyclePeriods,
    cycleDailyRecords,
    cycleReminderEntries,
    idxTransactionsDate,
    idxTransactionsCategory,
    idxTransactionsType,
    idxTasksDate,
    idxTasksCompleted,
    idxCheckinCreatedAt,
    idxCheckinIsSynced,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'subjects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('flashcards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('market_purchases', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'flashcards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('study_review_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'health_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('health_symptoms', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$HealthEntriesTableCreateCompanionBuilder =
    HealthEntriesCompanion Function({
      required String docId,
      Value<String> mood,
      Value<int> waterIntakeMl,
      Value<bool> hasTakenPillToday,
      Value<String?> menstrualCycleJson,
      required DateTime date,
      Value<int> rowid,
    });
typedef $$HealthEntriesTableUpdateCompanionBuilder =
    HealthEntriesCompanion Function({
      Value<String> docId,
      Value<String> mood,
      Value<int> waterIntakeMl,
      Value<bool> hasTakenPillToday,
      Value<String?> menstrualCycleJson,
      Value<DateTime> date,
      Value<int> rowid,
    });

final class $$HealthEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $HealthEntriesTable, HealthEntry> {
  $$HealthEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$HealthSymptomsTable, List<HealthSymptom>>
  _healthSymptomsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.healthSymptoms,
    aliasName: 'health_entries__doc_id__health_symptoms__day',
  );

  $$HealthSymptomsTableProcessedTableManager get healthSymptomsRefs {
    final manager = $$HealthSymptomsTableTableManager(
      $_db,
      $_db.healthSymptoms,
    ).filter((f) => f.day.docId.sqlEquals($_itemColumn<String>('doc_id')!));

    final cache = $_typedResult.readTableOrNull(_healthSymptomsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HealthEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthEntriesTable> {
  $$HealthEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get waterIntakeMl => $composableBuilder(
    column: $table.waterIntakeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTakenPillToday => $composableBuilder(
    column: $table.hasTakenPillToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get menstrualCycleJson => $composableBuilder(
    column: $table.menstrualCycleJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> healthSymptomsRefs(
    Expression<bool> Function($$HealthSymptomsTableFilterComposer f) f,
  ) {
    final $$HealthSymptomsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.docId,
      referencedTable: $db.healthSymptoms,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthSymptomsTableFilterComposer(
            $db: $db,
            $table: $db.healthSymptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HealthEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthEntriesTable> {
  $$HealthEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get waterIntakeMl => $composableBuilder(
    column: $table.waterIntakeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTakenPillToday => $composableBuilder(
    column: $table.hasTakenPillToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get menstrualCycleJson => $composableBuilder(
    column: $table.menstrualCycleJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthEntriesTable> {
  $$HealthEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get waterIntakeMl => $composableBuilder(
    column: $table.waterIntakeMl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasTakenPillToday => $composableBuilder(
    column: $table.hasTakenPillToday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get menstrualCycleJson => $composableBuilder(
    column: $table.menstrualCycleJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  Expression<T> healthSymptomsRefs<T extends Object>(
    Expression<T> Function($$HealthSymptomsTableAnnotationComposer a) f,
  ) {
    final $$HealthSymptomsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.docId,
      referencedTable: $db.healthSymptoms,
      getReferencedColumn: (t) => t.day,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthSymptomsTableAnnotationComposer(
            $db: $db,
            $table: $db.healthSymptoms,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HealthEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthEntriesTable,
          HealthEntry,
          $$HealthEntriesTableFilterComposer,
          $$HealthEntriesTableOrderingComposer,
          $$HealthEntriesTableAnnotationComposer,
          $$HealthEntriesTableCreateCompanionBuilder,
          $$HealthEntriesTableUpdateCompanionBuilder,
          (HealthEntry, $$HealthEntriesTableReferences),
          HealthEntry,
          PrefetchHooks Function({bool healthSymptomsRefs})
        > {
  $$HealthEntriesTableTableManager(_$AppDatabase db, $HealthEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> docId = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<int> waterIntakeMl = const Value.absent(),
                Value<bool> hasTakenPillToday = const Value.absent(),
                Value<String?> menstrualCycleJson = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthEntriesCompanion(
                docId: docId,
                mood: mood,
                waterIntakeMl: waterIntakeMl,
                hasTakenPillToday: hasTakenPillToday,
                menstrualCycleJson: menstrualCycleJson,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String docId,
                Value<String> mood = const Value.absent(),
                Value<int> waterIntakeMl = const Value.absent(),
                Value<bool> hasTakenPillToday = const Value.absent(),
                Value<String?> menstrualCycleJson = const Value.absent(),
                required DateTime date,
                Value<int> rowid = const Value.absent(),
              }) => HealthEntriesCompanion.insert(
                docId: docId,
                mood: mood,
                waterIntakeMl: waterIntakeMl,
                hasTakenPillToday: hasTakenPillToday,
                menstrualCycleJson: menstrualCycleJson,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HealthEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({healthSymptomsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (healthSymptomsRefs) db.healthSymptoms,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (healthSymptomsRefs)
                    await $_getPrefetchedData<
                      HealthEntry,
                      $HealthEntriesTable,
                      HealthSymptom
                    >(
                      currentTable: table,
                      referencedTable: $$HealthEntriesTableReferences
                          ._healthSymptomsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HealthEntriesTableReferences(
                            db,
                            table,
                            p0,
                          ).healthSymptomsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.day == item.docId),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HealthEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthEntriesTable,
      HealthEntry,
      $$HealthEntriesTableFilterComposer,
      $$HealthEntriesTableOrderingComposer,
      $$HealthEntriesTableAnnotationComposer,
      $$HealthEntriesTableCreateCompanionBuilder,
      $$HealthEntriesTableUpdateCompanionBuilder,
      (HealthEntry, $$HealthEntriesTableReferences),
      HealthEntry,
      PrefetchHooks Function({bool healthSymptomsRefs})
    >;
typedef $$MedicationsTableCreateCompanionBuilder =
    MedicationsCompanion Function({
      Value<int> id,
      required String firestoreId,
      required String name,
      required DateTime startDate,
      Value<int?> durationDays,
      Value<DateTime?> endDate,
    });
typedef $$MedicationsTableUpdateCompanionBuilder =
    MedicationsCompanion Function({
      Value<int> id,
      Value<String> firestoreId,
      Value<String> name,
      Value<DateTime> startDate,
      Value<int?> durationDays,
      Value<DateTime?> endDate,
    });

class $$MedicationsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableFilterComposer({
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

  ColumnFilters<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedicationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableOrderingComposer({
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

  ColumnOrderings<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationsTable> {
  $$MedicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);
}

class $$MedicationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationsTable,
          Medication,
          $$MedicationsTableFilterComposer,
          $$MedicationsTableOrderingComposer,
          $$MedicationsTableAnnotationComposer,
          $$MedicationsTableCreateCompanionBuilder,
          $$MedicationsTableUpdateCompanionBuilder,
          (
            Medication,
            BaseReferences<_$AppDatabase, $MedicationsTable, Medication>,
          ),
          Medication,
          PrefetchHooks Function()
        > {
  $$MedicationsTableTableManager(_$AppDatabase db, $MedicationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> firestoreId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<int?> durationDays = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => MedicationsCompanion(
                id: id,
                firestoreId: firestoreId,
                name: name,
                startDate: startDate,
                durationDays: durationDays,
                endDate: endDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String firestoreId,
                required String name,
                required DateTime startDate,
                Value<int?> durationDays = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => MedicationsCompanion.insert(
                id: id,
                firestoreId: firestoreId,
                name: name,
                startDate: startDate,
                durationDays: durationDays,
                endDate: endDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationsTable,
      Medication,
      $$MedicationsTableFilterComposer,
      $$MedicationsTableOrderingComposer,
      $$MedicationsTableAnnotationComposer,
      $$MedicationsTableCreateCompanionBuilder,
      $$MedicationsTableUpdateCompanionBuilder,
      (
        Medication,
        BaseReferences<_$AppDatabase, $MedicationsTable, Medication>,
      ),
      Medication,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<String?> firestoreId,
      required String title,
      required double amount,
      required String type,
      required String category,
      required DateTime date,
      Value<bool> isDeleted,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<String?> firestoreId,
      Value<String> title,
      Value<double> amount,
      Value<String> type,
      Value<String> category,
      Value<DateTime> date,
      Value<bool> isDeleted,
    });

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MarketPurchasesTable, List<MarketPurchase>>
  _marketPurchasesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.marketPurchases,
    aliasName: 'transactions__id__market_purchases__finance_transaction_id',
  );

  $$MarketPurchasesTableProcessedTableManager get marketPurchasesRefs {
    final manager =
        $$MarketPurchasesTableTableManager($_db, $_db.marketPurchases).filter(
          (f) => f.financeTransactionId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _marketPurchasesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> marketPurchasesRefs(
    Expression<bool> Function($$MarketPurchasesTableFilterComposer f) f,
  ) {
    final $$MarketPurchasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketPurchases,
      getReferencedColumn: (t) => t.financeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketPurchasesTableFilterComposer(
            $db: $db,
            $table: $db.marketPurchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firestoreId => $composableBuilder(
    column: $table.firestoreId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  Expression<T> marketPurchasesRefs<T extends Object>(
    Expression<T> Function($$MarketPurchasesTableAnnotationComposer a) f,
  ) {
    final $$MarketPurchasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketPurchases,
      getReferencedColumn: (t) => t.financeTransactionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketPurchasesTableAnnotationComposer(
            $db: $db,
            $table: $db.marketPurchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (Transaction, $$TransactionsTableReferences),
          Transaction,
          PrefetchHooks Function({bool marketPurchasesRefs})
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> firestoreId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                firestoreId: firestoreId,
                title: title,
                amount: amount,
                type: type,
                category: category,
                date: date,
                isDeleted: isDeleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> firestoreId = const Value.absent(),
                required String title,
                required double amount,
                required String type,
                required String category,
                required DateTime date,
                Value<bool> isDeleted = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                firestoreId: firestoreId,
                title: title,
                amount: amount,
                type: type,
                category: category,
                date: date,
                isDeleted: isDeleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({marketPurchasesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (marketPurchasesRefs) db.marketPurchases,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (marketPurchasesRefs)
                    await $_getPrefetchedData<
                      Transaction,
                      $TransactionsTable,
                      MarketPurchase
                    >(
                      currentTable: table,
                      referencedTable: $$TransactionsTableReferences
                          ._marketPurchasesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TransactionsTableReferences(
                            db,
                            table,
                            p0,
                          ).marketPurchasesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.financeTransactionId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (Transaction, $$TransactionsTableReferences),
      Transaction,
      PrefetchHooks Function({bool marketPurchasesRefs})
    >;
typedef $$TaskTableTableCreateCompanionBuilder =
    TaskTableCompanion Function({
      required String id,
      required String title,
      required String priority,
      Value<bool> isCompleted,
      required DateTime date,
      Value<int> rowid,
    });
typedef $$TaskTableTableUpdateCompanionBuilder =
    TaskTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> priority,
      Value<bool> isCompleted,
      Value<DateTime> date,
      Value<int> rowid,
    });

class $$TaskTableTableFilterComposer
    extends Composer<_$AppDatabase, $TaskTableTable> {
  $$TaskTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskTableTable> {
  $$TaskTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskTableTable> {
  $$TaskTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$TaskTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskTableTable,
          TaskTableData,
          $$TaskTableTableFilterComposer,
          $$TaskTableTableOrderingComposer,
          $$TaskTableTableAnnotationComposer,
          $$TaskTableTableCreateCompanionBuilder,
          $$TaskTableTableUpdateCompanionBuilder,
          (
            TaskTableData,
            BaseReferences<_$AppDatabase, $TaskTableTable, TaskTableData>,
          ),
          TaskTableData,
          PrefetchHooks Function()
        > {
  $$TaskTableTableTableManager(_$AppDatabase db, $TaskTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskTableCompanion(
                id: id,
                title: title,
                priority: priority,
                isCompleted: isCompleted,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String priority,
                Value<bool> isCompleted = const Value.absent(),
                required DateTime date,
                Value<int> rowid = const Value.absent(),
              }) => TaskTableCompanion.insert(
                id: id,
                title: title,
                priority: priority,
                isCompleted: isCompleted,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskTableTable,
      TaskTableData,
      $$TaskTableTableFilterComposer,
      $$TaskTableTableOrderingComposer,
      $$TaskTableTableAnnotationComposer,
      $$TaskTableTableCreateCompanionBuilder,
      $$TaskTableTableUpdateCompanionBuilder,
      (
        TaskTableData,
        BaseReferences<_$AppDatabase, $TaskTableTable, TaskTableData>,
      ),
      TaskTableData,
      PrefetchHooks Function()
    >;
typedef $$HabitsTableCreateCompanionBuilder =
    HabitsCompanion Function({
      required String id,
      required String title,
      required String completedDates,
      Value<int> rowid,
    });
typedef $$HabitsTableUpdateCompanionBuilder =
    HabitsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> completedDates,
      Value<int> rowid,
    });

class $$HabitsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitsTable> {
  $$HabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get completedDates => $composableBuilder(
    column: $table.completedDates,
    builder: (column) => column,
  );
}

class $$HabitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitsTable,
          Habit,
          $$HabitsTableFilterComposer,
          $$HabitsTableOrderingComposer,
          $$HabitsTableAnnotationComposer,
          $$HabitsTableCreateCompanionBuilder,
          $$HabitsTableUpdateCompanionBuilder,
          (Habit, BaseReferences<_$AppDatabase, $HabitsTable, Habit>),
          Habit,
          PrefetchHooks Function()
        > {
  $$HabitsTableTableManager(_$AppDatabase db, $HabitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> completedDates = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion(
                id: id,
                title: title,
                completedDates: completedDates,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String completedDates,
                Value<int> rowid = const Value.absent(),
              }) => HabitsCompanion.insert(
                id: id,
                title: title,
                completedDates: completedDates,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HabitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitsTable,
      Habit,
      $$HabitsTableFilterComposer,
      $$HabitsTableOrderingComposer,
      $$HabitsTableAnnotationComposer,
      $$HabitsTableCreateCompanionBuilder,
      $$HabitsTableUpdateCompanionBuilder,
      (Habit, BaseReferences<_$AppDatabase, $HabitsTable, Habit>),
      Habit,
      PrefetchHooks Function()
    >;
typedef $$StudyStatsTableCreateCompanionBuilder =
    StudyStatsCompanion Function({
      required String id,
      required int streak,
      required int reviewQueue,
      required double progress,
      Value<int?> lastStudyDate,
      Value<int> rowid,
    });
typedef $$StudyStatsTableUpdateCompanionBuilder =
    StudyStatsCompanion Function({
      Value<String> id,
      Value<int> streak,
      Value<int> reviewQueue,
      Value<double> progress,
      Value<int?> lastStudyDate,
      Value<int> rowid,
    });

class $$StudyStatsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyStatsTable> {
  $$StudyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streak => $composableBuilder(
    column: $table.streak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewQueue => $composableBuilder(
    column: $table.reviewQueue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudyStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyStatsTable> {
  $$StudyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streak => $composableBuilder(
    column: $table.streak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewQueue => $composableBuilder(
    column: $table.reviewQueue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudyStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyStatsTable> {
  $$StudyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get streak =>
      $composableBuilder(column: $table.streak, builder: (column) => column);

  GeneratedColumn<int> get reviewQueue => $composableBuilder(
    column: $table.reviewQueue,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get lastStudyDate => $composableBuilder(
    column: $table.lastStudyDate,
    builder: (column) => column,
  );
}

class $$StudyStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyStatsTable,
          StudyStat,
          $$StudyStatsTableFilterComposer,
          $$StudyStatsTableOrderingComposer,
          $$StudyStatsTableAnnotationComposer,
          $$StudyStatsTableCreateCompanionBuilder,
          $$StudyStatsTableUpdateCompanionBuilder,
          (
            StudyStat,
            BaseReferences<_$AppDatabase, $StudyStatsTable, StudyStat>,
          ),
          StudyStat,
          PrefetchHooks Function()
        > {
  $$StudyStatsTableTableManager(_$AppDatabase db, $StudyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> streak = const Value.absent(),
                Value<int> reviewQueue = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int?> lastStudyDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyStatsCompanion(
                id: id,
                streak: streak,
                reviewQueue: reviewQueue,
                progress: progress,
                lastStudyDate: lastStudyDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int streak,
                required int reviewQueue,
                required double progress,
                Value<int?> lastStudyDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyStatsCompanion.insert(
                id: id,
                streak: streak,
                reviewQueue: reviewQueue,
                progress: progress,
                lastStudyDate: lastStudyDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyStatsTable,
      StudyStat,
      $$StudyStatsTableFilterComposer,
      $$StudyStatsTableOrderingComposer,
      $$StudyStatsTableAnnotationComposer,
      $$StudyStatsTableCreateCompanionBuilder,
      $$StudyStatsTableUpdateCompanionBuilder,
      (StudyStat, BaseReferences<_$AppDatabase, $StudyStatsTable, StudyStat>),
      StudyStat,
      PrefetchHooks Function()
    >;
typedef $$SubjectsTableCreateCompanionBuilder =
    SubjectsCompanion Function({
      required String id,
      required String title,
      required int cardsToReview,
      required int streakDays,
      required double progress,
      required bool hasExam,
      Value<int?> examDate,
      Value<int> rowid,
    });
typedef $$SubjectsTableUpdateCompanionBuilder =
    SubjectsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> cardsToReview,
      Value<int> streakDays,
      Value<double> progress,
      Value<bool> hasExam,
      Value<int?> examDate,
      Value<int> rowid,
    });

final class $$SubjectsTableReferences
    extends BaseReferences<_$AppDatabase, $SubjectsTable, Subject> {
  $$SubjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FlashcardsTable, List<Flashcard>>
  _flashcardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.flashcards,
    aliasName: 'subjects__id__flashcards__subject_id',
  );

  $$FlashcardsTableProcessedTableManager get flashcardsRefs {
    final manager = $$FlashcardsTableTableManager(
      $_db,
      $_db.flashcards,
    ).filter((f) => f.subjectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_flashcardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SubjectsTableFilterComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardsToReview => $composableBuilder(
    column: $table.cardsToReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasExam => $composableBuilder(
    column: $table.hasExam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> flashcardsRefs(
    Expression<bool> Function($$FlashcardsTableFilterComposer f) f,
  ) {
    final $$FlashcardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableFilterComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardsToReview => $composableBuilder(
    column: $table.cardsToReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasExam => $composableBuilder(
    column: $table.hasExam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examDate => $composableBuilder(
    column: $table.examDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubjectsTable> {
  $$SubjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get cardsToReview => $composableBuilder(
    column: $table.cardsToReview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<bool> get hasExam =>
      $composableBuilder(column: $table.hasExam, builder: (column) => column);

  GeneratedColumn<int> get examDate =>
      $composableBuilder(column: $table.examDate, builder: (column) => column);

  Expression<T> flashcardsRefs<T extends Object>(
    Expression<T> Function($$FlashcardsTableAnnotationComposer a) f,
  ) {
    final $$FlashcardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.subjectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SubjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubjectsTable,
          Subject,
          $$SubjectsTableFilterComposer,
          $$SubjectsTableOrderingComposer,
          $$SubjectsTableAnnotationComposer,
          $$SubjectsTableCreateCompanionBuilder,
          $$SubjectsTableUpdateCompanionBuilder,
          (Subject, $$SubjectsTableReferences),
          Subject,
          PrefetchHooks Function({bool flashcardsRefs})
        > {
  $$SubjectsTableTableManager(_$AppDatabase db, $SubjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> cardsToReview = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<bool> hasExam = const Value.absent(),
                Value<int?> examDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion(
                id: id,
                title: title,
                cardsToReview: cardsToReview,
                streakDays: streakDays,
                progress: progress,
                hasExam: hasExam,
                examDate: examDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int cardsToReview,
                required int streakDays,
                required double progress,
                required bool hasExam,
                Value<int?> examDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubjectsCompanion.insert(
                id: id,
                title: title,
                cardsToReview: cardsToReview,
                streakDays: streakDays,
                progress: progress,
                hasExam: hasExam,
                examDate: examDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SubjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({flashcardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (flashcardsRefs) db.flashcards],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (flashcardsRefs)
                    await $_getPrefetchedData<
                      Subject,
                      $SubjectsTable,
                      Flashcard
                    >(
                      currentTable: table,
                      referencedTable: $$SubjectsTableReferences
                          ._flashcardsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SubjectsTableReferences(
                        db,
                        table,
                        p0,
                      ).flashcardsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.subjectId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SubjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubjectsTable,
      Subject,
      $$SubjectsTableFilterComposer,
      $$SubjectsTableOrderingComposer,
      $$SubjectsTableAnnotationComposer,
      $$SubjectsTableCreateCompanionBuilder,
      $$SubjectsTableUpdateCompanionBuilder,
      (Subject, $$SubjectsTableReferences),
      Subject,
      PrefetchHooks Function({bool flashcardsRefs})
    >;
typedef $$FlashcardsTableCreateCompanionBuilder =
    FlashcardsCompanion Function({
      required String id,
      required String subjectId,
      required String question,
      required String answer,
      Value<int?> lastReviewed,
      Value<int> rowid,
    });
typedef $$FlashcardsTableUpdateCompanionBuilder =
    FlashcardsCompanion Function({
      Value<String> id,
      Value<String> subjectId,
      Value<String> question,
      Value<String> answer,
      Value<int?> lastReviewed,
      Value<int> rowid,
    });

final class $$FlashcardsTableReferences
    extends BaseReferences<_$AppDatabase, $FlashcardsTable, Flashcard> {
  $$FlashcardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SubjectsTable _subjectIdTable(_$AppDatabase db) =>
      db.subjects.createAlias('flashcards__subject_id__subjects__id');

  $$SubjectsTableProcessedTableManager get subjectId {
    final $_column = $_itemColumn<String>('subject_id')!;

    final manager = $$SubjectsTableTableManager(
      $_db,
      $_db.subjects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_subjectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StudyReviewEventsTable, List<StudyReviewEvent>>
  _studyReviewEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.studyReviewEvents,
        aliasName: 'flashcards__id__study_review_events__card_id',
      );

  $$StudyReviewEventsTableProcessedTableManager get studyReviewEventsRefs {
    final manager = $$StudyReviewEventsTableTableManager(
      $_db,
      $_db.studyReviewEvents,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _studyReviewEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FlashcardsTableFilterComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => ColumnFilters(column),
  );

  $$SubjectsTableFilterComposer get subjectId {
    final $$SubjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableFilterComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> studyReviewEventsRefs(
    Expression<bool> Function($$StudyReviewEventsTableFilterComposer f) f,
  ) {
    final $$StudyReviewEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studyReviewEvents,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudyReviewEventsTableFilterComposer(
            $db: $db,
            $table: $db.studyReviewEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FlashcardsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get question => $composableBuilder(
    column: $table.question,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => ColumnOrderings(column),
  );

  $$SubjectsTableOrderingComposer get subjectId {
    final $$SubjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableOrderingComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlashcardsTable> {
  $$FlashcardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get question =>
      $composableBuilder(column: $table.question, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => column,
  );

  $$SubjectsTableAnnotationComposer get subjectId {
    final $$SubjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.subjectId,
      referencedTable: $db.subjects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.subjects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> studyReviewEventsRefs<T extends Object>(
    Expression<T> Function($$StudyReviewEventsTableAnnotationComposer a) f,
  ) {
    final $$StudyReviewEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.studyReviewEvents,
          getReferencedColumn: (t) => t.cardId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StudyReviewEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.studyReviewEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FlashcardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlashcardsTable,
          Flashcard,
          $$FlashcardsTableFilterComposer,
          $$FlashcardsTableOrderingComposer,
          $$FlashcardsTableAnnotationComposer,
          $$FlashcardsTableCreateCompanionBuilder,
          $$FlashcardsTableUpdateCompanionBuilder,
          (Flashcard, $$FlashcardsTableReferences),
          Flashcard,
          PrefetchHooks Function({bool subjectId, bool studyReviewEventsRefs})
        > {
  $$FlashcardsTableTableManager(_$AppDatabase db, $FlashcardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlashcardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlashcardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlashcardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> question = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int?> lastReviewed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlashcardsCompanion(
                id: id,
                subjectId: subjectId,
                question: question,
                answer: answer,
                lastReviewed: lastReviewed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectId,
                required String question,
                required String answer,
                Value<int?> lastReviewed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FlashcardsCompanion.insert(
                id: id,
                subjectId: subjectId,
                question: question,
                answer: answer,
                lastReviewed: lastReviewed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FlashcardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({subjectId = false, studyReviewEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (studyReviewEventsRefs) db.studyReviewEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (subjectId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.subjectId,
                                    referencedTable: $$FlashcardsTableReferences
                                        ._subjectIdTable(db),
                                    referencedColumn:
                                        $$FlashcardsTableReferences
                                            ._subjectIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (studyReviewEventsRefs)
                        await $_getPrefetchedData<
                          Flashcard,
                          $FlashcardsTable,
                          StudyReviewEvent
                        >(
                          currentTable: table,
                          referencedTable: $$FlashcardsTableReferences
                              ._studyReviewEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FlashcardsTableReferences(
                                db,
                                table,
                                p0,
                              ).studyReviewEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.cardId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FlashcardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlashcardsTable,
      Flashcard,
      $$FlashcardsTableFilterComposer,
      $$FlashcardsTableOrderingComposer,
      $$FlashcardsTableAnnotationComposer,
      $$FlashcardsTableCreateCompanionBuilder,
      $$FlashcardsTableUpdateCompanionBuilder,
      (Flashcard, $$FlashcardsTableReferences),
      Flashcard,
      PrefetchHooks Function({bool subjectId, bool studyReviewEventsRefs})
    >;
typedef $$GoalsTableCreateCompanionBuilder =
    GoalsCompanion Function({
      required String id,
      required String title,
      required String period,
      required int currentValue,
      required int targetValue,
      required int createdAt,
      required int lastReset,
      Value<int> rowid,
    });
typedef $$GoalsTableUpdateCompanionBuilder =
    GoalsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> period,
      Value<int> currentValue,
      Value<int> targetValue,
      Value<int> createdAt,
      Value<int> lastReset,
      Value<int> rowid,
    });

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReset => $composableBuilder(
    column: $table.lastReset,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReset => $composableBuilder(
    column: $table.lastReset,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get lastReset =>
      $composableBuilder(column: $table.lastReset, builder: (column) => column);
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, BaseReferences<_$AppDatabase, $GoalsTable, Goal>),
          Goal,
          PrefetchHooks Function()
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> period = const Value.absent(),
                Value<int> currentValue = const Value.absent(),
                Value<int> targetValue = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> lastReset = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                title: title,
                period: period,
                currentValue: currentValue,
                targetValue: targetValue,
                createdAt: createdAt,
                lastReset: lastReset,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String period,
                required int currentValue,
                required int targetValue,
                required int createdAt,
                required int lastReset,
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                title: title,
                period: period,
                currentValue: currentValue,
                targetValue: targetValue,
                createdAt: createdAt,
                lastReset: lastReset,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, BaseReferences<_$AppDatabase, $GoalsTable, Goal>),
      Goal,
      PrefetchHooks Function()
    >;
typedef $$FocusLogsTableCreateCompanionBuilder =
    FocusLogsCompanion Function({
      Value<int> id,
      required String targetId,
      required String targetType,
      required int durationSeconds,
      required int timestamp,
    });
typedef $$FocusLogsTableUpdateCompanionBuilder =
    FocusLogsCompanion Function({
      Value<int> id,
      Value<String> targetId,
      Value<String> targetType,
      Value<int> durationSeconds,
      Value<int> timestamp,
    });

class $$FocusLogsTableFilterComposer
    extends Composer<_$AppDatabase, $FocusLogsTable> {
  $$FocusLogsTableFilterComposer({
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

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FocusLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $FocusLogsTable> {
  $$FocusLogsTableOrderingComposer({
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

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FocusLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FocusLogsTable> {
  $$FocusLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);
}

class $$FocusLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FocusLogsTable,
          FocusLog,
          $$FocusLogsTableFilterComposer,
          $$FocusLogsTableOrderingComposer,
          $$FocusLogsTableAnnotationComposer,
          $$FocusLogsTableCreateCompanionBuilder,
          $$FocusLogsTableUpdateCompanionBuilder,
          (FocusLog, BaseReferences<_$AppDatabase, $FocusLogsTable, FocusLog>),
          FocusLog,
          PrefetchHooks Function()
        > {
  $$FocusLogsTableTableManager(_$AppDatabase db, $FocusLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FocusLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FocusLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FocusLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String> targetType = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<int> timestamp = const Value.absent(),
              }) => FocusLogsCompanion(
                id: id,
                targetId: targetId,
                targetType: targetType,
                durationSeconds: durationSeconds,
                timestamp: timestamp,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String targetId,
                required String targetType,
                required int durationSeconds,
                required int timestamp,
              }) => FocusLogsCompanion.insert(
                id: id,
                targetId: targetId,
                targetType: targetType,
                durationSeconds: durationSeconds,
                timestamp: timestamp,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FocusLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FocusLogsTable,
      FocusLog,
      $$FocusLogsTableFilterComposer,
      $$FocusLogsTableOrderingComposer,
      $$FocusLogsTableAnnotationComposer,
      $$FocusLogsTableCreateCompanionBuilder,
      $$FocusLogsTableUpdateCompanionBuilder,
      (FocusLog, BaseReferences<_$AppDatabase, $FocusLogsTable, FocusLog>),
      FocusLog,
      PrefetchHooks Function()
    >;
typedef $$CheckInTableTableCreateCompanionBuilder =
    CheckInTableCompanion Function({
      required String id,
      required double energy,
      required double focus,
      required double motivation,
      required DateTime createdAt,
      Value<bool> isSynced,
      Value<int> rowid,
    });
typedef $$CheckInTableTableUpdateCompanionBuilder =
    CheckInTableCompanion Function({
      Value<String> id,
      Value<double> energy,
      Value<double> focus,
      Value<double> motivation,
      Value<DateTime> createdAt,
      Value<bool> isSynced,
      Value<int> rowid,
    });

class $$CheckInTableTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInTableTable> {
  $$CheckInTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckInTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInTableTable> {
  $$CheckInTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckInTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInTableTable> {
  $$CheckInTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<double> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<double> get motivation => $composableBuilder(
    column: $table.motivation,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$CheckInTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInTableTable,
          CheckInEntry,
          $$CheckInTableTableFilterComposer,
          $$CheckInTableTableOrderingComposer,
          $$CheckInTableTableAnnotationComposer,
          $$CheckInTableTableCreateCompanionBuilder,
          $$CheckInTableTableUpdateCompanionBuilder,
          (
            CheckInEntry,
            BaseReferences<_$AppDatabase, $CheckInTableTable, CheckInEntry>,
          ),
          CheckInEntry,
          PrefetchHooks Function()
        > {
  $$CheckInTableTableTableManager(_$AppDatabase db, $CheckInTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<double> energy = const Value.absent(),
                Value<double> focus = const Value.absent(),
                Value<double> motivation = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInTableCompanion(
                id: id,
                energy: energy,
                focus: focus,
                motivation: motivation,
                createdAt: createdAt,
                isSynced: isSynced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required double energy,
                required double focus,
                required double motivation,
                required DateTime createdAt,
                Value<bool> isSynced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInTableCompanion.insert(
                id: id,
                energy: energy,
                focus: focus,
                motivation: motivation,
                createdAt: createdAt,
                isSynced: isSynced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CheckInTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInTableTable,
      CheckInEntry,
      $$CheckInTableTableFilterComposer,
      $$CheckInTableTableOrderingComposer,
      $$CheckInTableTableAnnotationComposer,
      $$CheckInTableTableCreateCompanionBuilder,
      $$CheckInTableTableUpdateCompanionBuilder,
      (
        CheckInEntry,
        BaseReferences<_$AppDatabase, $CheckInTableTable, CheckInEntry>,
      ),
      CheckInEntry,
      PrefetchHooks Function()
    >;
typedef $$NotificationsTableTableCreateCompanionBuilder =
    NotificationsTableCompanion Function({
      required String id,
      required String title,
      required String description,
      required String priority,
      required String moduleType,
      required String route,
      Value<bool> isRead,
      Value<bool> isCompleted,
      Value<DateTime?> dueDate,
      required DateTime createdAt,
      Value<String?> occurrenceKey,
      Value<int> rowid,
    });
typedef $$NotificationsTableTableUpdateCompanionBuilder =
    NotificationsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> description,
      Value<String> priority,
      Value<String> moduleType,
      Value<String> route,
      Value<bool> isRead,
      Value<bool> isCompleted,
      Value<DateTime?> dueDate,
      Value<DateTime> createdAt,
      Value<String?> occurrenceKey,
      Value<int> rowid,
    });

class $$NotificationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get route => $composableBuilder(
    column: $table.route,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRead => $composableBuilder(
    column: $table.isRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTableTable> {
  $$NotificationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get moduleType => $composableBuilder(
    column: $table.moduleType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get route =>
      $composableBuilder(column: $table.route, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );
}

class $$NotificationsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationsTableTable,
          NotificationsTableData,
          $$NotificationsTableTableFilterComposer,
          $$NotificationsTableTableOrderingComposer,
          $$NotificationsTableTableAnnotationComposer,
          $$NotificationsTableTableCreateCompanionBuilder,
          $$NotificationsTableTableUpdateCompanionBuilder,
          (
            NotificationsTableData,
            BaseReferences<
              _$AppDatabase,
              $NotificationsTableTable,
              NotificationsTableData
            >,
          ),
          NotificationsTableData,
          PrefetchHooks Function()
        > {
  $$NotificationsTableTableTableManager(
    _$AppDatabase db,
    $NotificationsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> moduleType = const Value.absent(),
                Value<String> route = const Value.absent(),
                Value<bool> isRead = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> occurrenceKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsTableCompanion(
                id: id,
                title: title,
                description: description,
                priority: priority,
                moduleType: moduleType,
                route: route,
                isRead: isRead,
                isCompleted: isCompleted,
                dueDate: dueDate,
                createdAt: createdAt,
                occurrenceKey: occurrenceKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String description,
                required String priority,
                required String moduleType,
                required String route,
                Value<bool> isRead = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                required DateTime createdAt,
                Value<String?> occurrenceKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsTableCompanion.insert(
                id: id,
                title: title,
                description: description,
                priority: priority,
                moduleType: moduleType,
                route: route,
                isRead: isRead,
                isCompleted: isCompleted,
                dueDate: dueDate,
                createdAt: createdAt,
                occurrenceKey: occurrenceKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationsTableTable,
      NotificationsTableData,
      $$NotificationsTableTableFilterComposer,
      $$NotificationsTableTableOrderingComposer,
      $$NotificationsTableTableAnnotationComposer,
      $$NotificationsTableTableCreateCompanionBuilder,
      $$NotificationsTableTableUpdateCompanionBuilder,
      (
        NotificationsTableData,
        BaseReferences<
          _$AppDatabase,
          $NotificationsTableTable,
          NotificationsTableData
        >,
      ),
      NotificationsTableData,
      PrefetchHooks Function()
    >;
typedef $$NotificationDismissalsTableCreateCompanionBuilder =
    NotificationDismissalsCompanion Function({
      required String notificationId,
      required String occurrenceKey,
      required DateTime dismissedAt,
      Value<int> rowid,
    });
typedef $$NotificationDismissalsTableUpdateCompanionBuilder =
    NotificationDismissalsCompanion Function({
      Value<String> notificationId,
      Value<String> occurrenceKey,
      Value<DateTime> dismissedAt,
      Value<int> rowid,
    });

class $$NotificationDismissalsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationDismissalsTable> {
  $$NotificationDismissalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationDismissalsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationDismissalsTable> {
  $$NotificationDismissalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationDismissalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationDismissalsTable> {
  $$NotificationDismissalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dismissedAt => $composableBuilder(
    column: $table.dismissedAt,
    builder: (column) => column,
  );
}

class $$NotificationDismissalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationDismissalsTable,
          NotificationDismissal,
          $$NotificationDismissalsTableFilterComposer,
          $$NotificationDismissalsTableOrderingComposer,
          $$NotificationDismissalsTableAnnotationComposer,
          $$NotificationDismissalsTableCreateCompanionBuilder,
          $$NotificationDismissalsTableUpdateCompanionBuilder,
          (
            NotificationDismissal,
            BaseReferences<
              _$AppDatabase,
              $NotificationDismissalsTable,
              NotificationDismissal
            >,
          ),
          NotificationDismissal,
          PrefetchHooks Function()
        > {
  $$NotificationDismissalsTableTableManager(
    _$AppDatabase db,
    $NotificationDismissalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationDismissalsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationDismissalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationDismissalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> notificationId = const Value.absent(),
                Value<String> occurrenceKey = const Value.absent(),
                Value<DateTime> dismissedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationDismissalsCompanion(
                notificationId: notificationId,
                occurrenceKey: occurrenceKey,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String notificationId,
                required String occurrenceKey,
                required DateTime dismissedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationDismissalsCompanion.insert(
                notificationId: notificationId,
                occurrenceKey: occurrenceKey,
                dismissedAt: dismissedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationDismissalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationDismissalsTable,
      NotificationDismissal,
      $$NotificationDismissalsTableFilterComposer,
      $$NotificationDismissalsTableOrderingComposer,
      $$NotificationDismissalsTableAnnotationComposer,
      $$NotificationDismissalsTableCreateCompanionBuilder,
      $$NotificationDismissalsTableUpdateCompanionBuilder,
      (
        NotificationDismissal,
        BaseReferences<
          _$AppDatabase,
          $NotificationDismissalsTable,
          NotificationDismissal
        >,
      ),
      NotificationDismissal,
      PrefetchHooks Function()
    >;
typedef $$SyncQueueTableTableCreateCompanionBuilder =
    SyncQueueTableCompanion Function({
      Value<int> id,
      Value<String?> ownerUid,
      required String collection,
      required String docId,
      required String operationType,
      required String payloadJson,
      required int createdAt,
      Value<bool> isSynced,
      Value<String> status,
      Value<String?> lastErrorCode,
      Value<int> attemptCount,
      Value<int?> lastAttemptAt,
    });
typedef $$SyncQueueTableTableUpdateCompanionBuilder =
    SyncQueueTableCompanion Function({
      Value<int> id,
      Value<String?> ownerUid,
      Value<String> collection,
      Value<String> docId,
      Value<String> operationType,
      Value<String> payloadJson,
      Value<int> createdAt,
      Value<bool> isSynced,
      Value<String> status,
      Value<String?> lastErrorCode,
      Value<int> attemptCount,
      Value<int?> lastAttemptAt,
    });

class $$SyncQueueTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableFilterComposer({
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

  ColumnFilters<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncQueueTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableOrderingComposer({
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

  ColumnOrderings<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get docId => $composableBuilder(
    column: $table.docId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncQueueTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get collection => $composableBuilder(
    column: $table.collection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get docId =>
      $composableBuilder(column: $table.docId, builder: (column) => column);

  GeneratedColumn<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );
}

class $$SyncQueueTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncQueueTableTable,
          SyncQueueTableData,
          $$SyncQueueTableTableFilterComposer,
          $$SyncQueueTableTableOrderingComposer,
          $$SyncQueueTableTableAnnotationComposer,
          $$SyncQueueTableTableCreateCompanionBuilder,
          $$SyncQueueTableTableUpdateCompanionBuilder,
          (
            SyncQueueTableData,
            BaseReferences<
              _$AppDatabase,
              $SyncQueueTableTable,
              SyncQueueTableData
            >,
          ),
          SyncQueueTableData,
          PrefetchHooks Function()
        > {
  $$SyncQueueTableTableTableManager(
    _$AppDatabase db,
    $SyncQueueTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> ownerUid = const Value.absent(),
                Value<String> collection = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<String> operationType = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> lastAttemptAt = const Value.absent(),
              }) => SyncQueueTableCompanion(
                id: id,
                ownerUid: ownerUid,
                collection: collection,
                docId: docId,
                operationType: operationType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                isSynced: isSynced,
                status: status,
                lastErrorCode: lastErrorCode,
                attemptCount: attemptCount,
                lastAttemptAt: lastAttemptAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> ownerUid = const Value.absent(),
                required String collection,
                required String docId,
                required String operationType,
                required String payloadJson,
                required int createdAt,
                Value<bool> isSynced = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> lastAttemptAt = const Value.absent(),
              }) => SyncQueueTableCompanion.insert(
                id: id,
                ownerUid: ownerUid,
                collection: collection,
                docId: docId,
                operationType: operationType,
                payloadJson: payloadJson,
                createdAt: createdAt,
                isSynced: isSynced,
                status: status,
                lastErrorCode: lastErrorCode,
                attemptCount: attemptCount,
                lastAttemptAt: lastAttemptAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncQueueTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncQueueTableTable,
      SyncQueueTableData,
      $$SyncQueueTableTableFilterComposer,
      $$SyncQueueTableTableOrderingComposer,
      $$SyncQueueTableTableAnnotationComposer,
      $$SyncQueueTableTableCreateCompanionBuilder,
      $$SyncQueueTableTableUpdateCompanionBuilder,
      (
        SyncQueueTableData,
        BaseReferences<_$AppDatabase, $SyncQueueTableTable, SyncQueueTableData>,
      ),
      SyncQueueTableData,
      PrefetchHooks Function()
    >;
typedef $$WaterV2DailyStatesTableCreateCompanionBuilder =
    WaterV2DailyStatesCompanion Function({
      required String ownerUid,
      required String healthDay,
      required String epoch,
      required int revision,
      required int confirmedWaterIntakeMl,
      required String reconciledAtUtc,
      Value<int> rowid,
    });
typedef $$WaterV2DailyStatesTableUpdateCompanionBuilder =
    WaterV2DailyStatesCompanion Function({
      Value<String> ownerUid,
      Value<String> healthDay,
      Value<String> epoch,
      Value<int> revision,
      Value<int> confirmedWaterIntakeMl,
      Value<String> reconciledAtUtc,
      Value<int> rowid,
    });

class $$WaterV2DailyStatesTableFilterComposer
    extends Composer<_$AppDatabase, $WaterV2DailyStatesTable> {
  $$WaterV2DailyStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get healthDay => $composableBuilder(
    column: $table.healthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confirmedWaterIntakeMl => $composableBuilder(
    column: $table.confirmedWaterIntakeMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reconciledAtUtc => $composableBuilder(
    column: $table.reconciledAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterV2DailyStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterV2DailyStatesTable> {
  $$WaterV2DailyStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get healthDay => $composableBuilder(
    column: $table.healthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confirmedWaterIntakeMl => $composableBuilder(
    column: $table.confirmedWaterIntakeMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reconciledAtUtc => $composableBuilder(
    column: $table.reconciledAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterV2DailyStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterV2DailyStatesTable> {
  $$WaterV2DailyStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get healthDay =>
      $composableBuilder(column: $table.healthDay, builder: (column) => column);

  GeneratedColumn<String> get epoch =>
      $composableBuilder(column: $table.epoch, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get confirmedWaterIntakeMl => $composableBuilder(
    column: $table.confirmedWaterIntakeMl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reconciledAtUtc => $composableBuilder(
    column: $table.reconciledAtUtc,
    builder: (column) => column,
  );
}

class $$WaterV2DailyStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterV2DailyStatesTable,
          WaterV2DailyState,
          $$WaterV2DailyStatesTableFilterComposer,
          $$WaterV2DailyStatesTableOrderingComposer,
          $$WaterV2DailyStatesTableAnnotationComposer,
          $$WaterV2DailyStatesTableCreateCompanionBuilder,
          $$WaterV2DailyStatesTableUpdateCompanionBuilder,
          (
            WaterV2DailyState,
            BaseReferences<
              _$AppDatabase,
              $WaterV2DailyStatesTable,
              WaterV2DailyState
            >,
          ),
          WaterV2DailyState,
          PrefetchHooks Function()
        > {
  $$WaterV2DailyStatesTableTableManager(
    _$AppDatabase db,
    $WaterV2DailyStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterV2DailyStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterV2DailyStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterV2DailyStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> ownerUid = const Value.absent(),
                Value<String> healthDay = const Value.absent(),
                Value<String> epoch = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> confirmedWaterIntakeMl = const Value.absent(),
                Value<String> reconciledAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterV2DailyStatesCompanion(
                ownerUid: ownerUid,
                healthDay: healthDay,
                epoch: epoch,
                revision: revision,
                confirmedWaterIntakeMl: confirmedWaterIntakeMl,
                reconciledAtUtc: reconciledAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUid,
                required String healthDay,
                required String epoch,
                required int revision,
                required int confirmedWaterIntakeMl,
                required String reconciledAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => WaterV2DailyStatesCompanion.insert(
                ownerUid: ownerUid,
                healthDay: healthDay,
                epoch: epoch,
                revision: revision,
                confirmedWaterIntakeMl: confirmedWaterIntakeMl,
                reconciledAtUtc: reconciledAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterV2DailyStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterV2DailyStatesTable,
      WaterV2DailyState,
      $$WaterV2DailyStatesTableFilterComposer,
      $$WaterV2DailyStatesTableOrderingComposer,
      $$WaterV2DailyStatesTableAnnotationComposer,
      $$WaterV2DailyStatesTableCreateCompanionBuilder,
      $$WaterV2DailyStatesTableUpdateCompanionBuilder,
      (
        WaterV2DailyState,
        BaseReferences<
          _$AppDatabase,
          $WaterV2DailyStatesTable,
          WaterV2DailyState
        >,
      ),
      WaterV2DailyState,
      PrefetchHooks Function()
    >;
typedef $$WaterV2IntentsTableCreateCompanionBuilder =
    WaterV2IntentsCompanion Function({
      required String ownerUid,
      required String mutationId,
      required String healthDay,
      required int deltaMl,
      required String occurredAtUtc,
      required int timeZoneOffsetMinutes,
      Value<String?> originEpoch,
      Value<String> localStatus,
      Value<int?> syncQueueId,
      Value<int> rowid,
    });
typedef $$WaterV2IntentsTableUpdateCompanionBuilder =
    WaterV2IntentsCompanion Function({
      Value<String> ownerUid,
      Value<String> mutationId,
      Value<String> healthDay,
      Value<int> deltaMl,
      Value<String> occurredAtUtc,
      Value<int> timeZoneOffsetMinutes,
      Value<String?> originEpoch,
      Value<String> localStatus,
      Value<int?> syncQueueId,
      Value<int> rowid,
    });

class $$WaterV2IntentsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterV2IntentsTable> {
  $$WaterV2IntentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get healthDay => $composableBuilder(
    column: $table.healthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deltaMl => $composableBuilder(
    column: $table.deltaMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeZoneOffsetMinutes => $composableBuilder(
    column: $table.timeZoneOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originEpoch => $composableBuilder(
    column: $table.originEpoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localStatus => $composableBuilder(
    column: $table.localStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncQueueId => $composableBuilder(
    column: $table.syncQueueId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterV2IntentsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterV2IntentsTable> {
  $$WaterV2IntentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get healthDay => $composableBuilder(
    column: $table.healthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deltaMl => $composableBuilder(
    column: $table.deltaMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeZoneOffsetMinutes => $composableBuilder(
    column: $table.timeZoneOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originEpoch => $composableBuilder(
    column: $table.originEpoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localStatus => $composableBuilder(
    column: $table.localStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncQueueId => $composableBuilder(
    column: $table.syncQueueId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterV2IntentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterV2IntentsTable> {
  $$WaterV2IntentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get healthDay =>
      $composableBuilder(column: $table.healthDay, builder: (column) => column);

  GeneratedColumn<int> get deltaMl =>
      $composableBuilder(column: $table.deltaMl, builder: (column) => column);

  GeneratedColumn<String> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeZoneOffsetMinutes => $composableBuilder(
    column: $table.timeZoneOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originEpoch => $composableBuilder(
    column: $table.originEpoch,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localStatus => $composableBuilder(
    column: $table.localStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncQueueId => $composableBuilder(
    column: $table.syncQueueId,
    builder: (column) => column,
  );
}

class $$WaterV2IntentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterV2IntentsTable,
          WaterV2Intent,
          $$WaterV2IntentsTableFilterComposer,
          $$WaterV2IntentsTableOrderingComposer,
          $$WaterV2IntentsTableAnnotationComposer,
          $$WaterV2IntentsTableCreateCompanionBuilder,
          $$WaterV2IntentsTableUpdateCompanionBuilder,
          (
            WaterV2Intent,
            BaseReferences<_$AppDatabase, $WaterV2IntentsTable, WaterV2Intent>,
          ),
          WaterV2Intent,
          PrefetchHooks Function()
        > {
  $$WaterV2IntentsTableTableManager(
    _$AppDatabase db,
    $WaterV2IntentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterV2IntentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterV2IntentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterV2IntentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerUid = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> healthDay = const Value.absent(),
                Value<int> deltaMl = const Value.absent(),
                Value<String> occurredAtUtc = const Value.absent(),
                Value<int> timeZoneOffsetMinutes = const Value.absent(),
                Value<String?> originEpoch = const Value.absent(),
                Value<String> localStatus = const Value.absent(),
                Value<int?> syncQueueId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterV2IntentsCompanion(
                ownerUid: ownerUid,
                mutationId: mutationId,
                healthDay: healthDay,
                deltaMl: deltaMl,
                occurredAtUtc: occurredAtUtc,
                timeZoneOffsetMinutes: timeZoneOffsetMinutes,
                originEpoch: originEpoch,
                localStatus: localStatus,
                syncQueueId: syncQueueId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerUid,
                required String mutationId,
                required String healthDay,
                required int deltaMl,
                required String occurredAtUtc,
                required int timeZoneOffsetMinutes,
                Value<String?> originEpoch = const Value.absent(),
                Value<String> localStatus = const Value.absent(),
                Value<int?> syncQueueId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterV2IntentsCompanion.insert(
                ownerUid: ownerUid,
                mutationId: mutationId,
                healthDay: healthDay,
                deltaMl: deltaMl,
                occurredAtUtc: occurredAtUtc,
                timeZoneOffsetMinutes: timeZoneOffsetMinutes,
                originEpoch: originEpoch,
                localStatus: localStatus,
                syncQueueId: syncQueueId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterV2IntentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterV2IntentsTable,
      WaterV2Intent,
      $$WaterV2IntentsTableFilterComposer,
      $$WaterV2IntentsTableOrderingComposer,
      $$WaterV2IntentsTableAnnotationComposer,
      $$WaterV2IntentsTableCreateCompanionBuilder,
      $$WaterV2IntentsTableUpdateCompanionBuilder,
      (
        WaterV2Intent,
        BaseReferences<_$AppDatabase, $WaterV2IntentsTable, WaterV2Intent>,
      ),
      WaterV2Intent,
      PrefetchHooks Function()
    >;
typedef $$WaterV2PreferencesTableCreateCompanionBuilder =
    WaterV2PreferencesCompanion Function({
      Value<String?> initialHealthDay,
      Value<String?> epoch,
      required String ownerUid,
      Value<int> goalMl,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WaterV2PreferencesTableUpdateCompanionBuilder =
    WaterV2PreferencesCompanion Function({
      Value<String?> initialHealthDay,
      Value<String?> epoch,
      Value<String> ownerUid,
      Value<int> goalMl,
      Value<int> revision,
      Value<int> rowid,
    });

class $$WaterV2PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $WaterV2PreferencesTable> {
  $$WaterV2PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get initialHealthDay => $composableBuilder(
    column: $table.initialHealthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get goalMl => $composableBuilder(
    column: $table.goalMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterV2PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterV2PreferencesTable> {
  $$WaterV2PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get initialHealthDay => $composableBuilder(
    column: $table.initialHealthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get epoch => $composableBuilder(
    column: $table.epoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerUid => $composableBuilder(
    column: $table.ownerUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get goalMl => $composableBuilder(
    column: $table.goalMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterV2PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterV2PreferencesTable> {
  $$WaterV2PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get initialHealthDay => $composableBuilder(
    column: $table.initialHealthDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get epoch =>
      $composableBuilder(column: $table.epoch, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);

  GeneratedColumn<int> get goalMl =>
      $composableBuilder(column: $table.goalMl, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);
}

class $$WaterV2PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterV2PreferencesTable,
          WaterV2Preference,
          $$WaterV2PreferencesTableFilterComposer,
          $$WaterV2PreferencesTableOrderingComposer,
          $$WaterV2PreferencesTableAnnotationComposer,
          $$WaterV2PreferencesTableCreateCompanionBuilder,
          $$WaterV2PreferencesTableUpdateCompanionBuilder,
          (
            WaterV2Preference,
            BaseReferences<
              _$AppDatabase,
              $WaterV2PreferencesTable,
              WaterV2Preference
            >,
          ),
          WaterV2Preference,
          PrefetchHooks Function()
        > {
  $$WaterV2PreferencesTableTableManager(
    _$AppDatabase db,
    $WaterV2PreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterV2PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterV2PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterV2PreferencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String?> initialHealthDay = const Value.absent(),
                Value<String?> epoch = const Value.absent(),
                Value<String> ownerUid = const Value.absent(),
                Value<int> goalMl = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterV2PreferencesCompanion(
                initialHealthDay: initialHealthDay,
                epoch: epoch,
                ownerUid: ownerUid,
                goalMl: goalMl,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> initialHealthDay = const Value.absent(),
                Value<String?> epoch = const Value.absent(),
                required String ownerUid,
                Value<int> goalMl = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterV2PreferencesCompanion.insert(
                initialHealthDay: initialHealthDay,
                epoch: epoch,
                ownerUid: ownerUid,
                goalMl: goalMl,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterV2PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterV2PreferencesTable,
      WaterV2Preference,
      $$WaterV2PreferencesTableFilterComposer,
      $$WaterV2PreferencesTableOrderingComposer,
      $$WaterV2PreferencesTableAnnotationComposer,
      $$WaterV2PreferencesTableCreateCompanionBuilder,
      $$WaterV2PreferencesTableUpdateCompanionBuilder,
      (
        WaterV2Preference,
        BaseReferences<
          _$AppDatabase,
          $WaterV2PreferencesTable,
          WaterV2Preference
        >,
      ),
      WaterV2Preference,
      PrefetchHooks Function()
    >;
typedef $$MarketPurchasesTableCreateCompanionBuilder =
    MarketPurchasesCompanion Function({
      Value<int> id,
      required DateTime purchasedAt,
      required int totalCents,
      Value<int?> financeTransactionId,
    });
typedef $$MarketPurchasesTableUpdateCompanionBuilder =
    MarketPurchasesCompanion Function({
      Value<int> id,
      Value<DateTime> purchasedAt,
      Value<int> totalCents,
      Value<int?> financeTransactionId,
    });

final class $$MarketPurchasesTableReferences
    extends
        BaseReferences<_$AppDatabase, $MarketPurchasesTable, MarketPurchase> {
  $$MarketPurchasesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TransactionsTable _financeTransactionIdTable(_$AppDatabase db) =>
      db.transactions.createAlias(
        'market_purchases__finance_transaction_id__transactions__id',
      );

  $$TransactionsTableProcessedTableManager? get financeTransactionId {
    final $_column = $_itemColumn<int>('finance_transaction_id');
    if ($_column == null) return null;
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _financeTransactionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MarketItemsTable, List<MarketItem>>
  _marketItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.marketItems,
    aliasName: 'market_purchases__id__market_items__purchase_id',
  );

  $$MarketItemsTableProcessedTableManager get marketItemsRefs {
    final manager = $$MarketItemsTableTableManager(
      $_db,
      $_db.marketItems,
    ).filter((f) => f.purchaseId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_marketItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MarketPurchasesTableFilterComposer
    extends Composer<_$AppDatabase, $MarketPurchasesTable> {
  $$MarketPurchasesTableFilterComposer({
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

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  $$TransactionsTableFilterComposer get financeTransactionId {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.financeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> marketItemsRefs(
    Expression<bool> Function($$MarketItemsTableFilterComposer f) f,
  ) {
    final $$MarketItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketItems,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketItemsTableFilterComposer(
            $db: $db,
            $table: $db.marketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MarketPurchasesTableOrderingComposer
    extends Composer<_$AppDatabase, $MarketPurchasesTable> {
  $$MarketPurchasesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$TransactionsTableOrderingComposer get financeTransactionId {
    final $$TransactionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.financeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableOrderingComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarketPurchasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarketPurchasesTable> {
  $$MarketPurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  $$TransactionsTableAnnotationComposer get financeTransactionId {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.financeTransactionId,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> marketItemsRefs<T extends Object>(
    Expression<T> Function($$MarketItemsTableAnnotationComposer a) f,
  ) {
    final $$MarketItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketItems,
      getReferencedColumn: (t) => t.purchaseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.marketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MarketPurchasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarketPurchasesTable,
          MarketPurchase,
          $$MarketPurchasesTableFilterComposer,
          $$MarketPurchasesTableOrderingComposer,
          $$MarketPurchasesTableAnnotationComposer,
          $$MarketPurchasesTableCreateCompanionBuilder,
          $$MarketPurchasesTableUpdateCompanionBuilder,
          (MarketPurchase, $$MarketPurchasesTableReferences),
          MarketPurchase,
          PrefetchHooks Function({
            bool financeTransactionId,
            bool marketItemsRefs,
          })
        > {
  $$MarketPurchasesTableTableManager(
    _$AppDatabase db,
    $MarketPurchasesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarketPurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarketPurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarketPurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> purchasedAt = const Value.absent(),
                Value<int> totalCents = const Value.absent(),
                Value<int?> financeTransactionId = const Value.absent(),
              }) => MarketPurchasesCompanion(
                id: id,
                purchasedAt: purchasedAt,
                totalCents: totalCents,
                financeTransactionId: financeTransactionId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime purchasedAt,
                required int totalCents,
                Value<int?> financeTransactionId = const Value.absent(),
              }) => MarketPurchasesCompanion.insert(
                id: id,
                purchasedAt: purchasedAt,
                totalCents: totalCents,
                financeTransactionId: financeTransactionId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MarketPurchasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({financeTransactionId = false, marketItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (marketItemsRefs) db.marketItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (financeTransactionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.financeTransactionId,
                                    referencedTable:
                                        $$MarketPurchasesTableReferences
                                            ._financeTransactionIdTable(db),
                                    referencedColumn:
                                        $$MarketPurchasesTableReferences
                                            ._financeTransactionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (marketItemsRefs)
                        await $_getPrefetchedData<
                          MarketPurchase,
                          $MarketPurchasesTable,
                          MarketItem
                        >(
                          currentTable: table,
                          referencedTable: $$MarketPurchasesTableReferences
                              ._marketItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MarketPurchasesTableReferences(
                                db,
                                table,
                                p0,
                              ).marketItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.purchaseId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MarketPurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarketPurchasesTable,
      MarketPurchase,
      $$MarketPurchasesTableFilterComposer,
      $$MarketPurchasesTableOrderingComposer,
      $$MarketPurchasesTableAnnotationComposer,
      $$MarketPurchasesTableCreateCompanionBuilder,
      $$MarketPurchasesTableUpdateCompanionBuilder,
      (MarketPurchase, $$MarketPurchasesTableReferences),
      MarketPurchase,
      PrefetchHooks Function({bool financeTransactionId, bool marketItemsRefs})
    >;
typedef $$MarketListsTableCreateCompanionBuilder =
    MarketListsCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> usableOnFree,
    });
typedef $$MarketListsTableUpdateCompanionBuilder =
    MarketListsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> usableOnFree,
    });

final class $$MarketListsTableReferences
    extends BaseReferences<_$AppDatabase, $MarketListsTable, MarketList> {
  $$MarketListsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MarketItemsTable, List<MarketItem>>
  _marketItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.marketItems,
    aliasName: 'market_lists__id__market_items__list_id',
  );

  $$MarketItemsTableProcessedTableManager get marketItemsRefs {
    final manager = $$MarketItemsTableTableManager(
      $_db,
      $_db.marketItems,
    ).filter((f) => f.listId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_marketItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MarketListsTableFilterComposer
    extends Composer<_$AppDatabase, $MarketListsTable> {
  $$MarketListsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usableOnFree => $composableBuilder(
    column: $table.usableOnFree,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> marketItemsRefs(
    Expression<bool> Function($$MarketItemsTableFilterComposer f) f,
  ) {
    final $$MarketItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketItemsTableFilterComposer(
            $db: $db,
            $table: $db.marketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MarketListsTableOrderingComposer
    extends Composer<_$AppDatabase, $MarketListsTable> {
  $$MarketListsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usableOnFree => $composableBuilder(
    column: $table.usableOnFree,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarketListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarketListsTable> {
  $$MarketListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get usableOnFree => $composableBuilder(
    column: $table.usableOnFree,
    builder: (column) => column,
  );

  Expression<T> marketItemsRefs<T extends Object>(
    Expression<T> Function($$MarketItemsTableAnnotationComposer a) f,
  ) {
    final $$MarketItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marketItems,
      getReferencedColumn: (t) => t.listId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.marketItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MarketListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarketListsTable,
          MarketList,
          $$MarketListsTableFilterComposer,
          $$MarketListsTableOrderingComposer,
          $$MarketListsTableAnnotationComposer,
          $$MarketListsTableCreateCompanionBuilder,
          $$MarketListsTableUpdateCompanionBuilder,
          (MarketList, $$MarketListsTableReferences),
          MarketList,
          PrefetchHooks Function({bool marketItemsRefs})
        > {
  $$MarketListsTableTableManager(_$AppDatabase db, $MarketListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarketListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarketListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarketListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> usableOnFree = const Value.absent(),
              }) => MarketListsCompanion(
                id: id,
                name: name,
                usableOnFree: usableOnFree,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> usableOnFree = const Value.absent(),
              }) => MarketListsCompanion.insert(
                id: id,
                name: name,
                usableOnFree: usableOnFree,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MarketListsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({marketItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (marketItemsRefs) db.marketItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (marketItemsRefs)
                    await $_getPrefetchedData<
                      MarketList,
                      $MarketListsTable,
                      MarketItem
                    >(
                      currentTable: table,
                      referencedTable: $$MarketListsTableReferences
                          ._marketItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MarketListsTableReferences(
                            db,
                            table,
                            p0,
                          ).marketItemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.listId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MarketListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarketListsTable,
      MarketList,
      $$MarketListsTableFilterComposer,
      $$MarketListsTableOrderingComposer,
      $$MarketListsTableAnnotationComposer,
      $$MarketListsTableCreateCompanionBuilder,
      $$MarketListsTableUpdateCompanionBuilder,
      (MarketList, $$MarketListsTableReferences),
      MarketList,
      PrefetchHooks Function({bool marketItemsRefs})
    >;
typedef $$MarketItemsTableCreateCompanionBuilder =
    MarketItemsCompanion Function({
      Value<int> id,
      required String name,
      required int quantity,
      Value<bool> checked,
      Value<int?> listId,
      Value<int> position,
      Value<int?> unitPriceCents,
      Value<int?> purchaseId,
    });
typedef $$MarketItemsTableUpdateCompanionBuilder =
    MarketItemsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> quantity,
      Value<bool> checked,
      Value<int?> listId,
      Value<int> position,
      Value<int?> unitPriceCents,
      Value<int?> purchaseId,
    });

final class $$MarketItemsTableReferences
    extends BaseReferences<_$AppDatabase, $MarketItemsTable, MarketItem> {
  $$MarketItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MarketListsTable _listIdTable(_$AppDatabase db) =>
      db.marketLists.createAlias('market_items__list_id__market_lists__id');

  $$MarketListsTableProcessedTableManager? get listId {
    final $_column = $_itemColumn<int>('list_id');
    if ($_column == null) return null;
    final manager = $$MarketListsTableTableManager(
      $_db,
      $_db.marketLists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_listIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MarketPurchasesTable _purchaseIdTable(_$AppDatabase db) => db
      .marketPurchases
      .createAlias('market_items__purchase_id__market_purchases__id');

  $$MarketPurchasesTableProcessedTableManager? get purchaseId {
    final $_column = $_itemColumn<int>('purchase_id');
    if ($_column == null) return null;
    final manager = $$MarketPurchasesTableTableManager(
      $_db,
      $_db.marketPurchases,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_purchaseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MarketItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MarketItemsTable> {
  $$MarketItemsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  $$MarketListsTableFilterComposer get listId {
    final $$MarketListsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.marketLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketListsTableFilterComposer(
            $db: $db,
            $table: $db.marketLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MarketPurchasesTableFilterComposer get purchaseId {
    final $$MarketPurchasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.marketPurchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketPurchasesTableFilterComposer(
            $db: $db,
            $table: $db.marketPurchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarketItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MarketItemsTable> {
  $$MarketItemsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get checked => $composableBuilder(
    column: $table.checked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$MarketListsTableOrderingComposer get listId {
    final $$MarketListsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.marketLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketListsTableOrderingComposer(
            $db: $db,
            $table: $db.marketLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MarketPurchasesTableOrderingComposer get purchaseId {
    final $$MarketPurchasesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.marketPurchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketPurchasesTableOrderingComposer(
            $db: $db,
            $table: $db.marketPurchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarketItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarketItemsTable> {
  $$MarketItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<bool> get checked =>
      $composableBuilder(column: $table.checked, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );

  $$MarketListsTableAnnotationComposer get listId {
    final $$MarketListsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.listId,
      referencedTable: $db.marketLists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketListsTableAnnotationComposer(
            $db: $db,
            $table: $db.marketLists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MarketPurchasesTableAnnotationComposer get purchaseId {
    final $$MarketPurchasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.purchaseId,
      referencedTable: $db.marketPurchases,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarketPurchasesTableAnnotationComposer(
            $db: $db,
            $table: $db.marketPurchases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarketItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarketItemsTable,
          MarketItem,
          $$MarketItemsTableFilterComposer,
          $$MarketItemsTableOrderingComposer,
          $$MarketItemsTableAnnotationComposer,
          $$MarketItemsTableCreateCompanionBuilder,
          $$MarketItemsTableUpdateCompanionBuilder,
          (MarketItem, $$MarketItemsTableReferences),
          MarketItem,
          PrefetchHooks Function({bool listId, bool purchaseId})
        > {
  $$MarketItemsTableTableManager(_$AppDatabase db, $MarketItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarketItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarketItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarketItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<bool> checked = const Value.absent(),
                Value<int?> listId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
              }) => MarketItemsCompanion(
                id: id,
                name: name,
                quantity: quantity,
                checked: checked,
                listId: listId,
                position: position,
                unitPriceCents: unitPriceCents,
                purchaseId: purchaseId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int quantity,
                Value<bool> checked = const Value.absent(),
                Value<int?> listId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
              }) => MarketItemsCompanion.insert(
                id: id,
                name: name,
                quantity: quantity,
                checked: checked,
                listId: listId,
                position: position,
                unitPriceCents: unitPriceCents,
                purchaseId: purchaseId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MarketItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({listId = false, purchaseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (listId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.listId,
                                referencedTable: $$MarketItemsTableReferences
                                    ._listIdTable(db),
                                referencedColumn: $$MarketItemsTableReferences
                                    ._listIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (purchaseId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.purchaseId,
                                referencedTable: $$MarketItemsTableReferences
                                    ._purchaseIdTable(db),
                                referencedColumn: $$MarketItemsTableReferences
                                    ._purchaseIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MarketItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarketItemsTable,
      MarketItem,
      $$MarketItemsTableFilterComposer,
      $$MarketItemsTableOrderingComposer,
      $$MarketItemsTableAnnotationComposer,
      $$MarketItemsTableCreateCompanionBuilder,
      $$MarketItemsTableUpdateCompanionBuilder,
      (MarketItem, $$MarketItemsTableReferences),
      MarketItem,
      PrefetchHooks Function({bool listId, bool purchaseId})
    >;
typedef $$StudyReviewEventsTableCreateCompanionBuilder =
    StudyReviewEventsCompanion Function({
      required String cardId,
      required int reviewedAt,
      Value<int> rowid,
    });
typedef $$StudyReviewEventsTableUpdateCompanionBuilder =
    StudyReviewEventsCompanion Function({
      Value<String> cardId,
      Value<int> reviewedAt,
      Value<int> rowid,
    });

final class $$StudyReviewEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StudyReviewEventsTable,
          StudyReviewEvent
        > {
  $$StudyReviewEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FlashcardsTable _cardIdTable(_$AppDatabase db) =>
      db.flashcards.createAlias('study_review_events__card_id__flashcards__id');

  $$FlashcardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<String>('card_id')!;

    final manager = $$FlashcardsTableTableManager(
      $_db,
      $_db.flashcards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudyReviewEventsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyReviewEventsTable> {
  $$StudyReviewEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FlashcardsTableFilterComposer get cardId {
    final $$FlashcardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableFilterComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyReviewEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyReviewEventsTable> {
  $$StudyReviewEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FlashcardsTableOrderingComposer get cardId {
    final $$FlashcardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableOrderingComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyReviewEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyReviewEventsTable> {
  $$StudyReviewEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  $$FlashcardsTableAnnotationComposer get cardId {
    final $$FlashcardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.flashcards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudyReviewEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyReviewEventsTable,
          StudyReviewEvent,
          $$StudyReviewEventsTableFilterComposer,
          $$StudyReviewEventsTableOrderingComposer,
          $$StudyReviewEventsTableAnnotationComposer,
          $$StudyReviewEventsTableCreateCompanionBuilder,
          $$StudyReviewEventsTableUpdateCompanionBuilder,
          (StudyReviewEvent, $$StudyReviewEventsTableReferences),
          StudyReviewEvent,
          PrefetchHooks Function({bool cardId})
        > {
  $$StudyReviewEventsTableTableManager(
    _$AppDatabase db,
    $StudyReviewEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyReviewEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyReviewEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyReviewEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<int> reviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudyReviewEventsCompanion(
                cardId: cardId,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required int reviewedAt,
                Value<int> rowid = const Value.absent(),
              }) => StudyReviewEventsCompanion.insert(
                cardId: cardId,
                reviewedAt: reviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StudyReviewEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cardId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cardId,
                                referencedTable:
                                    $$StudyReviewEventsTableReferences
                                        ._cardIdTable(db),
                                referencedColumn:
                                    $$StudyReviewEventsTableReferences
                                        ._cardIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudyReviewEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyReviewEventsTable,
      StudyReviewEvent,
      $$StudyReviewEventsTableFilterComposer,
      $$StudyReviewEventsTableOrderingComposer,
      $$StudyReviewEventsTableAnnotationComposer,
      $$StudyReviewEventsTableCreateCompanionBuilder,
      $$StudyReviewEventsTableUpdateCompanionBuilder,
      (StudyReviewEvent, $$StudyReviewEventsTableReferences),
      StudyReviewEvent,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$HealthSymptomsTableCreateCompanionBuilder =
    HealthSymptomsCompanion Function({
      required String day,
      required String symptoms,
      Value<int> rowid,
    });
typedef $$HealthSymptomsTableUpdateCompanionBuilder =
    HealthSymptomsCompanion Function({
      Value<String> day,
      Value<String> symptoms,
      Value<int> rowid,
    });

final class $$HealthSymptomsTableReferences
    extends BaseReferences<_$AppDatabase, $HealthSymptomsTable, HealthSymptom> {
  $$HealthSymptomsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HealthEntriesTable _dayTable(_$AppDatabase db) => db.healthEntries
      .createAlias('health_symptoms__day__health_entries__doc_id');

  $$HealthEntriesTableProcessedTableManager get day {
    final $_column = $_itemColumn<String>('day')!;

    final manager = $$HealthEntriesTableTableManager(
      $_db,
      $_db.healthEntries,
    ).filter((f) => f.docId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dayTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HealthSymptomsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthSymptomsTable> {
  $$HealthSymptomsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get symptoms => $composableBuilder(
    column: $table.symptoms,
    builder: (column) => ColumnFilters(column),
  );

  $$HealthEntriesTableFilterComposer get day {
    final $$HealthEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.healthEntries,
      getReferencedColumn: (t) => t.docId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthEntriesTableFilterComposer(
            $db: $db,
            $table: $db.healthEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthSymptomsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthSymptomsTable> {
  $$HealthSymptomsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get symptoms => $composableBuilder(
    column: $table.symptoms,
    builder: (column) => ColumnOrderings(column),
  );

  $$HealthEntriesTableOrderingComposer get day {
    final $$HealthEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.healthEntries,
      getReferencedColumn: (t) => t.docId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.healthEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthSymptomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthSymptomsTable> {
  $$HealthSymptomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get symptoms =>
      $composableBuilder(column: $table.symptoms, builder: (column) => column);

  $$HealthEntriesTableAnnotationComposer get day {
    final $$HealthEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.day,
      referencedTable: $db.healthEntries,
      getReferencedColumn: (t) => t.docId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HealthEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.healthEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HealthSymptomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthSymptomsTable,
          HealthSymptom,
          $$HealthSymptomsTableFilterComposer,
          $$HealthSymptomsTableOrderingComposer,
          $$HealthSymptomsTableAnnotationComposer,
          $$HealthSymptomsTableCreateCompanionBuilder,
          $$HealthSymptomsTableUpdateCompanionBuilder,
          (HealthSymptom, $$HealthSymptomsTableReferences),
          HealthSymptom,
          PrefetchHooks Function({bool day})
        > {
  $$HealthSymptomsTableTableManager(
    _$AppDatabase db,
    $HealthSymptomsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthSymptomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthSymptomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthSymptomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> symptoms = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthSymptomsCompanion(
                day: day,
                symptoms: symptoms,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String symptoms,
                Value<int> rowid = const Value.absent(),
              }) => HealthSymptomsCompanion.insert(
                day: day,
                symptoms: symptoms,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HealthSymptomsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({day = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (day) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.day,
                                referencedTable: $$HealthSymptomsTableReferences
                                    ._dayTable(db),
                                referencedColumn:
                                    $$HealthSymptomsTableReferences
                                        ._dayTable(db)
                                        .docId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HealthSymptomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthSymptomsTable,
      HealthSymptom,
      $$HealthSymptomsTableFilterComposer,
      $$HealthSymptomsTableOrderingComposer,
      $$HealthSymptomsTableAnnotationComposer,
      $$HealthSymptomsTableCreateCompanionBuilder,
      $$HealthSymptomsTableUpdateCompanionBuilder,
      (HealthSymptom, $$HealthSymptomsTableReferences),
      HealthSymptom,
      PrefetchHooks Function({bool day})
    >;
typedef $$CycleConfigurationsTableCreateCompanionBuilder =
    CycleConfigurationsCompanion Function({
      Value<int> id,
      required bool enabled,
      Value<bool> protected,
      required int usualCycleDays,
      required int usualPeriodDays,
      Value<bool> contraceptive,
    });
typedef $$CycleConfigurationsTableUpdateCompanionBuilder =
    CycleConfigurationsCompanion Function({
      Value<int> id,
      Value<bool> enabled,
      Value<bool> protected,
      Value<int> usualCycleDays,
      Value<int> usualPeriodDays,
      Value<bool> contraceptive,
    });

class $$CycleConfigurationsTableFilterComposer
    extends Composer<_$AppDatabase, $CycleConfigurationsTable> {
  $$CycleConfigurationsTableFilterComposer({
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

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get protected => $composableBuilder(
    column: $table.protected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualCycleDays => $composableBuilder(
    column: $table.usualCycleDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualPeriodDays => $composableBuilder(
    column: $table.usualPeriodDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get contraceptive => $composableBuilder(
    column: $table.contraceptive,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CycleConfigurationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CycleConfigurationsTable> {
  $$CycleConfigurationsTableOrderingComposer({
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

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get protected => $composableBuilder(
    column: $table.protected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualCycleDays => $composableBuilder(
    column: $table.usualCycleDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualPeriodDays => $composableBuilder(
    column: $table.usualPeriodDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get contraceptive => $composableBuilder(
    column: $table.contraceptive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleConfigurationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CycleConfigurationsTable> {
  $$CycleConfigurationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get protected =>
      $composableBuilder(column: $table.protected, builder: (column) => column);

  GeneratedColumn<int> get usualCycleDays => $composableBuilder(
    column: $table.usualCycleDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usualPeriodDays => $composableBuilder(
    column: $table.usualPeriodDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get contraceptive => $composableBuilder(
    column: $table.contraceptive,
    builder: (column) => column,
  );
}

class $$CycleConfigurationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CycleConfigurationsTable,
          CycleConfiguration,
          $$CycleConfigurationsTableFilterComposer,
          $$CycleConfigurationsTableOrderingComposer,
          $$CycleConfigurationsTableAnnotationComposer,
          $$CycleConfigurationsTableCreateCompanionBuilder,
          $$CycleConfigurationsTableUpdateCompanionBuilder,
          (
            CycleConfiguration,
            BaseReferences<
              _$AppDatabase,
              $CycleConfigurationsTable,
              CycleConfiguration
            >,
          ),
          CycleConfiguration,
          PrefetchHooks Function()
        > {
  $$CycleConfigurationsTableTableManager(
    _$AppDatabase db,
    $CycleConfigurationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleConfigurationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleConfigurationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CycleConfigurationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> protected = const Value.absent(),
                Value<int> usualCycleDays = const Value.absent(),
                Value<int> usualPeriodDays = const Value.absent(),
                Value<bool> contraceptive = const Value.absent(),
              }) => CycleConfigurationsCompanion(
                id: id,
                enabled: enabled,
                protected: protected,
                usualCycleDays: usualCycleDays,
                usualPeriodDays: usualPeriodDays,
                contraceptive: contraceptive,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool enabled,
                Value<bool> protected = const Value.absent(),
                required int usualCycleDays,
                required int usualPeriodDays,
                Value<bool> contraceptive = const Value.absent(),
              }) => CycleConfigurationsCompanion.insert(
                id: id,
                enabled: enabled,
                protected: protected,
                usualCycleDays: usualCycleDays,
                usualPeriodDays: usualPeriodDays,
                contraceptive: contraceptive,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CycleConfigurationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CycleConfigurationsTable,
      CycleConfiguration,
      $$CycleConfigurationsTableFilterComposer,
      $$CycleConfigurationsTableOrderingComposer,
      $$CycleConfigurationsTableAnnotationComposer,
      $$CycleConfigurationsTableCreateCompanionBuilder,
      $$CycleConfigurationsTableUpdateCompanionBuilder,
      (
        CycleConfiguration,
        BaseReferences<
          _$AppDatabase,
          $CycleConfigurationsTable,
          CycleConfiguration
        >,
      ),
      CycleConfiguration,
      PrefetchHooks Function()
    >;
typedef $$CyclePeriodsTableCreateCompanionBuilder =
    CyclePeriodsCompanion Function({
      required String startDay,
      Value<String?> endDay,
      Value<int> rowid,
    });
typedef $$CyclePeriodsTableUpdateCompanionBuilder =
    CyclePeriodsCompanion Function({
      Value<String> startDay,
      Value<String?> endDay,
      Value<int> rowid,
    });

class $$CyclePeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $CyclePeriodsTable> {
  $$CyclePeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CyclePeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $CyclePeriodsTable> {
  $$CyclePeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CyclePeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CyclePeriodsTable> {
  $$CyclePeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<String> get endDay =>
      $composableBuilder(column: $table.endDay, builder: (column) => column);
}

class $$CyclePeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CyclePeriodsTable,
          CyclePeriod,
          $$CyclePeriodsTableFilterComposer,
          $$CyclePeriodsTableOrderingComposer,
          $$CyclePeriodsTableAnnotationComposer,
          $$CyclePeriodsTableCreateCompanionBuilder,
          $$CyclePeriodsTableUpdateCompanionBuilder,
          (
            CyclePeriod,
            BaseReferences<_$AppDatabase, $CyclePeriodsTable, CyclePeriod>,
          ),
          CyclePeriod,
          PrefetchHooks Function()
        > {
  $$CyclePeriodsTableTableManager(_$AppDatabase db, $CyclePeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CyclePeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CyclePeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CyclePeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> startDay = const Value.absent(),
                Value<String?> endDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclePeriodsCompanion(
                startDay: startDay,
                endDay: endDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String startDay,
                Value<String?> endDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclePeriodsCompanion.insert(
                startDay: startDay,
                endDay: endDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CyclePeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CyclePeriodsTable,
      CyclePeriod,
      $$CyclePeriodsTableFilterComposer,
      $$CyclePeriodsTableOrderingComposer,
      $$CyclePeriodsTableAnnotationComposer,
      $$CyclePeriodsTableCreateCompanionBuilder,
      $$CyclePeriodsTableUpdateCompanionBuilder,
      (
        CyclePeriod,
        BaseReferences<_$AppDatabase, $CyclePeriodsTable, CyclePeriod>,
      ),
      CyclePeriod,
      PrefetchHooks Function()
    >;
typedef $$CycleDailyRecordsTableCreateCompanionBuilder =
    CycleDailyRecordsCompanion Function({
      required String day,
      Value<String?> flow,
      Value<String?> symptoms,
      Value<String?> mood,
      Value<bool> contraceptiveTaken,
      Value<int> rowid,
    });
typedef $$CycleDailyRecordsTableUpdateCompanionBuilder =
    CycleDailyRecordsCompanion Function({
      Value<String> day,
      Value<String?> flow,
      Value<String?> symptoms,
      Value<String?> mood,
      Value<bool> contraceptiveTaken,
      Value<int> rowid,
    });

class $$CycleDailyRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CycleDailyRecordsTable> {
  $$CycleDailyRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptoms => $composableBuilder(
    column: $table.symptoms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get contraceptiveTaken => $composableBuilder(
    column: $table.contraceptiveTaken,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CycleDailyRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CycleDailyRecordsTable> {
  $$CycleDailyRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flow => $composableBuilder(
    column: $table.flow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptoms => $composableBuilder(
    column: $table.symptoms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get contraceptiveTaken => $composableBuilder(
    column: $table.contraceptiveTaken,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleDailyRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CycleDailyRecordsTable> {
  $$CycleDailyRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get flow =>
      $composableBuilder(column: $table.flow, builder: (column) => column);

  GeneratedColumn<String> get symptoms =>
      $composableBuilder(column: $table.symptoms, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<bool> get contraceptiveTaken => $composableBuilder(
    column: $table.contraceptiveTaken,
    builder: (column) => column,
  );
}

class $$CycleDailyRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CycleDailyRecordsTable,
          CycleDailyRecord,
          $$CycleDailyRecordsTableFilterComposer,
          $$CycleDailyRecordsTableOrderingComposer,
          $$CycleDailyRecordsTableAnnotationComposer,
          $$CycleDailyRecordsTableCreateCompanionBuilder,
          $$CycleDailyRecordsTableUpdateCompanionBuilder,
          (
            CycleDailyRecord,
            BaseReferences<
              _$AppDatabase,
              $CycleDailyRecordsTable,
              CycleDailyRecord
            >,
          ),
          CycleDailyRecord,
          PrefetchHooks Function()
        > {
  $$CycleDailyRecordsTableTableManager(
    _$AppDatabase db,
    $CycleDailyRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleDailyRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleDailyRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleDailyRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String?> flow = const Value.absent(),
                Value<String?> symptoms = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<bool> contraceptiveTaken = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleDailyRecordsCompanion(
                day: day,
                flow: flow,
                symptoms: symptoms,
                mood: mood,
                contraceptiveTaken: contraceptiveTaken,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                Value<String?> flow = const Value.absent(),
                Value<String?> symptoms = const Value.absent(),
                Value<String?> mood = const Value.absent(),
                Value<bool> contraceptiveTaken = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleDailyRecordsCompanion.insert(
                day: day,
                flow: flow,
                symptoms: symptoms,
                mood: mood,
                contraceptiveTaken: contraceptiveTaken,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CycleDailyRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CycleDailyRecordsTable,
      CycleDailyRecord,
      $$CycleDailyRecordsTableFilterComposer,
      $$CycleDailyRecordsTableOrderingComposer,
      $$CycleDailyRecordsTableAnnotationComposer,
      $$CycleDailyRecordsTableCreateCompanionBuilder,
      $$CycleDailyRecordsTableUpdateCompanionBuilder,
      (
        CycleDailyRecord,
        BaseReferences<
          _$AppDatabase,
          $CycleDailyRecordsTable,
          CycleDailyRecord
        >,
      ),
      CycleDailyRecord,
      PrefetchHooks Function()
    >;
typedef $$CycleReminderEntriesTableCreateCompanionBuilder =
    CycleReminderEntriesCompanion Function({
      required String purpose,
      required String opaqueId,
      required int minute,
      required String message,
      Value<int> rowid,
    });
typedef $$CycleReminderEntriesTableUpdateCompanionBuilder =
    CycleReminderEntriesCompanion Function({
      Value<String> purpose,
      Value<String> opaqueId,
      Value<int> minute,
      Value<String> message,
      Value<int> rowid,
    });

class $$CycleReminderEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CycleReminderEntriesTable> {
  $$CycleReminderEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opaqueId => $composableBuilder(
    column: $table.opaqueId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CycleReminderEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CycleReminderEntriesTable> {
  $$CycleReminderEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opaqueId => $composableBuilder(
    column: $table.opaqueId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minute => $composableBuilder(
    column: $table.minute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CycleReminderEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CycleReminderEntriesTable> {
  $$CycleReminderEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<String> get opaqueId =>
      $composableBuilder(column: $table.opaqueId, builder: (column) => column);

  GeneratedColumn<int> get minute =>
      $composableBuilder(column: $table.minute, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$CycleReminderEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CycleReminderEntriesTable,
          CycleReminderEntry,
          $$CycleReminderEntriesTableFilterComposer,
          $$CycleReminderEntriesTableOrderingComposer,
          $$CycleReminderEntriesTableAnnotationComposer,
          $$CycleReminderEntriesTableCreateCompanionBuilder,
          $$CycleReminderEntriesTableUpdateCompanionBuilder,
          (
            CycleReminderEntry,
            BaseReferences<
              _$AppDatabase,
              $CycleReminderEntriesTable,
              CycleReminderEntry
            >,
          ),
          CycleReminderEntry,
          PrefetchHooks Function()
        > {
  $$CycleReminderEntriesTableTableManager(
    _$AppDatabase db,
    $CycleReminderEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleReminderEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleReminderEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CycleReminderEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> purpose = const Value.absent(),
                Value<String> opaqueId = const Value.absent(),
                Value<int> minute = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleReminderEntriesCompanion(
                purpose: purpose,
                opaqueId: opaqueId,
                minute: minute,
                message: message,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String purpose,
                required String opaqueId,
                required int minute,
                required String message,
                Value<int> rowid = const Value.absent(),
              }) => CycleReminderEntriesCompanion.insert(
                purpose: purpose,
                opaqueId: opaqueId,
                minute: minute,
                message: message,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CycleReminderEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CycleReminderEntriesTable,
      CycleReminderEntry,
      $$CycleReminderEntriesTableFilterComposer,
      $$CycleReminderEntriesTableOrderingComposer,
      $$CycleReminderEntriesTableAnnotationComposer,
      $$CycleReminderEntriesTableCreateCompanionBuilder,
      $$CycleReminderEntriesTableUpdateCompanionBuilder,
      (
        CycleReminderEntry,
        BaseReferences<
          _$AppDatabase,
          $CycleReminderEntriesTable,
          CycleReminderEntry
        >,
      ),
      CycleReminderEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HealthEntriesTableTableManager get healthEntries =>
      $$HealthEntriesTableTableManager(_db, _db.healthEntries);
  $$MedicationsTableTableManager get medications =>
      $$MedicationsTableTableManager(_db, _db.medications);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$TaskTableTableTableManager get taskTable =>
      $$TaskTableTableTableManager(_db, _db.taskTable);
  $$HabitsTableTableManager get habits =>
      $$HabitsTableTableManager(_db, _db.habits);
  $$StudyStatsTableTableManager get studyStats =>
      $$StudyStatsTableTableManager(_db, _db.studyStats);
  $$SubjectsTableTableManager get subjects =>
      $$SubjectsTableTableManager(_db, _db.subjects);
  $$FlashcardsTableTableManager get flashcards =>
      $$FlashcardsTableTableManager(_db, _db.flashcards);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$FocusLogsTableTableManager get focusLogs =>
      $$FocusLogsTableTableManager(_db, _db.focusLogs);
  $$CheckInTableTableTableManager get checkInTable =>
      $$CheckInTableTableTableManager(_db, _db.checkInTable);
  $$NotificationsTableTableTableManager get notificationsTable =>
      $$NotificationsTableTableTableManager(_db, _db.notificationsTable);
  $$NotificationDismissalsTableTableManager get notificationDismissals =>
      $$NotificationDismissalsTableTableManager(
        _db,
        _db.notificationDismissals,
      );
  $$SyncQueueTableTableTableManager get syncQueueTable =>
      $$SyncQueueTableTableTableManager(_db, _db.syncQueueTable);
  $$WaterV2DailyStatesTableTableManager get waterV2DailyStates =>
      $$WaterV2DailyStatesTableTableManager(_db, _db.waterV2DailyStates);
  $$WaterV2IntentsTableTableManager get waterV2Intents =>
      $$WaterV2IntentsTableTableManager(_db, _db.waterV2Intents);
  $$WaterV2PreferencesTableTableManager get waterV2Preferences =>
      $$WaterV2PreferencesTableTableManager(_db, _db.waterV2Preferences);
  $$MarketPurchasesTableTableManager get marketPurchases =>
      $$MarketPurchasesTableTableManager(_db, _db.marketPurchases);
  $$MarketListsTableTableManager get marketLists =>
      $$MarketListsTableTableManager(_db, _db.marketLists);
  $$MarketItemsTableTableManager get marketItems =>
      $$MarketItemsTableTableManager(_db, _db.marketItems);
  $$StudyReviewEventsTableTableManager get studyReviewEvents =>
      $$StudyReviewEventsTableTableManager(_db, _db.studyReviewEvents);
  $$HealthSymptomsTableTableManager get healthSymptoms =>
      $$HealthSymptomsTableTableManager(_db, _db.healthSymptoms);
  $$CycleConfigurationsTableTableManager get cycleConfigurations =>
      $$CycleConfigurationsTableTableManager(_db, _db.cycleConfigurations);
  $$CyclePeriodsTableTableManager get cyclePeriods =>
      $$CyclePeriodsTableTableManager(_db, _db.cyclePeriods);
  $$CycleDailyRecordsTableTableManager get cycleDailyRecords =>
      $$CycleDailyRecordsTableTableManager(_db, _db.cycleDailyRecords);
  $$CycleReminderEntriesTableTableManager get cycleReminderEntries =>
      $$CycleReminderEntriesTableTableManager(_db, _db.cycleReminderEntries);
}
