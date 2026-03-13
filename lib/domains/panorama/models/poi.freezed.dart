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

  /// Name of the building in multiple languages.
  TranslatableString get name;

  /// Legacy category string — kept for backward-compat with existing JSON.
  /// New code should use [poiTypeEnum] via the POIX extension.
  /// Values: "power", "religious", "civil", "maritime", "residential",
  ///         "military", "infrastructure", "landscape", "commerce"
  String get category;

  /// Horizontal position as percentage (0.0 - 1.0). 0.0 = leftmost edge.
  double get x;

  /// Vertical position as percentage (0.0 - 1.0). 0.0 = top edge.
  double get y;

  /// Description with historical information in multiple languages.
  TranslatableString get description;

  /// 3-state outcome from the 1755 Lisbon earthquake.
  /// "intact" | "damaged" | "destroyed"
  String get survivalStatus;

  /// Earthquake destruction level 0–100.
  /// 0 = fully intact, 100 = completely vanished.
  /// Drives marker border color (green→red spectrum) and style (solid→dotted).
  /// Defaults to 0 (intact) when omitted from JSON.
  int get destructionLevel;

  /// Optional URL of a current-day photograph of the building (or its site).
  /// Used by the "Then vs Now" widget. Content-gated — null until sourced.
  String? get currentPhotoUrl;

  /// Display priority for marker crowding resolution (1=most important, 5=least).
  int get priority;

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
            (identical(other.survivalStatus, survivalStatus) ||
                other.survivalStatus == survivalStatus) &&
            (identical(other.destructionLevel, destructionLevel) ||
                other.destructionLevel == destructionLevel) &&
            (identical(other.currentPhotoUrl, currentPhotoUrl) ||
                other.currentPhotoUrl == currentPhotoUrl) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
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
    survivalStatus,
    destructionLevel,
    currentPhotoUrl,
    priority,
  );

  @override
  String toString() {
    return 'POI(id: $id, name: $name, category: $category, x: $x, y: $y, description: $description, survivalStatus: $survivalStatus, destructionLevel: $destructionLevel, currentPhotoUrl: $currentPhotoUrl, priority: $priority)';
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
    String survivalStatus,
    int destructionLevel,
    String? currentPhotoUrl,
    int priority,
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
    Object? survivalStatus = null,
    Object? destructionLevel = null,
    Object? currentPhotoUrl = freezed,
    Object? priority = null,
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
        survivalStatus: null == survivalStatus
            ? _self.survivalStatus
            : survivalStatus // ignore: cast_nullable_to_non_nullable
                  as String,
        destructionLevel: null == destructionLevel
            ? _self.destructionLevel
            : destructionLevel // ignore: cast_nullable_to_non_nullable
                  as int,
        currentPhotoUrl: freezed == currentPhotoUrl
            ? _self.currentPhotoUrl
            : currentPhotoUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        priority: null == priority
            ? _self.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as int,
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
      String survivalStatus,
      int destructionLevel,
      String? currentPhotoUrl,
      int priority,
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
          _that.survivalStatus,
          _that.destructionLevel,
          _that.currentPhotoUrl,
          _that.priority,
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
      String survivalStatus,
      int destructionLevel,
      String? currentPhotoUrl,
      int priority,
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
          _that.survivalStatus,
          _that.destructionLevel,
          _that.currentPhotoUrl,
          _that.priority,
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
      String survivalStatus,
      int destructionLevel,
      String? currentPhotoUrl,
      int priority,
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
          _that.survivalStatus,
          _that.destructionLevel,
          _that.currentPhotoUrl,
          _that.priority,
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
    required this.survivalStatus,
    this.destructionLevel = 0,
    this.currentPhotoUrl,
    this.priority = 5,
  });
  factory _POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);

  @override
  final String id;

  /// Name of the building in multiple languages.
  @override
  final TranslatableString name;

  /// Legacy category string — kept for backward-compat with existing JSON.
  /// New code should use [poiTypeEnum] via the POIX extension.
  /// Values: "power", "religious", "civil", "maritime", "residential",
  ///         "military", "infrastructure", "landscape", "commerce"
  @override
  final String category;

  /// Horizontal position as percentage (0.0 - 1.0). 0.0 = leftmost edge.
  @override
  final double x;

  /// Vertical position as percentage (0.0 - 1.0). 0.0 = top edge.
  @override
  final double y;

  /// Description with historical information in multiple languages.
  @override
  final TranslatableString description;

  /// 3-state outcome from the 1755 Lisbon earthquake.
  /// "intact" | "damaged" | "destroyed"
  @override
  final String survivalStatus;

  /// Earthquake destruction level 0–100.
  /// 0 = fully intact, 100 = completely vanished.
  /// Drives marker border color (green→red spectrum) and style (solid→dotted).
  /// Defaults to 0 (intact) when omitted from JSON.
  @override
  @JsonKey()
  final int destructionLevel;

  /// Optional URL of a current-day photograph of the building (or its site).
  /// Used by the "Then vs Now" widget. Content-gated — null until sourced.
  @override
  final String? currentPhotoUrl;

  /// Display priority for marker crowding resolution (1=most important, 5=least).
  @override
  @JsonKey()
  final int priority;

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
            (identical(other.survivalStatus, survivalStatus) ||
                other.survivalStatus == survivalStatus) &&
            (identical(other.destructionLevel, destructionLevel) ||
                other.destructionLevel == destructionLevel) &&
            (identical(other.currentPhotoUrl, currentPhotoUrl) ||
                other.currentPhotoUrl == currentPhotoUrl) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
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
    survivalStatus,
    destructionLevel,
    currentPhotoUrl,
    priority,
  );

  @override
  String toString() {
    return 'POI(id: $id, name: $name, category: $category, x: $x, y: $y, description: $description, survivalStatus: $survivalStatus, destructionLevel: $destructionLevel, currentPhotoUrl: $currentPhotoUrl, priority: $priority)';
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
    String survivalStatus,
    int destructionLevel,
    String? currentPhotoUrl,
    int priority,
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
    Object? survivalStatus = null,
    Object? destructionLevel = null,
    Object? currentPhotoUrl = freezed,
    Object? priority = null,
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
        survivalStatus: null == survivalStatus
            ? _self.survivalStatus
            : survivalStatus // ignore: cast_nullable_to_non_nullable
                  as String,
        destructionLevel: null == destructionLevel
            ? _self.destructionLevel
            : destructionLevel // ignore: cast_nullable_to_non_nullable
                  as int,
        currentPhotoUrl: freezed == currentPhotoUrl
            ? _self.currentPhotoUrl
            : currentPhotoUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        priority: null == priority
            ? _self.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as int,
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
