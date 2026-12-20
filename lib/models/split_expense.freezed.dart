// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'split_expense.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SplitParticipant _$SplitParticipantFromJson(Map<String, dynamic> json) {
  return _SplitParticipant.fromJson(json);
}

/// @nodoc
mixin _$SplitParticipant {
  String get id => throw _privateConstructorUsedError;
  String get splitId => throw _privateConstructorUsedError;
  String get personId => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get allocatedAmount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get percentage => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get paidAmount => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;

  /// Serializes this SplitParticipant to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SplitParticipant
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SplitParticipantCopyWith<SplitParticipant> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SplitParticipantCopyWith<$Res> {
  factory $SplitParticipantCopyWith(
    SplitParticipant value,
    $Res Function(SplitParticipant) then,
  ) = _$SplitParticipantCopyWithImpl<$Res, SplitParticipant>;
  @useResult
  $Res call({
    String id,
    String splitId,
    String personId,
    @DecimalJsonConverter() Decimal allocatedAmount,
    @DecimalJsonConverter() Decimal percentage,
    @DecimalJsonConverter() Decimal paidAmount,
    String notes,
  });
}

/// @nodoc
class _$SplitParticipantCopyWithImpl<$Res, $Val extends SplitParticipant>
    implements $SplitParticipantCopyWith<$Res> {
  _$SplitParticipantCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SplitParticipant
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? splitId = null,
    Object? personId = null,
    Object? allocatedAmount = null,
    Object? percentage = null,
    Object? paidAmount = null,
    Object? notes = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            splitId: null == splitId
                ? _value.splitId
                : splitId // ignore: cast_nullable_to_non_nullable
                      as String,
            personId: null == personId
                ? _value.personId
                : personId // ignore: cast_nullable_to_non_nullable
                      as String,
            allocatedAmount: null == allocatedAmount
                ? _value.allocatedAmount
                : allocatedAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            paidAmount: null == paidAmount
                ? _value.paidAmount
                : paidAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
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
abstract class _$$SplitParticipantImplCopyWith<$Res>
    implements $SplitParticipantCopyWith<$Res> {
  factory _$$SplitParticipantImplCopyWith(
    _$SplitParticipantImpl value,
    $Res Function(_$SplitParticipantImpl) then,
  ) = __$$SplitParticipantImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String splitId,
    String personId,
    @DecimalJsonConverter() Decimal allocatedAmount,
    @DecimalJsonConverter() Decimal percentage,
    @DecimalJsonConverter() Decimal paidAmount,
    String notes,
  });
}

/// @nodoc
class __$$SplitParticipantImplCopyWithImpl<$Res>
    extends _$SplitParticipantCopyWithImpl<$Res, _$SplitParticipantImpl>
    implements _$$SplitParticipantImplCopyWith<$Res> {
  __$$SplitParticipantImplCopyWithImpl(
    _$SplitParticipantImpl _value,
    $Res Function(_$SplitParticipantImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SplitParticipant
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? splitId = null,
    Object? personId = null,
    Object? allocatedAmount = null,
    Object? percentage = null,
    Object? paidAmount = null,
    Object? notes = null,
  }) {
    return _then(
      _$SplitParticipantImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        splitId: null == splitId
            ? _value.splitId
            : splitId // ignore: cast_nullable_to_non_nullable
                  as String,
        personId: null == personId
            ? _value.personId
            : personId // ignore: cast_nullable_to_non_nullable
                  as String,
        allocatedAmount: null == allocatedAmount
            ? _value.allocatedAmount
            : allocatedAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        paidAmount: null == paidAmount
            ? _value.paidAmount
            : paidAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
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
class _$SplitParticipantImpl extends _SplitParticipant {
  const _$SplitParticipantImpl({
    required this.id,
    required this.splitId,
    required this.personId,
    @DecimalJsonConverter() required this.allocatedAmount,
    @DecimalJsonConverter() required this.percentage,
    @DecimalJsonConverter() required this.paidAmount,
    this.notes = '',
  }) : super._();

  factory _$SplitParticipantImpl.fromJson(Map<String, dynamic> json) =>
      _$$SplitParticipantImplFromJson(json);

  @override
  final String id;
  @override
  final String splitId;
  @override
  final String personId;
  @override
  @DecimalJsonConverter()
  final Decimal allocatedAmount;
  @override
  @DecimalJsonConverter()
  final Decimal percentage;
  @override
  @DecimalJsonConverter()
  final Decimal paidAmount;
  @override
  @JsonKey()
  final String notes;

  @override
  String toString() {
    return 'SplitParticipant(id: $id, splitId: $splitId, personId: $personId, allocatedAmount: $allocatedAmount, percentage: $percentage, paidAmount: $paidAmount, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SplitParticipantImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.splitId, splitId) || other.splitId == splitId) &&
            (identical(other.personId, personId) ||
                other.personId == personId) &&
            (identical(other.allocatedAmount, allocatedAmount) ||
                other.allocatedAmount == allocatedAmount) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.paidAmount, paidAmount) ||
                other.paidAmount == paidAmount) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    splitId,
    personId,
    allocatedAmount,
    percentage,
    paidAmount,
    notes,
  );

  /// Create a copy of SplitParticipant
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SplitParticipantImplCopyWith<_$SplitParticipantImpl> get copyWith =>
      __$$SplitParticipantImplCopyWithImpl<_$SplitParticipantImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SplitParticipantImplToJson(this);
  }
}

