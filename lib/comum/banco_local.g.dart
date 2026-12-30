// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco_local.dart';

// ignore_for_file: type=lint
class $ContaTableTable extends ContaTable
    with TableInfo<$ContaTableTable, ContaDomain> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContaTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'saldo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [usuarioId, saldo, atualizadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conta';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContaDomain> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('saldo')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['saldo']!, _saldoMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {usuarioId};
  @override
  ContaDomain map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContaDomain(
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
    );
  }

  @override
  $ContaTableTable createAlias(String alias) {
    return $ContaTableTable(attachedDatabase, alias);
  }
}

class ContaDomain extends DataClass implements Insertable<ContaDomain> {
  final int usuarioId;
  final int saldo;
  final DateTime atualizadoEm;
  const ContaDomain({
    required this.usuarioId,
    required this.saldo,
    required this.atualizadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usuario_id'] = Variable<int>(usuarioId);
    map['saldo'] = Variable<int>(saldo);
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    return map;
  }

  ContaTableCompanion toCompanion(bool nullToAbsent) {
    return ContaTableCompanion(
      usuarioId: Value(usuarioId),
      saldo: Value(saldo),
      atualizadoEm: Value(atualizadoEm),
    );
  }

  factory ContaDomain.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContaDomain(
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      saldo: serializer.fromJson<int>(json['saldo']),
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usuarioId': serializer.toJson<int>(usuarioId),
      'saldo': serializer.toJson<int>(saldo),
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
    };
  }

