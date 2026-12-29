// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $LoansTable extends Loans with TableInfo<$LoansTable, Loan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoansTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lenderMeta = const VerificationMeta('lender');
  @override
  late final GeneratedColumn<String> lender = GeneratedColumn<String>(
    'lender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LoanCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LoanCategory>($LoansTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<InterestMethod, String> method =
      GeneratedColumn<String>(
        'method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InterestMethod>($LoansTable.$convertermethod);
  @override
  late final GeneratedColumnWithTypeConverter<InterestRest, String> rest =
      GeneratedColumn<String>(
        'rest',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InterestRest>($LoansTable.$converterrest);
  static const VerificationMeta _principalMeta = const VerificationMeta(
    'principal',
  );
  @override
  late final GeneratedColumn<int> principal = GeneratedColumn<int>(
    'principal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> startDate =
      GeneratedColumn<int>(
        'start_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LoansTable.$converterstartDate);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> firstEmi =
      GeneratedColumn<int>(
        'first_emi',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LoansTable.$converterfirstEmi);
  static const VerificationMeta _tenureMeta = const VerificationMeta('tenure');
  @override
  late final GeneratedColumn<int> tenure = GeneratedColumn<int>(
    'tenure',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emiOverrideMeta = const VerificationMeta(
    'emiOverride',
  );
  @override
  late final GeneratedColumn<int> emiOverride = GeneratedColumn<int>(
    'emi_override',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _reminderDaysMeta = const VerificationMeta(
    'reminderDays',
  );
  @override
  late final GeneratedColumn<String> reminderDays = GeneratedColumn<String>(
    'reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    lender,
    category,
    method,
    rest,
    principal,
    rate,
    startDate,
    firstEmi,
    tenure,
    emiOverride,
    parentId,
    reminderDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Loan> instance, {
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
    if (data.containsKey('lender')) {
      context.handle(
        _lenderMeta,
        lender.isAcceptableOrUnknown(data['lender']!, _lenderMeta),
      );
    } else if (isInserting) {
      context.missing(_lenderMeta);
    }
    if (data.containsKey('principal')) {
      context.handle(
        _principalMeta,
        principal.isAcceptableOrUnknown(data['principal']!, _principalMeta),
      );
    } else if (isInserting) {
      context.missing(_principalMeta);
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    } else if (isInserting) {
      context.missing(_rateMeta);
    }
    if (data.containsKey('tenure')) {
      context.handle(
        _tenureMeta,
        tenure.isAcceptableOrUnknown(data['tenure']!, _tenureMeta),
      );
    } else if (isInserting) {
      context.missing(_tenureMeta);
    }
    if (data.containsKey('emi_override')) {
      context.handle(
        _emiOverrideMeta,
        emiOverride.isAcceptableOrUnknown(
          data['emi_override']!,
          _emiOverrideMeta,
        ),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('reminder_days')) {
      context.handle(
        _reminderDaysMeta,
        reminderDays.isAcceptableOrUnknown(
          data['reminder_days']!,
          _reminderDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Loan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Loan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lender'],
      )!,
      category: $LoansTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      method: $LoansTable.$convertermethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}method'],
        )!,
      ),
      rest: $LoansTable.$converterrest.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rest'],
        )!,
      ),
      principal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal'],
      )!,
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate'],
      )!,
      startDate: $LoansTable.$converterstartDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}start_date'],
        )!,
      ),
      firstEmi: $LoansTable.$converterfirstEmi.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}first_emi'],
        )!,
      ),
      tenure: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tenure'],
      )!,
      emiOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emi_override'],
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      reminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_days'],
      )!,
    );
  }

  @override
  $LoansTable createAlias(String alias) {
    return $LoansTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LoanCategory, String, String> $convertercategory =
      const EnumNameConverter<LoanCategory>(LoanCategory.values);
  static JsonTypeConverter2<InterestMethod, String, String> $convertermethod =
      const EnumNameConverter<InterestMethod>(InterestMethod.values);
  static JsonTypeConverter2<InterestRest, String, String> $converterrest =
      const EnumNameConverter<InterestRest>(InterestRest.values);
  static TypeConverter<DateTime, int> $converterstartDate =
      const DateConverter();
  static TypeConverter<DateTime, int> $converterfirstEmi =
      const DateConverter();
}

class Loan extends DataClass implements Insertable<Loan> {
  final int id;
  final String name;
  final String lender;
  final LoanCategory category;
  final InterestMethod method;
  final InterestRest rest;
  final int principal;
  final double rate;
  final DateTime startDate;
  final DateTime firstEmi;
  final int tenure;
  final int? emiOverride;
  final int? parentId;

  /// Comma separated days before the due date.
  final String reminderDays;
  const Loan({
    required this.id,
    required this.name,
    required this.lender,
    required this.category,
    required this.method,
    required this.rest,
    required this.principal,
    required this.rate,
    required this.startDate,
    required this.firstEmi,
    required this.tenure,
    this.emiOverride,
    this.parentId,
    required this.reminderDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['lender'] = Variable<String>(lender);
    {
      map['category'] = Variable<String>(
        $LoansTable.$convertercategory.toSql(category),
      );
    }
    {
      map['method'] = Variable<String>(
        $LoansTable.$convertermethod.toSql(method),
      );
    }
    {
      map['rest'] = Variable<String>($LoansTable.$converterrest.toSql(rest));
    }
    map['principal'] = Variable<int>(principal);
    map['rate'] = Variable<double>(rate);
    {
      map['start_date'] = Variable<int>(
        $LoansTable.$converterstartDate.toSql(startDate),
      );
    }
    {
      map['first_emi'] = Variable<int>(
        $LoansTable.$converterfirstEmi.toSql(firstEmi),
      );
    }
    map['tenure'] = Variable<int>(tenure);
    if (!nullToAbsent || emiOverride != null) {
      map['emi_override'] = Variable<int>(emiOverride);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['reminder_days'] = Variable<String>(reminderDays);
    return map;
  }

  LoansCompanion toCompanion(bool nullToAbsent) {
    return LoansCompanion(
      id: Value(id),
      name: Value(name),
      lender: Value(lender),
      category: Value(category),
      method: Value(method),
      rest: Value(rest),
      principal: Value(principal),
      rate: Value(rate),
      startDate: Value(startDate),
      firstEmi: Value(firstEmi),
      tenure: Value(tenure),
      emiOverride: emiOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(emiOverride),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      reminderDays: Value(reminderDays),
    );
  }

  factory Loan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Loan(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lender: serializer.fromJson<String>(json['lender']),
      category: $LoansTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      method: $LoansTable.$convertermethod.fromJson(
        serializer.fromJson<String>(json['method']),
      ),
      rest: $LoansTable.$converterrest.fromJson(
        serializer.fromJson<String>(json['rest']),
      ),
      principal: serializer.fromJson<int>(json['principal']),
      rate: serializer.fromJson<double>(json['rate']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      firstEmi: serializer.fromJson<DateTime>(json['firstEmi']),
      tenure: serializer.fromJson<int>(json['tenure']),
      emiOverride: serializer.fromJson<int?>(json['emiOverride']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      reminderDays: serializer.fromJson<String>(json['reminderDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'lender': serializer.toJson<String>(lender),
      'category': serializer.toJson<String>(
        $LoansTable.$convertercategory.toJson(category),
      ),
      'method': serializer.toJson<String>(
        $LoansTable.$convertermethod.toJson(method),
      ),
      'rest': serializer.toJson<String>(
        $LoansTable.$converterrest.toJson(rest),
      ),
      'principal': serializer.toJson<int>(principal),
      'rate': serializer.toJson<double>(rate),
      'startDate': serializer.toJson<DateTime>(startDate),
      'firstEmi': serializer.toJson<DateTime>(firstEmi),
      'tenure': serializer.toJson<int>(tenure),
      'emiOverride': serializer.toJson<int?>(emiOverride),
      'parentId': serializer.toJson<int?>(parentId),
      'reminderDays': serializer.toJson<String>(reminderDays),
    };
  }

  Loan copyWith({
    int? id,
    String? name,
    String? lender,
    LoanCategory? category,
    InterestMethod? method,
    InterestRest? rest,
    int? principal,
    double? rate,
    DateTime? startDate,
    DateTime? firstEmi,
    int? tenure,
    Value<int?> emiOverride = const Value.absent(),
    Value<int?> parentId = const Value.absent(),
    String? reminderDays,
  }) => Loan(
    id: id ?? this.id,
    name: name ?? this.name,
    lender: lender ?? this.lender,
    category: category ?? this.category,
    method: method ?? this.method,
    rest: rest ?? this.rest,
    principal: principal ?? this.principal,
    rate: rate ?? this.rate,
    startDate: startDate ?? this.startDate,
    firstEmi: firstEmi ?? this.firstEmi,
    tenure: tenure ?? this.tenure,
    emiOverride: emiOverride.present ? emiOverride.value : this.emiOverride,
    parentId: parentId.present ? parentId.value : this.parentId,
    reminderDays: reminderDays ?? this.reminderDays,
  );
  Loan copyWithCompanion(LoansCompanion data) {
    return Loan(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lender: data.lender.present ? data.lender.value : this.lender,
      category: data.category.present ? data.category.value : this.category,
      method: data.method.present ? data.method.value : this.method,
      rest: data.rest.present ? data.rest.value : this.rest,
      principal: data.principal.present ? data.principal.value : this.principal,
      rate: data.rate.present ? data.rate.value : this.rate,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      firstEmi: data.firstEmi.present ? data.firstEmi.value : this.firstEmi,
      tenure: data.tenure.present ? data.tenure.value : this.tenure,
      emiOverride: data.emiOverride.present
          ? data.emiOverride.value
          : this.emiOverride,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      reminderDays: data.reminderDays.present
          ? data.reminderDays.value
          : this.reminderDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Loan(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lender: $lender, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('rest: $rest, ')
          ..write('principal: $principal, ')
          ..write('rate: $rate, ')
          ..write('startDate: $startDate, ')
          ..write('firstEmi: $firstEmi, ')
          ..write('tenure: $tenure, ')
          ..write('emiOverride: $emiOverride, ')
          ..write('parentId: $parentId, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    lender,
    category,
    method,
    rest,
    principal,
    rate,
    startDate,
    firstEmi,
    tenure,
    emiOverride,
    parentId,
    reminderDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Loan &&
          other.id == this.id &&
          other.name == this.name &&
          other.lender == this.lender &&
          other.category == this.category &&
          other.method == this.method &&
          other.rest == this.rest &&
          other.principal == this.principal &&
          other.rate == this.rate &&
          other.startDate == this.startDate &&
          other.firstEmi == this.firstEmi &&
          other.tenure == this.tenure &&
          other.emiOverride == this.emiOverride &&
          other.parentId == this.parentId &&
          other.reminderDays == this.reminderDays);
}

class LoansCompanion extends UpdateCompanion<Loan> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> lender;
  final Value<LoanCategory> category;
  final Value<InterestMethod> method;
  final Value<InterestRest> rest;
  final Value<int> principal;
  final Value<double> rate;
  final Value<DateTime> startDate;
  final Value<DateTime> firstEmi;
  final Value<int> tenure;
  final Value<int?> emiOverride;
  final Value<int?> parentId;
  final Value<String> reminderDays;
  const LoansCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lender = const Value.absent(),
    this.category = const Value.absent(),
    this.method = const Value.absent(),
    this.rest = const Value.absent(),
    this.principal = const Value.absent(),
    this.rate = const Value.absent(),
    this.startDate = const Value.absent(),
    this.firstEmi = const Value.absent(),
    this.tenure = const Value.absent(),
    this.emiOverride = const Value.absent(),
    this.parentId = const Value.absent(),
    this.reminderDays = const Value.absent(),
  });
  LoansCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String lender,
    required LoanCategory category,
    required InterestMethod method,
    required InterestRest rest,
    required int principal,
    required double rate,
    required DateTime startDate,
    required DateTime firstEmi,
    required int tenure,
    this.emiOverride = const Value.absent(),
    this.parentId = const Value.absent(),
    required String reminderDays,
  }) : name = Value(name),
       lender = Value(lender),
       category = Value(category),
       method = Value(method),
       rest = Value(rest),
       principal = Value(principal),
       rate = Value(rate),
       startDate = Value(startDate),
       firstEmi = Value(firstEmi),
       tenure = Value(tenure),
       reminderDays = Value(reminderDays);
  static Insertable<Loan> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? lender,
    Expression<String>? category,
    Expression<String>? method,
    Expression<String>? rest,
    Expression<int>? principal,
    Expression<double>? rate,
    Expression<int>? startDate,
    Expression<int>? firstEmi,
    Expression<int>? tenure,
    Expression<int>? emiOverride,
    Expression<int>? parentId,
    Expression<String>? reminderDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lender != null) 'lender': lender,
      if (category != null) 'category': category,
      if (method != null) 'method': method,
      if (rest != null) 'rest': rest,
      if (principal != null) 'principal': principal,
      if (rate != null) 'rate': rate,
      if (startDate != null) 'start_date': startDate,
      if (firstEmi != null) 'first_emi': firstEmi,
      if (tenure != null) 'tenure': tenure,
      if (emiOverride != null) 'emi_override': emiOverride,
      if (parentId != null) 'parent_id': parentId,
      if (reminderDays != null) 'reminder_days': reminderDays,
    });
  }

  LoansCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? lender,
    Value<LoanCategory>? category,
    Value<InterestMethod>? method,
    Value<InterestRest>? rest,
    Value<int>? principal,
    Value<double>? rate,
    Value<DateTime>? startDate,
    Value<DateTime>? firstEmi,
    Value<int>? tenure,
    Value<int?>? emiOverride,
    Value<int?>? parentId,
    Value<String>? reminderDays,
  }) {
    return LoansCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lender: lender ?? this.lender,
      category: category ?? this.category,
      method: method ?? this.method,
      rest: rest ?? this.rest,
      principal: principal ?? this.principal,
      rate: rate ?? this.rate,
      startDate: startDate ?? this.startDate,
      firstEmi: firstEmi ?? this.firstEmi,
      tenure: tenure ?? this.tenure,
      emiOverride: emiOverride ?? this.emiOverride,
      parentId: parentId ?? this.parentId,
      reminderDays: reminderDays ?? this.reminderDays,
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
    if (lender.present) {
      map['lender'] = Variable<String>(lender.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $LoansTable.$convertercategory.toSql(category.value),
      );
    }
    if (method.present) {
      map['method'] = Variable<String>(
        $LoansTable.$convertermethod.toSql(method.value),
      );
    }
    if (rest.present) {
      map['rest'] = Variable<String>(
        $LoansTable.$converterrest.toSql(rest.value),
      );
    }
    if (principal.present) {
      map['principal'] = Variable<int>(principal.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<int>(
        $LoansTable.$converterstartDate.toSql(startDate.value),
      );
    }
    if (firstEmi.present) {
      map['first_emi'] = Variable<int>(
        $LoansTable.$converterfirstEmi.toSql(firstEmi.value),
      );
    }
    if (tenure.present) {
      map['tenure'] = Variable<int>(tenure.value);
    }
    if (emiOverride.present) {
      map['emi_override'] = Variable<int>(emiOverride.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (reminderDays.present) {
      map['reminder_days'] = Variable<String>(reminderDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoansCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lender: $lender, ')
          ..write('category: $category, ')
          ..write('method: $method, ')
          ..write('rest: $rest, ')
          ..write('principal: $principal, ')
          ..write('rate: $rate, ')
          ..write('startDate: $startDate, ')
          ..write('firstEmi: $firstEmi, ')
          ..write('tenure: $tenure, ')
          ..write('emiOverride: $emiOverride, ')
          ..write('parentId: $parentId, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }
}

class $RepeatPrepaysTable extends RepeatPrepays
    with TableInfo<$RepeatPrepaysTable, RepeatPrepay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepeatPrepaysTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> startedOn =
      GeneratedColumn<int>(
        'started_on',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RepeatPrepaysTable.$converterstartedOn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> nextDate =
      GeneratedColumn<int>(
        'next_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RepeatPrepaysTable.$converternextDate);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _everyMonthsMeta = const VerificationMeta(
    'everyMonths',
  );
  @override
  late final GeneratedColumn<int> everyMonths = GeneratedColumn<int>(
    'every_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> endsOn =
      GeneratedColumn<int>(
        'ends_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($RepeatPrepaysTable.$converterendsOnn);
  static const VerificationMeta _stepUpMeta = const VerificationMeta('stepUp');
  @override
  late final GeneratedColumn<double> stepUp = GeneratedColumn<double>(
    'step_up',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EmiEffect, String> effect =
      GeneratedColumn<String>(
        'effect',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EmiEffect>($RepeatPrepaysTable.$convertereffect);
  static const VerificationMeta _reminderDaysMeta = const VerificationMeta(
    'reminderDays',
  );
  @override
  late final GeneratedColumn<String> reminderDays = GeneratedColumn<String>(
    'reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loanId,
    amount,
    startedOn,
    nextDate,
    day,
    everyMonths,
    endsOn,
    stepUp,
    effect,
    reminderDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repeat_prepays';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepeatPrepay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('every_months')) {
      context.handle(
        _everyMonthsMeta,
        everyMonths.isAcceptableOrUnknown(
          data['every_months']!,
          _everyMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_everyMonthsMeta);
    }
    if (data.containsKey('step_up')) {
      context.handle(
        _stepUpMeta,
        stepUp.isAcceptableOrUnknown(data['step_up']!, _stepUpMeta),
      );
    }
    if (data.containsKey('reminder_days')) {
      context.handle(
        _reminderDaysMeta,
        reminderDays.isAcceptableOrUnknown(
          data['reminder_days']!,
          _reminderDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RepeatPrepay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepeatPrepay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      startedOn: $RepeatPrepaysTable.$converterstartedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}started_on'],
        )!,
      ),
      nextDate: $RepeatPrepaysTable.$converternextDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}next_date'],
        )!,
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      everyMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_months'],
      )!,
      endsOn: $RepeatPrepaysTable.$converterendsOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ends_on'],
        ),
      ),
      stepUp: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}step_up'],
      )!,
      effect: $RepeatPrepaysTable.$convertereffect.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}effect'],
        )!,
      ),
      reminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_days'],
      )!,
    );
  }

  @override
  $RepeatPrepaysTable createAlias(String alias) {
    return $RepeatPrepaysTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterstartedOn =
      const DateConverter();
  static TypeConverter<DateTime, int> $converternextDate =
      const DateConverter();
  static TypeConverter<DateTime, int> $converterendsOn = const DateConverter();
  static TypeConverter<DateTime?, int?> $converterendsOnn =
      NullAwareTypeConverter.wrap($converterendsOn);
  static JsonTypeConverter2<EmiEffect, String, String> $convertereffect =
      const EnumNameConverter<EmiEffect>(EmiEffect.values);
}

class RepeatPrepay extends DataClass implements Insertable<RepeatPrepay> {
  final int id;
  final int loanId;

  /// What it was on [startedOn], before any yearly increase.
  final int amount;
  final DateTime startedOn;
  final DateTime nextDate;
  final int day;
  final int everyMonths;

  /// Null means until the loan ends.
  final DateTime? endsOn;

  /// Yearly increase in percent.
  final double stepUp;
  final EmiEffect effect;
  final String reminderDays;
  const RepeatPrepay({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.startedOn,
    required this.nextDate,
    required this.day,
    required this.everyMonths,
    this.endsOn,
    required this.stepUp,
    required this.effect,
    required this.reminderDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    map['amount'] = Variable<int>(amount);
    {
      map['started_on'] = Variable<int>(
        $RepeatPrepaysTable.$converterstartedOn.toSql(startedOn),
      );
    }
    {
      map['next_date'] = Variable<int>(
        $RepeatPrepaysTable.$converternextDate.toSql(nextDate),
      );
    }
    map['day'] = Variable<int>(day);
    map['every_months'] = Variable<int>(everyMonths);
    if (!nullToAbsent || endsOn != null) {
      map['ends_on'] = Variable<int>(
        $RepeatPrepaysTable.$converterendsOnn.toSql(endsOn),
      );
    }
    map['step_up'] = Variable<double>(stepUp);
    {
      map['effect'] = Variable<String>(
        $RepeatPrepaysTable.$convertereffect.toSql(effect),
      );
    }
    map['reminder_days'] = Variable<String>(reminderDays);
    return map;
  }

  RepeatPrepaysCompanion toCompanion(bool nullToAbsent) {
    return RepeatPrepaysCompanion(
      id: Value(id),
      loanId: Value(loanId),
      amount: Value(amount),
      startedOn: Value(startedOn),
      nextDate: Value(nextDate),
      day: Value(day),
      everyMonths: Value(everyMonths),
      endsOn: endsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endsOn),
      stepUp: Value(stepUp),
      effect: Value(effect),
      reminderDays: Value(reminderDays),
    );
  }

