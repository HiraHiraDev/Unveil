// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ChallengesTable extends Challenges
    with TableInfo<$ChallengesTable, Challenge> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallengesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> startDate =
      GeneratedColumn<String>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ChallengesTable.$converterstartDate);
  static const VerificationMeta _lengthDaysMeta = const VerificationMeta(
    'lengthDays',
  );
  @override
  late final GeneratedColumn<int> lengthDays = GeneratedColumn<int>(
    'length_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seedMeta = const VerificationMeta('seed');
  @override
  late final GeneratedColumn<int> seed = GeneratedColumn<int>(
    'seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ChallengeStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ChallengeStatus>($ChallengesTable.$converterstatus);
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
  static const VerificationMeta _seenThroughSlotMeta = const VerificationMeta(
    'seenThroughSlot',
  );
  @override
  late final GeneratedColumn<int> seenThroughSlot = GeneratedColumn<int>(
    'seen_through_slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDate,
    lengthDays,
    intervalDays,
    seed,
    status,
    createdAt,
    seenThroughSlot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challenges';
  @override
  VerificationContext validateIntegrity(
    Insertable<Challenge> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('length_days')) {
      context.handle(
        _lengthDaysMeta,
        lengthDays.isAcceptableOrUnknown(data['length_days']!, _lengthDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_lengthDaysMeta);
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intervalDaysMeta);
    }
    if (data.containsKey('seed')) {
      context.handle(
        _seedMeta,
        seed.isAcceptableOrUnknown(data['seed']!, _seedMeta),
      );
    } else if (isInserting) {
      context.missing(_seedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('seen_through_slot')) {
      context.handle(
        _seenThroughSlotMeta,
        seenThroughSlot.isAcceptableOrUnknown(
          data['seen_through_slot']!,
          _seenThroughSlotMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Challenge map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Challenge(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: $ChallengesTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      lengthDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length_days'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      seed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seed'],
      )!,
      status: $ChallengesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      seenThroughSlot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen_through_slot'],
      )!,
    );
  }

  @override
  $ChallengesTable createAlias(String alias) {
    return $ChallengesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterstartDate =
      const DateKeyConverter();
  static JsonTypeConverter2<ChallengeStatus, String, String> $converterstatus =
      const EnumNameConverter<ChallengeStatus>(ChallengeStatus.values);
}

class Challenge extends DataClass implements Insertable<Challenge> {
  final String id;
  final DateTime startDate;
  final int lengthDays;
  final int intervalDays;

  /// Drives the whole generation (ADR-0007 resolution phase and the ordering
  /// curve), so a sequence can always be reproduced for debugging.
  final int seed;
  final ChallengeStatus status;
  final DateTime createdAt;

  /// Highest slot index whose reveal the user has actually watched.
  ///
  /// Distinct from "unlocked": a day can be unveiled by the calendar without
  /// anyone having seen the moment. Without this the reveal — the core of the
  /// product — would either replay forever or be skipped silently after an
  /// absence. `-1` means nothing has been shown yet.
  final int seenThroughSlot;
  const Challenge({
    required this.id,
    required this.startDate,
    required this.lengthDays,
    required this.intervalDays,
    required this.seed,
    required this.status,
    required this.createdAt,
    required this.seenThroughSlot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['start_date'] = Variable<String>(
        $ChallengesTable.$converterstartDate.toSql(startDate),
      );
    }
    map['length_days'] = Variable<int>(lengthDays);
    map['interval_days'] = Variable<int>(intervalDays);
    map['seed'] = Variable<int>(seed);
    {
      map['status'] = Variable<String>(
        $ChallengesTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['seen_through_slot'] = Variable<int>(seenThroughSlot);
    return map;
  }

  ChallengesCompanion toCompanion(bool nullToAbsent) {
    return ChallengesCompanion(
      id: Value(id),
      startDate: Value(startDate),
      lengthDays: Value(lengthDays),
      intervalDays: Value(intervalDays),
      seed: Value(seed),
      status: Value(status),
      createdAt: Value(createdAt),
      seenThroughSlot: Value(seenThroughSlot),
    );
  }

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Challenge(
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      lengthDays: serializer.fromJson<int>(json['lengthDays']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      seed: serializer.fromJson<int>(json['seed']),
      status: $ChallengesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      seenThroughSlot: serializer.fromJson<int>(json['seenThroughSlot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<DateTime>(startDate),
      'lengthDays': serializer.toJson<int>(lengthDays),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'seed': serializer.toJson<int>(seed),
      'status': serializer.toJson<String>(
        $ChallengesTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'seenThroughSlot': serializer.toJson<int>(seenThroughSlot),
    };
  }

  Challenge copyWith({
    String? id,
    DateTime? startDate,
    int? lengthDays,
    int? intervalDays,
    int? seed,
    ChallengeStatus? status,
    DateTime? createdAt,
    int? seenThroughSlot,
  }) => Challenge(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    lengthDays: lengthDays ?? this.lengthDays,
    intervalDays: intervalDays ?? this.intervalDays,
    seed: seed ?? this.seed,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    seenThroughSlot: seenThroughSlot ?? this.seenThroughSlot,
  );
  Challenge copyWithCompanion(ChallengesCompanion data) {
    return Challenge(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      lengthDays: data.lengthDays.present
          ? data.lengthDays.value
          : this.lengthDays,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      seed: data.seed.present ? data.seed.value : this.seed,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      seenThroughSlot: data.seenThroughSlot.present
          ? data.seenThroughSlot.value
          : this.seenThroughSlot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Challenge(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('lengthDays: $lengthDays, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('seed: $seed, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('seenThroughSlot: $seenThroughSlot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDate,
    lengthDays,
    intervalDays,
    seed,
    status,
    createdAt,
    seenThroughSlot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Challenge &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.lengthDays == this.lengthDays &&
          other.intervalDays == this.intervalDays &&
          other.seed == this.seed &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.seenThroughSlot == this.seenThroughSlot);
}

class ChallengesCompanion extends UpdateCompanion<Challenge> {
  final Value<String> id;
  final Value<DateTime> startDate;
  final Value<int> lengthDays;
  final Value<int> intervalDays;
  final Value<int> seed;
  final Value<ChallengeStatus> status;
  final Value<DateTime> createdAt;
  final Value<int> seenThroughSlot;
  final Value<int> rowid;
  const ChallengesCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.lengthDays = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.seed = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.seenThroughSlot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChallengesCompanion.insert({
    required String id,
    required DateTime startDate,
    required int lengthDays,
    required int intervalDays,
    required int seed,
    required ChallengeStatus status,
    required DateTime createdAt,
    this.seenThroughSlot = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate),
       lengthDays = Value(lengthDays),
       intervalDays = Value(intervalDays),
       seed = Value(seed),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<Challenge> custom({
    Expression<String>? id,
    Expression<String>? startDate,
    Expression<int>? lengthDays,
    Expression<int>? intervalDays,
    Expression<int>? seed,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? seenThroughSlot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (lengthDays != null) 'length_days': lengthDays,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (seed != null) 'seed': seed,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (seenThroughSlot != null) 'seen_through_slot': seenThroughSlot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChallengesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? startDate,
    Value<int>? lengthDays,
    Value<int>? intervalDays,
    Value<int>? seed,
    Value<ChallengeStatus>? status,
    Value<DateTime>? createdAt,
    Value<int>? seenThroughSlot,
    Value<int>? rowid,
  }) {
    return ChallengesCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      lengthDays: lengthDays ?? this.lengthDays,
      intervalDays: intervalDays ?? this.intervalDays,
      seed: seed ?? this.seed,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      seenThroughSlot: seenThroughSlot ?? this.seenThroughSlot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(
        $ChallengesTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (lengthDays.present) {
      map['length_days'] = Variable<int>(lengthDays.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (seed.present) {
      map['seed'] = Variable<int>(seed.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ChallengesTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (seenThroughSlot.present) {
      map['seen_through_slot'] = Variable<int>(seenThroughSlot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallengesCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('lengthDays: $lengthDays, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('seed: $seed, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('seenThroughSlot: $seenThroughSlot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnveilSlotsTable extends UnveilSlots
    with TableInfo<$UnveilSlotsTable, UnveilSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnveilSlotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<String> challengeId = GeneratedColumn<String>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challenges (id)',
    ),
  );
  static const VerificationMeta _slotIndexMeta = const VerificationMeta(
    'slotIndex',
  );
  @override
  late final GeneratedColumn<int> slotIndex = GeneratedColumn<int>(
    'slot_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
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
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<int> weight = GeneratedColumn<int>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    challengeId,
    slotIndex,
    activityId,
    label,
    category,
    weight,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'unveil_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<UnveilSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('slot_index')) {
      context.handle(
        _slotIndexMeta,
        slotIndex.isAcceptableOrUnknown(data['slot_index']!, _slotIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIndexMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {challengeId, slotIndex};
  @override
  UnveilSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UnveilSlot(
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge_id'],
      )!,
      slotIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot_index'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weight'],
      )!,
    );
  }

  @override
  $UnveilSlotsTable createAlias(String alias) {
    return $UnveilSlotsTable(attachedDatabase, alias);
  }
}

class UnveilSlot extends DataClass implements Insertable<UnveilSlot> {
  final String challengeId;
  final int slotIndex;
  final String activityId;
  final String label;
  final String category;
  final int weight;
  const UnveilSlot({
    required this.challengeId,
    required this.slotIndex,
    required this.activityId,
    required this.label,
    required this.category,
    required this.weight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['challenge_id'] = Variable<String>(challengeId);
    map['slot_index'] = Variable<int>(slotIndex);
    map['activity_id'] = Variable<String>(activityId);
    map['label'] = Variable<String>(label);
    map['category'] = Variable<String>(category);
    map['weight'] = Variable<int>(weight);
    return map;
  }

  UnveilSlotsCompanion toCompanion(bool nullToAbsent) {
    return UnveilSlotsCompanion(
      challengeId: Value(challengeId),
      slotIndex: Value(slotIndex),
      activityId: Value(activityId),
      label: Value(label),
      category: Value(category),
      weight: Value(weight),
    );
  }

  factory UnveilSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UnveilSlot(
      challengeId: serializer.fromJson<String>(json['challengeId']),
      slotIndex: serializer.fromJson<int>(json['slotIndex']),
      activityId: serializer.fromJson<String>(json['activityId']),
      label: serializer.fromJson<String>(json['label']),
      category: serializer.fromJson<String>(json['category']),
      weight: serializer.fromJson<int>(json['weight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'challengeId': serializer.toJson<String>(challengeId),
      'slotIndex': serializer.toJson<int>(slotIndex),
      'activityId': serializer.toJson<String>(activityId),
      'label': serializer.toJson<String>(label),
      'category': serializer.toJson<String>(category),
      'weight': serializer.toJson<int>(weight),
    };
  }

  UnveilSlot copyWith({
    String? challengeId,
    int? slotIndex,
    String? activityId,
    String? label,
    String? category,
    int? weight,
  }) => UnveilSlot(
    challengeId: challengeId ?? this.challengeId,
    slotIndex: slotIndex ?? this.slotIndex,
    activityId: activityId ?? this.activityId,
    label: label ?? this.label,
    category: category ?? this.category,
    weight: weight ?? this.weight,
  );
  UnveilSlot copyWithCompanion(UnveilSlotsCompanion data) {
    return UnveilSlot(
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
      slotIndex: data.slotIndex.present ? data.slotIndex.value : this.slotIndex,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      label: data.label.present ? data.label.value : this.label,
      category: data.category.present ? data.category.value : this.category,
      weight: data.weight.present ? data.weight.value : this.weight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UnveilSlot(')
          ..write('challengeId: $challengeId, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('activityId: $activityId, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('weight: $weight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(challengeId, slotIndex, activityId, label, category, weight);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UnveilSlot &&
          other.challengeId == this.challengeId &&
          other.slotIndex == this.slotIndex &&
          other.activityId == this.activityId &&
          other.label == this.label &&
          other.category == this.category &&
          other.weight == this.weight);
}

class UnveilSlotsCompanion extends UpdateCompanion<UnveilSlot> {
  final Value<String> challengeId;
  final Value<int> slotIndex;
  final Value<String> activityId;
  final Value<String> label;
  final Value<String> category;
  final Value<int> weight;
  final Value<int> rowid;
  const UnveilSlotsCompanion({
    this.challengeId = const Value.absent(),
    this.slotIndex = const Value.absent(),
    this.activityId = const Value.absent(),
    this.label = const Value.absent(),
    this.category = const Value.absent(),
    this.weight = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnveilSlotsCompanion.insert({
    required String challengeId,
    required int slotIndex,
    required String activityId,
    required String label,
    required String category,
    required int weight,
    this.rowid = const Value.absent(),
  }) : challengeId = Value(challengeId),
       slotIndex = Value(slotIndex),
       activityId = Value(activityId),
       label = Value(label),
       category = Value(category),
       weight = Value(weight);
  static Insertable<UnveilSlot> custom({
    Expression<String>? challengeId,
    Expression<int>? slotIndex,
    Expression<String>? activityId,
    Expression<String>? label,
    Expression<String>? category,
    Expression<int>? weight,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (challengeId != null) 'challenge_id': challengeId,
      if (slotIndex != null) 'slot_index': slotIndex,
      if (activityId != null) 'activity_id': activityId,
      if (label != null) 'label': label,
      if (category != null) 'category': category,
      if (weight != null) 'weight': weight,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnveilSlotsCompanion copyWith({
    Value<String>? challengeId,
    Value<int>? slotIndex,
    Value<String>? activityId,
    Value<String>? label,
    Value<String>? category,
    Value<int>? weight,
    Value<int>? rowid,
  }) {
    return UnveilSlotsCompanion(
      challengeId: challengeId ?? this.challengeId,
      slotIndex: slotIndex ?? this.slotIndex,
      activityId: activityId ?? this.activityId,
      label: label ?? this.label,
      category: category ?? this.category,
      weight: weight ?? this.weight,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (challengeId.present) {
      map['challenge_id'] = Variable<String>(challengeId.value);
    }
    if (slotIndex.present) {
      map['slot_index'] = Variable<int>(slotIndex.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (weight.present) {
      map['weight'] = Variable<int>(weight.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnveilSlotsCompanion(')
          ..write('challengeId: $challengeId, ')
          ..write('slotIndex: $slotIndex, ')
          ..write('activityId: $activityId, ')
          ..write('label: $label, ')
          ..write('category: $category, ')
          ..write('weight: $weight, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyCompletionsTable extends DailyCompletions
    with TableInfo<$DailyCompletionsTable, DailyCompletion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<String> challengeId = GeneratedColumn<String>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challenges (id)',
    ),
  );
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DailyCompletionsTable.$converterdate);
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    challengeId,
    activityId,
    date,
    isCompleted,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyCompletion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isCompletedMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {challengeId, activityId, date};
  @override
  DailyCompletion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyCompletion(
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge_id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_id'],
      )!,
      date: $DailyCompletionsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $DailyCompletionsTable createAlias(String alias) {
    return $DailyCompletionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterdate =
      const DateKeyConverter();
}

class DailyCompletion extends DataClass implements Insertable<DailyCompletion> {
  final String challengeId;
  final String activityId;
  final DateTime date;
  final bool isCompleted;
  final DateTime? completedAt;
  const DailyCompletion({
    required this.challengeId,
    required this.activityId,
    required this.date,
    required this.isCompleted,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['challenge_id'] = Variable<String>(challengeId);
    map['activity_id'] = Variable<String>(activityId);
    {
      map['date'] = Variable<String>(
        $DailyCompletionsTable.$converterdate.toSql(date),
      );
    }
    map['is_completed'] = Variable<bool>(isCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  DailyCompletionsCompanion toCompanion(bool nullToAbsent) {
    return DailyCompletionsCompanion(
      challengeId: Value(challengeId),
      activityId: Value(activityId),
      date: Value(date),
      isCompleted: Value(isCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory DailyCompletion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyCompletion(
      challengeId: serializer.fromJson<String>(json['challengeId']),
      activityId: serializer.fromJson<String>(json['activityId']),
      date: serializer.fromJson<DateTime>(json['date']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'challengeId': serializer.toJson<String>(challengeId),
      'activityId': serializer.toJson<String>(activityId),
      'date': serializer.toJson<DateTime>(date),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  DailyCompletion copyWith({
    String? challengeId,
    String? activityId,
    DateTime? date,
    bool? isCompleted,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => DailyCompletion(
    challengeId: challengeId ?? this.challengeId,
    activityId: activityId ?? this.activityId,
    date: date ?? this.date,
    isCompleted: isCompleted ?? this.isCompleted,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  DailyCompletion copyWithCompanion(DailyCompletionsCompanion data) {
    return DailyCompletion(
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      date: data.date.present ? data.date.value : this.date,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyCompletion(')
          ..write('challengeId: $challengeId, ')
          ..write('activityId: $activityId, ')
          ..write('date: $date, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(challengeId, activityId, date, isCompleted, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyCompletion &&
          other.challengeId == this.challengeId &&
          other.activityId == this.activityId &&
          other.date == this.date &&
          other.isCompleted == this.isCompleted &&
          other.completedAt == this.completedAt);
}

class DailyCompletionsCompanion extends UpdateCompanion<DailyCompletion> {
  final Value<String> challengeId;
  final Value<String> activityId;
  final Value<DateTime> date;
  final Value<bool> isCompleted;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const DailyCompletionsCompanion({
    this.challengeId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.date = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyCompletionsCompanion.insert({
    required String challengeId,
    required String activityId,
    required DateTime date,
    required bool isCompleted,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : challengeId = Value(challengeId),
       activityId = Value(activityId),
       date = Value(date),
       isCompleted = Value(isCompleted);
  static Insertable<DailyCompletion> custom({
    Expression<String>? challengeId,
    Expression<String>? activityId,
    Expression<String>? date,
    Expression<bool>? isCompleted,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (challengeId != null) 'challenge_id': challengeId,
      if (activityId != null) 'activity_id': activityId,
      if (date != null) 'date': date,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyCompletionsCompanion copyWith({
    Value<String>? challengeId,
    Value<String>? activityId,
    Value<DateTime>? date,
    Value<bool>? isCompleted,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return DailyCompletionsCompanion(
      challengeId: challengeId ?? this.challengeId,
      activityId: activityId ?? this.activityId,
      date: date ?? this.date,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (challengeId.present) {
      map['challenge_id'] = Variable<String>(challengeId.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $DailyCompletionsTable.$converterdate.toSql(date.value),
      );
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyCompletionsCompanion(')
          ..write('challengeId: $challengeId, ')
          ..write('activityId: $activityId, ')
          ..write('date: $date, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PausePeriodsTable extends PausePeriods
    with TableInfo<$PausePeriodsTable, PausePeriod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PausePeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _challengeIdMeta = const VerificationMeta(
    'challengeId',
  );
  @override
  late final GeneratedColumn<String> challengeId = GeneratedColumn<String>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challenges (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> startedOn =
      GeneratedColumn<String>(
        'started_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PausePeriodsTable.$converterstartedOn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> endedOn =
      GeneratedColumn<String>(
        'ended_on',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PausePeriodsTable.$converterendedOnn);
  @override
  List<GeneratedColumn> get $columns => [challengeId, startedOn, endedOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pause_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<PausePeriod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(
          data['challenge_id']!,
          _challengeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {challengeId, startedOn};
  @override
  PausePeriod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PausePeriod(
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}challenge_id'],
      )!,
      startedOn: $PausePeriodsTable.$converterstartedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}started_on'],
        )!,
      ),
      endedOn: $PausePeriodsTable.$converterendedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ended_on'],
        ),
      ),
    );
  }

  @override
  $PausePeriodsTable createAlias(String alias) {
    return $PausePeriodsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterstartedOn =
      const DateKeyConverter();
  static TypeConverter<DateTime, String> $converterendedOn =
      const DateKeyConverter();
  static TypeConverter<DateTime?, String?> $converterendedOnn =
      NullAwareTypeConverter.wrap($converterendedOn);
}

class PausePeriod extends DataClass implements Insertable<PausePeriod> {
  final String challengeId;
  final DateTime startedOn;
  final DateTime? endedOn;
  const PausePeriod({
    required this.challengeId,
    required this.startedOn,
    this.endedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['challenge_id'] = Variable<String>(challengeId);
    {
      map['started_on'] = Variable<String>(
        $PausePeriodsTable.$converterstartedOn.toSql(startedOn),
      );
    }
    if (!nullToAbsent || endedOn != null) {
      map['ended_on'] = Variable<String>(
        $PausePeriodsTable.$converterendedOnn.toSql(endedOn),
      );
    }
    return map;
  }

  PausePeriodsCompanion toCompanion(bool nullToAbsent) {
    return PausePeriodsCompanion(
      challengeId: Value(challengeId),
      startedOn: Value(startedOn),
      endedOn: endedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endedOn),
    );
  }

  factory PausePeriod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PausePeriod(
      challengeId: serializer.fromJson<String>(json['challengeId']),
      startedOn: serializer.fromJson<DateTime>(json['startedOn']),
      endedOn: serializer.fromJson<DateTime?>(json['endedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'challengeId': serializer.toJson<String>(challengeId),
      'startedOn': serializer.toJson<DateTime>(startedOn),
      'endedOn': serializer.toJson<DateTime?>(endedOn),
    };
  }

  PausePeriod copyWith({
    String? challengeId,
    DateTime? startedOn,
    Value<DateTime?> endedOn = const Value.absent(),
  }) => PausePeriod(
    challengeId: challengeId ?? this.challengeId,
    startedOn: startedOn ?? this.startedOn,
    endedOn: endedOn.present ? endedOn.value : this.endedOn,
  );
  PausePeriod copyWithCompanion(PausePeriodsCompanion data) {
    return PausePeriod(
      challengeId: data.challengeId.present
          ? data.challengeId.value
          : this.challengeId,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      endedOn: data.endedOn.present ? data.endedOn.value : this.endedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PausePeriod(')
          ..write('challengeId: $challengeId, ')
          ..write('startedOn: $startedOn, ')
          ..write('endedOn: $endedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(challengeId, startedOn, endedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PausePeriod &&
          other.challengeId == this.challengeId &&
          other.startedOn == this.startedOn &&
          other.endedOn == this.endedOn);
}

class PausePeriodsCompanion extends UpdateCompanion<PausePeriod> {
  final Value<String> challengeId;
  final Value<DateTime> startedOn;
  final Value<DateTime?> endedOn;
  final Value<int> rowid;
  const PausePeriodsCompanion({
    this.challengeId = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PausePeriodsCompanion.insert({
    required String challengeId,
    required DateTime startedOn,
    this.endedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : challengeId = Value(challengeId),
       startedOn = Value(startedOn);
  static Insertable<PausePeriod> custom({
    Expression<String>? challengeId,
    Expression<String>? startedOn,
    Expression<String>? endedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (challengeId != null) 'challenge_id': challengeId,
      if (startedOn != null) 'started_on': startedOn,
      if (endedOn != null) 'ended_on': endedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PausePeriodsCompanion copyWith({
    Value<String>? challengeId,
    Value<DateTime>? startedOn,
    Value<DateTime?>? endedOn,
    Value<int>? rowid,
  }) {
    return PausePeriodsCompanion(
      challengeId: challengeId ?? this.challengeId,
      startedOn: startedOn ?? this.startedOn,
      endedOn: endedOn ?? this.endedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (challengeId.present) {
      map['challenge_id'] = Variable<String>(challengeId.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<String>(
        $PausePeriodsTable.$converterstartedOn.toSql(startedOn.value),
      );
    }
    if (endedOn.present) {
      map['ended_on'] = Variable<String>(
        $PausePeriodsTable.$converterendedOnn.toSql(endedOn.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PausePeriodsCompanion(')
          ..write('challengeId: $challengeId, ')
          ..write('startedOn: $startedOn, ')
          ..write('endedOn: $endedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppStatesTable extends AppStates
    with TableInfo<$AppStatesTable, AppState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppStatesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String>
  maxSeenLocalDate = GeneratedColumn<String>(
    'max_seen_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($AppStatesTable.$convertermaxSeenLocalDaten);
  static const VerificationMeta _notifyAtHourMeta = const VerificationMeta(
    'notifyAtHour',
  );
  @override
  late final GeneratedColumn<int> notifyAtHour = GeneratedColumn<int>(
    'notify_at_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _notifyAtMinuteMeta = const VerificationMeta(
    'notifyAtMinute',
  );
  @override
  late final GeneratedColumn<int> notifyAtMinute = GeneratedColumn<int>(
    'notify_at_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    maxSeenLocalDate,
    notifyAtHour,
    notifyAtMinute,
    notificationsEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('notify_at_hour')) {
      context.handle(
        _notifyAtHourMeta,
        notifyAtHour.isAcceptableOrUnknown(
          data['notify_at_hour']!,
          _notifyAtHourMeta,
        ),
      );
    }
    if (data.containsKey('notify_at_minute')) {
      context.handle(
        _notifyAtMinuteMeta,
        notifyAtMinute.isAcceptableOrUnknown(
          data['notify_at_minute']!,
          _notifyAtMinuteMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppState(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      maxSeenLocalDate: $AppStatesTable.$convertermaxSeenLocalDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}max_seen_local_date'],
        ),
      ),
      notifyAtHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_at_hour'],
      )!,
      notifyAtMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notify_at_minute'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
    );
  }

  @override
  $AppStatesTable createAlias(String alias) {
    return $AppStatesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $convertermaxSeenLocalDate =
      const DateKeyConverter();
  static TypeConverter<DateTime?, String?> $convertermaxSeenLocalDaten =
      NullAwareTypeConverter.wrap($convertermaxSeenLocalDate);
}

class AppState extends DataClass implements Insertable<AppState> {
  final int id;

  /// Highest local date ever observed. The clock guard freezes progression at
  /// this date if the device clock moves backwards (ADR-0003).
  final DateTime? maxSeenLocalDate;
  final int notifyAtHour;
  final int notifyAtMinute;
  final bool notificationsEnabled;
  const AppState({
    required this.id,
    this.maxSeenLocalDate,
    required this.notifyAtHour,
    required this.notifyAtMinute,
    required this.notificationsEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || maxSeenLocalDate != null) {
      map['max_seen_local_date'] = Variable<String>(
        $AppStatesTable.$convertermaxSeenLocalDaten.toSql(maxSeenLocalDate),
      );
    }
    map['notify_at_hour'] = Variable<int>(notifyAtHour);
    map['notify_at_minute'] = Variable<int>(notifyAtMinute);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    return map;
  }

  AppStatesCompanion toCompanion(bool nullToAbsent) {
    return AppStatesCompanion(
      id: Value(id),
      maxSeenLocalDate: maxSeenLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSeenLocalDate),
      notifyAtHour: Value(notifyAtHour),
      notifyAtMinute: Value(notifyAtMinute),
      notificationsEnabled: Value(notificationsEnabled),
    );
  }

  factory AppState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppState(
      id: serializer.fromJson<int>(json['id']),
      maxSeenLocalDate: serializer.fromJson<DateTime?>(
        json['maxSeenLocalDate'],
      ),
      notifyAtHour: serializer.fromJson<int>(json['notifyAtHour']),
      notifyAtMinute: serializer.fromJson<int>(json['notifyAtMinute']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'maxSeenLocalDate': serializer.toJson<DateTime?>(maxSeenLocalDate),
      'notifyAtHour': serializer.toJson<int>(notifyAtHour),
      'notifyAtMinute': serializer.toJson<int>(notifyAtMinute),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
    };
  }

  AppState copyWith({
    int? id,
    Value<DateTime?> maxSeenLocalDate = const Value.absent(),
    int? notifyAtHour,
    int? notifyAtMinute,
    bool? notificationsEnabled,
  }) => AppState(
    id: id ?? this.id,
    maxSeenLocalDate: maxSeenLocalDate.present
        ? maxSeenLocalDate.value
        : this.maxSeenLocalDate,
    notifyAtHour: notifyAtHour ?? this.notifyAtHour,
    notifyAtMinute: notifyAtMinute ?? this.notifyAtMinute,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );
  AppState copyWithCompanion(AppStatesCompanion data) {
    return AppState(
      id: data.id.present ? data.id.value : this.id,
      maxSeenLocalDate: data.maxSeenLocalDate.present
          ? data.maxSeenLocalDate.value
          : this.maxSeenLocalDate,
      notifyAtHour: data.notifyAtHour.present
          ? data.notifyAtHour.value
          : this.notifyAtHour,
      notifyAtMinute: data.notifyAtMinute.present
          ? data.notifyAtMinute.value
          : this.notifyAtMinute,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppState(')
          ..write('id: $id, ')
          ..write('maxSeenLocalDate: $maxSeenLocalDate, ')
          ..write('notifyAtHour: $notifyAtHour, ')
          ..write('notifyAtMinute: $notifyAtMinute, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    maxSeenLocalDate,
    notifyAtHour,
    notifyAtMinute,
    notificationsEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppState &&
          other.id == this.id &&
          other.maxSeenLocalDate == this.maxSeenLocalDate &&
          other.notifyAtHour == this.notifyAtHour &&
          other.notifyAtMinute == this.notifyAtMinute &&
          other.notificationsEnabled == this.notificationsEnabled);
}

class AppStatesCompanion extends UpdateCompanion<AppState> {
  final Value<int> id;
  final Value<DateTime?> maxSeenLocalDate;
  final Value<int> notifyAtHour;
  final Value<int> notifyAtMinute;
  final Value<bool> notificationsEnabled;
  const AppStatesCompanion({
    this.id = const Value.absent(),
    this.maxSeenLocalDate = const Value.absent(),
    this.notifyAtHour = const Value.absent(),
    this.notifyAtMinute = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
  });
  AppStatesCompanion.insert({
    this.id = const Value.absent(),
    this.maxSeenLocalDate = const Value.absent(),
    this.notifyAtHour = const Value.absent(),
    this.notifyAtMinute = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
  });
  static Insertable<AppState> custom({
    Expression<int>? id,
    Expression<String>? maxSeenLocalDate,
    Expression<int>? notifyAtHour,
    Expression<int>? notifyAtMinute,
    Expression<bool>? notificationsEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (maxSeenLocalDate != null) 'max_seen_local_date': maxSeenLocalDate,
      if (notifyAtHour != null) 'notify_at_hour': notifyAtHour,
      if (notifyAtMinute != null) 'notify_at_minute': notifyAtMinute,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
    });
  }

  AppStatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? maxSeenLocalDate,
    Value<int>? notifyAtHour,
    Value<int>? notifyAtMinute,
    Value<bool>? notificationsEnabled,
  }) {
    return AppStatesCompanion(
      id: id ?? this.id,
      maxSeenLocalDate: maxSeenLocalDate ?? this.maxSeenLocalDate,
      notifyAtHour: notifyAtHour ?? this.notifyAtHour,
      notifyAtMinute: notifyAtMinute ?? this.notifyAtMinute,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (maxSeenLocalDate.present) {
      map['max_seen_local_date'] = Variable<String>(
        $AppStatesTable.$convertermaxSeenLocalDaten.toSql(
          maxSeenLocalDate.value,
        ),
      );
    }
    if (notifyAtHour.present) {
      map['notify_at_hour'] = Variable<int>(notifyAtHour.value);
    }
    if (notifyAtMinute.present) {
      map['notify_at_minute'] = Variable<int>(notifyAtMinute.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppStatesCompanion(')
          ..write('id: $id, ')
          ..write('maxSeenLocalDate: $maxSeenLocalDate, ')
          ..write('notifyAtHour: $notifyAtHour, ')
          ..write('notifyAtMinute: $notifyAtMinute, ')
          ..write('notificationsEnabled: $notificationsEnabled')
          ..write(')'))
        .toString();
  }
}

abstract class _$UnveilDatabase extends GeneratedDatabase {
  _$UnveilDatabase(QueryExecutor e) : super(e);
  $UnveilDatabaseManager get managers => $UnveilDatabaseManager(this);
  late final $ChallengesTable challenges = $ChallengesTable(this);
  late final $UnveilSlotsTable unveilSlots = $UnveilSlotsTable(this);
  late final $DailyCompletionsTable dailyCompletions = $DailyCompletionsTable(
    this,
  );
  late final $PausePeriodsTable pausePeriods = $PausePeriodsTable(this);
  late final $AppStatesTable appStates = $AppStatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    challenges,
    unveilSlots,
    dailyCompletions,
    pausePeriods,
    appStates,
  ];
}

typedef $$ChallengesTableCreateCompanionBuilder =
    ChallengesCompanion Function({
      required String id,
      required DateTime startDate,
      required int lengthDays,
      required int intervalDays,
      required int seed,
      required ChallengeStatus status,
      required DateTime createdAt,
      Value<int> seenThroughSlot,
      Value<int> rowid,
    });
typedef $$ChallengesTableUpdateCompanionBuilder =
    ChallengesCompanion Function({
      Value<String> id,
      Value<DateTime> startDate,
      Value<int> lengthDays,
      Value<int> intervalDays,
      Value<int> seed,
      Value<ChallengeStatus> status,
      Value<DateTime> createdAt,
      Value<int> seenThroughSlot,
      Value<int> rowid,
    });

final class $$ChallengesTableReferences
    extends BaseReferences<_$UnveilDatabase, $ChallengesTable, Challenge> {
  $$ChallengesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UnveilSlotsTable, List<UnveilSlot>>
  _unveilSlotsRefsTable(_$UnveilDatabase db) => MultiTypedResultKey.fromTable(
    db.unveilSlots,
    aliasName: 'challenges__id__unveil_slots__challenge_id',
  );

  $$UnveilSlotsTableProcessedTableManager get unveilSlotsRefs {
    final manager = $$UnveilSlotsTableTableManager(
      $_db,
      $_db.unveilSlots,
    ).filter((f) => f.challengeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_unveilSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DailyCompletionsTable, List<DailyCompletion>>
  _dailyCompletionsRefsTable(_$UnveilDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.dailyCompletions,
        aliasName: 'challenges__id__daily_completions__challenge_id',
      );

  $$DailyCompletionsTableProcessedTableManager get dailyCompletionsRefs {
    final manager = $$DailyCompletionsTableTableManager(
      $_db,
      $_db.dailyCompletions,
    ).filter((f) => f.challengeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dailyCompletionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PausePeriodsTable, List<PausePeriod>>
  _pausePeriodsRefsTable(_$UnveilDatabase db) => MultiTypedResultKey.fromTable(
    db.pausePeriods,
    aliasName: 'challenges__id__pause_periods__challenge_id',
  );

  $$PausePeriodsTableProcessedTableManager get pausePeriodsRefs {
    final manager = $$PausePeriodsTableTableManager(
      $_db,
      $_db.pausePeriods,
    ).filter((f) => f.challengeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pausePeriodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChallengesTableFilterComposer
    extends Composer<_$UnveilDatabase, $ChallengesTable> {
  $$ChallengesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get lengthDays => $composableBuilder(
    column: $table.lengthDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ChallengeStatus, ChallengeStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seenThroughSlot => $composableBuilder(
    column: $table.seenThroughSlot,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> unveilSlotsRefs(
    Expression<bool> Function($$UnveilSlotsTableFilterComposer f) f,
  ) {
    final $$UnveilSlotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.unveilSlots,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnveilSlotsTableFilterComposer(
            $db: $db,
            $table: $db.unveilSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dailyCompletionsRefs(
    Expression<bool> Function($$DailyCompletionsTableFilterComposer f) f,
  ) {
    final $$DailyCompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyCompletions,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyCompletionsTableFilterComposer(
            $db: $db,
            $table: $db.dailyCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pausePeriodsRefs(
    Expression<bool> Function($$PausePeriodsTableFilterComposer f) f,
  ) {
    final $$PausePeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pausePeriods,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PausePeriodsTableFilterComposer(
            $db: $db,
            $table: $db.pausePeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallengesTableOrderingComposer
    extends Composer<_$UnveilDatabase, $ChallengesTable> {
  $$ChallengesTableOrderingComposer({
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

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lengthDays => $composableBuilder(
    column: $table.lengthDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seed => $composableBuilder(
    column: $table.seed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seenThroughSlot => $composableBuilder(
    column: $table.seenThroughSlot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChallengesTableAnnotationComposer
    extends Composer<_$UnveilDatabase, $ChallengesTable> {
  $$ChallengesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get lengthDays => $composableBuilder(
    column: $table.lengthDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seed =>
      $composableBuilder(column: $table.seed, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ChallengeStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get seenThroughSlot => $composableBuilder(
    column: $table.seenThroughSlot,
    builder: (column) => column,
  );

  Expression<T> unveilSlotsRefs<T extends Object>(
    Expression<T> Function($$UnveilSlotsTableAnnotationComposer a) f,
  ) {
    final $$UnveilSlotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.unveilSlots,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UnveilSlotsTableAnnotationComposer(
            $db: $db,
            $table: $db.unveilSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dailyCompletionsRefs<T extends Object>(
    Expression<T> Function($$DailyCompletionsTableAnnotationComposer a) f,
  ) {
    final $$DailyCompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dailyCompletions,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DailyCompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.dailyCompletions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pausePeriodsRefs<T extends Object>(
    Expression<T> Function($$PausePeriodsTableAnnotationComposer a) f,
  ) {
    final $$PausePeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pausePeriods,
      getReferencedColumn: (t) => t.challengeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PausePeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.pausePeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallengesTableTableManager
    extends
        RootTableManager<
          _$UnveilDatabase,
          $ChallengesTable,
          Challenge,
          $$ChallengesTableFilterComposer,
          $$ChallengesTableOrderingComposer,
          $$ChallengesTableAnnotationComposer,
          $$ChallengesTableCreateCompanionBuilder,
          $$ChallengesTableUpdateCompanionBuilder,
          (Challenge, $$ChallengesTableReferences),
          Challenge,
          PrefetchHooks Function({
            bool unveilSlotsRefs,
            bool dailyCompletionsRefs,
            bool pausePeriodsRefs,
          })
        > {
  $$ChallengesTableTableManager(_$UnveilDatabase db, $ChallengesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallengesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallengesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallengesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<int> lengthDays = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int> seed = const Value.absent(),
                Value<ChallengeStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> seenThroughSlot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengesCompanion(
                id: id,
                startDate: startDate,
                lengthDays: lengthDays,
                intervalDays: intervalDays,
                seed: seed,
                status: status,
                createdAt: createdAt,
                seenThroughSlot: seenThroughSlot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime startDate,
                required int lengthDays,
                required int intervalDays,
                required int seed,
                required ChallengeStatus status,
                required DateTime createdAt,
                Value<int> seenThroughSlot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChallengesCompanion.insert(
                id: id,
                startDate: startDate,
                lengthDays: lengthDays,
                intervalDays: intervalDays,
                seed: seed,
                status: status,
                createdAt: createdAt,
                seenThroughSlot: seenThroughSlot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChallengesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                unveilSlotsRefs = false,
                dailyCompletionsRefs = false,
                pausePeriodsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (unveilSlotsRefs) db.unveilSlots,
                    if (dailyCompletionsRefs) db.dailyCompletions,
                    if (pausePeriodsRefs) db.pausePeriods,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (unveilSlotsRefs)
                        await $_getPrefetchedData<
                          Challenge,
                          $ChallengesTable,
                          UnveilSlot
                        >(
                          currentTable: table,
                          referencedTable: $$ChallengesTableReferences
                              ._unveilSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallengesTableReferences(
                                db,
                                table,
                                p0,
                              ).unveilSlotsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challengeId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (dailyCompletionsRefs)
                        await $_getPrefetchedData<
                          Challenge,
                          $ChallengesTable,
                          DailyCompletion
                        >(
                          currentTable: table,
                          referencedTable: $$ChallengesTableReferences
                              ._dailyCompletionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallengesTableReferences(
                                db,
                                table,
                                p0,
                              ).dailyCompletionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challengeId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pausePeriodsRefs)
                        await $_getPrefetchedData<
                          Challenge,
                          $ChallengesTable,
                          PausePeriod
                        >(
                          currentTable: table,
                          referencedTable: $$ChallengesTableReferences
                              ._pausePeriodsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallengesTableReferences(
                                db,
                                table,
                                p0,
                              ).pausePeriodsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challengeId == item.id,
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

typedef $$ChallengesTableProcessedTableManager =
    ProcessedTableManager<
      _$UnveilDatabase,
      $ChallengesTable,
      Challenge,
      $$ChallengesTableFilterComposer,
      $$ChallengesTableOrderingComposer,
      $$ChallengesTableAnnotationComposer,
      $$ChallengesTableCreateCompanionBuilder,
      $$ChallengesTableUpdateCompanionBuilder,
      (Challenge, $$ChallengesTableReferences),
      Challenge,
      PrefetchHooks Function({
        bool unveilSlotsRefs,
        bool dailyCompletionsRefs,
        bool pausePeriodsRefs,
      })
    >;
typedef $$UnveilSlotsTableCreateCompanionBuilder =
    UnveilSlotsCompanion Function({
      required String challengeId,
      required int slotIndex,
      required String activityId,
      required String label,
      required String category,
      required int weight,
      Value<int> rowid,
    });
typedef $$UnveilSlotsTableUpdateCompanionBuilder =
    UnveilSlotsCompanion Function({
      Value<String> challengeId,
      Value<int> slotIndex,
      Value<String> activityId,
      Value<String> label,
      Value<String> category,
      Value<int> weight,
      Value<int> rowid,
    });

final class $$UnveilSlotsTableReferences
    extends BaseReferences<_$UnveilDatabase, $UnveilSlotsTable, UnveilSlot> {
  $$UnveilSlotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChallengesTable _challengeIdTable(_$UnveilDatabase db) =>
      db.challenges.createAlias('unveil_slots__challenge_id__challenges__id');

  $$ChallengesTableProcessedTableManager get challengeId {
    final $_column = $_itemColumn<String>('challenge_id')!;

    final manager = $$ChallengesTableTableManager(
      $_db,
      $_db.challenges,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challengeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UnveilSlotsTableFilterComposer
    extends Composer<_$UnveilDatabase, $UnveilSlotsTable> {
  $$UnveilSlotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallengesTableFilterComposer get challengeId {
    final $$ChallengesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableFilterComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnveilSlotsTableOrderingComposer
    extends Composer<_$UnveilDatabase, $UnveilSlotsTable> {
  $$UnveilSlotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get slotIndex => $composableBuilder(
    column: $table.slotIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallengesTableOrderingComposer get challengeId {
    final $$ChallengesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableOrderingComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnveilSlotsTableAnnotationComposer
    extends Composer<_$UnveilDatabase, $UnveilSlotsTable> {
  $$UnveilSlotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get slotIndex =>
      $composableBuilder(column: $table.slotIndex, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  $$ChallengesTableAnnotationComposer get challengeId {
    final $$ChallengesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableAnnotationComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UnveilSlotsTableTableManager
    extends
        RootTableManager<
          _$UnveilDatabase,
          $UnveilSlotsTable,
          UnveilSlot,
          $$UnveilSlotsTableFilterComposer,
          $$UnveilSlotsTableOrderingComposer,
          $$UnveilSlotsTableAnnotationComposer,
          $$UnveilSlotsTableCreateCompanionBuilder,
          $$UnveilSlotsTableUpdateCompanionBuilder,
          (UnveilSlot, $$UnveilSlotsTableReferences),
          UnveilSlot,
          PrefetchHooks Function({bool challengeId})
        > {
  $$UnveilSlotsTableTableManager(_$UnveilDatabase db, $UnveilSlotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnveilSlotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnveilSlotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnveilSlotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> challengeId = const Value.absent(),
                Value<int> slotIndex = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<int> weight = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnveilSlotsCompanion(
                challengeId: challengeId,
                slotIndex: slotIndex,
                activityId: activityId,
                label: label,
                category: category,
                weight: weight,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String challengeId,
                required int slotIndex,
                required String activityId,
                required String label,
                required String category,
                required int weight,
                Value<int> rowid = const Value.absent(),
              }) => UnveilSlotsCompanion.insert(
                challengeId: challengeId,
                slotIndex: slotIndex,
                activityId: activityId,
                label: label,
                category: category,
                weight: weight,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UnveilSlotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challengeId = false}) {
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
                    if (challengeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challengeId,
                                referencedTable: $$UnveilSlotsTableReferences
                                    ._challengeIdTable(db),
                                referencedColumn: $$UnveilSlotsTableReferences
                                    ._challengeIdTable(db)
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

typedef $$UnveilSlotsTableProcessedTableManager =
    ProcessedTableManager<
      _$UnveilDatabase,
      $UnveilSlotsTable,
      UnveilSlot,
      $$UnveilSlotsTableFilterComposer,
      $$UnveilSlotsTableOrderingComposer,
      $$UnveilSlotsTableAnnotationComposer,
      $$UnveilSlotsTableCreateCompanionBuilder,
      $$UnveilSlotsTableUpdateCompanionBuilder,
      (UnveilSlot, $$UnveilSlotsTableReferences),
      UnveilSlot,
      PrefetchHooks Function({bool challengeId})
    >;
typedef $$DailyCompletionsTableCreateCompanionBuilder =
    DailyCompletionsCompanion Function({
      required String challengeId,
      required String activityId,
      required DateTime date,
      required bool isCompleted,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });
typedef $$DailyCompletionsTableUpdateCompanionBuilder =
    DailyCompletionsCompanion Function({
      Value<String> challengeId,
      Value<String> activityId,
      Value<DateTime> date,
      Value<bool> isCompleted,
      Value<DateTime?> completedAt,
      Value<int> rowid,
    });

final class $$DailyCompletionsTableReferences
    extends
        BaseReferences<
          _$UnveilDatabase,
          $DailyCompletionsTable,
          DailyCompletion
        > {
  $$DailyCompletionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChallengesTable _challengeIdTable(_$UnveilDatabase db) => db
      .challenges
      .createAlias('daily_completions__challenge_id__challenges__id');

  $$ChallengesTableProcessedTableManager get challengeId {
    final $_column = $_itemColumn<String>('challenge_id')!;

    final manager = $$ChallengesTableTableManager(
      $_db,
      $_db.challenges,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challengeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DailyCompletionsTableFilterComposer
    extends Composer<_$UnveilDatabase, $DailyCompletionsTable> {
  $$DailyCompletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallengesTableFilterComposer get challengeId {
    final $$ChallengesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableFilterComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyCompletionsTableOrderingComposer
    extends Composer<_$UnveilDatabase, $DailyCompletionsTable> {
  $$DailyCompletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallengesTableOrderingComposer get challengeId {
    final $$ChallengesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableOrderingComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyCompletionsTableAnnotationComposer
    extends Composer<_$UnveilDatabase, $DailyCompletionsTable> {
  $$DailyCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get activityId => $composableBuilder(
    column: $table.activityId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$ChallengesTableAnnotationComposer get challengeId {
    final $$ChallengesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableAnnotationComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DailyCompletionsTableTableManager
    extends
        RootTableManager<
          _$UnveilDatabase,
          $DailyCompletionsTable,
          DailyCompletion,
          $$DailyCompletionsTableFilterComposer,
          $$DailyCompletionsTableOrderingComposer,
          $$DailyCompletionsTableAnnotationComposer,
          $$DailyCompletionsTableCreateCompanionBuilder,
          $$DailyCompletionsTableUpdateCompanionBuilder,
          (DailyCompletion, $$DailyCompletionsTableReferences),
          DailyCompletion,
          PrefetchHooks Function({bool challengeId})
        > {
  $$DailyCompletionsTableTableManager(
    _$UnveilDatabase db,
    $DailyCompletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyCompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> challengeId = const Value.absent(),
                Value<String> activityId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyCompletionsCompanion(
                challengeId: challengeId,
                activityId: activityId,
                date: date,
                isCompleted: isCompleted,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String challengeId,
                required String activityId,
                required DateTime date,
                required bool isCompleted,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyCompletionsCompanion.insert(
                challengeId: challengeId,
                activityId: activityId,
                date: date,
                isCompleted: isCompleted,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DailyCompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challengeId = false}) {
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
                    if (challengeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challengeId,
                                referencedTable:
                                    $$DailyCompletionsTableReferences
                                        ._challengeIdTable(db),
                                referencedColumn:
                                    $$DailyCompletionsTableReferences
                                        ._challengeIdTable(db)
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

typedef $$DailyCompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UnveilDatabase,
      $DailyCompletionsTable,
      DailyCompletion,
      $$DailyCompletionsTableFilterComposer,
      $$DailyCompletionsTableOrderingComposer,
      $$DailyCompletionsTableAnnotationComposer,
      $$DailyCompletionsTableCreateCompanionBuilder,
      $$DailyCompletionsTableUpdateCompanionBuilder,
      (DailyCompletion, $$DailyCompletionsTableReferences),
      DailyCompletion,
      PrefetchHooks Function({bool challengeId})
    >;
typedef $$PausePeriodsTableCreateCompanionBuilder =
    PausePeriodsCompanion Function({
      required String challengeId,
      required DateTime startedOn,
      Value<DateTime?> endedOn,
      Value<int> rowid,
    });
typedef $$PausePeriodsTableUpdateCompanionBuilder =
    PausePeriodsCompanion Function({
      Value<String> challengeId,
      Value<DateTime> startedOn,
      Value<DateTime?> endedOn,
      Value<int> rowid,
    });

final class $$PausePeriodsTableReferences
    extends BaseReferences<_$UnveilDatabase, $PausePeriodsTable, PausePeriod> {
  $$PausePeriodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChallengesTable _challengeIdTable(_$UnveilDatabase db) =>
      db.challenges.createAlias('pause_periods__challenge_id__challenges__id');

  $$ChallengesTableProcessedTableManager get challengeId {
    final $_column = $_itemColumn<String>('challenge_id')!;

    final manager = $$ChallengesTableTableManager(
      $_db,
      $_db.challenges,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challengeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PausePeriodsTableFilterComposer
    extends Composer<_$UnveilDatabase, $PausePeriodsTable> {
  $$PausePeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get startedOn =>
      $composableBuilder(
        column: $table.startedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String> get endedOn =>
      $composableBuilder(
        column: $table.endedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ChallengesTableFilterComposer get challengeId {
    final $$ChallengesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableFilterComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PausePeriodsTableOrderingComposer
    extends Composer<_$UnveilDatabase, $PausePeriodsTable> {
  $$PausePeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedOn => $composableBuilder(
    column: $table.endedOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallengesTableOrderingComposer get challengeId {
    final $$ChallengesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableOrderingComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PausePeriodsTableAnnotationComposer
    extends Composer<_$UnveilDatabase, $PausePeriodsTable> {
  $$PausePeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get endedOn =>
      $composableBuilder(column: $table.endedOn, builder: (column) => column);

  $$ChallengesTableAnnotationComposer get challengeId {
    final $$ChallengesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challengeId,
      referencedTable: $db.challenges,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallengesTableAnnotationComposer(
            $db: $db,
            $table: $db.challenges,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PausePeriodsTableTableManager
    extends
        RootTableManager<
          _$UnveilDatabase,
          $PausePeriodsTable,
          PausePeriod,
          $$PausePeriodsTableFilterComposer,
          $$PausePeriodsTableOrderingComposer,
          $$PausePeriodsTableAnnotationComposer,
          $$PausePeriodsTableCreateCompanionBuilder,
          $$PausePeriodsTableUpdateCompanionBuilder,
          (PausePeriod, $$PausePeriodsTableReferences),
          PausePeriod,
          PrefetchHooks Function({bool challengeId})
        > {
  $$PausePeriodsTableTableManager(_$UnveilDatabase db, $PausePeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PausePeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PausePeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PausePeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> challengeId = const Value.absent(),
                Value<DateTime> startedOn = const Value.absent(),
                Value<DateTime?> endedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PausePeriodsCompanion(
                challengeId: challengeId,
                startedOn: startedOn,
                endedOn: endedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String challengeId,
                required DateTime startedOn,
                Value<DateTime?> endedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PausePeriodsCompanion.insert(
                challengeId: challengeId,
                startedOn: startedOn,
                endedOn: endedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PausePeriodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challengeId = false}) {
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
                    if (challengeId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challengeId,
                                referencedTable: $$PausePeriodsTableReferences
                                    ._challengeIdTable(db),
                                referencedColumn: $$PausePeriodsTableReferences
                                    ._challengeIdTable(db)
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

typedef $$PausePeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$UnveilDatabase,
      $PausePeriodsTable,
      PausePeriod,
      $$PausePeriodsTableFilterComposer,
      $$PausePeriodsTableOrderingComposer,
      $$PausePeriodsTableAnnotationComposer,
      $$PausePeriodsTableCreateCompanionBuilder,
      $$PausePeriodsTableUpdateCompanionBuilder,
      (PausePeriod, $$PausePeriodsTableReferences),
      PausePeriod,
      PrefetchHooks Function({bool challengeId})
    >;
typedef $$AppStatesTableCreateCompanionBuilder =
    AppStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> maxSeenLocalDate,
      Value<int> notifyAtHour,
      Value<int> notifyAtMinute,
      Value<bool> notificationsEnabled,
    });
typedef $$AppStatesTableUpdateCompanionBuilder =
    AppStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> maxSeenLocalDate,
      Value<int> notifyAtHour,
      Value<int> notifyAtMinute,
      Value<bool> notificationsEnabled,
    });

class $$AppStatesTableFilterComposer
    extends Composer<_$UnveilDatabase, $AppStatesTable> {
  $$AppStatesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime?, DateTime, String>
  get maxSeenLocalDate => $composableBuilder(
    column: $table.maxSeenLocalDate,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get notifyAtHour => $composableBuilder(
    column: $table.notifyAtHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifyAtMinute => $composableBuilder(
    column: $table.notifyAtMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppStatesTableOrderingComposer
    extends Composer<_$UnveilDatabase, $AppStatesTable> {
  $$AppStatesTableOrderingComposer({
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

  ColumnOrderings<String> get maxSeenLocalDate => $composableBuilder(
    column: $table.maxSeenLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyAtHour => $composableBuilder(
    column: $table.notifyAtHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifyAtMinute => $composableBuilder(
    column: $table.notifyAtMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppStatesTableAnnotationComposer
    extends Composer<_$UnveilDatabase, $AppStatesTable> {
  $$AppStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, String> get maxSeenLocalDate =>
      $composableBuilder(
        column: $table.maxSeenLocalDate,
        builder: (column) => column,
      );

  GeneratedColumn<int> get notifyAtHour => $composableBuilder(
    column: $table.notifyAtHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notifyAtMinute => $composableBuilder(
    column: $table.notifyAtMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );
}

class $$AppStatesTableTableManager
    extends
        RootTableManager<
          _$UnveilDatabase,
          $AppStatesTable,
          AppState,
          $$AppStatesTableFilterComposer,
          $$AppStatesTableOrderingComposer,
          $$AppStatesTableAnnotationComposer,
          $$AppStatesTableCreateCompanionBuilder,
          $$AppStatesTableUpdateCompanionBuilder,
          (
            AppState,
            BaseReferences<_$UnveilDatabase, $AppStatesTable, AppState>,
          ),
          AppState,
          PrefetchHooks Function()
        > {
  $$AppStatesTableTableManager(_$UnveilDatabase db, $AppStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> maxSeenLocalDate = const Value.absent(),
                Value<int> notifyAtHour = const Value.absent(),
                Value<int> notifyAtMinute = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => AppStatesCompanion(
                id: id,
                maxSeenLocalDate: maxSeenLocalDate,
                notifyAtHour: notifyAtHour,
                notifyAtMinute: notifyAtMinute,
                notificationsEnabled: notificationsEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> maxSeenLocalDate = const Value.absent(),
                Value<int> notifyAtHour = const Value.absent(),
                Value<int> notifyAtMinute = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
              }) => AppStatesCompanion.insert(
                id: id,
                maxSeenLocalDate: maxSeenLocalDate,
                notifyAtHour: notifyAtHour,
                notifyAtMinute: notifyAtMinute,
                notificationsEnabled: notificationsEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$UnveilDatabase,
      $AppStatesTable,
      AppState,
      $$AppStatesTableFilterComposer,
      $$AppStatesTableOrderingComposer,
      $$AppStatesTableAnnotationComposer,
      $$AppStatesTableCreateCompanionBuilder,
      $$AppStatesTableUpdateCompanionBuilder,
      (AppState, BaseReferences<_$UnveilDatabase, $AppStatesTable, AppState>),
      AppState,
      PrefetchHooks Function()
    >;

class $UnveilDatabaseManager {
  final _$UnveilDatabase _db;
  $UnveilDatabaseManager(this._db);
  $$ChallengesTableTableManager get challenges =>
      $$ChallengesTableTableManager(_db, _db.challenges);
  $$UnveilSlotsTableTableManager get unveilSlots =>
      $$UnveilSlotsTableTableManager(_db, _db.unveilSlots);
  $$DailyCompletionsTableTableManager get dailyCompletions =>
      $$DailyCompletionsTableTableManager(_db, _db.dailyCompletions);
  $$PausePeriodsTableTableManager get pausePeriods =>
      $$PausePeriodsTableTableManager(_db, _db.pausePeriods);
  $$AppStatesTableTableManager get appStates =>
      $$AppStatesTableTableManager(_db, _db.appStates);
}
