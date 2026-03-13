// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ar_reference_image.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ARReferenceImage {
  /// Unique identifier for this reference image
  String get id;

  /// Display name for the image
  String get name;

  /// Path to the image asset
  String get assetPath;

  /// Physical width of the image in meters
  /// Used to calculate scale and distance
  double get physicalWidth;

  /// Optional description
  String? get description;

  /// Create a copy of ARReferenceImage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARReferenceImageCopyWith<ARReferenceImage> get copyWith =>
      _$ARReferenceImageCopyWithImpl<ARReferenceImage>(
        this as ARReferenceImage,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARReferenceImage &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.assetPath, assetPath) ||
                other.assetPath == assetPath) &&
            (identical(other.physicalWidth, physicalWidth) ||
                other.physicalWidth == physicalWidth) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, assetPath, physicalWidth, description);

  @override
  String toString() {
    return 'ARReferenceImage(id: $id, name: $name, assetPath: $assetPath, physicalWidth: $physicalWidth, description: $description)';
  }
}

/// @nodoc
abstract mixin class $ARReferenceImageCopyWith<$Res> {
  factory $ARReferenceImageCopyWith(
    ARReferenceImage value,
    $Res Function(ARReferenceImage) _then,
  ) = _$ARReferenceImageCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String name,
    String assetPath,
    double physicalWidth,
    String? description,
  });
}

/// @nodoc
class _$ARReferenceImageCopyWithImpl<$Res>
    implements $ARReferenceImageCopyWith<$Res> {
  _$ARReferenceImageCopyWithImpl(this._self, this._then);

  final ARReferenceImage _self;
  final $Res Function(ARReferenceImage) _then;

  /// Create a copy of ARReferenceImage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? assetPath = null,
    Object? physicalWidth = null,
    Object? description = freezed,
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
                  as String,
        assetPath: null == assetPath
            ? _self.assetPath
            : assetPath // ignore: cast_nullable_to_non_nullable
                  as String,
        physicalWidth: null == physicalWidth
            ? _self.physicalWidth
            : physicalWidth // ignore: cast_nullable_to_non_nullable
                  as double,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ARReferenceImage].
extension ARReferenceImagePatterns on ARReferenceImage {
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
    TResult Function(_ARReferenceImage value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage() when $default != null:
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
    TResult Function(_ARReferenceImage value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage():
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
    TResult? Function(_ARReferenceImage value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage() when $default != null:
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
      String name,
      String assetPath,
      double physicalWidth,
      String? description,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.assetPath,
          _that.physicalWidth,
          _that.description,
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
      String name,
      String assetPath,
      double physicalWidth,
      String? description,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage():
        return $default(
          _that.id,
          _that.name,
          _that.assetPath,
          _that.physicalWidth,
          _that.description,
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
      String name,
      String assetPath,
      double physicalWidth,
      String? description,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARReferenceImage() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.assetPath,
          _that.physicalWidth,
          _that.description,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ARReferenceImage implements ARReferenceImage {
  const _ARReferenceImage({
    required this.id,
    required this.name,
    required this.assetPath,
    required this.physicalWidth,
    this.description,
  });

  /// Unique identifier for this reference image
  @override
  final String id;

  /// Display name for the image
  @override
  final String name;

  /// Path to the image asset
  @override
  final String assetPath;

  /// Physical width of the image in meters
  /// Used to calculate scale and distance
  @override
  final double physicalWidth;

  /// Optional description
  @override
  final String? description;

  /// Create a copy of ARReferenceImage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ARReferenceImageCopyWith<_ARReferenceImage> get copyWith =>
      __$ARReferenceImageCopyWithImpl<_ARReferenceImage>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ARReferenceImage &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.assetPath, assetPath) ||
                other.assetPath == assetPath) &&
            (identical(other.physicalWidth, physicalWidth) ||
                other.physicalWidth == physicalWidth) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, name, assetPath, physicalWidth, description);

  @override
  String toString() {
    return 'ARReferenceImage(id: $id, name: $name, assetPath: $assetPath, physicalWidth: $physicalWidth, description: $description)';
  }
}

/// @nodoc
abstract mixin class _$ARReferenceImageCopyWith<$Res>
    implements $ARReferenceImageCopyWith<$Res> {
  factory _$ARReferenceImageCopyWith(
    _ARReferenceImage value,
    $Res Function(_ARReferenceImage) _then,
  ) = __$ARReferenceImageCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String assetPath,
    double physicalWidth,
    String? description,
  });
}

/// @nodoc
class __$ARReferenceImageCopyWithImpl<$Res>
    implements _$ARReferenceImageCopyWith<$Res> {
  __$ARReferenceImageCopyWithImpl(this._self, this._then);

  final _ARReferenceImage _self;
  final $Res Function(_ARReferenceImage) _then;

  /// Create a copy of ARReferenceImage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? assetPath = null,
    Object? physicalWidth = null,
    Object? description = freezed,
  }) {
    return _then(
      _ARReferenceImage(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        assetPath: null == assetPath
            ? _self.assetPath
            : assetPath // ignore: cast_nullable_to_non_nullable
                  as String,
        physicalWidth: null == physicalWidth
            ? _self.physicalWidth
            : physicalWidth // ignore: cast_nullable_to_non_nullable
                  as double,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
