// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'repayment_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

RepaymentRecord _$RepaymentRecordFromJson(Map<String, dynamic> json) {
  return _RepaymentRecord.fromJson(json);
}

/// @nodoc
mixin _$RepaymentRecord {
  String get id => throw _privateConstructorUsedError;
  RepaymentTargetType get targetType => throw _privateConstructorUsedError;
  String get targetId => throw _privateConstructorUsedError;
  String get personId => throw _privateConstructorUsedError;
  String? get participantId => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get principalPaid => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get interestPaid => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get totalPaid => throw _privateConstructorUsedError;
  RepaymentAllocationType get allocationType =>
      throw _privateConstructorUsedError;
  PaymentMethod get paymentMethod => throw _privateConstructorUsedError;
  DateTime get paymentDate => throw _privateConstructorUsedError;
  String get referenceNote => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this RepaymentRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RepaymentRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RepaymentRecordCopyWith<RepaymentRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RepaymentRecordCopyWith<$Res> {
  factory $RepaymentRecordCopyWith(
    RepaymentRecord value,
    $Res Function(RepaymentRecord) then,
  ) = _$RepaymentRecordCopyWithImpl<$Res, RepaymentRecord>;
  @useResult
  $Res call({
    String id,
    RepaymentTargetType targetType,
    String targetId,
    String personId,
    String? participantId,
    @DecimalJsonConverter() Decimal principalPaid,
    @DecimalJsonConverter() Decimal interestPaid,
    @DecimalJsonConverter() Decimal totalPaid,
    RepaymentAllocationType allocationType,
    PaymentMethod paymentMethod,
    DateTime paymentDate,
    String referenceNote,
    DateTime createdAt,
  });
}

/// @nodoc
class _$RepaymentRecordCopyWithImpl<$Res, $Val extends RepaymentRecord>
    implements $RepaymentRecordCopyWith<$Res> {
  _$RepaymentRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RepaymentRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? targetType = null,
    Object? targetId = null,
    Object? personId = null,
    Object? participantId = freezed,
    Object? principalPaid = null,
    Object? interestPaid = null,
    Object? totalPaid = null,
    Object? allocationType = null,
    Object? paymentMethod = null,
    Object? paymentDate = null,
    Object? referenceNote = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            targetType: null == targetType
                ? _value.targetType
                : targetType // ignore: cast_nullable_to_non_nullable
                      as RepaymentTargetType,
            targetId: null == targetId
                ? _value.targetId
                : targetId // ignore: cast_nullable_to_non_nullable
                      as String,
            personId: null == personId
                ? _value.personId
                : personId // ignore: cast_nullable_to_non_nullable
                      as String,
            participantId: freezed == participantId
                ? _value.participantId
                : participantId // ignore: cast_nullable_to_non_nullable
                      as String?,
            principalPaid: null == principalPaid
                ? _value.principalPaid
                : principalPaid // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            interestPaid: null == interestPaid
                ? _value.interestPaid
                : interestPaid // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            totalPaid: null == totalPaid
                ? _value.totalPaid
                : totalPaid // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            allocationType: null == allocationType
                ? _value.allocationType
                : allocationType // ignore: cast_nullable_to_non_nullable
                      as RepaymentAllocationType,
            paymentMethod: null == paymentMethod
                ? _value.paymentMethod
                : paymentMethod // ignore: cast_nullable_to_non_nullable
                      as PaymentMethod,
            paymentDate: null == paymentDate
                ? _value.paymentDate
                : paymentDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            referenceNote: null == referenceNote
                ? _value.referenceNote
                : referenceNote // ignore: cast_nullable_to_non_nullable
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
abstract class _$$RepaymentRecordImplCopyWith<$Res>
    implements $RepaymentRecordCopyWith<$Res> {
  factory _$$RepaymentRecordImplCopyWith(
    _$RepaymentRecordImpl value,
    $Res Function(_$RepaymentRecordImpl) then,
  ) = __$$RepaymentRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    RepaymentTargetType targetType,
    String targetId,
    String personId,
    String? participantId,
    @DecimalJsonConverter() Decimal principalPaid,
    @DecimalJsonConverter() Decimal interestPaid,
    @DecimalJsonConverter() Decimal totalPaid,
    RepaymentAllocationType allocationType,
    PaymentMethod paymentMethod,
    DateTime paymentDate,
    String referenceNote,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$RepaymentRecordImplCopyWithImpl<$Res>
    extends _$RepaymentRecordCopyWithImpl<$Res, _$RepaymentRecordImpl>
    implements _$$RepaymentRecordImplCopyWith<$Res> {
  __$$RepaymentRecordImplCopyWithImpl(
    _$RepaymentRecordImpl _value,
    $Res Function(_$RepaymentRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RepaymentRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? targetType = null,
    Object? targetId = null,
    Object? personId = null,
    Object? participantId = freezed,
    Object? principalPaid = null,
    Object? interestPaid = null,
    Object? totalPaid = null,
    Object? allocationType = null,
    Object? paymentMethod = null,
    Object? paymentDate = null,
    Object? referenceNote = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$RepaymentRecordImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        targetType: null == targetType
            ? _value.targetType
            : targetType // ignore: cast_nullable_to_non_nullable
                  as RepaymentTargetType,
        targetId: null == targetId
            ? _value.targetId
            : targetId // ignore: cast_nullable_to_non_nullable
                  as String,
        personId: null == personId
            ? _value.personId
            : personId // ignore: cast_nullable_to_non_nullable
                  as String,
        participantId: freezed == participantId
            ? _value.participantId
            : participantId // ignore: cast_nullable_to_non_nullable
                  as String?,
        principalPaid: null == principalPaid
            ? _value.principalPaid
            : principalPaid // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        interestPaid: null == interestPaid
            ? _value.interestPaid
            : interestPaid // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        totalPaid: null == totalPaid
            ? _value.totalPaid
            : totalPaid // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        allocationType: null == allocationType
            ? _value.allocationType
            : allocationType // ignore: cast_nullable_to_non_nullable
                  as RepaymentAllocationType,
        paymentMethod: null == paymentMethod
            ? _value.paymentMethod
            : paymentMethod // ignore: cast_nullable_to_non_nullable
                  as PaymentMethod,
        paymentDate: null == paymentDate
            ? _value.paymentDate
            : paymentDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        referenceNote: null == referenceNote
            ? _value.referenceNote
            : referenceNote // ignore: cast_nullable_to_non_nullable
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
class _$RepaymentRecordImpl extends _RepaymentRecord {
  const _$RepaymentRecordImpl({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.personId,
    this.participantId,
    @DecimalJsonConverter() required this.principalPaid,
    @DecimalJsonConverter() required this.interestPaid,
    @DecimalJsonConverter() required this.totalPaid,
    required this.allocationType,
    required this.paymentMethod,
    required this.paymentDate,
    this.referenceNote = '',
    required this.createdAt,
  }) : super._();

  factory _$RepaymentRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$RepaymentRecordImplFromJson(json);

  @override
  final String id;
  @override
  final RepaymentTargetType targetType;
  @override
  final String targetId;
  @override
  final String personId;
  @override
  final String? participantId;
  @override
  @DecimalJsonConverter()
  final Decimal principalPaid;
  @override
  @DecimalJsonConverter()
  final Decimal interestPaid;
  @override
  @DecimalJsonConverter()
  final Decimal totalPaid;
  @override
  final RepaymentAllocationType allocationType;
  @override
  final PaymentMethod paymentMethod;
  @override
  final DateTime paymentDate;
  @override
  @JsonKey()
  final String referenceNote;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'RepaymentRecord(id: $id, targetType: $targetType, targetId: $targetId, personId: $personId, participantId: $participantId, principalPaid: $principalPaid, interestPaid: $interestPaid, totalPaid: $totalPaid, allocationType: $allocationType, paymentMethod: $paymentMethod, paymentDate: $paymentDate, referenceNote: $referenceNote, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RepaymentRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.targetType, targetType) ||
                other.targetType == targetType) &&
            (identical(other.targetId, targetId) ||
                other.targetId == targetId) &&
            (identical(other.personId, personId) ||
                other.personId == personId) &&
            (identical(other.participantId, participantId) ||
                other.participantId == participantId) &&
            (identical(other.principalPaid, principalPaid) ||
                other.principalPaid == principalPaid) &&
            (identical(other.interestPaid, interestPaid) ||
                other.interestPaid == interestPaid) &&
            (identical(other.totalPaid, totalPaid) ||
                other.totalPaid == totalPaid) &&
            (identical(other.allocationType, allocationType) ||
                other.allocationType == allocationType) &&
            (identical(other.paymentMethod, paymentMethod) ||
                other.paymentMethod == paymentMethod) &&
            (identical(other.paymentDate, paymentDate) ||
                other.paymentDate == paymentDate) &&
            (identical(other.referenceNote, referenceNote) ||
                other.referenceNote == referenceNote) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    targetType,
    targetId,
    personId,
    participantId,
    principalPaid,
    interestPaid,
    totalPaid,
    allocationType,
    paymentMethod,
    paymentDate,
    referenceNote,
    createdAt,
  );

  /// Create a copy of RepaymentRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RepaymentRecordImplCopyWith<_$RepaymentRecordImpl> get copyWith =>
      __$$RepaymentRecordImplCopyWithImpl<_$RepaymentRecordImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$RepaymentRecordImplToJson(this);
  }
}

abstract class _RepaymentRecord extends RepaymentRecord {
  const factory _RepaymentRecord({
    required final String id,
    required final RepaymentTargetType targetType,
    required final String targetId,
    required final String personId,
    final String? participantId,
    @DecimalJsonConverter() required final Decimal principalPaid,
    @DecimalJsonConverter() required final Decimal interestPaid,
    @DecimalJsonConverter() required final Decimal totalPaid,
    required final RepaymentAllocationType allocationType,
    required final PaymentMethod paymentMethod,
    required final DateTime paymentDate,
    final String referenceNote,
    required final DateTime createdAt,
  }) = _$RepaymentRecordImpl;
  const _RepaymentRecord._() : super._();

  factory _RepaymentRecord.fromJson(Map<String, dynamic> json) =
      _$RepaymentRecordImpl.fromJson;

  @override
  String get id;
  @override
  RepaymentTargetType get targetType;
  @override
  String get targetId;
  @override
  String get personId;
  @override
  String? get participantId;
  @override
  @DecimalJsonConverter()
  Decimal get principalPaid;
  @override
  @DecimalJsonConverter()
  Decimal get interestPaid;
  @override
  @DecimalJsonConverter()
  Decimal get totalPaid;
  @override
  RepaymentAllocationType get allocationType;
  @override
  PaymentMethod get paymentMethod;
  @override
  DateTime get paymentDate;
  @override
  String get referenceNote;
  @override
  DateTime get createdAt;

  /// Create a copy of RepaymentRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RepaymentRecordImplCopyWith<_$RepaymentRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
