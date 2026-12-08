// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ledger_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LedgerTransaction _$LedgerTransactionFromJson(Map<String, dynamic> json) {
  return _LedgerTransaction.fromJson(json);
}

/// @nodoc
mixin _$LedgerTransaction {
  String get id => throw _privateConstructorUsedError;
  TransactionKind get kind => throw _privateConstructorUsedError;
  String get referenceId => throw _privateConstructorUsedError;
  String get personId => throw _privateConstructorUsedError;
  String get personName => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get principalAmount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get interestAmount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get totalAmount => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  bool get isOverdue => throw _privateConstructorUsedError;
  String get statusLabel => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;

  /// Serializes this LedgerTransaction to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LedgerTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LedgerTransactionCopyWith<LedgerTransaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LedgerTransactionCopyWith<$Res> {
  factory $LedgerTransactionCopyWith(
    LedgerTransaction value,
    $Res Function(LedgerTransaction) then,
  ) = _$LedgerTransactionCopyWithImpl<$Res, LedgerTransaction>;
  @useResult
  $Res call({
    String id,
    TransactionKind kind,
    String referenceId,
    String personId,
    String personName,
    String title,
    @DecimalJsonConverter() Decimal principalAmount,
    @DecimalJsonConverter() Decimal interestAmount,
    @DecimalJsonConverter() Decimal totalAmount,
    DateTime date,
    DateTime? dueDate,
    bool isOverdue,
    String statusLabel,
    String notes,
  });
}

/// @nodoc
class _$LedgerTransactionCopyWithImpl<$Res, $Val extends LedgerTransaction>
    implements $LedgerTransactionCopyWith<$Res> {
  _$LedgerTransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LedgerTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? kind = null,
    Object? referenceId = null,
    Object? personId = null,
    Object? personName = null,
    Object? title = null,
    Object? principalAmount = null,
    Object? interestAmount = null,
    Object? totalAmount = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? isOverdue = null,
    Object? statusLabel = null,
    Object? notes = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            kind: null == kind
                ? _value.kind
                : kind // ignore: cast_nullable_to_non_nullable
                      as TransactionKind,
            referenceId: null == referenceId
                ? _value.referenceId
                : referenceId // ignore: cast_nullable_to_non_nullable
                      as String,
            personId: null == personId
                ? _value.personId
                : personId // ignore: cast_nullable_to_non_nullable
                      as String,
            personName: null == personName
                ? _value.personName
                : personName // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            principalAmount: null == principalAmount
                ? _value.principalAmount
                : principalAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            interestAmount: null == interestAmount
                ? _value.interestAmount
                : interestAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            totalAmount: null == totalAmount
                ? _value.totalAmount
                : totalAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            isOverdue: null == isOverdue
                ? _value.isOverdue
                : isOverdue // ignore: cast_nullable_to_non_nullable
                      as bool,
            statusLabel: null == statusLabel
                ? _value.statusLabel
                : statusLabel // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: null == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LedgerTransactionImplCopyWith<$Res>
    implements $LedgerTransactionCopyWith<$Res> {
  factory _$$LedgerTransactionImplCopyWith(
    _$LedgerTransactionImpl value,
    $Res Function(_$LedgerTransactionImpl) then,
  ) = __$$LedgerTransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    TransactionKind kind,
    String referenceId,
    String personId,
    String personName,
    String title,
    @DecimalJsonConverter() Decimal principalAmount,
    @DecimalJsonConverter() Decimal interestAmount,
    @DecimalJsonConverter() Decimal totalAmount,
    DateTime date,
    DateTime? dueDate,
    bool isOverdue,
    String statusLabel,
    String notes,
  });
}

