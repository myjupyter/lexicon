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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lemmaKeyMeta = const VerificationMeta(
    'lemmaKey',
  );
  @override
  late final GeneratedColumn<String> lemmaKey = GeneratedColumn<String>(
    'lemma_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enteredKeyMeta = const VerificationMeta(
    'enteredKey',
  );
  @override
  late final GeneratedColumn<String> enteredKey = GeneratedColumn<String>(
    'entered_key',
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
  static const VerificationMeta _groupsJsonMeta = const VerificationMeta(
    'groupsJson',
  );
  @override
  late final GeneratedColumn<String> groupsJson = GeneratedColumn<String>(
    'groups_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variantsJsonMeta = const VerificationMeta(
    'variantsJson',
  );
  @override
  late final GeneratedColumn<String> variantsJson = GeneratedColumn<String>(
    'variants_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    enteredKey,
    studiedLang,
    nativeLang,
    groupsJson,
    variantsJson,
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
    }
    if (data.containsKey('lemma_key')) {
      context.handle(
        _lemmaKeyMeta,
        lemmaKey.isAcceptableOrUnknown(data['lemma_key']!, _lemmaKeyMeta),
      );
    }
    if (data.containsKey('entered_key')) {
      context.handle(
        _enteredKeyMeta,
        enteredKey.isAcceptableOrUnknown(data['entered_key']!, _enteredKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_enteredKeyMeta);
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
    if (data.containsKey('groups_json')) {
      context.handle(
        _groupsJsonMeta,
        groupsJson.isAcceptableOrUnknown(data['groups_json']!, _groupsJsonMeta),
      );
    }
    if (data.containsKey('variants_json')) {
      context.handle(
        _variantsJsonMeta,
        variantsJson.isAcceptableOrUnknown(
          data['variants_json']!,
          _variantsJsonMeta,
        ),
      );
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {studiedLang, lemmaKey},
  ];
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
      ),
      lemmaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma_key'],
      ),
      enteredKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entered_key'],
      )!,
      studiedLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}studied_lang'],
      )!,
      nativeLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_lang'],
      )!,
      groupsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}groups_json'],
      ),
      variantsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variants_json'],
      ),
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
  final String? lemma;
  final String? lemmaKey;
  final String enteredKey;
  final String studiedLang;
  final String nativeLang;
  final String? groupsJson;
  final String? variantsJson;
  final String modelId;
  final int createdAt;
  const WordRow({
    required this.id,
    required this.enteredWord,
    this.lemma,
    this.lemmaKey,
    required this.enteredKey,
    required this.studiedLang,
    required this.nativeLang,
    this.groupsJson,
    this.variantsJson,
    required this.modelId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entered_word'] = Variable<String>(enteredWord);
    if (!nullToAbsent || lemma != null) {
      map['lemma'] = Variable<String>(lemma);
    }
    if (!nullToAbsent || lemmaKey != null) {
      map['lemma_key'] = Variable<String>(lemmaKey);
    }
    map['entered_key'] = Variable<String>(enteredKey);
    map['studied_lang'] = Variable<String>(studiedLang);
    map['native_lang'] = Variable<String>(nativeLang);
    if (!nullToAbsent || groupsJson != null) {
      map['groups_json'] = Variable<String>(groupsJson);
    }
    if (!nullToAbsent || variantsJson != null) {
      map['variants_json'] = Variable<String>(variantsJson);
    }
    map['model_id'] = Variable<String>(modelId);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  WordsCompanion toCompanion(bool nullToAbsent) {
    return WordsCompanion(
      id: Value(id),
      enteredWord: Value(enteredWord),
      lemma: lemma == null && nullToAbsent
          ? const Value.absent()
          : Value(lemma),
      lemmaKey: lemmaKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lemmaKey),
      enteredKey: Value(enteredKey),
      studiedLang: Value(studiedLang),
      nativeLang: Value(nativeLang),
      groupsJson: groupsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(groupsJson),
      variantsJson: variantsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(variantsJson),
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
      lemma: serializer.fromJson<String?>(json['lemma']),
      lemmaKey: serializer.fromJson<String?>(json['lemmaKey']),
      enteredKey: serializer.fromJson<String>(json['enteredKey']),
      studiedLang: serializer.fromJson<String>(json['studiedLang']),
      nativeLang: serializer.fromJson<String>(json['nativeLang']),
      groupsJson: serializer.fromJson<String?>(json['groupsJson']),
      variantsJson: serializer.fromJson<String?>(json['variantsJson']),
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
      'lemma': serializer.toJson<String?>(lemma),
      'lemmaKey': serializer.toJson<String?>(lemmaKey),
      'enteredKey': serializer.toJson<String>(enteredKey),
      'studiedLang': serializer.toJson<String>(studiedLang),
      'nativeLang': serializer.toJson<String>(nativeLang),
      'groupsJson': serializer.toJson<String?>(groupsJson),
      'variantsJson': serializer.toJson<String?>(variantsJson),
      'modelId': serializer.toJson<String>(modelId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  WordRow copyWith({
    String? id,
    String? enteredWord,
    Value<String?> lemma = const Value.absent(),
    Value<String?> lemmaKey = const Value.absent(),
    String? enteredKey,
    String? studiedLang,
    String? nativeLang,
    Value<String?> groupsJson = const Value.absent(),
    Value<String?> variantsJson = const Value.absent(),
    String? modelId,
    int? createdAt,
  }) => WordRow(
    id: id ?? this.id,
    enteredWord: enteredWord ?? this.enteredWord,
    lemma: lemma.present ? lemma.value : this.lemma,
    lemmaKey: lemmaKey.present ? lemmaKey.value : this.lemmaKey,
    enteredKey: enteredKey ?? this.enteredKey,
    studiedLang: studiedLang ?? this.studiedLang,
    nativeLang: nativeLang ?? this.nativeLang,
    groupsJson: groupsJson.present ? groupsJson.value : this.groupsJson,
    variantsJson: variantsJson.present ? variantsJson.value : this.variantsJson,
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
      enteredKey: data.enteredKey.present
          ? data.enteredKey.value
          : this.enteredKey,
      studiedLang: data.studiedLang.present
          ? data.studiedLang.value
          : this.studiedLang,
      nativeLang: data.nativeLang.present
          ? data.nativeLang.value
          : this.nativeLang,
      groupsJson: data.groupsJson.present
          ? data.groupsJson.value
          : this.groupsJson,
      variantsJson: data.variantsJson.present
          ? data.variantsJson.value
          : this.variantsJson,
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
          ..write('enteredKey: $enteredKey, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('groupsJson: $groupsJson, ')
          ..write('variantsJson: $variantsJson, ')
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
    enteredKey,
    studiedLang,
    nativeLang,
    groupsJson,
    variantsJson,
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
          other.enteredKey == this.enteredKey &&
          other.studiedLang == this.studiedLang &&
          other.nativeLang == this.nativeLang &&
          other.groupsJson == this.groupsJson &&
          other.variantsJson == this.variantsJson &&
          other.modelId == this.modelId &&
          other.createdAt == this.createdAt);
}

class WordsCompanion extends UpdateCompanion<WordRow> {
  final Value<String> id;
  final Value<String> enteredWord;
  final Value<String?> lemma;
  final Value<String?> lemmaKey;
  final Value<String> enteredKey;
  final Value<String> studiedLang;
  final Value<String> nativeLang;
  final Value<String?> groupsJson;
  final Value<String?> variantsJson;
  final Value<String> modelId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.enteredWord = const Value.absent(),
    this.lemma = const Value.absent(),
    this.lemmaKey = const Value.absent(),
    this.enteredKey = const Value.absent(),
    this.studiedLang = const Value.absent(),
    this.nativeLang = const Value.absent(),
    this.groupsJson = const Value.absent(),
    this.variantsJson = const Value.absent(),
    this.modelId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String enteredWord,
    this.lemma = const Value.absent(),
    this.lemmaKey = const Value.absent(),
    required String enteredKey,
    required String studiedLang,
    required String nativeLang,
    this.groupsJson = const Value.absent(),
    this.variantsJson = const Value.absent(),
    required String modelId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       enteredWord = Value(enteredWord),
       enteredKey = Value(enteredKey),
       studiedLang = Value(studiedLang),
       nativeLang = Value(nativeLang),
       modelId = Value(modelId),
       createdAt = Value(createdAt);
  static Insertable<WordRow> custom({
    Expression<String>? id,
    Expression<String>? enteredWord,
    Expression<String>? lemma,
    Expression<String>? lemmaKey,
    Expression<String>? enteredKey,
    Expression<String>? studiedLang,
    Expression<String>? nativeLang,
    Expression<String>? groupsJson,
    Expression<String>? variantsJson,
    Expression<String>? modelId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enteredWord != null) 'entered_word': enteredWord,
      if (lemma != null) 'lemma': lemma,
      if (lemmaKey != null) 'lemma_key': lemmaKey,
      if (enteredKey != null) 'entered_key': enteredKey,
      if (studiedLang != null) 'studied_lang': studiedLang,
      if (nativeLang != null) 'native_lang': nativeLang,
      if (groupsJson != null) 'groups_json': groupsJson,
      if (variantsJson != null) 'variants_json': variantsJson,
      if (modelId != null) 'model_id': modelId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsCompanion copyWith({
    Value<String>? id,
    Value<String>? enteredWord,
    Value<String?>? lemma,
    Value<String?>? lemmaKey,
    Value<String>? enteredKey,
    Value<String>? studiedLang,
    Value<String>? nativeLang,
    Value<String?>? groupsJson,
    Value<String?>? variantsJson,
    Value<String>? modelId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      enteredWord: enteredWord ?? this.enteredWord,
      lemma: lemma ?? this.lemma,
      lemmaKey: lemmaKey ?? this.lemmaKey,
      enteredKey: enteredKey ?? this.enteredKey,
      studiedLang: studiedLang ?? this.studiedLang,
      nativeLang: nativeLang ?? this.nativeLang,
      groupsJson: groupsJson ?? this.groupsJson,
      variantsJson: variantsJson ?? this.variantsJson,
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
    if (enteredKey.present) {
      map['entered_key'] = Variable<String>(enteredKey.value);
    }
    if (studiedLang.present) {
      map['studied_lang'] = Variable<String>(studiedLang.value);
    }
    if (nativeLang.present) {
      map['native_lang'] = Variable<String>(nativeLang.value);
    }
    if (groupsJson.present) {
      map['groups_json'] = Variable<String>(groupsJson.value);
    }
    if (variantsJson.present) {
      map['variants_json'] = Variable<String>(variantsJson.value);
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
          ..write('enteredKey: $enteredKey, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('groupsJson: $groupsJson, ')
          ..write('variantsJson: $variantsJson, ')
          ..write('modelId: $modelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PipelineRunsTable extends PipelineRuns
    with TableInfo<$PipelineRunsTable, RunRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PipelineRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectTypeMeta = const VerificationMeta(
    'subjectType',
  );
  @override
  late final GeneratedColumn<String> subjectType = GeneratedColumn<String>(
    'subject_type',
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suggestionMeta = const VerificationMeta(
    'suggestion',
  );
  @override
  late final GeneratedColumn<String> suggestion = GeneratedColumn<String>(
    'suggestion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _laneMeta = const VerificationMeta('lane');
  @override
  late final GeneratedColumn<String> lane = GeneratedColumn<String>(
    'lane',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subjectType,
    subjectId,
    type,
    status,
    errorCode,
    suggestion,
    lane,
    createdAt,
    priority,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pipeline_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject_type')) {
      context.handle(
        _subjectTypeMeta,
        subjectType.isAcceptableOrUnknown(
          data['subject_type']!,
          _subjectTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subjectTypeMeta);
    }
    if (data.containsKey('subject_id')) {
      context.handle(
        _subjectIdMeta,
        subjectId.isAcceptableOrUnknown(data['subject_id']!, _subjectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('suggestion')) {
      context.handle(
        _suggestionMeta,
        suggestion.isAcceptableOrUnknown(data['suggestion']!, _suggestionMeta),
      );
    }
    if (data.containsKey('lane')) {
      context.handle(
        _laneMeta,
        lane.isAcceptableOrUnknown(data['lane']!, _laneMeta),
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
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {subjectType, subjectId, type},
  ];
  @override
  RunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subjectType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_type'],
      )!,
      subjectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      suggestion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggestion'],
      ),
      lane: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lane'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
    );
  }

  @override
  $PipelineRunsTable createAlias(String alias) {
    return $PipelineRunsTable(attachedDatabase, alias);
  }
}

class RunRow extends DataClass implements Insertable<RunRow> {
  final String id;
  final String subjectType;
  final String subjectId;
  final String type;
  final String status;
  final String? errorCode;
  final String? suggestion;
  final String? lane;
  final int createdAt;
  final int priority;
  const RunRow({
    required this.id,
    required this.subjectType,
    required this.subjectId,
    required this.type,
    required this.status,
    this.errorCode,
    this.suggestion,
    this.lane,
    required this.createdAt,
    required this.priority,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject_type'] = Variable<String>(subjectType);
    map['subject_id'] = Variable<String>(subjectId);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || suggestion != null) {
      map['suggestion'] = Variable<String>(suggestion);
    }
    if (!nullToAbsent || lane != null) {
      map['lane'] = Variable<String>(lane);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['priority'] = Variable<int>(priority);
    return map;
  }

  PipelineRunsCompanion toCompanion(bool nullToAbsent) {
    return PipelineRunsCompanion(
      id: Value(id),
      subjectType: Value(subjectType),
      subjectId: Value(subjectId),
      type: Value(type),
      status: Value(status),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      suggestion: suggestion == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestion),
      lane: lane == null && nullToAbsent ? const Value.absent() : Value(lane),
      createdAt: Value(createdAt),
      priority: Value(priority),
    );
  }

  factory RunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunRow(
      id: serializer.fromJson<String>(json['id']),
      subjectType: serializer.fromJson<String>(json['subjectType']),
      subjectId: serializer.fromJson<String>(json['subjectId']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      suggestion: serializer.fromJson<String?>(json['suggestion']),
      lane: serializer.fromJson<String?>(json['lane']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      priority: serializer.fromJson<int>(json['priority']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subjectType': serializer.toJson<String>(subjectType),
      'subjectId': serializer.toJson<String>(subjectId),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'errorCode': serializer.toJson<String?>(errorCode),
      'suggestion': serializer.toJson<String?>(suggestion),
      'lane': serializer.toJson<String?>(lane),
      'createdAt': serializer.toJson<int>(createdAt),
      'priority': serializer.toJson<int>(priority),
    };
  }

  RunRow copyWith({
    String? id,
    String? subjectType,
    String? subjectId,
    String? type,
    String? status,
    Value<String?> errorCode = const Value.absent(),
    Value<String?> suggestion = const Value.absent(),
    Value<String?> lane = const Value.absent(),
    int? createdAt,
    int? priority,
  }) => RunRow(
    id: id ?? this.id,
    subjectType: subjectType ?? this.subjectType,
    subjectId: subjectId ?? this.subjectId,
    type: type ?? this.type,
    status: status ?? this.status,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    suggestion: suggestion.present ? suggestion.value : this.suggestion,
    lane: lane.present ? lane.value : this.lane,
    createdAt: createdAt ?? this.createdAt,
    priority: priority ?? this.priority,
  );
  RunRow copyWithCompanion(PipelineRunsCompanion data) {
    return RunRow(
      id: data.id.present ? data.id.value : this.id,
      subjectType: data.subjectType.present
          ? data.subjectType.value
          : this.subjectType,
      subjectId: data.subjectId.present ? data.subjectId.value : this.subjectId,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      suggestion: data.suggestion.present
          ? data.suggestion.value
          : this.suggestion,
      lane: data.lane.present ? data.lane.value : this.lane,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      priority: data.priority.present ? data.priority.value : this.priority,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunRow(')
          ..write('id: $id, ')
          ..write('subjectType: $subjectType, ')
          ..write('subjectId: $subjectId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('suggestion: $suggestion, ')
          ..write('lane: $lane, ')
          ..write('createdAt: $createdAt, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subjectType,
    subjectId,
    type,
    status,
    errorCode,
    suggestion,
    lane,
    createdAt,
    priority,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunRow &&
          other.id == this.id &&
          other.subjectType == this.subjectType &&
          other.subjectId == this.subjectId &&
          other.type == this.type &&
          other.status == this.status &&
          other.errorCode == this.errorCode &&
          other.suggestion == this.suggestion &&
          other.lane == this.lane &&
          other.createdAt == this.createdAt &&
          other.priority == this.priority);
}

class PipelineRunsCompanion extends UpdateCompanion<RunRow> {
  final Value<String> id;
  final Value<String> subjectType;
  final Value<String> subjectId;
  final Value<String> type;
  final Value<String> status;
  final Value<String?> errorCode;
  final Value<String?> suggestion;
  final Value<String?> lane;
  final Value<int> createdAt;
  final Value<int> priority;
  final Value<int> rowid;
  const PipelineRunsCompanion({
    this.id = const Value.absent(),
    this.subjectType = const Value.absent(),
    this.subjectId = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.suggestion = const Value.absent(),
    this.lane = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.priority = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PipelineRunsCompanion.insert({
    required String id,
    required String subjectType,
    required String subjectId,
    required String type,
    required String status,
    this.errorCode = const Value.absent(),
    this.suggestion = const Value.absent(),
    this.lane = const Value.absent(),
    required int createdAt,
    required int priority,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subjectType = Value(subjectType),
       subjectId = Value(subjectId),
       type = Value(type),
       status = Value(status),
       createdAt = Value(createdAt),
       priority = Value(priority);
  static Insertable<RunRow> custom({
    Expression<String>? id,
    Expression<String>? subjectType,
    Expression<String>? subjectId,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? errorCode,
    Expression<String>? suggestion,
    Expression<String>? lane,
    Expression<int>? createdAt,
    Expression<int>? priority,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subjectType != null) 'subject_type': subjectType,
      if (subjectId != null) 'subject_id': subjectId,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (errorCode != null) 'error_code': errorCode,
      if (suggestion != null) 'suggestion': suggestion,
      if (lane != null) 'lane': lane,
      if (createdAt != null) 'created_at': createdAt,
      if (priority != null) 'priority': priority,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PipelineRunsCompanion copyWith({
    Value<String>? id,
    Value<String>? subjectType,
    Value<String>? subjectId,
    Value<String>? type,
    Value<String>? status,
    Value<String?>? errorCode,
    Value<String?>? suggestion,
    Value<String?>? lane,
    Value<int>? createdAt,
    Value<int>? priority,
    Value<int>? rowid,
  }) {
    return PipelineRunsCompanion(
      id: id ?? this.id,
      subjectType: subjectType ?? this.subjectType,
      subjectId: subjectId ?? this.subjectId,
      type: type ?? this.type,
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      suggestion: suggestion ?? this.suggestion,
      lane: lane ?? this.lane,
      createdAt: createdAt ?? this.createdAt,
      priority: priority ?? this.priority,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subjectType.present) {
      map['subject_type'] = Variable<String>(subjectType.value);
    }
    if (subjectId.present) {
      map['subject_id'] = Variable<String>(subjectId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (suggestion.present) {
      map['suggestion'] = Variable<String>(suggestion.value);
    }
    if (lane.present) {
      map['lane'] = Variable<String>(lane.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PipelineRunsCompanion(')
          ..write('id: $id, ')
          ..write('subjectType: $subjectType, ')
          ..write('subjectId: $subjectId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('suggestion: $suggestion, ')
          ..write('lane: $lane, ')
          ..write('createdAt: $createdAt, ')
          ..write('priority: $priority, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PipelineStepsTable extends PipelineSteps
    with TableInfo<$PipelineStepsTable, StepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PipelineStepsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _runIdMeta = const VerificationMeta('runId');
  @override
  late final GeneratedColumn<String> runId = GeneratedColumn<String>(
    'run_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pipeline_runs (id) ON DELETE CASCADE',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _argumentMeta = const VerificationMeta(
    'argument',
  );
  @override
  late final GeneratedColumn<String> argument = GeneratedColumn<String>(
    'argument',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    runId,
    position,
    kind,
    argument,
    status,
    errorCode,
    attempts,
    nextAttemptAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pipeline_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('run_id')) {
      context.handle(
        _runIdMeta,
        runId.isAcceptableOrUnknown(data['run_id']!, _runIdMeta),
      );
    } else if (isInserting) {
      context.missing(_runIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('argument')) {
      context.handle(
        _argumentMeta,
        argument.isAcceptableOrUnknown(data['argument']!, _argumentMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {runId, position};
  @override
  StepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepRow(
      runId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}run_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      argument: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}argument'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_attempt_at'],
      ),
    );
  }

  @override
  $PipelineStepsTable createAlias(String alias) {
    return $PipelineStepsTable(attachedDatabase, alias);
  }
}

class StepRow extends DataClass implements Insertable<StepRow> {
  final String runId;
  final int position;
  final String kind;
  final String? argument;
  final String status;
  final String? errorCode;
  final int attempts;
  final int? nextAttemptAt;
  const StepRow({
    required this.runId,
    required this.position,
    required this.kind,
    this.argument,
    required this.status,
    this.errorCode,
    required this.attempts,
    this.nextAttemptAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['run_id'] = Variable<String>(runId);
    map['position'] = Variable<int>(position);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || argument != null) {
      map['argument'] = Variable<String>(argument);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    }
    return map;
  }

  PipelineStepsCompanion toCompanion(bool nullToAbsent) {
    return PipelineStepsCompanion(
      runId: Value(runId),
      position: Value(position),
      kind: Value(kind),
      argument: argument == null && nullToAbsent
          ? const Value.absent()
          : Value(argument),
      status: Value(status),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
    );
  }

  factory StepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepRow(
      runId: serializer.fromJson<String>(json['runId']),
      position: serializer.fromJson<int>(json['position']),
      kind: serializer.fromJson<String>(json['kind']),
      argument: serializer.fromJson<String?>(json['argument']),
      status: serializer.fromJson<String>(json['status']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<int?>(json['nextAttemptAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'runId': serializer.toJson<String>(runId),
      'position': serializer.toJson<int>(position),
      'kind': serializer.toJson<String>(kind),
      'argument': serializer.toJson<String?>(argument),
      'status': serializer.toJson<String>(status),
      'errorCode': serializer.toJson<String?>(errorCode),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<int?>(nextAttemptAt),
    };
  }

  StepRow copyWith({
    String? runId,
    int? position,
    String? kind,
    Value<String?> argument = const Value.absent(),
    String? status,
    Value<String?> errorCode = const Value.absent(),
    int? attempts,
    Value<int?> nextAttemptAt = const Value.absent(),
  }) => StepRow(
    runId: runId ?? this.runId,
    position: position ?? this.position,
    kind: kind ?? this.kind,
    argument: argument.present ? argument.value : this.argument,
    status: status ?? this.status,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
  );
  StepRow copyWithCompanion(PipelineStepsCompanion data) {
    return StepRow(
      runId: data.runId.present ? data.runId.value : this.runId,
      position: data.position.present ? data.position.value : this.position,
      kind: data.kind.present ? data.kind.value : this.kind,
      argument: data.argument.present ? data.argument.value : this.argument,
      status: data.status.present ? data.status.value : this.status,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepRow(')
          ..write('runId: $runId, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('argument: $argument, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    runId,
    position,
    kind,
    argument,
    status,
    errorCode,
    attempts,
    nextAttemptAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepRow &&
          other.runId == this.runId &&
          other.position == this.position &&
          other.kind == this.kind &&
          other.argument == this.argument &&
          other.status == this.status &&
          other.errorCode == this.errorCode &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt);
}

class PipelineStepsCompanion extends UpdateCompanion<StepRow> {
  final Value<String> runId;
  final Value<int> position;
  final Value<String> kind;
  final Value<String?> argument;
  final Value<String> status;
  final Value<String?> errorCode;
  final Value<int> attempts;
  final Value<int?> nextAttemptAt;
  final Value<int> rowid;
  const PipelineStepsCompanion({
    this.runId = const Value.absent(),
    this.position = const Value.absent(),
    this.kind = const Value.absent(),
    this.argument = const Value.absent(),
    this.status = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PipelineStepsCompanion.insert({
    required String runId,
    required int position,
    required String kind,
    this.argument = const Value.absent(),
    required String status,
    this.errorCode = const Value.absent(),
    required int attempts,
    this.nextAttemptAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : runId = Value(runId),
       position = Value(position),
       kind = Value(kind),
       status = Value(status),
       attempts = Value(attempts);
  static Insertable<StepRow> custom({
    Expression<String>? runId,
    Expression<int>? position,
    Expression<String>? kind,
    Expression<String>? argument,
    Expression<String>? status,
    Expression<String>? errorCode,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (runId != null) 'run_id': runId,
      if (position != null) 'position': position,
      if (kind != null) 'kind': kind,
      if (argument != null) 'argument': argument,
      if (status != null) 'status': status,
      if (errorCode != null) 'error_code': errorCode,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PipelineStepsCompanion copyWith({
    Value<String>? runId,
    Value<int>? position,
    Value<String>? kind,
    Value<String?>? argument,
    Value<String>? status,
    Value<String?>? errorCode,
    Value<int>? attempts,
    Value<int?>? nextAttemptAt,
    Value<int>? rowid,
  }) {
    return PipelineStepsCompanion(
      runId: runId ?? this.runId,
      position: position ?? this.position,
      kind: kind ?? this.kind,
      argument: argument ?? this.argument,
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (runId.present) {
      map['run_id'] = Variable<String>(runId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (argument.present) {
      map['argument'] = Variable<String>(argument.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PipelineStepsCompanion(')
          ..write('runId: $runId, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('argument: $argument, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    name,
    language,
    nameKey,
    icon,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {language, nameKey},
  ];
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String name;
  final String language;
  final String nameKey;
  final String? icon;
  final int createdAt;
  const CategoryRow({
    required this.id,
    required this.name,
    required this.language,
    required this.nameKey,
    this.icon,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['language'] = Variable<String>(language);
    map['name_key'] = Variable<String>(nameKey);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      language: Value(language),
      nameKey: Value(nameKey),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      createdAt: Value(createdAt),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      language: serializer.fromJson<String>(json['language']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      icon: serializer.fromJson<String?>(json['icon']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'language': serializer.toJson<String>(language),
      'nameKey': serializer.toJson<String>(nameKey),
      'icon': serializer.toJson<String?>(icon),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? name,
    String? language,
    String? nameKey,
    Value<String?> icon = const Value.absent(),
    int? createdAt,
  }) => CategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    language: language ?? this.language,
    nameKey: nameKey ?? this.nameKey,
    icon: icon.present ? icon.value : this.icon,
    createdAt: createdAt ?? this.createdAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      language: data.language.present ? data.language.value : this.language,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      icon: data.icon.present ? data.icon.value : this.icon,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('language: $language, ')
          ..write('nameKey: $nameKey, ')
          ..write('icon: $icon, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, language, nameKey, icon, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.language == this.language &&
          other.nameKey == this.nameKey &&
          other.icon == this.icon &&
          other.createdAt == this.createdAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> language;
  final Value<String> nameKey;
  final Value<String?> icon;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.language = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.icon = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String language,
    required String nameKey,
    this.icon = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       language = Value(language),
       nameKey = Value(nameKey),
       createdAt = Value(createdAt);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? language,
    Expression<String>? nameKey,
    Expression<String>? icon,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (language != null) 'language': language,
      if (nameKey != null) 'name_key': nameKey,
      if (icon != null) 'icon': icon,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? language,
    Value<String>? nameKey,
    Value<String?>? icon,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      nameKey: nameKey ?? this.nameKey,
      icon: icon ?? this.icon,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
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
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('language: $language, ')
          ..write('nameKey: $nameKey, ')
          ..write('icon: $icon, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordCategoriesTable extends WordCategories
    with TableInfo<$WordCategoriesTable, WordCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [wordId, categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, categoryId};
  @override
  WordCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordCategoryRow(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $WordCategoriesTable createAlias(String alias) {
    return $WordCategoriesTable(attachedDatabase, alias);
  }
}

class WordCategoryRow extends DataClass implements Insertable<WordCategoryRow> {
  final String wordId;
  final String categoryId;
  const WordCategoryRow({required this.wordId, required this.categoryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['category_id'] = Variable<String>(categoryId);
    return map;
  }

  WordCategoriesCompanion toCompanion(bool nullToAbsent) {
    return WordCategoriesCompanion(
      wordId: Value(wordId),
      categoryId: Value(categoryId),
    );
  }

  factory WordCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordCategoryRow(
      wordId: serializer.fromJson<String>(json['wordId']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'categoryId': serializer.toJson<String>(categoryId),
    };
  }

  WordCategoryRow copyWith({String? wordId, String? categoryId}) =>
      WordCategoryRow(
        wordId: wordId ?? this.wordId,
        categoryId: categoryId ?? this.categoryId,
      );
  WordCategoryRow copyWithCompanion(WordCategoriesCompanion data) {
    return WordCategoryRow(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordCategoryRow(')
          ..write('wordId: $wordId, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wordId, categoryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordCategoryRow &&
          other.wordId == this.wordId &&
          other.categoryId == this.categoryId);
}

class WordCategoriesCompanion extends UpdateCompanion<WordCategoryRow> {
  final Value<String> wordId;
  final Value<String> categoryId;
  final Value<int> rowid;
  const WordCategoriesCompanion({
    this.wordId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordCategoriesCompanion.insert({
    required String wordId,
    required String categoryId,
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       categoryId = Value(categoryId);
  static Insertable<WordCategoryRow> custom({
    Expression<String>? wordId,
    Expression<String>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordCategoriesCompanion copyWith({
    Value<String>? wordId,
    Value<String>? categoryId,
    Value<int>? rowid,
  }) {
    return WordCategoriesCompanion(
      wordId: wordId ?? this.wordId,
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordCategoriesCompanion(')
          ..write('wordId: $wordId, ')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContextsTable extends Contexts
    with TableInfo<$ContextsTable, ContextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    studiedLang,
    nativeLang,
    content,
    translation,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('text')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['text']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContextRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      studiedLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}studied_lang'],
      )!,
      nativeLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_lang'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ContextsTable createAlias(String alias) {
    return $ContextsTable(attachedDatabase, alias);
  }
}

class ContextRow extends DataClass implements Insertable<ContextRow> {
  final String id;
  final String studiedLang;
  final String nativeLang;
  final String content;
  final String? translation;
  final int createdAt;
  const ContextRow({
    required this.id,
    required this.studiedLang,
    required this.nativeLang,
    required this.content,
    this.translation,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['studied_lang'] = Variable<String>(studiedLang);
    map['native_lang'] = Variable<String>(nativeLang);
    map['text'] = Variable<String>(content);
    if (!nullToAbsent || translation != null) {
      map['translation'] = Variable<String>(translation);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ContextsCompanion toCompanion(bool nullToAbsent) {
    return ContextsCompanion(
      id: Value(id),
      studiedLang: Value(studiedLang),
      nativeLang: Value(nativeLang),
      content: Value(content),
      translation: translation == null && nullToAbsent
          ? const Value.absent()
          : Value(translation),
      createdAt: Value(createdAt),
    );
  }

  factory ContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContextRow(
      id: serializer.fromJson<String>(json['id']),
      studiedLang: serializer.fromJson<String>(json['studiedLang']),
      nativeLang: serializer.fromJson<String>(json['nativeLang']),
      content: serializer.fromJson<String>(json['content']),
      translation: serializer.fromJson<String?>(json['translation']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studiedLang': serializer.toJson<String>(studiedLang),
      'nativeLang': serializer.toJson<String>(nativeLang),
      'content': serializer.toJson<String>(content),
      'translation': serializer.toJson<String?>(translation),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ContextRow copyWith({
    String? id,
    String? studiedLang,
    String? nativeLang,
    String? content,
    Value<String?> translation = const Value.absent(),
    int? createdAt,
  }) => ContextRow(
    id: id ?? this.id,
    studiedLang: studiedLang ?? this.studiedLang,
    nativeLang: nativeLang ?? this.nativeLang,
    content: content ?? this.content,
    translation: translation.present ? translation.value : this.translation,
    createdAt: createdAt ?? this.createdAt,
  );
  ContextRow copyWithCompanion(ContextsCompanion data) {
    return ContextRow(
      id: data.id.present ? data.id.value : this.id,
      studiedLang: data.studiedLang.present
          ? data.studiedLang.value
          : this.studiedLang,
      nativeLang: data.nativeLang.present
          ? data.nativeLang.value
          : this.nativeLang,
      content: data.content.present ? data.content.value : this.content,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContextRow(')
          ..write('id: $id, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('content: $content, ')
          ..write('translation: $translation, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, studiedLang, nativeLang, content, translation, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContextRow &&
          other.id == this.id &&
          other.studiedLang == this.studiedLang &&
          other.nativeLang == this.nativeLang &&
          other.content == this.content &&
          other.translation == this.translation &&
          other.createdAt == this.createdAt);
}

class ContextsCompanion extends UpdateCompanion<ContextRow> {
  final Value<String> id;
  final Value<String> studiedLang;
  final Value<String> nativeLang;
  final Value<String> content;
  final Value<String?> translation;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ContextsCompanion({
    this.id = const Value.absent(),
    this.studiedLang = const Value.absent(),
    this.nativeLang = const Value.absent(),
    this.content = const Value.absent(),
    this.translation = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContextsCompanion.insert({
    required String id,
    required String studiedLang,
    required String nativeLang,
    required String content,
    this.translation = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       studiedLang = Value(studiedLang),
       nativeLang = Value(nativeLang),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<ContextRow> custom({
    Expression<String>? id,
    Expression<String>? studiedLang,
    Expression<String>? nativeLang,
    Expression<String>? content,
    Expression<String>? translation,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studiedLang != null) 'studied_lang': studiedLang,
      if (nativeLang != null) 'native_lang': nativeLang,
      if (content != null) 'text': content,
      if (translation != null) 'translation': translation,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContextsCompanion copyWith({
    Value<String>? id,
    Value<String>? studiedLang,
    Value<String>? nativeLang,
    Value<String>? content,
    Value<String?>? translation,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ContextsCompanion(
      id: id ?? this.id,
      studiedLang: studiedLang ?? this.studiedLang,
      nativeLang: nativeLang ?? this.nativeLang,
      content: content ?? this.content,
      translation: translation ?? this.translation,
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
    if (studiedLang.present) {
      map['studied_lang'] = Variable<String>(studiedLang.value);
    }
    if (nativeLang.present) {
      map['native_lang'] = Variable<String>(nativeLang.value);
    }
    if (content.present) {
      map['text'] = Variable<String>(content.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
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
    return (StringBuffer('ContextsCompanion(')
          ..write('id: $id, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('content: $content, ')
          ..write('translation: $translation, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordContextsTable extends WordContexts
    with TableInfo<$WordContextsTable, WordContextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  @override
  late final GeneratedColumn<String> wordId = GeneratedColumn<String>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES words (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contextIdMeta = const VerificationMeta(
    'contextId',
  );
  @override
  late final GeneratedColumn<String> contextId = GeneratedColumn<String>(
    'context_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contexts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rangesJsonMeta = const VerificationMeta(
    'rangesJson',
  );
  @override
  late final GeneratedColumn<String> rangesJson = GeneratedColumn<String>(
    'ranges_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIndexMeta = const VerificationMeta(
    'groupIndex',
  );
  @override
  late final GeneratedColumn<int> groupIndex = GeneratedColumn<int>(
    'group_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senseIndexMeta = const VerificationMeta(
    'senseIndex',
  );
  @override
  late final GeneratedColumn<int> senseIndex = GeneratedColumn<int>(
    'sense_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchedMeta = const VerificationMeta(
    'matched',
  );
  @override
  late final GeneratedColumn<bool> matched = GeneratedColumn<bool>(
    'matched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("matched" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    contextId,
    rangesJson,
    groupIndex,
    senseIndex,
    matched,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('context_id')) {
      context.handle(
        _contextIdMeta,
        contextId.isAcceptableOrUnknown(data['context_id']!, _contextIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contextIdMeta);
    }
    if (data.containsKey('ranges_json')) {
      context.handle(
        _rangesJsonMeta,
        rangesJson.isAcceptableOrUnknown(data['ranges_json']!, _rangesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rangesJsonMeta);
    }
    if (data.containsKey('group_index')) {
      context.handle(
        _groupIndexMeta,
        groupIndex.isAcceptableOrUnknown(data['group_index']!, _groupIndexMeta),
      );
    }
    if (data.containsKey('sense_index')) {
      context.handle(
        _senseIndexMeta,
        senseIndex.isAcceptableOrUnknown(data['sense_index']!, _senseIndexMeta),
      );
    }
    if (data.containsKey('matched')) {
      context.handle(
        _matchedMeta,
        matched.isAcceptableOrUnknown(data['matched']!, _matchedMeta),
      );
    } else if (isInserting) {
      context.missing(_matchedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {wordId, contextId},
  ];
  @override
  WordContextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordContextRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      contextId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_id'],
      )!,
      rangesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ranges_json'],
      )!,
      groupIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_index'],
      ),
      senseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sense_index'],
      ),
      matched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}matched'],
      )!,
    );
  }

  @override
  $WordContextsTable createAlias(String alias) {
    return $WordContextsTable(attachedDatabase, alias);
  }
}

class WordContextRow extends DataClass implements Insertable<WordContextRow> {
  final String id;
  final String wordId;
  final String contextId;
  final String rangesJson;
  final int? groupIndex;
  final int? senseIndex;
  final bool matched;
  const WordContextRow({
    required this.id,
    required this.wordId,
    required this.contextId,
    required this.rangesJson,
    this.groupIndex,
    this.senseIndex,
    required this.matched,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['context_id'] = Variable<String>(contextId);
    map['ranges_json'] = Variable<String>(rangesJson);
    if (!nullToAbsent || groupIndex != null) {
      map['group_index'] = Variable<int>(groupIndex);
    }
    if (!nullToAbsent || senseIndex != null) {
      map['sense_index'] = Variable<int>(senseIndex);
    }
    map['matched'] = Variable<bool>(matched);
    return map;
  }

  WordContextsCompanion toCompanion(bool nullToAbsent) {
    return WordContextsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      contextId: Value(contextId),
      rangesJson: Value(rangesJson),
      groupIndex: groupIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(groupIndex),
      senseIndex: senseIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(senseIndex),
      matched: Value(matched),
    );
  }

  factory WordContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordContextRow(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      contextId: serializer.fromJson<String>(json['contextId']),
      rangesJson: serializer.fromJson<String>(json['rangesJson']),
      groupIndex: serializer.fromJson<int?>(json['groupIndex']),
      senseIndex: serializer.fromJson<int?>(json['senseIndex']),
      matched: serializer.fromJson<bool>(json['matched']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'contextId': serializer.toJson<String>(contextId),
      'rangesJson': serializer.toJson<String>(rangesJson),
      'groupIndex': serializer.toJson<int?>(groupIndex),
      'senseIndex': serializer.toJson<int?>(senseIndex),
      'matched': serializer.toJson<bool>(matched),
    };
  }

  WordContextRow copyWith({
    String? id,
    String? wordId,
    String? contextId,
    String? rangesJson,
    Value<int?> groupIndex = const Value.absent(),
    Value<int?> senseIndex = const Value.absent(),
    bool? matched,
  }) => WordContextRow(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    contextId: contextId ?? this.contextId,
    rangesJson: rangesJson ?? this.rangesJson,
    groupIndex: groupIndex.present ? groupIndex.value : this.groupIndex,
    senseIndex: senseIndex.present ? senseIndex.value : this.senseIndex,
    matched: matched ?? this.matched,
  );
  WordContextRow copyWithCompanion(WordContextsCompanion data) {
    return WordContextRow(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      contextId: data.contextId.present ? data.contextId.value : this.contextId,
      rangesJson: data.rangesJson.present
          ? data.rangesJson.value
          : this.rangesJson,
      groupIndex: data.groupIndex.present
          ? data.groupIndex.value
          : this.groupIndex,
      senseIndex: data.senseIndex.present
          ? data.senseIndex.value
          : this.senseIndex,
      matched: data.matched.present ? data.matched.value : this.matched,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordContextRow(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('contextId: $contextId, ')
          ..write('rangesJson: $rangesJson, ')
          ..write('groupIndex: $groupIndex, ')
          ..write('senseIndex: $senseIndex, ')
          ..write('matched: $matched')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    contextId,
    rangesJson,
    groupIndex,
    senseIndex,
    matched,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordContextRow &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.contextId == this.contextId &&
          other.rangesJson == this.rangesJson &&
          other.groupIndex == this.groupIndex &&
          other.senseIndex == this.senseIndex &&
          other.matched == this.matched);
}

class WordContextsCompanion extends UpdateCompanion<WordContextRow> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> contextId;
  final Value<String> rangesJson;
  final Value<int?> groupIndex;
  final Value<int?> senseIndex;
  final Value<bool> matched;
  final Value<int> rowid;
  const WordContextsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.contextId = const Value.absent(),
    this.rangesJson = const Value.absent(),
    this.groupIndex = const Value.absent(),
    this.senseIndex = const Value.absent(),
    this.matched = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordContextsCompanion.insert({
    required String id,
    required String wordId,
    required String contextId,
    required String rangesJson,
    this.groupIndex = const Value.absent(),
    this.senseIndex = const Value.absent(),
    required bool matched,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       contextId = Value(contextId),
       rangesJson = Value(rangesJson),
       matched = Value(matched);
  static Insertable<WordContextRow> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? contextId,
    Expression<String>? rangesJson,
    Expression<int>? groupIndex,
    Expression<int>? senseIndex,
    Expression<bool>? matched,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (contextId != null) 'context_id': contextId,
      if (rangesJson != null) 'ranges_json': rangesJson,
      if (groupIndex != null) 'group_index': groupIndex,
      if (senseIndex != null) 'sense_index': senseIndex,
      if (matched != null) 'matched': matched,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordContextsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? contextId,
    Value<String>? rangesJson,
    Value<int?>? groupIndex,
    Value<int?>? senseIndex,
    Value<bool>? matched,
    Value<int>? rowid,
  }) {
    return WordContextsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      contextId: contextId ?? this.contextId,
      rangesJson: rangesJson ?? this.rangesJson,
      groupIndex: groupIndex ?? this.groupIndex,
      senseIndex: senseIndex ?? this.senseIndex,
      matched: matched ?? this.matched,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (contextId.present) {
      map['context_id'] = Variable<String>(contextId.value);
    }
    if (rangesJson.present) {
      map['ranges_json'] = Variable<String>(rangesJson.value);
    }
    if (groupIndex.present) {
      map['group_index'] = Variable<int>(groupIndex.value);
    }
    if (senseIndex.present) {
      map['sense_index'] = Variable<int>(senseIndex.value);
    }
    if (matched.present) {
      map['matched'] = Variable<bool>(matched.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordContextsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('contextId: $contextId, ')
          ..write('rangesJson: $rangesJson, ')
          ..write('groupIndex: $groupIndex, ')
          ..write('senseIndex: $senseIndex, ')
          ..write('matched: $matched, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $PipelineRunsTable pipelineRuns = $PipelineRunsTable(this);
  late final $PipelineStepsTable pipelineSteps = $PipelineStepsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $WordCategoriesTable wordCategories = $WordCategoriesTable(this);
  late final $ContextsTable contexts = $ContextsTable(this);
  late final $WordContextsTable wordContexts = $WordContextsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    pipelineRuns,
    pipelineSteps,
    categories,
    wordCategories,
    contexts,
    wordContexts,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pipeline_runs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pipeline_steps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_contexts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contexts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_contexts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String enteredWord,
  Value<String?> lemma,
  Value<String?> lemmaKey,
  required String enteredKey,
  required String studiedLang,
  required String nativeLang,
  Value<String?> groupsJson,
  Value<String?> variantsJson,
  required String modelId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> enteredWord,
  Value<String?> lemma,
  Value<String?> lemmaKey,
  Value<String> enteredKey,
  Value<String> studiedLang,
  Value<String> nativeLang,
  Value<String?> groupsJson,
  Value<String?> variantsJson,
  Value<String> modelId,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, WordRow> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordCategoriesTable, List<WordCategoryRow>>
  _wordCategoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordCategories,
    aliasName: 'words__id__word_categories__word_id',
  );

  $$WordCategoriesTableProcessedTableManager get wordCategoriesRefs {
    final manager = $$WordCategoriesTableTableManager(
      $_db,
      $_db.wordCategories,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordCategoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WordContextsTable, List<WordContextRow>>
  _wordContextsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordContexts,
    aliasName: 'words__id__word_contexts__word_id',
  );

  $$WordContextsTableProcessedTableManager get wordContextsRefs {
    final manager = $$WordContextsTableTableManager(
      $_db,
      $_db.wordContexts,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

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

  ColumnFilters<String> get enteredKey => $composableBuilder(
    column: $table.enteredKey,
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

  ColumnFilters<String> get groupsJson => $composableBuilder(
    column: $table.groupsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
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

  Expression<bool> wordCategoriesRefs(
    Expression<bool> Function($$WordCategoriesTableFilterComposer f) f,
  ) {
    final $$WordCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wordContextsRefs(
    Expression<bool> Function($$WordContextsTableFilterComposer f) f,
  ) {
    final $$WordContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordContextsTableFilterComposer(
            $db: $db,
            $table: $db.wordContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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

  ColumnOrderings<String> get enteredKey => $composableBuilder(
    column: $table.enteredKey,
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

  ColumnOrderings<String> get groupsJson => $composableBuilder(
    column: $table.groupsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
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

  GeneratedColumn<String> get enteredKey => $composableBuilder(
    column: $table.enteredKey,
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

  GeneratedColumn<String> get groupsJson => $composableBuilder(
    column: $table.groupsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantsJson => $composableBuilder(
    column: $table.variantsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wordCategoriesRefs<T extends Object>(
    Expression<T> Function($$WordCategoriesTableAnnotationComposer a) f,
  ) {
    final $$WordCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wordContextsRefs<T extends Object>(
    Expression<T> Function($$WordContextsTableAnnotationComposer a) f,
  ) {
    final $$WordContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
          (WordRow, $$WordsTableReferences),
          WordRow,
          PrefetchHooks Function({
            bool wordCategoriesRefs,
            bool wordContextsRefs,
          })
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
                Value<String?> lemma = const Value.absent(),
                Value<String?> lemmaKey = const Value.absent(),
                Value<String> enteredKey = const Value.absent(),
                Value<String> studiedLang = const Value.absent(),
                Value<String> nativeLang = const Value.absent(),
                Value<String?> groupsJson = const Value.absent(),
                Value<String?> variantsJson = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                enteredKey: enteredKey,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                groupsJson: groupsJson,
                variantsJson: variantsJson,
                modelId: modelId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String enteredWord,
                Value<String?> lemma = const Value.absent(),
                Value<String?> lemmaKey = const Value.absent(),
                required String enteredKey,
                required String studiedLang,
                required String nativeLang,
                Value<String?> groupsJson = const Value.absent(),
                Value<String?> variantsJson = const Value.absent(),
                required String modelId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                enteredKey: enteredKey,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                groupsJson: groupsJson,
                variantsJson: variantsJson,
                modelId: modelId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsTable, WordRow>(table),
                  $$WordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wordCategoriesRefs = false, wordContextsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wordCategoriesRefs) db.wordCategories,
                    if (wordContextsRefs) db.wordContexts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wordCategoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          WordRow,
                          $WordsTable,
                          WordCategoryRow,
                          $WordCategoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordCategoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (wordContextsRefs)
                        await $_getPrefetchedDataByColumns<
                          WordRow,
                          $WordsTable,
                          WordContextRow,
                          $WordContextsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordContextsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordContextsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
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
      (WordRow, $$WordsTableReferences),
      WordRow,
      PrefetchHooks Function({bool wordCategoriesRefs, bool wordContextsRefs})
    >;
typedef $$PipelineRunsTableCreateCompanionBuilder =
    PipelineRunsCompanion Function({
      required String id,
      required String subjectType,
      required String subjectId,
      required String type,
      required String status,
      Value<String?> errorCode,
      Value<String?> suggestion,
      Value<String?> lane,
      required int createdAt,
      required int priority,
      Value<int> rowid,
    });
typedef $$PipelineRunsTableUpdateCompanionBuilder =
    PipelineRunsCompanion Function({
      Value<String> id,
      Value<String> subjectType,
      Value<String> subjectId,
      Value<String> type,
      Value<String> status,
      Value<String?> errorCode,
      Value<String?> suggestion,
      Value<String?> lane,
      Value<int> createdAt,
      Value<int> priority,
      Value<int> rowid,
    });

final class $$PipelineRunsTableReferences
    extends BaseReferences<_$AppDatabase, $PipelineRunsTable, RunRow> {
  $$PipelineRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PipelineStepsTable, List<StepRow>>
  _pipelineStepsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pipelineSteps,
    aliasName: 'pipeline_runs__id__pipeline_steps__run_id',
  );

  $$PipelineStepsTableProcessedTableManager get pipelineStepsRefs {
    final manager = $$PipelineStepsTableTableManager(
      $_db,
      $_db.pipelineSteps,
    ).filter((f) => f.runId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pipelineStepsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PipelineRunsTableFilterComposer
    extends Composer<_$AppDatabase, $PipelineRunsTable> {
  $$PipelineRunsTableFilterComposer({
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

  ColumnFilters<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lane => $composableBuilder(
    column: $table.lane,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pipelineStepsRefs(
    Expression<bool> Function($$PipelineStepsTableFilterComposer f) f,
  ) {
    final $$PipelineStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pipelineSteps,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PipelineStepsTableFilterComposer(
            $db: $db,
            $table: $db.pipelineSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PipelineRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $PipelineRunsTable> {
  $$PipelineRunsTableOrderingComposer({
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

  ColumnOrderings<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectId => $composableBuilder(
    column: $table.subjectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lane => $composableBuilder(
    column: $table.lane,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PipelineRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PipelineRunsTable> {
  $$PipelineRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subjectType => $composableBuilder(
    column: $table.subjectType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subjectId =>
      $composableBuilder(column: $table.subjectId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<String> get suggestion => $composableBuilder(
    column: $table.suggestion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lane =>
      $composableBuilder(column: $table.lane, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  Expression<T> pipelineStepsRefs<T extends Object>(
    Expression<T> Function($$PipelineStepsTableAnnotationComposer a) f,
  ) {
    final $$PipelineStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pipelineSteps,
      getReferencedColumn: (t) => t.runId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PipelineStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.pipelineSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PipelineRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PipelineRunsTable,
          RunRow,
          $$PipelineRunsTableFilterComposer,
          $$PipelineRunsTableOrderingComposer,
          $$PipelineRunsTableAnnotationComposer,
          $$PipelineRunsTableCreateCompanionBuilder,
          $$PipelineRunsTableUpdateCompanionBuilder,
          (RunRow, $$PipelineRunsTableReferences),
          RunRow,
          PrefetchHooks Function({bool pipelineStepsRefs})
        > {
  $$PipelineRunsTableTableManager(_$AppDatabase db, $PipelineRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PipelineRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PipelineRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PipelineRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subjectType = const Value.absent(),
                Value<String> subjectId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                Value<String?> lane = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PipelineRunsCompanion(
                id: id,
                subjectType: subjectType,
                subjectId: subjectId,
                type: type,
                status: status,
                errorCode: errorCode,
                suggestion: suggestion,
                lane: lane,
                createdAt: createdAt,
                priority: priority,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subjectType,
                required String subjectId,
                required String type,
                required String status,
                Value<String?> errorCode = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                Value<String?> lane = const Value.absent(),
                required int createdAt,
                required int priority,
                Value<int> rowid = const Value.absent(),
              }) => PipelineRunsCompanion.insert(
                id: id,
                subjectType: subjectType,
                subjectId: subjectId,
                type: type,
                status: status,
                errorCode: errorCode,
                suggestion: suggestion,
                lane: lane,
                createdAt: createdAt,
                priority: priority,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PipelineRunsTable, RunRow>(table),
                  $$PipelineRunsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pipelineStepsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pipelineStepsRefs) db.pipelineSteps,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pipelineStepsRefs)
                    await $_getPrefetchedDataByColumns<
                      RunRow,
                      $PipelineRunsTable,
                      StepRow,
                      $PipelineStepsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PipelineRunsTableReferences
                          ._pipelineStepsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PipelineRunsTableReferences(
                            db,
                            table,
                            p0,
                          ).pipelineStepsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'run_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PipelineRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PipelineRunsTable,
      RunRow,
      $$PipelineRunsTableFilterComposer,
      $$PipelineRunsTableOrderingComposer,
      $$PipelineRunsTableAnnotationComposer,
      $$PipelineRunsTableCreateCompanionBuilder,
      $$PipelineRunsTableUpdateCompanionBuilder,
      (RunRow, $$PipelineRunsTableReferences),
      RunRow,
      PrefetchHooks Function({bool pipelineStepsRefs})
    >;
typedef $$PipelineStepsTableCreateCompanionBuilder =
    PipelineStepsCompanion Function({
      required String runId,
      required int position,
      required String kind,
      Value<String?> argument,
      required String status,
      Value<String?> errorCode,
      required int attempts,
      Value<int?> nextAttemptAt,
      Value<int> rowid,
    });
typedef $$PipelineStepsTableUpdateCompanionBuilder =
    PipelineStepsCompanion Function({
      Value<String> runId,
      Value<int> position,
      Value<String> kind,
      Value<String?> argument,
      Value<String> status,
      Value<String?> errorCode,
      Value<int> attempts,
      Value<int?> nextAttemptAt,
      Value<int> rowid,
    });

final class $$PipelineStepsTableReferences
    extends BaseReferences<_$AppDatabase, $PipelineStepsTable, StepRow> {
  $$PipelineStepsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PipelineRunsTable _runIdTable(_$AppDatabase db) =>
      db.pipelineRuns.createAlias('pipeline_steps__run_id__pipeline_runs__id');

  $$PipelineRunsTableProcessedTableManager get runId {
    final $_column = $_itemColumn<String>('run_id')!;

    final manager = $$PipelineRunsTableTableManager(
      $_db,
      $_db.pipelineRuns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_runIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PipelineStepsTableFilterComposer
    extends Composer<_$AppDatabase, $PipelineStepsTable> {
  $$PipelineStepsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get argument => $composableBuilder(
    column: $table.argument,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PipelineRunsTableFilterComposer get runId {
    final $$PipelineRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.pipelineRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PipelineRunsTableFilterComposer(
            $db: $db,
            $table: $db.pipelineRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PipelineStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $PipelineStepsTable> {
  $$PipelineStepsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get argument => $composableBuilder(
    column: $table.argument,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PipelineRunsTableOrderingComposer get runId {
    final $$PipelineRunsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.pipelineRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PipelineRunsTableOrderingComposer(
            $db: $db,
            $table: $db.pipelineRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PipelineStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PipelineStepsTable> {
  $$PipelineStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get argument =>
      $composableBuilder(column: $table.argument, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  $$PipelineRunsTableAnnotationComposer get runId {
    final $$PipelineRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.runId,
      referencedTable: $db.pipelineRuns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PipelineRunsTableAnnotationComposer(
            $db: $db,
            $table: $db.pipelineRuns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PipelineStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PipelineStepsTable,
          StepRow,
          $$PipelineStepsTableFilterComposer,
          $$PipelineStepsTableOrderingComposer,
          $$PipelineStepsTableAnnotationComposer,
          $$PipelineStepsTableCreateCompanionBuilder,
          $$PipelineStepsTableUpdateCompanionBuilder,
          (StepRow, $$PipelineStepsTableReferences),
          StepRow,
          PrefetchHooks Function({bool runId})
        > {
  $$PipelineStepsTableTableManager(_$AppDatabase db, $PipelineStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PipelineStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PipelineStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PipelineStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> runId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> argument = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PipelineStepsCompanion(
                runId: runId,
                position: position,
                kind: kind,
                argument: argument,
                status: status,
                errorCode: errorCode,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String runId,
                required int position,
                required String kind,
                Value<String?> argument = const Value.absent(),
                required String status,
                Value<String?> errorCode = const Value.absent(),
                required int attempts,
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PipelineStepsCompanion.insert(
                runId: runId,
                position: position,
                kind: kind,
                argument: argument,
                status: status,
                errorCode: errorCode,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PipelineStepsTable, StepRow>(table),
                  $$PipelineStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({runId = false}) {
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
                    if (runId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.runId,
                        referencedTable: $$PipelineStepsTableReferences
                            ._runIdTable(db),
                        referencedColumn: $$PipelineStepsTableReferences
                            ._runIdTable(db)
                            .id,
                      ) as T;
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

typedef $$PipelineStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PipelineStepsTable,
      StepRow,
      $$PipelineStepsTableFilterComposer,
      $$PipelineStepsTableOrderingComposer,
      $$PipelineStepsTableAnnotationComposer,
      $$PipelineStepsTableCreateCompanionBuilder,
      $$PipelineStepsTableUpdateCompanionBuilder,
      (StepRow, $$PipelineStepsTableReferences),
      StepRow,
      PrefetchHooks Function({bool runId})
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  required String language,
  required String nameKey,
  Value<String?> icon,
  required int createdAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> language,
  Value<String> nameKey,
  Value<String?> icon,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordCategoriesTable, List<WordCategoryRow>>
  _wordCategoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordCategories,
    aliasName: 'categories__id__word_categories__category_id',
  );

  $$WordCategoriesTableProcessedTableManager get wordCategoriesRefs {
    final manager = $$WordCategoriesTableTableManager(
      $_db,
      $_db.wordCategories,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordCategoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordCategoriesRefs(
    Expression<bool> Function($$WordCategoriesTableFilterComposer f) f,
  ) {
    final $$WordCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wordCategoriesRefs<T extends Object>(
    Expression<T> Function($$WordCategoriesTableAnnotationComposer a) f,
  ) {
    final $$WordCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.wordCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({bool wordCategoriesRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                language: language,
                nameKey: nameKey,
                icon: icon,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String language,
                required String nameKey,
                Value<String?> icon = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                language: language,
                nameKey: nameKey,
                icon: icon,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordCategoriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (wordCategoriesRefs) db.wordCategories,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordCategoriesRefs)
                    await $_getPrefetchedDataByColumns<
                      CategoryRow,
                      $CategoriesTable,
                      WordCategoryRow,
                      $WordCategoriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$CategoriesTableReferences
                          ._wordCategoriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).wordCategoriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool wordCategoriesRefs})
    >;
typedef $$WordCategoriesTableCreateCompanionBuilder =
    WordCategoriesCompanion Function({
      required String wordId,
      required String categoryId,
      Value<int> rowid,
    });
typedef $$WordCategoriesTableUpdateCompanionBuilder =
    WordCategoriesCompanion Function({
      Value<String> wordId,
      Value<String> categoryId,
      Value<int> rowid,
    });

final class $$WordCategoriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $WordCategoriesTable, WordCategoryRow> {
  $$WordCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_categories__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('word_categories__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordCategoriesTable> {
  $$WordCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordCategoriesTable,
          WordCategoryRow,
          $$WordCategoriesTableFilterComposer,
          $$WordCategoriesTableOrderingComposer,
          $$WordCategoriesTableAnnotationComposer,
          $$WordCategoriesTableCreateCompanionBuilder,
          $$WordCategoriesTableUpdateCompanionBuilder,
          (WordCategoryRow, $$WordCategoriesTableReferences),
          WordCategoryRow,
          PrefetchHooks Function({bool wordId, bool categoryId})
        > {
  $$WordCategoriesTableTableManager(
    _$AppDatabase db,
    $WordCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordCategoriesCompanion(
                wordId: wordId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required String categoryId,
                Value<int> rowid = const Value.absent(),
              }) => WordCategoriesCompanion.insert(
                wordId: wordId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordCategoriesTable, WordCategoryRow>(table),
                  $$WordCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false, categoryId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordCategoriesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordCategoriesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$WordCategoriesTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$WordCategoriesTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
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

typedef $$WordCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordCategoriesTable,
      WordCategoryRow,
      $$WordCategoriesTableFilterComposer,
      $$WordCategoriesTableOrderingComposer,
      $$WordCategoriesTableAnnotationComposer,
      $$WordCategoriesTableCreateCompanionBuilder,
      $$WordCategoriesTableUpdateCompanionBuilder,
      (WordCategoryRow, $$WordCategoriesTableReferences),
      WordCategoryRow,
      PrefetchHooks Function({bool wordId, bool categoryId})
    >;
typedef $$ContextsTableCreateCompanionBuilder = ContextsCompanion Function({
  required String id,
  required String studiedLang,
  required String nativeLang,
  required String content,
  Value<String?> translation,
  required int createdAt,
  Value<int> rowid,
});
typedef $$ContextsTableUpdateCompanionBuilder = ContextsCompanion Function({
  Value<String> id,
  Value<String> studiedLang,
  Value<String> nativeLang,
  Value<String> content,
  Value<String?> translation,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$ContextsTableReferences
    extends BaseReferences<_$AppDatabase, $ContextsTable, ContextRow> {
  $$ContextsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WordContextsTable, List<WordContextRow>>
  _wordContextsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordContexts,
    aliasName: 'contexts__id__word_contexts__context_id',
  );

  $$WordContextsTableProcessedTableManager get wordContextsRefs {
    final manager = $$WordContextsTableTableManager(
      $_db,
      $_db.wordContexts,
    ).filter((f) => f.contextId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContextsTableFilterComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableFilterComposer({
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

  ColumnFilters<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wordContextsRefs(
    Expression<bool> Function($$WordContextsTableFilterComposer f) f,
  ) {
    final $$WordContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.contextId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordContextsTableFilterComposer(
            $db: $db,
            $table: $db.wordContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContextsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableOrderingComposer({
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

  ColumnOrderings<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nativeLang => $composableBuilder(
    column: $table.nativeLang,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> wordContextsRefs<T extends Object>(
    Expression<T> Function($$WordContextsTableAnnotationComposer a) f,
  ) {
    final $$WordContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.contextId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.wordContexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContextsTable,
          ContextRow,
          $$ContextsTableFilterComposer,
          $$ContextsTableOrderingComposer,
          $$ContextsTableAnnotationComposer,
          $$ContextsTableCreateCompanionBuilder,
          $$ContextsTableUpdateCompanionBuilder,
          (ContextRow, $$ContextsTableReferences),
          ContextRow,
          PrefetchHooks Function({bool wordContextsRefs})
        > {
  $$ContextsTableTableManager(_$AppDatabase db, $ContextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> studiedLang = const Value.absent(),
                Value<String> nativeLang = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> translation = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion(
                id: id,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                content: content,
                translation: translation,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String studiedLang,
                required String nativeLang,
                required String content,
                Value<String?> translation = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion.insert(
                id: id,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                content: content,
                translation: translation,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContextsTable, ContextRow>(table),
                  $$ContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (wordContextsRefs) db.wordContexts],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordContextsRefs)
                    await $_getPrefetchedDataByColumns<
                      ContextRow,
                      $ContextsTable,
                      WordContextRow,
                      $WordContextsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ContextsTableReferences
                          ._wordContextsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ContextsTableReferences(
                        db,
                        table,
                        p0,
                      ).wordContextsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'context_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContextsTable,
      ContextRow,
      $$ContextsTableFilterComposer,
      $$ContextsTableOrderingComposer,
      $$ContextsTableAnnotationComposer,
      $$ContextsTableCreateCompanionBuilder,
      $$ContextsTableUpdateCompanionBuilder,
      (ContextRow, $$ContextsTableReferences),
      ContextRow,
      PrefetchHooks Function({bool wordContextsRefs})
    >;
typedef $$WordContextsTableCreateCompanionBuilder =
    WordContextsCompanion Function({
      required String id,
      required String wordId,
      required String contextId,
      required String rangesJson,
      Value<int?> groupIndex,
      Value<int?> senseIndex,
      required bool matched,
      Value<int> rowid,
    });
typedef $$WordContextsTableUpdateCompanionBuilder =
    WordContextsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<String> contextId,
      Value<String> rangesJson,
      Value<int?> groupIndex,
      Value<int?> senseIndex,
      Value<bool> matched,
      Value<int> rowid,
    });

final class $$WordContextsTableReferences
    extends BaseReferences<_$AppDatabase, $WordContextsTable, WordContextRow> {
  $$WordContextsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_contexts__word_id__words__id');

  $$WordsTableProcessedTableManager get wordId {
    final $_column = $_itemColumn<String>('word_id')!;

    final manager = $$WordsTableTableManager(
      $_db,
      $_db.words,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContextsTable _contextIdTable(_$AppDatabase db) =>
      db.contexts.createAlias('word_contexts__context_id__contexts__id');

  $$ContextsTableProcessedTableManager get contextId {
    final $_column = $_itemColumn<String>('context_id')!;

    final manager = $$ContextsTableTableManager(
      $_db,
      $_db.contexts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contextIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WordContextsTableFilterComposer
    extends Composer<_$AppDatabase, $WordContextsTable> {
  $$WordContextsTableFilterComposer({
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

  ColumnFilters<String> get rangesJson => $composableBuilder(
    column: $table.rangesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupIndex => $composableBuilder(
    column: $table.groupIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get senseIndex => $composableBuilder(
    column: $table.senseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnFilters(column),
  );

  $$WordsTableFilterComposer get wordId {
    final $$WordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableFilterComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableFilterComposer get contextId {
    final $$ContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableFilterComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordContextsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordContextsTable> {
  $$WordContextsTableOrderingComposer({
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

  ColumnOrderings<String> get rangesJson => $composableBuilder(
    column: $table.rangesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupIndex => $composableBuilder(
    column: $table.groupIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get senseIndex => $composableBuilder(
    column: $table.senseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get matched => $composableBuilder(
    column: $table.matched,
    builder: (column) => ColumnOrderings(column),
  );

  $$WordsTableOrderingComposer get wordId {
    final $$WordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableOrderingComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableOrderingComposer get contextId {
    final $$ContextsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableOrderingComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordContextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordContextsTable> {
  $$WordContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rangesJson => $composableBuilder(
    column: $table.rangesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get groupIndex => $composableBuilder(
    column: $table.groupIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get senseIndex => $composableBuilder(
    column: $table.senseIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get matched =>
      $composableBuilder(column: $table.matched, builder: (column) => column);

  $$WordsTableAnnotationComposer get wordId {
    final $$WordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wordId,
      referencedTable: $db.words,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordsTableAnnotationComposer(
            $db: $db,
            $table: $db.words,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContextsTableAnnotationComposer get contextId {
    final $$ContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contextId,
      referencedTable: $db.contexts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContextsTableAnnotationComposer(
            $db: $db,
            $table: $db.contexts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WordContextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordContextsTable,
          WordContextRow,
          $$WordContextsTableFilterComposer,
          $$WordContextsTableOrderingComposer,
          $$WordContextsTableAnnotationComposer,
          $$WordContextsTableCreateCompanionBuilder,
          $$WordContextsTableUpdateCompanionBuilder,
          (WordContextRow, $$WordContextsTableReferences),
          WordContextRow,
          PrefetchHooks Function({bool wordId, bool contextId})
        > {
  $$WordContextsTableTableManager(_$AppDatabase db, $WordContextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> contextId = const Value.absent(),
                Value<String> rangesJson = const Value.absent(),
                Value<int?> groupIndex = const Value.absent(),
                Value<int?> senseIndex = const Value.absent(),
                Value<bool> matched = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordContextsCompanion(
                id: id,
                wordId: wordId,
                contextId: contextId,
                rangesJson: rangesJson,
                groupIndex: groupIndex,
                senseIndex: senseIndex,
                matched: matched,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String contextId,
                required String rangesJson,
                Value<int?> groupIndex = const Value.absent(),
                Value<int?> senseIndex = const Value.absent(),
                required bool matched,
                Value<int> rowid = const Value.absent(),
              }) => WordContextsCompanion.insert(
                id: id,
                wordId: wordId,
                contextId: contextId,
                rangesJson: rangesJson,
                groupIndex: groupIndex,
                senseIndex: senseIndex,
                matched: matched,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordContextsTable, WordContextRow>(table),
                  $$WordContextsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false, contextId = false}) {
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$WordContextsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordContextsTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (contextId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.contextId,
                        referencedTable: $$WordContextsTableReferences
                            ._contextIdTable(db),
                        referencedColumn: $$WordContextsTableReferences
                            ._contextIdTable(db)
                            .id,
                      ) as T;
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

typedef $$WordContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordContextsTable,
      WordContextRow,
      $$WordContextsTableFilterComposer,
      $$WordContextsTableOrderingComposer,
      $$WordContextsTableAnnotationComposer,
      $$WordContextsTableCreateCompanionBuilder,
      $$WordContextsTableUpdateCompanionBuilder,
      (WordContextRow, $$WordContextsTableReferences),
      WordContextRow,
      PrefetchHooks Function({bool wordId, bool contextId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$PipelineRunsTableTableManager get pipelineRuns =>
      $$PipelineRunsTableTableManager(_db, _db.pipelineRuns);
  $$PipelineStepsTableTableManager get pipelineSteps =>
      $$PipelineStepsTableTableManager(_db, _db.pipelineSteps);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$WordCategoriesTableTableManager get wordCategories =>
      $$WordCategoriesTableTableManager(_db, _db.wordCategories);
  $$ContextsTableTableManager get contexts =>
      $$ContextsTableTableManager(_db, _db.contexts);
  $$WordContextsTableTableManager get wordContexts =>
      $$WordContextsTableTableManager(_db, _db.wordContexts);
}
