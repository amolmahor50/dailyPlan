// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'borrowing_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

BorrowingRecord _$BorrowingRecordFromJson(Map<String, dynamic> json) {
  return _BorrowingRecord.fromJson(json);
}

/// @nodoc
mixin _$BorrowingRecord {
  String get id => throw _privateConstructorUsedError;
  String get personId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get principalAmount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get interestRate => throw _privateConstructorUsedError;
  InterestType get interestType => throw _privateConstructorUsedError;
  InterestFrequency get interestFrequency => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  LoanStatus get status => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this BorrowingRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BorrowingRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BorrowingRecordCopyWith<BorrowingRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BorrowingRecordCopyWith<$Res> {
  factory $BorrowingRecordCopyWith(
    BorrowingRecord value,
    $Res Function(BorrowingRecord) then,
  ) = _$BorrowingRecordCopyWithImpl<$Res, BorrowingRecord>;
  @useResult
  $Res call({
    String id,
    String personId,
    String title,
    @DecimalJsonConverter() Decimal principalAmount,
    @DecimalJsonConverter() Decimal interestRate,
    InterestType interestType,
    InterestFrequency interestFrequency,
    DateTime startDate,
    DateTime? dueDate,
    LoanStatus status,
    String notes,
    DateTime createdAt,
  });
}

/// @nodoc
class _$BorrowingRecordCopyWithImpl<$Res, $Val extends BorrowingRecord>
    implements $BorrowingRecordCopyWith<$Res> {
  _$BorrowingRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BorrowingRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? personId = null,
    Object? title = null,
    Object? principalAmount = null,
    Object? interestRate = null,
    Object? interestType = null,
    Object? interestFrequency = null,
    Object? startDate = null,
    Object? dueDate = freezed,
    Object? status = null,
    Object? notes = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            personId: null == personId
                ? _value.personId
                : personId // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            principalAmount: null == principalAmount
                ? _value.principalAmount
                : principalAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            interestRate: null == interestRate
                ? _value.interestRate
                : interestRate // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            interestType: null == interestType
                ? _value.interestType
                : interestType // ignore: cast_nullable_to_non_nullable
                      as InterestType,
            interestFrequency: null == interestFrequency
                ? _value.interestFrequency
                : interestFrequency // ignore: cast_nullable_to_non_nullable
                      as InterestFrequency,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as LoanStatus,
            notes: null == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BorrowingRecordImplCopyWith<$Res>
    implements $BorrowingRecordCopyWith<$Res> {
  factory _$$BorrowingRecordImplCopyWith(
    _$BorrowingRecordImpl value,
    $Res Function(_$BorrowingRecordImpl) then,
  ) = __$$BorrowingRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String personId,
    String title,
    @DecimalJsonConverter() Decimal principalAmount,
    @DecimalJsonConverter() Decimal interestRate,
    InterestType interestType,
    InterestFrequency interestFrequency,
    DateTime startDate,
    DateTime? dueDate,
    LoanStatus status,
    String notes,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$BorrowingRecordImplCopyWithImpl<$Res>
    extends _$BorrowingRecordCopyWithImpl<$Res, _$BorrowingRecordImpl>
    implements _$$BorrowingRecordImplCopyWith<$Res> {
  __$$BorrowingRecordImplCopyWithImpl(
    _$BorrowingRecordImpl _value,
    $Res Function(_$BorrowingRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BorrowingRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? personId = null,
    Object? title = null,
    Object? principalAmount = null,
    Object? interestRate = null,
    Object? interestType = null,
    Object? interestFrequency = null,
    Object? startDate = null,
    Object? dueDate = freezed,
    Object? status = null,
    Object? notes = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$BorrowingRecordImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        personId: null == personId
            ? _value.personId
            : personId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        principalAmount: null == principalAmount
            ? _value.principalAmount
            : principalAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        interestRate: null == interestRate
            ? _value.interestRate
            : interestRate // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        interestType: null == interestType
            ? _value.interestType
            : interestType // ignore: cast_nullable_to_non_nullable
                  as InterestType,
        interestFrequency: null == interestFrequency
            ? _value.interestFrequency
            : interestFrequency // ignore: cast_nullable_to_non_nullable
                  as InterestFrequency,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as LoanStatus,
        notes: null == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BorrowingRecordImpl extends _BorrowingRecord {
  const _$BorrowingRecordImpl({
    required this.id,
    required this.personId,
    required this.title,
    @DecimalJsonConverter() required this.principalAmount,
    @DecimalJsonConverter() required this.interestRate,
    required this.interestType,
    required this.interestFrequency,
    required this.startDate,
    this.dueDate,
    required this.status,
    this.notes = '',
    required this.createdAt,
  }) : super._();

  factory _$BorrowingRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$BorrowingRecordImplFromJson(json);

  @override
  final String id;
  @override
  final String personId;
  @override
  final String title;
  @override
  @DecimalJsonConverter()
  final Decimal principalAmount;
  @override
  @DecimalJsonConverter()
  final Decimal interestRate;
  @override
  final InterestType interestType;
  @override
  final InterestFrequency interestFrequency;
  @override
  final DateTime startDate;
  @override
  final DateTime? dueDate;
  @override
  final LoanStatus status;
  @override
  @JsonKey()
  final String notes;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'BorrowingRecord(id: $id, personId: $personId, title: $title, principalAmount: $principalAmount, interestRate: $interestRate, interestType: $interestType, interestFrequency: $interestFrequency, startDate: $startDate, dueDate: $dueDate, status: $status, notes: $notes, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BorrowingRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.personId, personId) ||
                other.personId == personId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.principalAmount, principalAmount) ||
                other.principalAmount == principalAmount) &&
            (identical(other.interestRate, interestRate) ||
                other.interestRate == interestRate) &&
            (identical(other.interestType, interestType) ||
                other.interestType == interestType) &&
            (identical(other.interestFrequency, interestFrequency) ||
                other.interestFrequency == interestFrequency) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    personId,
    title,
    principalAmount,
    interestRate,
    interestType,
    interestFrequency,
    startDate,
    dueDate,
    status,
    notes,
    createdAt,
  );

  /// Create a copy of BorrowingRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BorrowingRecordImplCopyWith<_$BorrowingRecordImpl> get copyWith =>
      __$$BorrowingRecordImplCopyWithImpl<_$BorrowingRecordImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$BorrowingRecordImplToJson(this);
  }
}

abstract class _BorrowingRecord extends BorrowingRecord {
  const factory _BorrowingRecord({
    required final String id,
    required final String personId,
    required final String title,
    @DecimalJsonConverter() required final Decimal principalAmount,
    @DecimalJsonConverter() required final Decimal interestRate,
    required final InterestType interestType,
    required final InterestFrequency interestFrequency,
    required final DateTime startDate,
    final DateTime? dueDate,
    required final LoanStatus status,
    final String notes,
    required final DateTime createdAt,
  }) = _$BorrowingRecordImpl;
  const _BorrowingRecord._() : super._();

  factory _BorrowingRecord.fromJson(Map<String, dynamic> json) =
      _$BorrowingRecordImpl.fromJson;

  @override
  String get id;
  @override
  String get personId;
  @override
  String get title;
  @override
  @DecimalJsonConverter()
  Decimal get principalAmount;
  @override
  @DecimalJsonConverter()
  Decimal get interestRate;
  @override
  InterestType get interestType;
  @override
  InterestFrequency get interestFrequency;
  @override
  DateTime get startDate;
  @override
  DateTime? get dueDate;
  @override
  LoanStatus get status;
  @override
  String get notes;
  @override
  DateTime get createdAt;

  /// Create a copy of BorrowingRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BorrowingRecordImplCopyWith<_$BorrowingRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