  factory RepeatPrepay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepeatPrepay(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      amount: serializer.fromJson<int>(json['amount']),
      startedOn: serializer.fromJson<DateTime>(json['startedOn']),
      nextDate: serializer.fromJson<DateTime>(json['nextDate']),
      day: serializer.fromJson<int>(json['day']),
      everyMonths: serializer.fromJson<int>(json['everyMonths']),
      endsOn: serializer.fromJson<DateTime?>(json['endsOn']),
      stepUp: serializer.fromJson<double>(json['stepUp']),
      effect: $RepeatPrepaysTable.$convertereffect.fromJson(
        serializer.fromJson<String>(json['effect']),
      ),
      reminderDays: serializer.fromJson<String>(json['reminderDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'amount': serializer.toJson<int>(amount),
      'startedOn': serializer.toJson<DateTime>(startedOn),
      'nextDate': serializer.toJson<DateTime>(nextDate),
      'day': serializer.toJson<int>(day),
      'everyMonths': serializer.toJson<int>(everyMonths),
      'endsOn': serializer.toJson<DateTime?>(endsOn),
      'stepUp': serializer.toJson<double>(stepUp),
      'effect': serializer.toJson<String>(
        $RepeatPrepaysTable.$convertereffect.toJson(effect),
      ),
      'reminderDays': serializer.toJson<String>(reminderDays),
    };
  }

  RepeatPrepay copyWith({
    int? id,
    int? loanId,
    int? amount,
    DateTime? startedOn,
    DateTime? nextDate,
    int? day,
    int? everyMonths,
    Value<DateTime?> endsOn = const Value.absent(),
    double? stepUp,
    EmiEffect? effect,
    String? reminderDays,
  }) => RepeatPrepay(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    amount: amount ?? this.amount,
    startedOn: startedOn ?? this.startedOn,
    nextDate: nextDate ?? this.nextDate,
    day: day ?? this.day,
    everyMonths: everyMonths ?? this.everyMonths,
    endsOn: endsOn.present ? endsOn.value : this.endsOn,
    stepUp: stepUp ?? this.stepUp,
    effect: effect ?? this.effect,
    reminderDays: reminderDays ?? this.reminderDays,
  );
  RepeatPrepay copyWithCompanion(RepeatPrepaysCompanion data) {
    return RepeatPrepay(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      amount: data.amount.present ? data.amount.value : this.amount,
      startedOn: data.startedOn.present ? data.startedOn.value : this.startedOn,
      nextDate: data.nextDate.present ? data.nextDate.value : this.nextDate,
      day: data.day.present ? data.day.value : this.day,
      everyMonths: data.everyMonths.present
          ? data.everyMonths.value
          : this.everyMonths,
      endsOn: data.endsOn.present ? data.endsOn.value : this.endsOn,
      stepUp: data.stepUp.present ? data.stepUp.value : this.stepUp,
      effect: data.effect.present ? data.effect.value : this.effect,
      reminderDays: data.reminderDays.present
          ? data.reminderDays.value
          : this.reminderDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepeatPrepay(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('amount: $amount, ')
          ..write('startedOn: $startedOn, ')
          ..write('nextDate: $nextDate, ')
          ..write('day: $day, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('endsOn: $endsOn, ')
          ..write('stepUp: $stepUp, ')
          ..write('effect: $effect, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loanId,
    amount,
    startedOn,
    nextDate,
    day,
    everyMonths,
    endsOn,
    stepUp,
    effect,
    reminderDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepeatPrepay &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.amount == this.amount &&
          other.startedOn == this.startedOn &&
          other.nextDate == this.nextDate &&
          other.day == this.day &&
          other.everyMonths == this.everyMonths &&
          other.endsOn == this.endsOn &&
          other.stepUp == this.stepUp &&
          other.effect == this.effect &&
          other.reminderDays == this.reminderDays);
}

class RepeatPrepaysCompanion extends UpdateCompanion<RepeatPrepay> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<int> amount;
  final Value<DateTime> startedOn;
  final Value<DateTime> nextDate;
  final Value<int> day;
  final Value<int> everyMonths;
  final Value<DateTime?> endsOn;
  final Value<double> stepUp;
  final Value<EmiEffect> effect;
  final Value<String> reminderDays;
  const RepeatPrepaysCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.amount = const Value.absent(),
    this.startedOn = const Value.absent(),
    this.nextDate = const Value.absent(),
    this.day = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.endsOn = const Value.absent(),
    this.stepUp = const Value.absent(),
    this.effect = const Value.absent(),
    this.reminderDays = const Value.absent(),
  });
  RepeatPrepaysCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required int amount,
    required DateTime startedOn,
    required DateTime nextDate,
    required int day,
    required int everyMonths,
    this.endsOn = const Value.absent(),
    this.stepUp = const Value.absent(),
    required EmiEffect effect,
    required String reminderDays,
  }) : loanId = Value(loanId),
       amount = Value(amount),
       startedOn = Value(startedOn),
       nextDate = Value(nextDate),
       day = Value(day),
       everyMonths = Value(everyMonths),
       effect = Value(effect),
       reminderDays = Value(reminderDays);
  static Insertable<RepeatPrepay> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<int>? amount,
    Expression<int>? startedOn,
    Expression<int>? nextDate,
    Expression<int>? day,
    Expression<int>? everyMonths,
    Expression<int>? endsOn,
    Expression<double>? stepUp,
    Expression<String>? effect,
    Expression<String>? reminderDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (amount != null) 'amount': amount,
      if (startedOn != null) 'started_on': startedOn,
      if (nextDate != null) 'next_date': nextDate,
      if (day != null) 'day': day,
      if (everyMonths != null) 'every_months': everyMonths,
      if (endsOn != null) 'ends_on': endsOn,
      if (stepUp != null) 'step_up': stepUp,
      if (effect != null) 'effect': effect,
      if (reminderDays != null) 'reminder_days': reminderDays,
    });
  }

  RepeatPrepaysCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<int>? amount,
    Value<DateTime>? startedOn,
    Value<DateTime>? nextDate,
    Value<int>? day,
    Value<int>? everyMonths,
    Value<DateTime?>? endsOn,
    Value<double>? stepUp,
    Value<EmiEffect>? effect,
    Value<String>? reminderDays,
  }) {
    return RepeatPrepaysCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      amount: amount ?? this.amount,
      startedOn: startedOn ?? this.startedOn,
      nextDate: nextDate ?? this.nextDate,
      day: day ?? this.day,
      everyMonths: everyMonths ?? this.everyMonths,
      endsOn: endsOn ?? this.endsOn,
      stepUp: stepUp ?? this.stepUp,
      effect: effect ?? this.effect,
      reminderDays: reminderDays ?? this.reminderDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (startedOn.present) {
      map['started_on'] = Variable<int>(
        $RepeatPrepaysTable.$converterstartedOn.toSql(startedOn.value),
      );
    }
    if (nextDate.present) {
      map['next_date'] = Variable<int>(
        $RepeatPrepaysTable.$converternextDate.toSql(nextDate.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (everyMonths.present) {
      map['every_months'] = Variable<int>(everyMonths.value);
    }
    if (endsOn.present) {
      map['ends_on'] = Variable<int>(
        $RepeatPrepaysTable.$converterendsOnn.toSql(endsOn.value),
      );
    }
    if (stepUp.present) {
      map['step_up'] = Variable<double>(stepUp.value);
    }
    if (effect.present) {
      map['effect'] = Variable<String>(
        $RepeatPrepaysTable.$convertereffect.toSql(effect.value),
      );
    }
    if (reminderDays.present) {
      map['reminder_days'] = Variable<String>(reminderDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepeatPrepaysCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('amount: $amount, ')
          ..write('startedOn: $startedOn, ')
          ..write('nextDate: $nextDate, ')
          ..write('day: $day, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('endsOn: $endsOn, ')
          ..write('stepUp: $stepUp, ')
          ..write('effect: $effect, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }
}

class $LoanEventsTable extends LoanEvents
    with TableInfo<$LoanEventsTable, LoanEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<LoanEventType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LoanEventType>($LoanEventsTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LoanEventsTable.$converterdate);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rateMeta = const VerificationMeta('rate');
  @override
  late final GeneratedColumn<double> rate = GeneratedColumn<double>(
    'rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EmiEffect, String> effect =
      GeneratedColumn<String>(
        'effect',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EmiEffect>($LoanEventsTable.$convertereffect);
  static const VerificationMeta _newEmiMeta = const VerificationMeta('newEmi');
  @override
  late final GeneratedColumn<int> newEmi = GeneratedColumn<int>(
    'new_emi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<int> planId = GeneratedColumn<int>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repeat_prepays (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loanId,
    type,
    date,
    amount,
    rate,
    effect,
    newEmi,
    planId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('rate')) {
      context.handle(
        _rateMeta,
        rate.isAcceptableOrUnknown(data['rate']!, _rateMeta),
      );
    }
    if (data.containsKey('new_emi')) {
      context.handle(
        _newEmiMeta,
        newEmi.isAcceptableOrUnknown(data['new_emi']!, _newEmiMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      type: $LoanEventsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      date: $LoanEventsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      rate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate'],
      )!,
      effect: $LoanEventsTable.$convertereffect.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}effect'],
        )!,
      ),
      newEmi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_emi'],
      ),
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_id'],
      ),
    );
  }

  @override
  $LoanEventsTable createAlias(String alias) {
    return $LoanEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LoanEventType, String, String> $convertertype =
      const EnumNameConverter<LoanEventType>(LoanEventType.values);
  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
  static JsonTypeConverter2<EmiEffect, String, String> $convertereffect =
      const EnumNameConverter<EmiEffect>(EmiEffect.values);
}

class LoanEvent extends DataClass implements Insertable<LoanEvent> {
  final int id;
  final int loanId;
  final LoanEventType type;
  final DateTime date;
  final int amount;
  final double rate;
  final EmiEffect effect;
  final int? newEmi;

  /// The repeating prepayment this was paid under.
  final int? planId;
  const LoanEvent({
    required this.id,
    required this.loanId,
    required this.type,
    required this.date,
    required this.amount,
    required this.rate,
    required this.effect,
    this.newEmi,
    this.planId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['loan_id'] = Variable<int>(loanId);
    {
      map['type'] = Variable<String>(
        $LoanEventsTable.$convertertype.toSql(type),
      );
    }
    {
      map['date'] = Variable<int>($LoanEventsTable.$converterdate.toSql(date));
    }
    map['amount'] = Variable<int>(amount);
    map['rate'] = Variable<double>(rate);
    {
      map['effect'] = Variable<String>(
        $LoanEventsTable.$convertereffect.toSql(effect),
      );
    }
    if (!nullToAbsent || newEmi != null) {
      map['new_emi'] = Variable<int>(newEmi);
    }
    if (!nullToAbsent || planId != null) {
      map['plan_id'] = Variable<int>(planId);
    }
    return map;
  }

  LoanEventsCompanion toCompanion(bool nullToAbsent) {
    return LoanEventsCompanion(
      id: Value(id),
      loanId: Value(loanId),
      type: Value(type),
      date: Value(date),
      amount: Value(amount),
      rate: Value(rate),
      effect: Value(effect),
      newEmi: newEmi == null && nullToAbsent
          ? const Value.absent()
          : Value(newEmi),
      planId: planId == null && nullToAbsent
          ? const Value.absent()
          : Value(planId),
    );
  }

  factory LoanEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanEvent(
      id: serializer.fromJson<int>(json['id']),
      loanId: serializer.fromJson<int>(json['loanId']),
      type: $LoanEventsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      rate: serializer.fromJson<double>(json['rate']),
      effect: $LoanEventsTable.$convertereffect.fromJson(
        serializer.fromJson<String>(json['effect']),
      ),
      newEmi: serializer.fromJson<int?>(json['newEmi']),
      planId: serializer.fromJson<int?>(json['planId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loanId': serializer.toJson<int>(loanId),
      'type': serializer.toJson<String>(
        $LoanEventsTable.$convertertype.toJson(type),
      ),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'rate': serializer.toJson<double>(rate),
      'effect': serializer.toJson<String>(
        $LoanEventsTable.$convertereffect.toJson(effect),
      ),
      'newEmi': serializer.toJson<int?>(newEmi),
      'planId': serializer.toJson<int?>(planId),
    };
  }

  LoanEvent copyWith({
    int? id,
    int? loanId,
    LoanEventType? type,
    DateTime? date,
    int? amount,
    double? rate,
    EmiEffect? effect,
    Value<int?> newEmi = const Value.absent(),
    Value<int?> planId = const Value.absent(),
  }) => LoanEvent(
    id: id ?? this.id,
    loanId: loanId ?? this.loanId,
    type: type ?? this.type,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    rate: rate ?? this.rate,
    effect: effect ?? this.effect,
    newEmi: newEmi.present ? newEmi.value : this.newEmi,
    planId: planId.present ? planId.value : this.planId,
  );
  LoanEvent copyWithCompanion(LoanEventsCompanion data) {
    return LoanEvent(
      id: data.id.present ? data.id.value : this.id,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      rate: data.rate.present ? data.rate.value : this.rate,
      effect: data.effect.present ? data.effect.value : this.effect,
      newEmi: data.newEmi.present ? data.newEmi.value : this.newEmi,
      planId: data.planId.present ? data.planId.value : this.planId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanEvent(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('rate: $rate, ')
          ..write('effect: $effect, ')
          ..write('newEmi: $newEmi, ')
          ..write('planId: $planId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, loanId, type, date, amount, rate, effect, newEmi, planId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanEvent &&
          other.id == this.id &&
          other.loanId == this.loanId &&
          other.type == this.type &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.rate == this.rate &&
          other.effect == this.effect &&
          other.newEmi == this.newEmi &&
          other.planId == this.planId);
}

class LoanEventsCompanion extends UpdateCompanion<LoanEvent> {
  final Value<int> id;
  final Value<int> loanId;
  final Value<LoanEventType> type;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<double> rate;
  final Value<EmiEffect> effect;
  final Value<int?> newEmi;
  final Value<int?> planId;
  const LoanEventsCompanion({
    this.id = const Value.absent(),
    this.loanId = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.rate = const Value.absent(),
    this.effect = const Value.absent(),
    this.newEmi = const Value.absent(),
    this.planId = const Value.absent(),
  });
  LoanEventsCompanion.insert({
    this.id = const Value.absent(),
    required int loanId,
    required LoanEventType type,
    required DateTime date,
    this.amount = const Value.absent(),
    this.rate = const Value.absent(),
    required EmiEffect effect,
    this.newEmi = const Value.absent(),
    this.planId = const Value.absent(),
  }) : loanId = Value(loanId),
       type = Value(type),
       date = Value(date),
       effect = Value(effect);
  static Insertable<LoanEvent> custom({
    Expression<int>? id,
    Expression<int>? loanId,
    Expression<String>? type,
    Expression<int>? date,
    Expression<int>? amount,
    Expression<double>? rate,
    Expression<String>? effect,
    Expression<int>? newEmi,
    Expression<int>? planId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loanId != null) 'loan_id': loanId,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (rate != null) 'rate': rate,
      if (effect != null) 'effect': effect,
      if (newEmi != null) 'new_emi': newEmi,
      if (planId != null) 'plan_id': planId,
    });
  }

  LoanEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? loanId,
    Value<LoanEventType>? type,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<double>? rate,
    Value<EmiEffect>? effect,
    Value<int?>? newEmi,
    Value<int?>? planId,
  }) {
    return LoanEventsCompanion(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      type: type ?? this.type,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      rate: rate ?? this.rate,
      effect: effect ?? this.effect,
      newEmi: newEmi ?? this.newEmi,
      planId: planId ?? this.planId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $LoanEventsTable.$convertertype.toSql(type.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $LoanEventsTable.$converterdate.toSql(date.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rate.present) {
      map['rate'] = Variable<double>(rate.value);
    }
    if (effect.present) {
      map['effect'] = Variable<String>(
        $LoanEventsTable.$convertereffect.toSql(effect.value),
      );
    }
    if (newEmi.present) {
      map['new_emi'] = Variable<int>(newEmi.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<int>(planId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanEventsCompanion(')
          ..write('id: $id, ')
          ..write('loanId: $loanId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('rate: $rate, ')
          ..write('effect: $effect, ')
          ..write('newEmi: $newEmi, ')
          ..write('planId: $planId')
          ..write(')'))
        .toString();
  }
}

class $LoanPaymentsTable extends LoanPayments
    with TableInfo<$LoanPaymentsTable, LoanPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> paidOn =
      GeneratedColumn<int>(
        'paid_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($LoanPaymentsTable.$converterpaidOnn);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [loanId, number, paidOn, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loanIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {loanId, number};
  @override
  LoanPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanPayment(
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      paidOn: $LoanPaymentsTable.$converterpaidOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}paid_on'],
        ),
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $LoanPaymentsTable createAlias(String alias) {
    return $LoanPaymentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterpaidOn = const DateConverter();
  static TypeConverter<DateTime?, int?> $converterpaidOnn =
      NullAwareTypeConverter.wrap($converterpaidOn);
}

class LoanPayment extends DataClass implements Insertable<LoanPayment> {
  final int loanId;
  final int number;
  final DateTime? paidOn;
  final int? amount;
  const LoanPayment({
    required this.loanId,
    required this.number,
    this.paidOn,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['loan_id'] = Variable<int>(loanId);
    map['number'] = Variable<int>(number);
    if (!nullToAbsent || paidOn != null) {
      map['paid_on'] = Variable<int>(
        $LoanPaymentsTable.$converterpaidOnn.toSql(paidOn),
      );
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    return map;
  }

  LoanPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LoanPaymentsCompanion(
      loanId: Value(loanId),
      number: Value(number),
      paidOn: paidOn == null && nullToAbsent
          ? const Value.absent()
          : Value(paidOn),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory LoanPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanPayment(
      loanId: serializer.fromJson<int>(json['loanId']),
      number: serializer.fromJson<int>(json['number']),
      paidOn: serializer.fromJson<DateTime?>(json['paidOn']),
      amount: serializer.fromJson<int?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'loanId': serializer.toJson<int>(loanId),
      'number': serializer.toJson<int>(number),
      'paidOn': serializer.toJson<DateTime?>(paidOn),
      'amount': serializer.toJson<int?>(amount),
    };
  }

  LoanPayment copyWith({
    int? loanId,
    int? number,
    Value<DateTime?> paidOn = const Value.absent(),
    Value<int?> amount = const Value.absent(),
  }) => LoanPayment(
    loanId: loanId ?? this.loanId,
    number: number ?? this.number,
    paidOn: paidOn.present ? paidOn.value : this.paidOn,
    amount: amount.present ? amount.value : this.amount,
  );
  LoanPayment copyWithCompanion(LoanPaymentsCompanion data) {
    return LoanPayment(
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      number: data.number.present ? data.number.value : this.number,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanPayment(')
          ..write('loanId: $loanId, ')
          ..write('number: $number, ')
          ..write('paidOn: $paidOn, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(loanId, number, paidOn, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanPayment &&
          other.loanId == this.loanId &&
          other.number == this.number &&
          other.paidOn == this.paidOn &&
          other.amount == this.amount);
}

class LoanPaymentsCompanion extends UpdateCompanion<LoanPayment> {
  final Value<int> loanId;
  final Value<int> number;
  final Value<DateTime?> paidOn;
  final Value<int?> amount;
  final Value<int> rowid;
  const LoanPaymentsCompanion({
    this.loanId = const Value.absent(),
    this.number = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoanPaymentsCompanion.insert({
    required int loanId,
    required int number,
    this.paidOn = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : loanId = Value(loanId),
       number = Value(number);
  static Insertable<LoanPayment> custom({
    Expression<int>? loanId,
    Expression<int>? number,
    Expression<int>? paidOn,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (loanId != null) 'loan_id': loanId,
      if (number != null) 'number': number,
      if (paidOn != null) 'paid_on': paidOn,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoanPaymentsCompanion copyWith({
    Value<int>? loanId,
    Value<int>? number,
    Value<DateTime?>? paidOn,
    Value<int?>? amount,
    Value<int>? rowid,
  }) {
    return LoanPaymentsCompanion(
      loanId: loanId ?? this.loanId,
      number: number ?? this.number,
      paidOn: paidOn ?? this.paidOn,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<int>(
        $LoanPaymentsTable.$converterpaidOnn.toSql(paidOn.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanPaymentsCompanion(')
          ..write('loanId: $loanId, ')
          ..write('number: $number, ')
          ..write('paidOn: $paidOn, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($CategoriesTable.$converterkind);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _budgetMeta = const VerificationMeta('budget');
  @override
  late final GeneratedColumn<int> budget = GeneratedColumn<int>(
    'budget',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, icon, locked, budget];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('budget')) {
      context.handle(
        _budgetMeta,
        budget.isAcceptableOrUnknown(data['budget']!, _budgetMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $CategoriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      budget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}budget'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryKind, String, String> $converterkind =
      const EnumNameConverter<EntryKind>(EntryKind.values);
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final EntryKind kind;
  final String icon;
  final bool locked;
  final int? budget;
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.locked,
    this.budget,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $CategoriesTable.$converterkind.toSql(kind),
      );
    }
    map['icon'] = Variable<String>(icon);
    map['locked'] = Variable<bool>(locked);
    if (!nullToAbsent || budget != null) {
      map['budget'] = Variable<int>(budget);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      icon: Value(icon),
      locked: Value(locked),
      budget: budget == null && nullToAbsent
          ? const Value.absent()
          : Value(budget),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $CategoriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      icon: serializer.fromJson<String>(json['icon']),
      locked: serializer.fromJson<bool>(json['locked']),
      budget: serializer.fromJson<int?>(json['budget']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $CategoriesTable.$converterkind.toJson(kind),
      ),
      'icon': serializer.toJson<String>(icon),
      'locked': serializer.toJson<bool>(locked),
      'budget': serializer.toJson<int?>(budget),
    };
  }

  Category copyWith({
    int? id,
    String? name,
    EntryKind? kind,
    String? icon,
    bool? locked,
    Value<int?> budget = const Value.absent(),
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    icon: icon ?? this.icon,
    locked: locked ?? this.locked,
    budget: budget.present ? budget.value : this.budget,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      icon: data.icon.present ? data.icon.value : this.icon,
      locked: data.locked.present ? data.locked.value : this.locked,
      budget: data.budget.present ? data.budget.value : this.budget,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('locked: $locked, ')
          ..write('budget: $budget')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, icon, locked, budget);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.icon == this.icon &&
          other.locked == this.locked &&
          other.budget == this.budget);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<EntryKind> kind;
  final Value<String> icon;
  final Value<bool> locked;
  final Value<int?> budget;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.icon = const Value.absent(),
    this.locked = const Value.absent(),
    this.budget = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required EntryKind kind,
    required String icon,
    this.locked = const Value.absent(),
    this.budget = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       icon = Value(icon);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? icon,
    Expression<bool>? locked,
    Expression<int>? budget,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (icon != null) 'icon': icon,
      if (locked != null) 'locked': locked,
      if (budget != null) 'budget': budget,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<EntryKind>? kind,
    Value<String>? icon,
    Value<bool>? locked,
    Value<int?>? budget,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      icon: icon ?? this.icon,
      locked: locked ?? this.locked,
      budget: budget ?? this.budget,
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
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CategoriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (budget.present) {
      map['budget'] = Variable<int>(budget.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('icon: $icon, ')
          ..write('locked: $locked, ')
          ..write('budget: $budget')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CreditCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  @override
  late final GeneratedColumn<int> opening = GeneratedColumn<int>(
    'opening',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> openedOn =
      GeneratedColumn<int>(
        'opened_on',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CardsTable.$converteropenedOn);
  static const VerificationMeta _statementDayMeta = const VerificationMeta(
    'statementDay',
  );
  @override
  late final GeneratedColumn<int> statementDay = GeneratedColumn<int>(
    'statement_day',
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
  static const VerificationMeta _reminderDaysMeta = const VerificationMeta(
    'reminderDays',
  );
  @override
  late final GeneratedColumn<String> reminderDays = GeneratedColumn<String>(
    'reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    opening,
    openedOn,
    statementDay,
    dueDay,
    reminderDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditCard> instance, {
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
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    } else if (isInserting) {
      context.missing(_openingMeta);
    }
    if (data.containsKey('statement_day')) {
      context.handle(
        _statementDayMeta,
        statementDay.isAcceptableOrUnknown(
          data['statement_day']!,
          _statementDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementDayMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('reminder_days')) {
      context.handle(
        _reminderDaysMeta,
        reminderDays.isAcceptableOrUnknown(
          data['reminder_days']!,
          _reminderDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderDaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening'],
      )!,
      openedOn: $CardsTable.$converteropenedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}opened_on'],
        )!,
      ),
      statementDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      reminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_days'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteropenedOn =
      const DateConverter();
}

class CreditCard extends DataClass implements Insertable<CreditCard> {
  final int id;
  final String name;

  /// Owed on [openedOn], before the app started counting.
  final int opening;
  final DateTime openedOn;
  final int statementDay;
  final int dueDay;
  final String reminderDays;
  const CreditCard({
    required this.id,
    required this.name,
    required this.opening,
    required this.openedOn,
    required this.statementDay,
    required this.dueDay,
    required this.reminderDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['opening'] = Variable<int>(opening);
    {
      map['opened_on'] = Variable<int>(
        $CardsTable.$converteropenedOn.toSql(openedOn),
      );
    }
    map['statement_day'] = Variable<int>(statementDay);
    map['due_day'] = Variable<int>(dueDay);
    map['reminder_days'] = Variable<String>(reminderDays);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      name: Value(name),
      opening: Value(opening),
      openedOn: Value(openedOn),
      statementDay: Value(statementDay),
      dueDay: Value(dueDay),
      reminderDays: Value(reminderDays),
    );
  }

  factory CreditCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCard(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      opening: serializer.fromJson<int>(json['opening']),
      openedOn: serializer.fromJson<DateTime>(json['openedOn']),
      statementDay: serializer.fromJson<int>(json['statementDay']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      reminderDays: serializer.fromJson<String>(json['reminderDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'opening': serializer.toJson<int>(opening),
      'openedOn': serializer.toJson<DateTime>(openedOn),
      'statementDay': serializer.toJson<int>(statementDay),
      'dueDay': serializer.toJson<int>(dueDay),
      'reminderDays': serializer.toJson<String>(reminderDays),
    };
  }

  CreditCard copyWith({
    int? id,
    String? name,
    int? opening,
    DateTime? openedOn,
    int? statementDay,
    int? dueDay,
    String? reminderDays,
  }) => CreditCard(
    id: id ?? this.id,
    name: name ?? this.name,
    opening: opening ?? this.opening,
    openedOn: openedOn ?? this.openedOn,
    statementDay: statementDay ?? this.statementDay,
    dueDay: dueDay ?? this.dueDay,
    reminderDays: reminderDays ?? this.reminderDays,
  );
  CreditCard copyWithCompanion(CardsCompanion data) {
    return CreditCard(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      opening: data.opening.present ? data.opening.value : this.opening,
      openedOn: data.openedOn.present ? data.openedOn.value : this.openedOn,
      statementDay: data.statementDay.present
          ? data.statementDay.value
          : this.statementDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      reminderDays: data.reminderDays.present
          ? data.reminderDays.value
          : this.reminderDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCard(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('opening: $opening, ')
          ..write('openedOn: $openedOn, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    opening,
    openedOn,
    statementDay,
    dueDay,
    reminderDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCard &&
          other.id == this.id &&
          other.name == this.name &&
          other.opening == this.opening &&
          other.openedOn == this.openedOn &&
          other.statementDay == this.statementDay &&
          other.dueDay == this.dueDay &&
          other.reminderDays == this.reminderDays);
}

class CardsCompanion extends UpdateCompanion<CreditCard> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> opening;
  final Value<DateTime> openedOn;
  final Value<int> statementDay;
  final Value<int> dueDay;
  final Value<String> reminderDays;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.opening = const Value.absent(),
    this.openedOn = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.reminderDays = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int opening,
    required DateTime openedOn,
    required int statementDay,
    required int dueDay,
    required String reminderDays,
  }) : name = Value(name),
       opening = Value(opening),
       openedOn = Value(openedOn),
       statementDay = Value(statementDay),
       dueDay = Value(dueDay),
       reminderDays = Value(reminderDays);
  static Insertable<CreditCard> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? opening,
    Expression<int>? openedOn,
    Expression<int>? statementDay,
    Expression<int>? dueDay,
    Expression<String>? reminderDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (opening != null) 'opening': opening,
      if (openedOn != null) 'opened_on': openedOn,
      if (statementDay != null) 'statement_day': statementDay,
      if (dueDay != null) 'due_day': dueDay,
      if (reminderDays != null) 'reminder_days': reminderDays,
    });
  }

  CardsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? opening,
    Value<DateTime>? openedOn,
    Value<int>? statementDay,
    Value<int>? dueDay,
    Value<String>? reminderDays,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      opening: opening ?? this.opening,
      openedOn: openedOn ?? this.openedOn,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      reminderDays: reminderDays ?? this.reminderDays,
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
    if (opening.present) {
      map['opening'] = Variable<int>(opening.value);
    }
    if (openedOn.present) {
      map['opened_on'] = Variable<int>(
        $CardsTable.$converteropenedOn.toSql(openedOn.value),
      );
    }
    if (statementDay.present) {
      map['statement_day'] = Variable<int>(statementDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (reminderDays.present) {
      map['reminder_days'] = Variable<String>(reminderDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('opening: $opening, ')
          ..write('openedOn: $openedOn, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('reminderDays: $reminderDays')
          ..write(')'))
        .toString();
  }
}

class $CardPaymentsTable extends CardPayments
    with TableInfo<$CardPaymentsTable, CardPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CardPaymentsTable.$converterdate);
  @override
  List<GeneratedColumn> get $columns => [id, cardId, amount, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: $CardPaymentsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
    );
  }

  @override
  $CardPaymentsTable createAlias(String alias) {
    return $CardPaymentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
}

class CardPayment extends DataClass implements Insertable<CardPayment> {
  final int id;
  final int cardId;
  final int amount;
  final DateTime date;
  const CardPayment({
    required this.id,
    required this.cardId,
    required this.amount,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['amount'] = Variable<int>(amount);
    {
      map['date'] = Variable<int>(
        $CardPaymentsTable.$converterdate.toSql(date),
      );
    }
    return map;
  }

  CardPaymentsCompanion toCompanion(bool nullToAbsent) {
    return CardPaymentsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      amount: Value(amount),
      date: Value(date),
    );
  }

  factory CardPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardPayment(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  CardPayment copyWith({int? id, int? cardId, int? amount, DateTime? date}) =>
      CardPayment(
        id: id ?? this.id,
        cardId: cardId ?? this.cardId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
      );
  CardPayment copyWithCompanion(CardPaymentsCompanion data) {
    return CardPayment(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardPayment(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cardId, amount, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardPayment &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.amount == this.amount &&
          other.date == this.date);
}

class CardPaymentsCompanion extends UpdateCompanion<CardPayment> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<int> amount;
  final Value<DateTime> date;
  const CardPaymentsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
  });
  CardPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required int amount,
    required DateTime date,
  }) : cardId = Value(cardId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<CardPayment> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<int>? amount,
    Expression<int>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
    });
  }

  CardPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<int>? amount,
    Value<DateTime>? date,
  }) {
    return CardPaymentsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $CardPaymentsTable.$converterdate.toSql(date.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $IousTable extends Ious with TableInfo<$IousTable, Iou> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IousTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<IouKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<IouKind>($IousTable.$converterkind);
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($IousTable.$converterdate);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dueOn =
      GeneratedColumn<int>(
        'due_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($IousTable.$converterdueOnn);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    person,
    amount,
    date,
    dueOn,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ious';
  @override
  VerificationContext validateIntegrity(
    Insertable<Iou> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Iou map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Iou(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $IousTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: $IousTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      dueOn: $IousTable.$converterdueOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}due_on'],
        ),
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $IousTable createAlias(String alias) {
    return $IousTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<IouKind, String, String> $converterkind =
      const EnumNameConverter<IouKind>(IouKind.values);
  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
  static TypeConverter<DateTime, int> $converterdueOn = const DateConverter();
  static TypeConverter<DateTime?, int?> $converterdueOnn =
      NullAwareTypeConverter.wrap($converterdueOn);
}

class Iou extends DataClass implements Insertable<Iou> {
  final int id;
  final IouKind kind;
  final String person;
  final int amount;
  final DateTime date;
  final DateTime? dueOn;
  final String note;
  const Iou({
    required this.id,
    required this.kind,
    required this.person,
    required this.amount,
    required this.date,
    this.dueOn,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>($IousTable.$converterkind.toSql(kind));
    }
    map['person'] = Variable<String>(person);
    map['amount'] = Variable<int>(amount);
    {
      map['date'] = Variable<int>($IousTable.$converterdate.toSql(date));
    }
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<int>($IousTable.$converterdueOnn.toSql(dueOn));
    }
    map['note'] = Variable<String>(note);
    return map;
  }

  IousCompanion toCompanion(bool nullToAbsent) {
    return IousCompanion(
      id: Value(id),
      kind: Value(kind),
      person: Value(person),
      amount: Value(amount),
      date: Value(date),
      dueOn: dueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(dueOn),
      note: Value(note),
    );
  }

  factory Iou.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Iou(
      id: serializer.fromJson<int>(json['id']),
      kind: $IousTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      person: serializer.fromJson<String>(json['person']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      dueOn: serializer.fromJson<DateTime?>(json['dueOn']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>($IousTable.$converterkind.toJson(kind)),
      'person': serializer.toJson<String>(person),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'dueOn': serializer.toJson<DateTime?>(dueOn),
      'note': serializer.toJson<String>(note),
    };
  }

  Iou copyWith({
    int? id,
    IouKind? kind,
    String? person,
    int? amount,
    DateTime? date,
    Value<DateTime?> dueOn = const Value.absent(),
    String? note,
  }) => Iou(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    person: person ?? this.person,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    dueOn: dueOn.present ? dueOn.value : this.dueOn,
    note: note ?? this.note,
  );
  Iou copyWithCompanion(IousCompanion data) {
    return Iou(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      person: data.person.present ? data.person.value : this.person,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Iou(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('person: $person, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('dueOn: $dueOn, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, person, amount, date, dueOn, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Iou &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.person == this.person &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.dueOn == this.dueOn &&
          other.note == this.note);
}

class IousCompanion extends UpdateCompanion<Iou> {
  final Value<int> id;
  final Value<IouKind> kind;
  final Value<String> person;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<DateTime?> dueOn;
  final Value<String> note;
  const IousCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.person = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.note = const Value.absent(),
  });
  IousCompanion.insert({
    this.id = const Value.absent(),
    required IouKind kind,
    required String person,
    required int amount,
    required DateTime date,
    this.dueOn = const Value.absent(),
    required String note,
  }) : kind = Value(kind),
       person = Value(person),
       amount = Value(amount),
       date = Value(date),
       note = Value(note);
  static Insertable<Iou> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? person,
    Expression<int>? amount,
    Expression<int>? date,
    Expression<int>? dueOn,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (person != null) 'person': person,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (dueOn != null) 'due_on': dueOn,
      if (note != null) 'note': note,
    });
  }

  IousCompanion copyWith({
    Value<int>? id,
    Value<IouKind>? kind,
    Value<String>? person,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<DateTime?>? dueOn,
    Value<String>? note,
  }) {
    return IousCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      person: person ?? this.person,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      dueOn: dueOn ?? this.dueOn,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $IousTable.$converterkind.toSql(kind.value),
      );
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<int>($IousTable.$converterdate.toSql(date.value));
    }
    if (dueOn.present) {
      map['due_on'] = Variable<int>(
        $IousTable.$converterdueOnn.toSql(dueOn.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IousCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('person: $person, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('dueOn: $dueOn, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $IouPaymentsTable extends IouPayments
    with TableInfo<$IouPaymentsTable, IouPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IouPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _iouIdMeta = const VerificationMeta('iouId');
  @override
  late final GeneratedColumn<int> iouId = GeneratedColumn<int>(
    'iou_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ious (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($IouPaymentsTable.$converterdate);
  @override
  List<GeneratedColumn> get $columns => [id, iouId, amount, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'iou_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<IouPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('iou_id')) {
      context.handle(
        _iouIdMeta,
        iouId.isAcceptableOrUnknown(data['iou_id']!, _iouIdMeta),
      );
    } else if (isInserting) {
      context.missing(_iouIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IouPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IouPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      iouId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}iou_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: $IouPaymentsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
    );
  }

  @override
  $IouPaymentsTable createAlias(String alias) {
    return $IouPaymentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
}

class IouPayment extends DataClass implements Insertable<IouPayment> {
  final int id;
  final int iouId;
  final int amount;
  final DateTime date;
  const IouPayment({
    required this.id,
    required this.iouId,
    required this.amount,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['iou_id'] = Variable<int>(iouId);
    map['amount'] = Variable<int>(amount);
    {
      map['date'] = Variable<int>($IouPaymentsTable.$converterdate.toSql(date));
    }
    return map;
  }

  IouPaymentsCompanion toCompanion(bool nullToAbsent) {
    return IouPaymentsCompanion(
      id: Value(id),
      iouId: Value(iouId),
      amount: Value(amount),
      date: Value(date),
    );
  }

  factory IouPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IouPayment(
      id: serializer.fromJson<int>(json['id']),
      iouId: serializer.fromJson<int>(json['iouId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'iouId': serializer.toJson<int>(iouId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  IouPayment copyWith({int? id, int? iouId, int? amount, DateTime? date}) =>
      IouPayment(
        id: id ?? this.id,
        iouId: iouId ?? this.iouId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
      );
  IouPayment copyWithCompanion(IouPaymentsCompanion data) {
    return IouPayment(
      id: data.id.present ? data.id.value : this.id,
      iouId: data.iouId.present ? data.iouId.value : this.iouId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IouPayment(')
          ..write('id: $id, ')
          ..write('iouId: $iouId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, iouId, amount, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IouPayment &&
          other.id == this.id &&
          other.iouId == this.iouId &&
          other.amount == this.amount &&
          other.date == this.date);
}

class IouPaymentsCompanion extends UpdateCompanion<IouPayment> {
  final Value<int> id;
  final Value<int> iouId;
  final Value<int> amount;
  final Value<DateTime> date;
  const IouPaymentsCompanion({
    this.id = const Value.absent(),
    this.iouId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
  });
  IouPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int iouId,
    required int amount,
    required DateTime date,
  }) : iouId = Value(iouId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<IouPayment> custom({
    Expression<int>? id,
    Expression<int>? iouId,
    Expression<int>? amount,
    Expression<int>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (iouId != null) 'iou_id': iouId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
    });
  }

  IouPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? iouId,
    Value<int>? amount,
    Value<DateTime>? date,
  }) {
    return IouPaymentsCompanion(
      id: id ?? this.id,
      iouId: iouId ?? this.iouId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (iouId.present) {
      map['iou_id'] = Variable<int>(iouId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $IouPaymentsTable.$converterdate.toSql(date.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IouPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('iouId: $iouId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AssetType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AssetType>($AssetsTable.$convertertype);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> valuedOn =
      GeneratedColumn<int>(
        'valued_on',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($AssetsTable.$convertervaluedOn);
  static const VerificationMeta _growthMeta = const VerificationMeta('growth');
  @override
  late final GeneratedColumn<double> growth = GeneratedColumn<double>(
    'growth',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    value,
    valuedOn,
    growth,
    note,
    loanId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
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
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('growth')) {
      context.handle(
        _growthMeta,
        growth.isAcceptableOrUnknown(data['growth']!, _growthMeta),
      );
    } else if (isInserting) {
      context.missing(_growthMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $AssetsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      valuedOn: $AssetsTable.$convertervaluedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}valued_on'],
        )!,
      ),
      growth: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}growth'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      ),
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AssetType, String, String> $convertertype =
      const EnumNameConverter<AssetType>(AssetType.values);
  static TypeConverter<DateTime, int> $convertervaluedOn =
      const DateConverter();
}

class Asset extends DataClass implements Insertable<Asset> {
  final int id;
  final String name;
  final AssetType type;
  final int value;
  final DateTime valuedOn;
  final double growth;
  final String note;
  final int? loanId;
  const Asset({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.valuedOn,
    required this.growth,
    required this.note,
    this.loanId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>($AssetsTable.$convertertype.toSql(type));
    }
    map['value'] = Variable<int>(value);
    {
      map['valued_on'] = Variable<int>(
        $AssetsTable.$convertervaluedOn.toSql(valuedOn),
      );
    }
    map['growth'] = Variable<double>(growth);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || loanId != null) {
      map['loan_id'] = Variable<int>(loanId);
    }
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      value: Value(value),
      valuedOn: Value(valuedOn),
      growth: Value(growth),
      note: Value(note),
      loanId: loanId == null && nullToAbsent
          ? const Value.absent()
          : Value(loanId),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $AssetsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      value: serializer.fromJson<int>(json['value']),
      valuedOn: serializer.fromJson<DateTime>(json['valuedOn']),
      growth: serializer.fromJson<double>(json['growth']),
      note: serializer.fromJson<String>(json['note']),
      loanId: serializer.fromJson<int?>(json['loanId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $AssetsTable.$convertertype.toJson(type),
      ),
      'value': serializer.toJson<int>(value),
      'valuedOn': serializer.toJson<DateTime>(valuedOn),
      'growth': serializer.toJson<double>(growth),
      'note': serializer.toJson<String>(note),
      'loanId': serializer.toJson<int?>(loanId),
    };
  }

  Asset copyWith({
    int? id,
    String? name,
    AssetType? type,
    int? value,
    DateTime? valuedOn,
    double? growth,
    String? note,
    Value<int?> loanId = const Value.absent(),
  }) => Asset(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    value: value ?? this.value,
    valuedOn: valuedOn ?? this.valuedOn,
    growth: growth ?? this.growth,
    note: note ?? this.note,
    loanId: loanId.present ? loanId.value : this.loanId,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      value: data.value.present ? data.value.value : this.value,
      valuedOn: data.valuedOn.present ? data.valuedOn.value : this.valuedOn,
      growth: data.growth.present ? data.growth.value : this.growth,
      note: data.note.present ? data.note.value : this.note,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('valuedOn: $valuedOn, ')
          ..write('growth: $growth, ')
          ..write('note: $note, ')
          ..write('loanId: $loanId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, type, value, valuedOn, growth, note, loanId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.value == this.value &&
          other.valuedOn == this.valuedOn &&
          other.growth == this.growth &&
          other.note == this.note &&
          other.loanId == this.loanId);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<int> id;
  final Value<String> name;
  final Value<AssetType> type;
  final Value<int> value;
  final Value<DateTime> valuedOn;
  final Value<double> growth;
  final Value<String> note;
  final Value<int?> loanId;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.value = const Value.absent(),
    this.valuedOn = const Value.absent(),
    this.growth = const Value.absent(),
    this.note = const Value.absent(),
    this.loanId = const Value.absent(),
  });
  AssetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required AssetType type,
    required int value,
    required DateTime valuedOn,
    required double growth,
    required String note,
    this.loanId = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       value = Value(value),
       valuedOn = Value(valuedOn),
       growth = Value(growth),
       note = Value(note);
  static Insertable<Asset> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? value,
    Expression<int>? valuedOn,
    Expression<double>? growth,
    Expression<String>? note,
    Expression<int>? loanId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (value != null) 'value': value,
      if (valuedOn != null) 'valued_on': valuedOn,
      if (growth != null) 'growth': growth,
      if (note != null) 'note': note,
      if (loanId != null) 'loan_id': loanId,
    });
  }

  AssetsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<AssetType>? type,
    Value<int>? value,
    Value<DateTime>? valuedOn,
    Value<double>? growth,
    Value<String>? note,
    Value<int?>? loanId,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      valuedOn: valuedOn ?? this.valuedOn,
      growth: growth ?? this.growth,
      note: note ?? this.note,
      loanId: loanId ?? this.loanId,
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
    if (type.present) {
      map['type'] = Variable<String>(
        $AssetsTable.$convertertype.toSql(type.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (valuedOn.present) {
      map['valued_on'] = Variable<int>(
        $AssetsTable.$convertervaluedOn.toSql(valuedOn.value),
      );
    }
    if (growth.present) {
      map['growth'] = Variable<double>(growth.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('valuedOn: $valuedOn, ')
          ..write('growth: $growth, ')
          ..write('note: $note, ')
          ..write('loanId: $loanId')
          ..write(')'))
        .toString();
  }
}

class $RecurringsTable extends Recurrings
    with TableInfo<$RecurringsTable, Recurring> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($RecurringsTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMode?, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PaymentMode?>($RecurringsTable.$convertermoden);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> nextDate =
      GeneratedColumn<int>(
        'next_date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RecurringsTable.$converternextDate);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _reminderDaysMeta = const VerificationMeta(
    'reminderDays',
  );
  @override
  late final GeneratedColumn<String> reminderDays = GeneratedColumn<String>(
    'reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _everyMonthsMeta = const VerificationMeta(
    'everyMonths',
  );
  @override
  late final GeneratedColumn<int> everyMonths = GeneratedColumn<int>(
    'every_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _variesMeta = const VerificationMeta('varies');
  @override
  late final GeneratedColumn<bool> varies = GeneratedColumn<bool>(
    'varies',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("varies" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastPaid =
      GeneratedColumn<int>(
        'last_paid',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($RecurringsTable.$converterlastPaidn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> billedOn =
      GeneratedColumn<int>(
        'billed_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($RecurringsTable.$converterbilledOnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    amount,
    categoryId,
    note,
    mode,
    day,
    nextDate,
    cardId,
    assetId,
    reminderDays,
    everyMonths,
    varies,
    lastPaid,
    billedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurrings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recurring> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('reminder_days')) {
      context.handle(
        _reminderDaysMeta,
        reminderDays.isAcceptableOrUnknown(
          data['reminder_days']!,
          _reminderDaysMeta,
        ),
      );
    }
    if (data.containsKey('every_months')) {
      context.handle(
        _everyMonthsMeta,
        everyMonths.isAcceptableOrUnknown(
          data['every_months']!,
          _everyMonthsMeta,
        ),
      );
    }
    if (data.containsKey('varies')) {
      context.handle(
        _variesMeta,
        varies.isAcceptableOrUnknown(data['varies']!, _variesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recurring map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recurring(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $RecurringsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      mode: $RecurringsTable.$convertermoden.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        ),
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      nextDate: $RecurringsTable.$converternextDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}next_date'],
        )!,
      ),
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      reminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_days'],
      )!,
      everyMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_months'],
      )!,
      varies: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}varies'],
      )!,
      lastPaid: $RecurringsTable.$converterlastPaidn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_paid'],
        ),
      ),
      billedOn: $RecurringsTable.$converterbilledOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}billed_on'],
        ),
      ),
    );
  }

  @override
  $RecurringsTable createAlias(String alias) {
    return $RecurringsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryKind, String, String> $converterkind =
      const EnumNameConverter<EntryKind>(EntryKind.values);
  static JsonTypeConverter2<PaymentMode, String, String> $convertermode =
      const EnumNameConverter<PaymentMode>(PaymentMode.values);
  static JsonTypeConverter2<PaymentMode?, String?, String?> $convertermoden =
      JsonTypeConverter2.asNullable($convertermode);
  static TypeConverter<DateTime, int> $converternextDate =
      const DateConverter();
  static TypeConverter<DateTime, int> $converterlastPaid =
      const DateConverter();
  static TypeConverter<DateTime?, int?> $converterlastPaidn =
      NullAwareTypeConverter.wrap($converterlastPaid);
  static TypeConverter<DateTime, int> $converterbilledOn =
      const DateConverter();
  static TypeConverter<DateTime?, int?> $converterbilledOnn =
      NullAwareTypeConverter.wrap($converterbilledOn);
}

class Recurring extends DataClass implements Insertable<Recurring> {
  final int id;
  final EntryKind kind;
  final int amount;
  final int categoryId;
  final String note;
  final PaymentMode? mode;
  final int day;
  final DateTime nextDate;
  final int? cardId;
  final int? assetId;
  final String reminderDays;

  /// Months between two of them: 1, 2, 3, 6 or 12.
  final int everyMonths;

  /// The amount differs each time, as with an electricity bill.
  final bool varies;

  /// Last paid before the app had an entry for it. Later payments are entries.
  final DateTime? lastPaid;

  /// When the latest known bill was made.
  final DateTime? billedOn;
  const Recurring({
    required this.id,
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.note,
    this.mode,
    required this.day,
    required this.nextDate,
    this.cardId,
    this.assetId,
    required this.reminderDays,
    required this.everyMonths,
    required this.varies,
    this.lastPaid,
    this.billedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $RecurringsTable.$converterkind.toSql(kind),
      );
    }
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || mode != null) {
      map['mode'] = Variable<String>(
        $RecurringsTable.$convertermoden.toSql(mode),
      );
    }
    map['day'] = Variable<int>(day);
    {
      map['next_date'] = Variable<int>(
        $RecurringsTable.$converternextDate.toSql(nextDate),
      );
    }
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    map['reminder_days'] = Variable<String>(reminderDays);
    map['every_months'] = Variable<int>(everyMonths);
    map['varies'] = Variable<bool>(varies);
    if (!nullToAbsent || lastPaid != null) {
      map['last_paid'] = Variable<int>(
        $RecurringsTable.$converterlastPaidn.toSql(lastPaid),
      );
    }
    if (!nullToAbsent || billedOn != null) {
      map['billed_on'] = Variable<int>(
        $RecurringsTable.$converterbilledOnn.toSql(billedOn),
      );
    }
    return map;
  }

  RecurringsCompanion toCompanion(bool nullToAbsent) {
    return RecurringsCompanion(
      id: Value(id),
      kind: Value(kind),
      amount: Value(amount),
      categoryId: Value(categoryId),
      note: Value(note),
      mode: mode == null && nullToAbsent ? const Value.absent() : Value(mode),
      day: Value(day),
      nextDate: Value(nextDate),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      reminderDays: Value(reminderDays),
      everyMonths: Value(everyMonths),
      varies: Value(varies),
      lastPaid: lastPaid == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPaid),
      billedOn: billedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(billedOn),
    );
  }

  factory Recurring.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recurring(
      id: serializer.fromJson<int>(json['id']),
      kind: $RecurringsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      mode: $RecurringsTable.$convertermoden.fromJson(
        serializer.fromJson<String?>(json['mode']),
      ),
      day: serializer.fromJson<int>(json['day']),
      nextDate: serializer.fromJson<DateTime>(json['nextDate']),
      cardId: serializer.fromJson<int?>(json['cardId']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      reminderDays: serializer.fromJson<String>(json['reminderDays']),
      everyMonths: serializer.fromJson<int>(json['everyMonths']),
      varies: serializer.fromJson<bool>(json['varies']),
      lastPaid: serializer.fromJson<DateTime?>(json['lastPaid']),
      billedOn: serializer.fromJson<DateTime?>(json['billedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $RecurringsTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'note': serializer.toJson<String>(note),
      'mode': serializer.toJson<String?>(
        $RecurringsTable.$convertermoden.toJson(mode),
      ),
      'day': serializer.toJson<int>(day),
      'nextDate': serializer.toJson<DateTime>(nextDate),
      'cardId': serializer.toJson<int?>(cardId),
      'assetId': serializer.toJson<int?>(assetId),
      'reminderDays': serializer.toJson<String>(reminderDays),
      'everyMonths': serializer.toJson<int>(everyMonths),
      'varies': serializer.toJson<bool>(varies),
      'lastPaid': serializer.toJson<DateTime?>(lastPaid),
      'billedOn': serializer.toJson<DateTime?>(billedOn),
    };
  }

  Recurring copyWith({
    int? id,
    EntryKind? kind,
    int? amount,
    int? categoryId,
    String? note,
    Value<PaymentMode?> mode = const Value.absent(),
    int? day,
    DateTime? nextDate,
    Value<int?> cardId = const Value.absent(),
    Value<int?> assetId = const Value.absent(),
    String? reminderDays,
    int? everyMonths,
    bool? varies,
    Value<DateTime?> lastPaid = const Value.absent(),
    Value<DateTime?> billedOn = const Value.absent(),
  }) => Recurring(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    note: note ?? this.note,
    mode: mode.present ? mode.value : this.mode,
    day: day ?? this.day,
    nextDate: nextDate ?? this.nextDate,
    cardId: cardId.present ? cardId.value : this.cardId,
    assetId: assetId.present ? assetId.value : this.assetId,
    reminderDays: reminderDays ?? this.reminderDays,
    everyMonths: everyMonths ?? this.everyMonths,
    varies: varies ?? this.varies,
    lastPaid: lastPaid.present ? lastPaid.value : this.lastPaid,
    billedOn: billedOn.present ? billedOn.value : this.billedOn,
  );
  Recurring copyWithCompanion(RecurringsCompanion data) {
    return Recurring(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      mode: data.mode.present ? data.mode.value : this.mode,
      day: data.day.present ? data.day.value : this.day,
      nextDate: data.nextDate.present ? data.nextDate.value : this.nextDate,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      reminderDays: data.reminderDays.present
          ? data.reminderDays.value
          : this.reminderDays,
      everyMonths: data.everyMonths.present
          ? data.everyMonths.value
          : this.everyMonths,
      varies: data.varies.present ? data.varies.value : this.varies,
      lastPaid: data.lastPaid.present ? data.lastPaid.value : this.lastPaid,
      billedOn: data.billedOn.present ? data.billedOn.value : this.billedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recurring(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('day: $day, ')
          ..write('nextDate: $nextDate, ')
          ..write('cardId: $cardId, ')
          ..write('assetId: $assetId, ')
          ..write('reminderDays: $reminderDays, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('varies: $varies, ')
          ..write('lastPaid: $lastPaid, ')
          ..write('billedOn: $billedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    amount,
    categoryId,
    note,
    mode,
    day,
    nextDate,
    cardId,
    assetId,
    reminderDays,
    everyMonths,
    varies,
    lastPaid,
    billedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recurring &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.mode == this.mode &&
          other.day == this.day &&
          other.nextDate == this.nextDate &&
          other.cardId == this.cardId &&
          other.assetId == this.assetId &&
          other.reminderDays == this.reminderDays &&
          other.everyMonths == this.everyMonths &&
          other.varies == this.varies &&
          other.lastPaid == this.lastPaid &&
          other.billedOn == this.billedOn);
}

class RecurringsCompanion extends UpdateCompanion<Recurring> {
  final Value<int> id;
  final Value<EntryKind> kind;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<String> note;
  final Value<PaymentMode?> mode;
  final Value<int> day;
  final Value<DateTime> nextDate;
  final Value<int?> cardId;
  final Value<int?> assetId;
  final Value<String> reminderDays;
  final Value<int> everyMonths;
  final Value<bool> varies;
  final Value<DateTime?> lastPaid;
  final Value<DateTime?> billedOn;
  const RecurringsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    this.day = const Value.absent(),
    this.nextDate = const Value.absent(),
    this.cardId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.reminderDays = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.varies = const Value.absent(),
    this.lastPaid = const Value.absent(),
    this.billedOn = const Value.absent(),
  });
  RecurringsCompanion.insert({
    this.id = const Value.absent(),
    required EntryKind kind,
    required int amount,
    required int categoryId,
    required String note,
    this.mode = const Value.absent(),
    required int day,
    required DateTime nextDate,
    this.cardId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.reminderDays = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.varies = const Value.absent(),
    this.lastPaid = const Value.absent(),
    this.billedOn = const Value.absent(),
  }) : kind = Value(kind),
       amount = Value(amount),
       categoryId = Value(categoryId),
       note = Value(note),
       day = Value(day),
       nextDate = Value(nextDate);
  static Insertable<Recurring> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<String>? note,
    Expression<String>? mode,
    Expression<int>? day,
    Expression<int>? nextDate,
    Expression<int>? cardId,
    Expression<int>? assetId,
    Expression<String>? reminderDays,
    Expression<int>? everyMonths,
    Expression<bool>? varies,
    Expression<int>? lastPaid,
    Expression<int>? billedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (mode != null) 'mode': mode,
      if (day != null) 'day': day,
      if (nextDate != null) 'next_date': nextDate,
      if (cardId != null) 'card_id': cardId,
      if (assetId != null) 'asset_id': assetId,
      if (reminderDays != null) 'reminder_days': reminderDays,
      if (everyMonths != null) 'every_months': everyMonths,
      if (varies != null) 'varies': varies,
      if (lastPaid != null) 'last_paid': lastPaid,
      if (billedOn != null) 'billed_on': billedOn,
    });
  }

  RecurringsCompanion copyWith({
    Value<int>? id,
    Value<EntryKind>? kind,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<String>? note,
    Value<PaymentMode?>? mode,
    Value<int>? day,
    Value<DateTime>? nextDate,
    Value<int?>? cardId,
    Value<int?>? assetId,
    Value<String>? reminderDays,
    Value<int>? everyMonths,
    Value<bool>? varies,
    Value<DateTime?>? lastPaid,
    Value<DateTime?>? billedOn,
  }) {
    return RecurringsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      mode: mode ?? this.mode,
      day: day ?? this.day,
      nextDate: nextDate ?? this.nextDate,
      cardId: cardId ?? this.cardId,
      assetId: assetId ?? this.assetId,
      reminderDays: reminderDays ?? this.reminderDays,
      everyMonths: everyMonths ?? this.everyMonths,
      varies: varies ?? this.varies,
      lastPaid: lastPaid ?? this.lastPaid,
      billedOn: billedOn ?? this.billedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RecurringsTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $RecurringsTable.$convertermoden.toSql(mode.value),
      );
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (nextDate.present) {
      map['next_date'] = Variable<int>(
        $RecurringsTable.$converternextDate.toSql(nextDate.value),
      );
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (reminderDays.present) {
      map['reminder_days'] = Variable<String>(reminderDays.value);
    }
    if (everyMonths.present) {
      map['every_months'] = Variable<int>(everyMonths.value);
    }
    if (varies.present) {
      map['varies'] = Variable<bool>(varies.value);
    }
    if (lastPaid.present) {
      map['last_paid'] = Variable<int>(
        $RecurringsTable.$converterlastPaidn.toSql(lastPaid.value),
      );
    }
    if (billedOn.present) {
      map['billed_on'] = Variable<int>(
        $RecurringsTable.$converterbilledOnn.toSql(billedOn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('day: $day, ')
          ..write('nextDate: $nextDate, ')
          ..write('cardId: $cardId, ')
          ..write('assetId: $assetId, ')
          ..write('reminderDays: $reminderDays, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('varies: $varies, ')
          ..write('lastPaid: $lastPaid, ')
          ..write('billedOn: $billedOn')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($EntriesTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTable.$converterdate);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMode?, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PaymentMode?>($EntriesTable.$convertermoden);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _recurringIdMeta = const VerificationMeta(
    'recurringId',
  );
  @override
  late final GeneratedColumn<int> recurringId = GeneratedColumn<int>(
    'recurring_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurrings (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    amount,
    categoryId,
    date,
    note,
    mode,
    cardId,
    assetId,
    recurringId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
        _recurringIdMeta,
        recurringId.isAcceptableOrUnknown(
          data['recurring_id']!,
          _recurringIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $EntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      date: $EntriesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      mode: $EntriesTable.$convertermoden.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        ),
      ),
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      recurringId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring_id'],
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryKind, String, String> $converterkind =
      const EnumNameConverter<EntryKind>(EntryKind.values);
  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
  static JsonTypeConverter2<PaymentMode, String, String> $convertermode =
      const EnumNameConverter<PaymentMode>(PaymentMode.values);
  static JsonTypeConverter2<PaymentMode?, String?, String?> $convertermoden =
      JsonTypeConverter2.asNullable($convertermode);
}

class Entry extends DataClass implements Insertable<Entry> {
  final int id;
  final EntryKind kind;
  final int amount;
  final int categoryId;
  final DateTime date;
  final String note;
  final PaymentMode? mode;
  final int? cardId;

  /// The property a rent entry belongs to.
  final int? assetId;

  /// The repeating entry this came from. Its estimate is read from these.
  final int? recurringId;
  const Entry({
    required this.id,
    required this.kind,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.note,
    this.mode,
    this.cardId,
    this.assetId,
    this.recurringId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>($EntriesTable.$converterkind.toSql(kind));
    }
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    {
      map['date'] = Variable<int>($EntriesTable.$converterdate.toSql(date));
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || mode != null) {
      map['mode'] = Variable<String>($EntriesTable.$convertermoden.toSql(mode));
    }
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    if (!nullToAbsent || recurringId != null) {
      map['recurring_id'] = Variable<int>(recurringId);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      kind: Value(kind),
      amount: Value(amount),
      categoryId: Value(categoryId),
      date: Value(date),
      note: Value(note),
      mode: mode == null && nullToAbsent ? const Value.absent() : Value(mode),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      recurringId: recurringId == null && nullToAbsent
          ? const Value.absent()
          : Value(recurringId),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<int>(json['id']),
      kind: $EntriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      mode: $EntriesTable.$convertermoden.fromJson(
        serializer.fromJson<String?>(json['mode']),
      ),
      cardId: serializer.fromJson<int?>(json['cardId']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      recurringId: serializer.fromJson<int?>(json['recurringId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $EntriesTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String>(note),
      'mode': serializer.toJson<String?>(
        $EntriesTable.$convertermoden.toJson(mode),
      ),
      'cardId': serializer.toJson<int?>(cardId),
      'assetId': serializer.toJson<int?>(assetId),
      'recurringId': serializer.toJson<int?>(recurringId),
    };
  }

  Entry copyWith({
    int? id,
    EntryKind? kind,
    int? amount,
    int? categoryId,
    DateTime? date,
    String? note,
    Value<PaymentMode?> mode = const Value.absent(),
    Value<int?> cardId = const Value.absent(),
    Value<int?> assetId = const Value.absent(),
    Value<int?> recurringId = const Value.absent(),
  }) => Entry(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    date: date ?? this.date,
    note: note ?? this.note,
    mode: mode.present ? mode.value : this.mode,
    cardId: cardId.present ? cardId.value : this.cardId,
    assetId: assetId.present ? assetId.value : this.assetId,
    recurringId: recurringId.present ? recurringId.value : this.recurringId,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      mode: data.mode.present ? data.mode.value : this.mode,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      recurringId: data.recurringId.present
          ? data.recurringId.value
          : this.recurringId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('cardId: $cardId, ')
          ..write('assetId: $assetId, ')
          ..write('recurringId: $recurringId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    amount,
    categoryId,
    date,
    note,
    mode,
    cardId,
    assetId,
    recurringId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.date == this.date &&
          other.note == this.note &&
          other.mode == this.mode &&
          other.cardId == this.cardId &&
          other.assetId == this.assetId &&
          other.recurringId == this.recurringId);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<int> id;
  final Value<EntryKind> kind;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<DateTime> date;
  final Value<String> note;
  final Value<PaymentMode?> mode;
  final Value<int?> cardId;
  final Value<int?> assetId;
  final Value<int?> recurringId;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.mode = const Value.absent(),
    this.cardId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.recurringId = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.id = const Value.absent(),
    required EntryKind kind,
    required int amount,
    required int categoryId,
    required DateTime date,
    required String note,
    this.mode = const Value.absent(),
    this.cardId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.recurringId = const Value.absent(),
  }) : kind = Value(kind),
       amount = Value(amount),
       categoryId = Value(categoryId),
       date = Value(date),
       note = Value(note);
  static Insertable<Entry> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<int>? date,
    Expression<String>? note,
    Expression<String>? mode,
    Expression<int>? cardId,
    Expression<int>? assetId,
    Expression<int>? recurringId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (mode != null) 'mode': mode,
      if (cardId != null) 'card_id': cardId,
      if (assetId != null) 'asset_id': assetId,
      if (recurringId != null) 'recurring_id': recurringId,
    });
  }

  EntriesCompanion copyWith({
    Value<int>? id,
    Value<EntryKind>? kind,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<DateTime>? date,
    Value<String>? note,
    Value<PaymentMode?>? mode,
    Value<int?>? cardId,
    Value<int?>? assetId,
    Value<int?>? recurringId,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      mode: mode ?? this.mode,
      cardId: cardId ?? this.cardId,
      assetId: assetId ?? this.assetId,
      recurringId: recurringId ?? this.recurringId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $EntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $EntriesTable.$converterdate.toSql(date.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $EntriesTable.$convertermoden.toSql(mode.value),
      );
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<int>(recurringId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('mode: $mode, ')
          ..write('cardId: $cardId, ')
          ..write('assetId: $assetId, ')
          ..write('recurringId: $recurringId')
          ..write(')'))
        .toString();
  }
}

class $ExpectedIncomesTable extends ExpectedIncomes
    with TableInfo<$ExpectedIncomesTable, ExpectedIncome> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpectedIncomesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ExpectedIncomesTable.$converterdate);
  @override
  List<GeneratedColumn> get $columns => [id, amount, categoryId, note, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expected_incomes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpectedIncome> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpectedIncome map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpectedIncome(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      date: $ExpectedIncomesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
    );
  }

  @override
  $ExpectedIncomesTable createAlias(String alias) {
    return $ExpectedIncomesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
}

class ExpectedIncome extends DataClass implements Insertable<ExpectedIncome> {
  final int id;
  final int amount;
  final int categoryId;
  final String note;
  final DateTime date;
  const ExpectedIncome({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.note,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['category_id'] = Variable<int>(categoryId);
    map['note'] = Variable<String>(note);
    {
      map['date'] = Variable<int>(
        $ExpectedIncomesTable.$converterdate.toSql(date),
      );
    }
    return map;
  }

  ExpectedIncomesCompanion toCompanion(bool nullToAbsent) {
    return ExpectedIncomesCompanion(
      id: Value(id),
      amount: Value(amount),
      categoryId: Value(categoryId),
      note: Value(note),
      date: Value(date),
    );
  }

  factory ExpectedIncome.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpectedIncome(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'categoryId': serializer.toJson<int>(categoryId),
      'note': serializer.toJson<String>(note),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  ExpectedIncome copyWith({
    int? id,
    int? amount,
    int? categoryId,
    String? note,
    DateTime? date,
  }) => ExpectedIncome(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    note: note ?? this.note,
    date: date ?? this.date,
  );
  ExpectedIncome copyWithCompanion(ExpectedIncomesCompanion data) {
    return ExpectedIncome(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpectedIncome(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amount, categoryId, note, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpectedIncome &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.date == this.date);
}

class ExpectedIncomesCompanion extends UpdateCompanion<ExpectedIncome> {
  final Value<int> id;
  final Value<int> amount;
  final Value<int> categoryId;
  final Value<String> note;
  final Value<DateTime> date;
  const ExpectedIncomesCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.date = const Value.absent(),
  });
  ExpectedIncomesCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required int categoryId,
    required String note,
    required DateTime date,
  }) : amount = Value(amount),
       categoryId = Value(categoryId),
       note = Value(note),
       date = Value(date);
  static Insertable<ExpectedIncome> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<int>? categoryId,
    Expression<String>? note,
    Expression<int>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (date != null) 'date': date,
    });
  }

  ExpectedIncomesCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<int>? categoryId,
    Value<String>? note,
    Value<DateTime>? date,
  }) {
    return ExpectedIncomesCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $ExpectedIncomesTable.$converterdate.toSql(date.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpectedIncomesCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $ChatThreadsTable extends ChatThreads
    with TableInfo<$ChatThreadsTable, ChatThread> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatThreadsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_threads';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatThread> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatThread map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatThread(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $ChatThreadsTable createAlias(String alias) {
    return $ChatThreadsTable(attachedDatabase, alias);
  }
}

class ChatThread extends DataClass implements Insertable<ChatThread> {
  final int id;
  final String title;

  /// Of the latest message, in milliseconds.
  final int at;
  const ChatThread({required this.id, required this.title, required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['at'] = Variable<int>(at);
    return map;
  }

  ChatThreadsCompanion toCompanion(bool nullToAbsent) {
    return ChatThreadsCompanion(
      id: Value(id),
      title: Value(title),
      at: Value(at),
    );
  }

  factory ChatThread.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatThread(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'at': serializer.toJson<int>(at),
    };
  }

  ChatThread copyWith({int? id, String? title, int? at}) => ChatThread(
    id: id ?? this.id,
    title: title ?? this.title,
    at: at ?? this.at,
  );
  ChatThread copyWithCompanion(ChatThreadsCompanion data) {
    return ChatThread(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatThread(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatThread &&
          other.id == this.id &&
          other.title == this.title &&
          other.at == this.at);
}

class ChatThreadsCompanion extends UpdateCompanion<ChatThread> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> at;
  const ChatThreadsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.at = const Value.absent(),
  });
  ChatThreadsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int at,
  }) : title = Value(title),
       at = Value(at);
  static Insertable<ChatThread> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (at != null) 'at': at,
    });
  }

  ChatThreadsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? at,
  }) {
    return ChatThreadsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatThreadsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $ChatLinesTable extends ChatLines
    with TableInfo<$ChatLinesTable, ChatLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<int> threadId = GeneratedColumn<int>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chat_threads (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mineMeta = const VerificationMeta('mine');
  @override
  late final GeneratedColumn<bool> mine = GeneratedColumn<bool>(
    'mine',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("mine" IN (0, 1))',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extraMeta = const VerificationMeta('extra');
  @override
  late final GeneratedColumn<String> extra = GeneratedColumn<String>(
    'extra',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, threadId, mine, body, extra];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('mine')) {
      context.handle(
        _mineMeta,
        mine.isAcceptableOrUnknown(data['mine']!, _mineMeta),
      );
    } else if (isInserting) {
      context.missing(_mineMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('extra')) {
      context.handle(
        _extraMeta,
        extra.isAcceptableOrUnknown(data['extra']!, _extraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatLine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thread_id'],
      )!,
      mine: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}mine'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      extra: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra'],
      )!,
    );
  }

  @override
  $ChatLinesTable createAlias(String alias) {
    return $ChatLinesTable(attachedDatabase, alias);
  }
}

class ChatLine extends DataClass implements Insertable<ChatLine> {
  final int id;
  final int threadId;
  final bool mine;
  final String body;

  /// Charts, follow-up questions and entry cards, as JSON.
  final String extra;
  const ChatLine({
    required this.id,
    required this.threadId,
    required this.mine,
    required this.body,
    required this.extra,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['thread_id'] = Variable<int>(threadId);
    map['mine'] = Variable<bool>(mine);
    map['body'] = Variable<String>(body);
    map['extra'] = Variable<String>(extra);
    return map;
  }

  ChatLinesCompanion toCompanion(bool nullToAbsent) {
    return ChatLinesCompanion(
      id: Value(id),
      threadId: Value(threadId),
      mine: Value(mine),
      body: Value(body),
      extra: Value(extra),
    );
  }

  factory ChatLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatLine(
      id: serializer.fromJson<int>(json['id']),
      threadId: serializer.fromJson<int>(json['threadId']),
      mine: serializer.fromJson<bool>(json['mine']),
      body: serializer.fromJson<String>(json['body']),
      extra: serializer.fromJson<String>(json['extra']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'threadId': serializer.toJson<int>(threadId),
      'mine': serializer.toJson<bool>(mine),
      'body': serializer.toJson<String>(body),
      'extra': serializer.toJson<String>(extra),
    };
  }

  ChatLine copyWith({
    int? id,
    int? threadId,
    bool? mine,
    String? body,
    String? extra,
  }) => ChatLine(
    id: id ?? this.id,
    threadId: threadId ?? this.threadId,
    mine: mine ?? this.mine,
    body: body ?? this.body,
    extra: extra ?? this.extra,
  );
  ChatLine copyWithCompanion(ChatLinesCompanion data) {
    return ChatLine(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      mine: data.mine.present ? data.mine.value : this.mine,
      body: data.body.present ? data.body.value : this.body,
      extra: data.extra.present ? data.extra.value : this.extra,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatLine(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('mine: $mine, ')
          ..write('body: $body, ')
          ..write('extra: $extra')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, threadId, mine, body, extra);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatLine &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.mine == this.mine &&
          other.body == this.body &&
          other.extra == this.extra);
}

class ChatLinesCompanion extends UpdateCompanion<ChatLine> {
  final Value<int> id;
  final Value<int> threadId;
  final Value<bool> mine;
  final Value<String> body;
  final Value<String> extra;
  const ChatLinesCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.mine = const Value.absent(),
    this.body = const Value.absent(),
    this.extra = const Value.absent(),
  });
  ChatLinesCompanion.insert({
    this.id = const Value.absent(),
    required int threadId,
    required bool mine,
    required String body,
    this.extra = const Value.absent(),
  }) : threadId = Value(threadId),
       mine = Value(mine),
       body = Value(body);
  static Insertable<ChatLine> custom({
    Expression<int>? id,
    Expression<int>? threadId,
    Expression<bool>? mine,
    Expression<String>? body,
    Expression<String>? extra,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (mine != null) 'mine': mine,
      if (body != null) 'body': body,
      if (extra != null) 'extra': extra,
    });
  }

  ChatLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? threadId,
    Value<bool>? mine,
    Value<String>? body,
    Value<String>? extra,
  }) {
    return ChatLinesCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      mine: mine ?? this.mine,
      body: body ?? this.body,
      extra: extra ?? this.extra,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<int>(threadId.value);
    }
    if (mine.present) {
      map['mine'] = Variable<bool>(mine.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (extra.present) {
      map['extra'] = Variable<String>(extra.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatLinesCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('mine: $mine, ')
          ..write('body: $body, ')
          ..write('extra: $extra')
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GoalKind>($GoalsTable.$converterkind);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthsMeta = const VerificationMeta('months');
  @override
  late final GeneratedColumn<int> months = GeneratedColumn<int>(
    'months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> byDate =
      GeneratedColumn<int>(
        'by_date',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($GoalsTable.$converterbyDaten);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    target,
    months,
    byDate,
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
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('months')) {
      context.handle(
        _monthsMeta,
        months.isAcceptableOrUnknown(data['months']!, _monthsMeta),
      );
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
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $GoalsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      months: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}months'],
      ),
      byDate: $GoalsTable.$converterbyDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}by_date'],
        ),
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalKind, String, String> $converterkind =
      const EnumNameConverter<GoalKind>(GoalKind.values);
  static TypeConverter<DateTime, int> $converterbyDate = const DateConverter();
  static TypeConverter<DateTime?, int?> $converterbyDaten =
      NullAwareTypeConverter.wrap($converterbyDate);
}

class Goal extends DataClass implements Insertable<Goal> {
  final int id;
  final String name;
  final GoalKind kind;

  /// Zero while [months] decides it.
  final int target;

  /// For an emergency fund: how many months of usual costs it should cover.
  final int? months;
  final DateTime? byDate;
  const Goal({
    required this.id,
    required this.name,
    required this.kind,
    required this.target,
    this.months,
    this.byDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($GoalsTable.$converterkind.toSql(kind));
    }
    map['target'] = Variable<int>(target);
    if (!nullToAbsent || months != null) {
      map['months'] = Variable<int>(months);
    }
    if (!nullToAbsent || byDate != null) {
      map['by_date'] = Variable<int>(
        $GoalsTable.$converterbyDaten.toSql(byDate),
      );
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      target: Value(target),
      months: months == null && nullToAbsent
          ? const Value.absent()
          : Value(months),
      byDate: byDate == null && nullToAbsent
          ? const Value.absent()
          : Value(byDate),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $GoalsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      target: serializer.fromJson<int>(json['target']),
      months: serializer.fromJson<int?>(json['months']),
      byDate: serializer.fromJson<DateTime?>(json['byDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $GoalsTable.$converterkind.toJson(kind),
      ),
      'target': serializer.toJson<int>(target),
      'months': serializer.toJson<int?>(months),
      'byDate': serializer.toJson<DateTime?>(byDate),
    };
  }

  Goal copyWith({
    int? id,
    String? name,
    GoalKind? kind,
    int? target,
    Value<int?> months = const Value.absent(),
    Value<DateTime?> byDate = const Value.absent(),
  }) => Goal(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    target: target ?? this.target,
    months: months.present ? months.value : this.months,
    byDate: byDate.present ? byDate.value : this.byDate,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      target: data.target.present ? data.target.value : this.target,
      months: data.months.present ? data.months.value : this.months,
      byDate: data.byDate.present ? data.byDate.value : this.byDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('target: $target, ')
          ..write('months: $months, ')
          ..write('byDate: $byDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, target, months, byDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.target == this.target &&
          other.months == this.months &&
          other.byDate == this.byDate);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<int> id;
  final Value<String> name;
  final Value<GoalKind> kind;
  final Value<int> target;
  final Value<int?> months;
  final Value<DateTime?> byDate;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.target = const Value.absent(),
    this.months = const Value.absent(),
    this.byDate = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required GoalKind kind,
    required int target,
    this.months = const Value.absent(),
    this.byDate = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind),
       target = Value(target);
  static Insertable<Goal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? target,
    Expression<int>? months,
    Expression<int>? byDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (target != null) 'target': target,
      if (months != null) 'months': months,
      if (byDate != null) 'by_date': byDate,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<GoalKind>? kind,
    Value<int>? target,
    Value<int?>? months,
    Value<DateTime?>? byDate,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      target: target ?? this.target,
      months: months ?? this.months,
      byDate: byDate ?? this.byDate,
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
    if (kind.present) {
      map['kind'] = Variable<String>(
        $GoalsTable.$converterkind.toSql(kind.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (months.present) {
      map['months'] = Variable<int>(months.value);
    }
    if (byDate.present) {
      map['by_date'] = Variable<int>(
        $GoalsTable.$converterbyDaten.toSql(byDate.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('target: $target, ')
          ..write('months: $months, ')
          ..write('byDate: $byDate')
          ..write(')'))
        .toString();
  }
}

class $GoalMovesTable extends GoalMoves
    with TableInfo<$GoalMovesTable, GoalMove> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalMovesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($GoalMovesTable.$converterdate);
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  @override
  late final GeneratedColumn<bool> opening = GeneratedColumn<bool>(
    'opening',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("opening" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, goalId, amount, date, opening];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalMove> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalMove map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalMove(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: $GoalMovesTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}opening'],
      )!,
    );
  }

  @override
  $GoalMovesTable createAlias(String alias) {
    return $GoalMovesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
}

class GoalMove extends DataClass implements Insertable<GoalMove> {
  final int id;
  final int goalId;
  final int amount;
  final DateTime date;

  /// Saved before the app knew the goal, so not out of any month's income.
  final bool opening;
  const GoalMove({
    required this.id,
    required this.goalId,
    required this.amount,
    required this.date,
    required this.opening,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal_id'] = Variable<int>(goalId);
    map['amount'] = Variable<int>(amount);
    {
      map['date'] = Variable<int>($GoalMovesTable.$converterdate.toSql(date));
    }
    map['opening'] = Variable<bool>(opening);
    return map;
  }

  GoalMovesCompanion toCompanion(bool nullToAbsent) {
    return GoalMovesCompanion(
      id: Value(id),
      goalId: Value(goalId),
      amount: Value(amount),
      date: Value(date),
      opening: Value(opening),
    );
  }

  factory GoalMove.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalMove(
      id: serializer.fromJson<int>(json['id']),
      goalId: serializer.fromJson<int>(json['goalId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      opening: serializer.fromJson<bool>(json['opening']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goalId': serializer.toJson<int>(goalId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'opening': serializer.toJson<bool>(opening),
    };
  }

  GoalMove copyWith({
    int? id,
    int? goalId,
    int? amount,
    DateTime? date,
    bool? opening,
  }) => GoalMove(
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    opening: opening ?? this.opening,
  );
  GoalMove copyWithCompanion(GoalMovesCompanion data) {
    return GoalMove(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      opening: data.opening.present ? data.opening.value : this.opening,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalMove(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('opening: $opening')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goalId, amount, date, opening);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalMove &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.opening == this.opening);
}

class GoalMovesCompanion extends UpdateCompanion<GoalMove> {
  final Value<int> id;
  final Value<int> goalId;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<bool> opening;
  const GoalMovesCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.opening = const Value.absent(),
  });
  GoalMovesCompanion.insert({
    this.id = const Value.absent(),
    required int goalId,
    required int amount,
    required DateTime date,
    this.opening = const Value.absent(),
  }) : goalId = Value(goalId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<GoalMove> custom({
    Expression<int>? id,
    Expression<int>? goalId,
    Expression<int>? amount,
    Expression<int>? date,
    Expression<bool>? opening,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (opening != null) 'opening': opening,
    });
  }

  GoalMovesCompanion copyWith({
    Value<int>? id,
    Value<int>? goalId,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<bool>? opening,
  }) {
    return GoalMovesCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      opening: opening ?? this.opening,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $GoalMovesTable.$converterdate.toSql(date.value),
      );
    }
    if (opening.present) {
      map['opening'] = Variable<bool>(opening.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalMovesCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('opening: $opening')
          ..write(')'))
        .toString();
  }
}

class $PapersTable extends Papers with TableInfo<$PapersTable, Paper> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PapersTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaperKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PaperKind>($PapersTable.$converterkind);
  static const VerificationMeta _loanIdMeta = const VerificationMeta('loanId');
  @override
  late final GeneratedColumn<int> loanId = GeneratedColumn<int>(
    'loan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES loans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> expiresOn =
      GeneratedColumn<int>(
        'expires_on',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($PapersTable.$converterexpiresOnn);
  static const VerificationMeta _reminderDaysMeta = const VerificationMeta(
    'reminderDays',
  );
  @override
  late final GeneratedColumn<String> reminderDays = GeneratedColumn<String>(
    'reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    loanId,
    assetId,
    expiresOn,
    reminderDays,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'papers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Paper> instance, {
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
    if (data.containsKey('loan_id')) {
      context.handle(
        _loanIdMeta,
        loanId.isAcceptableOrUnknown(data['loan_id']!, _loanIdMeta),
      );
    }
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('reminder_days')) {
      context.handle(
        _reminderDaysMeta,
        reminderDays.isAcceptableOrUnknown(
          data['reminder_days']!,
          _reminderDaysMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Paper map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Paper(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $PapersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      loanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_id'],
      ),
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      ),
      expiresOn: $PapersTable.$converterexpiresOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}expires_on'],
        ),
      ),
      reminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_days'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $PapersTable createAlias(String alias) {
    return $PapersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PaperKind, String, String> $converterkind =
      const EnumNameConverter<PaperKind>(PaperKind.values);
  static TypeConverter<DateTime, int> $converterexpiresOn =
      const DateConverter();
  static TypeConverter<DateTime?, int?> $converterexpiresOnn =
      NullAwareTypeConverter.wrap($converterexpiresOn);
}

class Paper extends DataClass implements Insertable<Paper> {
  final int id;
  final String name;
  final PaperKind kind;
  final int? loanId;
  final int? assetId;
  final DateTime? expiresOn;
  final String reminderDays;
  final String note;
  const Paper({
    required this.id,
    required this.name,
    required this.kind,
    this.loanId,
    this.assetId,
    this.expiresOn,
    required this.reminderDays,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>($PapersTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || loanId != null) {
      map['loan_id'] = Variable<int>(loanId);
    }
    if (!nullToAbsent || assetId != null) {
      map['asset_id'] = Variable<int>(assetId);
    }
    if (!nullToAbsent || expiresOn != null) {
      map['expires_on'] = Variable<int>(
        $PapersTable.$converterexpiresOnn.toSql(expiresOn),
      );
    }
    map['reminder_days'] = Variable<String>(reminderDays);
    map['note'] = Variable<String>(note);
    return map;
  }

  PapersCompanion toCompanion(bool nullToAbsent) {
    return PapersCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      loanId: loanId == null && nullToAbsent
          ? const Value.absent()
          : Value(loanId),
      assetId: assetId == null && nullToAbsent
          ? const Value.absent()
          : Value(assetId),
      expiresOn: expiresOn == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresOn),
      reminderDays: Value(reminderDays),
      note: Value(note),
    );
  }

  factory Paper.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Paper(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: $PapersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      loanId: serializer.fromJson<int?>(json['loanId']),
      assetId: serializer.fromJson<int?>(json['assetId']),
      expiresOn: serializer.fromJson<DateTime?>(json['expiresOn']),
      reminderDays: serializer.fromJson<String>(json['reminderDays']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $PapersTable.$converterkind.toJson(kind),
      ),
      'loanId': serializer.toJson<int?>(loanId),
      'assetId': serializer.toJson<int?>(assetId),
      'expiresOn': serializer.toJson<DateTime?>(expiresOn),
      'reminderDays': serializer.toJson<String>(reminderDays),
      'note': serializer.toJson<String>(note),
    };
  }

  Paper copyWith({
    int? id,
    String? name,
    PaperKind? kind,
    Value<int?> loanId = const Value.absent(),
    Value<int?> assetId = const Value.absent(),
    Value<DateTime?> expiresOn = const Value.absent(),
    String? reminderDays,
    String? note,
  }) => Paper(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    loanId: loanId.present ? loanId.value : this.loanId,
    assetId: assetId.present ? assetId.value : this.assetId,
    expiresOn: expiresOn.present ? expiresOn.value : this.expiresOn,
    reminderDays: reminderDays ?? this.reminderDays,
    note: note ?? this.note,
  );
  Paper copyWithCompanion(PapersCompanion data) {
    return Paper(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      loanId: data.loanId.present ? data.loanId.value : this.loanId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      expiresOn: data.expiresOn.present ? data.expiresOn.value : this.expiresOn,
      reminderDays: data.reminderDays.present
          ? data.reminderDays.value
          : this.reminderDays,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Paper(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('loanId: $loanId, ')
          ..write('assetId: $assetId, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('reminderDays: $reminderDays, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    loanId,
    assetId,
    expiresOn,
    reminderDays,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Paper &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.loanId == this.loanId &&
          other.assetId == this.assetId &&
          other.expiresOn == this.expiresOn &&
          other.reminderDays == this.reminderDays &&
          other.note == this.note);
}

class PapersCompanion extends UpdateCompanion<Paper> {
  final Value<int> id;
  final Value<String> name;
  final Value<PaperKind> kind;
  final Value<int?> loanId;
  final Value<int?> assetId;
  final Value<DateTime?> expiresOn;
  final Value<String> reminderDays;
  final Value<String> note;
  const PapersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.loanId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.reminderDays = const Value.absent(),
    this.note = const Value.absent(),
  });
  PapersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required PaperKind kind,
    this.loanId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.expiresOn = const Value.absent(),
    this.reminderDays = const Value.absent(),
    required String note,
  }) : name = Value(name),
       kind = Value(kind),
       note = Value(note);
  static Insertable<Paper> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? loanId,
    Expression<int>? assetId,
    Expression<int>? expiresOn,
    Expression<String>? reminderDays,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (loanId != null) 'loan_id': loanId,
      if (assetId != null) 'asset_id': assetId,
      if (expiresOn != null) 'expires_on': expiresOn,
      if (reminderDays != null) 'reminder_days': reminderDays,
      if (note != null) 'note': note,
    });
  }

  PapersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<PaperKind>? kind,
    Value<int?>? loanId,
    Value<int?>? assetId,
    Value<DateTime?>? expiresOn,
    Value<String>? reminderDays,
    Value<String>? note,
  }) {
    return PapersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      loanId: loanId ?? this.loanId,
      assetId: assetId ?? this.assetId,
      expiresOn: expiresOn ?? this.expiresOn,
      reminderDays: reminderDays ?? this.reminderDays,
      note: note ?? this.note,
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
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PapersTable.$converterkind.toSql(kind.value),
      );
    }
    if (loanId.present) {
      map['loan_id'] = Variable<int>(loanId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (expiresOn.present) {
      map['expires_on'] = Variable<int>(
        $PapersTable.$converterexpiresOnn.toSql(expiresOn.value),
      );
    }
    if (reminderDays.present) {
      map['reminder_days'] = Variable<String>(reminderDays.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PapersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('loanId: $loanId, ')
          ..write('assetId: $assetId, ')
          ..write('expiresOn: $expiresOn, ')
          ..write('reminderDays: $reminderDays, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $PaperPagesTable extends PaperPages
    with TableInfo<$PaperPagesTable, PaperPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaperPagesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _paperIdMeta = const VerificationMeta(
    'paperId',
  );
  @override
  late final GeneratedColumn<int> paperId = GeneratedColumn<int>(
    'paper_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES papers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pdfMeta = const VerificationMeta('pdf');
  @override
  late final GeneratedColumn<bool> pdf = GeneratedColumn<bool>(
    'pdf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pdf" IN (0, 1))',
    ),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, paperId, pdf, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paper_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaperPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('paper_id')) {
      context.handle(
        _paperIdMeta,
        paperId.isAcceptableOrUnknown(data['paper_id']!, _paperIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paperIdMeta);
    }
    if (data.containsKey('pdf')) {
      context.handle(
        _pdfMeta,
        pdf.isAcceptableOrUnknown(data['pdf']!, _pdfMeta),
      );
    } else if (isInserting) {
      context.missing(_pdfMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaperPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaperPage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      paperId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paper_id'],
      )!,
      pdf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pdf'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $PaperPagesTable createAlias(String alias) {
    return $PaperPagesTable(attachedDatabase, alias);
  }
}

class PaperPage extends DataClass implements Insertable<PaperPage> {
  final int id;
  final int paperId;
  final bool pdf;
  final Uint8List bytes;
  const PaperPage({
    required this.id,
    required this.paperId,
    required this.pdf,
    required this.bytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['paper_id'] = Variable<int>(paperId);
    map['pdf'] = Variable<bool>(pdf);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  PaperPagesCompanion toCompanion(bool nullToAbsent) {
    return PaperPagesCompanion(
      id: Value(id),
      paperId: Value(paperId),
      pdf: Value(pdf),
      bytes: Value(bytes),
    );
  }

  factory PaperPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaperPage(
      id: serializer.fromJson<int>(json['id']),
      paperId: serializer.fromJson<int>(json['paperId']),
      pdf: serializer.fromJson<bool>(json['pdf']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'paperId': serializer.toJson<int>(paperId),
      'pdf': serializer.toJson<bool>(pdf),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  PaperPage copyWith({int? id, int? paperId, bool? pdf, Uint8List? bytes}) =>
      PaperPage(
        id: id ?? this.id,
        paperId: paperId ?? this.paperId,
        pdf: pdf ?? this.pdf,
        bytes: bytes ?? this.bytes,
      );
  PaperPage copyWithCompanion(PaperPagesCompanion data) {
    return PaperPage(
      id: data.id.present ? data.id.value : this.id,
      paperId: data.paperId.present ? data.paperId.value : this.paperId,
      pdf: data.pdf.present ? data.pdf.value : this.pdf,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaperPage(')
          ..write('id: $id, ')
          ..write('paperId: $paperId, ')
          ..write('pdf: $pdf, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, paperId, pdf, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaperPage &&
          other.id == this.id &&
          other.paperId == this.paperId &&
          other.pdf == this.pdf &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class PaperPagesCompanion extends UpdateCompanion<PaperPage> {
  final Value<int> id;
  final Value<int> paperId;
  final Value<bool> pdf;
  final Value<Uint8List> bytes;
  const PaperPagesCompanion({
    this.id = const Value.absent(),
    this.paperId = const Value.absent(),
    this.pdf = const Value.absent(),
    this.bytes = const Value.absent(),
  });
  PaperPagesCompanion.insert({
    this.id = const Value.absent(),
    required int paperId,
    required bool pdf,
    required Uint8List bytes,
  }) : paperId = Value(paperId),
       pdf = Value(pdf),
       bytes = Value(bytes);
  static Insertable<PaperPage> custom({
    Expression<int>? id,
    Expression<int>? paperId,
    Expression<bool>? pdf,
    Expression<Uint8List>? bytes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paperId != null) 'paper_id': paperId,
      if (pdf != null) 'pdf': pdf,
      if (bytes != null) 'bytes': bytes,
    });
  }

  PaperPagesCompanion copyWith({
    Value<int>? id,
    Value<int>? paperId,
    Value<bool>? pdf,
    Value<Uint8List>? bytes,
  }) {
    return PaperPagesCompanion(
      id: id ?? this.id,
      paperId: paperId ?? this.paperId,
      pdf: pdf ?? this.pdf,
      bytes: bytes ?? this.bytes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (paperId.present) {
      map['paper_id'] = Variable<int>(paperId.value);
    }
    if (pdf.present) {
      map['pdf'] = Variable<bool>(pdf.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaperPagesCompanion(')
          ..write('id: $id, ')
          ..write('paperId: $paperId, ')
          ..write('pdf: $pdf, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }
}

class $StatementsTable extends Statements
    with TableInfo<$StatementsTable, Statement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatementsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> importedOn =
      GeneratedColumn<int>(
        'imported_on',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($StatementsTable.$converterimportedOn);
  @override
  List<GeneratedColumn> get $columns => [id, name, importedOn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Statement> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Statement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Statement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      importedOn: $StatementsTable.$converterimportedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}imported_on'],
        )!,
      ),
    );
  }

  @override
  $StatementsTable createAlias(String alias) {
    return $StatementsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterimportedOn =
      const DateConverter();
}

class Statement extends DataClass implements Insertable<Statement> {
  final int id;
  final String name;
  final DateTime importedOn;
  const Statement({
    required this.id,
    required this.name,
    required this.importedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['imported_on'] = Variable<int>(
        $StatementsTable.$converterimportedOn.toSql(importedOn),
      );
    }
    return map;
  }

  StatementsCompanion toCompanion(bool nullToAbsent) {
    return StatementsCompanion(
      id: Value(id),
      name: Value(name),
      importedOn: Value(importedOn),
    );
  }

  factory Statement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Statement(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      importedOn: serializer.fromJson<DateTime>(json['importedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'importedOn': serializer.toJson<DateTime>(importedOn),
    };
  }

  Statement copyWith({int? id, String? name, DateTime? importedOn}) =>
      Statement(
        id: id ?? this.id,
        name: name ?? this.name,
        importedOn: importedOn ?? this.importedOn,
      );
  Statement copyWithCompanion(StatementsCompanion data) {
    return Statement(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      importedOn: data.importedOn.present
          ? data.importedOn.value
          : this.importedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Statement(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('importedOn: $importedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, importedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Statement &&
          other.id == this.id &&
          other.name == this.name &&
          other.importedOn == this.importedOn);
}

class StatementsCompanion extends UpdateCompanion<Statement> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> importedOn;
  const StatementsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.importedOn = const Value.absent(),
  });
  StatementsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime importedOn,
  }) : name = Value(name),
       importedOn = Value(importedOn);
  static Insertable<Statement> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? importedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (importedOn != null) 'imported_on': importedOn,
    });
  }

  StatementsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? importedOn,
  }) {
    return StatementsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      importedOn: importedOn ?? this.importedOn,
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
    if (importedOn.present) {
      map['imported_on'] = Variable<int>(
        $StatementsTable.$converterimportedOn.toSql(importedOn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('importedOn: $importedOn')
          ..write(')'))
        .toString();
  }
}

class $StatementRowsTable extends StatementRows
    with TableInfo<$StatementRowsTable, StatementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StatementRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _statementIdMeta = const VerificationMeta(
    'statementId',
  );
  @override
  late final GeneratedColumn<int> statementId = GeneratedColumn<int>(
    'statement_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES statements (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _printMeta = const VerificationMeta('print');
  @override
  late final GeneratedColumn<String> print = GeneratedColumn<String>(
    'print',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> date =
      GeneratedColumn<int>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($StatementRowsTable.$converterdate);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _narrationMeta = const VerificationMeta(
    'narration',
  );
  @override
  late final GeneratedColumn<String> narration = GeneratedColumn<String>(
    'narration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StatementRowState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StatementRowState>($StatementRowsTable.$converterstate);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES entries (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _undoMeta = const VerificationMeta('undo');
  @override
  late final GeneratedColumn<String> undo = GeneratedColumn<String>(
    'undo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    statementId,
    print,
    date,
    amount,
    narration,
    state,
    entryId,
    undo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'statement_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<StatementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('statement_id')) {
      context.handle(
        _statementIdMeta,
        statementId.isAcceptableOrUnknown(
          data['statement_id']!,
          _statementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementIdMeta);
    }
    if (data.containsKey('print')) {
      context.handle(
        _printMeta,
        print.isAcceptableOrUnknown(data['print']!, _printMeta),
      );
    } else if (isInserting) {
      context.missing(_printMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('narration')) {
      context.handle(
        _narrationMeta,
        narration.isAcceptableOrUnknown(data['narration']!, _narrationMeta),
      );
    } else if (isInserting) {
      context.missing(_narrationMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    }
    if (data.containsKey('undo')) {
      context.handle(
        _undoMeta,
        undo.isAcceptableOrUnknown(data['undo']!, _undoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StatementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StatementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      statementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_id'],
      )!,
      print: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}print'],
      )!,
      date: $StatementRowsTable.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}date'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      narration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}narration'],
      )!,
      state: $StatementRowsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      ),
      undo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}undo'],
      )!,
    );
  }

  @override
  $StatementRowsTable createAlias(String alias) {
    return $StatementRowsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdate = const DateConverter();
  static JsonTypeConverter2<StatementRowState, String, String> $converterstate =
      const EnumNameConverter<StatementRowState>(StatementRowState.values);
}

class StatementRow extends DataClass implements Insertable<StatementRow> {
  final int id;
  final int statementId;
  final String print;
  final DateTime date;

  /// Money in is positive, money out negative.
  final int amount;
  final String narration;
  final StatementRowState state;
  final int? entryId;

  /// What else this line changed, as JSON, so it can be taken back.
  final String undo;
  const StatementRow({
    required this.id,
    required this.statementId,
    required this.print,
    required this.date,
    required this.amount,
    required this.narration,
    required this.state,
    this.entryId,
    required this.undo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['statement_id'] = Variable<int>(statementId);
    map['print'] = Variable<String>(print);
    {
      map['date'] = Variable<int>(
        $StatementRowsTable.$converterdate.toSql(date),
      );
    }
    map['amount'] = Variable<int>(amount);
    map['narration'] = Variable<String>(narration);
    {
      map['state'] = Variable<String>(
        $StatementRowsTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || entryId != null) {
      map['entry_id'] = Variable<int>(entryId);
    }
    map['undo'] = Variable<String>(undo);
    return map;
  }

  StatementRowsCompanion toCompanion(bool nullToAbsent) {
    return StatementRowsCompanion(
      id: Value(id),
      statementId: Value(statementId),
      print: Value(print),
      date: Value(date),
      amount: Value(amount),
      narration: Value(narration),
      state: Value(state),
      entryId: entryId == null && nullToAbsent
          ? const Value.absent()
          : Value(entryId),
      undo: Value(undo),
    );
  }

  factory StatementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StatementRow(
      id: serializer.fromJson<int>(json['id']),
      statementId: serializer.fromJson<int>(json['statementId']),
      print: serializer.fromJson<String>(json['print']),
      date: serializer.fromJson<DateTime>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      narration: serializer.fromJson<String>(json['narration']),
      state: $StatementRowsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      entryId: serializer.fromJson<int?>(json['entryId']),
      undo: serializer.fromJson<String>(json['undo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'statementId': serializer.toJson<int>(statementId),
      'print': serializer.toJson<String>(print),
      'date': serializer.toJson<DateTime>(date),
      'amount': serializer.toJson<int>(amount),
      'narration': serializer.toJson<String>(narration),
      'state': serializer.toJson<String>(
        $StatementRowsTable.$converterstate.toJson(state),
      ),
      'entryId': serializer.toJson<int?>(entryId),
      'undo': serializer.toJson<String>(undo),
    };
  }

  StatementRow copyWith({
    int? id,
    int? statementId,
    String? print,
    DateTime? date,
    int? amount,
    String? narration,
    StatementRowState? state,
    Value<int?> entryId = const Value.absent(),
    String? undo,
  }) => StatementRow(
    id: id ?? this.id,
    statementId: statementId ?? this.statementId,
    print: print ?? this.print,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    narration: narration ?? this.narration,
    state: state ?? this.state,
    entryId: entryId.present ? entryId.value : this.entryId,
    undo: undo ?? this.undo,
  );
  StatementRow copyWithCompanion(StatementRowsCompanion data) {
    return StatementRow(
      id: data.id.present ? data.id.value : this.id,
      statementId: data.statementId.present
          ? data.statementId.value
          : this.statementId,
      print: data.print.present ? data.print.value : this.print,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      narration: data.narration.present ? data.narration.value : this.narration,
      state: data.state.present ? data.state.value : this.state,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      undo: data.undo.present ? data.undo.value : this.undo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StatementRow(')
          ..write('id: $id, ')
          ..write('statementId: $statementId, ')
          ..write('print: $print, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('narration: $narration, ')
          ..write('state: $state, ')
          ..write('entryId: $entryId, ')
          ..write('undo: $undo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    statementId,
    print,
    date,
    amount,
    narration,
    state,
    entryId,
    undo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StatementRow &&
          other.id == this.id &&
          other.statementId == this.statementId &&
          other.print == this.print &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.narration == this.narration &&
          other.state == this.state &&
          other.entryId == this.entryId &&
          other.undo == this.undo);
}

class StatementRowsCompanion extends UpdateCompanion<StatementRow> {
  final Value<int> id;
  final Value<int> statementId;
  final Value<String> print;
  final Value<DateTime> date;
  final Value<int> amount;
  final Value<String> narration;
  final Value<StatementRowState> state;
  final Value<int?> entryId;
  final Value<String> undo;
  const StatementRowsCompanion({
    this.id = const Value.absent(),
    this.statementId = const Value.absent(),
    this.print = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.narration = const Value.absent(),
    this.state = const Value.absent(),
    this.entryId = const Value.absent(),
    this.undo = const Value.absent(),
  });
  StatementRowsCompanion.insert({
    this.id = const Value.absent(),
    required int statementId,
    required String print,
    required DateTime date,
    required int amount,
    required String narration,
    required StatementRowState state,
    this.entryId = const Value.absent(),
    this.undo = const Value.absent(),
  }) : statementId = Value(statementId),
       print = Value(print),
       date = Value(date),
       amount = Value(amount),
       narration = Value(narration),
       state = Value(state);
  static Insertable<StatementRow> custom({
    Expression<int>? id,
    Expression<int>? statementId,
    Expression<String>? print,
    Expression<int>? date,
    Expression<int>? amount,
    Expression<String>? narration,
    Expression<String>? state,
    Expression<int>? entryId,
    Expression<String>? undo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (statementId != null) 'statement_id': statementId,
      if (print != null) 'print': print,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (narration != null) 'narration': narration,
      if (state != null) 'state': state,
      if (entryId != null) 'entry_id': entryId,
      if (undo != null) 'undo': undo,
    });
  }

  StatementRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? statementId,
    Value<String>? print,
    Value<DateTime>? date,
    Value<int>? amount,
    Value<String>? narration,
    Value<StatementRowState>? state,
    Value<int?>? entryId,
    Value<String>? undo,
  }) {
    return StatementRowsCompanion(
      id: id ?? this.id,
      statementId: statementId ?? this.statementId,
      print: print ?? this.print,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      narration: narration ?? this.narration,
      state: state ?? this.state,
      entryId: entryId ?? this.entryId,
      undo: undo ?? this.undo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (statementId.present) {
      map['statement_id'] = Variable<int>(statementId.value);
    }
    if (print.present) {
      map['print'] = Variable<String>(print.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(
        $StatementRowsTable.$converterdate.toSql(date.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (narration.present) {
      map['narration'] = Variable<String>(narration.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $StatementRowsTable.$converterstate.toSql(state.value),
      );
    }
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (undo.present) {
      map['undo'] = Variable<String>(undo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StatementRowsCompanion(')
          ..write('id: $id, ')
          ..write('statementId: $statementId, ')
          ..write('print: $print, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('narration: $narration, ')
          ..write('state: $state, ')
          ..write('entryId: $entryId, ')
          ..write('undo: $undo')
          ..write(')'))
        .toString();
  }
}

class $FamilyFilesTable extends FamilyFiles
    with TableInfo<$FamilyFilesTable, FamilyFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> madeOn =
      GeneratedColumn<int>(
        'made_on',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FamilyFilesTable.$convertermadeOn);
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [source, person, madeOn, data];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilyFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source};
  @override
  FamilyFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyFile(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      madeOn: $FamilyFilesTable.$convertermadeOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}made_on'],
        )!,
      ),
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $FamilyFilesTable createAlias(String alias) {
    return $FamilyFilesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertermadeOn = const DateConverter();
}

class FamilyFile extends DataClass implements Insertable<FamilyFile> {
  final String source;
  final String person;
  final DateTime madeOn;
  final String data;
  const FamilyFile({
    required this.source,
    required this.person,
    required this.madeOn,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<String>(source);
    map['person'] = Variable<String>(person);
    {
      map['made_on'] = Variable<int>(
        $FamilyFilesTable.$convertermadeOn.toSql(madeOn),
      );
    }
    map['data'] = Variable<String>(data);
    return map;
  }

  FamilyFilesCompanion toCompanion(bool nullToAbsent) {
    return FamilyFilesCompanion(
      source: Value(source),
      person: Value(person),
      madeOn: Value(madeOn),
      data: Value(data),
    );
  }

  factory FamilyFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyFile(
      source: serializer.fromJson<String>(json['source']),
      person: serializer.fromJson<String>(json['person']),
      madeOn: serializer.fromJson<DateTime>(json['madeOn']),
      data: serializer.fromJson<String>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<String>(source),
      'person': serializer.toJson<String>(person),
      'madeOn': serializer.toJson<DateTime>(madeOn),
      'data': serializer.toJson<String>(data),
    };
  }

  FamilyFile copyWith({
    String? source,
    String? person,
    DateTime? madeOn,
    String? data,
  }) => FamilyFile(
    source: source ?? this.source,
    person: person ?? this.person,
    madeOn: madeOn ?? this.madeOn,
    data: data ?? this.data,
  );
  FamilyFile copyWithCompanion(FamilyFilesCompanion data) {
    return FamilyFile(
      source: data.source.present ? data.source.value : this.source,
      person: data.person.present ? data.person.value : this.person,
      madeOn: data.madeOn.present ? data.madeOn.value : this.madeOn,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyFile(')
          ..write('source: $source, ')
          ..write('person: $person, ')
          ..write('madeOn: $madeOn, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(source, person, madeOn, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyFile &&
          other.source == this.source &&
          other.person == this.person &&
          other.madeOn == this.madeOn &&
          other.data == this.data);
}

class FamilyFilesCompanion extends UpdateCompanion<FamilyFile> {
  final Value<String> source;
  final Value<String> person;
  final Value<DateTime> madeOn;
  final Value<String> data;
  final Value<int> rowid;
  const FamilyFilesCompanion({
    this.source = const Value.absent(),
    this.person = const Value.absent(),
    this.madeOn = const Value.absent(),
    this.data = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilyFilesCompanion.insert({
    required String source,
    required String person,
    required DateTime madeOn,
    required String data,
    this.rowid = const Value.absent(),
  }) : source = Value(source),
       person = Value(person),
       madeOn = Value(madeOn),
       data = Value(data);
  static Insertable<FamilyFile> custom({
    Expression<String>? source,
    Expression<String>? person,
    Expression<int>? madeOn,
    Expression<String>? data,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (person != null) 'person': person,
      if (madeOn != null) 'made_on': madeOn,
      if (data != null) 'data': data,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilyFilesCompanion copyWith({
    Value<String>? source,
    Value<String>? person,
    Value<DateTime>? madeOn,
    Value<String>? data,
    Value<int>? rowid,
  }) {
    return FamilyFilesCompanion(
      source: source ?? this.source,
      person: person ?? this.person,
      madeOn: madeOn ?? this.madeOn,
      data: data ?? this.data,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (madeOn.present) {
      map['made_on'] = Variable<int>(
        $FamilyFilesTable.$convertermadeOn.toSql(madeOn.value),
      );
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyFilesCompanion(')
          ..write('source: $source, ')
          ..write('person: $person, ')
          ..write('madeOn: $madeOn, ')
          ..write('data: $data, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LoansTable loans = $LoansTable(this);
  late final $RepeatPrepaysTable repeatPrepays = $RepeatPrepaysTable(this);
  late final $LoanEventsTable loanEvents = $LoanEventsTable(this);
  late final $LoanPaymentsTable loanPayments = $LoanPaymentsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $CardPaymentsTable cardPayments = $CardPaymentsTable(this);
  late final $IousTable ious = $IousTable(this);
  late final $IouPaymentsTable iouPayments = $IouPaymentsTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $RecurringsTable recurrings = $RecurringsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $ExpectedIncomesTable expectedIncomes = $ExpectedIncomesTable(
    this,
  );
  late final $ChatThreadsTable chatThreads = $ChatThreadsTable(this);
  late final $ChatLinesTable chatLines = $ChatLinesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $GoalMovesTable goalMoves = $GoalMovesTable(this);
  late final $PapersTable papers = $PapersTable(this);
  late final $PaperPagesTable paperPages = $PaperPagesTable(this);
  late final $StatementsTable statements = $StatementsTable(this);
  late final $StatementRowsTable statementRows = $StatementRowsTable(this);
  late final $FamilyFilesTable familyFiles = $FamilyFilesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    loans,
    repeatPrepays,
    loanEvents,
    loanPayments,
    categories,
    cards,
    cardPayments,
    ious,
    iouPayments,
    assets,
    recurrings,
    entries,
    expectedIncomes,
    chatThreads,
    chatLines,
    goals,
    goalMoves,
    papers,
    paperPages,
    statements,
    statementRows,
    familyFiles,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loans', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('repeat_prepays', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loan_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'repeat_prepays',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loan_events', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('loan_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('card_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ious',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('iou_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('assets', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurrings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recurrings', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recurrings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chat_threads',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chat_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'goals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('goal_moves', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'loans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('papers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('papers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'papers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('paper_pages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'statements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statement_rows', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('statement_rows', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$LoansTableCreateCompanionBuilder =
    LoansCompanion Function({
      Value<int> id,
      required String name,
      required String lender,
      required LoanCategory category,
      required InterestMethod method,
      required InterestRest rest,
      required int principal,
      required double rate,
      required DateTime startDate,
      required DateTime firstEmi,
      required int tenure,
      Value<int?> emiOverride,
      Value<int?> parentId,
      required String reminderDays,
    });
typedef $$LoansTableUpdateCompanionBuilder =
    LoansCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> lender,
      Value<LoanCategory> category,
      Value<InterestMethod> method,
      Value<InterestRest> rest,
      Value<int> principal,
      Value<double> rate,
      Value<DateTime> startDate,
      Value<DateTime> firstEmi,
      Value<int> tenure,
      Value<int?> emiOverride,
      Value<int?> parentId,
      Value<String> reminderDays,
    });

final class $$LoansTableReferences
    extends BaseReferences<_$AppDatabase, $LoansTable, Loan> {
  $$LoansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _parentIdTable(_$AppDatabase db) =>
      db.loans.createAlias('loans__parent_id__loans__id');

  $$LoansTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<int>('parent_id');
    if ($_column == null) return null;
    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RepeatPrepaysTable, List<RepeatPrepay>>
  _repeatPrepaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.repeatPrepays,
    aliasName: 'loans__id__repeat_prepays__loan_id',
  );

  $$RepeatPrepaysTableProcessedTableManager get repeatPrepaysRefs {
    final manager = $$RepeatPrepaysTableTableManager(
      $_db,
      $_db.repeatPrepays,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_repeatPrepaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoanEventsTable, List<LoanEvent>>
  _loanEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loanEvents,
    aliasName: 'loans__id__loan_events__loan_id',
  );

  $$LoanEventsTableProcessedTableManager get loanEventsRefs {
    final manager = $$LoanEventsTableTableManager(
      $_db,
      $_db.loanEvents,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loanEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoanPaymentsTable, List<LoanPayment>>
  _loanPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loanPayments,
    aliasName: 'loans__id__loan_payments__loan_id',
  );

  $$LoanPaymentsTableProcessedTableManager get loanPaymentsRefs {
    final manager = $$LoanPaymentsTableTableManager(
      $_db,
      $_db.loanPayments,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loanPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AssetsTable, List<Asset>> _assetsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.assets,
    aliasName: 'loans__id__assets__loan_id',
  );

  $$AssetsTableProcessedTableManager get assetsRefs {
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_assetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PapersTable, List<Paper>> _papersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.papers,
    aliasName: 'loans__id__papers__loan_id',
  );

  $$PapersTableProcessedTableManager get papersRefs {
    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.loanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_papersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LoansTableFilterComposer extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableFilterComposer({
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

  ColumnFilters<String> get lender => $composableBuilder(
    column: $table.lender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LoanCategory, LoanCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<InterestMethod, InterestMethod, String>
  get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<InterestRest, InterestRest, String> get rest =>
      $composableBuilder(
        column: $table.rest,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get startDate =>
      $composableBuilder(
        column: $table.startDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get firstEmi =>
      $composableBuilder(
        column: $table.firstEmi,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get tenure => $composableBuilder(
    column: $table.tenure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emiOverride => $composableBuilder(
    column: $table.emiOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get parentId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> repeatPrepaysRefs(
    Expression<bool> Function($$RepeatPrepaysTableFilterComposer f) f,
  ) {
    final $$RepeatPrepaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repeatPrepays,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepeatPrepaysTableFilterComposer(
            $db: $db,
            $table: $db.repeatPrepays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loanEventsRefs(
    Expression<bool> Function($$LoanEventsTableFilterComposer f) f,
  ) {
    final $$LoanEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanEvents,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanEventsTableFilterComposer(
            $db: $db,
            $table: $db.loanEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loanPaymentsRefs(
    Expression<bool> Function($$LoanPaymentsTableFilterComposer f) f,
  ) {
    final $$LoanPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanPayments,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.loanPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> assetsRefs(
    Expression<bool> Function($$AssetsTableFilterComposer f) f,
  ) {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> papersRefs(
    Expression<bool> Function($$PapersTableFilterComposer f) f,
  ) {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableOrderingComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableOrderingComposer({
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

  ColumnOrderings<String> get lender => $composableBuilder(
    column: $table.lender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rest => $composableBuilder(
    column: $table.rest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principal => $composableBuilder(
    column: $table.principal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstEmi => $composableBuilder(
    column: $table.firstEmi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tenure => $composableBuilder(
    column: $table.tenure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emiOverride => $composableBuilder(
    column: $table.emiOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get parentId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoansTable> {
  $$LoansTableAnnotationComposer({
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

  GeneratedColumn<String> get lender =>
      $composableBuilder(column: $table.lender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LoanCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterestMethod, String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InterestRest, String> get rest =>
      $composableBuilder(column: $table.rest, builder: (column) => column);

  GeneratedColumn<int> get principal =>
      $composableBuilder(column: $table.principal, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get firstEmi =>
      $composableBuilder(column: $table.firstEmi, builder: (column) => column);

  GeneratedColumn<int> get tenure =>
      $composableBuilder(column: $table.tenure, builder: (column) => column);

  GeneratedColumn<int> get emiOverride => $composableBuilder(
    column: $table.emiOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => column,
  );

  $$LoansTableAnnotationComposer get parentId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> repeatPrepaysRefs<T extends Object>(
    Expression<T> Function($$RepeatPrepaysTableAnnotationComposer a) f,
  ) {
    final $$RepeatPrepaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repeatPrepays,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepeatPrepaysTableAnnotationComposer(
            $db: $db,
            $table: $db.repeatPrepays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loanEventsRefs<T extends Object>(
    Expression<T> Function($$LoanEventsTableAnnotationComposer a) f,
  ) {
    final $$LoanEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanEvents,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.loanEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loanPaymentsRefs<T extends Object>(
    Expression<T> Function($$LoanPaymentsTableAnnotationComposer a) f,
  ) {
    final $$LoanPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanPayments,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.loanPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> assetsRefs<T extends Object>(
    Expression<T> Function($$AssetsTableAnnotationComposer a) f,
  ) {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> papersRefs<T extends Object>(
    Expression<T> Function($$PapersTableAnnotationComposer a) f,
  ) {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.loanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoansTable,
          Loan,
          $$LoansTableFilterComposer,
          $$LoansTableOrderingComposer,
          $$LoansTableAnnotationComposer,
          $$LoansTableCreateCompanionBuilder,
          $$LoansTableUpdateCompanionBuilder,
          (Loan, $$LoansTableReferences),
          Loan,
          PrefetchHooks Function({
            bool parentId,
            bool repeatPrepaysRefs,
            bool loanEventsRefs,
            bool loanPaymentsRefs,
            bool assetsRefs,
            bool papersRefs,
          })
        > {
  $$LoansTableTableManager(_$AppDatabase db, $LoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> lender = const Value.absent(),
                Value<LoanCategory> category = const Value.absent(),
                Value<InterestMethod> method = const Value.absent(),
                Value<InterestRest> rest = const Value.absent(),
                Value<int> principal = const Value.absent(),
                Value<double> rate = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> firstEmi = const Value.absent(),
                Value<int> tenure = const Value.absent(),
                Value<int?> emiOverride = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
              }) => LoansCompanion(
                id: id,
                name: name,
                lender: lender,
                category: category,
                method: method,
                rest: rest,
                principal: principal,
                rate: rate,
                startDate: startDate,
                firstEmi: firstEmi,
                tenure: tenure,
                emiOverride: emiOverride,
                parentId: parentId,
                reminderDays: reminderDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String lender,
                required LoanCategory category,
                required InterestMethod method,
                required InterestRest rest,
                required int principal,
                required double rate,
                required DateTime startDate,
                required DateTime firstEmi,
                required int tenure,
                Value<int?> emiOverride = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                required String reminderDays,
              }) => LoansCompanion.insert(
                id: id,
                name: name,
                lender: lender,
                category: category,
                method: method,
                rest: rest,
                principal: principal,
                rate: rate,
                startDate: startDate,
                firstEmi: firstEmi,
                tenure: tenure,
                emiOverride: emiOverride,
                parentId: parentId,
                reminderDays: reminderDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoansTable, Loan>(table),
                  $$LoansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                parentId = false,
                repeatPrepaysRefs = false,
                loanEventsRefs = false,
                loanPaymentsRefs = false,
                assetsRefs = false,
                papersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (repeatPrepaysRefs) db.repeatPrepays,
                    if (loanEventsRefs) db.loanEvents,
                    if (loanPaymentsRefs) db.loanPayments,
                    if (assetsRefs) db.assets,
                    if (papersRefs) db.papers,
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
                        if (parentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.parentId,
                                    referencedTable: $$LoansTableReferences
                                        ._parentIdTable(db),
                                    referencedColumn: $$LoansTableReferences
                                        ._parentIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (repeatPrepaysRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          RepeatPrepay,
                          $RepeatPrepaysTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._repeatPrepaysRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).repeatPrepaysRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (loanEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          LoanEvent,
                          $LoanEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._loanEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).loanEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (loanPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          LoanPayment,
                          $LoanPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._loanPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(
                                db,
                                table,
                                p0,
                              ).loanPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (assetsRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          Asset,
                          $AssetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._assetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(db, table, p0).assetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                      if (papersRefs)
                        await $_getPrefetchedDataByColumns<
                          Loan,
                          $LoansTable,
                          Paper,
                          $PapersTable
                        >(
                          currentTable: table,
                          referencedTable: $$LoansTableReferences
                              ._papersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoansTableReferences(db, table, p0).papersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'loan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoansTable,
      Loan,
      $$LoansTableFilterComposer,
      $$LoansTableOrderingComposer,
      $$LoansTableAnnotationComposer,
      $$LoansTableCreateCompanionBuilder,
      $$LoansTableUpdateCompanionBuilder,
      (Loan, $$LoansTableReferences),
      Loan,
      PrefetchHooks Function({
        bool parentId,
        bool repeatPrepaysRefs,
        bool loanEventsRefs,
        bool loanPaymentsRefs,
        bool assetsRefs,
        bool papersRefs,
      })
    >;
typedef $$RepeatPrepaysTableCreateCompanionBuilder =
    RepeatPrepaysCompanion Function({
      Value<int> id,
      required int loanId,
      required int amount,
      required DateTime startedOn,
      required DateTime nextDate,
      required int day,
      required int everyMonths,
      Value<DateTime?> endsOn,
      Value<double> stepUp,
      required EmiEffect effect,
      required String reminderDays,
    });
typedef $$RepeatPrepaysTableUpdateCompanionBuilder =
    RepeatPrepaysCompanion Function({
      Value<int> id,
      Value<int> loanId,
      Value<int> amount,
      Value<DateTime> startedOn,
      Value<DateTime> nextDate,
      Value<int> day,
      Value<int> everyMonths,
      Value<DateTime?> endsOn,
      Value<double> stepUp,
      Value<EmiEffect> effect,
      Value<String> reminderDays,
    });

final class $$RepeatPrepaysTableReferences
    extends BaseReferences<_$AppDatabase, $RepeatPrepaysTable, RepeatPrepay> {
  $$RepeatPrepaysTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('repeat_prepays__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoanEventsTable, List<LoanEvent>>
  _loanEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loanEvents,
    aliasName: 'repeat_prepays__id__loan_events__plan_id',
  );

  $$LoanEventsTableProcessedTableManager get loanEventsRefs {
    final manager = $$LoanEventsTableTableManager(
      $_db,
      $_db.loanEvents,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_loanEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RepeatPrepaysTableFilterComposer
    extends Composer<_$AppDatabase, $RepeatPrepaysTable> {
  $$RepeatPrepaysTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get startedOn =>
      $composableBuilder(
        column: $table.startedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get nextDate =>
      $composableBuilder(
        column: $table.nextDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get endsOn =>
      $composableBuilder(
        column: $table.endsOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get stepUp => $composableBuilder(
    column: $table.stepUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EmiEffect, EmiEffect, String> get effect =>
      $composableBuilder(
        column: $table.effect,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loanEventsRefs(
    Expression<bool> Function($$LoanEventsTableFilterComposer f) f,
  ) {
    final $$LoanEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanEvents,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanEventsTableFilterComposer(
            $db: $db,
            $table: $db.loanEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepeatPrepaysTableOrderingComposer
    extends Composer<_$AppDatabase, $RepeatPrepaysTable> {
  $$RepeatPrepaysTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedOn => $composableBuilder(
    column: $table.startedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextDate => $composableBuilder(
    column: $table.nextDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endsOn => $composableBuilder(
    column: $table.endsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stepUp => $composableBuilder(
    column: $table.stepUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effect => $composableBuilder(
    column: $table.effect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepeatPrepaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepeatPrepaysTable> {
  $$RepeatPrepaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get startedOn =>
      $composableBuilder(column: $table.startedOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get nextDate =>
      $composableBuilder(column: $table.nextDate, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get endsOn =>
      $composableBuilder(column: $table.endsOn, builder: (column) => column);

  GeneratedColumn<double> get stepUp =>
      $composableBuilder(column: $table.stepUp, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EmiEffect, String> get effect =>
      $composableBuilder(column: $table.effect, builder: (column) => column);

  GeneratedColumn<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => column,
  );

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loanEventsRefs<T extends Object>(
    Expression<T> Function($$LoanEventsTableAnnotationComposer a) f,
  ) {
    final $$LoanEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loanEvents,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoanEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.loanEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepeatPrepaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepeatPrepaysTable,
          RepeatPrepay,
          $$RepeatPrepaysTableFilterComposer,
          $$RepeatPrepaysTableOrderingComposer,
          $$RepeatPrepaysTableAnnotationComposer,
          $$RepeatPrepaysTableCreateCompanionBuilder,
          $$RepeatPrepaysTableUpdateCompanionBuilder,
          (RepeatPrepay, $$RepeatPrepaysTableReferences),
          RepeatPrepay,
          PrefetchHooks Function({bool loanId, bool loanEventsRefs})
        > {
  $$RepeatPrepaysTableTableManager(_$AppDatabase db, $RepeatPrepaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepeatPrepaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepeatPrepaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepeatPrepaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> startedOn = const Value.absent(),
                Value<DateTime> nextDate = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> everyMonths = const Value.absent(),
                Value<DateTime?> endsOn = const Value.absent(),
                Value<double> stepUp = const Value.absent(),
                Value<EmiEffect> effect = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
              }) => RepeatPrepaysCompanion(
                id: id,
                loanId: loanId,
                amount: amount,
                startedOn: startedOn,
                nextDate: nextDate,
                day: day,
                everyMonths: everyMonths,
                endsOn: endsOn,
                stepUp: stepUp,
                effect: effect,
                reminderDays: reminderDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required int amount,
                required DateTime startedOn,
                required DateTime nextDate,
                required int day,
                required int everyMonths,
                Value<DateTime?> endsOn = const Value.absent(),
                Value<double> stepUp = const Value.absent(),
                required EmiEffect effect,
                required String reminderDays,
              }) => RepeatPrepaysCompanion.insert(
                id: id,
                loanId: loanId,
                amount: amount,
                startedOn: startedOn,
                nextDate: nextDate,
                day: day,
                everyMonths: everyMonths,
                endsOn: endsOn,
                stepUp: stepUp,
                effect: effect,
                reminderDays: reminderDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepeatPrepaysTable, RepeatPrepay>(table),
                  $$RepeatPrepaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false, loanEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (loanEventsRefs) db.loanEvents],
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
                    if (loanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.loanId,
                                referencedTable: $$RepeatPrepaysTableReferences
                                    ._loanIdTable(db),
                                referencedColumn: $$RepeatPrepaysTableReferences
                                    ._loanIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (loanEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      RepeatPrepay,
                      $RepeatPrepaysTable,
                      LoanEvent,
                      $LoanEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$RepeatPrepaysTableReferences
                          ._loanEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RepeatPrepaysTableReferences(
                            db,
                            table,
                            p0,
                          ).loanEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'plan_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RepeatPrepaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepeatPrepaysTable,
      RepeatPrepay,
      $$RepeatPrepaysTableFilterComposer,
      $$RepeatPrepaysTableOrderingComposer,
      $$RepeatPrepaysTableAnnotationComposer,
      $$RepeatPrepaysTableCreateCompanionBuilder,
      $$RepeatPrepaysTableUpdateCompanionBuilder,
      (RepeatPrepay, $$RepeatPrepaysTableReferences),
      RepeatPrepay,
      PrefetchHooks Function({bool loanId, bool loanEventsRefs})
    >;
typedef $$LoanEventsTableCreateCompanionBuilder =
    LoanEventsCompanion Function({
      Value<int> id,
      required int loanId,
      required LoanEventType type,
      required DateTime date,
      Value<int> amount,
      Value<double> rate,
      required EmiEffect effect,
      Value<int?> newEmi,
      Value<int?> planId,
    });
typedef $$LoanEventsTableUpdateCompanionBuilder =
    LoanEventsCompanion Function({
      Value<int> id,
      Value<int> loanId,
      Value<LoanEventType> type,
      Value<DateTime> date,
      Value<int> amount,
      Value<double> rate,
      Value<EmiEffect> effect,
      Value<int?> newEmi,
      Value<int?> planId,
    });

final class $$LoanEventsTableReferences
    extends BaseReferences<_$AppDatabase, $LoanEventsTable, LoanEvent> {
  $$LoanEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('loan_events__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RepeatPrepaysTable _planIdTable(_$AppDatabase db) =>
      db.repeatPrepays.createAlias('loan_events__plan_id__repeat_prepays__id');

  $$RepeatPrepaysTableProcessedTableManager? get planId {
    final $_column = $_itemColumn<int>('plan_id');
    if ($_column == null) return null;
    final manager = $$RepeatPrepaysTableTableManager(
      $_db,
      $_db.repeatPrepays,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoanEventsTableFilterComposer
    extends Composer<_$AppDatabase, $LoanEventsTable> {
  $$LoanEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<LoanEventType, LoanEventType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EmiEffect, EmiEffect, String> get effect =>
      $composableBuilder(
        column: $table.effect,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get newEmi => $composableBuilder(
    column: $table.newEmi,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepeatPrepaysTableFilterComposer get planId {
    final $$RepeatPrepaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.repeatPrepays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepeatPrepaysTableFilterComposer(
            $db: $db,
            $table: $db.repeatPrepays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanEventsTable> {
  $$LoanEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rate => $composableBuilder(
    column: $table.rate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effect => $composableBuilder(
    column: $table.effect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newEmi => $composableBuilder(
    column: $table.newEmi,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepeatPrepaysTableOrderingComposer get planId {
    final $$RepeatPrepaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.repeatPrepays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepeatPrepaysTableOrderingComposer(
            $db: $db,
            $table: $db.repeatPrepays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanEventsTable> {
  $$LoanEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LoanEventType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get rate =>
      $composableBuilder(column: $table.rate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EmiEffect, String> get effect =>
      $composableBuilder(column: $table.effect, builder: (column) => column);

  GeneratedColumn<int> get newEmi =>
      $composableBuilder(column: $table.newEmi, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepeatPrepaysTableAnnotationComposer get planId {
    final $$RepeatPrepaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.repeatPrepays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepeatPrepaysTableAnnotationComposer(
            $db: $db,
            $table: $db.repeatPrepays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanEventsTable,
          LoanEvent,
          $$LoanEventsTableFilterComposer,
          $$LoanEventsTableOrderingComposer,
          $$LoanEventsTableAnnotationComposer,
          $$LoanEventsTableCreateCompanionBuilder,
          $$LoanEventsTableUpdateCompanionBuilder,
          (LoanEvent, $$LoanEventsTableReferences),
          LoanEvent,
          PrefetchHooks Function({bool loanId, bool planId})
        > {
  $$LoanEventsTableTableManager(_$AppDatabase db, $LoanEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> loanId = const Value.absent(),
                Value<LoanEventType> type = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<double> rate = const Value.absent(),
                Value<EmiEffect> effect = const Value.absent(),
                Value<int?> newEmi = const Value.absent(),
                Value<int?> planId = const Value.absent(),
              }) => LoanEventsCompanion(
                id: id,
                loanId: loanId,
                type: type,
                date: date,
                amount: amount,
                rate: rate,
                effect: effect,
                newEmi: newEmi,
                planId: planId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int loanId,
                required LoanEventType type,
                required DateTime date,
                Value<int> amount = const Value.absent(),
                Value<double> rate = const Value.absent(),
                required EmiEffect effect,
                Value<int?> newEmi = const Value.absent(),
                Value<int?> planId = const Value.absent(),
              }) => LoanEventsCompanion.insert(
                id: id,
                loanId: loanId,
                type: type,
                date: date,
                amount: amount,
                rate: rate,
                effect: effect,
                newEmi: newEmi,
                planId: planId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoanEventsTable, LoanEvent>(table),
                  $$LoanEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false, planId = false}) {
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
                    if (loanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.loanId,
                                referencedTable: $$LoanEventsTableReferences
                                    ._loanIdTable(db),
                                referencedColumn: $$LoanEventsTableReferences
                                    ._loanIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (planId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.planId,
                                referencedTable: $$LoanEventsTableReferences
                                    ._planIdTable(db),
                                referencedColumn: $$LoanEventsTableReferences
                                    ._planIdTable(db)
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

typedef $$LoanEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanEventsTable,
      LoanEvent,
      $$LoanEventsTableFilterComposer,
      $$LoanEventsTableOrderingComposer,
      $$LoanEventsTableAnnotationComposer,
      $$LoanEventsTableCreateCompanionBuilder,
      $$LoanEventsTableUpdateCompanionBuilder,
      (LoanEvent, $$LoanEventsTableReferences),
      LoanEvent,
      PrefetchHooks Function({bool loanId, bool planId})
    >;
typedef $$LoanPaymentsTableCreateCompanionBuilder =
    LoanPaymentsCompanion Function({
      required int loanId,
      required int number,
      Value<DateTime?> paidOn,
      Value<int?> amount,
      Value<int> rowid,
    });
typedef $$LoanPaymentsTableUpdateCompanionBuilder =
    LoanPaymentsCompanion Function({
      Value<int> loanId,
      Value<int> number,
      Value<DateTime?> paidOn,
      Value<int?> amount,
      Value<int> rowid,
    });

final class $$LoanPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $LoanPaymentsTable, LoanPayment> {
  $$LoanPaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('loan_payments__loan_id__loans__id');

  $$LoansTableProcessedTableManager get loanId {
    final $_column = $_itemColumn<int>('loan_id')!;

    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoanPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get paidOn =>
      $composableBuilder(
        column: $table.paidOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanPaymentsTable> {
  $$LoanPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoanPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanPaymentsTable,
          LoanPayment,
          $$LoanPaymentsTableFilterComposer,
          $$LoanPaymentsTableOrderingComposer,
          $$LoanPaymentsTableAnnotationComposer,
          $$LoanPaymentsTableCreateCompanionBuilder,
          $$LoanPaymentsTableUpdateCompanionBuilder,
          (LoanPayment, $$LoanPaymentsTableReferences),
          LoanPayment,
          PrefetchHooks Function({bool loanId})
        > {
  $$LoanPaymentsTableTableManager(_$AppDatabase db, $LoanPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> loanId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<DateTime?> paidOn = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoanPaymentsCompanion(
                loanId: loanId,
                number: number,
                paidOn: paidOn,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int loanId,
                required int number,
                Value<DateTime?> paidOn = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoanPaymentsCompanion.insert(
                loanId: loanId,
                number: number,
                paidOn: paidOn,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LoanPaymentsTable, LoanPayment>(table),
                  $$LoanPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({loanId = false}) {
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
                    if (loanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.loanId,
                                referencedTable: $$LoanPaymentsTableReferences
                                    ._loanIdTable(db),
                                referencedColumn: $$LoanPaymentsTableReferences
                                    ._loanIdTable(db)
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

typedef $$LoanPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanPaymentsTable,
      LoanPayment,
      $$LoanPaymentsTableFilterComposer,
      $$LoanPaymentsTableOrderingComposer,
      $$LoanPaymentsTableAnnotationComposer,
      $$LoanPaymentsTableCreateCompanionBuilder,
      $$LoanPaymentsTableUpdateCompanionBuilder,
      (LoanPayment, $$LoanPaymentsTableReferences),
      LoanPayment,
      PrefetchHooks Function({bool loanId})
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      required String name,
      required EntryKind kind,
      required String icon,
      Value<bool> locked,
      Value<int?> budget,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<EntryKind> kind,
      Value<String> icon,
      Value<bool> locked,
      Value<int?> budget,
    });

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'categories__id__recurrings__category_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'categories__id__entries__category_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExpectedIncomesTable, List<ExpectedIncome>>
  _expectedIncomesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.expectedIncomes,
    aliasName: 'categories__id__expected_incomes__category_id',
  );

  $$ExpectedIncomesTableProcessedTableManager get expectedIncomesRefs {
    final manager = $$ExpectedIncomesTableTableManager(
      $_db,
      $_db.expectedIncomes,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _expectedIncomesRefsTable($_db),
    );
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
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryKind, EntryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get budget => $composableBuilder(
    column: $table.budget,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> expectedIncomesRefs(
    Expression<bool> Function($$ExpectedIncomesTableFilterComposer f) f,
  ) {
    final $$ExpectedIncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expectedIncomes,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpectedIncomesTableFilterComposer(
            $db: $db,
            $table: $db.expectedIncomes,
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get budget => $composableBuilder(
    column: $table.budget,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<int> get budget =>
      $composableBuilder(column: $table.budget, builder: (column) => column);

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> expectedIncomesRefs<T extends Object>(
    Expression<T> Function($$ExpectedIncomesTableAnnotationComposer a) f,
  ) {
    final $$ExpectedIncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.expectedIncomes,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpectedIncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.expectedIncomes,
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
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({
            bool recurringsRefs,
            bool entriesRefs,
            bool expectedIncomesRefs,
          })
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
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<EntryKind> kind = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int?> budget = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                kind: kind,
                icon: icon,
                locked: locked,
                budget: budget,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required EntryKind kind,
                required String icon,
                Value<bool> locked = const Value.absent(),
                Value<int?> budget = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                icon: icon,
                locked: locked,
                budget: budget,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recurringsRefs = false,
                entriesRefs = false,
                expectedIncomesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurringsRefs) db.recurrings,
                    if (entriesRefs) db.entries,
                    if (expectedIncomesRefs) db.expectedIncomes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurringsRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          Recurring,
                          $RecurringsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._recurringsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (expectedIncomesRefs)
                        await $_getPrefetchedDataByColumns<
                          Category,
                          $CategoriesTable,
                          ExpectedIncome,
                          $ExpectedIncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._expectedIncomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).expectedIncomesRefs,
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
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({
        bool recurringsRefs,
        bool entriesRefs,
        bool expectedIncomesRefs,
      })
    >;
typedef $$CardsTableCreateCompanionBuilder =
    CardsCompanion Function({
      Value<int> id,
      required String name,
      required int opening,
      required DateTime openedOn,
      required int statementDay,
      required int dueDay,
      required String reminderDays,
    });
typedef $$CardsTableUpdateCompanionBuilder =
    CardsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> opening,
      Value<DateTime> openedOn,
      Value<int> statementDay,
      Value<int> dueDay,
      Value<String> reminderDays,
    });

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CreditCard> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CardPaymentsTable, List<CardPayment>>
  _cardPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cardPayments,
    aliasName: 'cards__id__card_payments__card_id',
  );

  $$CardPaymentsTableProcessedTableManager get cardPaymentsRefs {
    final manager = $$CardPaymentsTableTableManager(
      $_db,
      $_db.cardPayments,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'cards__id__recurrings__card_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'cards__id__entries__card_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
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

  ColumnFilters<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get openedOn =>
      $composableBuilder(
        column: $table.openedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cardPaymentsRefs(
    Expression<bool> Function($$CardPaymentsTableFilterComposer f) f,
  ) {
    final $$CardPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardPayments,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.cardPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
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

  ColumnOrderings<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openedOn => $composableBuilder(
    column: $table.openedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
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

  GeneratedColumn<int> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get openedOn =>
      $composableBuilder(column: $table.openedOn, builder: (column) => column);

  GeneratedColumn<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => column,
  );

  Expression<T> cardPaymentsRefs<T extends Object>(
    Expression<T> Function($$CardPaymentsTableAnnotationComposer a) f,
  ) {
    final $$CardPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cardPayments,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.cardPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CreditCard,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CreditCard, $$CardsTableReferences),
          CreditCard,
          PrefetchHooks Function({
            bool cardPaymentsRefs,
            bool recurringsRefs,
            bool entriesRefs,
          })
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> opening = const Value.absent(),
                Value<DateTime> openedOn = const Value.absent(),
                Value<int> statementDay = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                name: name,
                opening: opening,
                openedOn: openedOn,
                statementDay: statementDay,
                dueDay: dueDay,
                reminderDays: reminderDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int opening,
                required DateTime openedOn,
                required int statementDay,
                required int dueDay,
                required String reminderDays,
              }) => CardsCompanion.insert(
                id: id,
                name: name,
                opening: opening,
                openedOn: openedOn,
                statementDay: statementDay,
                dueDay: dueDay,
                reminderDays: reminderDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CreditCard>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cardPaymentsRefs = false,
                recurringsRefs = false,
                entriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cardPaymentsRefs) db.cardPayments,
                    if (recurringsRefs) db.recurrings,
                    if (entriesRefs) db.entries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cardPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CardsTable,
                          CardPayment,
                          $CardPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardsTableReferences
                              ._cardPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardsTableReferences(
                                db,
                                table,
                                p0,
                              ).cardPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (recurringsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CardsTable,
                          Recurring,
                          $RecurringsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardsTableReferences
                              ._recurringsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCard,
                          $CardsTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardsTableReferences(db, table, p0).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CreditCard,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CreditCard, $$CardsTableReferences),
      CreditCard,
      PrefetchHooks Function({
        bool cardPaymentsRefs,
        bool recurringsRefs,
        bool entriesRefs,
      })
    >;
typedef $$CardPaymentsTableCreateCompanionBuilder =
    CardPaymentsCompanion Function({
      Value<int> id,
      required int cardId,
      required int amount,
      required DateTime date,
    });
typedef $$CardPaymentsTableUpdateCompanionBuilder =
    CardPaymentsCompanion Function({
      Value<int> id,
      Value<int> cardId,
      Value<int> amount,
      Value<DateTime> date,
    });

final class $$CardPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $CardPaymentsTable, CardPayment> {
  $$CardPaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('card_payments__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CardPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $CardPaymentsTable> {
  $$CardPaymentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardPaymentsTable> {
  $$CardPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardPaymentsTable> {
  $$CardPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardPaymentsTable,
          CardPayment,
          $$CardPaymentsTableFilterComposer,
          $$CardPaymentsTableOrderingComposer,
          $$CardPaymentsTableAnnotationComposer,
          $$CardPaymentsTableCreateCompanionBuilder,
          $$CardPaymentsTableUpdateCompanionBuilder,
          (CardPayment, $$CardPaymentsTableReferences),
          CardPayment,
          PrefetchHooks Function({bool cardId})
        > {
  $$CardPaymentsTableTableManager(_$AppDatabase db, $CardPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => CardPaymentsCompanion(
                id: id,
                cardId: cardId,
                amount: amount,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required int amount,
                required DateTime date,
              }) => CardPaymentsCompanion.insert(
                id: id,
                cardId: cardId,
                amount: amount,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardPaymentsTable, CardPayment>(table),
                  $$CardPaymentsTableReferences(db, table, e),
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
                                referencedTable: $$CardPaymentsTableReferences
                                    ._cardIdTable(db),
                                referencedColumn: $$CardPaymentsTableReferences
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

typedef $$CardPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardPaymentsTable,
      CardPayment,
      $$CardPaymentsTableFilterComposer,
      $$CardPaymentsTableOrderingComposer,
      $$CardPaymentsTableAnnotationComposer,
      $$CardPaymentsTableCreateCompanionBuilder,
      $$CardPaymentsTableUpdateCompanionBuilder,
      (CardPayment, $$CardPaymentsTableReferences),
      CardPayment,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$IousTableCreateCompanionBuilder =
    IousCompanion Function({
      Value<int> id,
      required IouKind kind,
      required String person,
      required int amount,
      required DateTime date,
      Value<DateTime?> dueOn,
      required String note,
    });
typedef $$IousTableUpdateCompanionBuilder =
    IousCompanion Function({
      Value<int> id,
      Value<IouKind> kind,
      Value<String> person,
      Value<int> amount,
      Value<DateTime> date,
      Value<DateTime?> dueOn,
      Value<String> note,
    });

final class $$IousTableReferences
    extends BaseReferences<_$AppDatabase, $IousTable, Iou> {
  $$IousTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$IouPaymentsTable, List<IouPayment>>
  _iouPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.iouPayments,
    aliasName: 'ious__id__iou_payments__iou_id',
  );

  $$IouPaymentsTableProcessedTableManager get iouPaymentsRefs {
    final manager = $$IouPaymentsTableTableManager(
      $_db,
      $_db.iouPayments,
    ).filter((f) => f.iouId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_iouPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IousTableFilterComposer extends Composer<_$AppDatabase, $IousTable> {
  $$IousTableFilterComposer({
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

  ColumnWithTypeConverterFilters<IouKind, IouKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get dueOn =>
      $composableBuilder(
        column: $table.dueOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> iouPaymentsRefs(
    Expression<bool> Function($$IouPaymentsTableFilterComposer f) f,
  ) {
    final $$IouPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.iouPayments,
      getReferencedColumn: (t) => t.iouId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IouPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.iouPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IousTableOrderingComposer extends Composer<_$AppDatabase, $IousTable> {
  $$IousTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IousTableAnnotationComposer
    extends Composer<_$AppDatabase, $IousTable> {
  $$IousTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IouKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  Expression<T> iouPaymentsRefs<T extends Object>(
    Expression<T> Function($$IouPaymentsTableAnnotationComposer a) f,
  ) {
    final $$IouPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.iouPayments,
      getReferencedColumn: (t) => t.iouId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IouPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.iouPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IousTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IousTable,
          Iou,
          $$IousTableFilterComposer,
          $$IousTableOrderingComposer,
          $$IousTableAnnotationComposer,
          $$IousTableCreateCompanionBuilder,
          $$IousTableUpdateCompanionBuilder,
          (Iou, $$IousTableReferences),
          Iou,
          PrefetchHooks Function({bool iouPaymentsRefs})
        > {
  $$IousTableTableManager(_$AppDatabase db, $IousTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IousTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IousTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IousTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<IouKind> kind = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> dueOn = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => IousCompanion(
                id: id,
                kind: kind,
                person: person,
                amount: amount,
                date: date,
                dueOn: dueOn,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required IouKind kind,
                required String person,
                required int amount,
                required DateTime date,
                Value<DateTime?> dueOn = const Value.absent(),
                required String note,
              }) => IousCompanion.insert(
                id: id,
                kind: kind,
                person: person,
                amount: amount,
                date: date,
                dueOn: dueOn,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IousTable, Iou>(table),
                  $$IousTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({iouPaymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (iouPaymentsRefs) db.iouPayments],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (iouPaymentsRefs)
                    await $_getPrefetchedDataByColumns<
                      Iou,
                      $IousTable,
                      IouPayment,
                      $IouPaymentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$IousTableReferences
                          ._iouPaymentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$IousTableReferences(db, table, p0).iouPaymentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'iou_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$IousTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IousTable,
      Iou,
      $$IousTableFilterComposer,
      $$IousTableOrderingComposer,
      $$IousTableAnnotationComposer,
      $$IousTableCreateCompanionBuilder,
      $$IousTableUpdateCompanionBuilder,
      (Iou, $$IousTableReferences),
      Iou,
      PrefetchHooks Function({bool iouPaymentsRefs})
    >;
typedef $$IouPaymentsTableCreateCompanionBuilder =
    IouPaymentsCompanion Function({
      Value<int> id,
      required int iouId,
      required int amount,
      required DateTime date,
    });
typedef $$IouPaymentsTableUpdateCompanionBuilder =
    IouPaymentsCompanion Function({
      Value<int> id,
      Value<int> iouId,
      Value<int> amount,
      Value<DateTime> date,
    });

final class $$IouPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $IouPaymentsTable, IouPayment> {
  $$IouPaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $IousTable _iouIdTable(_$AppDatabase db) =>
      db.ious.createAlias('iou_payments__iou_id__ious__id');

  $$IousTableProcessedTableManager get iouId {
    final $_column = $_itemColumn<int>('iou_id')!;

    final manager = $$IousTableTableManager(
      $_db,
      $_db.ious,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_iouIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IouPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $IouPaymentsTable> {
  $$IouPaymentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$IousTableFilterComposer get iouId {
    final $$IousTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.iouId,
      referencedTable: $db.ious,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IousTableFilterComposer(
            $db: $db,
            $table: $db.ious,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IouPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $IouPaymentsTable> {
  $$IouPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$IousTableOrderingComposer get iouId {
    final $$IousTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.iouId,
      referencedTable: $db.ious,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IousTableOrderingComposer(
            $db: $db,
            $table: $db.ious,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IouPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IouPaymentsTable> {
  $$IouPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$IousTableAnnotationComposer get iouId {
    final $$IousTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.iouId,
      referencedTable: $db.ious,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IousTableAnnotationComposer(
            $db: $db,
            $table: $db.ious,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IouPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IouPaymentsTable,
          IouPayment,
          $$IouPaymentsTableFilterComposer,
          $$IouPaymentsTableOrderingComposer,
          $$IouPaymentsTableAnnotationComposer,
          $$IouPaymentsTableCreateCompanionBuilder,
          $$IouPaymentsTableUpdateCompanionBuilder,
          (IouPayment, $$IouPaymentsTableReferences),
          IouPayment,
          PrefetchHooks Function({bool iouId})
        > {
  $$IouPaymentsTableTableManager(_$AppDatabase db, $IouPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IouPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IouPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IouPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> iouId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => IouPaymentsCompanion(
                id: id,
                iouId: iouId,
                amount: amount,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int iouId,
                required int amount,
                required DateTime date,
              }) => IouPaymentsCompanion.insert(
                id: id,
                iouId: iouId,
                amount: amount,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IouPaymentsTable, IouPayment>(table),
                  $$IouPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({iouId = false}) {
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
                    if (iouId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.iouId,
                                referencedTable: $$IouPaymentsTableReferences
                                    ._iouIdTable(db),
                                referencedColumn: $$IouPaymentsTableReferences
                                    ._iouIdTable(db)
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

typedef $$IouPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IouPaymentsTable,
      IouPayment,
      $$IouPaymentsTableFilterComposer,
      $$IouPaymentsTableOrderingComposer,
      $$IouPaymentsTableAnnotationComposer,
      $$IouPaymentsTableCreateCompanionBuilder,
      $$IouPaymentsTableUpdateCompanionBuilder,
      (IouPayment, $$IouPaymentsTableReferences),
      IouPayment,
      PrefetchHooks Function({bool iouId})
    >;
typedef $$AssetsTableCreateCompanionBuilder =
    AssetsCompanion Function({
      Value<int> id,
      required String name,
      required AssetType type,
      required int value,
      required DateTime valuedOn,
      required double growth,
      required String note,
      Value<int?> loanId,
    });
typedef $$AssetsTableUpdateCompanionBuilder =
    AssetsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<AssetType> type,
      Value<int> value,
      Value<DateTime> valuedOn,
      Value<double> growth,
      Value<String> note,
      Value<int?> loanId,
    });

final class $$AssetsTableReferences
    extends BaseReferences<_$AppDatabase, $AssetsTable, Asset> {
  $$AssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('assets__loan_id__loans__id');

  $$LoansTableProcessedTableManager? get loanId {
    final $_column = $_itemColumn<int>('loan_id');
    if ($_column == null) return null;
    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecurringsTable, List<Recurring>>
  _recurringsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurrings,
    aliasName: 'assets__id__recurrings__asset_id',
  );

  $$RecurringsTableProcessedTableManager get recurringsRefs {
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'assets__id__entries__asset_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PapersTable, List<Paper>> _papersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.papers,
    aliasName: 'assets__id__papers__asset_id',
  );

  $$PapersTableProcessedTableManager get papersRefs {
    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_papersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AssetType, AssetType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get valuedOn =>
      $composableBuilder(
        column: $table.valuedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get growth => $composableBuilder(
    column: $table.growth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recurringsRefs(
    Expression<bool> Function($$RecurringsTableFilterComposer f) f,
  ) {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> papersRefs(
    Expression<bool> Function($$PapersTableFilterComposer f) f,
  ) {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valuedOn => $composableBuilder(
    column: $table.valuedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get growth => $composableBuilder(
    column: $table.growth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<AssetType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get valuedOn =>
      $composableBuilder(column: $table.valuedOn, builder: (column) => column);

  GeneratedColumn<double> get growth =>
      $composableBuilder(column: $table.growth, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recurringsRefs<T extends Object>(
    Expression<T> Function($$RecurringsTableAnnotationComposer a) f,
  ) {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> papersRefs<T extends Object>(
    Expression<T> Function($$PapersTableAnnotationComposer a) f,
  ) {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, $$AssetsTableReferences),
          Asset,
          PrefetchHooks Function({
            bool loanId,
            bool recurringsRefs,
            bool entriesRefs,
            bool papersRefs,
          })
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<AssetType> type = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<DateTime> valuedOn = const Value.absent(),
                Value<double> growth = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int?> loanId = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                name: name,
                type: type,
                value: value,
                valuedOn: valuedOn,
                growth: growth,
                note: note,
                loanId: loanId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required AssetType type,
                required int value,
                required DateTime valuedOn,
                required double growth,
                required String note,
                Value<int?> loanId = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                name: name,
                type: type,
                value: value,
                valuedOn: valuedOn,
                growth: growth,
                note: note,
                loanId: loanId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetsTable, Asset>(table),
                  $$AssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                loanId = false,
                recurringsRefs = false,
                entriesRefs = false,
                papersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurringsRefs) db.recurrings,
                    if (entriesRefs) db.entries,
                    if (papersRefs) db.papers,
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
                        if (loanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.loanId,
                                    referencedTable: $$AssetsTableReferences
                                        ._loanIdTable(db),
                                    referencedColumn: $$AssetsTableReferences
                                        ._loanIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurringsRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Recurring,
                          $RecurringsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._recurringsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (papersRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Paper,
                          $PapersTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._papersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(db, table, p0).papersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, $$AssetsTableReferences),
      Asset,
      PrefetchHooks Function({
        bool loanId,
        bool recurringsRefs,
        bool entriesRefs,
        bool papersRefs,
      })
    >;
typedef $$RecurringsTableCreateCompanionBuilder =
    RecurringsCompanion Function({
      Value<int> id,
      required EntryKind kind,
      required int amount,
      required int categoryId,
      required String note,
      Value<PaymentMode?> mode,
      required int day,
      required DateTime nextDate,
      Value<int?> cardId,
      Value<int?> assetId,
      Value<String> reminderDays,
      Value<int> everyMonths,
      Value<bool> varies,
      Value<DateTime?> lastPaid,
      Value<DateTime?> billedOn,
    });
typedef $$RecurringsTableUpdateCompanionBuilder =
    RecurringsCompanion Function({
      Value<int> id,
      Value<EntryKind> kind,
      Value<int> amount,
      Value<int> categoryId,
      Value<String> note,
      Value<PaymentMode?> mode,
      Value<int> day,
      Value<DateTime> nextDate,
      Value<int?> cardId,
      Value<int?> assetId,
      Value<String> reminderDays,
      Value<int> everyMonths,
      Value<bool> varies,
      Value<DateTime?> lastPaid,
      Value<DateTime?> billedOn,
    });

final class $$RecurringsTableReferences
    extends BaseReferences<_$AppDatabase, $RecurringsTable, Recurring> {
  $$RecurringsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('recurrings__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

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

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('recurrings__card_id__cards__id');

  $$CardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('recurrings__asset_id__assets__id');

  $$AssetsTableProcessedTableManager? get assetId {
    final $_column = $_itemColumn<int>('asset_id');
    if ($_column == null) return null;
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<Entry>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'recurrings__id__entries__recurring_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.recurringId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurringsTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringsTable> {
  $$RecurringsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<EntryKind, EntryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMode?, PaymentMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get nextDate =>
      $composableBuilder(
        column: $table.nextDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get varies => $composableBuilder(
    column: $table.varies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastPaid =>
      $composableBuilder(
        column: $table.lastPaid,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get billedOn =>
      $composableBuilder(
        column: $table.billedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurringsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringsTable> {
  $$RecurringsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextDate => $composableBuilder(
    column: $table.nextDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get varies => $composableBuilder(
    column: $table.varies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPaid => $composableBuilder(
    column: $table.lastPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get billedOn => $composableBuilder(
    column: $table.billedOn,
    builder: (column) => ColumnOrderings(column),
  );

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

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringsTable> {
  $$RecurringsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMode?, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get nextDate =>
      $composableBuilder(column: $table.nextDate, builder: (column) => column);

  GeneratedColumn<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get varies =>
      $composableBuilder(column: $table.varies, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastPaid =>
      $composableBuilder(column: $table.lastPaid, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get billedOn =>
      $composableBuilder(column: $table.billedOn, builder: (column) => column);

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

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurringsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringsTable,
          Recurring,
          $$RecurringsTableFilterComposer,
          $$RecurringsTableOrderingComposer,
          $$RecurringsTableAnnotationComposer,
          $$RecurringsTableCreateCompanionBuilder,
          $$RecurringsTableUpdateCompanionBuilder,
          (Recurring, $$RecurringsTableReferences),
          Recurring,
          PrefetchHooks Function({
            bool categoryId,
            bool cardId,
            bool assetId,
            bool entriesRefs,
          })
        > {
  $$RecurringsTableTableManager(_$AppDatabase db, $RecurringsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<EntryKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<PaymentMode?> mode = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<DateTime> nextDate = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
                Value<int> everyMonths = const Value.absent(),
                Value<bool> varies = const Value.absent(),
                Value<DateTime?> lastPaid = const Value.absent(),
                Value<DateTime?> billedOn = const Value.absent(),
              }) => RecurringsCompanion(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                note: note,
                mode: mode,
                day: day,
                nextDate: nextDate,
                cardId: cardId,
                assetId: assetId,
                reminderDays: reminderDays,
                everyMonths: everyMonths,
                varies: varies,
                lastPaid: lastPaid,
                billedOn: billedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required EntryKind kind,
                required int amount,
                required int categoryId,
                required String note,
                Value<PaymentMode?> mode = const Value.absent(),
                required int day,
                required DateTime nextDate,
                Value<int?> cardId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
                Value<int> everyMonths = const Value.absent(),
                Value<bool> varies = const Value.absent(),
                Value<DateTime?> lastPaid = const Value.absent(),
                Value<DateTime?> billedOn = const Value.absent(),
              }) => RecurringsCompanion.insert(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                note: note,
                mode: mode,
                day: day,
                nextDate: nextDate,
                cardId: cardId,
                assetId: assetId,
                reminderDays: reminderDays,
                everyMonths: everyMonths,
                varies: varies,
                lastPaid: lastPaid,
                billedOn: billedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurringsTable, Recurring>(table),
                  $$RecurringsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                cardId = false,
                assetId = false,
                entriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (entriesRefs) db.entries],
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
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$RecurringsTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn:
                                        $$RecurringsTableReferences
                                            ._categoryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (cardId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.cardId,
                                    referencedTable: $$RecurringsTableReferences
                                        ._cardIdTable(db),
                                    referencedColumn:
                                        $$RecurringsTableReferences
                                            ._cardIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (assetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.assetId,
                                    referencedTable: $$RecurringsTableReferences
                                        ._assetIdTable(db),
                                    referencedColumn:
                                        $$RecurringsTableReferences
                                            ._assetIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Recurring,
                          $RecurringsTable,
                          Entry,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringsTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recurring_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecurringsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringsTable,
      Recurring,
      $$RecurringsTableFilterComposer,
      $$RecurringsTableOrderingComposer,
      $$RecurringsTableAnnotationComposer,
      $$RecurringsTableCreateCompanionBuilder,
      $$RecurringsTableUpdateCompanionBuilder,
      (Recurring, $$RecurringsTableReferences),
      Recurring,
      PrefetchHooks Function({
        bool categoryId,
        bool cardId,
        bool assetId,
        bool entriesRefs,
      })
    >;
typedef $$EntriesTableCreateCompanionBuilder =
    EntriesCompanion Function({
      Value<int> id,
      required EntryKind kind,
      required int amount,
      required int categoryId,
      required DateTime date,
      required String note,
      Value<PaymentMode?> mode,
      Value<int?> cardId,
      Value<int?> assetId,
      Value<int?> recurringId,
    });
typedef $$EntriesTableUpdateCompanionBuilder =
    EntriesCompanion Function({
      Value<int> id,
      Value<EntryKind> kind,
      Value<int> amount,
      Value<int> categoryId,
      Value<DateTime> date,
      Value<String> note,
      Value<PaymentMode?> mode,
      Value<int?> cardId,
      Value<int?> assetId,
      Value<int?> recurringId,
    });

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, Entry> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('entries__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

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

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('entries__card_id__cards__id');

  $$CardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('entries__asset_id__assets__id');

  $$AssetsTableProcessedTableManager? get assetId {
    final $_column = $_itemColumn<int>('asset_id');
    if ($_column == null) return null;
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecurringsTable _recurringIdTable(_$AppDatabase db) =>
      db.recurrings.createAlias('entries__recurring_id__recurrings__id');

  $$RecurringsTableProcessedTableManager? get recurringId {
    final $_column = $_itemColumn<int>('recurring_id');
    if ($_column == null) return null;
    final manager = $$RecurringsTableTableManager(
      $_db,
      $_db.recurrings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurringIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StatementRowsTable, List<StatementRow>>
  _statementRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.statementRows,
    aliasName: 'entries__id__statement_rows__entry_id',
  );

  $$StatementRowsTableProcessedTableManager get statementRowsRefs {
    final manager = $$StatementRowsTableTableManager(
      $_db,
      $_db.statementRows,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_statementRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<EntryKind, EntryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMode?, PaymentMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringsTableFilterComposer get recurringId {
    final $$RecurringsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableFilterComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> statementRowsRefs(
    Expression<bool> Function($$StatementRowsTableFilterComposer f) f,
  ) {
    final $$StatementRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementRows,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementRowsTableFilterComposer(
            $db: $db,
            $table: $db.statementRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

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

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringsTableOrderingComposer get recurringId {
    final $$RecurringsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableOrderingComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMode?, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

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

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringsTableAnnotationComposer get recurringId {
    final $$RecurringsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recurringId,
      referencedTable: $db.recurrings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringsTableAnnotationComposer(
            $db: $db,
            $table: $db.recurrings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> statementRowsRefs<T extends Object>(
    Expression<T> Function($$StatementRowsTableAnnotationComposer a) f,
  ) {
    final $$StatementRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementRows,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.statementRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, $$EntriesTableReferences),
          Entry,
          PrefetchHooks Function({
            bool categoryId,
            bool cardId,
            bool assetId,
            bool recurringId,
            bool statementRowsRefs,
          })
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<EntryKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<PaymentMode?> mode = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<int?> recurringId = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                date: date,
                note: note,
                mode: mode,
                cardId: cardId,
                assetId: assetId,
                recurringId: recurringId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required EntryKind kind,
                required int amount,
                required int categoryId,
                required DateTime date,
                required String note,
                Value<PaymentMode?> mode = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<int?> recurringId = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                kind: kind,
                amount: amount,
                categoryId: categoryId,
                date: date,
                note: note,
                mode: mode,
                cardId: cardId,
                assetId: assetId,
                recurringId: recurringId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, Entry>(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                cardId = false,
                assetId = false,
                recurringId = false,
                statementRowsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (statementRowsRefs) db.statementRows,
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
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$EntriesTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $$EntriesTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (cardId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.cardId,
                                    referencedTable: $$EntriesTableReferences
                                        ._cardIdTable(db),
                                    referencedColumn: $$EntriesTableReferences
                                        ._cardIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (assetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.assetId,
                                    referencedTable: $$EntriesTableReferences
                                        ._assetIdTable(db),
                                    referencedColumn: $$EntriesTableReferences
                                        ._assetIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (recurringId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.recurringId,
                                    referencedTable: $$EntriesTableReferences
                                        ._recurringIdTable(db),
                                    referencedColumn: $$EntriesTableReferences
                                        ._recurringIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (statementRowsRefs)
                        await $_getPrefetchedDataByColumns<
                          Entry,
                          $EntriesTable,
                          StatementRow,
                          $StatementRowsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EntriesTableReferences
                              ._statementRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).statementRowsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, $$EntriesTableReferences),
      Entry,
      PrefetchHooks Function({
        bool categoryId,
        bool cardId,
        bool assetId,
        bool recurringId,
        bool statementRowsRefs,
      })
    >;
typedef $$ExpectedIncomesTableCreateCompanionBuilder =
    ExpectedIncomesCompanion Function({
      Value<int> id,
      required int amount,
      required int categoryId,
      required String note,
      required DateTime date,
    });
typedef $$ExpectedIncomesTableUpdateCompanionBuilder =
    ExpectedIncomesCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<int> categoryId,
      Value<String> note,
      Value<DateTime> date,
    });

final class $$ExpectedIncomesTableReferences
    extends
        BaseReferences<_$AppDatabase, $ExpectedIncomesTable, ExpectedIncome> {
  $$ExpectedIncomesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('expected_incomes__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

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

class $$ExpectedIncomesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpectedIncomesTable> {
  $$ExpectedIncomesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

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

class $$ExpectedIncomesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpectedIncomesTable> {
  $$ExpectedIncomesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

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

class $$ExpectedIncomesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpectedIncomesTable> {
  $$ExpectedIncomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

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

class $$ExpectedIncomesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpectedIncomesTable,
          ExpectedIncome,
          $$ExpectedIncomesTableFilterComposer,
          $$ExpectedIncomesTableOrderingComposer,
          $$ExpectedIncomesTableAnnotationComposer,
          $$ExpectedIncomesTableCreateCompanionBuilder,
          $$ExpectedIncomesTableUpdateCompanionBuilder,
          (ExpectedIncome, $$ExpectedIncomesTableReferences),
          ExpectedIncome,
          PrefetchHooks Function({bool categoryId})
        > {
  $$ExpectedIncomesTableTableManager(
    _$AppDatabase db,
    $ExpectedIncomesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpectedIncomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpectedIncomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpectedIncomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => ExpectedIncomesCompanion(
                id: id,
                amount: amount,
                categoryId: categoryId,
                note: note,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required int categoryId,
                required String note,
                required DateTime date,
              }) => ExpectedIncomesCompanion.insert(
                id: id,
                amount: amount,
                categoryId: categoryId,
                note: note,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpectedIncomesTable, ExpectedIncome>(table),
                  $$ExpectedIncomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable:
                                    $$ExpectedIncomesTableReferences
                                        ._categoryIdTable(db),
                                referencedColumn:
                                    $$ExpectedIncomesTableReferences
                                        ._categoryIdTable(db)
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

typedef $$ExpectedIncomesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpectedIncomesTable,
      ExpectedIncome,
      $$ExpectedIncomesTableFilterComposer,
      $$ExpectedIncomesTableOrderingComposer,
      $$ExpectedIncomesTableAnnotationComposer,
      $$ExpectedIncomesTableCreateCompanionBuilder,
      $$ExpectedIncomesTableUpdateCompanionBuilder,
      (ExpectedIncome, $$ExpectedIncomesTableReferences),
      ExpectedIncome,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$ChatThreadsTableCreateCompanionBuilder =
    ChatThreadsCompanion Function({
      Value<int> id,
      required String title,
      required int at,
    });
typedef $$ChatThreadsTableUpdateCompanionBuilder =
    ChatThreadsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> at,
    });

final class $$ChatThreadsTableReferences
    extends BaseReferences<_$AppDatabase, $ChatThreadsTable, ChatThread> {
  $$ChatThreadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChatLinesTable, List<ChatLine>>
  _chatLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatLines,
    aliasName: 'chat_threads__id__chat_lines__thread_id',
  );

  $$ChatLinesTableProcessedTableManager get chatLinesRefs {
    final manager = $$ChatLinesTableTableManager(
      $_db,
      $_db.chatLines,
    ).filter((f) => f.threadId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChatThreadsTableFilterComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chatLinesRefs(
    Expression<bool> Function($$ChatLinesTableFilterComposer f) f,
  ) {
    final $$ChatLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatLines,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatLinesTableFilterComposer(
            $db: $db,
            $table: $db.chatLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatThreadsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatThreadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatThreadsTable> {
  $$ChatThreadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  Expression<T> chatLinesRefs<T extends Object>(
    Expression<T> Function($$ChatLinesTableAnnotationComposer a) f,
  ) {
    final $$ChatLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatLines,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.chatLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChatThreadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatThreadsTable,
          ChatThread,
          $$ChatThreadsTableFilterComposer,
          $$ChatThreadsTableOrderingComposer,
          $$ChatThreadsTableAnnotationComposer,
          $$ChatThreadsTableCreateCompanionBuilder,
          $$ChatThreadsTableUpdateCompanionBuilder,
          (ChatThread, $$ChatThreadsTableReferences),
          ChatThread,
          PrefetchHooks Function({bool chatLinesRefs})
        > {
  $$ChatThreadsTableTableManager(_$AppDatabase db, $ChatThreadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatThreadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatThreadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatThreadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> at = const Value.absent(),
              }) => ChatThreadsCompanion(id: id, title: title, at: at),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int at,
              }) => ChatThreadsCompanion.insert(id: id, title: title, at: at),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatThreadsTable, ChatThread>(table),
                  $$ChatThreadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (chatLinesRefs) db.chatLines],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (chatLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      ChatThread,
                      $ChatThreadsTable,
                      ChatLine,
                      $ChatLinesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ChatThreadsTableReferences
                          ._chatLinesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ChatThreadsTableReferences(
                            db,
                            table,
                            p0,
                          ).chatLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'thread_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ChatThreadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatThreadsTable,
      ChatThread,
      $$ChatThreadsTableFilterComposer,
      $$ChatThreadsTableOrderingComposer,
      $$ChatThreadsTableAnnotationComposer,
      $$ChatThreadsTableCreateCompanionBuilder,
      $$ChatThreadsTableUpdateCompanionBuilder,
      (ChatThread, $$ChatThreadsTableReferences),
      ChatThread,
      PrefetchHooks Function({bool chatLinesRefs})
    >;
typedef $$ChatLinesTableCreateCompanionBuilder =
    ChatLinesCompanion Function({
      Value<int> id,
      required int threadId,
      required bool mine,
      required String body,
      Value<String> extra,
    });
typedef $$ChatLinesTableUpdateCompanionBuilder =
    ChatLinesCompanion Function({
      Value<int> id,
      Value<int> threadId,
      Value<bool> mine,
      Value<String> body,
      Value<String> extra,
    });

final class $$ChatLinesTableReferences
    extends BaseReferences<_$AppDatabase, $ChatLinesTable, ChatLine> {
  $$ChatLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChatThreadsTable _threadIdTable(_$AppDatabase db) =>
      db.chatThreads.createAlias('chat_lines__thread_id__chat_threads__id');

  $$ChatThreadsTableProcessedTableManager get threadId {
    final $_column = $_itemColumn<int>('thread_id')!;

    final manager = $$ChatThreadsTableTableManager(
      $_db,
      $_db.chatThreads,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_threadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatLinesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatLinesTable> {
  $$ChatLinesTableFilterComposer({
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

  ColumnFilters<bool> get mine => $composableBuilder(
    column: $table.mine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatThreadsTableFilterComposer get threadId {
    final $$ChatThreadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableFilterComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatLinesTable> {
  $$ChatLinesTableOrderingComposer({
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

  ColumnOrderings<bool> get mine => $composableBuilder(
    column: $table.mine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatThreadsTableOrderingComposer get threadId {
    final $$ChatThreadsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableOrderingComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatLinesTable> {
  $$ChatLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get mine =>
      $composableBuilder(column: $table.mine, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => column);

  $$ChatThreadsTableAnnotationComposer get threadId {
    final $$ChatThreadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.chatThreads,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatThreadsTableAnnotationComposer(
            $db: $db,
            $table: $db.chatThreads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatLinesTable,
          ChatLine,
          $$ChatLinesTableFilterComposer,
          $$ChatLinesTableOrderingComposer,
          $$ChatLinesTableAnnotationComposer,
          $$ChatLinesTableCreateCompanionBuilder,
          $$ChatLinesTableUpdateCompanionBuilder,
          (ChatLine, $$ChatLinesTableReferences),
          ChatLine,
          PrefetchHooks Function({bool threadId})
        > {
  $$ChatLinesTableTableManager(_$AppDatabase db, $ChatLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> threadId = const Value.absent(),
                Value<bool> mine = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> extra = const Value.absent(),
              }) => ChatLinesCompanion(
                id: id,
                threadId: threadId,
                mine: mine,
                body: body,
                extra: extra,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int threadId,
                required bool mine,
                required String body,
                Value<String> extra = const Value.absent(),
              }) => ChatLinesCompanion.insert(
                id: id,
                threadId: threadId,
                mine: mine,
                body: body,
                extra: extra,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatLinesTable, ChatLine>(table),
                  $$ChatLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({threadId = false}) {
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
                    if (threadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.threadId,
                                referencedTable: $$ChatLinesTableReferences
                                    ._threadIdTable(db),
                                referencedColumn: $$ChatLinesTableReferences
                                    ._threadIdTable(db)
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

typedef $$ChatLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatLinesTable,
      ChatLine,
      $$ChatLinesTableFilterComposer,
      $$ChatLinesTableOrderingComposer,
      $$ChatLinesTableAnnotationComposer,
      $$ChatLinesTableCreateCompanionBuilder,
      $$ChatLinesTableUpdateCompanionBuilder,
      (ChatLine, $$ChatLinesTableReferences),
      ChatLine,
      PrefetchHooks Function({bool threadId})
    >;
typedef $$GoalsTableCreateCompanionBuilder =
    GoalsCompanion Function({
      Value<int> id,
      required String name,
      required GoalKind kind,
      required int target,
      Value<int?> months,
      Value<DateTime?> byDate,
    });
typedef $$GoalsTableUpdateCompanionBuilder =
    GoalsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<GoalKind> kind,
      Value<int> target,
      Value<int?> months,
      Value<DateTime?> byDate,
    });

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, Goal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GoalMovesTable, List<GoalMove>>
  _goalMovesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.goalMoves,
    aliasName: 'goals__id__goal_moves__goal_id',
  );

  $$GoalMovesTableProcessedTableManager get goalMovesRefs {
    final manager = $$GoalMovesTableTableManager(
      $_db,
      $_db.goalMoves,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<GoalKind, GoalKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get byDate =>
      $composableBuilder(
        column: $table.byDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> goalMovesRefs(
    Expression<bool> Function($$GoalMovesTableFilterComposer f) f,
  ) {
    final $$GoalMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableFilterComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byDate => $composableBuilder(
    column: $table.byDate,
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get months =>
      $composableBuilder(column: $table.months, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get byDate =>
      $composableBuilder(column: $table.byDate, builder: (column) => column);

  Expression<T> goalMovesRefs<T extends Object>(
    Expression<T> Function($$GoalMovesTableAnnotationComposer a) f,
  ) {
    final $$GoalMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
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
          (Goal, $$GoalsTableReferences),
          Goal,
          PrefetchHooks Function({bool goalMovesRefs})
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
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<GoalKind> kind = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int?> months = const Value.absent(),
                Value<DateTime?> byDate = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                name: name,
                kind: kind,
                target: target,
                months: months,
                byDate: byDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required GoalKind kind,
                required int target,
                Value<int?> months = const Value.absent(),
                Value<DateTime?> byDate = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                target: target,
                months: months,
                byDate: byDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalMovesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (goalMovesRefs) db.goalMoves],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (goalMovesRefs)
                    await $_getPrefetchedDataByColumns<
                      Goal,
                      $GoalsTable,
                      GoalMove,
                      $GoalMovesTable
                    >(
                      currentTable: table,
                      referencedTable: $$GoalsTableReferences
                          ._goalMovesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$GoalsTableReferences(db, table, p0).goalMovesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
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
      (Goal, $$GoalsTableReferences),
      Goal,
      PrefetchHooks Function({bool goalMovesRefs})
    >;
typedef $$GoalMovesTableCreateCompanionBuilder =
    GoalMovesCompanion Function({
      Value<int> id,
      required int goalId,
      required int amount,
      required DateTime date,
      Value<bool> opening,
    });
typedef $$GoalMovesTableUpdateCompanionBuilder =
    GoalMovesCompanion Function({
      Value<int> id,
      Value<int> goalId,
      Value<int> amount,
      Value<DateTime> date,
      Value<bool> opening,
    });

final class $$GoalMovesTableReferences
    extends BaseReferences<_$AppDatabase, $GoalMovesTable, GoalMove> {
  $$GoalMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('goal_moves__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<int>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalMovesTableFilterComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalMovesTable,
          GoalMove,
          $$GoalMovesTableFilterComposer,
          $$GoalMovesTableOrderingComposer,
          $$GoalMovesTableAnnotationComposer,
          $$GoalMovesTableCreateCompanionBuilder,
          $$GoalMovesTableUpdateCompanionBuilder,
          (GoalMove, $$GoalMovesTableReferences),
          GoalMove,
          PrefetchHooks Function({bool goalId})
        > {
  $$GoalMovesTableTableManager(_$AppDatabase db, $GoalMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> goalId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> opening = const Value.absent(),
              }) => GoalMovesCompanion(
                id: id,
                goalId: goalId,
                amount: amount,
                date: date,
                opening: opening,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int goalId,
                required int amount,
                required DateTime date,
                Value<bool> opening = const Value.absent(),
              }) => GoalMovesCompanion.insert(
                id: id,
                goalId: goalId,
                amount: amount,
                date: date,
                opening: opening,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalMovesTable, GoalMove>(table),
                  $$GoalMovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.goalId,
                                referencedTable: $$GoalMovesTableReferences
                                    ._goalIdTable(db),
                                referencedColumn: $$GoalMovesTableReferences
                                    ._goalIdTable(db)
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

typedef $$GoalMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalMovesTable,
      GoalMove,
      $$GoalMovesTableFilterComposer,
      $$GoalMovesTableOrderingComposer,
      $$GoalMovesTableAnnotationComposer,
      $$GoalMovesTableCreateCompanionBuilder,
      $$GoalMovesTableUpdateCompanionBuilder,
      (GoalMove, $$GoalMovesTableReferences),
      GoalMove,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$PapersTableCreateCompanionBuilder =
    PapersCompanion Function({
      Value<int> id,
      required String name,
      required PaperKind kind,
      Value<int?> loanId,
      Value<int?> assetId,
      Value<DateTime?> expiresOn,
      Value<String> reminderDays,
      required String note,
    });
typedef $$PapersTableUpdateCompanionBuilder =
    PapersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<PaperKind> kind,
      Value<int?> loanId,
      Value<int?> assetId,
      Value<DateTime?> expiresOn,
      Value<String> reminderDays,
      Value<String> note,
    });

final class $$PapersTableReferences
    extends BaseReferences<_$AppDatabase, $PapersTable, Paper> {
  $$PapersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LoansTable _loanIdTable(_$AppDatabase db) =>
      db.loans.createAlias('papers__loan_id__loans__id');

  $$LoansTableProcessedTableManager? get loanId {
    final $_column = $_itemColumn<int>('loan_id');
    if ($_column == null) return null;
    final manager = $$LoansTableTableManager(
      $_db,
      $_db.loans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AssetsTable _assetIdTable(_$AppDatabase db) =>
      db.assets.createAlias('papers__asset_id__assets__id');

  $$AssetsTableProcessedTableManager? get assetId {
    final $_column = $_itemColumn<int>('asset_id');
    if ($_column == null) return null;
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaperPagesTable, List<PaperPage>>
  _paperPagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.paperPages,
    aliasName: 'papers__id__paper_pages__paper_id',
  );

  $$PaperPagesTableProcessedTableManager get paperPagesRefs {
    final manager = $$PaperPagesTableTableManager(
      $_db,
      $_db.paperPages,
    ).filter((f) => f.paperId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_paperPagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PapersTableFilterComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<PaperKind, PaperKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get expiresOn =>
      $composableBuilder(
        column: $table.expiresOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$LoansTableFilterComposer get loanId {
    final $$LoansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableFilterComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paperPagesRefs(
    Expression<bool> Function($$PaperPagesTableFilterComposer f) f,
  ) {
    final $$PaperPagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperPages,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperPagesTableFilterComposer(
            $db: $db,
            $table: $db.paperPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PapersTableOrderingComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresOn => $composableBuilder(
    column: $table.expiresOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoansTableOrderingComposer get loanId {
    final $$LoansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableOrderingComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PapersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PapersTable> {
  $$PapersTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<PaperKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get expiresOn =>
      $composableBuilder(column: $table.expiresOn, builder: (column) => column);

  GeneratedColumn<String> get reminderDays => $composableBuilder(
    column: $table.reminderDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$LoansTableAnnotationComposer get loanId {
    final $$LoansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loanId,
      referencedTable: $db.loans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoansTableAnnotationComposer(
            $db: $db,
            $table: $db.loans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paperPagesRefs<T extends Object>(
    Expression<T> Function($$PaperPagesTableAnnotationComposer a) f,
  ) {
    final $$PaperPagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paperPages,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaperPagesTableAnnotationComposer(
            $db: $db,
            $table: $db.paperPages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PapersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PapersTable,
          Paper,
          $$PapersTableFilterComposer,
          $$PapersTableOrderingComposer,
          $$PapersTableAnnotationComposer,
          $$PapersTableCreateCompanionBuilder,
          $$PapersTableUpdateCompanionBuilder,
          (Paper, $$PapersTableReferences),
          Paper,
          PrefetchHooks Function({
            bool loanId,
            bool assetId,
            bool paperPagesRefs,
          })
        > {
  $$PapersTableTableManager(_$AppDatabase db, $PapersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PapersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PapersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PapersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<PaperKind> kind = const Value.absent(),
                Value<int?> loanId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => PapersCompanion(
                id: id,
                name: name,
                kind: kind,
                loanId: loanId,
                assetId: assetId,
                expiresOn: expiresOn,
                reminderDays: reminderDays,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required PaperKind kind,
                Value<int?> loanId = const Value.absent(),
                Value<int?> assetId = const Value.absent(),
                Value<DateTime?> expiresOn = const Value.absent(),
                Value<String> reminderDays = const Value.absent(),
                required String note,
              }) => PapersCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                loanId: loanId,
                assetId: assetId,
                expiresOn: expiresOn,
                reminderDays: reminderDays,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PapersTable, Paper>(table),
                  $$PapersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({loanId = false, assetId = false, paperPagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (paperPagesRefs) db.paperPages],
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
                        if (loanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.loanId,
                                    referencedTable: $$PapersTableReferences
                                        ._loanIdTable(db),
                                    referencedColumn: $$PapersTableReferences
                                        ._loanIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (assetId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.assetId,
                                    referencedTable: $$PapersTableReferences
                                        ._assetIdTable(db),
                                    referencedColumn: $$PapersTableReferences
                                        ._assetIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paperPagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Paper,
                          $PapersTable,
                          PaperPage,
                          $PaperPagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PapersTableReferences
                              ._paperPagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PapersTableReferences(
                                db,
                                table,
                                p0,
                              ).paperPagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'paper_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PapersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PapersTable,
      Paper,
      $$PapersTableFilterComposer,
      $$PapersTableOrderingComposer,
      $$PapersTableAnnotationComposer,
      $$PapersTableCreateCompanionBuilder,
      $$PapersTableUpdateCompanionBuilder,
      (Paper, $$PapersTableReferences),
      Paper,
      PrefetchHooks Function({bool loanId, bool assetId, bool paperPagesRefs})
    >;
typedef $$PaperPagesTableCreateCompanionBuilder =
    PaperPagesCompanion Function({
      Value<int> id,
      required int paperId,
      required bool pdf,
      required Uint8List bytes,
    });
typedef $$PaperPagesTableUpdateCompanionBuilder =
    PaperPagesCompanion Function({
      Value<int> id,
      Value<int> paperId,
      Value<bool> pdf,
      Value<Uint8List> bytes,
    });

final class $$PaperPagesTableReferences
    extends BaseReferences<_$AppDatabase, $PaperPagesTable, PaperPage> {
  $$PaperPagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PapersTable _paperIdTable(_$AppDatabase db) =>
      db.papers.createAlias('paper_pages__paper_id__papers__id');

  $$PapersTableProcessedTableManager get paperId {
    final $_column = $_itemColumn<int>('paper_id')!;

    final manager = $$PapersTableTableManager(
      $_db,
      $_db.papers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paperIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaperPagesTableFilterComposer
    extends Composer<_$AppDatabase, $PaperPagesTable> {
  $$PaperPagesTableFilterComposer({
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

  ColumnFilters<bool> get pdf => $composableBuilder(
    column: $table.pdf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  $$PapersTableFilterComposer get paperId {
    final $$PapersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableFilterComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PaperPagesTable> {
  $$PaperPagesTableOrderingComposer({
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

  ColumnOrderings<bool> get pdf => $composableBuilder(
    column: $table.pdf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PapersTableOrderingComposer get paperId {
    final $$PapersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableOrderingComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaperPagesTable> {
  $$PaperPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get pdf =>
      $composableBuilder(column: $table.pdf, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  $$PapersTableAnnotationComposer get paperId {
    final $$PapersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.papers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PapersTableAnnotationComposer(
            $db: $db,
            $table: $db.papers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaperPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaperPagesTable,
          PaperPage,
          $$PaperPagesTableFilterComposer,
          $$PaperPagesTableOrderingComposer,
          $$PaperPagesTableAnnotationComposer,
          $$PaperPagesTableCreateCompanionBuilder,
          $$PaperPagesTableUpdateCompanionBuilder,
          (PaperPage, $$PaperPagesTableReferences),
          PaperPage,
          PrefetchHooks Function({bool paperId})
        > {
  $$PaperPagesTableTableManager(_$AppDatabase db, $PaperPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaperPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaperPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaperPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> paperId = const Value.absent(),
                Value<bool> pdf = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
              }) => PaperPagesCompanion(
                id: id,
                paperId: paperId,
                pdf: pdf,
                bytes: bytes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int paperId,
                required bool pdf,
                required Uint8List bytes,
              }) => PaperPagesCompanion.insert(
                id: id,
                paperId: paperId,
                pdf: pdf,
                bytes: bytes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaperPagesTable, PaperPage>(table),
                  $$PaperPagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({paperId = false}) {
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
                    if (paperId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.paperId,
                                referencedTable: $$PaperPagesTableReferences
                                    ._paperIdTable(db),
                                referencedColumn: $$PaperPagesTableReferences
                                    ._paperIdTable(db)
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

typedef $$PaperPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaperPagesTable,
      PaperPage,
      $$PaperPagesTableFilterComposer,
      $$PaperPagesTableOrderingComposer,
      $$PaperPagesTableAnnotationComposer,
      $$PaperPagesTableCreateCompanionBuilder,
      $$PaperPagesTableUpdateCompanionBuilder,
      (PaperPage, $$PaperPagesTableReferences),
      PaperPage,
      PrefetchHooks Function({bool paperId})
    >;
typedef $$StatementsTableCreateCompanionBuilder =
    StatementsCompanion Function({
      Value<int> id,
      required String name,
      required DateTime importedOn,
    });
typedef $$StatementsTableUpdateCompanionBuilder =
    StatementsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime> importedOn,
    });

final class $$StatementsTableReferences
    extends BaseReferences<_$AppDatabase, $StatementsTable, Statement> {
  $$StatementsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StatementRowsTable, List<StatementRow>>
  _statementRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.statementRows,
    aliasName: 'statements__id__statement_rows__statement_id',
  );

  $$StatementRowsTableProcessedTableManager get statementRowsRefs {
    final manager = $$StatementRowsTableTableManager(
      $_db,
      $_db.statementRows,
    ).filter((f) => f.statementId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_statementRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StatementsTableFilterComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get importedOn =>
      $composableBuilder(
        column: $table.importedOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> statementRowsRefs(
    Expression<bool> Function($$StatementRowsTableFilterComposer f) f,
  ) {
    final $$StatementRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementRows,
      getReferencedColumn: (t) => t.statementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementRowsTableFilterComposer(
            $db: $db,
            $table: $db.statementRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableOrderingComposer({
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

  ColumnOrderings<int> get importedOn => $composableBuilder(
    column: $table.importedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StatementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatementsTable> {
  $$StatementsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<DateTime, int> get importedOn =>
      $composableBuilder(
        column: $table.importedOn,
        builder: (column) => column,
      );

  Expression<T> statementRowsRefs<T extends Object>(
    Expression<T> Function($$StatementRowsTableAnnotationComposer a) f,
  ) {
    final $$StatementRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.statementRows,
      getReferencedColumn: (t) => t.statementId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.statementRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StatementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatementsTable,
          Statement,
          $$StatementsTableFilterComposer,
          $$StatementsTableOrderingComposer,
          $$StatementsTableAnnotationComposer,
          $$StatementsTableCreateCompanionBuilder,
          $$StatementsTableUpdateCompanionBuilder,
          (Statement, $$StatementsTableReferences),
          Statement,
          PrefetchHooks Function({bool statementRowsRefs})
        > {
  $$StatementsTableTableManager(_$AppDatabase db, $StatementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> importedOn = const Value.absent(),
              }) => StatementsCompanion(
                id: id,
                name: name,
                importedOn: importedOn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime importedOn,
              }) => StatementsCompanion.insert(
                id: id,
                name: name,
                importedOn: importedOn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatementsTable, Statement>(table),
                  $$StatementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statementRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (statementRowsRefs) db.statementRows,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (statementRowsRefs)
                    await $_getPrefetchedDataByColumns<
                      Statement,
                      $StatementsTable,
                      StatementRow,
                      $StatementRowsTable
                    >(
                      currentTable: table,
                      referencedTable: $$StatementsTableReferences
                          ._statementRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$StatementsTableReferences(
                            db,
                            table,
                            p0,
                          ).statementRowsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'statement_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$StatementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatementsTable,
      Statement,
      $$StatementsTableFilterComposer,
      $$StatementsTableOrderingComposer,
      $$StatementsTableAnnotationComposer,
      $$StatementsTableCreateCompanionBuilder,
      $$StatementsTableUpdateCompanionBuilder,
      (Statement, $$StatementsTableReferences),
      Statement,
      PrefetchHooks Function({bool statementRowsRefs})
    >;
typedef $$StatementRowsTableCreateCompanionBuilder =
    StatementRowsCompanion Function({
      Value<int> id,
      required int statementId,
      required String print,
      required DateTime date,
      required int amount,
      required String narration,
      required StatementRowState state,
      Value<int?> entryId,
      Value<String> undo,
    });
typedef $$StatementRowsTableUpdateCompanionBuilder =
    StatementRowsCompanion Function({
      Value<int> id,
      Value<int> statementId,
      Value<String> print,
      Value<DateTime> date,
      Value<int> amount,
      Value<String> narration,
      Value<StatementRowState> state,
      Value<int?> entryId,
      Value<String> undo,
    });

final class $$StatementRowsTableReferences
    extends BaseReferences<_$AppDatabase, $StatementRowsTable, StatementRow> {
  $$StatementRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StatementsTable _statementIdTable(_$AppDatabase db) =>
      db.statements.createAlias('statement_rows__statement_id__statements__id');

  $$StatementsTableProcessedTableManager get statementId {
    final $_column = $_itemColumn<int>('statement_id')!;

    final manager = $$StatementsTableTableManager(
      $_db,
      $_db.statements,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_statementIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EntriesTable _entryIdTable(_$AppDatabase db) =>
      db.entries.createAlias('statement_rows__entry_id__entries__id');

  $$EntriesTableProcessedTableManager? get entryId {
    final $_column = $_itemColumn<int>('entry_id');
    if ($_column == null) return null;
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StatementRowsTableFilterComposer
    extends Composer<_$AppDatabase, $StatementRowsTable> {
  $$StatementRowsTableFilterComposer({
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

  ColumnFilters<String> get print => $composableBuilder(
    column: $table.print,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get narration => $composableBuilder(
    column: $table.narration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StatementRowState, StatementRowState, String>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get undo => $composableBuilder(
    column: $table.undo,
    builder: (column) => ColumnFilters(column),
  );

  $$StatementsTableFilterComposer get statementId {
    final $$StatementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableFilterComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableFilterComposer get entryId {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $StatementRowsTable> {
  $$StatementRowsTableOrderingComposer({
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

  ColumnOrderings<String> get print => $composableBuilder(
    column: $table.print,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get narration => $composableBuilder(
    column: $table.narration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get undo => $composableBuilder(
    column: $table.undo,
    builder: (column) => ColumnOrderings(column),
  );

  $$StatementsTableOrderingComposer get statementId {
    final $$StatementsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableOrderingComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableOrderingComposer get entryId {
    final $$EntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StatementRowsTable> {
  $$StatementRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get print =>
      $composableBuilder(column: $table.print, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get narration =>
      $composableBuilder(column: $table.narration, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StatementRowState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get undo =>
      $composableBuilder(column: $table.undo, builder: (column) => column);

  $$StatementsTableAnnotationComposer get statementId {
    final $$StatementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.statementId,
      referencedTable: $db.statements,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StatementsTableAnnotationComposer(
            $db: $db,
            $table: $db.statements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableAnnotationComposer get entryId {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StatementRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StatementRowsTable,
          StatementRow,
          $$StatementRowsTableFilterComposer,
          $$StatementRowsTableOrderingComposer,
          $$StatementRowsTableAnnotationComposer,
          $$StatementRowsTableCreateCompanionBuilder,
          $$StatementRowsTableUpdateCompanionBuilder,
          (StatementRow, $$StatementRowsTableReferences),
          StatementRow,
          PrefetchHooks Function({bool statementId, bool entryId})
        > {
  $$StatementRowsTableTableManager(_$AppDatabase db, $StatementRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StatementRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StatementRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StatementRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> statementId = const Value.absent(),
                Value<String> print = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> narration = const Value.absent(),
                Value<StatementRowState> state = const Value.absent(),
                Value<int?> entryId = const Value.absent(),
                Value<String> undo = const Value.absent(),
              }) => StatementRowsCompanion(
                id: id,
                statementId: statementId,
                print: print,
                date: date,
                amount: amount,
                narration: narration,
                state: state,
                entryId: entryId,
                undo: undo,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int statementId,
                required String print,
                required DateTime date,
                required int amount,
                required String narration,
                required StatementRowState state,
                Value<int?> entryId = const Value.absent(),
                Value<String> undo = const Value.absent(),
              }) => StatementRowsCompanion.insert(
                id: id,
                statementId: statementId,
                print: print,
                date: date,
                amount: amount,
                narration: narration,
                state: state,
                entryId: entryId,
                undo: undo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StatementRowsTable, StatementRow>(table),
                  $$StatementRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({statementId = false, entryId = false}) {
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
                    if (statementId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.statementId,
                                referencedTable: $$StatementRowsTableReferences
                                    ._statementIdTable(db),
                                referencedColumn: $$StatementRowsTableReferences
                                    ._statementIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (entryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.entryId,
                                referencedTable: $$StatementRowsTableReferences
                                    ._entryIdTable(db),
                                referencedColumn: $$StatementRowsTableReferences
                                    ._entryIdTable(db)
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

typedef $$StatementRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StatementRowsTable,
      StatementRow,
      $$StatementRowsTableFilterComposer,
      $$StatementRowsTableOrderingComposer,
      $$StatementRowsTableAnnotationComposer,
      $$StatementRowsTableCreateCompanionBuilder,
      $$StatementRowsTableUpdateCompanionBuilder,
      (StatementRow, $$StatementRowsTableReferences),
      StatementRow,
      PrefetchHooks Function({bool statementId, bool entryId})
    >;
typedef $$FamilyFilesTableCreateCompanionBuilder =
    FamilyFilesCompanion Function({
      required String source,
      required String person,
      required DateTime madeOn,
      required String data,
      Value<int> rowid,
    });
typedef $$FamilyFilesTableUpdateCompanionBuilder =
    FamilyFilesCompanion Function({
      Value<String> source,
      Value<String> person,
      Value<DateTime> madeOn,
      Value<String> data,
      Value<int> rowid,
    });

class $$FamilyFilesTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyFilesTable> {
  $$FamilyFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get madeOn =>
      $composableBuilder(
        column: $table.madeOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamilyFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyFilesTable> {
  $$FamilyFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeOn => $composableBuilder(
    column: $table.madeOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamilyFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyFilesTable> {
  $$FamilyFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get madeOn =>
      $composableBuilder(column: $table.madeOn, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);
}

class $$FamilyFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FamilyFilesTable,
          FamilyFile,
          $$FamilyFilesTableFilterComposer,
          $$FamilyFilesTableOrderingComposer,
          $$FamilyFilesTableAnnotationComposer,
          $$FamilyFilesTableCreateCompanionBuilder,
          $$FamilyFilesTableUpdateCompanionBuilder,
          (
            FamilyFile,
            BaseReferences<_$AppDatabase, $FamilyFilesTable, FamilyFile>,
          ),
          FamilyFile,
          PrefetchHooks Function()
        > {
  $$FamilyFilesTableTableManager(_$AppDatabase db, $FamilyFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> source = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<DateTime> madeOn = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilyFilesCompanion(
                source: source,
                person: person,
                madeOn: madeOn,
                data: data,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String source,
                required String person,
                required DateTime madeOn,
                required String data,
                Value<int> rowid = const Value.absent(),
              }) => FamilyFilesCompanion.insert(
                source: source,
                person: person,
                madeOn: madeOn,
                data: data,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilyFilesTable, FamilyFile>(table),
                  BaseReferences<_$AppDatabase, $FamilyFilesTable, FamilyFile>(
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

typedef $$FamilyFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FamilyFilesTable,
      FamilyFile,
      $$FamilyFilesTableFilterComposer,
      $$FamilyFilesTableOrderingComposer,
      $$FamilyFilesTableAnnotationComposer,
      $$FamilyFilesTableCreateCompanionBuilder,
      $$FamilyFilesTableUpdateCompanionBuilder,
      (
        FamilyFile,
        BaseReferences<_$AppDatabase, $FamilyFilesTable, FamilyFile>,
      ),
      FamilyFile,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LoansTableTableManager get loans =>
      $$LoansTableTableManager(_db, _db.loans);
  $$RepeatPrepaysTableTableManager get repeatPrepays =>
      $$RepeatPrepaysTableTableManager(_db, _db.repeatPrepays);
  $$LoanEventsTableTableManager get loanEvents =>
      $$LoanEventsTableTableManager(_db, _db.loanEvents);
  $$LoanPaymentsTableTableManager get loanPayments =>
      $$LoanPaymentsTableTableManager(_db, _db.loanPayments);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$CardPaymentsTableTableManager get cardPayments =>
      $$CardPaymentsTableTableManager(_db, _db.cardPayments);
  $$IousTableTableManager get ious => $$IousTableTableManager(_db, _db.ious);
  $$IouPaymentsTableTableManager get iouPayments =>
      $$IouPaymentsTableTableManager(_db, _db.iouPayments);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$RecurringsTableTableManager get recurrings =>
      $$RecurringsTableTableManager(_db, _db.recurrings);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$ExpectedIncomesTableTableManager get expectedIncomes =>
      $$ExpectedIncomesTableTableManager(_db, _db.expectedIncomes);
  $$ChatThreadsTableTableManager get chatThreads =>
      $$ChatThreadsTableTableManager(_db, _db.chatThreads);
  $$ChatLinesTableTableManager get chatLines =>
      $$ChatLinesTableTableManager(_db, _db.chatLines);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$GoalMovesTableTableManager get goalMoves =>
      $$GoalMovesTableTableManager(_db, _db.goalMoves);
  $$PapersTableTableManager get papers =>
      $$PapersTableTableManager(_db, _db.papers);
  $$PaperPagesTableTableManager get paperPages =>
      $$PaperPagesTableTableManager(_db, _db.paperPages);
  $$StatementsTableTableManager get statements =>
      $$StatementsTableTableManager(_db, _db.statements);
  $$StatementRowsTableTableManager get statementRows =>
      $$StatementRowsTableTableManager(_db, _db.statementRows);
  $$FamilyFilesTableTableManager get familyFiles =>
      $$FamilyFilesTableTableManager(_db, _db.familyFiles);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