/// @nodoc
class __$$LedgerTransactionImplCopyWithImpl<$Res>
    extends _$LedgerTransactionCopyWithImpl<$Res, _$LedgerTransactionImpl>
    implements _$$LedgerTransactionImplCopyWith<$Res> {
  __$$LedgerTransactionImplCopyWithImpl(
    _$LedgerTransactionImpl _value,
    $Res Function(_$LedgerTransactionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of LedgerTransaction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? kind = null,
    Object? referenceId = null,
    Object? personId = null,
    Object? personName = null,
    Object? title = null,
    Object? principalAmount = null,
    Object? interestAmount = null,
    Object? totalAmount = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? isOverdue = null,
    Object? statusLabel = null,
    Object? notes = null,
  }) {
    return _then(
      _$LedgerTransactionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        kind: null == kind
            ? _value.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as TransactionKind,
        referenceId: null == referenceId
            ? _value.referenceId
            : referenceId // ignore: cast_nullable_to_non_nullable
                  as String,
        personId: null == personId
            ? _value.personId
            : personId // ignore: cast_nullable_to_non_nullable
                  as String,
        personName: null == personName
            ? _value.personName
            : personName // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        principalAmount: null == principalAmount
            ? _value.principalAmount
            : principalAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        interestAmount: null == interestAmount
            ? _value.interestAmount
            : interestAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        totalAmount: null == totalAmount
            ? _value.totalAmount
            : totalAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        isOverdue: null == isOverdue
            ? _value.isOverdue
            : isOverdue // ignore: cast_nullable_to_non_nullable
                  as bool,
        statusLabel: null == statusLabel
            ? _value.statusLabel
            : statusLabel // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: null == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LedgerTransactionImpl extends _LedgerTransaction {
  const _$LedgerTransactionImpl({
    required this.id,
    required this.kind,
    required this.referenceId,
    required this.personId,
    required this.personName,
    required this.title,
    @DecimalJsonConverter() required this.principalAmount,
    @DecimalJsonConverter() required this.interestAmount,
    @DecimalJsonConverter() required this.totalAmount,
    required this.date,
    this.dueDate,
    required this.isOverdue,
    required this.statusLabel,
    this.notes = '',
  }) : super._();

  factory _$LedgerTransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$LedgerTransactionImplFromJson(json);

  @override
  final String id;
  @override
  final TransactionKind kind;
  @override
  final String referenceId;
  @override
  final String personId;
  @override
  final String personName;
  @override
  final String title;
  @override
  @DecimalJsonConverter()
  final Decimal principalAmount;
  @override
  @DecimalJsonConverter()
  final Decimal interestAmount;
  @override
  @DecimalJsonConverter()
  final Decimal totalAmount;
  @override
  final DateTime date;
  @override
  final DateTime? dueDate;
  @override
  final bool isOverdue;
  @override
  final String statusLabel;
  @override
  @JsonKey()
  final String notes;

  @override
  String toString() {
    return 'LedgerTransaction(id: $id, kind: $kind, referenceId: $referenceId, personId: $personId, personName: $personName, title: $title, principalAmount: $principalAmount, interestAmount: $interestAmount, totalAmount: $totalAmount, date: $date, dueDate: $dueDate, isOverdue: $isOverdue, statusLabel: $statusLabel, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LedgerTransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.referenceId, referenceId) ||
                other.referenceId == referenceId) &&
            (identical(other.personId, personId) ||
                other.personId == personId) &&
            (identical(other.personName, personName) ||
                other.personName == personName) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.principalAmount, principalAmount) ||
                other.principalAmount == principalAmount) &&
            (identical(other.interestAmount, interestAmount) ||
                other.interestAmount == interestAmount) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.isOverdue, isOverdue) ||
                other.isOverdue == isOverdue) &&
            (identical(other.statusLabel, statusLabel) ||
                other.statusLabel == statusLabel) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    kind,
    referenceId,
    personId,
    personName,
    title,
    principalAmount,
    interestAmount,
    totalAmount,
    date,
    dueDate,
    isOverdue,
    statusLabel,
    notes,
  );

  /// Create a copy of LedgerTransaction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LedgerTransactionImplCopyWith<_$LedgerTransactionImpl> get copyWith =>
      __$$LedgerTransactionImplCopyWithImpl<_$LedgerTransactionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LedgerTransactionImplToJson(this);
  }
}

abstract class _LedgerTransaction extends LedgerTransaction {
  const factory _LedgerTransaction({
    required final String id,
    required final TransactionKind kind,
    required final String referenceId,
    required final String personId,
    required final String personName,
    required final String title,
    @DecimalJsonConverter() required final Decimal principalAmount,
    @DecimalJsonConverter() required final Decimal interestAmount,
    @DecimalJsonConverter() required final Decimal totalAmount,
    required final DateTime date,
    final DateTime? dueDate,
    required final bool isOverdue,
    required final String statusLabel,
    final String notes,
  }) = _$LedgerTransactionImpl;
  const _LedgerTransaction._() : super._();

  factory _LedgerTransaction.fromJson(Map<String, dynamic> json) =
      _$LedgerTransactionImpl.fromJson;

  @override
  String get id;
  @override
  TransactionKind get kind;
  @override
  String get referenceId;
  @override
  String get personId;
  @override
  String get personName;
  @override
  String get title;
  @override
  @DecimalJsonConverter()
  Decimal get principalAmount;
  @override
  @DecimalJsonConverter()
  Decimal get interestAmount;
  @override
  @DecimalJsonConverter()
  Decimal get totalAmount;
  @override
  DateTime get date;
  @override
  DateTime? get dueDate;
  @override
  bool get isOverdue;
  @override
  String get statusLabel;
  @override
  String get notes;

  /// Create a copy of LedgerTransaction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LedgerTransactionImplCopyWith<_$LedgerTransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
