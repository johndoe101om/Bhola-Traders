// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $PartiesTableTable extends PartiesTable
    with TableInfo<$PartiesTableTable, PartiesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartiesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _partyTypeMeta =
      const VerificationMeta('partyType');
  @override
  late final GeneratedColumn<String> partyType = GeneratedColumn<String>(
      'party_type', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 15),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _villageMeta =
      const VerificationMeta('village');
  @override
  late final GeneratedColumn<String> village = GeneratedColumn<String>(
      'village', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        partyType,
        phone,
        village,
        notes,
        isActive,
        createdAt,
        updatedAt,
        syncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parties_table';
  @override
  VerificationContext validateIntegrity(Insertable<PartiesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('party_type')) {
      context.handle(_partyTypeMeta,
          partyType.isAcceptableOrUnknown(data['party_type']!, _partyTypeMeta));
    } else if (isInserting) {
      context.missing(_partyTypeMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('village')) {
      context.handle(_villageMeta,
          village.isAcceptableOrUnknown(data['village']!, _villageMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartiesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartiesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      partyType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}party_type'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      village: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}village']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $PartiesTableTable createAlias(String alias) {
    return $PartiesTableTable(attachedDatabase, alias);
  }
}

class PartiesTableData extends DataClass
    implements Insertable<PartiesTableData> {
  final String id;
  final String name;
  final String partyType;
  final String? phone;
  final String? village;
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  const PartiesTableData(
      {required this.id,
      required this.name,
      required this.partyType,
      this.phone,
      this.village,
      this.notes,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['party_type'] = Variable<String>(partyType);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || village != null) {
      map['village'] = Variable<String>(village);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  PartiesTableCompanion toCompanion(bool nullToAbsent) {
    return PartiesTableCompanion(
      id: Value(id),
      name: Value(name),
      partyType: Value(partyType),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      village: village == null && nullToAbsent
          ? const Value.absent()
          : Value(village),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory PartiesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartiesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      partyType: serializer.fromJson<String>(json['partyType']),
      phone: serializer.fromJson<String?>(json['phone']),
      village: serializer.fromJson<String?>(json['village']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'partyType': serializer.toJson<String>(partyType),
      'phone': serializer.toJson<String?>(phone),
      'village': serializer.toJson<String?>(village),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  PartiesTableData copyWith(
          {String? id,
          String? name,
          String? partyType,
          Value<String?> phone = const Value.absent(),
          Value<String?> village = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isActive,
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent()}) =>
      PartiesTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        partyType: partyType ?? this.partyType,
        phone: phone.present ? phone.value : this.phone,
        village: village.present ? village.value : this.village,
        notes: notes.present ? notes.value : this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  PartiesTableData copyWithCompanion(PartiesTableCompanion data) {
    return PartiesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      partyType: data.partyType.present ? data.partyType.value : this.partyType,
      phone: data.phone.present ? data.phone.value : this.phone,
      village: data.village.present ? data.village.value : this.village,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartiesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('partyType: $partyType, ')
          ..write('phone: $phone, ')
          ..write('village: $village, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, partyType, phone, village, notes,
      isActive, createdAt, updatedAt, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartiesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.partyType == this.partyType &&
          other.phone == this.phone &&
          other.village == this.village &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class PartiesTableCompanion extends UpdateCompanion<PartiesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> partyType;
  final Value<String?> phone;
  final Value<String?> village;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const PartiesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.partyType = const Value.absent(),
    this.phone = const Value.absent(),
    this.village = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartiesTableCompanion.insert({
    required String id,
    required String name,
    required String partyType,
    this.phone = const Value.absent(),
    this.village = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        partyType = Value(partyType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PartiesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? partyType,
    Expression<String>? phone,
    Expression<String>? village,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (partyType != null) 'party_type': partyType,
      if (phone != null) 'phone': phone,
      if (village != null) 'village': village,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartiesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? partyType,
      Value<String?>? phone,
      Value<String?>? village,
      Value<String?>? notes,
      Value<bool>? isActive,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<int>? rowid}) {
    return PartiesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      partyType: partyType ?? this.partyType,
      phone: phone ?? this.phone,
      village: village ?? this.village,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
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
    if (partyType.present) {
      map['party_type'] = Variable<String>(partyType.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (village.present) {
      map['village'] = Variable<String>(village.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartiesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('partyType: $partyType, ')
          ..write('phone: $phone, ')
          ..write('village: $village, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTableTable extends TransactionsTable
    with TableInfo<$TransactionsTableTable, TransactionsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _partyIdMeta =
      const VerificationMeta('partyId');
  @override
  late final GeneratedColumn<String> partyId = GeneratedColumn<String>(
      'party_id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES parties_table (id)'));
  static const VerificationMeta _txnTypeMeta =
      const VerificationMeta('txnType');
  @override
  late final GeneratedColumn<String> txnType = GeneratedColumn<String>(
      'txn_type', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _commodityMeta =
      const VerificationMeta('commodity');
  @override
  late final GeneratedColumn<String> commodity = GeneratedColumn<String>(
      'commodity', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _quantityKgMeta =
      const VerificationMeta('quantityKg');
  @override
  late final GeneratedColumn<double> quantityKg = GeneratedColumn<double>(
      'quantity_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _ratePerKgMeta =
      const VerificationMeta('ratePerKg');
  @override
  late final GeneratedColumn<double> ratePerKg = GeneratedColumn<double>(
      'rate_per_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _directionMeta =
      const VerificationMeta('direction');
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
      'direction', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 5),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _paymentModeMeta =
      const VerificationMeta('paymentMode');
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
      'payment_mode', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _voiceRawMeta =
      const VerificationMeta('voiceRaw');
  @override
  late final GeneratedColumn<String> voiceRaw = GeneratedColumn<String>(
      'voice_raw', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<String> entryDate = GeneratedColumn<String>(
      'entry_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        partyId,
        txnType,
        commodity,
        quantityKg,
        ratePerKg,
        amount,
        direction,
        paymentMode,
        notes,
        voiceRaw,
        entryDate,
        createdAt,
        updatedAt,
        syncedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransactionsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('party_id')) {
      context.handle(_partyIdMeta,
          partyId.isAcceptableOrUnknown(data['party_id']!, _partyIdMeta));
    } else if (isInserting) {
      context.missing(_partyIdMeta);
    }
    if (data.containsKey('txn_type')) {
      context.handle(_txnTypeMeta,
          txnType.isAcceptableOrUnknown(data['txn_type']!, _txnTypeMeta));
    } else if (isInserting) {
      context.missing(_txnTypeMeta);
    }
    if (data.containsKey('commodity')) {
      context.handle(_commodityMeta,
          commodity.isAcceptableOrUnknown(data['commodity']!, _commodityMeta));
    }
    if (data.containsKey('quantity_kg')) {
      context.handle(
          _quantityKgMeta,
          quantityKg.isAcceptableOrUnknown(
              data['quantity_kg']!, _quantityKgMeta));
    }
    if (data.containsKey('rate_per_kg')) {
      context.handle(
          _ratePerKgMeta,
          ratePerKg.isAcceptableOrUnknown(
              data['rate_per_kg']!, _ratePerKgMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(_directionMeta,
          direction.isAcceptableOrUnknown(data['direction']!, _directionMeta));
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
          _paymentModeMeta,
          paymentMode.isAcceptableOrUnknown(
              data['payment_mode']!, _paymentModeMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('voice_raw')) {
      context.handle(_voiceRawMeta,
          voiceRaw.isAcceptableOrUnknown(data['voice_raw']!, _voiceRawMeta));
    }
    if (data.containsKey('entry_date')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      partyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}party_id'])!,
      txnType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}txn_type'])!,
      commodity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}commodity']),
      quantityKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity_kg']),
      ratePerKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rate_per_kg']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      direction: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}direction'])!,
      paymentMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_mode'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      voiceRaw: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voice_raw']),
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $TransactionsTableTable createAlias(String alias) {
    return $TransactionsTableTable(attachedDatabase, alias);
  }
}

class TransactionsTableData extends DataClass
    implements Insertable<TransactionsTableData> {
  final String id;
  final String partyId;
  final String txnType;
  final String? commodity;
  final double? quantityKg;
  final double? ratePerKg;
  final double amount;
  final String direction;
  final String paymentMode;
  final String? notes;
  final String? voiceRaw;
  final String entryDate;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  final bool isDeleted;
  const TransactionsTableData(
      {required this.id,
      required this.partyId,
      required this.txnType,
      this.commodity,
      this.quantityKg,
      this.ratePerKg,
      required this.amount,
      required this.direction,
      required this.paymentMode,
      this.notes,
      this.voiceRaw,
      required this.entryDate,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['party_id'] = Variable<String>(partyId);
    map['txn_type'] = Variable<String>(txnType);
    if (!nullToAbsent || commodity != null) {
      map['commodity'] = Variable<String>(commodity);
    }
    if (!nullToAbsent || quantityKg != null) {
      map['quantity_kg'] = Variable<double>(quantityKg);
    }
    if (!nullToAbsent || ratePerKg != null) {
      map['rate_per_kg'] = Variable<double>(ratePerKg);
    }
    map['amount'] = Variable<double>(amount);
    map['direction'] = Variable<String>(direction);
    map['payment_mode'] = Variable<String>(paymentMode);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || voiceRaw != null) {
      map['voice_raw'] = Variable<String>(voiceRaw);
    }
    map['entry_date'] = Variable<String>(entryDate);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  TransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionsTableCompanion(
      id: Value(id),
      partyId: Value(partyId),
      txnType: Value(txnType),
      commodity: commodity == null && nullToAbsent
          ? const Value.absent()
          : Value(commodity),
      quantityKg: quantityKg == null && nullToAbsent
          ? const Value.absent()
          : Value(quantityKg),
      ratePerKg: ratePerKg == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePerKg),
      amount: Value(amount),
      direction: Value(direction),
      paymentMode: Value(paymentMode),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      voiceRaw: voiceRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceRaw),
      entryDate: Value(entryDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory TransactionsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionsTableData(
      id: serializer.fromJson<String>(json['id']),
      partyId: serializer.fromJson<String>(json['partyId']),
      txnType: serializer.fromJson<String>(json['txnType']),
      commodity: serializer.fromJson<String?>(json['commodity']),
      quantityKg: serializer.fromJson<double?>(json['quantityKg']),
      ratePerKg: serializer.fromJson<double?>(json['ratePerKg']),
      amount: serializer.fromJson<double>(json['amount']),
      direction: serializer.fromJson<String>(json['direction']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      notes: serializer.fromJson<String?>(json['notes']),
      voiceRaw: serializer.fromJson<String?>(json['voiceRaw']),
      entryDate: serializer.fromJson<String>(json['entryDate']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'partyId': serializer.toJson<String>(partyId),
      'txnType': serializer.toJson<String>(txnType),
      'commodity': serializer.toJson<String?>(commodity),
      'quantityKg': serializer.toJson<double?>(quantityKg),
      'ratePerKg': serializer.toJson<double?>(ratePerKg),
      'amount': serializer.toJson<double>(amount),
      'direction': serializer.toJson<String>(direction),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'notes': serializer.toJson<String?>(notes),
      'voiceRaw': serializer.toJson<String?>(voiceRaw),
      'entryDate': serializer.toJson<String>(entryDate),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  TransactionsTableData copyWith(
          {String? id,
          String? partyId,
          String? txnType,
          Value<String?> commodity = const Value.absent(),
          Value<double?> quantityKg = const Value.absent(),
          Value<double?> ratePerKg = const Value.absent(),
          double? amount,
          String? direction,
          String? paymentMode,
          Value<String?> notes = const Value.absent(),
          Value<String?> voiceRaw = const Value.absent(),
          String? entryDate,
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent(),
          bool? isDeleted}) =>
      TransactionsTableData(
        id: id ?? this.id,
        partyId: partyId ?? this.partyId,
        txnType: txnType ?? this.txnType,
        commodity: commodity.present ? commodity.value : this.commodity,
        quantityKg: quantityKg.present ? quantityKg.value : this.quantityKg,
        ratePerKg: ratePerKg.present ? ratePerKg.value : this.ratePerKg,
        amount: amount ?? this.amount,
        direction: direction ?? this.direction,
        paymentMode: paymentMode ?? this.paymentMode,
        notes: notes.present ? notes.value : this.notes,
        voiceRaw: voiceRaw.present ? voiceRaw.value : this.voiceRaw,
        entryDate: entryDate ?? this.entryDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  TransactionsTableData copyWithCompanion(TransactionsTableCompanion data) {
    return TransactionsTableData(
      id: data.id.present ? data.id.value : this.id,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      txnType: data.txnType.present ? data.txnType.value : this.txnType,
      commodity: data.commodity.present ? data.commodity.value : this.commodity,
      quantityKg:
          data.quantityKg.present ? data.quantityKg.value : this.quantityKg,
      ratePerKg: data.ratePerKg.present ? data.ratePerKg.value : this.ratePerKg,
      amount: data.amount.present ? data.amount.value : this.amount,
      direction: data.direction.present ? data.direction.value : this.direction,
      paymentMode:
          data.paymentMode.present ? data.paymentMode.value : this.paymentMode,
      notes: data.notes.present ? data.notes.value : this.notes,
      voiceRaw: data.voiceRaw.present ? data.voiceRaw.value : this.voiceRaw,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableData(')
          ..write('id: $id, ')
          ..write('partyId: $partyId, ')
          ..write('txnType: $txnType, ')
          ..write('commodity: $commodity, ')
          ..write('quantityKg: $quantityKg, ')
          ..write('ratePerKg: $ratePerKg, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('notes: $notes, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('entryDate: $entryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      partyId,
      txnType,
      commodity,
      quantityKg,
      ratePerKg,
      amount,
      direction,
      paymentMode,
      notes,
      voiceRaw,
      entryDate,
      createdAt,
      updatedAt,
      syncedAt,
      isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionsTableData &&
          other.id == this.id &&
          other.partyId == this.partyId &&
          other.txnType == this.txnType &&
          other.commodity == this.commodity &&
          other.quantityKg == this.quantityKg &&
          other.ratePerKg == this.ratePerKg &&
          other.amount == this.amount &&
          other.direction == this.direction &&
          other.paymentMode == this.paymentMode &&
          other.notes == this.notes &&
          other.voiceRaw == this.voiceRaw &&
          other.entryDate == this.entryDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt &&
          other.isDeleted == this.isDeleted);
}

class TransactionsTableCompanion
    extends UpdateCompanion<TransactionsTableData> {
  final Value<String> id;
  final Value<String> partyId;
  final Value<String> txnType;
  final Value<String?> commodity;
  final Value<double?> quantityKg;
  final Value<double?> ratePerKg;
  final Value<double> amount;
  final Value<String> direction;
  final Value<String> paymentMode;
  final Value<String?> notes;
  final Value<String?> voiceRaw;
  final Value<String> entryDate;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const TransactionsTableCompanion({
    this.id = const Value.absent(),
    this.partyId = const Value.absent(),
    this.txnType = const Value.absent(),
    this.commodity = const Value.absent(),
    this.quantityKg = const Value.absent(),
    this.ratePerKg = const Value.absent(),
    this.amount = const Value.absent(),
    this.direction = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.notes = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsTableCompanion.insert({
    required String id,
    required String partyId,
    required String txnType,
    this.commodity = const Value.absent(),
    this.quantityKg = const Value.absent(),
    this.ratePerKg = const Value.absent(),
    required double amount,
    required String direction,
    this.paymentMode = const Value.absent(),
    this.notes = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    required String entryDate,
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        partyId = Value(partyId),
        txnType = Value(txnType),
        amount = Value(amount),
        direction = Value(direction),
        entryDate = Value(entryDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TransactionsTableData> custom({
    Expression<String>? id,
    Expression<String>? partyId,
    Expression<String>? txnType,
    Expression<String>? commodity,
    Expression<double>? quantityKg,
    Expression<double>? ratePerKg,
    Expression<double>? amount,
    Expression<String>? direction,
    Expression<String>? paymentMode,
    Expression<String>? notes,
    Expression<String>? voiceRaw,
    Expression<String>? entryDate,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partyId != null) 'party_id': partyId,
      if (txnType != null) 'txn_type': txnType,
      if (commodity != null) 'commodity': commodity,
      if (quantityKg != null) 'quantity_kg': quantityKg,
      if (ratePerKg != null) 'rate_per_kg': ratePerKg,
      if (amount != null) 'amount': amount,
      if (direction != null) 'direction': direction,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (notes != null) 'notes': notes,
      if (voiceRaw != null) 'voice_raw': voiceRaw,
      if (entryDate != null) 'entry_date': entryDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? partyId,
      Value<String>? txnType,
      Value<String?>? commodity,
      Value<double?>? quantityKg,
      Value<double?>? ratePerKg,
      Value<double>? amount,
      Value<String>? direction,
      Value<String>? paymentMode,
      Value<String?>? notes,
      Value<String?>? voiceRaw,
      Value<String>? entryDate,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return TransactionsTableCompanion(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      txnType: txnType ?? this.txnType,
      commodity: commodity ?? this.commodity,
      quantityKg: quantityKg ?? this.quantityKg,
      ratePerKg: ratePerKg ?? this.ratePerKg,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      paymentMode: paymentMode ?? this.paymentMode,
      notes: notes ?? this.notes,
      voiceRaw: voiceRaw ?? this.voiceRaw,
      entryDate: entryDate ?? this.entryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (partyId.present) {
      map['party_id'] = Variable<String>(partyId.value);
    }
    if (txnType.present) {
      map['txn_type'] = Variable<String>(txnType.value);
    }
    if (commodity.present) {
      map['commodity'] = Variable<String>(commodity.value);
    }
    if (quantityKg.present) {
      map['quantity_kg'] = Variable<double>(quantityKg.value);
    }
    if (ratePerKg.present) {
      map['rate_per_kg'] = Variable<double>(ratePerKg.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (voiceRaw.present) {
      map['voice_raw'] = Variable<String>(voiceRaw.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<String>(entryDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsTableCompanion(')
          ..write('id: $id, ')
          ..write('partyId: $partyId, ')
          ..write('txnType: $txnType, ')
          ..write('commodity: $commodity, ')
          ..write('quantityKg: $quantityKg, ')
          ..write('ratePerKg: $ratePerKg, ')
          ..write('amount: $amount, ')
          ..write('direction: $direction, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('notes: $notes, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('entryDate: $entryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BagMovementsTableTable extends BagMovementsTable
    with TableInfo<$BagMovementsTableTable, BagMovementsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BagMovementsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _partyIdMeta =
      const VerificationMeta('partyId');
  @override
  late final GeneratedColumn<String> partyId = GeneratedColumn<String>(
      'party_id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES parties_table (id)'));
  static const VerificationMeta _movementMeta =
      const VerificationMeta('movement');
  @override
  late final GeneratedColumn<String> movement = GeneratedColumn<String>(
      'movement', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
      'quantity', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _linkedTxnIdMeta =
      const VerificationMeta('linkedTxnId');
  @override
  late final GeneratedColumn<String> linkedTxnId = GeneratedColumn<String>(
      'linked_txn_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<String> entryDate = GeneratedColumn<String>(
      'entry_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        partyId,
        movement,
        quantity,
        linkedTxnId,
        notes,
        entryDate,
        createdAt,
        updatedAt,
        syncedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bag_movements_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<BagMovementsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('party_id')) {
      context.handle(_partyIdMeta,
          partyId.isAcceptableOrUnknown(data['party_id']!, _partyIdMeta));
    } else if (isInserting) {
      context.missing(_partyIdMeta);
    }
    if (data.containsKey('movement')) {
      context.handle(_movementMeta,
          movement.isAcceptableOrUnknown(data['movement']!, _movementMeta));
    } else if (isInserting) {
      context.missing(_movementMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('linked_txn_id')) {
      context.handle(
          _linkedTxnIdMeta,
          linkedTxnId.isAcceptableOrUnknown(
              data['linked_txn_id']!, _linkedTxnIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('entry_date')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BagMovementsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BagMovementsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      partyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}party_id'])!,
      movement: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}movement'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      linkedTxnId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_txn_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_date'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $BagMovementsTableTable createAlias(String alias) {
    return $BagMovementsTableTable(attachedDatabase, alias);
  }
}

class BagMovementsTableData extends DataClass
    implements Insertable<BagMovementsTableData> {
  final String id;
  final String partyId;
  final String movement;
  final int quantity;
  final String? linkedTxnId;
  final String? notes;
  final String entryDate;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  final bool isDeleted;
  const BagMovementsTableData(
      {required this.id,
      required this.partyId,
      required this.movement,
      required this.quantity,
      this.linkedTxnId,
      this.notes,
      required this.entryDate,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['party_id'] = Variable<String>(partyId);
    map['movement'] = Variable<String>(movement);
    map['quantity'] = Variable<int>(quantity);
    if (!nullToAbsent || linkedTxnId != null) {
      map['linked_txn_id'] = Variable<String>(linkedTxnId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['entry_date'] = Variable<String>(entryDate);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  BagMovementsTableCompanion toCompanion(bool nullToAbsent) {
    return BagMovementsTableCompanion(
      id: Value(id),
      partyId: Value(partyId),
      movement: Value(movement),
      quantity: Value(quantity),
      linkedTxnId: linkedTxnId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedTxnId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      entryDate: Value(entryDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory BagMovementsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BagMovementsTableData(
      id: serializer.fromJson<String>(json['id']),
      partyId: serializer.fromJson<String>(json['partyId']),
      movement: serializer.fromJson<String>(json['movement']),
      quantity: serializer.fromJson<int>(json['quantity']),
      linkedTxnId: serializer.fromJson<String?>(json['linkedTxnId']),
      notes: serializer.fromJson<String?>(json['notes']),
      entryDate: serializer.fromJson<String>(json['entryDate']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'partyId': serializer.toJson<String>(partyId),
      'movement': serializer.toJson<String>(movement),
      'quantity': serializer.toJson<int>(quantity),
      'linkedTxnId': serializer.toJson<String?>(linkedTxnId),
      'notes': serializer.toJson<String?>(notes),
      'entryDate': serializer.toJson<String>(entryDate),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  BagMovementsTableData copyWith(
          {String? id,
          String? partyId,
          String? movement,
          int? quantity,
          Value<String?> linkedTxnId = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? entryDate,
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent(),
          bool? isDeleted}) =>
      BagMovementsTableData(
        id: id ?? this.id,
        partyId: partyId ?? this.partyId,
        movement: movement ?? this.movement,
        quantity: quantity ?? this.quantity,
        linkedTxnId: linkedTxnId.present ? linkedTxnId.value : this.linkedTxnId,
        notes: notes.present ? notes.value : this.notes,
        entryDate: entryDate ?? this.entryDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  BagMovementsTableData copyWithCompanion(BagMovementsTableCompanion data) {
    return BagMovementsTableData(
      id: data.id.present ? data.id.value : this.id,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      movement: data.movement.present ? data.movement.value : this.movement,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      linkedTxnId:
          data.linkedTxnId.present ? data.linkedTxnId.value : this.linkedTxnId,
      notes: data.notes.present ? data.notes.value : this.notes,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BagMovementsTableData(')
          ..write('id: $id, ')
          ..write('partyId: $partyId, ')
          ..write('movement: $movement, ')
          ..write('quantity: $quantity, ')
          ..write('linkedTxnId: $linkedTxnId, ')
          ..write('notes: $notes, ')
          ..write('entryDate: $entryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, partyId, movement, quantity, linkedTxnId,
      notes, entryDate, createdAt, updatedAt, syncedAt, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BagMovementsTableData &&
          other.id == this.id &&
          other.partyId == this.partyId &&
          other.movement == this.movement &&
          other.quantity == this.quantity &&
          other.linkedTxnId == this.linkedTxnId &&
          other.notes == this.notes &&
          other.entryDate == this.entryDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt &&
          other.isDeleted == this.isDeleted);
}

class BagMovementsTableCompanion
    extends UpdateCompanion<BagMovementsTableData> {
  final Value<String> id;
  final Value<String> partyId;
  final Value<String> movement;
  final Value<int> quantity;
  final Value<String?> linkedTxnId;
  final Value<String?> notes;
  final Value<String> entryDate;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const BagMovementsTableCompanion({
    this.id = const Value.absent(),
    this.partyId = const Value.absent(),
    this.movement = const Value.absent(),
    this.quantity = const Value.absent(),
    this.linkedTxnId = const Value.absent(),
    this.notes = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BagMovementsTableCompanion.insert({
    required String id,
    required String partyId,
    required String movement,
    required int quantity,
    this.linkedTxnId = const Value.absent(),
    this.notes = const Value.absent(),
    required String entryDate,
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        partyId = Value(partyId),
        movement = Value(movement),
        quantity = Value(quantity),
        entryDate = Value(entryDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BagMovementsTableData> custom({
    Expression<String>? id,
    Expression<String>? partyId,
    Expression<String>? movement,
    Expression<int>? quantity,
    Expression<String>? linkedTxnId,
    Expression<String>? notes,
    Expression<String>? entryDate,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partyId != null) 'party_id': partyId,
      if (movement != null) 'movement': movement,
      if (quantity != null) 'quantity': quantity,
      if (linkedTxnId != null) 'linked_txn_id': linkedTxnId,
      if (notes != null) 'notes': notes,
      if (entryDate != null) 'entry_date': entryDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BagMovementsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? partyId,
      Value<String>? movement,
      Value<int>? quantity,
      Value<String?>? linkedTxnId,
      Value<String?>? notes,
      Value<String>? entryDate,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return BagMovementsTableCompanion(
      id: id ?? this.id,
      partyId: partyId ?? this.partyId,
      movement: movement ?? this.movement,
      quantity: quantity ?? this.quantity,
      linkedTxnId: linkedTxnId ?? this.linkedTxnId,
      notes: notes ?? this.notes,
      entryDate: entryDate ?? this.entryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (partyId.present) {
      map['party_id'] = Variable<String>(partyId.value);
    }
    if (movement.present) {
      map['movement'] = Variable<String>(movement.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (linkedTxnId.present) {
      map['linked_txn_id'] = Variable<String>(linkedTxnId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<String>(entryDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BagMovementsTableCompanion(')
          ..write('id: $id, ')
          ..write('partyId: $partyId, ')
          ..write('movement: $movement, ')
          ..write('quantity: $quantity, ')
          ..write('linkedTxnId: $linkedTxnId, ')
          ..write('notes: $notes, ')
          ..write('entryDate: $entryDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted, ')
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
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 30),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
      'entity_id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, entityType, entityId, operation, payload, retryCount, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue_table';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SyncQueueTableTable createAlias(String alias) {
    return $SyncQueueTableTable(attachedDatabase, alias);
  }
}

class SyncQueueTableData extends DataClass
    implements Insertable<SyncQueueTableData> {
  final int id;
  final String entityType;
  final String entityId;
  final String operation;
  final String payload;
  final int retryCount;
  final String createdAt;
  const SyncQueueTableData(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.operation,
      required this.payload,
      required this.retryCount,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['retry_count'] = Variable<int>(retryCount);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  SyncQueueTableCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueTableCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      operation: Value(operation),
      payload: Value(payload),
      retryCount: Value(retryCount),
      createdAt: Value(createdAt),
    );
  }

  factory SyncQueueTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueTableData(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'retryCount': serializer.toJson<int>(retryCount),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  SyncQueueTableData copyWith(
          {int? id,
          String? entityType,
          String? entityId,
          String? operation,
          String? payload,
          int? retryCount,
          String? createdAt}) =>
      SyncQueueTableData(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payload: payload ?? this.payload,
        retryCount: retryCount ?? this.retryCount,
        createdAt: createdAt ?? this.createdAt,
      );
  SyncQueueTableData copyWithCompanion(SyncQueueTableCompanion data) {
    return SyncQueueTableData(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, entityType, entityId, operation, payload, retryCount, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueTableData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.retryCount == this.retryCount &&
          other.createdAt == this.createdAt);
}

class SyncQueueTableCompanion extends UpdateCompanion<SyncQueueTableData> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> operation;
  final Value<String> payload;
  final Value<int> retryCount;
  final Value<String> createdAt;
  const SyncQueueTableCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  SyncQueueTableCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
    this.retryCount = const Value.absent(),
    required String createdAt,
  })  : entityType = Value(entityType),
        entityId = Value(entityId),
        operation = Value(operation),
        payload = Value(payload),
        createdAt = Value(createdAt);
  static Insertable<SyncQueueTableData> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<int>? retryCount,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (retryCount != null) 'retry_count': retryCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  SyncQueueTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? entityType,
      Value<String>? entityId,
      Value<String>? operation,
      Value<String>? payload,
      Value<int>? retryCount,
      Value<String>? createdAt}) {
    return SyncQueueTableCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueTableCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('retryCount: $retryCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $EmployeesTableTable extends EmployeesTable
    with TableInfo<$EmployeesTableTable, EmployeesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmployeesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 15),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _dailyWageRateMeta =
      const VerificationMeta('dailyWageRate');
  @override
  late final GeneratedColumn<double> dailyWageRate = GeneratedColumn<double>(
      'daily_wage_rate', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _aadhaarNumberMeta =
      const VerificationMeta('aadhaarNumber');
  @override
  late final GeneratedColumn<String> aadhaarNumber = GeneratedColumn<String>(
      'aadhaar_number', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 12),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _joiningDateMeta =
      const VerificationMeta('joiningDate');
  @override
  late final GeneratedColumn<String> joiningDate = GeneratedColumn<String>(
      'joining_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _employeeTypeMeta =
      const VerificationMeta('employeeType');
  @override
  late final GeneratedColumn<String> employeeType = GeneratedColumn<String>(
      'employee_type', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 30),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('labour'));
  static const VerificationMeta _teamGroupMeta =
      const VerificationMeta('teamGroup');
  @override
  late final GeneratedColumn<String> teamGroup = GeneratedColumn<String>(
      'team_group', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _leftDateMeta =
      const VerificationMeta('leftDate');
  @override
  late final GeneratedColumn<String> leftDate = GeneratedColumn<String>(
      'left_date', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _leaveReasonMeta =
      const VerificationMeta('leaveReason');
  @override
  late final GeneratedColumn<String> leaveReason = GeneratedColumn<String>(
      'leave_reason', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _emergencyContactMeta =
      const VerificationMeta('emergencyContact');
  @override
  late final GeneratedColumn<String> emergencyContact = GeneratedColumn<String>(
      'emergency_contact', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 15),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        phone,
        email,
        dailyWageRate,
        aadhaarNumber,
        address,
        joiningDate,
        employeeType,
        teamGroup,
        isActive,
        leftDate,
        leaveReason,
        isDeleted,
        emergencyContact,
        notes,
        createdAt,
        updatedAt,
        syncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'employees_table';
  @override
  VerificationContext validateIntegrity(Insertable<EmployeesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('daily_wage_rate')) {
      context.handle(
          _dailyWageRateMeta,
          dailyWageRate.isAcceptableOrUnknown(
              data['daily_wage_rate']!, _dailyWageRateMeta));
    }
    if (data.containsKey('aadhaar_number')) {
      context.handle(
          _aadhaarNumberMeta,
          aadhaarNumber.isAcceptableOrUnknown(
              data['aadhaar_number']!, _aadhaarNumberMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('joining_date')) {
      context.handle(
          _joiningDateMeta,
          joiningDate.isAcceptableOrUnknown(
              data['joining_date']!, _joiningDateMeta));
    } else if (isInserting) {
      context.missing(_joiningDateMeta);
    }
    if (data.containsKey('employee_type')) {
      context.handle(
          _employeeTypeMeta,
          employeeType.isAcceptableOrUnknown(
              data['employee_type']!, _employeeTypeMeta));
    }
    if (data.containsKey('team_group')) {
      context.handle(_teamGroupMeta,
          teamGroup.isAcceptableOrUnknown(data['team_group']!, _teamGroupMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('left_date')) {
      context.handle(_leftDateMeta,
          leftDate.isAcceptableOrUnknown(data['left_date']!, _leftDateMeta));
    }
    if (data.containsKey('leave_reason')) {
      context.handle(
          _leaveReasonMeta,
          leaveReason.isAcceptableOrUnknown(
              data['leave_reason']!, _leaveReasonMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('emergency_contact')) {
      context.handle(
          _emergencyContactMeta,
          emergencyContact.isAcceptableOrUnknown(
              data['emergency_contact']!, _emergencyContactMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmployeesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmployeesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      dailyWageRate: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}daily_wage_rate'])!,
      aadhaarNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aadhaar_number']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      joiningDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}joining_date'])!,
      employeeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_type'])!,
      teamGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}team_group']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      leftDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}left_date']),
      leaveReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}leave_reason']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      emergencyContact: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}emergency_contact']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $EmployeesTableTable createAlias(String alias) {
    return $EmployeesTableTable(attachedDatabase, alias);
  }
}

class EmployeesTableData extends DataClass
    implements Insertable<EmployeesTableData> {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final double dailyWageRate;
  final String? aadhaarNumber;
  final String? address;
  final String joiningDate;
  final String employeeType;
  final String? teamGroup;
  final bool isActive;
  final String? leftDate;
  final String? leaveReason;
  final bool isDeleted;
  final String? emergencyContact;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  const EmployeesTableData(
      {required this.id,
      required this.name,
      this.phone,
      this.email,
      required this.dailyWageRate,
      this.aadhaarNumber,
      this.address,
      required this.joiningDate,
      required this.employeeType,
      this.teamGroup,
      required this.isActive,
      this.leftDate,
      this.leaveReason,
      required this.isDeleted,
      this.emergencyContact,
      this.notes,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['daily_wage_rate'] = Variable<double>(dailyWageRate);
    if (!nullToAbsent || aadhaarNumber != null) {
      map['aadhaar_number'] = Variable<String>(aadhaarNumber);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['joining_date'] = Variable<String>(joiningDate);
    map['employee_type'] = Variable<String>(employeeType);
    if (!nullToAbsent || teamGroup != null) {
      map['team_group'] = Variable<String>(teamGroup);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || leftDate != null) {
      map['left_date'] = Variable<String>(leftDate);
    }
    if (!nullToAbsent || leaveReason != null) {
      map['leave_reason'] = Variable<String>(leaveReason);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || emergencyContact != null) {
      map['emergency_contact'] = Variable<String>(emergencyContact);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  EmployeesTableCompanion toCompanion(bool nullToAbsent) {
    return EmployeesTableCompanion(
      id: Value(id),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      dailyWageRate: Value(dailyWageRate),
      aadhaarNumber: aadhaarNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(aadhaarNumber),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      joiningDate: Value(joiningDate),
      employeeType: Value(employeeType),
      teamGroup: teamGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(teamGroup),
      isActive: Value(isActive),
      leftDate: leftDate == null && nullToAbsent
          ? const Value.absent()
          : Value(leftDate),
      leaveReason: leaveReason == null && nullToAbsent
          ? const Value.absent()
          : Value(leaveReason),
      isDeleted: Value(isDeleted),
      emergencyContact: emergencyContact == null && nullToAbsent
          ? const Value.absent()
          : Value(emergencyContact),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory EmployeesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmployeesTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      dailyWageRate: serializer.fromJson<double>(json['dailyWageRate']),
      aadhaarNumber: serializer.fromJson<String?>(json['aadhaarNumber']),
      address: serializer.fromJson<String?>(json['address']),
      joiningDate: serializer.fromJson<String>(json['joiningDate']),
      employeeType: serializer.fromJson<String>(json['employeeType']),
      teamGroup: serializer.fromJson<String?>(json['teamGroup']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      leftDate: serializer.fromJson<String?>(json['leftDate']),
      leaveReason: serializer.fromJson<String?>(json['leaveReason']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      emergencyContact: serializer.fromJson<String?>(json['emergencyContact']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'dailyWageRate': serializer.toJson<double>(dailyWageRate),
      'aadhaarNumber': serializer.toJson<String?>(aadhaarNumber),
      'address': serializer.toJson<String?>(address),
      'joiningDate': serializer.toJson<String>(joiningDate),
      'employeeType': serializer.toJson<String>(employeeType),
      'teamGroup': serializer.toJson<String?>(teamGroup),
      'isActive': serializer.toJson<bool>(isActive),
      'leftDate': serializer.toJson<String?>(leftDate),
      'leaveReason': serializer.toJson<String?>(leaveReason),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'emergencyContact': serializer.toJson<String?>(emergencyContact),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  EmployeesTableData copyWith(
          {String? id,
          String? name,
          Value<String?> phone = const Value.absent(),
          Value<String?> email = const Value.absent(),
          double? dailyWageRate,
          Value<String?> aadhaarNumber = const Value.absent(),
          Value<String?> address = const Value.absent(),
          String? joiningDate,
          String? employeeType,
          Value<String?> teamGroup = const Value.absent(),
          bool? isActive,
          Value<String?> leftDate = const Value.absent(),
          Value<String?> leaveReason = const Value.absent(),
          bool? isDeleted,
          Value<String?> emergencyContact = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent()}) =>
      EmployeesTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        email: email.present ? email.value : this.email,
        dailyWageRate: dailyWageRate ?? this.dailyWageRate,
        aadhaarNumber:
            aadhaarNumber.present ? aadhaarNumber.value : this.aadhaarNumber,
        address: address.present ? address.value : this.address,
        joiningDate: joiningDate ?? this.joiningDate,
        employeeType: employeeType ?? this.employeeType,
        teamGroup: teamGroup.present ? teamGroup.value : this.teamGroup,
        isActive: isActive ?? this.isActive,
        leftDate: leftDate.present ? leftDate.value : this.leftDate,
        leaveReason: leaveReason.present ? leaveReason.value : this.leaveReason,
        isDeleted: isDeleted ?? this.isDeleted,
        emergencyContact: emergencyContact.present
            ? emergencyContact.value
            : this.emergencyContact,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  EmployeesTableData copyWithCompanion(EmployeesTableCompanion data) {
    return EmployeesTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      dailyWageRate: data.dailyWageRate.present
          ? data.dailyWageRate.value
          : this.dailyWageRate,
      aadhaarNumber: data.aadhaarNumber.present
          ? data.aadhaarNumber.value
          : this.aadhaarNumber,
      address: data.address.present ? data.address.value : this.address,
      joiningDate:
          data.joiningDate.present ? data.joiningDate.value : this.joiningDate,
      employeeType: data.employeeType.present
          ? data.employeeType.value
          : this.employeeType,
      teamGroup: data.teamGroup.present ? data.teamGroup.value : this.teamGroup,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      leftDate: data.leftDate.present ? data.leftDate.value : this.leftDate,
      leaveReason:
          data.leaveReason.present ? data.leaveReason.value : this.leaveReason,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      emergencyContact: data.emergencyContact.present
          ? data.emergencyContact.value
          : this.emergencyContact,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmployeesTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('dailyWageRate: $dailyWageRate, ')
          ..write('aadhaarNumber: $aadhaarNumber, ')
          ..write('address: $address, ')
          ..write('joiningDate: $joiningDate, ')
          ..write('employeeType: $employeeType, ')
          ..write('teamGroup: $teamGroup, ')
          ..write('isActive: $isActive, ')
          ..write('leftDate: $leftDate, ')
          ..write('leaveReason: $leaveReason, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('emergencyContact: $emergencyContact, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      phone,
      email,
      dailyWageRate,
      aadhaarNumber,
      address,
      joiningDate,
      employeeType,
      teamGroup,
      isActive,
      leftDate,
      leaveReason,
      isDeleted,
      emergencyContact,
      notes,
      createdAt,
      updatedAt,
      syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeesTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.dailyWageRate == this.dailyWageRate &&
          other.aadhaarNumber == this.aadhaarNumber &&
          other.address == this.address &&
          other.joiningDate == this.joiningDate &&
          other.employeeType == this.employeeType &&
          other.teamGroup == this.teamGroup &&
          other.isActive == this.isActive &&
          other.leftDate == this.leftDate &&
          other.leaveReason == this.leaveReason &&
          other.isDeleted == this.isDeleted &&
          other.emergencyContact == this.emergencyContact &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class EmployeesTableCompanion extends UpdateCompanion<EmployeesTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<double> dailyWageRate;
  final Value<String?> aadhaarNumber;
  final Value<String?> address;
  final Value<String> joiningDate;
  final Value<String> employeeType;
  final Value<String?> teamGroup;
  final Value<bool> isActive;
  final Value<String?> leftDate;
  final Value<String?> leaveReason;
  final Value<bool> isDeleted;
  final Value<String?> emergencyContact;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const EmployeesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.dailyWageRate = const Value.absent(),
    this.aadhaarNumber = const Value.absent(),
    this.address = const Value.absent(),
    this.joiningDate = const Value.absent(),
    this.employeeType = const Value.absent(),
    this.teamGroup = const Value.absent(),
    this.isActive = const Value.absent(),
    this.leftDate = const Value.absent(),
    this.leaveReason = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.emergencyContact = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmployeesTableCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.dailyWageRate = const Value.absent(),
    this.aadhaarNumber = const Value.absent(),
    this.address = const Value.absent(),
    required String joiningDate,
    this.employeeType = const Value.absent(),
    this.teamGroup = const Value.absent(),
    this.isActive = const Value.absent(),
    this.leftDate = const Value.absent(),
    this.leaveReason = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.emergencyContact = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        joiningDate = Value(joiningDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<EmployeesTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<double>? dailyWageRate,
    Expression<String>? aadhaarNumber,
    Expression<String>? address,
    Expression<String>? joiningDate,
    Expression<String>? employeeType,
    Expression<String>? teamGroup,
    Expression<bool>? isActive,
    Expression<String>? leftDate,
    Expression<String>? leaveReason,
    Expression<bool>? isDeleted,
    Expression<String>? emergencyContact,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (dailyWageRate != null) 'daily_wage_rate': dailyWageRate,
      if (aadhaarNumber != null) 'aadhaar_number': aadhaarNumber,
      if (address != null) 'address': address,
      if (joiningDate != null) 'joining_date': joiningDate,
      if (employeeType != null) 'employee_type': employeeType,
      if (teamGroup != null) 'team_group': teamGroup,
      if (isActive != null) 'is_active': isActive,
      if (leftDate != null) 'left_date': leftDate,
      if (leaveReason != null) 'leave_reason': leaveReason,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (emergencyContact != null) 'emergency_contact': emergencyContact,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmployeesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? phone,
      Value<String?>? email,
      Value<double>? dailyWageRate,
      Value<String?>? aadhaarNumber,
      Value<String?>? address,
      Value<String>? joiningDate,
      Value<String>? employeeType,
      Value<String?>? teamGroup,
      Value<bool>? isActive,
      Value<String?>? leftDate,
      Value<String?>? leaveReason,
      Value<bool>? isDeleted,
      Value<String?>? emergencyContact,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<int>? rowid}) {
    return EmployeesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      dailyWageRate: dailyWageRate ?? this.dailyWageRate,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      address: address ?? this.address,
      joiningDate: joiningDate ?? this.joiningDate,
      employeeType: employeeType ?? this.employeeType,
      teamGroup: teamGroup ?? this.teamGroup,
      isActive: isActive ?? this.isActive,
      leftDate: leftDate ?? this.leftDate,
      leaveReason: leaveReason ?? this.leaveReason,
      isDeleted: isDeleted ?? this.isDeleted,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (dailyWageRate.present) {
      map['daily_wage_rate'] = Variable<double>(dailyWageRate.value);
    }
    if (aadhaarNumber.present) {
      map['aadhaar_number'] = Variable<String>(aadhaarNumber.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (joiningDate.present) {
      map['joining_date'] = Variable<String>(joiningDate.value);
    }
    if (employeeType.present) {
      map['employee_type'] = Variable<String>(employeeType.value);
    }
    if (teamGroup.present) {
      map['team_group'] = Variable<String>(teamGroup.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (leftDate.present) {
      map['left_date'] = Variable<String>(leftDate.value);
    }
    if (leaveReason.present) {
      map['leave_reason'] = Variable<String>(leaveReason.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (emergencyContact.present) {
      map['emergency_contact'] = Variable<String>(emergencyContact.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmployeesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('dailyWageRate: $dailyWageRate, ')
          ..write('aadhaarNumber: $aadhaarNumber, ')
          ..write('address: $address, ')
          ..write('joiningDate: $joiningDate, ')
          ..write('employeeType: $employeeType, ')
          ..write('teamGroup: $teamGroup, ')
          ..write('isActive: $isActive, ')
          ..write('leftDate: $leftDate, ')
          ..write('leaveReason: $leaveReason, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('emergencyContact: $emergencyContact, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttendancesTableTable extends AttendancesTable
    with TableInfo<$AttendancesTableTable, AttendancesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendancesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _employeeIdMeta =
      const VerificationMeta('employeeId');
  @override
  late final GeneratedColumn<String> employeeId = GeneratedColumn<String>(
      'employee_id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES employees_table (id)'));
  static const VerificationMeta _attendanceDateMeta =
      const VerificationMeta('attendanceDate');
  @override
  late final GeneratedColumn<String> attendanceDate = GeneratedColumn<String>(
      'attendance_date', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _checkInTimeMeta =
      const VerificationMeta('checkInTime');
  @override
  late final GeneratedColumn<String> checkInTime = GeneratedColumn<String>(
      'check_in_time', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _checkOutTimeMeta =
      const VerificationMeta('checkOutTime');
  @override
  late final GeneratedColumn<String> checkOutTime = GeneratedColumn<String>(
      'check_out_time', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _absenceReasonMeta =
      const VerificationMeta('absenceReason');
  @override
  late final GeneratedColumn<String> absenceReason = GeneratedColumn<String>(
      'absence_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _voiceRawMeta =
      const VerificationMeta('voiceRaw');
  @override
  late final GeneratedColumn<String> voiceRaw = GeneratedColumn<String>(
      'voice_raw', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _overtimeHoursMeta =
      const VerificationMeta('overtimeHours');
  @override
  late final GeneratedColumn<double> overtimeHours = GeneratedColumn<double>(
      'overtime_hours', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _notificationSentMeta =
      const VerificationMeta('notificationSent');
  @override
  late final GeneratedColumn<bool> notificationSent = GeneratedColumn<bool>(
      'notification_sent', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_sent" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        employeeId,
        attendanceDate,
        status,
        checkInTime,
        checkOutTime,
        absenceReason,
        voiceRaw,
        overtimeHours,
        notificationSent,
        notes,
        createdAt,
        updatedAt,
        syncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendances_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<AttendancesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('employee_id')) {
      context.handle(
          _employeeIdMeta,
          employeeId.isAcceptableOrUnknown(
              data['employee_id']!, _employeeIdMeta));
    } else if (isInserting) {
      context.missing(_employeeIdMeta);
    }
    if (data.containsKey('attendance_date')) {
      context.handle(
          _attendanceDateMeta,
          attendanceDate.isAcceptableOrUnknown(
              data['attendance_date']!, _attendanceDateMeta));
    } else if (isInserting) {
      context.missing(_attendanceDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('check_in_time')) {
      context.handle(
          _checkInTimeMeta,
          checkInTime.isAcceptableOrUnknown(
              data['check_in_time']!, _checkInTimeMeta));
    }
    if (data.containsKey('check_out_time')) {
      context.handle(
          _checkOutTimeMeta,
          checkOutTime.isAcceptableOrUnknown(
              data['check_out_time']!, _checkOutTimeMeta));
    }
    if (data.containsKey('absence_reason')) {
      context.handle(
          _absenceReasonMeta,
          absenceReason.isAcceptableOrUnknown(
              data['absence_reason']!, _absenceReasonMeta));
    }
    if (data.containsKey('voice_raw')) {
      context.handle(_voiceRawMeta,
          voiceRaw.isAcceptableOrUnknown(data['voice_raw']!, _voiceRawMeta));
    }
    if (data.containsKey('overtime_hours')) {
      context.handle(
          _overtimeHoursMeta,
          overtimeHours.isAcceptableOrUnknown(
              data['overtime_hours']!, _overtimeHoursMeta));
    }
    if (data.containsKey('notification_sent')) {
      context.handle(
          _notificationSentMeta,
          notificationSent.isAcceptableOrUnknown(
              data['notification_sent']!, _notificationSentMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendancesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendancesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      employeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_id'])!,
      attendanceDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}attendance_date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      checkInTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}check_in_time']),
      checkOutTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}check_out_time']),
      absenceReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}absence_reason']),
      voiceRaw: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voice_raw']),
      overtimeHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}overtime_hours']),
      notificationSent: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}notification_sent'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $AttendancesTableTable createAlias(String alias) {
    return $AttendancesTableTable(attachedDatabase, alias);
  }
}

class AttendancesTableData extends DataClass
    implements Insertable<AttendancesTableData> {
  final String id;
  final String employeeId;
  final String attendanceDate;
  final String status;
  final String? checkInTime;
  final String? checkOutTime;
  final String? absenceReason;
  final String? voiceRaw;
  final double? overtimeHours;
  final bool notificationSent;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  const AttendancesTableData(
      {required this.id,
      required this.employeeId,
      required this.attendanceDate,
      required this.status,
      this.checkInTime,
      this.checkOutTime,
      this.absenceReason,
      this.voiceRaw,
      this.overtimeHours,
      required this.notificationSent,
      this.notes,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['employee_id'] = Variable<String>(employeeId);
    map['attendance_date'] = Variable<String>(attendanceDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || checkInTime != null) {
      map['check_in_time'] = Variable<String>(checkInTime);
    }
    if (!nullToAbsent || checkOutTime != null) {
      map['check_out_time'] = Variable<String>(checkOutTime);
    }
    if (!nullToAbsent || absenceReason != null) {
      map['absence_reason'] = Variable<String>(absenceReason);
    }
    if (!nullToAbsent || voiceRaw != null) {
      map['voice_raw'] = Variable<String>(voiceRaw);
    }
    if (!nullToAbsent || overtimeHours != null) {
      map['overtime_hours'] = Variable<double>(overtimeHours);
    }
    map['notification_sent'] = Variable<bool>(notificationSent);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  AttendancesTableCompanion toCompanion(bool nullToAbsent) {
    return AttendancesTableCompanion(
      id: Value(id),
      employeeId: Value(employeeId),
      attendanceDate: Value(attendanceDate),
      status: Value(status),
      checkInTime: checkInTime == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInTime),
      checkOutTime: checkOutTime == null && nullToAbsent
          ? const Value.absent()
          : Value(checkOutTime),
      absenceReason: absenceReason == null && nullToAbsent
          ? const Value.absent()
          : Value(absenceReason),
      voiceRaw: voiceRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceRaw),
      overtimeHours: overtimeHours == null && nullToAbsent
          ? const Value.absent()
          : Value(overtimeHours),
      notificationSent: Value(notificationSent),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory AttendancesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendancesTableData(
      id: serializer.fromJson<String>(json['id']),
      employeeId: serializer.fromJson<String>(json['employeeId']),
      attendanceDate: serializer.fromJson<String>(json['attendanceDate']),
      status: serializer.fromJson<String>(json['status']),
      checkInTime: serializer.fromJson<String?>(json['checkInTime']),
      checkOutTime: serializer.fromJson<String?>(json['checkOutTime']),
      absenceReason: serializer.fromJson<String?>(json['absenceReason']),
      voiceRaw: serializer.fromJson<String?>(json['voiceRaw']),
      overtimeHours: serializer.fromJson<double?>(json['overtimeHours']),
      notificationSent: serializer.fromJson<bool>(json['notificationSent']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'employeeId': serializer.toJson<String>(employeeId),
      'attendanceDate': serializer.toJson<String>(attendanceDate),
      'status': serializer.toJson<String>(status),
      'checkInTime': serializer.toJson<String?>(checkInTime),
      'checkOutTime': serializer.toJson<String?>(checkOutTime),
      'absenceReason': serializer.toJson<String?>(absenceReason),
      'voiceRaw': serializer.toJson<String?>(voiceRaw),
      'overtimeHours': serializer.toJson<double?>(overtimeHours),
      'notificationSent': serializer.toJson<bool>(notificationSent),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  AttendancesTableData copyWith(
          {String? id,
          String? employeeId,
          String? attendanceDate,
          String? status,
          Value<String?> checkInTime = const Value.absent(),
          Value<String?> checkOutTime = const Value.absent(),
          Value<String?> absenceReason = const Value.absent(),
          Value<String?> voiceRaw = const Value.absent(),
          Value<double?> overtimeHours = const Value.absent(),
          bool? notificationSent,
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent()}) =>
      AttendancesTableData(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        attendanceDate: attendanceDate ?? this.attendanceDate,
        status: status ?? this.status,
        checkInTime: checkInTime.present ? checkInTime.value : this.checkInTime,
        checkOutTime:
            checkOutTime.present ? checkOutTime.value : this.checkOutTime,
        absenceReason:
            absenceReason.present ? absenceReason.value : this.absenceReason,
        voiceRaw: voiceRaw.present ? voiceRaw.value : this.voiceRaw,
        overtimeHours:
            overtimeHours.present ? overtimeHours.value : this.overtimeHours,
        notificationSent: notificationSent ?? this.notificationSent,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  AttendancesTableData copyWithCompanion(AttendancesTableCompanion data) {
    return AttendancesTableData(
      id: data.id.present ? data.id.value : this.id,
      employeeId:
          data.employeeId.present ? data.employeeId.value : this.employeeId,
      attendanceDate: data.attendanceDate.present
          ? data.attendanceDate.value
          : this.attendanceDate,
      status: data.status.present ? data.status.value : this.status,
      checkInTime:
          data.checkInTime.present ? data.checkInTime.value : this.checkInTime,
      checkOutTime: data.checkOutTime.present
          ? data.checkOutTime.value
          : this.checkOutTime,
      absenceReason: data.absenceReason.present
          ? data.absenceReason.value
          : this.absenceReason,
      voiceRaw: data.voiceRaw.present ? data.voiceRaw.value : this.voiceRaw,
      overtimeHours: data.overtimeHours.present
          ? data.overtimeHours.value
          : this.overtimeHours,
      notificationSent: data.notificationSent.present
          ? data.notificationSent.value
          : this.notificationSent,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendancesTableData(')
          ..write('id: $id, ')
          ..write('employeeId: $employeeId, ')
          ..write('attendanceDate: $attendanceDate, ')
          ..write('status: $status, ')
          ..write('checkInTime: $checkInTime, ')
          ..write('checkOutTime: $checkOutTime, ')
          ..write('absenceReason: $absenceReason, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('overtimeHours: $overtimeHours, ')
          ..write('notificationSent: $notificationSent, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      employeeId,
      attendanceDate,
      status,
      checkInTime,
      checkOutTime,
      absenceReason,
      voiceRaw,
      overtimeHours,
      notificationSent,
      notes,
      createdAt,
      updatedAt,
      syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendancesTableData &&
          other.id == this.id &&
          other.employeeId == this.employeeId &&
          other.attendanceDate == this.attendanceDate &&
          other.status == this.status &&
          other.checkInTime == this.checkInTime &&
          other.checkOutTime == this.checkOutTime &&
          other.absenceReason == this.absenceReason &&
          other.voiceRaw == this.voiceRaw &&
          other.overtimeHours == this.overtimeHours &&
          other.notificationSent == this.notificationSent &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class AttendancesTableCompanion extends UpdateCompanion<AttendancesTableData> {
  final Value<String> id;
  final Value<String> employeeId;
  final Value<String> attendanceDate;
  final Value<String> status;
  final Value<String?> checkInTime;
  final Value<String?> checkOutTime;
  final Value<String?> absenceReason;
  final Value<String?> voiceRaw;
  final Value<double?> overtimeHours;
  final Value<bool> notificationSent;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const AttendancesTableCompanion({
    this.id = const Value.absent(),
    this.employeeId = const Value.absent(),
    this.attendanceDate = const Value.absent(),
    this.status = const Value.absent(),
    this.checkInTime = const Value.absent(),
    this.checkOutTime = const Value.absent(),
    this.absenceReason = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    this.overtimeHours = const Value.absent(),
    this.notificationSent = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendancesTableCompanion.insert({
    required String id,
    required String employeeId,
    required String attendanceDate,
    required String status,
    this.checkInTime = const Value.absent(),
    this.checkOutTime = const Value.absent(),
    this.absenceReason = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    this.overtimeHours = const Value.absent(),
    this.notificationSent = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        employeeId = Value(employeeId),
        attendanceDate = Value(attendanceDate),
        status = Value(status),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AttendancesTableData> custom({
    Expression<String>? id,
    Expression<String>? employeeId,
    Expression<String>? attendanceDate,
    Expression<String>? status,
    Expression<String>? checkInTime,
    Expression<String>? checkOutTime,
    Expression<String>? absenceReason,
    Expression<String>? voiceRaw,
    Expression<double>? overtimeHours,
    Expression<bool>? notificationSent,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (employeeId != null) 'employee_id': employeeId,
      if (attendanceDate != null) 'attendance_date': attendanceDate,
      if (status != null) 'status': status,
      if (checkInTime != null) 'check_in_time': checkInTime,
      if (checkOutTime != null) 'check_out_time': checkOutTime,
      if (absenceReason != null) 'absence_reason': absenceReason,
      if (voiceRaw != null) 'voice_raw': voiceRaw,
      if (overtimeHours != null) 'overtime_hours': overtimeHours,
      if (notificationSent != null) 'notification_sent': notificationSent,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendancesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? employeeId,
      Value<String>? attendanceDate,
      Value<String>? status,
      Value<String?>? checkInTime,
      Value<String?>? checkOutTime,
      Value<String?>? absenceReason,
      Value<String?>? voiceRaw,
      Value<double?>? overtimeHours,
      Value<bool>? notificationSent,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<int>? rowid}) {
    return AttendancesTableCompanion(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      attendanceDate: attendanceDate ?? this.attendanceDate,
      status: status ?? this.status,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      absenceReason: absenceReason ?? this.absenceReason,
      voiceRaw: voiceRaw ?? this.voiceRaw,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      notificationSent: notificationSent ?? this.notificationSent,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (employeeId.present) {
      map['employee_id'] = Variable<String>(employeeId.value);
    }
    if (attendanceDate.present) {
      map['attendance_date'] = Variable<String>(attendanceDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (checkInTime.present) {
      map['check_in_time'] = Variable<String>(checkInTime.value);
    }
    if (checkOutTime.present) {
      map['check_out_time'] = Variable<String>(checkOutTime.value);
    }
    if (absenceReason.present) {
      map['absence_reason'] = Variable<String>(absenceReason.value);
    }
    if (voiceRaw.present) {
      map['voice_raw'] = Variable<String>(voiceRaw.value);
    }
    if (overtimeHours.present) {
      map['overtime_hours'] = Variable<double>(overtimeHours.value);
    }
    if (notificationSent.present) {
      map['notification_sent'] = Variable<bool>(notificationSent.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendancesTableCompanion(')
          ..write('id: $id, ')
          ..write('employeeId: $employeeId, ')
          ..write('attendanceDate: $attendanceDate, ')
          ..write('status: $status, ')
          ..write('checkInTime: $checkInTime, ')
          ..write('checkOutTime: $checkOutTime, ')
          ..write('absenceReason: $absenceReason, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('overtimeHours: $overtimeHours, ')
          ..write('notificationSent: $notificationSent, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmployeePaymentsTableTable extends EmployeePaymentsTable
    with TableInfo<$EmployeePaymentsTableTable, EmployeePaymentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmployeePaymentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _employeeIdMeta =
      const VerificationMeta('employeeId');
  @override
  late final GeneratedColumn<String> employeeId = GeneratedColumn<String>(
      'employee_id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES employees_table (id)'));
  static const VerificationMeta _paymentDateMeta =
      const VerificationMeta('paymentDate');
  @override
  late final GeneratedColumn<String> paymentDate = GeneratedColumn<String>(
      'payment_date', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _paymentModeMeta =
      const VerificationMeta('paymentMode');
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
      'payment_mode', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _paymentTypeMeta =
      const VerificationMeta('paymentType');
  @override
  late final GeneratedColumn<String> paymentType = GeneratedColumn<String>(
      'payment_type', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _referenceNumberMeta =
      const VerificationMeta('referenceNumber');
  @override
  late final GeneratedColumn<String> referenceNumber = GeneratedColumn<String>(
      'reference_number', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _voiceRawMeta =
      const VerificationMeta('voiceRaw');
  @override
  late final GeneratedColumn<String> voiceRaw = GeneratedColumn<String>(
      'voice_raw', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        employeeId,
        paymentDate,
        amount,
        paymentMode,
        paymentType,
        referenceNumber,
        notes,
        voiceRaw,
        createdAt,
        updatedAt,
        syncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'employee_payments_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<EmployeePaymentsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('employee_id')) {
      context.handle(
          _employeeIdMeta,
          employeeId.isAcceptableOrUnknown(
              data['employee_id']!, _employeeIdMeta));
    } else if (isInserting) {
      context.missing(_employeeIdMeta);
    }
    if (data.containsKey('payment_date')) {
      context.handle(
          _paymentDateMeta,
          paymentDate.isAcceptableOrUnknown(
              data['payment_date']!, _paymentDateMeta));
    } else if (isInserting) {
      context.missing(_paymentDateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
          _paymentModeMeta,
          paymentMode.isAcceptableOrUnknown(
              data['payment_mode']!, _paymentModeMeta));
    } else if (isInserting) {
      context.missing(_paymentModeMeta);
    }
    if (data.containsKey('payment_type')) {
      context.handle(
          _paymentTypeMeta,
          paymentType.isAcceptableOrUnknown(
              data['payment_type']!, _paymentTypeMeta));
    } else if (isInserting) {
      context.missing(_paymentTypeMeta);
    }
    if (data.containsKey('reference_number')) {
      context.handle(
          _referenceNumberMeta,
          referenceNumber.isAcceptableOrUnknown(
              data['reference_number']!, _referenceNumberMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('voice_raw')) {
      context.handle(_voiceRawMeta,
          voiceRaw.isAcceptableOrUnknown(data['voice_raw']!, _voiceRawMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmployeePaymentsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmployeePaymentsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      employeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}employee_id'])!,
      paymentDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_date'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      paymentMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_mode'])!,
      paymentType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_type'])!,
      referenceNumber: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}reference_number']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      voiceRaw: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voice_raw']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $EmployeePaymentsTableTable createAlias(String alias) {
    return $EmployeePaymentsTableTable(attachedDatabase, alias);
  }
}

class EmployeePaymentsTableData extends DataClass
    implements Insertable<EmployeePaymentsTableData> {
  final String id;
  final String employeeId;
  final String paymentDate;
  final double amount;
  final String paymentMode;
  final String paymentType;
  final String? referenceNumber;
  final String? notes;
  final String? voiceRaw;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  const EmployeePaymentsTableData(
      {required this.id,
      required this.employeeId,
      required this.paymentDate,
      required this.amount,
      required this.paymentMode,
      required this.paymentType,
      this.referenceNumber,
      this.notes,
      this.voiceRaw,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['employee_id'] = Variable<String>(employeeId);
    map['payment_date'] = Variable<String>(paymentDate);
    map['amount'] = Variable<double>(amount);
    map['payment_mode'] = Variable<String>(paymentMode);
    map['payment_type'] = Variable<String>(paymentType);
    if (!nullToAbsent || referenceNumber != null) {
      map['reference_number'] = Variable<String>(referenceNumber);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || voiceRaw != null) {
      map['voice_raw'] = Variable<String>(voiceRaw);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    return map;
  }

  EmployeePaymentsTableCompanion toCompanion(bool nullToAbsent) {
    return EmployeePaymentsTableCompanion(
      id: Value(id),
      employeeId: Value(employeeId),
      paymentDate: Value(paymentDate),
      amount: Value(amount),
      paymentMode: Value(paymentMode),
      paymentType: Value(paymentType),
      referenceNumber: referenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNumber),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      voiceRaw: voiceRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceRaw),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory EmployeePaymentsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmployeePaymentsTableData(
      id: serializer.fromJson<String>(json['id']),
      employeeId: serializer.fromJson<String>(json['employeeId']),
      paymentDate: serializer.fromJson<String>(json['paymentDate']),
      amount: serializer.fromJson<double>(json['amount']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      paymentType: serializer.fromJson<String>(json['paymentType']),
      referenceNumber: serializer.fromJson<String?>(json['referenceNumber']),
      notes: serializer.fromJson<String?>(json['notes']),
      voiceRaw: serializer.fromJson<String?>(json['voiceRaw']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'employeeId': serializer.toJson<String>(employeeId),
      'paymentDate': serializer.toJson<String>(paymentDate),
      'amount': serializer.toJson<double>(amount),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'paymentType': serializer.toJson<String>(paymentType),
      'referenceNumber': serializer.toJson<String?>(referenceNumber),
      'notes': serializer.toJson<String?>(notes),
      'voiceRaw': serializer.toJson<String?>(voiceRaw),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
    };
  }

  EmployeePaymentsTableData copyWith(
          {String? id,
          String? employeeId,
          String? paymentDate,
          double? amount,
          String? paymentMode,
          String? paymentType,
          Value<String?> referenceNumber = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> voiceRaw = const Value.absent(),
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent()}) =>
      EmployeePaymentsTableData(
        id: id ?? this.id,
        employeeId: employeeId ?? this.employeeId,
        paymentDate: paymentDate ?? this.paymentDate,
        amount: amount ?? this.amount,
        paymentMode: paymentMode ?? this.paymentMode,
        paymentType: paymentType ?? this.paymentType,
        referenceNumber: referenceNumber.present
            ? referenceNumber.value
            : this.referenceNumber,
        notes: notes.present ? notes.value : this.notes,
        voiceRaw: voiceRaw.present ? voiceRaw.value : this.voiceRaw,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  EmployeePaymentsTableData copyWithCompanion(
      EmployeePaymentsTableCompanion data) {
    return EmployeePaymentsTableData(
      id: data.id.present ? data.id.value : this.id,
      employeeId:
          data.employeeId.present ? data.employeeId.value : this.employeeId,
      paymentDate:
          data.paymentDate.present ? data.paymentDate.value : this.paymentDate,
      amount: data.amount.present ? data.amount.value : this.amount,
      paymentMode:
          data.paymentMode.present ? data.paymentMode.value : this.paymentMode,
      paymentType:
          data.paymentType.present ? data.paymentType.value : this.paymentType,
      referenceNumber: data.referenceNumber.present
          ? data.referenceNumber.value
          : this.referenceNumber,
      notes: data.notes.present ? data.notes.value : this.notes,
      voiceRaw: data.voiceRaw.present ? data.voiceRaw.value : this.voiceRaw,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmployeePaymentsTableData(')
          ..write('id: $id, ')
          ..write('employeeId: $employeeId, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('amount: $amount, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('paymentType: $paymentType, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('notes: $notes, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      employeeId,
      paymentDate,
      amount,
      paymentMode,
      paymentType,
      referenceNumber,
      notes,
      voiceRaw,
      createdAt,
      updatedAt,
      syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmployeePaymentsTableData &&
          other.id == this.id &&
          other.employeeId == this.employeeId &&
          other.paymentDate == this.paymentDate &&
          other.amount == this.amount &&
          other.paymentMode == this.paymentMode &&
          other.paymentType == this.paymentType &&
          other.referenceNumber == this.referenceNumber &&
          other.notes == this.notes &&
          other.voiceRaw == this.voiceRaw &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt);
}

class EmployeePaymentsTableCompanion
    extends UpdateCompanion<EmployeePaymentsTableData> {
  final Value<String> id;
  final Value<String> employeeId;
  final Value<String> paymentDate;
  final Value<double> amount;
  final Value<String> paymentMode;
  final Value<String> paymentType;
  final Value<String?> referenceNumber;
  final Value<String?> notes;
  final Value<String?> voiceRaw;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<int> rowid;
  const EmployeePaymentsTableCompanion({
    this.id = const Value.absent(),
    this.employeeId = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.amount = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.paymentType = const Value.absent(),
    this.referenceNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmployeePaymentsTableCompanion.insert({
    required String id,
    required String employeeId,
    required String paymentDate,
    required double amount,
    required String paymentMode,
    required String paymentType,
    this.referenceNumber = const Value.absent(),
    this.notes = const Value.absent(),
    this.voiceRaw = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        employeeId = Value(employeeId),
        paymentDate = Value(paymentDate),
        amount = Value(amount),
        paymentMode = Value(paymentMode),
        paymentType = Value(paymentType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<EmployeePaymentsTableData> custom({
    Expression<String>? id,
    Expression<String>? employeeId,
    Expression<String>? paymentDate,
    Expression<double>? amount,
    Expression<String>? paymentMode,
    Expression<String>? paymentType,
    Expression<String>? referenceNumber,
    Expression<String>? notes,
    Expression<String>? voiceRaw,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (employeeId != null) 'employee_id': employeeId,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (amount != null) 'amount': amount,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (paymentType != null) 'payment_type': paymentType,
      if (referenceNumber != null) 'reference_number': referenceNumber,
      if (notes != null) 'notes': notes,
      if (voiceRaw != null) 'voice_raw': voiceRaw,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmployeePaymentsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? employeeId,
      Value<String>? paymentDate,
      Value<double>? amount,
      Value<String>? paymentMode,
      Value<String>? paymentType,
      Value<String?>? referenceNumber,
      Value<String?>? notes,
      Value<String?>? voiceRaw,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<int>? rowid}) {
    return EmployeePaymentsTableCompanion(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      paymentDate: paymentDate ?? this.paymentDate,
      amount: amount ?? this.amount,
      paymentMode: paymentMode ?? this.paymentMode,
      paymentType: paymentType ?? this.paymentType,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      notes: notes ?? this.notes,
      voiceRaw: voiceRaw ?? this.voiceRaw,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (employeeId.present) {
      map['employee_id'] = Variable<String>(employeeId.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(paymentDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (paymentType.present) {
      map['payment_type'] = Variable<String>(paymentType.value);
    }
    if (referenceNumber.present) {
      map['reference_number'] = Variable<String>(referenceNumber.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (voiceRaw.present) {
      map['voice_raw'] = Variable<String>(voiceRaw.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmployeePaymentsTableCompanion(')
          ..write('id: $id, ')
          ..write('employeeId: $employeeId, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('amount: $amount, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('paymentType: $paymentType, ')
          ..write('referenceNumber: $referenceNumber, ')
          ..write('notes: $notes, ')
          ..write('voiceRaw: $voiceRaw, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTableTable extends ContactsTable
    with TableInfo<$ContactsTableTable, ContactsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _altPhoneMeta =
      const VerificationMeta('altPhone');
  @override
  late final GeneratedColumn<String> altPhone = GeneratedColumn<String>(
      'alt_phone', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _organizationMeta =
      const VerificationMeta('organization');
  @override
  late final GeneratedColumn<String> organization = GeneratedColumn<String>(
      'organization', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upi_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _linkedBeneficiaryIdMeta =
      const VerificationMeta('linkedBeneficiaryId');
  @override
  late final GeneratedColumn<String> linkedBeneficiaryId =
      GeneratedColumn<String>('linked_beneficiary_id', aliasedName, true,
          additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
          type: DriftSqlType.string,
          requiredDuringInsert: false);
  static const VerificationMeta _linkedPartyIdMeta =
      const VerificationMeta('linkedPartyId');
  @override
  late final GeneratedColumn<String> linkedPartyId = GeneratedColumn<String>(
      'linked_party_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        phone,
        altPhone,
        organization,
        upiId,
        linkedBeneficiaryId,
        linkedPartyId,
        notes,
        isActive,
        createdAt,
        updatedAt,
        syncedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts_table';
  @override
  VerificationContext validateIntegrity(Insertable<ContactsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('alt_phone')) {
      context.handle(_altPhoneMeta,
          altPhone.isAcceptableOrUnknown(data['alt_phone']!, _altPhoneMeta));
    }
    if (data.containsKey('organization')) {
      context.handle(
          _organizationMeta,
          organization.isAcceptableOrUnknown(
              data['organization']!, _organizationMeta));
    }
    if (data.containsKey('upi_id')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upi_id']!, _upiIdMeta));
    }
    if (data.containsKey('linked_beneficiary_id')) {
      context.handle(
          _linkedBeneficiaryIdMeta,
          linkedBeneficiaryId.isAcceptableOrUnknown(
              data['linked_beneficiary_id']!, _linkedBeneficiaryIdMeta));
    }
    if (data.containsKey('linked_party_id')) {
      context.handle(
          _linkedPartyIdMeta,
          linkedPartyId.isAcceptableOrUnknown(
              data['linked_party_id']!, _linkedPartyIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      altPhone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}alt_phone']),
      organization: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}organization']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upi_id']),
      linkedBeneficiaryId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}linked_beneficiary_id']),
      linkedPartyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_party_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $ContactsTableTable createAlias(String alias) {
    return $ContactsTableTable(attachedDatabase, alias);
  }
}

class ContactsTableData extends DataClass
    implements Insertable<ContactsTableData> {
  final String id;
  final String name;
  final String phone;
  final String? altPhone;
  final String? organization;
  final String? upiId;
  final String? linkedBeneficiaryId;
  final String? linkedPartyId;
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  final bool isDeleted;
  const ContactsTableData(
      {required this.id,
      required this.name,
      required this.phone,
      this.altPhone,
      this.organization,
      this.upiId,
      this.linkedBeneficiaryId,
      this.linkedPartyId,
      this.notes,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['phone'] = Variable<String>(phone);
    if (!nullToAbsent || altPhone != null) {
      map['alt_phone'] = Variable<String>(altPhone);
    }
    if (!nullToAbsent || organization != null) {
      map['organization'] = Variable<String>(organization);
    }
    if (!nullToAbsent || upiId != null) {
      map['upi_id'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || linkedBeneficiaryId != null) {
      map['linked_beneficiary_id'] = Variable<String>(linkedBeneficiaryId);
    }
    if (!nullToAbsent || linkedPartyId != null) {
      map['linked_party_id'] = Variable<String>(linkedPartyId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  ContactsTableCompanion toCompanion(bool nullToAbsent) {
    return ContactsTableCompanion(
      id: Value(id),
      name: Value(name),
      phone: Value(phone),
      altPhone: altPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(altPhone),
      organization: organization == null && nullToAbsent
          ? const Value.absent()
          : Value(organization),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      linkedBeneficiaryId: linkedBeneficiaryId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedBeneficiaryId),
      linkedPartyId: linkedPartyId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedPartyId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory ContactsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactsTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String>(json['phone']),
      altPhone: serializer.fromJson<String?>(json['altPhone']),
      organization: serializer.fromJson<String?>(json['organization']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      linkedBeneficiaryId:
          serializer.fromJson<String?>(json['linkedBeneficiaryId']),
      linkedPartyId: serializer.fromJson<String?>(json['linkedPartyId']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String>(phone),
      'altPhone': serializer.toJson<String?>(altPhone),
      'organization': serializer.toJson<String?>(organization),
      'upiId': serializer.toJson<String?>(upiId),
      'linkedBeneficiaryId': serializer.toJson<String?>(linkedBeneficiaryId),
      'linkedPartyId': serializer.toJson<String?>(linkedPartyId),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  ContactsTableData copyWith(
          {String? id,
          String? name,
          String? phone,
          Value<String?> altPhone = const Value.absent(),
          Value<String?> organization = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> linkedBeneficiaryId = const Value.absent(),
          Value<String?> linkedPartyId = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isActive,
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent(),
          bool? isDeleted}) =>
      ContactsTableData(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        altPhone: altPhone.present ? altPhone.value : this.altPhone,
        organization:
            organization.present ? organization.value : this.organization,
        upiId: upiId.present ? upiId.value : this.upiId,
        linkedBeneficiaryId: linkedBeneficiaryId.present
            ? linkedBeneficiaryId.value
            : this.linkedBeneficiaryId,
        linkedPartyId:
            linkedPartyId.present ? linkedPartyId.value : this.linkedPartyId,
        notes: notes.present ? notes.value : this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  ContactsTableData copyWithCompanion(ContactsTableCompanion data) {
    return ContactsTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      altPhone: data.altPhone.present ? data.altPhone.value : this.altPhone,
      organization: data.organization.present
          ? data.organization.value
          : this.organization,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      linkedBeneficiaryId: data.linkedBeneficiaryId.present
          ? data.linkedBeneficiaryId.value
          : this.linkedBeneficiaryId,
      linkedPartyId: data.linkedPartyId.present
          ? data.linkedPartyId.value
          : this.linkedPartyId,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactsTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('altPhone: $altPhone, ')
          ..write('organization: $organization, ')
          ..write('upiId: $upiId, ')
          ..write('linkedBeneficiaryId: $linkedBeneficiaryId, ')
          ..write('linkedPartyId: $linkedPartyId, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      phone,
      altPhone,
      organization,
      upiId,
      linkedBeneficiaryId,
      linkedPartyId,
      notes,
      isActive,
      createdAt,
      updatedAt,
      syncedAt,
      isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactsTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.altPhone == this.altPhone &&
          other.organization == this.organization &&
          other.upiId == this.upiId &&
          other.linkedBeneficiaryId == this.linkedBeneficiaryId &&
          other.linkedPartyId == this.linkedPartyId &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt &&
          other.isDeleted == this.isDeleted);
}

class ContactsTableCompanion extends UpdateCompanion<ContactsTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> phone;
  final Value<String?> altPhone;
  final Value<String?> organization;
  final Value<String?> upiId;
  final Value<String?> linkedBeneficiaryId;
  final Value<String?> linkedPartyId;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const ContactsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.altPhone = const Value.absent(),
    this.organization = const Value.absent(),
    this.upiId = const Value.absent(),
    this.linkedBeneficiaryId = const Value.absent(),
    this.linkedPartyId = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsTableCompanion.insert({
    required String id,
    required String name,
    required String phone,
    this.altPhone = const Value.absent(),
    this.organization = const Value.absent(),
    this.upiId = const Value.absent(),
    this.linkedBeneficiaryId = const Value.absent(),
    this.linkedPartyId = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        phone = Value(phone),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ContactsTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? altPhone,
    Expression<String>? organization,
    Expression<String>? upiId,
    Expression<String>? linkedBeneficiaryId,
    Expression<String>? linkedPartyId,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (altPhone != null) 'alt_phone': altPhone,
      if (organization != null) 'organization': organization,
      if (upiId != null) 'upi_id': upiId,
      if (linkedBeneficiaryId != null)
        'linked_beneficiary_id': linkedBeneficiaryId,
      if (linkedPartyId != null) 'linked_party_id': linkedPartyId,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? phone,
      Value<String?>? altPhone,
      Value<String?>? organization,
      Value<String?>? upiId,
      Value<String?>? linkedBeneficiaryId,
      Value<String?>? linkedPartyId,
      Value<String?>? notes,
      Value<bool>? isActive,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return ContactsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      altPhone: altPhone ?? this.altPhone,
      organization: organization ?? this.organization,
      upiId: upiId ?? this.upiId,
      linkedBeneficiaryId: linkedBeneficiaryId ?? this.linkedBeneficiaryId,
      linkedPartyId: linkedPartyId ?? this.linkedPartyId,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (altPhone.present) {
      map['alt_phone'] = Variable<String>(altPhone.value);
    }
    if (organization.present) {
      map['organization'] = Variable<String>(organization.value);
    }
    if (upiId.present) {
      map['upi_id'] = Variable<String>(upiId.value);
    }
    if (linkedBeneficiaryId.present) {
      map['linked_beneficiary_id'] =
          Variable<String>(linkedBeneficiaryId.value);
    }
    if (linkedPartyId.present) {
      map['linked_party_id'] = Variable<String>(linkedPartyId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('altPhone: $altPhone, ')
          ..write('organization: $organization, ')
          ..write('upiId: $upiId, ')
          ..write('linkedBeneficiaryId: $linkedBeneficiaryId, ')
          ..write('linkedPartyId: $linkedPartyId, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeneficiariesTableTable extends BeneficiariesTable
    with TableInfo<$BeneficiariesTableTable, BeneficiariesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeneficiariesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _beneficiaryNameMeta =
      const VerificationMeta('beneficiaryName');
  @override
  late final GeneratedColumn<String> beneficiaryName = GeneratedColumn<String>(
      'beneficiary_name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _nickNameMeta =
      const VerificationMeta('nickName');
  @override
  late final GeneratedColumn<String> nickName = GeneratedColumn<String>(
      'nick_name', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _accountNumberMeta =
      const VerificationMeta('accountNumber');
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
      'account_number', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 40),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _ifscCodeMeta =
      const VerificationMeta('ifscCode');
  @override
  late final GeneratedColumn<String> ifscCode = GeneratedColumn<String>(
      'ifsc_code', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bank_name', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upi_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _linkedPartyIdMeta =
      const VerificationMeta('linkedPartyId');
  @override
  late final GeneratedColumn<String> linkedPartyId = GeneratedColumn<String>(
      'linked_party_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        beneficiaryName,
        nickName,
        accountNumber,
        ifscCode,
        bankName,
        upiId,
        phone,
        linkedPartyId,
        notes,
        isActive,
        createdAt,
        updatedAt,
        syncedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'beneficiaries_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<BeneficiariesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('beneficiary_name')) {
      context.handle(
          _beneficiaryNameMeta,
          beneficiaryName.isAcceptableOrUnknown(
              data['beneficiary_name']!, _beneficiaryNameMeta));
    } else if (isInserting) {
      context.missing(_beneficiaryNameMeta);
    }
    if (data.containsKey('nick_name')) {
      context.handle(_nickNameMeta,
          nickName.isAcceptableOrUnknown(data['nick_name']!, _nickNameMeta));
    } else if (isInserting) {
      context.missing(_nickNameMeta);
    }
    if (data.containsKey('account_number')) {
      context.handle(
          _accountNumberMeta,
          accountNumber.isAcceptableOrUnknown(
              data['account_number']!, _accountNumberMeta));
    } else if (isInserting) {
      context.missing(_accountNumberMeta);
    }
    if (data.containsKey('ifsc_code')) {
      context.handle(_ifscCodeMeta,
          ifscCode.isAcceptableOrUnknown(data['ifsc_code']!, _ifscCodeMeta));
    }
    if (data.containsKey('bank_name')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta));
    }
    if (data.containsKey('upi_id')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upi_id']!, _upiIdMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('linked_party_id')) {
      context.handle(
          _linkedPartyIdMeta,
          linkedPartyId.isAcceptableOrUnknown(
              data['linked_party_id']!, _linkedPartyIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BeneficiariesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeneficiariesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      beneficiaryName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}beneficiary_name'])!,
      nickName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nick_name'])!,
      accountNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_number'])!,
      ifscCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ifsc_code']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank_name']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upi_id']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      linkedPartyId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_party_id']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $BeneficiariesTableTable createAlias(String alias) {
    return $BeneficiariesTableTable(attachedDatabase, alias);
  }
}

class BeneficiariesTableData extends DataClass
    implements Insertable<BeneficiariesTableData> {
  final String id;
  final String beneficiaryName;
  final String nickName;
  final String accountNumber;
  final String? ifscCode;
  final String? bankName;
  final String? upiId;
  final String? phone;
  final String? linkedPartyId;
  final String? notes;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  final bool isDeleted;
  const BeneficiariesTableData(
      {required this.id,
      required this.beneficiaryName,
      required this.nickName,
      required this.accountNumber,
      this.ifscCode,
      this.bankName,
      this.upiId,
      this.phone,
      this.linkedPartyId,
      this.notes,
      required this.isActive,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['beneficiary_name'] = Variable<String>(beneficiaryName);
    map['nick_name'] = Variable<String>(nickName);
    map['account_number'] = Variable<String>(accountNumber);
    if (!nullToAbsent || ifscCode != null) {
      map['ifsc_code'] = Variable<String>(ifscCode);
    }
    if (!nullToAbsent || bankName != null) {
      map['bank_name'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || upiId != null) {
      map['upi_id'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || linkedPartyId != null) {
      map['linked_party_id'] = Variable<String>(linkedPartyId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  BeneficiariesTableCompanion toCompanion(bool nullToAbsent) {
    return BeneficiariesTableCompanion(
      id: Value(id),
      beneficiaryName: Value(beneficiaryName),
      nickName: Value(nickName),
      accountNumber: Value(accountNumber),
      ifscCode: ifscCode == null && nullToAbsent
          ? const Value.absent()
          : Value(ifscCode),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      linkedPartyId: linkedPartyId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedPartyId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory BeneficiariesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeneficiariesTableData(
      id: serializer.fromJson<String>(json['id']),
      beneficiaryName: serializer.fromJson<String>(json['beneficiaryName']),
      nickName: serializer.fromJson<String>(json['nickName']),
      accountNumber: serializer.fromJson<String>(json['accountNumber']),
      ifscCode: serializer.fromJson<String?>(json['ifscCode']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      phone: serializer.fromJson<String?>(json['phone']),
      linkedPartyId: serializer.fromJson<String?>(json['linkedPartyId']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'beneficiaryName': serializer.toJson<String>(beneficiaryName),
      'nickName': serializer.toJson<String>(nickName),
      'accountNumber': serializer.toJson<String>(accountNumber),
      'ifscCode': serializer.toJson<String?>(ifscCode),
      'bankName': serializer.toJson<String?>(bankName),
      'upiId': serializer.toJson<String?>(upiId),
      'phone': serializer.toJson<String?>(phone),
      'linkedPartyId': serializer.toJson<String?>(linkedPartyId),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  BeneficiariesTableData copyWith(
          {String? id,
          String? beneficiaryName,
          String? nickName,
          String? accountNumber,
          Value<String?> ifscCode = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> linkedPartyId = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isActive,
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent(),
          bool? isDeleted}) =>
      BeneficiariesTableData(
        id: id ?? this.id,
        beneficiaryName: beneficiaryName ?? this.beneficiaryName,
        nickName: nickName ?? this.nickName,
        accountNumber: accountNumber ?? this.accountNumber,
        ifscCode: ifscCode.present ? ifscCode.value : this.ifscCode,
        bankName: bankName.present ? bankName.value : this.bankName,
        upiId: upiId.present ? upiId.value : this.upiId,
        phone: phone.present ? phone.value : this.phone,
        linkedPartyId:
            linkedPartyId.present ? linkedPartyId.value : this.linkedPartyId,
        notes: notes.present ? notes.value : this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  BeneficiariesTableData copyWithCompanion(BeneficiariesTableCompanion data) {
    return BeneficiariesTableData(
      id: data.id.present ? data.id.value : this.id,
      beneficiaryName: data.beneficiaryName.present
          ? data.beneficiaryName.value
          : this.beneficiaryName,
      nickName: data.nickName.present ? data.nickName.value : this.nickName,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      ifscCode: data.ifscCode.present ? data.ifscCode.value : this.ifscCode,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      phone: data.phone.present ? data.phone.value : this.phone,
      linkedPartyId: data.linkedPartyId.present
          ? data.linkedPartyId.value
          : this.linkedPartyId,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeneficiariesTableData(')
          ..write('id: $id, ')
          ..write('beneficiaryName: $beneficiaryName, ')
          ..write('nickName: $nickName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('ifscCode: $ifscCode, ')
          ..write('bankName: $bankName, ')
          ..write('upiId: $upiId, ')
          ..write('phone: $phone, ')
          ..write('linkedPartyId: $linkedPartyId, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      beneficiaryName,
      nickName,
      accountNumber,
      ifscCode,
      bankName,
      upiId,
      phone,
      linkedPartyId,
      notes,
      isActive,
      createdAt,
      updatedAt,
      syncedAt,
      isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeneficiariesTableData &&
          other.id == this.id &&
          other.beneficiaryName == this.beneficiaryName &&
          other.nickName == this.nickName &&
          other.accountNumber == this.accountNumber &&
          other.ifscCode == this.ifscCode &&
          other.bankName == this.bankName &&
          other.upiId == this.upiId &&
          other.phone == this.phone &&
          other.linkedPartyId == this.linkedPartyId &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt &&
          other.isDeleted == this.isDeleted);
}

class BeneficiariesTableCompanion
    extends UpdateCompanion<BeneficiariesTableData> {
  final Value<String> id;
  final Value<String> beneficiaryName;
  final Value<String> nickName;
  final Value<String> accountNumber;
  final Value<String?> ifscCode;
  final Value<String?> bankName;
  final Value<String?> upiId;
  final Value<String?> phone;
  final Value<String?> linkedPartyId;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const BeneficiariesTableCompanion({
    this.id = const Value.absent(),
    this.beneficiaryName = const Value.absent(),
    this.nickName = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.ifscCode = const Value.absent(),
    this.bankName = const Value.absent(),
    this.upiId = const Value.absent(),
    this.phone = const Value.absent(),
    this.linkedPartyId = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeneficiariesTableCompanion.insert({
    required String id,
    required String beneficiaryName,
    required String nickName,
    required String accountNumber,
    this.ifscCode = const Value.absent(),
    this.bankName = const Value.absent(),
    this.upiId = const Value.absent(),
    this.phone = const Value.absent(),
    this.linkedPartyId = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        beneficiaryName = Value(beneficiaryName),
        nickName = Value(nickName),
        accountNumber = Value(accountNumber),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BeneficiariesTableData> custom({
    Expression<String>? id,
    Expression<String>? beneficiaryName,
    Expression<String>? nickName,
    Expression<String>? accountNumber,
    Expression<String>? ifscCode,
    Expression<String>? bankName,
    Expression<String>? upiId,
    Expression<String>? phone,
    Expression<String>? linkedPartyId,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beneficiaryName != null) 'beneficiary_name': beneficiaryName,
      if (nickName != null) 'nick_name': nickName,
      if (accountNumber != null) 'account_number': accountNumber,
      if (ifscCode != null) 'ifsc_code': ifscCode,
      if (bankName != null) 'bank_name': bankName,
      if (upiId != null) 'upi_id': upiId,
      if (phone != null) 'phone': phone,
      if (linkedPartyId != null) 'linked_party_id': linkedPartyId,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeneficiariesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? beneficiaryName,
      Value<String>? nickName,
      Value<String>? accountNumber,
      Value<String?>? ifscCode,
      Value<String?>? bankName,
      Value<String?>? upiId,
      Value<String?>? phone,
      Value<String?>? linkedPartyId,
      Value<String?>? notes,
      Value<bool>? isActive,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return BeneficiariesTableCompanion(
      id: id ?? this.id,
      beneficiaryName: beneficiaryName ?? this.beneficiaryName,
      nickName: nickName ?? this.nickName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      upiId: upiId ?? this.upiId,
      phone: phone ?? this.phone,
      linkedPartyId: linkedPartyId ?? this.linkedPartyId,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (beneficiaryName.present) {
      map['beneficiary_name'] = Variable<String>(beneficiaryName.value);
    }
    if (nickName.present) {
      map['nick_name'] = Variable<String>(nickName.value);
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (ifscCode.present) {
      map['ifsc_code'] = Variable<String>(ifscCode.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (upiId.present) {
      map['upi_id'] = Variable<String>(upiId.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (linkedPartyId.present) {
      map['linked_party_id'] = Variable<String>(linkedPartyId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeneficiariesTableCompanion(')
          ..write('id: $id, ')
          ..write('beneficiaryName: $beneficiaryName, ')
          ..write('nickName: $nickName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('ifscCode: $ifscCode, ')
          ..write('bankName: $bankName, ')
          ..write('upiId: $upiId, ')
          ..write('phone: $phone, ')
          ..write('linkedPartyId: $linkedPartyId, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankPaymentsTableTable extends BankPaymentsTable
    with TableInfo<$BankPaymentsTableTable, BankPaymentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankPaymentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _beneficiaryIdMeta =
      const VerificationMeta('beneficiaryId');
  @override
  late final GeneratedColumn<String> beneficiaryId = GeneratedColumn<String>(
      'beneficiary_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES beneficiaries_table (id)'));
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 36),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts_table (id)'));
  static const VerificationMeta _receiverNameMeta =
      const VerificationMeta('receiverName');
  @override
  late final GeneratedColumn<String> receiverName = GeneratedColumn<String>(
      'receiver_name', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _receiverMobileMeta =
      const VerificationMeta('receiverMobile');
  @override
  late final GeneratedColumn<String> receiverMobile = GeneratedColumn<String>(
      'receiver_mobile', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _senderNameMeta =
      const VerificationMeta('senderName');
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
      'sender_name', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _paymentDateMeta =
      const VerificationMeta('paymentDate');
  @override
  late final GeneratedColumn<String> paymentDate = GeneratedColumn<String>(
      'payment_date', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 10),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _paymentTimeMeta =
      const VerificationMeta('paymentTime');
  @override
  late final GeneratedColumn<String> paymentTime = GeneratedColumn<String>(
      'payment_time', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 8),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _paymentChannelMeta =
      const VerificationMeta('paymentChannel');
  @override
  late final GeneratedColumn<String> paymentChannel = GeneratedColumn<String>(
      'payment_channel', aliasedName, false,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 20),
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('upi'));
  static const VerificationMeta _sourceAppMeta =
      const VerificationMeta('sourceApp');
  @override
  late final GeneratedColumn<String> sourceApp = GeneratedColumn<String>(
      'source_app', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 30),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _utrReferenceMeta =
      const VerificationMeta('utrReference');
  @override
  late final GeneratedColumn<String> utrReference = GeneratedColumn<String>(
      'utr_reference', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _upiIdUsedMeta =
      const VerificationMeta('upiIdUsed');
  @override
  late final GeneratedColumn<String> upiIdUsed = GeneratedColumn<String>(
      'upi_id_used', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 150),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _screenshotPathMeta =
      const VerificationMeta('screenshotPath');
  @override
  late final GeneratedColumn<String> screenshotPath = GeneratedColumn<String>(
      'screenshot_path', aliasedName, true,
      additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 500),
      type: DriftSqlType.string,
      requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        beneficiaryId,
        contactId,
        receiverName,
        receiverMobile,
        senderName,
        amount,
        paymentDate,
        paymentTime,
        status,
        paymentChannel,
        sourceApp,
        utrReference,
        upiIdUsed,
        screenshotPath,
        notes,
        createdAt,
        updatedAt,
        syncedAt,
        isDeleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank_payments_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<BankPaymentsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('beneficiary_id')) {
      context.handle(
          _beneficiaryIdMeta,
          beneficiaryId.isAcceptableOrUnknown(
              data['beneficiary_id']!, _beneficiaryIdMeta));
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    }
    if (data.containsKey('receiver_name')) {
      context.handle(
          _receiverNameMeta,
          receiverName.isAcceptableOrUnknown(
              data['receiver_name']!, _receiverNameMeta));
    }
    if (data.containsKey('receiver_mobile')) {
      context.handle(
          _receiverMobileMeta,
          receiverMobile.isAcceptableOrUnknown(
              data['receiver_mobile']!, _receiverMobileMeta));
    }
    if (data.containsKey('sender_name')) {
      context.handle(
          _senderNameMeta,
          senderName.isAcceptableOrUnknown(
              data['sender_name']!, _senderNameMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('payment_date')) {
      context.handle(
          _paymentDateMeta,
          paymentDate.isAcceptableOrUnknown(
              data['payment_date']!, _paymentDateMeta));
    } else if (isInserting) {
      context.missing(_paymentDateMeta);
    }
    if (data.containsKey('payment_time')) {
      context.handle(
          _paymentTimeMeta,
          paymentTime.isAcceptableOrUnknown(
              data['payment_time']!, _paymentTimeMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('payment_channel')) {
      context.handle(
          _paymentChannelMeta,
          paymentChannel.isAcceptableOrUnknown(
              data['payment_channel']!, _paymentChannelMeta));
    }
    if (data.containsKey('source_app')) {
      context.handle(_sourceAppMeta,
          sourceApp.isAcceptableOrUnknown(data['source_app']!, _sourceAppMeta));
    }
    if (data.containsKey('utr_reference')) {
      context.handle(
          _utrReferenceMeta,
          utrReference.isAcceptableOrUnknown(
              data['utr_reference']!, _utrReferenceMeta));
    }
    if (data.containsKey('upi_id_used')) {
      context.handle(
          _upiIdUsedMeta,
          upiIdUsed.isAcceptableOrUnknown(
              data['upi_id_used']!, _upiIdUsedMeta));
    }
    if (data.containsKey('screenshot_path')) {
      context.handle(
          _screenshotPathMeta,
          screenshotPath.isAcceptableOrUnknown(
              data['screenshot_path']!, _screenshotPathMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BankPaymentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankPaymentsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      beneficiaryId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}beneficiary_id']),
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id']),
      receiverName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receiver_name']),
      receiverMobile: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receiver_mobile']),
      senderName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender_name']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      paymentDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_date'])!,
      paymentTime: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_time']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      paymentChannel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}payment_channel'])!,
      sourceApp: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_app']),
      utrReference: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}utr_reference']),
      upiIdUsed: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upi_id_used']),
      screenshotPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}screenshot_path']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
    );
  }

  @override
  $BankPaymentsTableTable createAlias(String alias) {
    return $BankPaymentsTableTable(attachedDatabase, alias);
  }
}

class BankPaymentsTableData extends DataClass
    implements Insertable<BankPaymentsTableData> {
  final String id;
  final String? beneficiaryId;
  final String? contactId;
  final String? receiverName;
  final String? receiverMobile;
  final String? senderName;
  final double amount;
  final String paymentDate;
  final String? paymentTime;
  final String status;
  final String paymentChannel;
  final String? sourceApp;
  final String? utrReference;
  final String? upiIdUsed;
  final String? screenshotPath;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  final String? syncedAt;
  final bool isDeleted;
  const BankPaymentsTableData(
      {required this.id,
      this.beneficiaryId,
      this.contactId,
      this.receiverName,
      this.receiverMobile,
      this.senderName,
      required this.amount,
      required this.paymentDate,
      this.paymentTime,
      required this.status,
      required this.paymentChannel,
      this.sourceApp,
      this.utrReference,
      this.upiIdUsed,
      this.screenshotPath,
      this.notes,
      required this.createdAt,
      required this.updatedAt,
      this.syncedAt,
      required this.isDeleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || beneficiaryId != null) {
      map['beneficiary_id'] = Variable<String>(beneficiaryId);
    }
    if (!nullToAbsent || contactId != null) {
      map['contact_id'] = Variable<String>(contactId);
    }
    if (!nullToAbsent || receiverName != null) {
      map['receiver_name'] = Variable<String>(receiverName);
    }
    if (!nullToAbsent || receiverMobile != null) {
      map['receiver_mobile'] = Variable<String>(receiverMobile);
    }
    if (!nullToAbsent || senderName != null) {
      map['sender_name'] = Variable<String>(senderName);
    }
    map['amount'] = Variable<double>(amount);
    map['payment_date'] = Variable<String>(paymentDate);
    if (!nullToAbsent || paymentTime != null) {
      map['payment_time'] = Variable<String>(paymentTime);
    }
    map['status'] = Variable<String>(status);
    map['payment_channel'] = Variable<String>(paymentChannel);
    if (!nullToAbsent || sourceApp != null) {
      map['source_app'] = Variable<String>(sourceApp);
    }
    if (!nullToAbsent || utrReference != null) {
      map['utr_reference'] = Variable<String>(utrReference);
    }
    if (!nullToAbsent || upiIdUsed != null) {
      map['upi_id_used'] = Variable<String>(upiIdUsed);
    }
    if (!nullToAbsent || screenshotPath != null) {
      map['screenshot_path'] = Variable<String>(screenshotPath);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<String>(syncedAt);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  BankPaymentsTableCompanion toCompanion(bool nullToAbsent) {
    return BankPaymentsTableCompanion(
      id: Value(id),
      beneficiaryId: beneficiaryId == null && nullToAbsent
          ? const Value.absent()
          : Value(beneficiaryId),
      contactId: contactId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactId),
      receiverName: receiverName == null && nullToAbsent
          ? const Value.absent()
          : Value(receiverName),
      receiverMobile: receiverMobile == null && nullToAbsent
          ? const Value.absent()
          : Value(receiverMobile),
      senderName: senderName == null && nullToAbsent
          ? const Value.absent()
          : Value(senderName),
      amount: Value(amount),
      paymentDate: Value(paymentDate),
      paymentTime: paymentTime == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentTime),
      status: Value(status),
      paymentChannel: Value(paymentChannel),
      sourceApp: sourceApp == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceApp),
      utrReference: utrReference == null && nullToAbsent
          ? const Value.absent()
          : Value(utrReference),
      upiIdUsed: upiIdUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(upiIdUsed),
      screenshotPath: screenshotPath == null && nullToAbsent
          ? const Value.absent()
          : Value(screenshotPath),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      isDeleted: Value(isDeleted),
    );
  }

  factory BankPaymentsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankPaymentsTableData(
      id: serializer.fromJson<String>(json['id']),
      beneficiaryId: serializer.fromJson<String?>(json['beneficiaryId']),
      contactId: serializer.fromJson<String?>(json['contactId']),
      receiverName: serializer.fromJson<String?>(json['receiverName']),
      receiverMobile: serializer.fromJson<String?>(json['receiverMobile']),
      senderName: serializer.fromJson<String?>(json['senderName']),
      amount: serializer.fromJson<double>(json['amount']),
      paymentDate: serializer.fromJson<String>(json['paymentDate']),
      paymentTime: serializer.fromJson<String?>(json['paymentTime']),
      status: serializer.fromJson<String>(json['status']),
      paymentChannel: serializer.fromJson<String>(json['paymentChannel']),
      sourceApp: serializer.fromJson<String?>(json['sourceApp']),
      utrReference: serializer.fromJson<String?>(json['utrReference']),
      upiIdUsed: serializer.fromJson<String?>(json['upiIdUsed']),
      screenshotPath: serializer.fromJson<String?>(json['screenshotPath']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      syncedAt: serializer.fromJson<String?>(json['syncedAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'beneficiaryId': serializer.toJson<String?>(beneficiaryId),
      'contactId': serializer.toJson<String?>(contactId),
      'receiverName': serializer.toJson<String?>(receiverName),
      'receiverMobile': serializer.toJson<String?>(receiverMobile),
      'senderName': serializer.toJson<String?>(senderName),
      'amount': serializer.toJson<double>(amount),
      'paymentDate': serializer.toJson<String>(paymentDate),
      'paymentTime': serializer.toJson<String?>(paymentTime),
      'status': serializer.toJson<String>(status),
      'paymentChannel': serializer.toJson<String>(paymentChannel),
      'sourceApp': serializer.toJson<String?>(sourceApp),
      'utrReference': serializer.toJson<String?>(utrReference),
      'upiIdUsed': serializer.toJson<String?>(upiIdUsed),
      'screenshotPath': serializer.toJson<String?>(screenshotPath),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'syncedAt': serializer.toJson<String?>(syncedAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  BankPaymentsTableData copyWith(
          {String? id,
          Value<String?> beneficiaryId = const Value.absent(),
          Value<String?> contactId = const Value.absent(),
          Value<String?> receiverName = const Value.absent(),
          Value<String?> receiverMobile = const Value.absent(),
          Value<String?> senderName = const Value.absent(),
          double? amount,
          String? paymentDate,
          Value<String?> paymentTime = const Value.absent(),
          String? status,
          String? paymentChannel,
          Value<String?> sourceApp = const Value.absent(),
          Value<String?> utrReference = const Value.absent(),
          Value<String?> upiIdUsed = const Value.absent(),
          Value<String?> screenshotPath = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt,
          String? updatedAt,
          Value<String?> syncedAt = const Value.absent(),
          bool? isDeleted}) =>
      BankPaymentsTableData(
        id: id ?? this.id,
        beneficiaryId:
            beneficiaryId.present ? beneficiaryId.value : this.beneficiaryId,
        contactId: contactId.present ? contactId.value : this.contactId,
        receiverName:
            receiverName.present ? receiverName.value : this.receiverName,
        receiverMobile:
            receiverMobile.present ? receiverMobile.value : this.receiverMobile,
        senderName: senderName.present ? senderName.value : this.senderName,
        amount: amount ?? this.amount,
        paymentDate: paymentDate ?? this.paymentDate,
        paymentTime: paymentTime.present ? paymentTime.value : this.paymentTime,
        status: status ?? this.status,
        paymentChannel: paymentChannel ?? this.paymentChannel,
        sourceApp: sourceApp.present ? sourceApp.value : this.sourceApp,
        utrReference:
            utrReference.present ? utrReference.value : this.utrReference,
        upiIdUsed: upiIdUsed.present ? upiIdUsed.value : this.upiIdUsed,
        screenshotPath:
            screenshotPath.present ? screenshotPath.value : this.screenshotPath,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
        isDeleted: isDeleted ?? this.isDeleted,
      );
  BankPaymentsTableData copyWithCompanion(BankPaymentsTableCompanion data) {
    return BankPaymentsTableData(
      id: data.id.present ? data.id.value : this.id,
      beneficiaryId: data.beneficiaryId.present
          ? data.beneficiaryId.value
          : this.beneficiaryId,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      receiverName: data.receiverName.present
          ? data.receiverName.value
          : this.receiverName,
      receiverMobile: data.receiverMobile.present
          ? data.receiverMobile.value
          : this.receiverMobile,
      senderName:
          data.senderName.present ? data.senderName.value : this.senderName,
      amount: data.amount.present ? data.amount.value : this.amount,
      paymentDate:
          data.paymentDate.present ? data.paymentDate.value : this.paymentDate,
      paymentTime:
          data.paymentTime.present ? data.paymentTime.value : this.paymentTime,
      status: data.status.present ? data.status.value : this.status,
      paymentChannel: data.paymentChannel.present
          ? data.paymentChannel.value
          : this.paymentChannel,
      sourceApp: data.sourceApp.present ? data.sourceApp.value : this.sourceApp,
      utrReference: data.utrReference.present
          ? data.utrReference.value
          : this.utrReference,
      upiIdUsed: data.upiIdUsed.present ? data.upiIdUsed.value : this.upiIdUsed,
      screenshotPath: data.screenshotPath.present
          ? data.screenshotPath.value
          : this.screenshotPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankPaymentsTableData(')
          ..write('id: $id, ')
          ..write('beneficiaryId: $beneficiaryId, ')
          ..write('contactId: $contactId, ')
          ..write('receiverName: $receiverName, ')
          ..write('receiverMobile: $receiverMobile, ')
          ..write('senderName: $senderName, ')
          ..write('amount: $amount, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('paymentTime: $paymentTime, ')
          ..write('status: $status, ')
          ..write('paymentChannel: $paymentChannel, ')
          ..write('sourceApp: $sourceApp, ')
          ..write('utrReference: $utrReference, ')
          ..write('upiIdUsed: $upiIdUsed, ')
          ..write('screenshotPath: $screenshotPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      beneficiaryId,
      contactId,
      receiverName,
      receiverMobile,
      senderName,
      amount,
      paymentDate,
      paymentTime,
      status,
      paymentChannel,
      sourceApp,
      utrReference,
      upiIdUsed,
      screenshotPath,
      notes,
      createdAt,
      updatedAt,
      syncedAt,
      isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankPaymentsTableData &&
          other.id == this.id &&
          other.beneficiaryId == this.beneficiaryId &&
          other.contactId == this.contactId &&
          other.receiverName == this.receiverName &&
          other.receiverMobile == this.receiverMobile &&
          other.senderName == this.senderName &&
          other.amount == this.amount &&
          other.paymentDate == this.paymentDate &&
          other.paymentTime == this.paymentTime &&
          other.status == this.status &&
          other.paymentChannel == this.paymentChannel &&
          other.sourceApp == this.sourceApp &&
          other.utrReference == this.utrReference &&
          other.upiIdUsed == this.upiIdUsed &&
          other.screenshotPath == this.screenshotPath &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncedAt == this.syncedAt &&
          other.isDeleted == this.isDeleted);
}

class BankPaymentsTableCompanion
    extends UpdateCompanion<BankPaymentsTableData> {
  final Value<String> id;
  final Value<String?> beneficiaryId;
  final Value<String?> contactId;
  final Value<String?> receiverName;
  final Value<String?> receiverMobile;
  final Value<String?> senderName;
  final Value<double> amount;
  final Value<String> paymentDate;
  final Value<String?> paymentTime;
  final Value<String> status;
  final Value<String> paymentChannel;
  final Value<String?> sourceApp;
  final Value<String?> utrReference;
  final Value<String?> upiIdUsed;
  final Value<String?> screenshotPath;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> syncedAt;
  final Value<bool> isDeleted;
  final Value<int> rowid;
  const BankPaymentsTableCompanion({
    this.id = const Value.absent(),
    this.beneficiaryId = const Value.absent(),
    this.contactId = const Value.absent(),
    this.receiverName = const Value.absent(),
    this.receiverMobile = const Value.absent(),
    this.senderName = const Value.absent(),
    this.amount = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.paymentTime = const Value.absent(),
    this.status = const Value.absent(),
    this.paymentChannel = const Value.absent(),
    this.sourceApp = const Value.absent(),
    this.utrReference = const Value.absent(),
    this.upiIdUsed = const Value.absent(),
    this.screenshotPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankPaymentsTableCompanion.insert({
    required String id,
    this.beneficiaryId = const Value.absent(),
    this.contactId = const Value.absent(),
    this.receiverName = const Value.absent(),
    this.receiverMobile = const Value.absent(),
    this.senderName = const Value.absent(),
    required double amount,
    required String paymentDate,
    this.paymentTime = const Value.absent(),
    this.status = const Value.absent(),
    this.paymentChannel = const Value.absent(),
    this.sourceApp = const Value.absent(),
    this.utrReference = const Value.absent(),
    this.upiIdUsed = const Value.absent(),
    this.screenshotPath = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.syncedAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        amount = Value(amount),
        paymentDate = Value(paymentDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BankPaymentsTableData> custom({
    Expression<String>? id,
    Expression<String>? beneficiaryId,
    Expression<String>? contactId,
    Expression<String>? receiverName,
    Expression<String>? receiverMobile,
    Expression<String>? senderName,
    Expression<double>? amount,
    Expression<String>? paymentDate,
    Expression<String>? paymentTime,
    Expression<String>? status,
    Expression<String>? paymentChannel,
    Expression<String>? sourceApp,
    Expression<String>? utrReference,
    Expression<String>? upiIdUsed,
    Expression<String>? screenshotPath,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? syncedAt,
    Expression<bool>? isDeleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beneficiaryId != null) 'beneficiary_id': beneficiaryId,
      if (contactId != null) 'contact_id': contactId,
      if (receiverName != null) 'receiver_name': receiverName,
      if (receiverMobile != null) 'receiver_mobile': receiverMobile,
      if (senderName != null) 'sender_name': senderName,
      if (amount != null) 'amount': amount,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (paymentTime != null) 'payment_time': paymentTime,
      if (status != null) 'status': status,
      if (paymentChannel != null) 'payment_channel': paymentChannel,
      if (sourceApp != null) 'source_app': sourceApp,
      if (utrReference != null) 'utr_reference': utrReference,
      if (upiIdUsed != null) 'upi_id_used': upiIdUsed,
      if (screenshotPath != null) 'screenshot_path': screenshotPath,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankPaymentsTableCompanion copyWith(
      {Value<String>? id,
      Value<String?>? beneficiaryId,
      Value<String?>? contactId,
      Value<String?>? receiverName,
      Value<String?>? receiverMobile,
      Value<String?>? senderName,
      Value<double>? amount,
      Value<String>? paymentDate,
      Value<String?>? paymentTime,
      Value<String>? status,
      Value<String>? paymentChannel,
      Value<String?>? sourceApp,
      Value<String?>? utrReference,
      Value<String?>? upiIdUsed,
      Value<String?>? screenshotPath,
      Value<String?>? notes,
      Value<String>? createdAt,
      Value<String>? updatedAt,
      Value<String?>? syncedAt,
      Value<bool>? isDeleted,
      Value<int>? rowid}) {
    return BankPaymentsTableCompanion(
      id: id ?? this.id,
      beneficiaryId: beneficiaryId ?? this.beneficiaryId,
      contactId: contactId ?? this.contactId,
      receiverName: receiverName ?? this.receiverName,
      receiverMobile: receiverMobile ?? this.receiverMobile,
      senderName: senderName ?? this.senderName,
      amount: amount ?? this.amount,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentTime: paymentTime ?? this.paymentTime,
      status: status ?? this.status,
      paymentChannel: paymentChannel ?? this.paymentChannel,
      sourceApp: sourceApp ?? this.sourceApp,
      utrReference: utrReference ?? this.utrReference,
      upiIdUsed: upiIdUsed ?? this.upiIdUsed,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (beneficiaryId.present) {
      map['beneficiary_id'] = Variable<String>(beneficiaryId.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (receiverName.present) {
      map['receiver_name'] = Variable<String>(receiverName.value);
    }
    if (receiverMobile.present) {
      map['receiver_mobile'] = Variable<String>(receiverMobile.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(paymentDate.value);
    }
    if (paymentTime.present) {
      map['payment_time'] = Variable<String>(paymentTime.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (paymentChannel.present) {
      map['payment_channel'] = Variable<String>(paymentChannel.value);
    }
    if (sourceApp.present) {
      map['source_app'] = Variable<String>(sourceApp.value);
    }
    if (utrReference.present) {
      map['utr_reference'] = Variable<String>(utrReference.value);
    }
    if (upiIdUsed.present) {
      map['upi_id_used'] = Variable<String>(upiIdUsed.value);
    }
    if (screenshotPath.present) {
      map['screenshot_path'] = Variable<String>(screenshotPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankPaymentsTableCompanion(')
          ..write('id: $id, ')
          ..write('beneficiaryId: $beneficiaryId, ')
          ..write('contactId: $contactId, ')
          ..write('receiverName: $receiverName, ')
          ..write('receiverMobile: $receiverMobile, ')
          ..write('senderName: $senderName, ')
          ..write('amount: $amount, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('paymentTime: $paymentTime, ')
          ..write('status: $status, ')
          ..write('paymentChannel: $paymentChannel, ')
          ..write('sourceApp: $sourceApp, ')
          ..write('utrReference: $utrReference, ')
          ..write('upiIdUsed: $upiIdUsed, ')
          ..write('screenshotPath: $screenshotPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $PartiesTableTable partiesTable = $PartiesTableTable(this);
  late final $TransactionsTableTable transactionsTable =
      $TransactionsTableTable(this);
  late final $BagMovementsTableTable bagMovementsTable =
      $BagMovementsTableTable(this);
  late final $SyncQueueTableTable syncQueueTable = $SyncQueueTableTable(this);
  late final $EmployeesTableTable employeesTable = $EmployeesTableTable(this);
  late final $AttendancesTableTable attendancesTable =
      $AttendancesTableTable(this);
  late final $EmployeePaymentsTableTable employeePaymentsTable =
      $EmployeePaymentsTableTable(this);
  late final $ContactsTableTable contactsTable = $ContactsTableTable(this);
  late final $BeneficiariesTableTable beneficiariesTable =
      $BeneficiariesTableTable(this);
  late final $BankPaymentsTableTable bankPaymentsTable =
      $BankPaymentsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        partiesTable,
        transactionsTable,
        bagMovementsTable,
        syncQueueTable,
        employeesTable,
        attendancesTable,
        employeePaymentsTable,
        contactsTable,
        beneficiariesTable,
        bankPaymentsTable
      ];
}

typedef $$PartiesTableTableCreateCompanionBuilder = PartiesTableCompanion
    Function({
  required String id,
  required String name,
  required String partyType,
  Value<String?> phone,
  Value<String?> village,
  Value<String?> notes,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});
typedef $$PartiesTableTableUpdateCompanionBuilder = PartiesTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> partyType,
  Value<String?> phone,
  Value<String?> village,
  Value<String?> notes,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});

class $$PartiesTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $PartiesTableTable,
    PartiesTableData,
    $$PartiesTableTableFilterComposer,
    $$PartiesTableTableOrderingComposer,
    $$PartiesTableTableCreateCompanionBuilder,
    $$PartiesTableTableUpdateCompanionBuilder> {
  $$PartiesTableTableTableManager(_$LocalDatabase db, $PartiesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$PartiesTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$PartiesTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> partyType = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> village = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PartiesTableCompanion(
            id: id,
            name: name,
            partyType: partyType,
            phone: phone,
            village: village,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String partyType,
            Value<String?> phone = const Value.absent(),
            Value<String?> village = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PartiesTableCompanion.insert(
            id: id,
            name: name,
            partyType: partyType,
            phone: phone,
            village: village,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
        ));
}

class $$PartiesTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $PartiesTableTable> {
  $$PartiesTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get partyType => $state.composableBuilder(
      column: $state.table.partyType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get village => $state.composableBuilder(
      column: $state.table.village,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter transactionsTableRefs(
      ComposableFilter Function($$TransactionsTableTableFilterComposer f) f) {
    final $$TransactionsTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.transactionsTable,
            getReferencedColumn: (t) => t.partyId,
            builder: (joinBuilder, parentComposers) =>
                $$TransactionsTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.transactionsTable,
                    joinBuilder,
                    parentComposers)));
    return f(composer);
  }

  ComposableFilter bagMovementsTableRefs(
      ComposableFilter Function($$BagMovementsTableTableFilterComposer f) f) {
    final $$BagMovementsTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.bagMovementsTable,
            getReferencedColumn: (t) => t.partyId,
            builder: (joinBuilder, parentComposers) =>
                $$BagMovementsTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.bagMovementsTable,
                    joinBuilder,
                    parentComposers)));
    return f(composer);
  }
}

class $$PartiesTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $PartiesTableTable> {
  $$PartiesTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get partyType => $state.composableBuilder(
      column: $state.table.partyType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get village => $state.composableBuilder(
      column: $state.table.village,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$TransactionsTableTableCreateCompanionBuilder
    = TransactionsTableCompanion Function({
  required String id,
  required String partyId,
  required String txnType,
  Value<String?> commodity,
  Value<double?> quantityKg,
  Value<double?> ratePerKg,
  required double amount,
  required String direction,
  Value<String> paymentMode,
  Value<String?> notes,
  Value<String?> voiceRaw,
  required String entryDate,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$TransactionsTableTableUpdateCompanionBuilder
    = TransactionsTableCompanion Function({
  Value<String> id,
  Value<String> partyId,
  Value<String> txnType,
  Value<String?> commodity,
  Value<double?> quantityKg,
  Value<double?> ratePerKg,
  Value<double> amount,
  Value<String> direction,
  Value<String> paymentMode,
  Value<String?> notes,
  Value<String?> voiceRaw,
  Value<String> entryDate,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$TransactionsTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $TransactionsTableTable,
    TransactionsTableData,
    $$TransactionsTableTableFilterComposer,
    $$TransactionsTableTableOrderingComposer,
    $$TransactionsTableTableCreateCompanionBuilder,
    $$TransactionsTableTableUpdateCompanionBuilder> {
  $$TransactionsTableTableTableManager(
      _$LocalDatabase db, $TransactionsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$TransactionsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer: $$TransactionsTableTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> partyId = const Value.absent(),
            Value<String> txnType = const Value.absent(),
            Value<String?> commodity = const Value.absent(),
            Value<double?> quantityKg = const Value.absent(),
            Value<double?> ratePerKg = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> direction = const Value.absent(),
            Value<String> paymentMode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            Value<String> entryDate = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsTableCompanion(
            id: id,
            partyId: partyId,
            txnType: txnType,
            commodity: commodity,
            quantityKg: quantityKg,
            ratePerKg: ratePerKg,
            amount: amount,
            direction: direction,
            paymentMode: paymentMode,
            notes: notes,
            voiceRaw: voiceRaw,
            entryDate: entryDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String partyId,
            required String txnType,
            Value<String?> commodity = const Value.absent(),
            Value<double?> quantityKg = const Value.absent(),
            Value<double?> ratePerKg = const Value.absent(),
            required double amount,
            required String direction,
            Value<String> paymentMode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            required String entryDate,
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsTableCompanion.insert(
            id: id,
            partyId: partyId,
            txnType: txnType,
            commodity: commodity,
            quantityKg: quantityKg,
            ratePerKg: ratePerKg,
            amount: amount,
            direction: direction,
            paymentMode: paymentMode,
            notes: notes,
            voiceRaw: voiceRaw,
            entryDate: entryDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
        ));
}

class $$TransactionsTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get txnType => $state.composableBuilder(
      column: $state.table.txnType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get commodity => $state.composableBuilder(
      column: $state.table.commodity,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get quantityKg => $state.composableBuilder(
      column: $state.table.quantityKg,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get ratePerKg => $state.composableBuilder(
      column: $state.table.ratePerKg,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get direction => $state.composableBuilder(
      column: $state.table.direction,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentMode => $state.composableBuilder(
      column: $state.table.paymentMode,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get entryDate => $state.composableBuilder(
      column: $state.table.entryDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$PartiesTableTableFilterComposer get partyId {
    final $$PartiesTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partyId,
        referencedTable: $state.db.partiesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$PartiesTableTableFilterComposer(ComposerState($state.db,
                $state.db.partiesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$TransactionsTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get txnType => $state.composableBuilder(
      column: $state.table.txnType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get commodity => $state.composableBuilder(
      column: $state.table.commodity,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get quantityKg => $state.composableBuilder(
      column: $state.table.quantityKg,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get ratePerKg => $state.composableBuilder(
      column: $state.table.ratePerKg,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get direction => $state.composableBuilder(
      column: $state.table.direction,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentMode => $state.composableBuilder(
      column: $state.table.paymentMode,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get entryDate => $state.composableBuilder(
      column: $state.table.entryDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$PartiesTableTableOrderingComposer get partyId {
    final $$PartiesTableTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partyId,
        referencedTable: $state.db.partiesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$PartiesTableTableOrderingComposer(ComposerState($state.db,
                $state.db.partiesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$BagMovementsTableTableCreateCompanionBuilder
    = BagMovementsTableCompanion Function({
  required String id,
  required String partyId,
  required String movement,
  required int quantity,
  Value<String?> linkedTxnId,
  Value<String?> notes,
  required String entryDate,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$BagMovementsTableTableUpdateCompanionBuilder
    = BagMovementsTableCompanion Function({
  Value<String> id,
  Value<String> partyId,
  Value<String> movement,
  Value<int> quantity,
  Value<String?> linkedTxnId,
  Value<String?> notes,
  Value<String> entryDate,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$BagMovementsTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $BagMovementsTableTable,
    BagMovementsTableData,
    $$BagMovementsTableTableFilterComposer,
    $$BagMovementsTableTableOrderingComposer,
    $$BagMovementsTableTableCreateCompanionBuilder,
    $$BagMovementsTableTableUpdateCompanionBuilder> {
  $$BagMovementsTableTableTableManager(
      _$LocalDatabase db, $BagMovementsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$BagMovementsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer: $$BagMovementsTableTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> partyId = const Value.absent(),
            Value<String> movement = const Value.absent(),
            Value<int> quantity = const Value.absent(),
            Value<String?> linkedTxnId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> entryDate = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BagMovementsTableCompanion(
            id: id,
            partyId: partyId,
            movement: movement,
            quantity: quantity,
            linkedTxnId: linkedTxnId,
            notes: notes,
            entryDate: entryDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String partyId,
            required String movement,
            required int quantity,
            Value<String?> linkedTxnId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String entryDate,
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BagMovementsTableCompanion.insert(
            id: id,
            partyId: partyId,
            movement: movement,
            quantity: quantity,
            linkedTxnId: linkedTxnId,
            notes: notes,
            entryDate: entryDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
        ));
}

class $$BagMovementsTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $BagMovementsTableTable> {
  $$BagMovementsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get movement => $state.composableBuilder(
      column: $state.table.movement,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get quantity => $state.composableBuilder(
      column: $state.table.quantity,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get linkedTxnId => $state.composableBuilder(
      column: $state.table.linkedTxnId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get entryDate => $state.composableBuilder(
      column: $state.table.entryDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$PartiesTableTableFilterComposer get partyId {
    final $$PartiesTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partyId,
        referencedTable: $state.db.partiesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$PartiesTableTableFilterComposer(ComposerState($state.db,
                $state.db.partiesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$BagMovementsTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $BagMovementsTableTable> {
  $$BagMovementsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get movement => $state.composableBuilder(
      column: $state.table.movement,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get quantity => $state.composableBuilder(
      column: $state.table.quantity,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get linkedTxnId => $state.composableBuilder(
      column: $state.table.linkedTxnId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get entryDate => $state.composableBuilder(
      column: $state.table.entryDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$PartiesTableTableOrderingComposer get partyId {
    final $$PartiesTableTableOrderingComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.partyId,
        referencedTable: $state.db.partiesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$PartiesTableTableOrderingComposer(ComposerState($state.db,
                $state.db.partiesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$SyncQueueTableTableCreateCompanionBuilder = SyncQueueTableCompanion
    Function({
  Value<int> id,
  required String entityType,
  required String entityId,
  required String operation,
  required String payload,
  Value<int> retryCount,
  required String createdAt,
});
typedef $$SyncQueueTableTableUpdateCompanionBuilder = SyncQueueTableCompanion
    Function({
  Value<int> id,
  Value<String> entityType,
  Value<String> entityId,
  Value<String> operation,
  Value<String> payload,
  Value<int> retryCount,
  Value<String> createdAt,
});

class $$SyncQueueTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $SyncQueueTableTable,
    SyncQueueTableData,
    $$SyncQueueTableTableFilterComposer,
    $$SyncQueueTableTableOrderingComposer,
    $$SyncQueueTableTableCreateCompanionBuilder,
    $$SyncQueueTableTableUpdateCompanionBuilder> {
  $$SyncQueueTableTableTableManager(
      _$LocalDatabase db, $SyncQueueTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$SyncQueueTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$SyncQueueTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
          }) =>
              SyncQueueTableCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            retryCount: retryCount,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entityType,
            required String entityId,
            required String operation,
            required String payload,
            Value<int> retryCount = const Value.absent(),
            required String createdAt,
          }) =>
              SyncQueueTableCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            operation: operation,
            payload: payload,
            retryCount: retryCount,
            createdAt: createdAt,
          ),
        ));
}

class $$SyncQueueTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get entityType => $state.composableBuilder(
      column: $state.table.entityType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get entityId => $state.composableBuilder(
      column: $state.table.entityId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get operation => $state.composableBuilder(
      column: $state.table.operation,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get payload => $state.composableBuilder(
      column: $state.table.payload,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get retryCount => $state.composableBuilder(
      column: $state.table.retryCount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$SyncQueueTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $SyncQueueTableTable> {
  $$SyncQueueTableTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get entityType => $state.composableBuilder(
      column: $state.table.entityType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get entityId => $state.composableBuilder(
      column: $state.table.entityId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get operation => $state.composableBuilder(
      column: $state.table.operation,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get payload => $state.composableBuilder(
      column: $state.table.payload,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get retryCount => $state.composableBuilder(
      column: $state.table.retryCount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$EmployeesTableTableCreateCompanionBuilder = EmployeesTableCompanion
    Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String?> email,
  Value<double> dailyWageRate,
  Value<String?> aadhaarNumber,
  Value<String?> address,
  required String joiningDate,
  Value<String> employeeType,
  Value<String?> teamGroup,
  Value<bool> isActive,
  Value<String?> leftDate,
  Value<String?> leaveReason,
  Value<bool> isDeleted,
  Value<String?> emergencyContact,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});
typedef $$EmployeesTableTableUpdateCompanionBuilder = EmployeesTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String?> email,
  Value<double> dailyWageRate,
  Value<String?> aadhaarNumber,
  Value<String?> address,
  Value<String> joiningDate,
  Value<String> employeeType,
  Value<String?> teamGroup,
  Value<bool> isActive,
  Value<String?> leftDate,
  Value<String?> leaveReason,
  Value<bool> isDeleted,
  Value<String?> emergencyContact,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});

class $$EmployeesTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $EmployeesTableTable,
    EmployeesTableData,
    $$EmployeesTableTableFilterComposer,
    $$EmployeesTableTableOrderingComposer,
    $$EmployeesTableTableCreateCompanionBuilder,
    $$EmployeesTableTableUpdateCompanionBuilder> {
  $$EmployeesTableTableTableManager(
      _$LocalDatabase db, $EmployeesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$EmployeesTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$EmployeesTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<double> dailyWageRate = const Value.absent(),
            Value<String?> aadhaarNumber = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String> joiningDate = const Value.absent(),
            Value<String> employeeType = const Value.absent(),
            Value<String?> teamGroup = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String?> leftDate = const Value.absent(),
            Value<String?> leaveReason = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> emergencyContact = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EmployeesTableCompanion(
            id: id,
            name: name,
            phone: phone,
            email: email,
            dailyWageRate: dailyWageRate,
            aadhaarNumber: aadhaarNumber,
            address: address,
            joiningDate: joiningDate,
            employeeType: employeeType,
            teamGroup: teamGroup,
            isActive: isActive,
            leftDate: leftDate,
            leaveReason: leaveReason,
            isDeleted: isDeleted,
            emergencyContact: emergencyContact,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<double> dailyWageRate = const Value.absent(),
            Value<String?> aadhaarNumber = const Value.absent(),
            Value<String?> address = const Value.absent(),
            required String joiningDate,
            Value<String> employeeType = const Value.absent(),
            Value<String?> teamGroup = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String?> leftDate = const Value.absent(),
            Value<String?> leaveReason = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> emergencyContact = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EmployeesTableCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            email: email,
            dailyWageRate: dailyWageRate,
            aadhaarNumber: aadhaarNumber,
            address: address,
            joiningDate: joiningDate,
            employeeType: employeeType,
            teamGroup: teamGroup,
            isActive: isActive,
            leftDate: leftDate,
            leaveReason: leaveReason,
            isDeleted: isDeleted,
            emergencyContact: emergencyContact,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
        ));
}

class $$EmployeesTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $EmployeesTableTable> {
  $$EmployeesTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get dailyWageRate => $state.composableBuilder(
      column: $state.table.dailyWageRate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get aadhaarNumber => $state.composableBuilder(
      column: $state.table.aadhaarNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get address => $state.composableBuilder(
      column: $state.table.address,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get joiningDate => $state.composableBuilder(
      column: $state.table.joiningDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get employeeType => $state.composableBuilder(
      column: $state.table.employeeType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get teamGroup => $state.composableBuilder(
      column: $state.table.teamGroup,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get leftDate => $state.composableBuilder(
      column: $state.table.leftDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get leaveReason => $state.composableBuilder(
      column: $state.table.leaveReason,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get emergencyContact => $state.composableBuilder(
      column: $state.table.emergencyContact,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter attendancesTableRefs(
      ComposableFilter Function($$AttendancesTableTableFilterComposer f) f) {
    final $$AttendancesTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.attendancesTable,
            getReferencedColumn: (t) => t.employeeId,
            builder: (joinBuilder, parentComposers) =>
                $$AttendancesTableTableFilterComposer(ComposerState($state.db,
                    $state.db.attendancesTable, joinBuilder, parentComposers)));
    return f(composer);
  }

  ComposableFilter employeePaymentsTableRefs(
      ComposableFilter Function($$EmployeePaymentsTableTableFilterComposer f)
          f) {
    final $$EmployeePaymentsTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.employeePaymentsTable,
            getReferencedColumn: (t) => t.employeeId,
            builder: (joinBuilder, parentComposers) =>
                $$EmployeePaymentsTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.employeePaymentsTable,
                    joinBuilder,
                    parentComposers)));
    return f(composer);
  }
}

class $$EmployeesTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $EmployeesTableTable> {
  $$EmployeesTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get dailyWageRate => $state.composableBuilder(
      column: $state.table.dailyWageRate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get aadhaarNumber => $state.composableBuilder(
      column: $state.table.aadhaarNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get address => $state.composableBuilder(
      column: $state.table.address,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get joiningDate => $state.composableBuilder(
      column: $state.table.joiningDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get employeeType => $state.composableBuilder(
      column: $state.table.employeeType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get teamGroup => $state.composableBuilder(
      column: $state.table.teamGroup,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get leftDate => $state.composableBuilder(
      column: $state.table.leftDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get leaveReason => $state.composableBuilder(
      column: $state.table.leaveReason,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get emergencyContact => $state.composableBuilder(
      column: $state.table.emergencyContact,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$AttendancesTableTableCreateCompanionBuilder
    = AttendancesTableCompanion Function({
  required String id,
  required String employeeId,
  required String attendanceDate,
  required String status,
  Value<String?> checkInTime,
  Value<String?> checkOutTime,
  Value<String?> absenceReason,
  Value<String?> voiceRaw,
  Value<double?> overtimeHours,
  Value<bool> notificationSent,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});
typedef $$AttendancesTableTableUpdateCompanionBuilder
    = AttendancesTableCompanion Function({
  Value<String> id,
  Value<String> employeeId,
  Value<String> attendanceDate,
  Value<String> status,
  Value<String?> checkInTime,
  Value<String?> checkOutTime,
  Value<String?> absenceReason,
  Value<String?> voiceRaw,
  Value<double?> overtimeHours,
  Value<bool> notificationSent,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});

class $$AttendancesTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $AttendancesTableTable,
    AttendancesTableData,
    $$AttendancesTableTableFilterComposer,
    $$AttendancesTableTableOrderingComposer,
    $$AttendancesTableTableCreateCompanionBuilder,
    $$AttendancesTableTableUpdateCompanionBuilder> {
  $$AttendancesTableTableTableManager(
      _$LocalDatabase db, $AttendancesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$AttendancesTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$AttendancesTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> employeeId = const Value.absent(),
            Value<String> attendanceDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> checkInTime = const Value.absent(),
            Value<String?> checkOutTime = const Value.absent(),
            Value<String?> absenceReason = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            Value<double?> overtimeHours = const Value.absent(),
            Value<bool> notificationSent = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendancesTableCompanion(
            id: id,
            employeeId: employeeId,
            attendanceDate: attendanceDate,
            status: status,
            checkInTime: checkInTime,
            checkOutTime: checkOutTime,
            absenceReason: absenceReason,
            voiceRaw: voiceRaw,
            overtimeHours: overtimeHours,
            notificationSent: notificationSent,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String employeeId,
            required String attendanceDate,
            required String status,
            Value<String?> checkInTime = const Value.absent(),
            Value<String?> checkOutTime = const Value.absent(),
            Value<String?> absenceReason = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            Value<double?> overtimeHours = const Value.absent(),
            Value<bool> notificationSent = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendancesTableCompanion.insert(
            id: id,
            employeeId: employeeId,
            attendanceDate: attendanceDate,
            status: status,
            checkInTime: checkInTime,
            checkOutTime: checkOutTime,
            absenceReason: absenceReason,
            voiceRaw: voiceRaw,
            overtimeHours: overtimeHours,
            notificationSent: notificationSent,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
        ));
}

class $$AttendancesTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $AttendancesTableTable> {
  $$AttendancesTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get attendanceDate => $state.composableBuilder(
      column: $state.table.attendanceDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get checkInTime => $state.composableBuilder(
      column: $state.table.checkInTime,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get checkOutTime => $state.composableBuilder(
      column: $state.table.checkOutTime,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get absenceReason => $state.composableBuilder(
      column: $state.table.absenceReason,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get overtimeHours => $state.composableBuilder(
      column: $state.table.overtimeHours,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get notificationSent => $state.composableBuilder(
      column: $state.table.notificationSent,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$EmployeesTableTableFilterComposer get employeeId {
    final $$EmployeesTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.employeeId,
        referencedTable: $state.db.employeesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$EmployeesTableTableFilterComposer(ComposerState($state.db,
                $state.db.employeesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$AttendancesTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $AttendancesTableTable> {
  $$AttendancesTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get attendanceDate => $state.composableBuilder(
      column: $state.table.attendanceDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get checkInTime => $state.composableBuilder(
      column: $state.table.checkInTime,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get checkOutTime => $state.composableBuilder(
      column: $state.table.checkOutTime,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get absenceReason => $state.composableBuilder(
      column: $state.table.absenceReason,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get overtimeHours => $state.composableBuilder(
      column: $state.table.overtimeHours,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get notificationSent => $state.composableBuilder(
      column: $state.table.notificationSent,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$EmployeesTableTableOrderingComposer get employeeId {
    final $$EmployeesTableTableOrderingComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.employeeId,
            referencedTable: $state.db.employeesTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder, parentComposers) =>
                $$EmployeesTableTableOrderingComposer(ComposerState($state.db,
                    $state.db.employeesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$EmployeePaymentsTableTableCreateCompanionBuilder
    = EmployeePaymentsTableCompanion Function({
  required String id,
  required String employeeId,
  required String paymentDate,
  required double amount,
  required String paymentMode,
  required String paymentType,
  Value<String?> referenceNumber,
  Value<String?> notes,
  Value<String?> voiceRaw,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});
typedef $$EmployeePaymentsTableTableUpdateCompanionBuilder
    = EmployeePaymentsTableCompanion Function({
  Value<String> id,
  Value<String> employeeId,
  Value<String> paymentDate,
  Value<double> amount,
  Value<String> paymentMode,
  Value<String> paymentType,
  Value<String?> referenceNumber,
  Value<String?> notes,
  Value<String?> voiceRaw,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<int> rowid,
});

class $$EmployeePaymentsTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $EmployeePaymentsTableTable,
    EmployeePaymentsTableData,
    $$EmployeePaymentsTableTableFilterComposer,
    $$EmployeePaymentsTableTableOrderingComposer,
    $$EmployeePaymentsTableTableCreateCompanionBuilder,
    $$EmployeePaymentsTableTableUpdateCompanionBuilder> {
  $$EmployeePaymentsTableTableTableManager(
      _$LocalDatabase db, $EmployeePaymentsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer: $$EmployeePaymentsTableTableFilterComposer(
              ComposerState(db, table)),
          orderingComposer: $$EmployeePaymentsTableTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> employeeId = const Value.absent(),
            Value<String> paymentDate = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> paymentMode = const Value.absent(),
            Value<String> paymentType = const Value.absent(),
            Value<String?> referenceNumber = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EmployeePaymentsTableCompanion(
            id: id,
            employeeId: employeeId,
            paymentDate: paymentDate,
            amount: amount,
            paymentMode: paymentMode,
            paymentType: paymentType,
            referenceNumber: referenceNumber,
            notes: notes,
            voiceRaw: voiceRaw,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String employeeId,
            required String paymentDate,
            required double amount,
            required String paymentMode,
            required String paymentType,
            Value<String?> referenceNumber = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voiceRaw = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EmployeePaymentsTableCompanion.insert(
            id: id,
            employeeId: employeeId,
            paymentDate: paymentDate,
            amount: amount,
            paymentMode: paymentMode,
            paymentType: paymentType,
            referenceNumber: referenceNumber,
            notes: notes,
            voiceRaw: voiceRaw,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
        ));
}

class $$EmployeePaymentsTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $EmployeePaymentsTableTable> {
  $$EmployeePaymentsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentDate => $state.composableBuilder(
      column: $state.table.paymentDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentMode => $state.composableBuilder(
      column: $state.table.paymentMode,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentType => $state.composableBuilder(
      column: $state.table.paymentType,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get referenceNumber => $state.composableBuilder(
      column: $state.table.referenceNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$EmployeesTableTableFilterComposer get employeeId {
    final $$EmployeesTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.employeeId,
        referencedTable: $state.db.employeesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$EmployeesTableTableFilterComposer(ComposerState($state.db,
                $state.db.employeesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$EmployeePaymentsTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $EmployeePaymentsTableTable> {
  $$EmployeePaymentsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentDate => $state.composableBuilder(
      column: $state.table.paymentDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentMode => $state.composableBuilder(
      column: $state.table.paymentMode,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentType => $state.composableBuilder(
      column: $state.table.paymentType,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get referenceNumber => $state.composableBuilder(
      column: $state.table.referenceNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get voiceRaw => $state.composableBuilder(
      column: $state.table.voiceRaw,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$EmployeesTableTableOrderingComposer get employeeId {
    final $$EmployeesTableTableOrderingComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.employeeId,
            referencedTable: $state.db.employeesTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder, parentComposers) =>
                $$EmployeesTableTableOrderingComposer(ComposerState($state.db,
                    $state.db.employeesTable, joinBuilder, parentComposers)));
    return composer;
  }
}

typedef $$ContactsTableTableCreateCompanionBuilder = ContactsTableCompanion
    Function({
  required String id,
  required String name,
  required String phone,
  Value<String?> altPhone,
  Value<String?> organization,
  Value<String?> upiId,
  Value<String?> linkedBeneficiaryId,
  Value<String?> linkedPartyId,
  Value<String?> notes,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$ContactsTableTableUpdateCompanionBuilder = ContactsTableCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> phone,
  Value<String?> altPhone,
  Value<String?> organization,
  Value<String?> upiId,
  Value<String?> linkedBeneficiaryId,
  Value<String?> linkedPartyId,
  Value<String?> notes,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$ContactsTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $ContactsTableTable,
    ContactsTableData,
    $$ContactsTableTableFilterComposer,
    $$ContactsTableTableOrderingComposer,
    $$ContactsTableTableCreateCompanionBuilder,
    $$ContactsTableTableUpdateCompanionBuilder> {
  $$ContactsTableTableTableManager(
      _$LocalDatabase db, $ContactsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$ContactsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$ContactsTableTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> phone = const Value.absent(),
            Value<String?> altPhone = const Value.absent(),
            Value<String?> organization = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> linkedBeneficiaryId = const Value.absent(),
            Value<String?> linkedPartyId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsTableCompanion(
            id: id,
            name: name,
            phone: phone,
            altPhone: altPhone,
            organization: organization,
            upiId: upiId,
            linkedBeneficiaryId: linkedBeneficiaryId,
            linkedPartyId: linkedPartyId,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String phone,
            Value<String?> altPhone = const Value.absent(),
            Value<String?> organization = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> linkedBeneficiaryId = const Value.absent(),
            Value<String?> linkedPartyId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsTableCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            altPhone: altPhone,
            organization: organization,
            upiId: upiId,
            linkedBeneficiaryId: linkedBeneficiaryId,
            linkedPartyId: linkedPartyId,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
        ));
}

class $$ContactsTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $ContactsTableTable> {
  $$ContactsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get altPhone => $state.composableBuilder(
      column: $state.table.altPhone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get organization => $state.composableBuilder(
      column: $state.table.organization,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get upiId => $state.composableBuilder(
      column: $state.table.upiId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get linkedBeneficiaryId => $state.composableBuilder(
      column: $state.table.linkedBeneficiaryId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get linkedPartyId => $state.composableBuilder(
      column: $state.table.linkedPartyId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter bankPaymentsTableRefs(
      ComposableFilter Function($$BankPaymentsTableTableFilterComposer f) f) {
    final $$BankPaymentsTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.bankPaymentsTable,
            getReferencedColumn: (t) => t.contactId,
            builder: (joinBuilder, parentComposers) =>
                $$BankPaymentsTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.bankPaymentsTable,
                    joinBuilder,
                    parentComposers)));
    return f(composer);
  }
}

class $$ContactsTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $ContactsTableTable> {
  $$ContactsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get altPhone => $state.composableBuilder(
      column: $state.table.altPhone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get organization => $state.composableBuilder(
      column: $state.table.organization,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get upiId => $state.composableBuilder(
      column: $state.table.upiId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get linkedBeneficiaryId => $state.composableBuilder(
      column: $state.table.linkedBeneficiaryId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get linkedPartyId => $state.composableBuilder(
      column: $state.table.linkedPartyId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$BeneficiariesTableTableCreateCompanionBuilder
    = BeneficiariesTableCompanion Function({
  required String id,
  required String beneficiaryName,
  required String nickName,
  required String accountNumber,
  Value<String?> ifscCode,
  Value<String?> bankName,
  Value<String?> upiId,
  Value<String?> phone,
  Value<String?> linkedPartyId,
  Value<String?> notes,
  Value<bool> isActive,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$BeneficiariesTableTableUpdateCompanionBuilder
    = BeneficiariesTableCompanion Function({
  Value<String> id,
  Value<String> beneficiaryName,
  Value<String> nickName,
  Value<String> accountNumber,
  Value<String?> ifscCode,
  Value<String?> bankName,
  Value<String?> upiId,
  Value<String?> phone,
  Value<String?> linkedPartyId,
  Value<String?> notes,
  Value<bool> isActive,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$BeneficiariesTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $BeneficiariesTableTable,
    BeneficiariesTableData,
    $$BeneficiariesTableTableFilterComposer,
    $$BeneficiariesTableTableOrderingComposer,
    $$BeneficiariesTableTableCreateCompanionBuilder,
    $$BeneficiariesTableTableUpdateCompanionBuilder> {
  $$BeneficiariesTableTableTableManager(
      _$LocalDatabase db, $BeneficiariesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$BeneficiariesTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer: $$BeneficiariesTableTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> beneficiaryName = const Value.absent(),
            Value<String> nickName = const Value.absent(),
            Value<String> accountNumber = const Value.absent(),
            Value<String?> ifscCode = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> linkedPartyId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BeneficiariesTableCompanion(
            id: id,
            beneficiaryName: beneficiaryName,
            nickName: nickName,
            accountNumber: accountNumber,
            ifscCode: ifscCode,
            bankName: bankName,
            upiId: upiId,
            phone: phone,
            linkedPartyId: linkedPartyId,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String beneficiaryName,
            required String nickName,
            required String accountNumber,
            Value<String?> ifscCode = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> linkedPartyId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BeneficiariesTableCompanion.insert(
            id: id,
            beneficiaryName: beneficiaryName,
            nickName: nickName,
            accountNumber: accountNumber,
            ifscCode: ifscCode,
            bankName: bankName,
            upiId: upiId,
            phone: phone,
            linkedPartyId: linkedPartyId,
            notes: notes,
            isActive: isActive,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
        ));
}

class $$BeneficiariesTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $BeneficiariesTableTable> {
  $$BeneficiariesTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get beneficiaryName => $state.composableBuilder(
      column: $state.table.beneficiaryName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get nickName => $state.composableBuilder(
      column: $state.table.nickName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get accountNumber => $state.composableBuilder(
      column: $state.table.accountNumber,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get ifscCode => $state.composableBuilder(
      column: $state.table.ifscCode,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get bankName => $state.composableBuilder(
      column: $state.table.bankName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get upiId => $state.composableBuilder(
      column: $state.table.upiId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get linkedPartyId => $state.composableBuilder(
      column: $state.table.linkedPartyId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ComposableFilter bankPaymentsTableRefs(
      ComposableFilter Function($$BankPaymentsTableTableFilterComposer f) f) {
    final $$BankPaymentsTableTableFilterComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $state.db.bankPaymentsTable,
            getReferencedColumn: (t) => t.beneficiaryId,
            builder: (joinBuilder, parentComposers) =>
                $$BankPaymentsTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.bankPaymentsTable,
                    joinBuilder,
                    parentComposers)));
    return f(composer);
  }
}

class $$BeneficiariesTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $BeneficiariesTableTable> {
  $$BeneficiariesTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get beneficiaryName => $state.composableBuilder(
      column: $state.table.beneficiaryName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get nickName => $state.composableBuilder(
      column: $state.table.nickName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get accountNumber => $state.composableBuilder(
      column: $state.table.accountNumber,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get ifscCode => $state.composableBuilder(
      column: $state.table.ifscCode,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get bankName => $state.composableBuilder(
      column: $state.table.bankName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get upiId => $state.composableBuilder(
      column: $state.table.upiId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get phone => $state.composableBuilder(
      column: $state.table.phone,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get linkedPartyId => $state.composableBuilder(
      column: $state.table.linkedPartyId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isActive => $state.composableBuilder(
      column: $state.table.isActive,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$BankPaymentsTableTableCreateCompanionBuilder
    = BankPaymentsTableCompanion Function({
  required String id,
  Value<String?> beneficiaryId,
  Value<String?> contactId,
  Value<String?> receiverName,
  Value<String?> receiverMobile,
  Value<String?> senderName,
  required double amount,
  required String paymentDate,
  Value<String?> paymentTime,
  Value<String> status,
  Value<String> paymentChannel,
  Value<String?> sourceApp,
  Value<String?> utrReference,
  Value<String?> upiIdUsed,
  Value<String?> screenshotPath,
  Value<String?> notes,
  required String createdAt,
  required String updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});
typedef $$BankPaymentsTableTableUpdateCompanionBuilder
    = BankPaymentsTableCompanion Function({
  Value<String> id,
  Value<String?> beneficiaryId,
  Value<String?> contactId,
  Value<String?> receiverName,
  Value<String?> receiverMobile,
  Value<String?> senderName,
  Value<double> amount,
  Value<String> paymentDate,
  Value<String?> paymentTime,
  Value<String> status,
  Value<String> paymentChannel,
  Value<String?> sourceApp,
  Value<String?> utrReference,
  Value<String?> upiIdUsed,
  Value<String?> screenshotPath,
  Value<String?> notes,
  Value<String> createdAt,
  Value<String> updatedAt,
  Value<String?> syncedAt,
  Value<bool> isDeleted,
  Value<int> rowid,
});

class $$BankPaymentsTableTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $BankPaymentsTableTable,
    BankPaymentsTableData,
    $$BankPaymentsTableTableFilterComposer,
    $$BankPaymentsTableTableOrderingComposer,
    $$BankPaymentsTableTableCreateCompanionBuilder,
    $$BankPaymentsTableTableUpdateCompanionBuilder> {
  $$BankPaymentsTableTableTableManager(
      _$LocalDatabase db, $BankPaymentsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$BankPaymentsTableTableFilterComposer(ComposerState(db, table)),
          orderingComposer: $$BankPaymentsTableTableOrderingComposer(
              ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> beneficiaryId = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<String?> receiverName = const Value.absent(),
            Value<String?> receiverMobile = const Value.absent(),
            Value<String?> senderName = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> paymentDate = const Value.absent(),
            Value<String?> paymentTime = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> paymentChannel = const Value.absent(),
            Value<String?> sourceApp = const Value.absent(),
            Value<String?> utrReference = const Value.absent(),
            Value<String?> upiIdUsed = const Value.absent(),
            Value<String?> screenshotPath = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BankPaymentsTableCompanion(
            id: id,
            beneficiaryId: beneficiaryId,
            contactId: contactId,
            receiverName: receiverName,
            receiverMobile: receiverMobile,
            senderName: senderName,
            amount: amount,
            paymentDate: paymentDate,
            paymentTime: paymentTime,
            status: status,
            paymentChannel: paymentChannel,
            sourceApp: sourceApp,
            utrReference: utrReference,
            upiIdUsed: upiIdUsed,
            screenshotPath: screenshotPath,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> beneficiaryId = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<String?> receiverName = const Value.absent(),
            Value<String?> receiverMobile = const Value.absent(),
            Value<String?> senderName = const Value.absent(),
            required double amount,
            required String paymentDate,
            Value<String?> paymentTime = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> paymentChannel = const Value.absent(),
            Value<String?> sourceApp = const Value.absent(),
            Value<String?> utrReference = const Value.absent(),
            Value<String?> upiIdUsed = const Value.absent(),
            Value<String?> screenshotPath = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
            required String updatedAt,
            Value<String?> syncedAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BankPaymentsTableCompanion.insert(
            id: id,
            beneficiaryId: beneficiaryId,
            contactId: contactId,
            receiverName: receiverName,
            receiverMobile: receiverMobile,
            senderName: senderName,
            amount: amount,
            paymentDate: paymentDate,
            paymentTime: paymentTime,
            status: status,
            paymentChannel: paymentChannel,
            sourceApp: sourceApp,
            utrReference: utrReference,
            upiIdUsed: upiIdUsed,
            screenshotPath: screenshotPath,
            notes: notes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            syncedAt: syncedAt,
            isDeleted: isDeleted,
            rowid: rowid,
          ),
        ));
}

class $$BankPaymentsTableTableFilterComposer
    extends FilterComposer<_$LocalDatabase, $BankPaymentsTableTable> {
  $$BankPaymentsTableTableFilterComposer(super.$state);
  ColumnFilters<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get receiverName => $state.composableBuilder(
      column: $state.table.receiverName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get receiverMobile => $state.composableBuilder(
      column: $state.table.receiverMobile,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get senderName => $state.composableBuilder(
      column: $state.table.senderName,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentDate => $state.composableBuilder(
      column: $state.table.paymentDate,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentTime => $state.composableBuilder(
      column: $state.table.paymentTime,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get paymentChannel => $state.composableBuilder(
      column: $state.table.paymentChannel,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get sourceApp => $state.composableBuilder(
      column: $state.table.sourceApp,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get utrReference => $state.composableBuilder(
      column: $state.table.utrReference,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get upiIdUsed => $state.composableBuilder(
      column: $state.table.upiIdUsed,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get screenshotPath => $state.composableBuilder(
      column: $state.table.screenshotPath,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  $$BeneficiariesTableTableFilterComposer get beneficiaryId {
    final $$BeneficiariesTableTableFilterComposer composer = $state
        .composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.beneficiaryId,
            referencedTable: $state.db.beneficiariesTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder, parentComposers) =>
                $$BeneficiariesTableTableFilterComposer(ComposerState(
                    $state.db,
                    $state.db.beneficiariesTable,
                    joinBuilder,
                    parentComposers)));
    return composer;
  }

  $$ContactsTableTableFilterComposer get contactId {
    final $$ContactsTableTableFilterComposer composer = $state.composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $state.db.contactsTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder, parentComposers) =>
            $$ContactsTableTableFilterComposer(ComposerState($state.db,
                $state.db.contactsTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $$BankPaymentsTableTableOrderingComposer
    extends OrderingComposer<_$LocalDatabase, $BankPaymentsTableTable> {
  $$BankPaymentsTableTableOrderingComposer(super.$state);
  ColumnOrderings<String> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get receiverName => $state.composableBuilder(
      column: $state.table.receiverName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get receiverMobile => $state.composableBuilder(
      column: $state.table.receiverMobile,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get senderName => $state.composableBuilder(
      column: $state.table.senderName,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<double> get amount => $state.composableBuilder(
      column: $state.table.amount,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentDate => $state.composableBuilder(
      column: $state.table.paymentDate,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentTime => $state.composableBuilder(
      column: $state.table.paymentTime,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get paymentChannel => $state.composableBuilder(
      column: $state.table.paymentChannel,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get sourceApp => $state.composableBuilder(
      column: $state.table.sourceApp,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get utrReference => $state.composableBuilder(
      column: $state.table.utrReference,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get upiIdUsed => $state.composableBuilder(
      column: $state.table.upiIdUsed,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get screenshotPath => $state.composableBuilder(
      column: $state.table.screenshotPath,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get notes => $state.composableBuilder(
      column: $state.table.notes,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get createdAt => $state.composableBuilder(
      column: $state.table.createdAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get updatedAt => $state.composableBuilder(
      column: $state.table.updatedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get syncedAt => $state.composableBuilder(
      column: $state.table.syncedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isDeleted => $state.composableBuilder(
      column: $state.table.isDeleted,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  $$BeneficiariesTableTableOrderingComposer get beneficiaryId {
    final $$BeneficiariesTableTableOrderingComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.beneficiaryId,
            referencedTable: $state.db.beneficiariesTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder, parentComposers) =>
                $$BeneficiariesTableTableOrderingComposer(ComposerState(
                    $state.db,
                    $state.db.beneficiariesTable,
                    joinBuilder,
                    parentComposers)));
    return composer;
  }

  $$ContactsTableTableOrderingComposer get contactId {
    final $$ContactsTableTableOrderingComposer composer =
        $state.composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.contactId,
            referencedTable: $state.db.contactsTable,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder, parentComposers) =>
                $$ContactsTableTableOrderingComposer(ComposerState($state.db,
                    $state.db.contactsTable, joinBuilder, parentComposers)));
    return composer;
  }
}

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$PartiesTableTableTableManager get partiesTable =>
      $$PartiesTableTableTableManager(_db, _db.partiesTable);
  $$TransactionsTableTableTableManager get transactionsTable =>
      $$TransactionsTableTableTableManager(_db, _db.transactionsTable);
  $$BagMovementsTableTableTableManager get bagMovementsTable =>
      $$BagMovementsTableTableTableManager(_db, _db.bagMovementsTable);
  $$SyncQueueTableTableTableManager get syncQueueTable =>
      $$SyncQueueTableTableTableManager(_db, _db.syncQueueTable);
  $$EmployeesTableTableTableManager get employeesTable =>
      $$EmployeesTableTableTableManager(_db, _db.employeesTable);
  $$AttendancesTableTableTableManager get attendancesTable =>
      $$AttendancesTableTableTableManager(_db, _db.attendancesTable);
  $$EmployeePaymentsTableTableTableManager get employeePaymentsTable =>
      $$EmployeePaymentsTableTableTableManager(_db, _db.employeePaymentsTable);
  $$ContactsTableTableTableManager get contactsTable =>
      $$ContactsTableTableTableManager(_db, _db.contactsTable);
  $$BeneficiariesTableTableTableManager get beneficiariesTable =>
      $$BeneficiariesTableTableTableManager(_db, _db.beneficiariesTable);
  $$BankPaymentsTableTableTableManager get bankPaymentsTable =>
      $$BankPaymentsTableTableTableManager(_db, _db.bankPaymentsTable);
}