  ContaDomain copyWith({int? usuarioId, int? saldo, DateTime? atualizadoEm}) =>
      ContaDomain(
        usuarioId: usuarioId ?? this.usuarioId,
        saldo: saldo ?? this.saldo,
        atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      );
  ContaDomain copyWithCompanion(ContaTableCompanion data) {
    return ContaDomain(
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContaDomain(')
          ..write('usuarioId: $usuarioId, ')
          ..write('saldo: $saldo, ')
          ..write('atualizadoEm: $atualizadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(usuarioId, saldo, atualizadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContaDomain &&
          other.usuarioId == this.usuarioId &&
          other.saldo == this.saldo &&
          other.atualizadoEm == this.atualizadoEm);
}

class ContaTableCompanion extends UpdateCompanion<ContaDomain> {
  final Value<int> usuarioId;
  final Value<int> saldo;
  final Value<DateTime> atualizadoEm;
  const ContaTableCompanion({
    this.usuarioId = const Value.absent(),
    this.saldo = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
  });
  ContaTableCompanion.insert({
    this.usuarioId = const Value.absent(),
    required int saldo,
    required DateTime atualizadoEm,
  }) : saldo = Value(saldo),
       atualizadoEm = Value(atualizadoEm);
  static Insertable<ContaDomain> custom({
    Expression<int>? usuarioId,
    Expression<int>? saldo,
    Expression<DateTime>? atualizadoEm,
  }) {
    return RawValuesInsertable({
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (saldo != null) 'saldo': saldo,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
    });
  }

  ContaTableCompanion copyWith({
    Value<int>? usuarioId,
    Value<int>? saldo,
    Value<DateTime>? atualizadoEm,
  }) {
    return ContaTableCompanion(
      usuarioId: usuarioId ?? this.usuarioId,
      saldo: saldo ?? this.saldo,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (saldo.present) {
      map['saldo'] = Variable<int>(saldo.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContaTableCompanion(')
          ..write('usuarioId: $usuarioId, ')
          ..write('saldo: $saldo, ')
          ..write('atualizadoEm: $atualizadoEm')
          ..write(')'))
        .toString();
  }
}

class $LancamentoTableTable extends LancamentoTable
    with TableInfo<$LancamentoTableTable, LancamentoDomain> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LancamentoTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  @override
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    descricao,
    centavos,
    criadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lancamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<LancamentoDomain> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LancamentoDomain map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LancamentoDomain(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $LancamentoTableTable createAlias(String alias) {
    return $LancamentoTableTable(attachedDatabase, alias);
  }
}

class LancamentoDomain extends DataClass
    implements Insertable<LancamentoDomain> {
  final int id;
  final int usuarioId;
  final String descricao;
  final int centavos;
  final DateTime criadoEm;
  const LancamentoDomain({
    required this.id,
    required this.usuarioId,
    required this.descricao,
    required this.centavos,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    map['descricao'] = Variable<String>(descricao);
    map['centavos'] = Variable<int>(centavos);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  LancamentoTableCompanion toCompanion(bool nullToAbsent) {
    return LancamentoTableCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      descricao: Value(descricao),
      centavos: Value(centavos),
      criadoEm: Value(criadoEm),
    );
  }

  factory LancamentoDomain.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LancamentoDomain(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      descricao: serializer.fromJson<String>(json['descricao']),
      centavos: serializer.fromJson<int>(json['centavos']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'descricao': serializer.toJson<String>(descricao),
      'centavos': serializer.toJson<int>(centavos),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  LancamentoDomain copyWith({
    int? id,
    int? usuarioId,
    String? descricao,
    int? centavos,
    DateTime? criadoEm,
  }) => LancamentoDomain(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    descricao: descricao ?? this.descricao,
    centavos: centavos ?? this.centavos,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  LancamentoDomain copyWithCompanion(LancamentoTableCompanion data) {
    return LancamentoDomain(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LancamentoDomain(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('descricao: $descricao, ')
          ..write('centavos: $centavos, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, usuarioId, descricao, centavos, criadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LancamentoDomain &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.descricao == this.descricao &&
          other.centavos == this.centavos &&
          other.criadoEm == this.criadoEm);
}

class LancamentoTableCompanion extends UpdateCompanion<LancamentoDomain> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<String> descricao;
  final Value<int> centavos;
  final Value<DateTime> criadoEm;
  const LancamentoTableCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.descricao = const Value.absent(),
    this.centavos = const Value.absent(),
    this.criadoEm = const Value.absent(),
  });
  LancamentoTableCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required String descricao,
    required int centavos,
    required DateTime criadoEm,
  }) : usuarioId = Value(usuarioId),
       descricao = Value(descricao),
       centavos = Value(centavos),
       criadoEm = Value(criadoEm);
  static Insertable<LancamentoDomain> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? descricao,
    Expression<int>? centavos,
    Expression<DateTime>? criadoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (descricao != null) 'descricao': descricao,
      if (centavos != null) 'centavos': centavos,
      if (criadoEm != null) 'criado_em': criadoEm,
    });
  }

  LancamentoTableCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<String>? descricao,
    Value<int>? centavos,
    Value<DateTime>? criadoEm,
  }) {
    return LancamentoTableCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      descricao: descricao ?? this.descricao,
      centavos: centavos ?? this.centavos,
      criadoEm: criadoEm ?? this.criadoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LancamentoTableCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('descricao: $descricao, ')
          ..write('centavos: $centavos, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }
}

class $TransferenciaTableTable extends TransferenciaTable
    with TableInfo<$TransferenciaTableTable, TransferenciaDomain> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransferenciaTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _chaveMeta = const VerificationMeta('chave');
  @override
  late final GeneratedColumn<String> chave = GeneratedColumn<String>(
    'chave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _pagadorIdMeta = const VerificationMeta(
    'pagadorId',
  );
  @override
  late final GeneratedColumn<int> pagadorId = GeneratedColumn<int>(
    'pagador_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recebedorIdMeta = const VerificationMeta(
    'recebedorId',
  );
  @override
  late final GeneratedColumn<int> recebedorId = GeneratedColumn<int>(
    'recebedor_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  @override
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadaEmMeta = const VerificationMeta(
    'criadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadaEm = GeneratedColumn<DateTime>(
    'criada_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _motivoDaRecusaMeta = const VerificationMeta(
    'motivoDaRecusa',
  );
  @override
  late final GeneratedColumn<String> motivoDaRecusa = GeneratedColumn<String>(
    'motivo_da_recusa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chave,
    pagadorId,
    recebedorId,
    centavos,
    criadaEm,
    motivoDaRecusa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transferencia';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransferenciaDomain> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chave')) {
      context.handle(
        _chaveMeta,
        chave.isAcceptableOrUnknown(data['chave']!, _chaveMeta),
      );
    } else if (isInserting) {
      context.missing(_chaveMeta);
    }
    if (data.containsKey('pagador_id')) {
      context.handle(
        _pagadorIdMeta,
        pagadorId.isAcceptableOrUnknown(data['pagador_id']!, _pagadorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pagadorIdMeta);
    }
    if (data.containsKey('recebedor_id')) {
      context.handle(
        _recebedorIdMeta,
        recebedorId.isAcceptableOrUnknown(
          data['recebedor_id']!,
          _recebedorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recebedorIdMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('criada_em')) {
      context.handle(
        _criadaEmMeta,
        criadaEm.isAcceptableOrUnknown(data['criada_em']!, _criadaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadaEmMeta);
    }
    if (data.containsKey('motivo_da_recusa')) {
      context.handle(
        _motivoDaRecusaMeta,
        motivoDaRecusa.isAcceptableOrUnknown(
          data['motivo_da_recusa']!,
          _motivoDaRecusaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransferenciaDomain map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferenciaDomain(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      chave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chave'],
      )!,
      pagadorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pagador_id'],
      )!,
      recebedorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recebedor_id'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      criadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criada_em'],
      )!,
      motivoDaRecusa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_da_recusa'],
      ),
    );
  }

  @override
  $TransferenciaTableTable createAlias(String alias) {
    return $TransferenciaTableTable(attachedDatabase, alias);
  }
}

class TransferenciaDomain extends DataClass
    implements Insertable<TransferenciaDomain> {
  final int id;
  final String chave;
  final int pagadorId;
  final int recebedorId;
  final int centavos;
  final DateTime criadaEm;
  final String? motivoDaRecusa;
  const TransferenciaDomain({
    required this.id,
    required this.chave,
    required this.pagadorId,
    required this.recebedorId,
    required this.centavos,
    required this.criadaEm,
    this.motivoDaRecusa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['chave'] = Variable<String>(chave);
    map['pagador_id'] = Variable<int>(pagadorId);
    map['recebedor_id'] = Variable<int>(recebedorId);
    map['centavos'] = Variable<int>(centavos);
    map['criada_em'] = Variable<DateTime>(criadaEm);
    if (!nullToAbsent || motivoDaRecusa != null) {
      map['motivo_da_recusa'] = Variable<String>(motivoDaRecusa);
    }
    return map;
  }

  TransferenciaTableCompanion toCompanion(bool nullToAbsent) {
    return TransferenciaTableCompanion(
      id: Value(id),
      chave: Value(chave),
      pagadorId: Value(pagadorId),
      recebedorId: Value(recebedorId),
      centavos: Value(centavos),
      criadaEm: Value(criadaEm),
      motivoDaRecusa: motivoDaRecusa == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoDaRecusa),
    );
  }

  factory TransferenciaDomain.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferenciaDomain(
      id: serializer.fromJson<int>(json['id']),
      chave: serializer.fromJson<String>(json['chave']),
      pagadorId: serializer.fromJson<int>(json['pagadorId']),
      recebedorId: serializer.fromJson<int>(json['recebedorId']),
      centavos: serializer.fromJson<int>(json['centavos']),
      criadaEm: serializer.fromJson<DateTime>(json['criadaEm']),
      motivoDaRecusa: serializer.fromJson<String?>(json['motivoDaRecusa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chave': serializer.toJson<String>(chave),
      'pagadorId': serializer.toJson<int>(pagadorId),
      'recebedorId': serializer.toJson<int>(recebedorId),
      'centavos': serializer.toJson<int>(centavos),
      'criadaEm': serializer.toJson<DateTime>(criadaEm),
      'motivoDaRecusa': serializer.toJson<String?>(motivoDaRecusa),
    };
  }

  TransferenciaDomain copyWith({
    int? id,
    String? chave,
    int? pagadorId,
    int? recebedorId,
    int? centavos,
    DateTime? criadaEm,
    Value<String?> motivoDaRecusa = const Value.absent(),
  }) => TransferenciaDomain(
    id: id ?? this.id,
    chave: chave ?? this.chave,
    pagadorId: pagadorId ?? this.pagadorId,
    recebedorId: recebedorId ?? this.recebedorId,
    centavos: centavos ?? this.centavos,
    criadaEm: criadaEm ?? this.criadaEm,
    motivoDaRecusa: motivoDaRecusa.present
        ? motivoDaRecusa.value
        : this.motivoDaRecusa,
  );
  TransferenciaDomain copyWithCompanion(TransferenciaTableCompanion data) {
    return TransferenciaDomain(
      id: data.id.present ? data.id.value : this.id,
      chave: data.chave.present ? data.chave.value : this.chave,
      pagadorId: data.pagadorId.present ? data.pagadorId.value : this.pagadorId,
      recebedorId: data.recebedorId.present
          ? data.recebedorId.value
          : this.recebedorId,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      criadaEm: data.criadaEm.present ? data.criadaEm.value : this.criadaEm,
      motivoDaRecusa: data.motivoDaRecusa.present
          ? data.motivoDaRecusa.value
          : this.motivoDaRecusa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferenciaDomain(')
          ..write('id: $id, ')
          ..write('chave: $chave, ')
          ..write('pagadorId: $pagadorId, ')
          ..write('recebedorId: $recebedorId, ')
          ..write('centavos: $centavos, ')
          ..write('criadaEm: $criadaEm, ')
          ..write('motivoDaRecusa: $motivoDaRecusa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chave,
    pagadorId,
    recebedorId,
    centavos,
    criadaEm,
    motivoDaRecusa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferenciaDomain &&
          other.id == this.id &&
          other.chave == this.chave &&
          other.pagadorId == this.pagadorId &&
          other.recebedorId == this.recebedorId &&
          other.centavos == this.centavos &&
          other.criadaEm == this.criadaEm &&
          other.motivoDaRecusa == this.motivoDaRecusa);
}

class TransferenciaTableCompanion extends UpdateCompanion<TransferenciaDomain> {
  final Value<int> id;
  final Value<String> chave;
  final Value<int> pagadorId;
  final Value<int> recebedorId;
  final Value<int> centavos;
  final Value<DateTime> criadaEm;
  final Value<String?> motivoDaRecusa;
  const TransferenciaTableCompanion({
    this.id = const Value.absent(),
    this.chave = const Value.absent(),
    this.pagadorId = const Value.absent(),
    this.recebedorId = const Value.absent(),
    this.centavos = const Value.absent(),
    this.criadaEm = const Value.absent(),
    this.motivoDaRecusa = const Value.absent(),
  });
  TransferenciaTableCompanion.insert({
    this.id = const Value.absent(),
    required String chave,
    required int pagadorId,
    required int recebedorId,
    required int centavos,
    required DateTime criadaEm,
    this.motivoDaRecusa = const Value.absent(),
  }) : chave = Value(chave),
       pagadorId = Value(pagadorId),
       recebedorId = Value(recebedorId),
       centavos = Value(centavos),
       criadaEm = Value(criadaEm);
  static Insertable<TransferenciaDomain> custom({
    Expression<int>? id,
    Expression<String>? chave,
    Expression<int>? pagadorId,
    Expression<int>? recebedorId,
    Expression<int>? centavos,
    Expression<DateTime>? criadaEm,
    Expression<String>? motivoDaRecusa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chave != null) 'chave': chave,
      if (pagadorId != null) 'pagador_id': pagadorId,
      if (recebedorId != null) 'recebedor_id': recebedorId,
      if (centavos != null) 'centavos': centavos,
      if (criadaEm != null) 'criada_em': criadaEm,
      if (motivoDaRecusa != null) 'motivo_da_recusa': motivoDaRecusa,
    });
  }

  TransferenciaTableCompanion copyWith({
    Value<int>? id,
    Value<String>? chave,
    Value<int>? pagadorId,
    Value<int>? recebedorId,
    Value<int>? centavos,
    Value<DateTime>? criadaEm,
    Value<String?>? motivoDaRecusa,
  }) {
    return TransferenciaTableCompanion(
      id: id ?? this.id,
      chave: chave ?? this.chave,
      pagadorId: pagadorId ?? this.pagadorId,
      recebedorId: recebedorId ?? this.recebedorId,
      centavos: centavos ?? this.centavos,
      criadaEm: criadaEm ?? this.criadaEm,
      motivoDaRecusa: motivoDaRecusa ?? this.motivoDaRecusa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chave.present) {
      map['chave'] = Variable<String>(chave.value);
    }
    if (pagadorId.present) {
      map['pagador_id'] = Variable<int>(pagadorId.value);
    }
    if (recebedorId.present) {
      map['recebedor_id'] = Variable<int>(recebedorId.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (criadaEm.present) {
      map['criada_em'] = Variable<DateTime>(criadaEm.value);
    }
    if (motivoDaRecusa.present) {
      map['motivo_da_recusa'] = Variable<String>(motivoDaRecusa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransferenciaTableCompanion(')
          ..write('id: $id, ')
          ..write('chave: $chave, ')
          ..write('pagadorId: $pagadorId, ')
          ..write('recebedorId: $recebedorId, ')
          ..write('centavos: $centavos, ')
          ..write('criadaEm: $criadaEm, ')
          ..write('motivoDaRecusa: $motivoDaRecusa')
          ..write(')'))
        .toString();
  }
}

abstract class _$BancoLocal extends GeneratedDatabase {
  _$BancoLocal(QueryExecutor e) : super(e);
  $BancoLocalManager get managers => $BancoLocalManager(this);
  late final $ContaTableTable contaTable = $ContaTableTable(this);
  late final $LancamentoTableTable lancamentoTable = $LancamentoTableTable(
    this,
  );
  late final $TransferenciaTableTable transferenciaTable =
      $TransferenciaTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    contaTable,
    lancamentoTable,
    transferenciaTable,
  ];
}

typedef $$ContaTableTableCreateCompanionBuilder = ContaTableCompanion Function({
  Value<int> usuarioId,
  required int saldo,
  required DateTime atualizadoEm,
});
typedef $$ContaTableTableUpdateCompanionBuilder = ContaTableCompanion Function({
  Value<int> usuarioId,
  Value<int> saldo,
  Value<DateTime> atualizadoEm,
});

class $$ContaTableTableFilterComposer
    extends Composer<_$BancoLocal, $ContaTableTable> {
  $$ContaTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContaTableTableOrderingComposer
    extends Composer<_$BancoLocal, $ContaTableTable> {
  $$ContaTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContaTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $ContaTableTable> {
  $$ContaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );
}

class $$ContaTableTableTableManager
    extends
        RootTableManager<
          _$BancoLocal,
          $ContaTableTable,
          ContaDomain,
          $$ContaTableTableFilterComposer,
          $$ContaTableTableOrderingComposer,
          $$ContaTableTableAnnotationComposer,
          $$ContaTableTableCreateCompanionBuilder,
          $$ContaTableTableUpdateCompanionBuilder,
          (
            ContaDomain,
            BaseReferences<_$BancoLocal, $ContaTableTable, ContaDomain>,
          ),
          ContaDomain,
          PrefetchHooks Function()
        > {
  $$ContaTableTableTableManager(_$BancoLocal db, $ContaTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContaTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                Value<int> saldo = const Value.absent(),
                Value<DateTime> atualizadoEm = const Value.absent(),
              }) => ContaTableCompanion(
                usuarioId: usuarioId,
                saldo: saldo,
                atualizadoEm: atualizadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> usuarioId = const Value.absent(),
                required int saldo,
                required DateTime atualizadoEm,
              }) => ContaTableCompanion.insert(
                usuarioId: usuarioId,
                saldo: saldo,
                atualizadoEm: atualizadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContaTableTable, ContaDomain>(table),
                  BaseReferences<_$BancoLocal, $ContaTableTable, ContaDomain>(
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

typedef $$ContaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoLocal,
      $ContaTableTable,
      ContaDomain,
      $$ContaTableTableFilterComposer,
      $$ContaTableTableOrderingComposer,
      $$ContaTableTableAnnotationComposer,
      $$ContaTableTableCreateCompanionBuilder,
      $$ContaTableTableUpdateCompanionBuilder,
      (
        ContaDomain,
        BaseReferences<_$BancoLocal, $ContaTableTable, ContaDomain>,
      ),
      ContaDomain,
      PrefetchHooks Function()
    >;
typedef $$LancamentoTableTableCreateCompanionBuilder =
    LancamentoTableCompanion Function({
      Value<int> id,
      required int usuarioId,
      required String descricao,
      required int centavos,
      required DateTime criadoEm,
    });
typedef $$LancamentoTableTableUpdateCompanionBuilder =
    LancamentoTableCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<String> descricao,
      Value<int> centavos,
      Value<DateTime> criadoEm,
    });

class $$LancamentoTableTableFilterComposer
    extends Composer<_$BancoLocal, $LancamentoTableTable> {
  $$LancamentoTableTableFilterComposer({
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

  ColumnFilters<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LancamentoTableTableOrderingComposer
    extends Composer<_$BancoLocal, $LancamentoTableTable> {
  $$LancamentoTableTableOrderingComposer({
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

  ColumnOrderings<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LancamentoTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $LancamentoTableTable> {
  $$LancamentoTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);
}

class $$LancamentoTableTableTableManager
    extends
        RootTableManager<
          _$BancoLocal,
          $LancamentoTableTable,
          LancamentoDomain,
          $$LancamentoTableTableFilterComposer,
          $$LancamentoTableTableOrderingComposer,
          $$LancamentoTableTableAnnotationComposer,
          $$LancamentoTableTableCreateCompanionBuilder,
          $$LancamentoTableTableUpdateCompanionBuilder,
          (
            LancamentoDomain,
            BaseReferences<
              _$BancoLocal,
              $LancamentoTableTable,
              LancamentoDomain
            >,
          ),
          LancamentoDomain,
          PrefetchHooks Function()
        > {
  $$LancamentoTableTableTableManager(
    _$BancoLocal db,
    $LancamentoTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LancamentoTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LancamentoTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LancamentoTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
              }) => LancamentoTableCompanion(
                id: id,
                usuarioId: usuarioId,
                descricao: descricao,
                centavos: centavos,
                criadoEm: criadoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required String descricao,
                required int centavos,
                required DateTime criadoEm,
              }) => LancamentoTableCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                descricao: descricao,
                centavos: centavos,
                criadoEm: criadoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LancamentoTableTable, LancamentoDomain>(table),
                  BaseReferences<
                    _$BancoLocal,
                    $LancamentoTableTable,
                    LancamentoDomain
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LancamentoTableTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoLocal,
      $LancamentoTableTable,
      LancamentoDomain,
      $$LancamentoTableTableFilterComposer,
      $$LancamentoTableTableOrderingComposer,
      $$LancamentoTableTableAnnotationComposer,
      $$LancamentoTableTableCreateCompanionBuilder,
      $$LancamentoTableTableUpdateCompanionBuilder,
      (
        LancamentoDomain,
        BaseReferences<_$BancoLocal, $LancamentoTableTable, LancamentoDomain>,
      ),
      LancamentoDomain,
      PrefetchHooks Function()
    >;
typedef $$TransferenciaTableTableCreateCompanionBuilder =
    TransferenciaTableCompanion Function({
      Value<int> id,
      required String chave,
      required int pagadorId,
      required int recebedorId,
      required int centavos,
      required DateTime criadaEm,
      Value<String?> motivoDaRecusa,
    });
typedef $$TransferenciaTableTableUpdateCompanionBuilder =
    TransferenciaTableCompanion Function({
      Value<int> id,
      Value<String> chave,
      Value<int> pagadorId,
      Value<int> recebedorId,
      Value<int> centavos,
      Value<DateTime> criadaEm,
      Value<String?> motivoDaRecusa,
    });

class $$TransferenciaTableTableFilterComposer
    extends Composer<_$BancoLocal, $TransferenciaTableTable> {
  $$TransferenciaTableTableFilterComposer({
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

  ColumnFilters<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagadorId => $composableBuilder(
    column: $table.pagadorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recebedorId => $composableBuilder(
    column: $table.recebedorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivoDaRecusa => $composableBuilder(
    column: $table.motivoDaRecusa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransferenciaTableTableOrderingComposer
    extends Composer<_$BancoLocal, $TransferenciaTableTable> {
  $$TransferenciaTableTableOrderingComposer({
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

  ColumnOrderings<String> get chave => $composableBuilder(
    column: $table.chave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagadorId => $composableBuilder(
    column: $table.pagadorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recebedorId => $composableBuilder(
    column: $table.recebedorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoDaRecusa => $composableBuilder(
    column: $table.motivoDaRecusa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransferenciaTableTableAnnotationComposer
    extends Composer<_$BancoLocal, $TransferenciaTableTable> {
  $$TransferenciaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chave =>
      $composableBuilder(column: $table.chave, builder: (column) => column);

  GeneratedColumn<int> get pagadorId =>
      $composableBuilder(column: $table.pagadorId, builder: (column) => column);

  GeneratedColumn<int> get recebedorId => $composableBuilder(
    column: $table.recebedorId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<DateTime> get criadaEm =>
      $composableBuilder(column: $table.criadaEm, builder: (column) => column);

  GeneratedColumn<String> get motivoDaRecusa => $composableBuilder(
    column: $table.motivoDaRecusa,
    builder: (column) => column,
  );
}

class $$TransferenciaTableTableTableManager
    extends
        RootTableManager<
          _$BancoLocal,
          $TransferenciaTableTable,
          TransferenciaDomain,
          $$TransferenciaTableTableFilterComposer,
          $$TransferenciaTableTableOrderingComposer,
          $$TransferenciaTableTableAnnotationComposer,
          $$TransferenciaTableTableCreateCompanionBuilder,
          $$TransferenciaTableTableUpdateCompanionBuilder,
          (
            TransferenciaDomain,
            BaseReferences<
              _$BancoLocal,
              $TransferenciaTableTable,
              TransferenciaDomain
            >,
          ),
          TransferenciaDomain,
          PrefetchHooks Function()
        > {
  $$TransferenciaTableTableTableManager(
    _$BancoLocal db,
    $TransferenciaTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransferenciaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransferenciaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransferenciaTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> chave = const Value.absent(),
                Value<int> pagadorId = const Value.absent(),
                Value<int> recebedorId = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<DateTime> criadaEm = const Value.absent(),
                Value<String?> motivoDaRecusa = const Value.absent(),
              }) => TransferenciaTableCompanion(
                id: id,
                chave: chave,
                pagadorId: pagadorId,
                recebedorId: recebedorId,
                centavos: centavos,
                criadaEm: criadaEm,
                motivoDaRecusa: motivoDaRecusa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String chave,
                required int pagadorId,
                required int recebedorId,
                required int centavos,
                required DateTime criadaEm,
                Value<String?> motivoDaRecusa = const Value.absent(),
              }) => TransferenciaTableCompanion.insert(
                id: id,
                chave: chave,
                pagadorId: pagadorId,
                recebedorId: recebedorId,
                centavos: centavos,
                criadaEm: criadaEm,
                motivoDaRecusa: motivoDaRecusa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransferenciaTableTable, TransferenciaDomain>(
                    table,
                  ),
                  BaseReferences<
                    _$BancoLocal,
                    $TransferenciaTableTable,
                    TransferenciaDomain
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransferenciaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$BancoLocal,
      $TransferenciaTableTable,
      TransferenciaDomain,
      $$TransferenciaTableTableFilterComposer,
      $$TransferenciaTableTableOrderingComposer,
      $$TransferenciaTableTableAnnotationComposer,
      $$TransferenciaTableTableCreateCompanionBuilder,
      $$TransferenciaTableTableUpdateCompanionBuilder,
      (
        TransferenciaDomain,
        BaseReferences<
          _$BancoLocal,
          $TransferenciaTableTable,
          TransferenciaDomain
        >,
      ),
      TransferenciaDomain,
      PrefetchHooks Function()
    >;

class $BancoLocalManager {
  final _$BancoLocal _db;
  $BancoLocalManager(this._db);
  $$ContaTableTableTableManager get contaTable =>
      $$ContaTableTableTableManager(_db, _db.contaTable);
  $$LancamentoTableTableTableManager get lancamentoTable =>
      $$LancamentoTableTableTableManager(_db, _db.lancamentoTable);
  $$TransferenciaTableTableTableManager get transferenciaTable =>
      $$TransferenciaTableTableTableManager(_db, _db.transferenciaTable);
}