abstract class _SplitParticipant extends SplitParticipant {
  const factory _SplitParticipant({
    required final String id,
    required final String splitId,
    required final String personId,
    @DecimalJsonConverter() required final Decimal allocatedAmount,
    @DecimalJsonConverter() required final Decimal percentage,
    @DecimalJsonConverter() required final Decimal paidAmount,
    final String notes,
  }) = _$SplitParticipantImpl;
  const _SplitParticipant._() : super._();

  factory _SplitParticipant.fromJson(Map<String, dynamic> json) =
      _$SplitParticipantImpl.fromJson;

  @override
  String get id;
  @override
  String get splitId;
  @override
  String get personId;
  @override
  @DecimalJsonConverter()
  Decimal get allocatedAmount;
  @override
  @DecimalJsonConverter()
  Decimal get percentage;
  @override
  @DecimalJsonConverter()
  Decimal get paidAmount;
  @override
  String get notes;

  /// Create a copy of SplitParticipant
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SplitParticipantImplCopyWith<_$SplitParticipantImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SplitEntry _$SplitEntryFromJson(Map<String, dynamic> json) {
  return _SplitEntry.fromJson(json);
}

/// @nodoc
mixin _$SplitEntry {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get amount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get retainedAmount => throw _privateConstructorUsedError;
  SplitMethod get splitMethod => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  @DecimalMapJsonConverter()
  Map<String, Decimal> get participantShares =>
      throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;

  /// Serializes this SplitEntry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SplitEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SplitEntryCopyWith<SplitEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SplitEntryCopyWith<$Res> {
  factory $SplitEntryCopyWith(
    SplitEntry value,
    $Res Function(SplitEntry) then,
  ) = _$SplitEntryCopyWithImpl<$Res, SplitEntry>;
  @useResult
  $Res call({
    String id,
    String title,
    @DecimalJsonConverter() Decimal amount,
    @DecimalJsonConverter() Decimal retainedAmount,
    SplitMethod splitMethod,
    DateTime date,
    @DecimalMapJsonConverter() Map<String, Decimal> participantShares,
    String notes,
  });
}

/// @nodoc
class _$SplitEntryCopyWithImpl<$Res, $Val extends SplitEntry>
    implements $SplitEntryCopyWith<$Res> {
  _$SplitEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SplitEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? amount = null,
    Object? retainedAmount = null,
    Object? splitMethod = null,
    Object? date = null,
    Object? participantShares = null,
    Object? notes = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            retainedAmount: null == retainedAmount
                ? _value.retainedAmount
                : retainedAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            splitMethod: null == splitMethod
                ? _value.splitMethod
                : splitMethod // ignore: cast_nullable_to_non_nullable
                      as SplitMethod,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            participantShares: null == participantShares
                ? _value.participantShares
                : participantShares // ignore: cast_nullable_to_non_nullable
                      as Map<String, Decimal>,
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
abstract class _$$SplitEntryImplCopyWith<$Res>
    implements $SplitEntryCopyWith<$Res> {
  factory _$$SplitEntryImplCopyWith(
    _$SplitEntryImpl value,
    $Res Function(_$SplitEntryImpl) then,
  ) = __$$SplitEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    @DecimalJsonConverter() Decimal amount,
    @DecimalJsonConverter() Decimal retainedAmount,
    SplitMethod splitMethod,
    DateTime date,
    @DecimalMapJsonConverter() Map<String, Decimal> participantShares,
    String notes,
  });
}

