// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ar_transform.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ARTransform {
  /// Transformation matrix combining translation, rotation, and scale
  Matrix4 get matrix;

  /// Position in 3D space (x, y, z)
  Offset get position;

  /// Rotation in degrees around each axis
  Offset get rotation;

  /// Scale factor (1.0 = normal size)
  double get scale;

  /// Create a copy of ARTransform
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARTransformCopyWith<ARTransform> get copyWith =>
      _$ARTransformCopyWithImpl<ARTransform>(this as ARTransform, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARTransform &&
            (identical(other.matrix, matrix) || other.matrix == matrix) &&
            (identical(other.position, position) ||
                other.position == position) &&
            (identical(other.rotation, rotation) ||
                other.rotation == rotation) &&
            (identical(other.scale, scale) || other.scale == scale));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, matrix, position, rotation, scale);

  @override
  String toString() {
    return 'ARTransform(matrix: $matrix, position: $position, rotation: $rotation, scale: $scale)';
  }
}

/// @nodoc
abstract mixin class $ARTransformCopyWith<$Res> {
  factory $ARTransformCopyWith(
    ARTransform value,
    $Res Function(ARTransform) _then,
  ) = _$ARTransformCopyWithImpl;
  @useResult
  $Res call({Matrix4 matrix, Offset position, Offset rotation, double scale});
}

/// @nodoc
class _$ARTransformCopyWithImpl<$Res> implements $ARTransformCopyWith<$Res> {
  _$ARTransformCopyWithImpl(this._self, this._then);

  final ARTransform _self;
  final $Res Function(ARTransform) _then;

  /// Create a copy of ARTransform
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? matrix = null,
    Object? position = null,
    Object? rotation = null,
    Object? scale = null,
  }) {
    return _then(
      _self.copyWith(
        matrix: null == matrix
            ? _self.matrix
            : matrix // ignore: cast_nullable_to_non_nullable
                  as Matrix4,
        position: null == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as Offset,
        rotation: null == rotation
            ? _self.rotation
            : rotation // ignore: cast_nullable_to_non_nullable
                  as Offset,
        scale: null == scale
            ? _self.scale
            : scale // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ARTransform].
extension ARTransformPatterns on ARTransform {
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
    TResult Function(_ARTransform value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARTransform() when $default != null:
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
    TResult Function(_ARTransform value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARTransform():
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
    TResult? Function(_ARTransform value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARTransform() when $default != null:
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
      Matrix4 matrix,
      Offset position,
      Offset rotation,
      double scale,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARTransform() when $default != null:
        return $default(
          _that.matrix,
          _that.position,
          _that.rotation,
          _that.scale,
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
      Matrix4 matrix,
      Offset position,
      Offset rotation,
      double scale,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARTransform():
        return $default(
          _that.matrix,
          _that.position,
          _that.rotation,
          _that.scale,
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
      Matrix4 matrix,
      Offset position,
      Offset rotation,
      double scale,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARTransform() when $default != null:
        return $default(
          _that.matrix,
          _that.position,
          _that.rotation,
          _that.scale,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ARTransform implements ARTransform {
  const _ARTransform({
    required this.matrix,
    required this.position,
    this.rotation = Offset.zero,
    this.scale = 1.0,
  });

  /// Transformation matrix combining translation, rotation, and scale
  @override
  final Matrix4 matrix;

  /// Position in 3D space (x, y, z)
  @override
  final Offset position;

  /// Rotation in degrees around each axis
  @override
  @JsonKey()
  final Offset rotation;

  /// Scale factor (1.0 = normal size)
  @override
  @JsonKey()
  final double scale;

  /// Create a copy of ARTransform
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ARTransformCopyWith<_ARTransform> get copyWith =>
      __$ARTransformCopyWithImpl<_ARTransform>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ARTransform &&
            (identical(other.matrix, matrix) || other.matrix == matrix) &&
            (identical(other.position, position) ||
                other.position == position) &&
            (identical(other.rotation, rotation) ||
                other.rotation == rotation) &&
            (identical(other.scale, scale) || other.scale == scale));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, matrix, position, rotation, scale);

  @override
  String toString() {
    return 'ARTransform(matrix: $matrix, position: $position, rotation: $rotation, scale: $scale)';
  }
}

/// @nodoc
abstract mixin class _$ARTransformCopyWith<$Res>
    implements $ARTransformCopyWith<$Res> {
  factory _$ARTransformCopyWith(
    _ARTransform value,
    $Res Function(_ARTransform) _then,
  ) = __$ARTransformCopyWithImpl;
  @override
  @useResult
  $Res call({Matrix4 matrix, Offset position, Offset rotation, double scale});
}

/// @nodoc
class __$ARTransformCopyWithImpl<$Res> implements _$ARTransformCopyWith<$Res> {
  __$ARTransformCopyWithImpl(this._self, this._then);

  final _ARTransform _self;
  final $Res Function(_ARTransform) _then;

  /// Create a copy of ARTransform
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? matrix = null,
    Object? position = null,
    Object? rotation = null,
    Object? scale = null,
  }) {
    return _then(
      _ARTransform(
        matrix: null == matrix
            ? _self.matrix
            : matrix // ignore: cast_nullable_to_non_nullable
                  as Matrix4,
        position: null == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as Offset,
        rotation: null == rotation
            ? _self.rotation
            : rotation // ignore: cast_nullable_to_non_nullable
                  as Offset,
        scale: null == scale
            ? _self.scale
            : scale // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}
