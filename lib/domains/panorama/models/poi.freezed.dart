// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'poi.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$POI {
  String get id;

  /// Name of the building in multiple languages
  /// Example: { pt: "Castelo de São Jorge", en: "St. George's Castle" }
  TranslatableString get name;

  /// Category/type of building
  /// Values: "power", "religious", "civil", "maritime"
  String get category;

  /// Horizontal position as percentage (0.0 - 1.0)
  /// 0.0 = leftmost edge, 1.0 = rightmost edge
  double get x;

  /// Vertical position as percentage (0.0 - 1.0)
  /// 0.0 = top edge, 1.0 = bottom edge
  double get y;

  /// Description with historical information in multiple languages
  TranslatableString get description;

  /// Did this building survive the 1755 Lisbon earthquake?
  /// true = survived, false = destroyed
  bool get survived1755;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $POICopyWith<POI> get copyWith =>
      _$POICopyWithImpl<POI>(this as POI, _$identity);

  /// Serializes this POI to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is POI &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.x, x) || other.x == x) &&
            (identical(other.y, y) || other.y == y) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.survived1755, survived1755) ||
                other.survived1755 == survived1755));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    category,
    x,
    y,
    description,
    survived1755,
  );

  @override
  String toString() {
    return 'POI(id: $id, name: $name, category: $category, x: $x, y: $y, description: $description, survived1755: $survived1755)';
  }
}

/// @nodoc
abstract mixin class $POICopyWith<$Res> {
  factory $POICopyWith(POI value, $Res Function(POI) _then) = _$POICopyWithImpl;
  @useResult
  $Res call({
    String id,
    TranslatableString name,
    String category,
    double x,
    double y,
    TranslatableString description,
    bool survived1755,
  });

  $TranslatableStringCopyWith<$Res> get name;
  $TranslatableStringCopyWith<$Res> get description;
}

/// @nodoc
class _$POICopyWithImpl<$Res> implements $POICopyWith<$Res> {
  _$POICopyWithImpl(this._self, this._then);

  final POI _self;
  final $Res Function(POI) _then;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? x = null,
    Object? y = null,
    Object? description = null,
    Object? survived1755 = null,
  }) {
    return _then(
      _self.copyWith(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as TranslatableString,
        category: null == category
            ? _self.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        x: null == x
            ? _self.x
            : x // ignore: cast_nullable_to_non_nullable
                  as double,
        y: null == y
            ? _self.y
            : y // ignore: cast_nullable_to_non_nullable
                  as double,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as TranslatableString,
        survived1755: null == survived1755
            ? _self.survived1755
            : survived1755 // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TranslatableStringCopyWith<$Res> get name {
    return $TranslatableStringCopyWith<$Res>(_self.name, (value) {
      return _then(_self.copyWith(name: value));
    });
  }

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TranslatableStringCopyWith<$Res> get description {
    return $TranslatableStringCopyWith<$Res>(_self.description, (value) {
      return _then(_self.copyWith(description: value));
    });
  }
}

/// Adds pattern-matching-related methods to [POI].
extension POIPatterns on POI {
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
    TResult Function(_POI value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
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
  TResult map<TResult extends Object?>(TResult Function(_POI value) $default) {
    final _that = this;
    switch (_that) {
      case _POI():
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
    TResult? Function(_POI value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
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
    TResult Function(
      String id,
      TranslatableString name,
      String category,
      double x,
      double y,
      TranslatableString description,
      bool survived1755,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.category,
          _that.x,
          _that.y,
          _that.description,
          _that.survived1755,
        );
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
    TResult Function(
      String id,
      TranslatableString name,
      String category,
      double x,
      double y,
      TranslatableString description,
      bool survived1755,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI():
        return $default(
          _that.id,
          _that.name,
          _that.category,
          _that.x,
          _that.y,
          _that.description,
          _that.survived1755,
        );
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
    TResult? Function(
      String id,
      TranslatableString name,
      String category,
      double x,
      double y,
      TranslatableString description,
      bool survived1755,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _POI() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.category,
          _that.x,
          _that.y,
          _that.description,
          _that.survived1755,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _POI implements POI {
  const _POI({
    required this.id,
    required this.name,
    required this.category,
    required this.x,
    required this.y,
    required this.description,
    required this.survived1755,
  });
  factory _POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);

  @override
  final String id;

  /// Name of the building in multiple languages
  /// Example: { pt: "Castelo de São Jorge", en: "St. George's Castle" }
  @override
  final TranslatableString name;

  /// Category/type of building
  /// Values: "power", "religious", "civil", "maritime"
  @override
  final String category;

  /// Horizontal position as percentage (0.0 - 1.0)
  /// 0.0 = leftmost edge, 1.0 = rightmost edge
  @override
  final double x;

  /// Vertical position as percentage (0.0 - 1.0)
  /// 0.0 = top edge, 1.0 = bottom edge
  @override
  final double y;

  /// Description with historical information in multiple languages
  @override
  final TranslatableString description;

  /// Did this building survive the 1755 Lisbon earthquake?
  /// true = survived, false = destroyed
  @override
  final bool survived1755;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$POICopyWith<_POI> get copyWith =>
      __$POICopyWithImpl<_POI>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$POIToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _POI &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.x, x) || other.x == x) &&
            (identical(other.y, y) || other.y == y) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.survived1755, survived1755) ||
                other.survived1755 == survived1755));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    category,
    x,
    y,
    description,
    survived1755,
  );

  @override
  String toString() {
    return 'POI(id: $id, name: $name, category: $category, x: $x, y: $y, description: $description, survived1755: $survived1755)';
  }
}

/// @nodoc
abstract mixin class _$POICopyWith<$Res> implements $POICopyWith<$Res> {
  factory _$POICopyWith(_POI value, $Res Function(_POI) _then) =
      __$POICopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    TranslatableString name,
    String category,
    double x,
    double y,
    TranslatableString description,
    bool survived1755,
  });

  @override
  $TranslatableStringCopyWith<$Res> get name;
  @override
  $TranslatableStringCopyWith<$Res> get description;
}

/// @nodoc
class __$POICopyWithImpl<$Res> implements _$POICopyWith<$Res> {
  __$POICopyWithImpl(this._self, this._then);

  final _POI _self;
  final $Res Function(_POI) _then;

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? category = null,
    Object? x = null,
    Object? y = null,
    Object? description = null,
    Object? survived1755 = null,
  }) {
    return _then(
      _POI(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as TranslatableString,
        category: null == category
            ? _self.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        x: null == x
            ? _self.x
            : x // ignore: cast_nullable_to_non_nullable
                  as double,
        y: null == y
            ? _self.y
            : y // ignore: cast_nullable_to_non_nullable
                  as double,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as TranslatableString,
        survived1755: null == survived1755
            ? _self.survived1755
            : survived1755 // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TranslatableStringCopyWith<$Res> get name {
    return $TranslatableStringCopyWith<$Res>(_self.name, (value) {
      return _then(_self.copyWith(name: value));
    });
  }

  /// Create a copy of POI
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TranslatableStringCopyWith<$Res> get description {
    return $TranslatableStringCopyWith<$Res>(_self.description, (value) {
      return _then(_self.copyWith(description: value));
    });
  }
}