/// @nodoc
class __$$SplitEntryImplCopyWithImpl<$Res>
    extends _$SplitEntryCopyWithImpl<$Res, _$SplitEntryImpl>
    implements _$$SplitEntryImplCopyWith<$Res> {
  __$$SplitEntryImplCopyWithImpl(
    _$SplitEntryImpl _value,
    $Res Function(_$SplitEntryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SplitEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? amount = null,
    Object? retainedAmount = null,
    Object? splitMethod = null,
    Object? date = null,
    Object? participantShares = null,
    Object? notes = null,
  }) {
    return _then(
      _$SplitEntryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        retainedAmount: null == retainedAmount
            ? _value.retainedAmount
            : retainedAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        splitMethod: null == splitMethod
            ? _value.splitMethod
            : splitMethod // ignore: cast_nullable_to_non_nullable
                  as SplitMethod,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        participantShares: null == participantShares
            ? _value._participantShares
            : participantShares // ignore: cast_nullable_to_non_nullable
                  as Map<String, Decimal>,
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
class _$SplitEntryImpl extends _SplitEntry {
  const _$SplitEntryImpl({
    required this.id,
    required this.title,
    @DecimalJsonConverter() required this.amount,
    @DecimalJsonConverter() required this.retainedAmount,
    required this.splitMethod,
    required this.date,
    @DecimalMapJsonConverter()
    final Map<String, Decimal> participantShares = const <String, Decimal>{},
    this.notes = '',
  }) : _participantShares = participantShares,
       super._();

  factory _$SplitEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$SplitEntryImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  @DecimalJsonConverter()
  final Decimal amount;
  @override
  @DecimalJsonConverter()
  final Decimal retainedAmount;
  @override
  final SplitMethod splitMethod;
  @override
  final DateTime date;
  final Map<String, Decimal> _participantShares;
  @override
  @JsonKey()
  @DecimalMapJsonConverter()
  Map<String, Decimal> get participantShares {
    if (_participantShares is EqualUnmodifiableMapView)
      return _participantShares;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_participantShares);
  }

  @override
  @JsonKey()
  final String notes;

  @override
  String toString() {
    return 'SplitEntry(id: $id, title: $title, amount: $amount, retainedAmount: $retainedAmount, splitMethod: $splitMethod, date: $date, participantShares: $participantShares, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SplitEntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.retainedAmount, retainedAmount) ||
                other.retainedAmount == retainedAmount) &&
            (identical(other.splitMethod, splitMethod) ||
                other.splitMethod == splitMethod) &&
            (identical(other.date, date) || other.date == date) &&
            const DeepCollectionEquality().equals(
              other._participantShares,
              _participantShares,
            ) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    amount,
    retainedAmount,
    splitMethod,
    date,
    const DeepCollectionEquality().hash(_participantShares),
    notes,
  );

  /// Create a copy of SplitEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SplitEntryImplCopyWith<_$SplitEntryImpl> get copyWith =>
      __$$SplitEntryImplCopyWithImpl<_$SplitEntryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SplitEntryImplToJson(this);
  }
}

abstract class _SplitEntry extends SplitEntry {
  const factory _SplitEntry({
    required final String id,
    required final String title,
    @DecimalJsonConverter() required final Decimal amount,
    @DecimalJsonConverter() required final Decimal retainedAmount,
    required final SplitMethod splitMethod,
    required final DateTime date,
    @DecimalMapJsonConverter() final Map<String, Decimal> participantShares,
    final String notes,
  }) = _$SplitEntryImpl;
  const _SplitEntry._() : super._();

