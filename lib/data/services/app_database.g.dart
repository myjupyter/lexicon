// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WordsTable extends Words with TableInfo<$WordsTable, WordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enteredWordMeta = const VerificationMeta(
    'enteredWord',
  );
  @override
  late final GeneratedColumn<String> enteredWord = GeneratedColumn<String>(
    'entered_word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lemmaMeta = const VerificationMeta('lemma');
  @override
  late final GeneratedColumn<String> lemma = GeneratedColumn<String>(
    'lemma',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lemmaKeyMeta = const VerificationMeta(
    'lemmaKey',
  );
  @override
  late final GeneratedColumn<String> lemmaKey = GeneratedColumn<String>(
    'lemma_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _transcriptionMeta = const VerificationMeta(
    'transcription',
  );
  @override
  late final GeneratedColumn<String> transcription = GeneratedColumn<String>(
    'transcription',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studiedLangMeta = const VerificationMeta(
    'studiedLang',
  );
  @override
  late final GeneratedColumn<String> studiedLang = GeneratedColumn<String>(
    'studied_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeLangMeta = const VerificationMeta(
    'nativeLang',
  );
  @override
  late final GeneratedColumn<String> nativeLang = GeneratedColumn<String>(
    'native_lang',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sensesJsonMeta = const VerificationMeta(
    'sensesJson',
  );
  @override
  late final GeneratedColumn<String> sensesJson = GeneratedColumn<String>(
    'senses_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    enteredWord,
    lemma,
    lemmaKey,
    transcription,
    studiedLang,
    nativeLang,
    sensesJson,
    modelId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entered_word')) {
      context.handle(
        _enteredWordMeta,
        enteredWord.isAcceptableOrUnknown(
          data['entered_word']!,
          _enteredWordMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_enteredWordMeta);
    }
    if (data.containsKey('lemma')) {
      context.handle(
        _lemmaMeta,
        lemma.isAcceptableOrUnknown(data['lemma']!, _lemmaMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaMeta);
    }
    if (data.containsKey('lemma_key')) {
      context.handle(
        _lemmaKeyMeta,
        lemmaKey.isAcceptableOrUnknown(data['lemma_key']!, _lemmaKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_lemmaKeyMeta);
    }
    if (data.containsKey('transcription')) {
      context.handle(
        _transcriptionMeta,
        transcription.isAcceptableOrUnknown(
          data['transcription']!,
          _transcriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transcriptionMeta);
    }
    if (data.containsKey('studied_lang')) {
      context.handle(
        _studiedLangMeta,
        studiedLang.isAcceptableOrUnknown(
          data['studied_lang']!,
          _studiedLangMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studiedLangMeta);
    }
    if (data.containsKey('native_lang')) {
      context.handle(
        _nativeLangMeta,
        nativeLang.isAcceptableOrUnknown(data['native_lang']!, _nativeLangMeta),
      );
    } else if (isInserting) {
      context.missing(_nativeLangMeta);
    }
    if (data.containsKey('senses_json')) {
      context.handle(
        _sensesJsonMeta,
        sensesJson.isAcceptableOrUnknown(data['senses_json']!, _sensesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sensesJsonMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      enteredWord: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entered_word'],
      )!,
      lemma: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma'],
      )!,
      lemmaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma_key'],
      )!,
      transcription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcription'],
      )!,
      studiedLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}studied_lang'],
      )!,
      nativeLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_lang'],
      )!,
      sensesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senses_json'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WordsTable createAlias(String alias) {
    return $WordsTable(attachedDatabase, alias);
  }
}

class WordRow extends DataClass implements Insertable<WordRow> {
  final String id;
  final String enteredWord;
  final String lemma;
  final String lemmaKey;
  final String transcription;
  final String studiedLang;
  final String nativeLang;
  final String sensesJson;
  final String modelId;
  final int createdAt;
  const WordRow({
    required this.id,
    required this.enteredWord,
    required this.lemma,
    required this.lemmaKey,
    required this.transcription,
    required this.studiedLang,
    required this.nativeLang,
    required this.sensesJson,
    required this.modelId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entered_word'] = Variable<String>(enteredWord);
    map['lemma'] = Variable<String>(lemma);
    map['lemma_key'] = Variable<String>(lemmaKey);
    map['transcription'] = Variable<String>(transcription);
    map['studied_lang'] = Variable<String>(studiedLang);
    map['native_lang'] = Variable<String>(nativeLang);
    map['senses_json'] = Variable<String>(sensesJson);
    map['model_id'] = Variable<String>(modelId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      enteredWord: Value(enteredWord),
      lemma: Value(lemma),
      lemmaKey: Value(lemmaKey),
      transcription: Value(transcription),
      studiedLang: Value(studiedLang),
      nativeLang: Value(nativeLang),
      sensesJson: Value(sensesJson),
      modelId: Value(modelId),
      createdAt: Value(createdAt),
    );
  }

  factory WordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordRow(
      id: serializer.fromJson<String>(json['id']),
      enteredWord: serializer.fromJson<String>(json['enteredWord']),
      lemma: serializer.fromJson<String>(json['lemma']),
      lemmaKey: serializer.fromJson<String>(json['lemmaKey']),
      transcription: serializer.fromJson<String>(json['transcription']),
      studiedLang: serializer.fromJson<String>(json['studiedLang']),
      nativeLang: serializer.fromJson<String>(json['nativeLang']),
      sensesJson: serializer.fromJson<String>(json['sensesJson']),
      modelId: serializer.fromJson<String>(json['modelId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'enteredWord': serializer.toJson<String>(enteredWord),
      'lemma': serializer.toJson<String>(lemma),
      'lemmaKey': serializer.toJson<String>(lemmaKey),
      'transcription': serializer.toJson<String>(transcription),
      'studiedLang': serializer.toJson<String>(studiedLang),
      'nativeLang': serializer.toJson<String>(nativeLang),
      'sensesJson': serializer.toJson<String>(sensesJson),
      'modelId': serializer.toJson<String>(modelId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  WordRow copyWith({
    String? id,
    String? enteredWord,
    String? lemma,
    String? lemmaKey,
    String? transcription,
    String? studiedLang,
    String? nativeLang,
    String? sensesJson,
    String? modelId,
    int? createdAt,
  }) => WordRow(
    id: id ?? this.id,
    enteredWord: enteredWord ?? this.enteredWord,
    lemma: lemma ?? this.lemma,
    lemmaKey: lemmaKey ?? this.lemmaKey,
    transcription: transcription ?? this.transcription,
    studiedLang: studiedLang ?? this.studiedLang,
    nativeLang: nativeLang ?? this.nativeLang,
    sensesJson: sensesJson ?? this.sensesJson,
    modelId: modelId ?? this.modelId,
    createdAt: createdAt ?? this.createdAt,
  );
  WordRow copyWithCompanion(WordsCompanion data) {
    return WordRow(
      id: data.id.present ? data.id.value : this.id,
      enteredWord: data.enteredWord.present
          ? data.enteredWord.value
          : this.enteredWord,
      lemma: data.lemma.present ? data.lemma.value : this.lemma,
      lemmaKey: data.lemmaKey.present ? data.lemmaKey.value : this.lemmaKey,
      transcription: data.transcription.present
          ? data.transcription.value
          : this.transcription,
      studiedLang: data.studiedLang.present
          ? data.studiedLang.value
          : this.studiedLang,
      nativeLang: data.nativeLang.present
          ? data.nativeLang.value
          : this.nativeLang,
      sensesJson: data.sensesJson.present
          ? data.sensesJson.value
          : this.sensesJson,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordRow(')
          ..write('id: $id, ')
          ..write('enteredWord: $enteredWord, ')
          ..write('lemma: $lemma, ')
          ..write('lemmaKey: $lemmaKey, ')
          ..write('transcription: $transcription, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('sensesJson: $sensesJson, ')
          ..write('modelId: $modelId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    enteredWord,
    lemma,
    lemmaKey,
    transcription,
    studiedLang,
    nativeLang,
    sensesJson,
    modelId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordRow &&
          other.id == this.id &&
          other.enteredWord == this.enteredWord &&
          other.lemma == this.lemma &&
          other.lemmaKey == this.lemmaKey &&
          other.transcription == this.transcription &&
          other.studiedLang == this.studiedLang &&
          other.nativeLang == this.nativeLang &&
          other.sensesJson == this.sensesJson &&
          other.modelId == this.modelId &&
          other.createdAt == this.createdAt);
}

class WordsCompanion extends UpdateCompanion<WordRow> {
  final Value<String> id;
  final Value<String> enteredWord;
  final Value<String> lemma;
  final Value<String> lemmaKey;
  final Value<String> transcription;
  final Value<String> studiedLang;
  final Value<String> nativeLang;
  final Value<String> sensesJson;
  final Value<String> modelId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.enteredWord = const Value.absent(),
    this.lemma = const Value.absent(),
    this.lemmaKey = const Value.absent(),
    this.transcription = const Value.absent(),
    this.studiedLang = const Value.absent(),
    this.nativeLang = const Value.absent(),
    this.sensesJson = const Value.absent(),
    this.modelId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String enteredWord,
    required String lemma,
    required String lemmaKey,
    required String transcription,
    required String studiedLang,
    required String nativeLang,
    required String sensesJson,
    required String modelId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       enteredWord = Value(enteredWord),
       lemma = Value(lemma),
       lemmaKey = Value(lemmaKey),
       transcription = Value(transcription),
       studiedLang = Value(studiedLang),
       nativeLang = Value(nativeLang),
       sensesJson = Value(sensesJson),
       modelId = Value(modelId),
       createdAt = Value(createdAt);
  static Insertable<WordRow> custom({
    Expression<String>? id,
    Expression<String>? enteredWord,
    Expression<String>? lemma,
    Expression<String>? lemmaKey,
    Expression<String>? transcription,
    Expression<String>? studiedLang,
    Expression<String>? nativeLang,
    Expression<String>? sensesJson,
    Expression<String>? modelId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enteredWord != null) 'entered_word': enteredWord,
      if (lemma != null) 'lemma': lemma,
      if (lemmaKey != null) 'lemma_key': lemmaKey,
      if (transcription != null) 'transcription': transcription,
      if (studiedLang != null) 'studied_lang': studiedLang,
      if (nativeLang != null) 'native_lang': nativeLang,
      if (sensesJson != null) 'senses_json': sensesJson,
      if (modelId != null) 'model_id': modelId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? enteredWord,
    Value<String>? lemma,
    Value<String>? lemmaKey,
    Value<String>? transcription,
    Value<String>? studiedLang,
    Value<String>? nativeLang,
    Value<String>? sensesJson,
    Value<String>? modelId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      enteredWord: enteredWord ?? this.enteredWord,
      lemma: lemma ?? this.lemma,
      lemmaKey: lemmaKey ?? this.lemmaKey,
      transcription: transcription ?? this.transcription,
      studiedLang: studiedLang ?? this.studiedLang,
      nativeLang: nativeLang ?? this.nativeLang,
      sensesJson: sensesJson ?? this.sensesJson,
      modelId: modelId ?? this.modelId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (enteredWord.present) {
      map['entered_word'] = Variable<String>(enteredWord.value);
    }
    if (lemma.present) {
      map['lemma'] = Variable<String>(lemma.value);
    }
    if (lemmaKey.present) {
      map['lemma_key'] = Variable<String>(lemmaKey.value);
    }
    if (transcription.present) {
      map['transcription'] = Variable<String>(transcription.value);
    }
    if (studiedLang.present) {
      map['studied_lang'] = Variable<String>(studiedLang.value);
    }
    if (nativeLang.present) {
      map['native_lang'] = Variable<String>(nativeLang.value);
    }
    if (sensesJson.present) {
      map['senses_json'] = Variable<String>(sensesJson.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsCompanion(')
          ..write('id: $id, ')
          ..write('enteredWord: $enteredWord, ')
          ..write('lemma: $lemma, ')
          ..write('lemmaKey: $lemmaKey, ')
          ..write('transcription: $transcription, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('sensesJson: $sensesJson, ')
          ..write('modelId: $modelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [words];
}

typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String enteredWord,
  required String lemma,
  required String lemmaKey,
  required String transcription,
  required String studiedLang,
  required String nativeLang,
  required String sensesJson,
  required String modelId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> enteredWord,
  Value<String> lemma,
  Value<String> lemmaKey,
  Value<String> transcription,
  Value<String> studiedLang,
  Value<String> nativeLang,
  Value<String> sensesJson,
  Value<String> modelId,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$WordsTableFilterComposer extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableFilterComposer({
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

  ColumnFilters<String> get enteredWord => $composableBuilder(
    column: $table.enteredWord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lemmaKey => $composableBuilder(
    column: $table.lemmaKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcription => $composableBuilder(
    column: $table.transcription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableOrderingComposer({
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

  ColumnOrderings<String> get enteredWord => $composableBuilder(
    column: $table.enteredWord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lemma => $composableBuilder(
    column: $table.lemma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lemmaKey => $composableBuilder(
    column: $table.lemmaKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcription => $composableBuilder(
    column: $table.transcription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsTable> {
  $$WordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get enteredWord => $composableBuilder(
    column: $table.enteredWord,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lemma =>
      $composableBuilder(column: $table.lemma, builder: (column) => column);

  GeneratedColumn<String> get lemmaKey =>
      $composableBuilder(column: $table.lemmaKey, builder: (column) => column);

  GeneratedColumn<String> get transcription => $composableBuilder(
    column: $table.transcription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sensesJson => $composableBuilder(
    column: $table.sensesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsTable,
          WordRow,
          $$WordsTableFilterComposer,
          $$WordsTableOrderingComposer,
          $$WordsTableAnnotationComposer,
          $$WordsTableCreateCompanionBuilder,
          $$WordsTableUpdateCompanionBuilder,
          (WordRow, BaseReferences<_$AppDatabase, $WordsTable, WordRow>),
          WordRow,
          PrefetchHooks Function()
        > {
  $$WordsTableTableManager(_$AppDatabase db, $WordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> enteredWord = const Value.absent(),
                Value<String> lemma = const Value.absent(),
                Value<String> lemmaKey = const Value.absent(),
                Value<String> transcription = const Value.absent(),
                Value<String> studiedLang = const Value.absent(),
                Value<String> nativeLang = const Value.absent(),
                Value<String> sensesJson = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                transcription: transcription,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                sensesJson: sensesJson,
                modelId: modelId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String enteredWord,
                required String lemma,
                required String lemmaKey,
                required String transcription,
                required String studiedLang,
                required String nativeLang,
                required String sensesJson,
                required String modelId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                transcription: transcription,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                sensesJson: sensesJson,
                modelId: modelId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, WordRow>(table),
                  BaseReferences<_$AppDatabase, $WordsTable, WordRow>(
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

typedef $$WordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsTable,
      WordRow,
      $$WordsTableFilterComposer,
      $$WordsTableOrderingComposer,
      $$WordsTableAnnotationComposer,
      $$WordsTableCreateCompanionBuilder,
      $$WordsTableUpdateCompanionBuilder,
      (WordRow, BaseReferences<_$AppDatabase, $WordsTable, WordRow>),
      WordRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
}
