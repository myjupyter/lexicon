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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
    studiedLang,
    nativeLang,
    groupsJson,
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
      ),
      lemmaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lemma_key'],
      ),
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
  final String studiedLang;
  final String nativeLang;
  final String? groupsJson;
  final String modelId;
  final int createdAt;
  const WordRow({
    required this.id,
    required this.enteredWord,
    this.lemma,
    this.lemmaKey,
    required this.studiedLang,
    required this.nativeLang,
    this.groupsJson,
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
    map['studied_lang'] = Variable<String>(studiedLang);
    map['native_lang'] = Variable<String>(nativeLang);
    if (!nullToAbsent || groupsJson != null) {
      map['groups_json'] = Variable<String>(groupsJson);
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
      studiedLang: Value(studiedLang),
      nativeLang: Value(nativeLang),
      groupsJson: groupsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(groupsJson),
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
      studiedLang: serializer.fromJson<String>(json['studiedLang']),
      nativeLang: serializer.fromJson<String>(json['nativeLang']),
      groupsJson: serializer.fromJson<String?>(json['groupsJson']),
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
      'studiedLang': serializer.toJson<String>(studiedLang),
      'nativeLang': serializer.toJson<String>(nativeLang),
      'groupsJson': serializer.toJson<String?>(groupsJson),
      'modelId': serializer.toJson<String>(modelId),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  WordRow copyWith({
    String? id,
    String? enteredWord,
    Value<String?> lemma = const Value.absent(),
    Value<String?> lemmaKey = const Value.absent(),
    String? studiedLang,
    String? nativeLang,
    Value<String?> groupsJson = const Value.absent(),
    String? modelId,
    int? createdAt,
  }) => WordRow(
    id: id ?? this.id,
    enteredWord: enteredWord ?? this.enteredWord,
    lemma: lemma.present ? lemma.value : this.lemma,
    lemmaKey: lemmaKey.present ? lemmaKey.value : this.lemmaKey,
    studiedLang: studiedLang ?? this.studiedLang,
    nativeLang: nativeLang ?? this.nativeLang,
    groupsJson: groupsJson.present ? groupsJson.value : this.groupsJson,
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
      studiedLang: data.studiedLang.present
          ? data.studiedLang.value
          : this.studiedLang,
      nativeLang: data.nativeLang.present
          ? data.nativeLang.value
          : this.nativeLang,
      groupsJson: data.groupsJson.present
          ? data.groupsJson.value
          : this.groupsJson,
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
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('groupsJson: $groupsJson, ')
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
    studiedLang,
    nativeLang,
    groupsJson,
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
          other.studiedLang == this.studiedLang &&
          other.nativeLang == this.nativeLang &&
          other.groupsJson == this.groupsJson &&
          other.modelId == this.modelId &&
          other.createdAt == this.createdAt);
}

class WordsCompanion extends UpdateCompanion<WordRow> {
  final Value<String> id;
  final Value<String> enteredWord;
  final Value<String?> lemma;
  final Value<String?> lemmaKey;
  final Value<String> studiedLang;
  final Value<String> nativeLang;
  final Value<String?> groupsJson;
  final Value<String> modelId;
  final Value<int> createdAt;
  final Value<int> rowid;
  const WordsCompanion({
    this.id = const Value.absent(),
    this.enteredWord = const Value.absent(),
    this.lemma = const Value.absent(),
    this.lemmaKey = const Value.absent(),
    this.studiedLang = const Value.absent(),
    this.nativeLang = const Value.absent(),
    this.groupsJson = const Value.absent(),
    this.modelId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsCompanion.insert({
    required String id,
    required String enteredWord,
    this.lemma = const Value.absent(),
    this.lemmaKey = const Value.absent(),
    required String studiedLang,
    required String nativeLang,
    this.groupsJson = const Value.absent(),
    required String modelId,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       enteredWord = Value(enteredWord),
       studiedLang = Value(studiedLang),
       nativeLang = Value(nativeLang),
       modelId = Value(modelId),
       createdAt = Value(createdAt);
  static Insertable<WordRow> custom({
    Expression<String>? id,
    Expression<String>? enteredWord,
    Expression<String>? lemma,
    Expression<String>? lemmaKey,
    Expression<String>? studiedLang,
    Expression<String>? nativeLang,
    Expression<String>? groupsJson,
    Expression<String>? modelId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (enteredWord != null) 'entered_word': enteredWord,
      if (lemma != null) 'lemma': lemma,
      if (lemmaKey != null) 'lemma_key': lemmaKey,
      if (studiedLang != null) 'studied_lang': studiedLang,
      if (nativeLang != null) 'native_lang': nativeLang,
      if (groupsJson != null) 'groups_json': groupsJson,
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
    Value<String>? studiedLang,
    Value<String>? nativeLang,
    Value<String?>? groupsJson,
    Value<String>? modelId,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return WordsCompanion(
      id: id ?? this.id,
      enteredWord: enteredWord ?? this.enteredWord,
      lemma: lemma ?? this.lemma,
      lemmaKey: lemmaKey ?? this.lemmaKey,
      studiedLang: studiedLang ?? this.studiedLang,
      nativeLang: nativeLang ?? this.nativeLang,
      groupsJson: groupsJson ?? this.groupsJson,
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
    if (studiedLang.present) {
      map['studied_lang'] = Variable<String>(studiedLang.value);
    }
    if (nativeLang.present) {
      map['native_lang'] = Variable<String>(nativeLang.value);
    }
    if (groupsJson.present) {
      map['groups_json'] = Variable<String>(groupsJson.value);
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
          ..write('studiedLang: $studiedLang, ')
          ..write('nativeLang: $nativeLang, ')
          ..write('groupsJson: $groupsJson, ')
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
    wordId,
    type,
    status,
    errorCode,
    suggestion,
    createdAt,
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
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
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
  RunRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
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
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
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
  final String wordId;
  final String type;
  final String status;
  final String? errorCode;
  final String? suggestion;
  final int createdAt;
  const RunRow({
    required this.id,
    required this.wordId,
    required this.type,
    required this.status,
    this.errorCode,
    this.suggestion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    if (!nullToAbsent || suggestion != null) {
      map['suggestion'] = Variable<String>(suggestion);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PipelineRunsCompanion toCompanion(bool nullToAbsent) {
    return PipelineRunsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      type: Value(type),
      status: Value(status),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      suggestion: suggestion == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestion),
      createdAt: Value(createdAt),
    );
  }

  factory RunRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunRow(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      suggestion: serializer.fromJson<String?>(json['suggestion']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'errorCode': serializer.toJson<String?>(errorCode),
      'suggestion': serializer.toJson<String?>(suggestion),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  RunRow copyWith({
    String? id,
    String? wordId,
    String? type,
    String? status,
    Value<String?> errorCode = const Value.absent(),
    Value<String?> suggestion = const Value.absent(),
    int? createdAt,
  }) => RunRow(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    type: type ?? this.type,
    status: status ?? this.status,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    suggestion: suggestion.present ? suggestion.value : this.suggestion,
    createdAt: createdAt ?? this.createdAt,
  );
  RunRow copyWithCompanion(PipelineRunsCompanion data) {
    return RunRow(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      suggestion: data.suggestion.present
          ? data.suggestion.value
          : this.suggestion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunRow(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('suggestion: $suggestion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, type, status, errorCode, suggestion, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunRow &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.type == this.type &&
          other.status == this.status &&
          other.errorCode == this.errorCode &&
          other.suggestion == this.suggestion &&
          other.createdAt == this.createdAt);
}

class PipelineRunsCompanion extends UpdateCompanion<RunRow> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> type;
  final Value<String> status;
  final Value<String?> errorCode;
  final Value<String?> suggestion;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PipelineRunsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.suggestion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PipelineRunsCompanion.insert({
    required String id,
    required String wordId,
    required String type,
    required String status,
    this.errorCode = const Value.absent(),
    this.suggestion = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       type = Value(type),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<RunRow> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? errorCode,
    Expression<String>? suggestion,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (errorCode != null) 'error_code': errorCode,
      if (suggestion != null) 'suggestion': suggestion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PipelineRunsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? type,
    Value<String>? status,
    Value<String?>? errorCode,
    Value<String?>? suggestion,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return PipelineRunsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      type: type ?? this.type,
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      suggestion: suggestion ?? this.suggestion,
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
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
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
    return (StringBuffer('PipelineRunsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('errorCode: $errorCode, ')
          ..write('suggestion: $suggestion, ')
          ..write('createdAt: $createdAt, ')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $PipelineRunsTable pipelineRuns = $PipelineRunsTable(this);
  late final $PipelineStepsTable pipelineSteps = $PipelineStepsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    pipelineRuns,
    pipelineSteps,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pipeline_runs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pipeline_runs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pipeline_steps', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WordsTableCreateCompanionBuilder = WordsCompanion Function({
  required String id,
  required String enteredWord,
  Value<String?> lemma,
  Value<String?> lemmaKey,
  required String studiedLang,
  required String nativeLang,
  Value<String?> groupsJson,
  required String modelId,
  required int createdAt,
  Value<int> rowid,
});
typedef $$WordsTableUpdateCompanionBuilder = WordsCompanion Function({
  Value<String> id,
  Value<String> enteredWord,
  Value<String?> lemma,
  Value<String?> lemmaKey,
  Value<String> studiedLang,
  Value<String> nativeLang,
  Value<String?> groupsJson,
  Value<String> modelId,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, WordRow> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PipelineRunsTable, List<RunRow>>
  _pipelineRunsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pipelineRuns,
    aliasName: 'words__id__pipeline_runs__word_id',
  );

  $$PipelineRunsTableProcessedTableManager get pipelineRunsRefs {
    final manager = $$PipelineRunsTableTableManager(
      $_db,
      $_db.pipelineRuns,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pipelineRunsRefsTable($_db));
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

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pipelineRunsRefs(
    Expression<bool> Function($$PipelineRunsTableFilterComposer f) f,
  ) {
    final $$PipelineRunsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pipelineRuns,
      getReferencedColumn: (t) => t.wordId,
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

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> pipelineRunsRefs<T extends Object>(
    Expression<T> Function($$PipelineRunsTableAnnotationComposer a) f,
  ) {
    final $$PipelineRunsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pipelineRuns,
      getReferencedColumn: (t) => t.wordId,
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
          PrefetchHooks Function({bool pipelineRunsRefs})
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
                Value<String> studiedLang = const Value.absent(),
                Value<String> nativeLang = const Value.absent(),
                Value<String?> groupsJson = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                groupsJson: groupsJson,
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
                required String studiedLang,
                required String nativeLang,
                Value<String?> groupsJson = const Value.absent(),
                required String modelId,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WordsCompanion.insert(
                id: id,
                enteredWord: enteredWord,
                lemma: lemma,
                lemmaKey: lemmaKey,
                studiedLang: studiedLang,
                nativeLang: nativeLang,
                groupsJson: groupsJson,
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
          prefetchHooksCallback: ({pipelineRunsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (pipelineRunsRefs) db.pipelineRuns],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pipelineRunsRefs)
                    await $_getPrefetchedDataByColumns<
                      WordRow,
                      $WordsTable,
                      RunRow,
                      $PipelineRunsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WordsTableReferences
                          ._pipelineRunsRefsTable(db),
                      managerFromTypedResult: (p0) => $$WordsTableReferences(
                        db,
                        table,
                        p0,
                      ).pipelineRunsRefs,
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
      PrefetchHooks Function({bool pipelineRunsRefs})
    >;
typedef $$PipelineRunsTableCreateCompanionBuilder =
    PipelineRunsCompanion Function({
      required String id,
      required String wordId,
      required String type,
      required String status,
      Value<String?> errorCode,
      Value<String?> suggestion,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$PipelineRunsTableUpdateCompanionBuilder =
    PipelineRunsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<String> type,
      Value<String> status,
      Value<String?> errorCode,
      Value<String?> suggestion,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $$PipelineRunsTableReferences
    extends BaseReferences<_$AppDatabase, $PipelineRunsTable, RunRow> {
  $$PipelineRunsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('pipeline_runs__word_id__words__id');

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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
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

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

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
          PrefetchHooks Function({bool wordId, bool pipelineStepsRefs})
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
                Value<String> wordId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PipelineRunsCompanion(
                id: id,
                wordId: wordId,
                type: type,
                status: status,
                errorCode: errorCode,
                suggestion: suggestion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String type,
                required String status,
                Value<String?> errorCode = const Value.absent(),
                Value<String?> suggestion = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PipelineRunsCompanion.insert(
                id: id,
                wordId: wordId,
                type: type,
                status: status,
                errorCode: errorCode,
                suggestion: suggestion,
                createdAt: createdAt,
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
          prefetchHooksCallback: ({wordId = false, pipelineStepsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (pipelineStepsRefs) db.pipelineSteps,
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
                    if (wordId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wordId,
                        referencedTable: $$PipelineRunsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$PipelineRunsTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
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
      PrefetchHooks Function({bool wordId, bool pipelineStepsRefs})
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$PipelineRunsTableTableManager get pipelineRuns =>
      $$PipelineRunsTableTableManager(_db, _db.pipelineRuns);
  $$PipelineStepsTableTableManager get pipelineSteps =>
      $$PipelineStepsTableTableManager(_db, _db.pipelineSteps);
}