  factory _SplitEntry.fromJson(Map<String, dynamic> json) =
      _$SplitEntryImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  @DecimalJsonConverter()
  Decimal get amount;
  @override
  @DecimalJsonConverter()
  Decimal get retainedAmount;
  @override
  SplitMethod get splitMethod;
  @override
  DateTime get date;
  @override
  @DecimalMapJsonConverter()
  Map<String, Decimal> get participantShares;
  @override
  String get notes;

  /// Create a copy of SplitEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SplitEntryImplCopyWith<_$SplitEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SplitExpense _$SplitExpenseFromJson(Map<String, dynamic> json) {
  return _SplitExpense.fromJson(json);
}

/// @nodoc
mixin _$SplitExpense {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get totalAmount => throw _privateConstructorUsedError;
  @DecimalJsonConverter()
  Decimal get retainedAmount => throw _privateConstructorUsedError;
  SplitMethod get splitMethod => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  List<SplitParticipant> get participants => throw _privateConstructorUsedError;
  List<SplitEntry> get entries => throw _privateConstructorUsedError;
  String get notes => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SplitExpense to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SplitExpense
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SplitExpenseCopyWith<SplitExpense> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SplitExpenseCopyWith<$Res> {
  factory $SplitExpenseCopyWith(
    SplitExpense value,
    $Res Function(SplitExpense) then,
  ) = _$SplitExpenseCopyWithImpl<$Res, SplitExpense>;
  @useResult
  $Res call({
    String id,
    String title,
    @DecimalJsonConverter() Decimal totalAmount,
    @DecimalJsonConverter() Decimal retainedAmount,
    SplitMethod splitMethod,
    DateTime date,
    DateTime? dueDate,
    List<SplitParticipant> participants,
    List<SplitEntry> entries,
    String notes,
    DateTime createdAt,
  });
}

/// @nodoc
class _$SplitExpenseCopyWithImpl<$Res, $Val extends SplitExpense>
    implements $SplitExpenseCopyWith<$Res> {
  _$SplitExpenseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SplitExpense
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? totalAmount = null,
    Object? retainedAmount = null,
    Object? splitMethod = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? participants = null,
    Object? entries = null,
    Object? notes = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            totalAmount: null == totalAmount
                ? _value.totalAmount
                : totalAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            retainedAmount: null == retainedAmount
                ? _value.retainedAmount
                : retainedAmount // ignore: cast_nullable_to_non_nullable
                      as Decimal,
            splitMethod: null == splitMethod
                ? _value.splitMethod
                : splitMethod // ignore: cast_nullable_to_non_nullable
                      as SplitMethod,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            participants: null == participants
                ? _value.participants
                : participants // ignore: cast_nullable_to_non_nullable
                      as List<SplitParticipant>,
            entries: null == entries
                ? _value.entries
                : entries // ignore: cast_nullable_to_non_nullable
                      as List<SplitEntry>,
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
abstract class _$$SplitExpenseImplCopyWith<$Res>
    implements $SplitExpenseCopyWith<$Res> {
  factory _$$SplitExpenseImplCopyWith(
    _$SplitExpenseImpl value,
    $Res Function(_$SplitExpenseImpl) then,
  ) = __$$SplitExpenseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    @DecimalJsonConverter() Decimal totalAmount,
    @DecimalJsonConverter() Decimal retainedAmount,
    SplitMethod splitMethod,
    DateTime date,
    DateTime? dueDate,
    List<SplitParticipant> participants,
    List<SplitEntry> entries,
    String notes,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$SplitExpenseImplCopyWithImpl<$Res>
    extends _$SplitExpenseCopyWithImpl<$Res, _$SplitExpenseImpl>
    implements _$$SplitExpenseImplCopyWith<$Res> {
  __$$SplitExpenseImplCopyWithImpl(
    _$SplitExpenseImpl _value,
    $Res Function(_$SplitExpenseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SplitExpense
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? totalAmount = null,
    Object? retainedAmount = null,
    Object? splitMethod = null,
    Object? date = null,
    Object? dueDate = freezed,
    Object? participants = null,
    Object? entries = null,
    Object? notes = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$SplitExpenseImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        totalAmount: null == totalAmount
            ? _value.totalAmount
            : totalAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        retainedAmount: null == retainedAmount
            ? _value.retainedAmount
            : retainedAmount // ignore: cast_nullable_to_non_nullable
                  as Decimal,
        splitMethod: null == splitMethod
            ? _value.splitMethod
            : splitMethod // ignore: cast_nullable_to_non_nullable
                  as SplitMethod,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        participants: null == participants
            ? _value._participants
            : participants // ignore: cast_nullable_to_non_nullable
                  as List<SplitParticipant>,
        entries: null == entries
            ? _value._entries
            : entries // ignore: cast_nullable_to_non_nullable
                  as List<SplitEntry>,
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
class _$SplitExpenseImpl extends _SplitExpense {
  const _$SplitExpenseImpl({
    required this.id,
    required this.title,
    @DecimalJsonConverter() required this.totalAmount,
    @DecimalJsonConverter() required this.retainedAmount,
    required this.splitMethod,
    required this.date,
    this.dueDate,
    required final List<SplitParticipant> participants,
    final List<SplitEntry> entries = const <SplitEntry>[],
    this.notes = '',
    required this.createdAt,
  }) : _participants = participants,
       _entries = entries,
       super._();

  factory _$SplitExpenseImpl.fromJson(Map<String, dynamic> json) =>
      _$$SplitExpenseImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  @DecimalJsonConverter()
  final Decimal totalAmount;
  @override
  @DecimalJsonConverter()
  final Decimal retainedAmount;
  @override
  final SplitMethod splitMethod;
  @override
  final DateTime date;
  @override
  final DateTime? dueDate;
  final List<SplitParticipant> _participants;
  @override
  List<SplitParticipant> get participants {
    if (_participants is EqualUnmodifiableListView) return _participants;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_participants);
  }

  final List<SplitEntry> _entries;
  @override
  @JsonKey()
  List<SplitEntry> get entries {
    if (_entries is EqualUnmodifiableListView) return _entries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_entries);
  }

  @override
  @JsonKey()
  final String notes;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'SplitExpense(id: $id, title: $title, totalAmount: $totalAmount, retainedAmount: $retainedAmount, splitMethod: $splitMethod, date: $date, dueDate: $dueDate, participants: $participants, entries: $entries, notes: $notes, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SplitExpenseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.retainedAmount, retainedAmount) ||
                other.retainedAmount == retainedAmount) &&
            (identical(other.splitMethod, splitMethod) ||
                other.splitMethod == splitMethod) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            const DeepCollectionEquality().equals(
              other._participants,
              _participants,
            ) &&
            const DeepCollectionEquality().equals(other._entries, _entries) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    totalAmount,
    retainedAmount,
    splitMethod,
    date,
    dueDate,
    const DeepCollectionEquality().hash(_participants),
    const DeepCollectionEquality().hash(_entries),
    notes,
    createdAt,
  );

  /// Create a copy of SplitExpense
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SplitExpenseImplCopyWith<_$SplitExpenseImpl> get copyWith =>
      __$$SplitExpenseImplCopyWithImpl<_$SplitExpenseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SplitExpenseImplToJson(this);
  }
}

abstract class _SplitExpense extends SplitExpense {
  const factory _SplitExpense({
    required final String id,
    required final String title,
    @DecimalJsonConverter() required final Decimal totalAmount,
    @DecimalJsonConverter() required final Decimal retainedAmount,
    required final SplitMethod splitMethod,
    required final DateTime date,
    final DateTime? dueDate,
    required final List<SplitParticipant> participants,
    final List<SplitEntry> entries,
    final String notes,
    required final DateTime createdAt,
  }) = _$SplitExpenseImpl;
  const _SplitExpense._() : super._();

  factory _SplitExpense.fromJson(Map<String, dynamic> json) =
      _$SplitExpenseImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  @DecimalJsonConverter()
  Decimal get totalAmount;
  @override
  @DecimalJsonConverter()
  Decimal get retainedAmount;
  @override
  SplitMethod get splitMethod;
  @override
  DateTime get date;
  @override
  DateTime? get dueDate;
  @override
  List<SplitParticipant> get participants;
  @override
  List<SplitEntry> get entries;
  @override
  String get notes;
  @override
  DateTime get createdAt;

  /// Create a copy of SplitExpense
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SplitExpenseImplCopyWith<_$SplitExpenseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
