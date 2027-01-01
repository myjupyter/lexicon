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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isReadyMeta = const VerificationMeta(
    'isReady',
  );
  @override
  late final GeneratedColumn<bool> isReady = GeneratedColumn<bool>(
    'is_ready',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ready" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _searchKeyMeta = const VerificationMeta(
    'searchKey',
  );
  @override
  late final GeneratedColumn<String> searchKey = GeneratedColumn<String>(
    'search_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    updatedAt,
    deletedAt,
    isReady,
    searchKey,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('is_ready')) {
      context.handle(
        _isReadyMeta,
        isReady.isAcceptableOrUnknown(data['is_ready']!, _isReadyMeta),
      );
    }
    if (data.containsKey('search_key')) {
      context.handle(
        _searchKeyMeta,
        searchKey.isAcceptableOrUnknown(data['search_key']!, _searchKeyMeta),
      );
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
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      isReady: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ready'],
      )!,
      searchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_key'],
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
  final int updatedAt;
  final int? deletedAt;

  /// The lemma is known, so the id is stable across devices.
  final bool isReady;
  final String searchKey;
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
    required this.updatedAt,
    this.deletedAt,
    required this.isReady,
    required this.searchKey,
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
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['is_ready'] = Variable<bool>(isReady);
    map['search_key'] = Variable<String>(searchKey);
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
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isReady: Value(isReady),
      searchKey: Value(searchKey),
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
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      isReady: serializer.fromJson<bool>(json['isReady']),
      searchKey: serializer.fromJson<String>(json['searchKey']),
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
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'isReady': serializer.toJson<bool>(isReady),
      'searchKey': serializer.toJson<String>(searchKey),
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
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    bool? isReady,
    String? searchKey,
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
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isReady: isReady ?? this.isReady,
    searchKey: searchKey ?? this.searchKey,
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
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isReady: data.isReady.present ? data.isReady.value : this.isReady,
      searchKey: data.searchKey.present ? data.searchKey.value : this.searchKey,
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
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isReady: $isReady, ')
          ..write('searchKey: $searchKey')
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
    updatedAt,
    deletedAt,
    isReady,
    searchKey,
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
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.isReady == this.isReady &&
          other.searchKey == this.searchKey);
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
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<bool> isReady;
  final Value<String> searchKey;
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
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isReady = const Value.absent(),
    this.searchKey = const Value.absent(),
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
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.isReady = const Value.absent(),
    this.searchKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       enteredWord = Value(enteredWord),
       enteredKey = Value(enteredKey),
       studiedLang = Value(studiedLang),
       nativeLang = Value(nativeLang),
       modelId = Value(modelId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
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
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<bool>? isReady,
    Expression<String>? searchKey,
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
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isReady != null) 'is_ready': isReady,
      if (searchKey != null) 'search_key': searchKey,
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
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<bool>? isReady,
    Value<String>? searchKey,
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
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isReady: isReady ?? this.isReady,
      searchKey: searchKey ?? this.searchKey,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (isReady.present) {
      map['is_ready'] = Variable<bool>(isReady.value);
    }
    if (searchKey.present) {
      map['search_key'] = Variable<String>(searchKey.value);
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
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isReady: $isReady, ')
          ..write('searchKey: $searchKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SensesTable extends Senses with TableInfo<$SensesTable, SenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _translationsJsonMeta = const VerificationMeta(
    'translationsJson',
  );
  @override
  late final GeneratedColumn<String> translationsJson = GeneratedColumn<String>(
    'translations_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grammarMeta = const VerificationMeta(
    'grammar',
  );
  @override
  late final GeneratedColumn<String> grammar = GeneratedColumn<String>(
    'grammar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examplesJsonMeta = const VerificationMeta(
    'examplesJson',
  );
  @override
  late final GeneratedColumn<String> examplesJson = GeneratedColumn<String>(
    'examples_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLearningMeta = const VerificationMeta(
    'isLearning',
  );
  @override
  late final GeneratedColumn<bool> isLearning = GeneratedColumn<bool>(
    'is_learning',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_learning" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fullStreakMeta = const VerificationMeta(
    'fullStreak',
  );
  @override
  late final GeneratedColumn<int> fullStreak = GeneratedColumn<int>(
    'full_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastScoredDayMeta = const VerificationMeta(
    'lastScoredDay',
  );
  @override
  late final GeneratedColumn<int> lastScoredDay = GeneratedColumn<int>(
    'last_scored_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<int> learnedAt = GeneratedColumn<int>(
    'learned_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    groupId,
    partOfSpeech,
    position,
    translationsJson,
    meaning,
    grammar,
    examplesJson,
    isLearning,
    score,
    fullStreak,
    dueDay,
    lastScoredDay,
    learnedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'senses';
  @override
  VerificationContext validateIntegrity(
    Insertable<SenseRow> instance, {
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
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_partOfSpeechMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('translations_json')) {
      context.handle(
        _translationsJsonMeta,
        translationsJson.isAcceptableOrUnknown(
          data['translations_json']!,
          _translationsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationsJsonMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    if (data.containsKey('grammar')) {
      context.handle(
        _grammarMeta,
        grammar.isAcceptableOrUnknown(data['grammar']!, _grammarMeta),
      );
    } else if (isInserting) {
      context.missing(_grammarMeta);
    }
    if (data.containsKey('examples_json')) {
      context.handle(
        _examplesJsonMeta,
        examplesJson.isAcceptableOrUnknown(
          data['examples_json']!,
          _examplesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_examplesJsonMeta);
    }
    if (data.containsKey('is_learning')) {
      context.handle(
        _isLearningMeta,
        isLearning.isAcceptableOrUnknown(data['is_learning']!, _isLearningMeta),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('full_streak')) {
      context.handle(
        _fullStreakMeta,
        fullStreak.isAcceptableOrUnknown(data['full_streak']!, _fullStreakMeta),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('last_scored_day')) {
      context.handle(
        _lastScoredDayMeta,
        lastScoredDay.isAcceptableOrUnknown(
          data['last_scored_day']!,
          _lastScoredDayMeta,
        ),
      );
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      translationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translations_json'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
      grammar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grammar'],
      )!,
      examplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples_json'],
      )!,
      isLearning: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_learning'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      )!,
      fullStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}full_streak'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      lastScoredDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_scored_day'],
      ),
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learned_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SensesTable createAlias(String alias) {
    return $SensesTable(attachedDatabase, alias);
  }
}

class SenseRow extends DataClass implements Insertable<SenseRow> {
  final String id;
  final String wordId;
  final String groupId;
  final String partOfSpeech;
  final int position;
  final String translationsJson;
  final String meaning;
  final String grammar;
  final String examplesJson;
  final bool isLearning;
  final int score;
  final int fullStreak;
  final int? dueDay;
  final int? lastScoredDay;
  final int? learnedAt;
  final int updatedAt;
  const SenseRow({
    required this.id,
    required this.wordId,
    required this.groupId,
    required this.partOfSpeech,
    required this.position,
    required this.translationsJson,
    required this.meaning,
    required this.grammar,
    required this.examplesJson,
    required this.isLearning,
    required this.score,
    required this.fullStreak,
    this.dueDay,
    this.lastScoredDay,
    this.learnedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['group_id'] = Variable<String>(groupId);
    map['part_of_speech'] = Variable<String>(partOfSpeech);
    map['position'] = Variable<int>(position);
    map['translations_json'] = Variable<String>(translationsJson);
    map['meaning'] = Variable<String>(meaning);
    map['grammar'] = Variable<String>(grammar);
    map['examples_json'] = Variable<String>(examplesJson);
    map['is_learning'] = Variable<bool>(isLearning);
    map['score'] = Variable<int>(score);
    map['full_streak'] = Variable<int>(fullStreak);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || lastScoredDay != null) {
      map['last_scored_day'] = Variable<int>(lastScoredDay);
    }
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<int>(learnedAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SensesCompanion toCompanion(bool nullToAbsent) {
    return SensesCompanion(
      id: Value(id),
      wordId: Value(wordId),
      groupId: Value(groupId),
      partOfSpeech: Value(partOfSpeech),
      position: Value(position),
      translationsJson: Value(translationsJson),
      meaning: Value(meaning),
      grammar: Value(grammar),
      examplesJson: Value(examplesJson),
      isLearning: Value(isLearning),
      score: Value(score),
      fullStreak: Value(fullStreak),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      lastScoredDay: lastScoredDay == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScoredDay),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenseRow(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      groupId: serializer.fromJson<String>(json['groupId']),
      partOfSpeech: serializer.fromJson<String>(json['partOfSpeech']),
      position: serializer.fromJson<int>(json['position']),
      translationsJson: serializer.fromJson<String>(json['translationsJson']),
      meaning: serializer.fromJson<String>(json['meaning']),
      grammar: serializer.fromJson<String>(json['grammar']),
      examplesJson: serializer.fromJson<String>(json['examplesJson']),
      isLearning: serializer.fromJson<bool>(json['isLearning']),
      score: serializer.fromJson<int>(json['score']),
      fullStreak: serializer.fromJson<int>(json['fullStreak']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      lastScoredDay: serializer.fromJson<int?>(json['lastScoredDay']),
      learnedAt: serializer.fromJson<int?>(json['learnedAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'groupId': serializer.toJson<String>(groupId),
      'partOfSpeech': serializer.toJson<String>(partOfSpeech),
      'position': serializer.toJson<int>(position),
      'translationsJson': serializer.toJson<String>(translationsJson),
      'meaning': serializer.toJson<String>(meaning),
      'grammar': serializer.toJson<String>(grammar),
      'examplesJson': serializer.toJson<String>(examplesJson),
      'isLearning': serializer.toJson<bool>(isLearning),
      'score': serializer.toJson<int>(score),
      'fullStreak': serializer.toJson<int>(fullStreak),
      'dueDay': serializer.toJson<int?>(dueDay),
      'lastScoredDay': serializer.toJson<int?>(lastScoredDay),
      'learnedAt': serializer.toJson<int?>(learnedAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SenseRow copyWith({
    String? id,
    String? wordId,
    String? groupId,
    String? partOfSpeech,
    int? position,
    String? translationsJson,
    String? meaning,
    String? grammar,
    String? examplesJson,
    bool? isLearning,
    int? score,
    int? fullStreak,
    Value<int?> dueDay = const Value.absent(),
    Value<int?> lastScoredDay = const Value.absent(),
    Value<int?> learnedAt = const Value.absent(),
    int? updatedAt,
  }) => SenseRow(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    groupId: groupId ?? this.groupId,
    partOfSpeech: partOfSpeech ?? this.partOfSpeech,
    position: position ?? this.position,
    translationsJson: translationsJson ?? this.translationsJson,
    meaning: meaning ?? this.meaning,
    grammar: grammar ?? this.grammar,
    examplesJson: examplesJson ?? this.examplesJson,
    isLearning: isLearning ?? this.isLearning,
    score: score ?? this.score,
    fullStreak: fullStreak ?? this.fullStreak,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    lastScoredDay: lastScoredDay.present
        ? lastScoredDay.value
        : this.lastScoredDay,
    learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SenseRow copyWithCompanion(SensesCompanion data) {
    return SenseRow(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      position: data.position.present ? data.position.value : this.position,
      translationsJson: data.translationsJson.present
          ? data.translationsJson.value
          : this.translationsJson,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
      grammar: data.grammar.present ? data.grammar.value : this.grammar,
      examplesJson: data.examplesJson.present
          ? data.examplesJson.value
          : this.examplesJson,
      isLearning: data.isLearning.present
          ? data.isLearning.value
          : this.isLearning,
      score: data.score.present ? data.score.value : this.score,
      fullStreak: data.fullStreak.present
          ? data.fullStreak.value
          : this.fullStreak,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      lastScoredDay: data.lastScoredDay.present
          ? data.lastScoredDay.value
          : this.lastScoredDay,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SenseRow(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('groupId: $groupId, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('position: $position, ')
          ..write('translationsJson: $translationsJson, ')
          ..write('meaning: $meaning, ')
          ..write('grammar: $grammar, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('isLearning: $isLearning, ')
          ..write('score: $score, ')
          ..write('fullStreak: $fullStreak, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastScoredDay: $lastScoredDay, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    groupId,
    partOfSpeech,
    position,
    translationsJson,
    meaning,
    grammar,
    examplesJson,
    isLearning,
    score,
    fullStreak,
    dueDay,
    lastScoredDay,
    learnedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenseRow &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.groupId == this.groupId &&
          other.partOfSpeech == this.partOfSpeech &&
          other.position == this.position &&
          other.translationsJson == this.translationsJson &&
          other.meaning == this.meaning &&
          other.grammar == this.grammar &&
          other.examplesJson == this.examplesJson &&
          other.isLearning == this.isLearning &&
          other.score == this.score &&
          other.fullStreak == this.fullStreak &&
          other.dueDay == this.dueDay &&
          other.lastScoredDay == this.lastScoredDay &&
          other.learnedAt == this.learnedAt &&
          other.updatedAt == this.updatedAt);
}

class SensesCompanion extends UpdateCompanion<SenseRow> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> groupId;
  final Value<String> partOfSpeech;
  final Value<int> position;
  final Value<String> translationsJson;
  final Value<String> meaning;
  final Value<String> grammar;
  final Value<String> examplesJson;
  final Value<bool> isLearning;
  final Value<int> score;
  final Value<int> fullStreak;
  final Value<int?> dueDay;
  final Value<int?> lastScoredDay;
  final Value<int?> learnedAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SensesCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.position = const Value.absent(),
    this.translationsJson = const Value.absent(),
    this.meaning = const Value.absent(),
    this.grammar = const Value.absent(),
    this.examplesJson = const Value.absent(),
    this.isLearning = const Value.absent(),
    this.score = const Value.absent(),
    this.fullStreak = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.lastScoredDay = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SensesCompanion.insert({
    required String id,
    required String wordId,
    required String groupId,
    required String partOfSpeech,
    required int position,
    required String translationsJson,
    required String meaning,
    required String grammar,
    required String examplesJson,
    this.isLearning = const Value.absent(),
    this.score = const Value.absent(),
    this.fullStreak = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.lastScoredDay = const Value.absent(),
    this.learnedAt = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       groupId = Value(groupId),
       partOfSpeech = Value(partOfSpeech),
       position = Value(position),
       translationsJson = Value(translationsJson),
       meaning = Value(meaning),
       grammar = Value(grammar),
       examplesJson = Value(examplesJson),
       updatedAt = Value(updatedAt);
  static Insertable<SenseRow> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? groupId,
    Expression<String>? partOfSpeech,
    Expression<int>? position,
    Expression<String>? translationsJson,
    Expression<String>? meaning,
    Expression<String>? grammar,
    Expression<String>? examplesJson,
    Expression<bool>? isLearning,
    Expression<int>? score,
    Expression<int>? fullStreak,
    Expression<int>? dueDay,
    Expression<int>? lastScoredDay,
    Expression<int>? learnedAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (groupId != null) 'group_id': groupId,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (position != null) 'position': position,
      if (translationsJson != null) 'translations_json': translationsJson,
      if (meaning != null) 'meaning': meaning,
      if (grammar != null) 'grammar': grammar,
      if (examplesJson != null) 'examples_json': examplesJson,
      if (isLearning != null) 'is_learning': isLearning,
      if (score != null) 'score': score,
      if (fullStreak != null) 'full_streak': fullStreak,
      if (dueDay != null) 'due_day': dueDay,
      if (lastScoredDay != null) 'last_scored_day': lastScoredDay,
      if (learnedAt != null) 'learned_at': learnedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SensesCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? groupId,
    Value<String>? partOfSpeech,
    Value<int>? position,
    Value<String>? translationsJson,
    Value<String>? meaning,
    Value<String>? grammar,
    Value<String>? examplesJson,
    Value<bool>? isLearning,
    Value<int>? score,
    Value<int>? fullStreak,
    Value<int?>? dueDay,
    Value<int?>? lastScoredDay,
    Value<int?>? learnedAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SensesCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      groupId: groupId ?? this.groupId,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      position: position ?? this.position,
      translationsJson: translationsJson ?? this.translationsJson,
      meaning: meaning ?? this.meaning,
      grammar: grammar ?? this.grammar,
      examplesJson: examplesJson ?? this.examplesJson,
      isLearning: isLearning ?? this.isLearning,
      score: score ?? this.score,
      fullStreak: fullStreak ?? this.fullStreak,
      dueDay: dueDay ?? this.dueDay,
      lastScoredDay: lastScoredDay ?? this.lastScoredDay,
      learnedAt: learnedAt ?? this.learnedAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (translationsJson.present) {
      map['translations_json'] = Variable<String>(translationsJson.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    if (grammar.present) {
      map['grammar'] = Variable<String>(grammar.value);
    }
    if (examplesJson.present) {
      map['examples_json'] = Variable<String>(examplesJson.value);
    }
    if (isLearning.present) {
      map['is_learning'] = Variable<bool>(isLearning.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (fullStreak.present) {
      map['full_streak'] = Variable<int>(fullStreak.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (lastScoredDay.present) {
      map['last_scored_day'] = Variable<int>(lastScoredDay.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<int>(learnedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensesCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('groupId: $groupId, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('position: $position, ')
          ..write('translationsJson: $translationsJson, ')
          ..write('meaning: $meaning, ')
          ..write('grammar: $grammar, ')
          ..write('examplesJson: $examplesJson, ')
          ..write('isLearning: $isLearning, ')
          ..write('score: $score, ')
          ..write('fullStreak: $fullStreak, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastScoredDay: $lastScoredDay, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('updatedAt: $updatedAt, ')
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    language,
    nameKey,
    icon,
    createdAt,
    updatedAt,
    deletedAt,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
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
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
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
  final int updatedAt;
  final int? deletedAt;
  const CategoryRow({
    required this.id,
    required this.name,
    required this.language,
    required this.nameKey,
    this.icon,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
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
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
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
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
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
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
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
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? name,
    String? language,
    String? nameKey,
    Value<String?> icon = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    language: language ?? this.language,
    nameKey: nameKey ?? this.nameKey,
    icon: icon.present ? icon.value : this.icon,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      language: data.language.present ? data.language.value : this.language,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      icon: data.icon.present ? data.icon.value : this.icon,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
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
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    language,
    nameKey,
    icon,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.language == this.language &&
          other.nameKey == this.nameKey &&
          other.icon == this.icon &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> language;
  final Value<String> nameKey;
  final Value<String?> icon;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.language = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.icon = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String language,
    required String nameKey,
    this.icon = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       language = Value(language),
       nameKey = Value(nameKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? language,
    Expression<String>? nameKey,
    Expression<String>? icon,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (language != null) 'language': language,
      if (nameKey != null) 'name_key': nameKey,
      if (icon != null) 'icon': icon,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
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
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      nameKey: nameKey ?? this.nameKey,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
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
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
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
  static const VerificationMeta _senseIdMeta = const VerificationMeta(
    'senseId',
  );
  @override
  late final GeneratedColumn<String> senseId = GeneratedColumn<String>(
    'sense_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES senses (id) ON DELETE SET NULL',
    ),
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
    senseId,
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
    if (data.containsKey('sense_id')) {
      context.handle(
        _senseIdMeta,
        senseId.isAcceptableOrUnknown(data['sense_id']!, _senseIdMeta),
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
      senseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sense_id'],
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
  final String? senseId;
  final bool matched;
  const WordContextRow({
    required this.id,
    required this.wordId,
    required this.contextId,
    required this.rangesJson,
    this.senseId,
    required this.matched,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['context_id'] = Variable<String>(contextId);
    map['ranges_json'] = Variable<String>(rangesJson);
    if (!nullToAbsent || senseId != null) {
      map['sense_id'] = Variable<String>(senseId);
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
      senseId: senseId == null && nullToAbsent
          ? const Value.absent()
          : Value(senseId),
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
      senseId: serializer.fromJson<String?>(json['senseId']),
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
      'senseId': serializer.toJson<String?>(senseId),
      'matched': serializer.toJson<bool>(matched),
    };
  }

  WordContextRow copyWith({
    String? id,
    String? wordId,
    String? contextId,
    String? rangesJson,
    Value<String?> senseId = const Value.absent(),
    bool? matched,
  }) => WordContextRow(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    contextId: contextId ?? this.contextId,
    rangesJson: rangesJson ?? this.rangesJson,
    senseId: senseId.present ? senseId.value : this.senseId,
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
      senseId: data.senseId.present ? data.senseId.value : this.senseId,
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
          ..write('senseId: $senseId, ')
          ..write('matched: $matched')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wordId, contextId, rangesJson, senseId, matched);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordContextRow &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.contextId == this.contextId &&
          other.rangesJson == this.rangesJson &&
          other.senseId == this.senseId &&
          other.matched == this.matched);
}

class WordContextsCompanion extends UpdateCompanion<WordContextRow> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> contextId;
  final Value<String> rangesJson;
  final Value<String?> senseId;
  final Value<bool> matched;
  final Value<int> rowid;
  const WordContextsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.contextId = const Value.absent(),
    this.rangesJson = const Value.absent(),
    this.senseId = const Value.absent(),
    this.matched = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordContextsCompanion.insert({
    required String id,
    required String wordId,
    required String contextId,
    required String rangesJson,
    this.senseId = const Value.absent(),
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
    Expression<String>? senseId,
    Expression<bool>? matched,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (contextId != null) 'context_id': contextId,
      if (rangesJson != null) 'ranges_json': rangesJson,
      if (senseId != null) 'sense_id': senseId,
      if (matched != null) 'matched': matched,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordContextsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? contextId,
    Value<String>? rangesJson,
    Value<String?>? senseId,
    Value<bool>? matched,
    Value<int>? rowid,
  }) {
    return WordContextsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      contextId: contextId ?? this.contextId,
      rangesJson: rangesJson ?? this.rangesJson,
      senseId: senseId ?? this.senseId,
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
    if (senseId.present) {
      map['sense_id'] = Variable<String>(senseId.value);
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
          ..write('senseId: $senseId, ')
          ..write('matched: $matched, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordProgressEntriesTable extends WordProgressEntries
    with TableInfo<$WordProgressEntriesTable, WordProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordProgressEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _halfPointsMeta = const VerificationMeta(
    'halfPoints',
  );
  @override
  late final GeneratedColumn<int> halfPoints = GeneratedColumn<int>(
    'half_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullStreakMeta = const VerificationMeta(
    'fullStreak',
  );
  @override
  late final GeneratedColumn<int> fullStreak = GeneratedColumn<int>(
    'full_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastScoredDayMeta = const VerificationMeta(
    'lastScoredDay',
  );
  @override
  late final GeneratedColumn<int> lastScoredDay = GeneratedColumn<int>(
    'last_scored_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnedAtMeta = const VerificationMeta(
    'learnedAt',
  );
  @override
  late final GeneratedColumn<int> learnedAt = GeneratedColumn<int>(
    'learned_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    wordId,
    exerciseType,
    halfPoints,
    fullStreak,
    dueDay,
    lastScoredDay,
    learnedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordProgressRow> instance, {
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
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseTypeMeta);
    }
    if (data.containsKey('half_points')) {
      context.handle(
        _halfPointsMeta,
        halfPoints.isAcceptableOrUnknown(data['half_points']!, _halfPointsMeta),
      );
    } else if (isInserting) {
      context.missing(_halfPointsMeta);
    }
    if (data.containsKey('full_streak')) {
      context.handle(
        _fullStreakMeta,
        fullStreak.isAcceptableOrUnknown(data['full_streak']!, _fullStreakMeta),
      );
    } else if (isInserting) {
      context.missing(_fullStreakMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('last_scored_day')) {
      context.handle(
        _lastScoredDayMeta,
        lastScoredDay.isAcceptableOrUnknown(
          data['last_scored_day']!,
          _lastScoredDayMeta,
        ),
      );
    }
    if (data.containsKey('learned_at')) {
      context.handle(
        _learnedAtMeta,
        learnedAt.isAcceptableOrUnknown(data['learned_at']!, _learnedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wordId, exerciseType};
  @override
  WordProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordProgressRow(
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      halfPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}half_points'],
      )!,
      fullStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}full_streak'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      lastScoredDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_scored_day'],
      ),
      learnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learned_at'],
      ),
    );
  }

  @override
  $WordProgressEntriesTable createAlias(String alias) {
    return $WordProgressEntriesTable(attachedDatabase, alias);
  }
}

class WordProgressRow extends DataClass implements Insertable<WordProgressRow> {
  final String wordId;
  final String exerciseType;
  final int halfPoints;
  final int fullStreak;
  final int dueDay;
  final int? lastScoredDay;
  final int? learnedAt;
  const WordProgressRow({
    required this.wordId,
    required this.exerciseType,
    required this.halfPoints,
    required this.fullStreak,
    required this.dueDay,
    this.lastScoredDay,
    this.learnedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word_id'] = Variable<String>(wordId);
    map['exercise_type'] = Variable<String>(exerciseType);
    map['half_points'] = Variable<int>(halfPoints);
    map['full_streak'] = Variable<int>(fullStreak);
    map['due_day'] = Variable<int>(dueDay);
    if (!nullToAbsent || lastScoredDay != null) {
      map['last_scored_day'] = Variable<int>(lastScoredDay);
    }
    if (!nullToAbsent || learnedAt != null) {
      map['learned_at'] = Variable<int>(learnedAt);
    }
    return map;
  }

  WordProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return WordProgressEntriesCompanion(
      wordId: Value(wordId),
      exerciseType: Value(exerciseType),
      halfPoints: Value(halfPoints),
      fullStreak: Value(fullStreak),
      dueDay: Value(dueDay),
      lastScoredDay: lastScoredDay == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScoredDay),
      learnedAt: learnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(learnedAt),
    );
  }

  factory WordProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordProgressRow(
      wordId: serializer.fromJson<String>(json['wordId']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      halfPoints: serializer.fromJson<int>(json['halfPoints']),
      fullStreak: serializer.fromJson<int>(json['fullStreak']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      lastScoredDay: serializer.fromJson<int?>(json['lastScoredDay']),
      learnedAt: serializer.fromJson<int?>(json['learnedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wordId': serializer.toJson<String>(wordId),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'halfPoints': serializer.toJson<int>(halfPoints),
      'fullStreak': serializer.toJson<int>(fullStreak),
      'dueDay': serializer.toJson<int>(dueDay),
      'lastScoredDay': serializer.toJson<int?>(lastScoredDay),
      'learnedAt': serializer.toJson<int?>(learnedAt),
    };
  }

  WordProgressRow copyWith({
    String? wordId,
    String? exerciseType,
    int? halfPoints,
    int? fullStreak,
    int? dueDay,
    Value<int?> lastScoredDay = const Value.absent(),
    Value<int?> learnedAt = const Value.absent(),
  }) => WordProgressRow(
    wordId: wordId ?? this.wordId,
    exerciseType: exerciseType ?? this.exerciseType,
    halfPoints: halfPoints ?? this.halfPoints,
    fullStreak: fullStreak ?? this.fullStreak,
    dueDay: dueDay ?? this.dueDay,
    lastScoredDay: lastScoredDay.present
        ? lastScoredDay.value
        : this.lastScoredDay,
    learnedAt: learnedAt.present ? learnedAt.value : this.learnedAt,
  );
  WordProgressRow copyWithCompanion(WordProgressEntriesCompanion data) {
    return WordProgressRow(
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      halfPoints: data.halfPoints.present
          ? data.halfPoints.value
          : this.halfPoints,
      fullStreak: data.fullStreak.present
          ? data.fullStreak.value
          : this.fullStreak,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      lastScoredDay: data.lastScoredDay.present
          ? data.lastScoredDay.value
          : this.lastScoredDay,
      learnedAt: data.learnedAt.present ? data.learnedAt.value : this.learnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordProgressRow(')
          ..write('wordId: $wordId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('halfPoints: $halfPoints, ')
          ..write('fullStreak: $fullStreak, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastScoredDay: $lastScoredDay, ')
          ..write('learnedAt: $learnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    wordId,
    exerciseType,
    halfPoints,
    fullStreak,
    dueDay,
    lastScoredDay,
    learnedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordProgressRow &&
          other.wordId == this.wordId &&
          other.exerciseType == this.exerciseType &&
          other.halfPoints == this.halfPoints &&
          other.fullStreak == this.fullStreak &&
          other.dueDay == this.dueDay &&
          other.lastScoredDay == this.lastScoredDay &&
          other.learnedAt == this.learnedAt);
}

class WordProgressEntriesCompanion extends UpdateCompanion<WordProgressRow> {
  final Value<String> wordId;
  final Value<String> exerciseType;
  final Value<int> halfPoints;
  final Value<int> fullStreak;
  final Value<int> dueDay;
  final Value<int?> lastScoredDay;
  final Value<int?> learnedAt;
  final Value<int> rowid;
  const WordProgressEntriesCompanion({
    this.wordId = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.halfPoints = const Value.absent(),
    this.fullStreak = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.lastScoredDay = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordProgressEntriesCompanion.insert({
    required String wordId,
    required String exerciseType,
    required int halfPoints,
    required int fullStreak,
    required int dueDay,
    this.lastScoredDay = const Value.absent(),
    this.learnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : wordId = Value(wordId),
       exerciseType = Value(exerciseType),
       halfPoints = Value(halfPoints),
       fullStreak = Value(fullStreak),
       dueDay = Value(dueDay);
  static Insertable<WordProgressRow> custom({
    Expression<String>? wordId,
    Expression<String>? exerciseType,
    Expression<int>? halfPoints,
    Expression<int>? fullStreak,
    Expression<int>? dueDay,
    Expression<int>? lastScoredDay,
    Expression<int>? learnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wordId != null) 'word_id': wordId,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (halfPoints != null) 'half_points': halfPoints,
      if (fullStreak != null) 'full_streak': fullStreak,
      if (dueDay != null) 'due_day': dueDay,
      if (lastScoredDay != null) 'last_scored_day': lastScoredDay,
      if (learnedAt != null) 'learned_at': learnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordProgressEntriesCompanion copyWith({
    Value<String>? wordId,
    Value<String>? exerciseType,
    Value<int>? halfPoints,
    Value<int>? fullStreak,
    Value<int>? dueDay,
    Value<int?>? lastScoredDay,
    Value<int?>? learnedAt,
    Value<int>? rowid,
  }) {
    return WordProgressEntriesCompanion(
      wordId: wordId ?? this.wordId,
      exerciseType: exerciseType ?? this.exerciseType,
      halfPoints: halfPoints ?? this.halfPoints,
      fullStreak: fullStreak ?? this.fullStreak,
      dueDay: dueDay ?? this.dueDay,
      lastScoredDay: lastScoredDay ?? this.lastScoredDay,
      learnedAt: learnedAt ?? this.learnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wordId.present) {
      map['word_id'] = Variable<String>(wordId.value);
    }
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (halfPoints.present) {
      map['half_points'] = Variable<int>(halfPoints.value);
    }
    if (fullStreak.present) {
      map['full_streak'] = Variable<int>(fullStreak.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (lastScoredDay.present) {
      map['last_scored_day'] = Variable<int>(lastScoredDay.value);
    }
    if (learnedAt.present) {
      map['learned_at'] = Variable<int>(learnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordProgressEntriesCompanion(')
          ..write('wordId: $wordId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('halfPoints: $halfPoints, ')
          ..write('fullStreak: $fullStreak, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastScoredDay: $lastScoredDay, ')
          ..write('learnedAt: $learnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewEventsTable extends ReviewEvents
    with TableInfo<$ReviewEventsTable, ReviewEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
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
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreHalvesMeta = const VerificationMeta(
    'scoreHalves',
  );
  @override
  late final GeneratedColumn<int> scoreHalves = GeneratedColumn<int>(
    'score_halves',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _halfPointsBeforeMeta = const VerificationMeta(
    'halfPointsBefore',
  );
  @override
  late final GeneratedColumn<int> halfPointsBefore = GeneratedColumn<int>(
    'half_points_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _halfPointsAfterMeta = const VerificationMeta(
    'halfPointsAfter',
  );
  @override
  late final GeneratedColumn<int> halfPointsAfter = GeneratedColumn<int>(
    'half_points_after',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCheckMeta = const VerificationMeta(
    'isCheck',
  );
  @override
  late final GeneratedColumn<bool> isCheck = GeneratedColumn<bool>(
    'is_check',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_check" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wordId,
    exerciseType,
    createdAt,
    result,
    scoreHalves,
    halfPointsBefore,
    halfPointsAfter,
    mode,
    isCheck,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewEventRow> instance, {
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
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseTypeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('score_halves')) {
      context.handle(
        _scoreHalvesMeta,
        scoreHalves.isAcceptableOrUnknown(
          data['score_halves']!,
          _scoreHalvesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scoreHalvesMeta);
    }
    if (data.containsKey('half_points_before')) {
      context.handle(
        _halfPointsBeforeMeta,
        halfPointsBefore.isAcceptableOrUnknown(
          data['half_points_before']!,
          _halfPointsBeforeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_halfPointsBeforeMeta);
    }
    if (data.containsKey('half_points_after')) {
      context.handle(
        _halfPointsAfterMeta,
        halfPointsAfter.isAcceptableOrUnknown(
          data['half_points_after']!,
          _halfPointsAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_halfPointsAfterMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('is_check')) {
      context.handle(
        _isCheckMeta,
        isCheck.isAcceptableOrUnknown(data['is_check']!, _isCheckMeta),
      );
    } else if (isInserting) {
      context.missing(_isCheckMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word_id'],
      )!,
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      scoreHalves: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_halves'],
      )!,
      halfPointsBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}half_points_before'],
      )!,
      halfPointsAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}half_points_after'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      ),
      isCheck: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_check'],
      )!,
    );
  }

  @override
  $ReviewEventsTable createAlias(String alias) {
    return $ReviewEventsTable(attachedDatabase, alias);
  }
}

class ReviewEventRow extends DataClass implements Insertable<ReviewEventRow> {
  final String id;
  final String wordId;
  final String exerciseType;
  final int createdAt;
  final String result;
  final int scoreHalves;
  final int halfPointsBefore;
  final int halfPointsAfter;
  final String? mode;
  final bool isCheck;
  const ReviewEventRow({
    required this.id,
    required this.wordId,
    required this.exerciseType,
    required this.createdAt,
    required this.result,
    required this.scoreHalves,
    required this.halfPointsBefore,
    required this.halfPointsAfter,
    this.mode,
    required this.isCheck,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['word_id'] = Variable<String>(wordId);
    map['exercise_type'] = Variable<String>(exerciseType);
    map['created_at'] = Variable<int>(createdAt);
    map['result'] = Variable<String>(result);
    map['score_halves'] = Variable<int>(scoreHalves);
    map['half_points_before'] = Variable<int>(halfPointsBefore);
    map['half_points_after'] = Variable<int>(halfPointsAfter);
    if (!nullToAbsent || mode != null) {
      map['mode'] = Variable<String>(mode);
    }
    map['is_check'] = Variable<bool>(isCheck);
    return map;
  }

  ReviewEventsCompanion toCompanion(bool nullToAbsent) {
    return ReviewEventsCompanion(
      id: Value(id),
      wordId: Value(wordId),
      exerciseType: Value(exerciseType),
      createdAt: Value(createdAt),
      result: Value(result),
      scoreHalves: Value(scoreHalves),
      halfPointsBefore: Value(halfPointsBefore),
      halfPointsAfter: Value(halfPointsAfter),
      mode: mode == null && nullToAbsent ? const Value.absent() : Value(mode),
      isCheck: Value(isCheck),
    );
  }

  factory ReviewEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewEventRow(
      id: serializer.fromJson<String>(json['id']),
      wordId: serializer.fromJson<String>(json['wordId']),
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      result: serializer.fromJson<String>(json['result']),
      scoreHalves: serializer.fromJson<int>(json['scoreHalves']),
      halfPointsBefore: serializer.fromJson<int>(json['halfPointsBefore']),
      halfPointsAfter: serializer.fromJson<int>(json['halfPointsAfter']),
      mode: serializer.fromJson<String?>(json['mode']),
      isCheck: serializer.fromJson<bool>(json['isCheck']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wordId': serializer.toJson<String>(wordId),
      'exerciseType': serializer.toJson<String>(exerciseType),
      'createdAt': serializer.toJson<int>(createdAt),
      'result': serializer.toJson<String>(result),
      'scoreHalves': serializer.toJson<int>(scoreHalves),
      'halfPointsBefore': serializer.toJson<int>(halfPointsBefore),
      'halfPointsAfter': serializer.toJson<int>(halfPointsAfter),
      'mode': serializer.toJson<String?>(mode),
      'isCheck': serializer.toJson<bool>(isCheck),
    };
  }

  ReviewEventRow copyWith({
    String? id,
    String? wordId,
    String? exerciseType,
    int? createdAt,
    String? result,
    int? scoreHalves,
    int? halfPointsBefore,
    int? halfPointsAfter,
    Value<String?> mode = const Value.absent(),
    bool? isCheck,
  }) => ReviewEventRow(
    id: id ?? this.id,
    wordId: wordId ?? this.wordId,
    exerciseType: exerciseType ?? this.exerciseType,
    createdAt: createdAt ?? this.createdAt,
    result: result ?? this.result,
    scoreHalves: scoreHalves ?? this.scoreHalves,
    halfPointsBefore: halfPointsBefore ?? this.halfPointsBefore,
    halfPointsAfter: halfPointsAfter ?? this.halfPointsAfter,
    mode: mode.present ? mode.value : this.mode,
    isCheck: isCheck ?? this.isCheck,
  );
  ReviewEventRow copyWithCompanion(ReviewEventsCompanion data) {
    return ReviewEventRow(
      id: data.id.present ? data.id.value : this.id,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      result: data.result.present ? data.result.value : this.result,
      scoreHalves: data.scoreHalves.present
          ? data.scoreHalves.value
          : this.scoreHalves,
      halfPointsBefore: data.halfPointsBefore.present
          ? data.halfPointsBefore.value
          : this.halfPointsBefore,
      halfPointsAfter: data.halfPointsAfter.present
          ? data.halfPointsAfter.value
          : this.halfPointsAfter,
      mode: data.mode.present ? data.mode.value : this.mode,
      isCheck: data.isCheck.present ? data.isCheck.value : this.isCheck,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEventRow(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('createdAt: $createdAt, ')
          ..write('result: $result, ')
          ..write('scoreHalves: $scoreHalves, ')
          ..write('halfPointsBefore: $halfPointsBefore, ')
          ..write('halfPointsAfter: $halfPointsAfter, ')
          ..write('mode: $mode, ')
          ..write('isCheck: $isCheck')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wordId,
    exerciseType,
    createdAt,
    result,
    scoreHalves,
    halfPointsBefore,
    halfPointsAfter,
    mode,
    isCheck,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewEventRow &&
          other.id == this.id &&
          other.wordId == this.wordId &&
          other.exerciseType == this.exerciseType &&
          other.createdAt == this.createdAt &&
          other.result == this.result &&
          other.scoreHalves == this.scoreHalves &&
          other.halfPointsBefore == this.halfPointsBefore &&
          other.halfPointsAfter == this.halfPointsAfter &&
          other.mode == this.mode &&
          other.isCheck == this.isCheck);
}

class ReviewEventsCompanion extends UpdateCompanion<ReviewEventRow> {
  final Value<String> id;
  final Value<String> wordId;
  final Value<String> exerciseType;
  final Value<int> createdAt;
  final Value<String> result;
  final Value<int> scoreHalves;
  final Value<int> halfPointsBefore;
  final Value<int> halfPointsAfter;
  final Value<String?> mode;
  final Value<bool> isCheck;
  final Value<int> rowid;
  const ReviewEventsCompanion({
    this.id = const Value.absent(),
    this.wordId = const Value.absent(),
    this.exerciseType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.result = const Value.absent(),
    this.scoreHalves = const Value.absent(),
    this.halfPointsBefore = const Value.absent(),
    this.halfPointsAfter = const Value.absent(),
    this.mode = const Value.absent(),
    this.isCheck = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewEventsCompanion.insert({
    required String id,
    required String wordId,
    required String exerciseType,
    required int createdAt,
    required String result,
    required int scoreHalves,
    required int halfPointsBefore,
    required int halfPointsAfter,
    this.mode = const Value.absent(),
    required bool isCheck,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wordId = Value(wordId),
       exerciseType = Value(exerciseType),
       createdAt = Value(createdAt),
       result = Value(result),
       scoreHalves = Value(scoreHalves),
       halfPointsBefore = Value(halfPointsBefore),
       halfPointsAfter = Value(halfPointsAfter),
       isCheck = Value(isCheck);
  static Insertable<ReviewEventRow> custom({
    Expression<String>? id,
    Expression<String>? wordId,
    Expression<String>? exerciseType,
    Expression<int>? createdAt,
    Expression<String>? result,
    Expression<int>? scoreHalves,
    Expression<int>? halfPointsBefore,
    Expression<int>? halfPointsAfter,
    Expression<String>? mode,
    Expression<bool>? isCheck,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wordId != null) 'word_id': wordId,
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (createdAt != null) 'created_at': createdAt,
      if (result != null) 'result': result,
      if (scoreHalves != null) 'score_halves': scoreHalves,
      if (halfPointsBefore != null) 'half_points_before': halfPointsBefore,
      if (halfPointsAfter != null) 'half_points_after': halfPointsAfter,
      if (mode != null) 'mode': mode,
      if (isCheck != null) 'is_check': isCheck,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? wordId,
    Value<String>? exerciseType,
    Value<int>? createdAt,
    Value<String>? result,
    Value<int>? scoreHalves,
    Value<int>? halfPointsBefore,
    Value<int>? halfPointsAfter,
    Value<String?>? mode,
    Value<bool>? isCheck,
    Value<int>? rowid,
  }) {
    return ReviewEventsCompanion(
      id: id ?? this.id,
      wordId: wordId ?? this.wordId,
      exerciseType: exerciseType ?? this.exerciseType,
      createdAt: createdAt ?? this.createdAt,
      result: result ?? this.result,
      scoreHalves: scoreHalves ?? this.scoreHalves,
      halfPointsBefore: halfPointsBefore ?? this.halfPointsBefore,
      halfPointsAfter: halfPointsAfter ?? this.halfPointsAfter,
      mode: mode ?? this.mode,
      isCheck: isCheck ?? this.isCheck,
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
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (scoreHalves.present) {
      map['score_halves'] = Variable<int>(scoreHalves.value);
    }
    if (halfPointsBefore.present) {
      map['half_points_before'] = Variable<int>(halfPointsBefore.value);
    }
    if (halfPointsAfter.present) {
      map['half_points_after'] = Variable<int>(halfPointsAfter.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (isCheck.present) {
      map['is_check'] = Variable<bool>(isCheck.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewEventsCompanion(')
          ..write('id: $id, ')
          ..write('wordId: $wordId, ')
          ..write('exerciseType: $exerciseType, ')
          ..write('createdAt: $createdAt, ')
          ..write('result: $result, ')
          ..write('scoreHalves: $scoreHalves, ')
          ..write('halfPointsBefore: $halfPointsBefore, ')
          ..write('halfPointsAfter: $halfPointsAfter, ')
          ..write('mode: $mode, ')
          ..write('isCheck: $isCheck, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PracticeSchedulesTable extends PracticeSchedules
    with TableInfo<$PracticeSchedulesTable, PracticeScheduleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PracticeSchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _exerciseTypeMeta = const VerificationMeta(
    'exerciseType',
  );
  @override
  late final GeneratedColumn<String> exerciseType = GeneratedColumn<String>(
    'exercise_type',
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
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchSizeMeta = const VerificationMeta(
    'batchSize',
  );
  @override
  late final GeneratedColumn<int> batchSize = GeneratedColumn<int>(
    'batch_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reminderFromMinutesMeta =
      const VerificationMeta('reminderFromMinutes');
  @override
  late final GeneratedColumn<int> reminderFromMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderToMinutesMeta = const VerificationMeta(
    'reminderToMinutes',
  );
  @override
  late final GeneratedColumn<int> reminderToMinutes = GeneratedColumn<int>(
    'reminder_to_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(21 * 60),
  );
  static const VerificationMeta _reminderCountMeta = const VerificationMeta(
    'reminderCount',
  );
  @override
  late final GeneratedColumn<int> reminderCount = GeneratedColumn<int>(
    'reminder_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _checkLearnedDaysMeta = const VerificationMeta(
    'checkLearnedDays',
  );
  @override
  late final GeneratedColumn<int> checkLearnedDays = GeneratedColumn<int>(
    'check_learned_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    exerciseType,
    studiedLang,
    weekdays,
    batchSize,
    reminderEnabled,
    reminderFromMinutes,
    reminderToMinutes,
    reminderCount,
    checkLearnedDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'practice_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<PracticeScheduleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('exercise_type')) {
      context.handle(
        _exerciseTypeMeta,
        exerciseType.isAcceptableOrUnknown(
          data['exercise_type']!,
          _exerciseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseTypeMeta);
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
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMeta);
    }
    if (data.containsKey('batch_size')) {
      context.handle(
        _batchSizeMeta,
        batchSize.isAcceptableOrUnknown(data['batch_size']!, _batchSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_batchSizeMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderEnabledMeta);
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderFromMinutesMeta,
        reminderFromMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderFromMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderFromMinutesMeta);
    }
    if (data.containsKey('reminder_to_minutes')) {
      context.handle(
        _reminderToMinutesMeta,
        reminderToMinutes.isAcceptableOrUnknown(
          data['reminder_to_minutes']!,
          _reminderToMinutesMeta,
        ),
      );
    }
    if (data.containsKey('reminder_count')) {
      context.handle(
        _reminderCountMeta,
        reminderCount.isAcceptableOrUnknown(
          data['reminder_count']!,
          _reminderCountMeta,
        ),
      );
    }
    if (data.containsKey('check_learned_days')) {
      context.handle(
        _checkLearnedDaysMeta,
        checkLearnedDays.isAcceptableOrUnknown(
          data['check_learned_days']!,
          _checkLearnedDaysMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {exerciseType, studiedLang};
  @override
  PracticeScheduleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PracticeScheduleRow(
      exerciseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_type'],
      )!,
      studiedLang: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}studied_lang'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
      batchSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_size'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
      reminderFromMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      )!,
      reminderToMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_to_minutes'],
      )!,
      reminderCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_count'],
      )!,
      checkLearnedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_learned_days'],
      ),
    );
  }

  @override
  $PracticeSchedulesTable createAlias(String alias) {
    return $PracticeSchedulesTable(attachedDatabase, alias);
  }
}

class PracticeScheduleRow extends DataClass
    implements Insertable<PracticeScheduleRow> {
  final String exerciseType;
  final String studiedLang;
  final int weekdays;
  final int batchSize;
  final bool reminderEnabled;
  final int reminderFromMinutes;
  final int reminderToMinutes;
  final int reminderCount;
  final int? checkLearnedDays;
  const PracticeScheduleRow({
    required this.exerciseType,
    required this.studiedLang,
    required this.weekdays,
    required this.batchSize,
    required this.reminderEnabled,
    required this.reminderFromMinutes,
    required this.reminderToMinutes,
    required this.reminderCount,
    this.checkLearnedDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['exercise_type'] = Variable<String>(exerciseType);
    map['studied_lang'] = Variable<String>(studiedLang);
    map['weekdays'] = Variable<int>(weekdays);
    map['batch_size'] = Variable<int>(batchSize);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    map['reminder_minutes'] = Variable<int>(reminderFromMinutes);
    map['reminder_to_minutes'] = Variable<int>(reminderToMinutes);
    map['reminder_count'] = Variable<int>(reminderCount);
    if (!nullToAbsent || checkLearnedDays != null) {
      map['check_learned_days'] = Variable<int>(checkLearnedDays);
    }
    return map;
  }

  PracticeSchedulesCompanion toCompanion(bool nullToAbsent) {
    return PracticeSchedulesCompanion(
      exerciseType: Value(exerciseType),
      studiedLang: Value(studiedLang),
      weekdays: Value(weekdays),
      batchSize: Value(batchSize),
      reminderEnabled: Value(reminderEnabled),
      reminderFromMinutes: Value(reminderFromMinutes),
      reminderToMinutes: Value(reminderToMinutes),
      reminderCount: Value(reminderCount),
      checkLearnedDays: checkLearnedDays == null && nullToAbsent
          ? const Value.absent()
          : Value(checkLearnedDays),
    );
  }

  factory PracticeScheduleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PracticeScheduleRow(
      exerciseType: serializer.fromJson<String>(json['exerciseType']),
      studiedLang: serializer.fromJson<String>(json['studiedLang']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
      batchSize: serializer.fromJson<int>(json['batchSize']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
      reminderFromMinutes: serializer.fromJson<int>(
        json['reminderFromMinutes'],
      ),
      reminderToMinutes: serializer.fromJson<int>(json['reminderToMinutes']),
      reminderCount: serializer.fromJson<int>(json['reminderCount']),
      checkLearnedDays: serializer.fromJson<int?>(json['checkLearnedDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'exerciseType': serializer.toJson<String>(exerciseType),
      'studiedLang': serializer.toJson<String>(studiedLang),
      'weekdays': serializer.toJson<int>(weekdays),
      'batchSize': serializer.toJson<int>(batchSize),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
      'reminderFromMinutes': serializer.toJson<int>(reminderFromMinutes),
      'reminderToMinutes': serializer.toJson<int>(reminderToMinutes),
      'reminderCount': serializer.toJson<int>(reminderCount),
      'checkLearnedDays': serializer.toJson<int?>(checkLearnedDays),
    };
  }

  PracticeScheduleRow copyWith({
    String? exerciseType,
    String? studiedLang,
    int? weekdays,
    int? batchSize,
    bool? reminderEnabled,
    int? reminderFromMinutes,
    int? reminderToMinutes,
    int? reminderCount,
    Value<int?> checkLearnedDays = const Value.absent(),
  }) => PracticeScheduleRow(
    exerciseType: exerciseType ?? this.exerciseType,
    studiedLang: studiedLang ?? this.studiedLang,
    weekdays: weekdays ?? this.weekdays,
    batchSize: batchSize ?? this.batchSize,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    reminderFromMinutes: reminderFromMinutes ?? this.reminderFromMinutes,
    reminderToMinutes: reminderToMinutes ?? this.reminderToMinutes,
    reminderCount: reminderCount ?? this.reminderCount,
    checkLearnedDays: checkLearnedDays.present
        ? checkLearnedDays.value
        : this.checkLearnedDays,
  );
  PracticeScheduleRow copyWithCompanion(PracticeSchedulesCompanion data) {
    return PracticeScheduleRow(
      exerciseType: data.exerciseType.present
          ? data.exerciseType.value
          : this.exerciseType,
      studiedLang: data.studiedLang.present
          ? data.studiedLang.value
          : this.studiedLang,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
      batchSize: data.batchSize.present ? data.batchSize.value : this.batchSize,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
      reminderFromMinutes: data.reminderFromMinutes.present
          ? data.reminderFromMinutes.value
          : this.reminderFromMinutes,
      reminderToMinutes: data.reminderToMinutes.present
          ? data.reminderToMinutes.value
          : this.reminderToMinutes,
      reminderCount: data.reminderCount.present
          ? data.reminderCount.value
          : this.reminderCount,
      checkLearnedDays: data.checkLearnedDays.present
          ? data.checkLearnedDays.value
          : this.checkLearnedDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PracticeScheduleRow(')
          ..write('exerciseType: $exerciseType, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('weekdays: $weekdays, ')
          ..write('batchSize: $batchSize, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderFromMinutes: $reminderFromMinutes, ')
          ..write('reminderToMinutes: $reminderToMinutes, ')
          ..write('reminderCount: $reminderCount, ')
          ..write('checkLearnedDays: $checkLearnedDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    exerciseType,
    studiedLang,
    weekdays,
    batchSize,
    reminderEnabled,
    reminderFromMinutes,
    reminderToMinutes,
    reminderCount,
    checkLearnedDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PracticeScheduleRow &&
          other.exerciseType == this.exerciseType &&
          other.studiedLang == this.studiedLang &&
          other.weekdays == this.weekdays &&
          other.batchSize == this.batchSize &&
          other.reminderEnabled == this.reminderEnabled &&
          other.reminderFromMinutes == this.reminderFromMinutes &&
          other.reminderToMinutes == this.reminderToMinutes &&
          other.reminderCount == this.reminderCount &&
          other.checkLearnedDays == this.checkLearnedDays);
}

class PracticeSchedulesCompanion extends UpdateCompanion<PracticeScheduleRow> {
  final Value<String> exerciseType;
  final Value<String> studiedLang;
  final Value<int> weekdays;
  final Value<int> batchSize;
  final Value<bool> reminderEnabled;
  final Value<int> reminderFromMinutes;
  final Value<int> reminderToMinutes;
  final Value<int> reminderCount;
  final Value<int?> checkLearnedDays;
  final Value<int> rowid;
  const PracticeSchedulesCompanion({
    this.exerciseType = const Value.absent(),
    this.studiedLang = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.batchSize = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.reminderFromMinutes = const Value.absent(),
    this.reminderToMinutes = const Value.absent(),
    this.reminderCount = const Value.absent(),
    this.checkLearnedDays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PracticeSchedulesCompanion.insert({
    required String exerciseType,
    required String studiedLang,
    required int weekdays,
    required int batchSize,
    required bool reminderEnabled,
    required int reminderFromMinutes,
    this.reminderToMinutes = const Value.absent(),
    this.reminderCount = const Value.absent(),
    this.checkLearnedDays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : exerciseType = Value(exerciseType),
       studiedLang = Value(studiedLang),
       weekdays = Value(weekdays),
       batchSize = Value(batchSize),
       reminderEnabled = Value(reminderEnabled),
       reminderFromMinutes = Value(reminderFromMinutes);
  static Insertable<PracticeScheduleRow> custom({
    Expression<String>? exerciseType,
    Expression<String>? studiedLang,
    Expression<int>? weekdays,
    Expression<int>? batchSize,
    Expression<bool>? reminderEnabled,
    Expression<int>? reminderFromMinutes,
    Expression<int>? reminderToMinutes,
    Expression<int>? reminderCount,
    Expression<int>? checkLearnedDays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (exerciseType != null) 'exercise_type': exerciseType,
      if (studiedLang != null) 'studied_lang': studiedLang,
      if (weekdays != null) 'weekdays': weekdays,
      if (batchSize != null) 'batch_size': batchSize,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (reminderFromMinutes != null) 'reminder_minutes': reminderFromMinutes,
      if (reminderToMinutes != null) 'reminder_to_minutes': reminderToMinutes,
      if (reminderCount != null) 'reminder_count': reminderCount,
      if (checkLearnedDays != null) 'check_learned_days': checkLearnedDays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PracticeSchedulesCompanion copyWith({
    Value<String>? exerciseType,
    Value<String>? studiedLang,
    Value<int>? weekdays,
    Value<int>? batchSize,
    Value<bool>? reminderEnabled,
    Value<int>? reminderFromMinutes,
    Value<int>? reminderToMinutes,
    Value<int>? reminderCount,
    Value<int?>? checkLearnedDays,
    Value<int>? rowid,
  }) {
    return PracticeSchedulesCompanion(
      exerciseType: exerciseType ?? this.exerciseType,
      studiedLang: studiedLang ?? this.studiedLang,
      weekdays: weekdays ?? this.weekdays,
      batchSize: batchSize ?? this.batchSize,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderFromMinutes: reminderFromMinutes ?? this.reminderFromMinutes,
      reminderToMinutes: reminderToMinutes ?? this.reminderToMinutes,
      reminderCount: reminderCount ?? this.reminderCount,
      checkLearnedDays: checkLearnedDays ?? this.checkLearnedDays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (exerciseType.present) {
      map['exercise_type'] = Variable<String>(exerciseType.value);
    }
    if (studiedLang.present) {
      map['studied_lang'] = Variable<String>(studiedLang.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (batchSize.present) {
      map['batch_size'] = Variable<int>(batchSize.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (reminderFromMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderFromMinutes.value);
    }
    if (reminderToMinutes.present) {
      map['reminder_to_minutes'] = Variable<int>(reminderToMinutes.value);
    }
    if (reminderCount.present) {
      map['reminder_count'] = Variable<int>(reminderCount.value);
    }
    if (checkLearnedDays.present) {
      map['check_learned_days'] = Variable<int>(checkLearnedDays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PracticeSchedulesCompanion(')
          ..write('exerciseType: $exerciseType, ')
          ..write('studiedLang: $studiedLang, ')
          ..write('weekdays: $weekdays, ')
          ..write('batchSize: $batchSize, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('reminderFromMinutes: $reminderFromMinutes, ')
          ..write('reminderToMinutes: $reminderToMinutes, ')
          ..write('reminderCount: $reminderCount, ')
          ..write('checkLearnedDays: $checkLearnedDays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WordsTable words = $WordsTable(this);
  late final $SensesTable senses = $SensesTable(this);
  late final $PipelineRunsTable pipelineRuns = $PipelineRunsTable(this);
  late final $PipelineStepsTable pipelineSteps = $PipelineStepsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $WordCategoriesTable wordCategories = $WordCategoriesTable(this);
  late final $ContextsTable contexts = $ContextsTable(this);
  late final $WordContextsTable wordContexts = $WordContextsTable(this);
  late final $WordProgressEntriesTable wordProgressEntries =
      $WordProgressEntriesTable(this);
  late final $ReviewEventsTable reviewEvents = $ReviewEventsTable(this);
  late final $PracticeSchedulesTable practiceSchedules =
      $PracticeSchedulesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    words,
    senses,
    pipelineRuns,
    pipelineSteps,
    categories,
    wordCategories,
    contexts,
    wordContexts,
    wordProgressEntries,
    reviewEvents,
    practiceSchedules,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('senses', kind: UpdateKind.delete)],
    ),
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'senses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_contexts', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('word_progress', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'words',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_events', kind: UpdateKind.delete)],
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
  required int updatedAt,
  Value<int?> deletedAt,
  Value<bool> isReady,
  Value<String> searchKey,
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
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<bool> isReady,
  Value<String> searchKey,
  Value<int> rowid,
});

final class $$WordsTableReferences
    extends BaseReferences<_$AppDatabase, $WordsTable, WordRow> {
  $$WordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SensesTable, List<SenseRow>> _sensesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.senses,
    aliasName: 'words__id__senses__word_id',
  );

  $$SensesTableProcessedTableManager get sensesRefs {
    final manager = $$SensesTableTableManager(
      $_db,
      $_db.senses,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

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

  static MultiTypedResultKey<$WordProgressEntriesTable, List<WordProgressRow>>
  _wordProgressEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.wordProgressEntries,
        aliasName: 'words__id__word_progress__word_id',
      );

  $$WordProgressEntriesTableProcessedTableManager get wordProgressEntriesRefs {
    final manager = $$WordProgressEntriesTableTableManager(
      $_db,
      $_db.wordProgressEntries,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wordProgressEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReviewEventsTable, List<ReviewEventRow>>
  _reviewEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewEvents,
    aliasName: 'words__id__review_events__word_id',
  );

  $$ReviewEventsTableProcessedTableManager get reviewEventsRefs {
    final manager = $$ReviewEventsTableTableManager(
      $_db,
      $_db.reviewEvents,
    ).filter((f) => f.wordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewEventsRefsTable($_db));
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReady => $composableBuilder(
    column: $table.isReady,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sensesRefs(
    Expression<bool> Function($$SensesTableFilterComposer f) f,
  ) {
    final $$SensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensesTableFilterComposer(
            $db: $db,
            $table: $db.senses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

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

  Expression<bool> wordProgressEntriesRefs(
    Expression<bool> Function($$WordProgressEntriesTableFilterComposer f) f,
  ) {
    final $$WordProgressEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordProgressEntries,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WordProgressEntriesTableFilterComposer(
            $db: $db,
            $table: $db.wordProgressEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reviewEventsRefs(
    Expression<bool> Function($$ReviewEventsTableFilterComposer f) f,
  ) {
    final $$ReviewEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableFilterComposer(
            $db: $db,
            $table: $db.reviewEvents,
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReady => $composableBuilder(
    column: $table.isReady,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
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

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get isReady =>
      $composableBuilder(column: $table.isReady, builder: (column) => column);

  GeneratedColumn<String> get searchKey =>
      $composableBuilder(column: $table.searchKey, builder: (column) => column);

  Expression<T> sensesRefs<T extends Object>(
    Expression<T> Function($$SensesTableAnnotationComposer a) f,
  ) {
    final $$SensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.senses,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensesTableAnnotationComposer(
            $db: $db,
            $table: $db.senses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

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

  Expression<T> wordProgressEntriesRefs<T extends Object>(
    Expression<T> Function($$WordProgressEntriesTableAnnotationComposer a) f,
  ) {
    final $$WordProgressEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wordProgressEntries,
          getReferencedColumn: (t) => t.wordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WordProgressEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.wordProgressEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> reviewEventsRefs<T extends Object>(
    Expression<T> Function($$ReviewEventsTableAnnotationComposer a) f,
  ) {
    final $$ReviewEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewEvents,
      getReferencedColumn: (t) => t.wordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewEvents,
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
            bool sensesRefs,
            bool wordCategoriesRefs,
            bool wordContextsRefs,
            bool wordProgressEntriesRefs,
            bool reviewEventsRefs,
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
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<bool> isReady = const Value.absent(),
                Value<String> searchKey = const Value.absent(),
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
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                isReady: isReady,
                searchKey: searchKey,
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
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<bool> isReady = const Value.absent(),
                Value<String> searchKey = const Value.absent(),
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
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                isReady: isReady,
                searchKey: searchKey,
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
              ({
                sensesRefs = false,
                wordCategoriesRefs = false,
                wordContextsRefs = false,
                wordProgressEntriesRefs = false,
                reviewEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sensesRefs) db.senses,
                    if (wordCategoriesRefs) db.wordCategories,
                    if (wordContextsRefs) db.wordContexts,
                    if (wordProgressEntriesRefs) db.wordProgressEntries,
                    if (reviewEventsRefs) db.reviewEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sensesRefs)
                        await $_getPrefetchedDataByColumns<
                          WordRow,
                          $WordsTable,
                          SenseRow,
                          $SensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._sensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(db, table, p0).sensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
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
                      if (wordProgressEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          WordRow,
                          $WordsTable,
                          WordProgressRow,
                          $WordProgressEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._wordProgressEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).wordProgressEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'word_id',
                          typedResults: items,
                        ),
                      if (reviewEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          WordRow,
                          $WordsTable,
                          ReviewEventRow,
                          $ReviewEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WordsTableReferences
                              ._reviewEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WordsTableReferences(
                                db,
                                table,
                                p0,
                              ).reviewEventsRefs,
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
      PrefetchHooks Function({
        bool sensesRefs,
        bool wordCategoriesRefs,
        bool wordContextsRefs,
        bool wordProgressEntriesRefs,
        bool reviewEventsRefs,
      })
    >;
typedef $$SensesTableCreateCompanionBuilder = SensesCompanion Function({
  required String id,
  required String wordId,
  required String groupId,
  required String partOfSpeech,
  required int position,
  required String translationsJson,
  required String meaning,
  required String grammar,
  required String examplesJson,
  Value<bool> isLearning,
  Value<int> score,
  Value<int> fullStreak,
  Value<int?> dueDay,
  Value<int?> lastScoredDay,
  Value<int?> learnedAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$SensesTableUpdateCompanionBuilder = SensesCompanion Function({
  Value<String> id,
  Value<String> wordId,
  Value<String> groupId,
  Value<String> partOfSpeech,
  Value<int> position,
  Value<String> translationsJson,
  Value<String> meaning,
  Value<String> grammar,
  Value<String> examplesJson,
  Value<bool> isLearning,
  Value<int> score,
  Value<int> fullStreak,
  Value<int?> dueDay,
  Value<int?> lastScoredDay,
  Value<int?> learnedAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$SensesTableReferences
    extends BaseReferences<_$AppDatabase, $SensesTable, SenseRow> {
  $$SensesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('senses__word_id__words__id');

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

  static MultiTypedResultKey<$WordContextsTable, List<WordContextRow>>
  _wordContextsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wordContexts,
    aliasName: 'senses__id__word_contexts__sense_id',
  );

  $$WordContextsTableProcessedTableManager get wordContextsRefs {
    final manager = $$WordContextsTableTableManager(
      $_db,
      $_db.wordContexts,
    ).filter((f) => f.senseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wordContextsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SensesTableFilterComposer
    extends Composer<_$AppDatabase, $SensesTable> {
  $$SensesTableFilterComposer({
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

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translationsJson => $composableBuilder(
    column: $table.translationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grammar => $composableBuilder(
    column: $table.grammar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLearning => $composableBuilder(
    column: $table.isLearning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

  Expression<bool> wordContextsRefs(
    Expression<bool> Function($$WordContextsTableFilterComposer f) f,
  ) {
    final $$WordContextsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.senseId,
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

class $$SensesTableOrderingComposer
    extends Composer<_$AppDatabase, $SensesTable> {
  $$SensesTableOrderingComposer({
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

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translationsJson => $composableBuilder(
    column: $table.translationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grammar => $composableBuilder(
    column: $table.grammar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLearning => $composableBuilder(
    column: $table.isLearning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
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

class $$SensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SensesTable> {
  $$SensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get translationsJson => $composableBuilder(
    column: $table.translationsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  GeneratedColumn<String> get grammar =>
      $composableBuilder(column: $table.grammar, builder: (column) => column);

  GeneratedColumn<String> get examplesJson => $composableBuilder(
    column: $table.examplesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLearning => $composableBuilder(
    column: $table.isLearning,
    builder: (column) => column,
  );

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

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

  Expression<T> wordContextsRefs<T extends Object>(
    Expression<T> Function($$WordContextsTableAnnotationComposer a) f,
  ) {
    final $$WordContextsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wordContexts,
      getReferencedColumn: (t) => t.senseId,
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

class $$SensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SensesTable,
          SenseRow,
          $$SensesTableFilterComposer,
          $$SensesTableOrderingComposer,
          $$SensesTableAnnotationComposer,
          $$SensesTableCreateCompanionBuilder,
          $$SensesTableUpdateCompanionBuilder,
          (SenseRow, $$SensesTableReferences),
          SenseRow,
          PrefetchHooks Function({bool wordId, bool wordContextsRefs})
        > {
  $$SensesTableTableManager(_$AppDatabase db, $SensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> partOfSpeech = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> translationsJson = const Value.absent(),
                Value<String> meaning = const Value.absent(),
                Value<String> grammar = const Value.absent(),
                Value<String> examplesJson = const Value.absent(),
                Value<bool> isLearning = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> fullStreak = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> lastScoredDay = const Value.absent(),
                Value<int?> learnedAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SensesCompanion(
                id: id,
                wordId: wordId,
                groupId: groupId,
                partOfSpeech: partOfSpeech,
                position: position,
                translationsJson: translationsJson,
                meaning: meaning,
                grammar: grammar,
                examplesJson: examplesJson,
                isLearning: isLearning,
                score: score,
                fullStreak: fullStreak,
                dueDay: dueDay,
                lastScoredDay: lastScoredDay,
                learnedAt: learnedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String groupId,
                required String partOfSpeech,
                required int position,
                required String translationsJson,
                required String meaning,
                required String grammar,
                required String examplesJson,
                Value<bool> isLearning = const Value.absent(),
                Value<int> score = const Value.absent(),
                Value<int> fullStreak = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> lastScoredDay = const Value.absent(),
                Value<int?> learnedAt = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SensesCompanion.insert(
                id: id,
                wordId: wordId,
                groupId: groupId,
                partOfSpeech: partOfSpeech,
                position: position,
                translationsJson: translationsJson,
                meaning: meaning,
                grammar: grammar,
                examplesJson: examplesJson,
                isLearning: isLearning,
                score: score,
                fullStreak: fullStreak,
                dueDay: dueDay,
                lastScoredDay: lastScoredDay,
                learnedAt: learnedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SensesTable, SenseRow>(table),
                  $$SensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false, wordContextsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (wordContextsRefs) db.wordContexts],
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
                        referencedTable: $$SensesTableReferences._wordIdTable(
                          db,
                        ),
                        referencedColumn: $$SensesTableReferences
                            ._wordIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (wordContextsRefs)
                    await $_getPrefetchedDataByColumns<
                      SenseRow,
                      $SensesTable,
                      WordContextRow,
                      $WordContextsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SensesTableReferences
                          ._wordContextsRefsTable(db),
                      managerFromTypedResult: (p0) => $$SensesTableReferences(
                        db,
                        table,
                        p0,
                      ).wordContextsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'sense_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SensesTable,
      SenseRow,
      $$SensesTableFilterComposer,
      $$SensesTableOrderingComposer,
      $$SensesTableAnnotationComposer,
      $$SensesTableCreateCompanionBuilder,
      $$SensesTableUpdateCompanionBuilder,
      (SenseRow, $$SensesTableReferences),
      SenseRow,
      PrefetchHooks Function({bool wordId, bool wordContextsRefs})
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
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> language,
  Value<String> nameKey,
  Value<String?> icon,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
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

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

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
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                language: language,
                nameKey: nameKey,
                icon: icon,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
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
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                language: language,
                nameKey: nameKey,
                icon: icon,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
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
      Value<String?> senseId,
      required bool matched,
      Value<int> rowid,
    });
typedef $$WordContextsTableUpdateCompanionBuilder =
    WordContextsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<String> contextId,
      Value<String> rangesJson,
      Value<String?> senseId,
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

  static $SensesTable _senseIdTable(_$AppDatabase db) =>
      db.senses.createAlias('word_contexts__sense_id__senses__id');

  $$SensesTableProcessedTableManager? get senseId {
    final $_column = $_itemColumn<String>('sense_id');
    if ($_column == null) return null;
    final manager = $$SensesTableTableManager(
      $_db,
      $_db.senses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_senseIdTable($_db));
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

  $$SensesTableFilterComposer get senseId {
    final $$SensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.senses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensesTableFilterComposer(
            $db: $db,
            $table: $db.senses,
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

  $$SensesTableOrderingComposer get senseId {
    final $$SensesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.senses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensesTableOrderingComposer(
            $db: $db,
            $table: $db.senses,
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

  $$SensesTableAnnotationComposer get senseId {
    final $$SensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.senseId,
      referencedTable: $db.senses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SensesTableAnnotationComposer(
            $db: $db,
            $table: $db.senses,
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
          PrefetchHooks Function({bool wordId, bool contextId, bool senseId})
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
                Value<String?> senseId = const Value.absent(),
                Value<bool> matched = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordContextsCompanion(
                id: id,
                wordId: wordId,
                contextId: contextId,
                rangesJson: rangesJson,
                senseId: senseId,
                matched: matched,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String contextId,
                required String rangesJson,
                Value<String?> senseId = const Value.absent(),
                required bool matched,
                Value<int> rowid = const Value.absent(),
              }) => WordContextsCompanion.insert(
                id: id,
                wordId: wordId,
                contextId: contextId,
                rangesJson: rangesJson,
                senseId: senseId,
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
          prefetchHooksCallback:
              ({wordId = false, contextId = false, senseId = false}) {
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
                        if (senseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.senseId,
                            referencedTable: $$WordContextsTableReferences
                                ._senseIdTable(db),
                            referencedColumn: $$WordContextsTableReferences
                                ._senseIdTable(db)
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
      PrefetchHooks Function({bool wordId, bool contextId, bool senseId})
    >;
typedef $$WordProgressEntriesTableCreateCompanionBuilder =
    WordProgressEntriesCompanion Function({
      required String wordId,
      required String exerciseType,
      required int halfPoints,
      required int fullStreak,
      required int dueDay,
      Value<int?> lastScoredDay,
      Value<int?> learnedAt,
      Value<int> rowid,
    });
typedef $$WordProgressEntriesTableUpdateCompanionBuilder =
    WordProgressEntriesCompanion Function({
      Value<String> wordId,
      Value<String> exerciseType,
      Value<int> halfPoints,
      Value<int> fullStreak,
      Value<int> dueDay,
      Value<int?> lastScoredDay,
      Value<int?> learnedAt,
      Value<int> rowid,
    });

final class $$WordProgressEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WordProgressEntriesTable,
          WordProgressRow
        > {
  $$WordProgressEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('word_progress__word_id__words__id');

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
}

class $$WordProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WordProgressEntriesTable> {
  $$WordProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get halfPoints => $composableBuilder(
    column: $table.halfPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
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
}

class $$WordProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WordProgressEntriesTable> {
  $$WordProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get halfPoints => $composableBuilder(
    column: $table.halfPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learnedAt => $composableBuilder(
    column: $table.learnedAt,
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

class $$WordProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordProgressEntriesTable> {
  $$WordProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get halfPoints => $composableBuilder(
    column: $table.halfPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fullStreak => $composableBuilder(
    column: $table.fullStreak,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get lastScoredDay => $composableBuilder(
    column: $table.lastScoredDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get learnedAt =>
      $composableBuilder(column: $table.learnedAt, builder: (column) => column);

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
}

class $$WordProgressEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordProgressEntriesTable,
          WordProgressRow,
          $$WordProgressEntriesTableFilterComposer,
          $$WordProgressEntriesTableOrderingComposer,
          $$WordProgressEntriesTableAnnotationComposer,
          $$WordProgressEntriesTableCreateCompanionBuilder,
          $$WordProgressEntriesTableUpdateCompanionBuilder,
          (WordProgressRow, $$WordProgressEntriesTableReferences),
          WordProgressRow,
          PrefetchHooks Function({bool wordId})
        > {
  $$WordProgressEntriesTableTableManager(
    _$AppDatabase db,
    $WordProgressEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordProgressEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordProgressEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WordProgressEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> wordId = const Value.absent(),
                Value<String> exerciseType = const Value.absent(),
                Value<int> halfPoints = const Value.absent(),
                Value<int> fullStreak = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<int?> lastScoredDay = const Value.absent(),
                Value<int?> learnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordProgressEntriesCompanion(
                wordId: wordId,
                exerciseType: exerciseType,
                halfPoints: halfPoints,
                fullStreak: fullStreak,
                dueDay: dueDay,
                lastScoredDay: lastScoredDay,
                learnedAt: learnedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wordId,
                required String exerciseType,
                required int halfPoints,
                required int fullStreak,
                required int dueDay,
                Value<int?> lastScoredDay = const Value.absent(),
                Value<int?> learnedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordProgressEntriesCompanion.insert(
                wordId: wordId,
                exerciseType: exerciseType,
                halfPoints: halfPoints,
                fullStreak: fullStreak,
                dueDay: dueDay,
                lastScoredDay: lastScoredDay,
                learnedAt: learnedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordProgressEntriesTable, WordProgressRow>(
                    table,
                  ),
                  $$WordProgressEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                        referencedTable: $$WordProgressEntriesTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$WordProgressEntriesTableReferences
                            ._wordIdTable(db)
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

typedef $$WordProgressEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordProgressEntriesTable,
      WordProgressRow,
      $$WordProgressEntriesTableFilterComposer,
      $$WordProgressEntriesTableOrderingComposer,
      $$WordProgressEntriesTableAnnotationComposer,
      $$WordProgressEntriesTableCreateCompanionBuilder,
      $$WordProgressEntriesTableUpdateCompanionBuilder,
      (WordProgressRow, $$WordProgressEntriesTableReferences),
      WordProgressRow,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$ReviewEventsTableCreateCompanionBuilder =
    ReviewEventsCompanion Function({
      required String id,
      required String wordId,
      required String exerciseType,
      required int createdAt,
      required String result,
      required int scoreHalves,
      required int halfPointsBefore,
      required int halfPointsAfter,
      Value<String?> mode,
      required bool isCheck,
      Value<int> rowid,
    });
typedef $$ReviewEventsTableUpdateCompanionBuilder =
    ReviewEventsCompanion Function({
      Value<String> id,
      Value<String> wordId,
      Value<String> exerciseType,
      Value<int> createdAt,
      Value<String> result,
      Value<int> scoreHalves,
      Value<int> halfPointsBefore,
      Value<int> halfPointsAfter,
      Value<String?> mode,
      Value<bool> isCheck,
      Value<int> rowid,
    });

final class $$ReviewEventsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewEventsTable, ReviewEventRow> {
  $$ReviewEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WordsTable _wordIdTable(_$AppDatabase db) =>
      db.words.createAlias('review_events__word_id__words__id');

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
}

class $$ReviewEventsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableFilterComposer({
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

  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreHalves => $composableBuilder(
    column: $table.scoreHalves,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get halfPointsBefore => $composableBuilder(
    column: $table.halfPointsBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get halfPointsAfter => $composableBuilder(
    column: $table.halfPointsAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCheck => $composableBuilder(
    column: $table.isCheck,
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
}

class $$ReviewEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableOrderingComposer({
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

  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreHalves => $composableBuilder(
    column: $table.scoreHalves,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get halfPointsBefore => $composableBuilder(
    column: $table.halfPointsBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get halfPointsAfter => $composableBuilder(
    column: $table.halfPointsAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCheck => $composableBuilder(
    column: $table.isCheck,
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

class $$ReviewEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewEventsTable> {
  $$ReviewEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<int> get scoreHalves => $composableBuilder(
    column: $table.scoreHalves,
    builder: (column) => column,
  );

  GeneratedColumn<int> get halfPointsBefore => $composableBuilder(
    column: $table.halfPointsBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get halfPointsAfter => $composableBuilder(
    column: $table.halfPointsAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<bool> get isCheck =>
      $composableBuilder(column: $table.isCheck, builder: (column) => column);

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
}

class $$ReviewEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewEventsTable,
          ReviewEventRow,
          $$ReviewEventsTableFilterComposer,
          $$ReviewEventsTableOrderingComposer,
          $$ReviewEventsTableAnnotationComposer,
          $$ReviewEventsTableCreateCompanionBuilder,
          $$ReviewEventsTableUpdateCompanionBuilder,
          (ReviewEventRow, $$ReviewEventsTableReferences),
          ReviewEventRow,
          PrefetchHooks Function({bool wordId})
        > {
  $$ReviewEventsTableTableManager(_$AppDatabase db, $ReviewEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wordId = const Value.absent(),
                Value<String> exerciseType = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<int> scoreHalves = const Value.absent(),
                Value<int> halfPointsBefore = const Value.absent(),
                Value<int> halfPointsAfter = const Value.absent(),
                Value<String?> mode = const Value.absent(),
                Value<bool> isCheck = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion(
                id: id,
                wordId: wordId,
                exerciseType: exerciseType,
                createdAt: createdAt,
                result: result,
                scoreHalves: scoreHalves,
                halfPointsBefore: halfPointsBefore,
                halfPointsAfter: halfPointsAfter,
                mode: mode,
                isCheck: isCheck,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wordId,
                required String exerciseType,
                required int createdAt,
                required String result,
                required int scoreHalves,
                required int halfPointsBefore,
                required int halfPointsAfter,
                Value<String?> mode = const Value.absent(),
                required bool isCheck,
                Value<int> rowid = const Value.absent(),
              }) => ReviewEventsCompanion.insert(
                id: id,
                wordId: wordId,
                exerciseType: exerciseType,
                createdAt: createdAt,
                result: result,
                scoreHalves: scoreHalves,
                halfPointsBefore: halfPointsBefore,
                halfPointsAfter: halfPointsAfter,
                mode: mode,
                isCheck: isCheck,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewEventsTable, ReviewEventRow>(table),
                  $$ReviewEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wordId = false}) {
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
                        referencedTable: $$ReviewEventsTableReferences
                            ._wordIdTable(db),
                        referencedColumn: $$ReviewEventsTableReferences
                            ._wordIdTable(db)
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

typedef $$ReviewEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewEventsTable,
      ReviewEventRow,
      $$ReviewEventsTableFilterComposer,
      $$ReviewEventsTableOrderingComposer,
      $$ReviewEventsTableAnnotationComposer,
      $$ReviewEventsTableCreateCompanionBuilder,
      $$ReviewEventsTableUpdateCompanionBuilder,
      (ReviewEventRow, $$ReviewEventsTableReferences),
      ReviewEventRow,
      PrefetchHooks Function({bool wordId})
    >;
typedef $$PracticeSchedulesTableCreateCompanionBuilder =
    PracticeSchedulesCompanion Function({
      required String exerciseType,
      required String studiedLang,
      required int weekdays,
      required int batchSize,
      required bool reminderEnabled,
      required int reminderFromMinutes,
      Value<int> reminderToMinutes,
      Value<int> reminderCount,
      Value<int?> checkLearnedDays,
      Value<int> rowid,
    });
typedef $$PracticeSchedulesTableUpdateCompanionBuilder =
    PracticeSchedulesCompanion Function({
      Value<String> exerciseType,
      Value<String> studiedLang,
      Value<int> weekdays,
      Value<int> batchSize,
      Value<bool> reminderEnabled,
      Value<int> reminderFromMinutes,
      Value<int> reminderToMinutes,
      Value<int> reminderCount,
      Value<int?> checkLearnedDays,
      Value<int> rowid,
    });

class $$PracticeSchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $PracticeSchedulesTable> {
  $$PracticeSchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchSize => $composableBuilder(
    column: $table.batchSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderFromMinutes => $composableBuilder(
    column: $table.reminderFromMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderToMinutes => $composableBuilder(
    column: $table.reminderToMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderCount => $composableBuilder(
    column: $table.reminderCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkLearnedDays => $composableBuilder(
    column: $table.checkLearnedDays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PracticeSchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $PracticeSchedulesTable> {
  $$PracticeSchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchSize => $composableBuilder(
    column: $table.batchSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderFromMinutes => $composableBuilder(
    column: $table.reminderFromMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderToMinutes => $composableBuilder(
    column: $table.reminderToMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderCount => $composableBuilder(
    column: $table.reminderCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkLearnedDays => $composableBuilder(
    column: $table.checkLearnedDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PracticeSchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PracticeSchedulesTable> {
  $$PracticeSchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get exerciseType => $composableBuilder(
    column: $table.exerciseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studiedLang => $composableBuilder(
    column: $table.studiedLang,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  GeneratedColumn<int> get batchSize =>
      $composableBuilder(column: $table.batchSize, builder: (column) => column);

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderFromMinutes => $composableBuilder(
    column: $table.reminderFromMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderToMinutes => $composableBuilder(
    column: $table.reminderToMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderCount => $composableBuilder(
    column: $table.reminderCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkLearnedDays => $composableBuilder(
    column: $table.checkLearnedDays,
    builder: (column) => column,
  );
}

class $$PracticeSchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PracticeSchedulesTable,
          PracticeScheduleRow,
          $$PracticeSchedulesTableFilterComposer,
          $$PracticeSchedulesTableOrderingComposer,
          $$PracticeSchedulesTableAnnotationComposer,
          $$PracticeSchedulesTableCreateCompanionBuilder,
          $$PracticeSchedulesTableUpdateCompanionBuilder,
          (
            PracticeScheduleRow,
            BaseReferences<
              _$AppDatabase,
              $PracticeSchedulesTable,
              PracticeScheduleRow
            >,
          ),
          PracticeScheduleRow,
          PrefetchHooks Function()
        > {
  $$PracticeSchedulesTableTableManager(
    _$AppDatabase db,
    $PracticeSchedulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PracticeSchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PracticeSchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PracticeSchedulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> exerciseType = const Value.absent(),
                Value<String> studiedLang = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int> batchSize = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> reminderFromMinutes = const Value.absent(),
                Value<int> reminderToMinutes = const Value.absent(),
                Value<int> reminderCount = const Value.absent(),
                Value<int?> checkLearnedDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PracticeSchedulesCompanion(
                exerciseType: exerciseType,
                studiedLang: studiedLang,
                weekdays: weekdays,
                batchSize: batchSize,
                reminderEnabled: reminderEnabled,
                reminderFromMinutes: reminderFromMinutes,
                reminderToMinutes: reminderToMinutes,
                reminderCount: reminderCount,
                checkLearnedDays: checkLearnedDays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String exerciseType,
                required String studiedLang,
                required int weekdays,
                required int batchSize,
                required bool reminderEnabled,
                required int reminderFromMinutes,
                Value<int> reminderToMinutes = const Value.absent(),
                Value<int> reminderCount = const Value.absent(),
                Value<int?> checkLearnedDays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PracticeSchedulesCompanion.insert(
                exerciseType: exerciseType,
                studiedLang: studiedLang,
                weekdays: weekdays,
                batchSize: batchSize,
                reminderEnabled: reminderEnabled,
                reminderFromMinutes: reminderFromMinutes,
                reminderToMinutes: reminderToMinutes,
                reminderCount: reminderCount,
                checkLearnedDays: checkLearnedDays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PracticeSchedulesTable, PracticeScheduleRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PracticeSchedulesTable,
                    PracticeScheduleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PracticeSchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PracticeSchedulesTable,
      PracticeScheduleRow,
      $$PracticeSchedulesTableFilterComposer,
      $$PracticeSchedulesTableOrderingComposer,
      $$PracticeSchedulesTableAnnotationComposer,
      $$PracticeSchedulesTableCreateCompanionBuilder,
      $$PracticeSchedulesTableUpdateCompanionBuilder,
      (
        PracticeScheduleRow,
        BaseReferences<
          _$AppDatabase,
          $PracticeSchedulesTable,
          PracticeScheduleRow
        >,
      ),
      PracticeScheduleRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db, _db.words);
  $$SensesTableTableManager get senses =>
      $$SensesTableTableManager(_db, _db.senses);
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
  $$WordProgressEntriesTableTableManager get wordProgressEntries =>
      $$WordProgressEntriesTableTableManager(_db, _db.wordProgressEntries);
  $$ReviewEventsTableTableManager get reviewEvents =>
      $$ReviewEventsTableTableManager(_db, _db.reviewEvents);
  $$PracticeSchedulesTableTableManager get practiceSchedules =>
      $$PracticeSchedulesTableTableManager(_db, _db.practiceSchedules);
}
