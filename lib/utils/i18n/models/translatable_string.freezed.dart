// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'translatable_string.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TranslatableString {
  String get pt; // Portuguese - required
  String get en; // English - required
  String? get es;

  /// Create a copy of TranslatableString
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TranslatableStringCopyWith<TranslatableString> get copyWith =>
      _$TranslatableStringCopyWithImpl<TranslatableString>(
        this as TranslatableString,
        _$identity,
      );

  /// Serializes this TranslatableString to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TranslatableString &&
            (identical(other.pt, pt) || other.pt == pt) &&
            (identical(other.en, en) || other.en == en) &&
            (identical(other.es, es) || other.es == es));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, pt, en, es);

  @override
  String toString() {
    return 'TranslatableString(pt: $pt, en: $en, es: $es)';
  }
}

/// @nodoc
abstract mixin class $TranslatableStringCopyWith<$Res> {
  factory $TranslatableStringCopyWith(
    TranslatableString value,
    $Res Function(TranslatableString) _then,
  ) = _$TranslatableStringCopyWithImpl;
  @useResult
  $Res call({String pt, String en, String? es});
}

/// @nodoc
class _$TranslatableStringCopyWithImpl<$Res>
    implements $TranslatableStringCopyWith<$Res> {
  _$TranslatableStringCopyWithImpl(this._self, this._then);

  final TranslatableString _self;
  final $Res Function(TranslatableString) _then;

  /// Create a copy of TranslatableString
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? pt = null, Object? en = null, Object? es = freezed}) {
    return _then(
      _self.copyWith(
        pt: null == pt
            ? _self.pt
            : pt // ignore: cast_nullable_to_non_nullable
                  as String,
        en: null == en
            ? _self.en
            : en // ignore: cast_nullable_to_non_nullable
                  as String,
        es: freezed == es
            ? _self.es
            : es // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [TranslatableString].
extension TranslatableStringPatterns on TranslatableString {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_TranslatableString value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TranslatableString() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_TranslatableString value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TranslatableString():
        return $default(_that);
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_TranslatableString value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TranslatableString() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String pt, String en, String? es)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TranslatableString() when $default != null:
        return $default(_that.pt, _that.en, _that.es);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String pt, String en, String? es) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TranslatableString():
        return $default(_that.pt, _that.en, _that.es);
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String pt, String en, String? es)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TranslatableString() when $default != null:
        return $default(_that.pt, _that.en, _that.es);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TranslatableString extends TranslatableString {
  const _TranslatableString({required this.pt, required this.en, this.es})
    : super._();
  factory _TranslatableString.fromJson(Map<String, dynamic> json) =>
      _$TranslatableStringFromJson(json);

  @override
  final String pt;
  // Portuguese - required
  @override
  final String en;
  // English - required
  @override
  final String? es;

  /// Create a copy of TranslatableString
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TranslatableStringCopyWith<_TranslatableString> get copyWith =>
      __$TranslatableStringCopyWithImpl<_TranslatableString>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TranslatableStringToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TranslatableString &&
            (identical(other.pt, pt) || other.pt == pt) &&
            (identical(other.en, en) || other.en == en) &&
            (identical(other.es, es) || other.es == es));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, pt, en, es);

  @override
  String toString() {
    return 'TranslatableString(pt: $pt, en: $en, es: $es)';
  }
}

/// @nodoc
abstract mixin class _$TranslatableStringCopyWith<$Res>
    implements $TranslatableStringCopyWith<$Res> {
  factory _$TranslatableStringCopyWith(
    _TranslatableString value,
    $Res Function(_TranslatableString) _then,
  ) = __$TranslatableStringCopyWithImpl;
  @override
  @useResult
  $Res call({String pt, String en, String? es});
}

/// @nodoc
class __$TranslatableStringCopyWithImpl<$Res>
    implements _$TranslatableStringCopyWith<$Res> {
  __$TranslatableStringCopyWithImpl(this._self, this._then);

  final _TranslatableString _self;
  final $Res Function(_TranslatableString) _then;

  /// Create a copy of TranslatableString
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? pt = null, Object? en = null, Object? es = freezed}) {
    return _then(
      _TranslatableString(
        pt: null == pt
            ? _self.pt
            : pt // ignore: cast_nullable_to_non_nullable
                  as String,
        en: null == en
            ? _self.en
            : en // ignore: cast_nullable_to_non_nullable
                  as String,
        es: freezed == es
            ? _self.es
            : es // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
