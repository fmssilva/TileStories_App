// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ar_renderable.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ARRenderable {
  String get id;
  Offset get imageCoordinate;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARRenderableCopyWith<ARRenderable> get copyWith =>
      _$ARRenderableCopyWithImpl<ARRenderable>(
        this as ARRenderable,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARRenderable &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.imageCoordinate, imageCoordinate) ||
                other.imageCoordinate == imageCoordinate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, imageCoordinate);

  @override
  String toString() {
    return 'ARRenderable(id: $id, imageCoordinate: $imageCoordinate)';
  }
}

/// @nodoc
abstract mixin class $ARRenderableCopyWith<$Res> {
  factory $ARRenderableCopyWith(
    ARRenderable value,
    $Res Function(ARRenderable) _then,
  ) = _$ARRenderableCopyWithImpl;
  @useResult
  $Res call({String id, Offset imageCoordinate});
}

/// @nodoc
class _$ARRenderableCopyWithImpl<$Res> implements $ARRenderableCopyWith<$Res> {
  _$ARRenderableCopyWithImpl(this._self, this._then);

  final ARRenderable _self;
  final $Res Function(ARRenderable) _then;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null, Object? imageCoordinate = null}) {
    return _then(
      _self.copyWith(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageCoordinate: null == imageCoordinate
            ? _self.imageCoordinate
            : imageCoordinate // ignore: cast_nullable_to_non_nullable
                  as Offset,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ARRenderable].
extension ARRenderablePatterns on ARRenderable {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(ARMarkerRenderable value)? marker,
    TResult Function(ARModelRenderable value)? model3D,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable() when marker != null:
        return marker(_that);
      case ARModelRenderable() when model3D != null:
        return model3D(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(ARMarkerRenderable value) marker,
    required TResult Function(ARModelRenderable value) model3D,
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable():
        return marker(_that);
      case ARModelRenderable():
        return model3D(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(ARMarkerRenderable value)? marker,
    TResult? Function(ARModelRenderable value)? model3D,
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable() when marker != null:
        return marker(_that);
      case ARModelRenderable() when model3D != null:
        return model3D(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(
      String id,
      Offset imageCoordinate,
      Widget Function(BuildContext) builder,
      Offset? screenPosition,
    )?
    marker,
    TResult Function(
      String id,
      Offset imageCoordinate,
      String modelPath,
      double scale,
    )?
    model3D,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable() when marker != null:
        return marker(
          _that.id,
          _that.imageCoordinate,
          _that.builder,
          _that.screenPosition,
        );
      case ARModelRenderable() when model3D != null:
        return model3D(
          _that.id,
          _that.imageCoordinate,
          _that.modelPath,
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
  TResult when<TResult extends Object?>({
    required TResult Function(
      String id,
      Offset imageCoordinate,
      Widget Function(BuildContext) builder,
      Offset? screenPosition,
    )
    marker,
    required TResult Function(
      String id,
      Offset imageCoordinate,
      String modelPath,
      double scale,
    )
    model3D,
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable():
        return marker(
          _that.id,
          _that.imageCoordinate,
          _that.builder,
          _that.screenPosition,
        );
      case ARModelRenderable():
        return model3D(
          _that.id,
          _that.imageCoordinate,
          _that.modelPath,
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(
      String id,
      Offset imageCoordinate,
      Widget Function(BuildContext) builder,
      Offset? screenPosition,
    )?
    marker,
    TResult? Function(
      String id,
      Offset imageCoordinate,
      String modelPath,
      double scale,
    )?
    model3D,
  }) {
    final _that = this;
    switch (_that) {
      case ARMarkerRenderable() when marker != null:
        return marker(
          _that.id,
          _that.imageCoordinate,
          _that.builder,
          _that.screenPosition,
        );
      case ARModelRenderable() when model3D != null:
        return model3D(
          _that.id,
          _that.imageCoordinate,
          _that.modelPath,
          _that.scale,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class ARMarkerRenderable implements ARRenderable {
  const ARMarkerRenderable({
    required this.id,
    required this.imageCoordinate,
    required this.builder,
    this.screenPosition,
  });

  @override
  final String id;
  @override
  final Offset imageCoordinate;
  final Widget Function(BuildContext) builder;
  final Offset? screenPosition;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARMarkerRenderableCopyWith<ARMarkerRenderable> get copyWith =>
      _$ARMarkerRenderableCopyWithImpl<ARMarkerRenderable>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARMarkerRenderable &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.imageCoordinate, imageCoordinate) ||
                other.imageCoordinate == imageCoordinate) &&
            (identical(other.builder, builder) || other.builder == builder) &&
            (identical(other.screenPosition, screenPosition) ||
                other.screenPosition == screenPosition));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, imageCoordinate, builder, screenPosition);

  @override
  String toString() {
    return 'ARRenderable.marker(id: $id, imageCoordinate: $imageCoordinate, builder: $builder, screenPosition: $screenPosition)';
  }
}

/// @nodoc
abstract mixin class $ARMarkerRenderableCopyWith<$Res>
    implements $ARRenderableCopyWith<$Res> {
  factory $ARMarkerRenderableCopyWith(
    ARMarkerRenderable value,
    $Res Function(ARMarkerRenderable) _then,
  ) = _$ARMarkerRenderableCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    Offset imageCoordinate,
    Widget Function(BuildContext) builder,
    Offset? screenPosition,
  });
}

/// @nodoc
class _$ARMarkerRenderableCopyWithImpl<$Res>
    implements $ARMarkerRenderableCopyWith<$Res> {
  _$ARMarkerRenderableCopyWithImpl(this._self, this._then);

  final ARMarkerRenderable _self;
  final $Res Function(ARMarkerRenderable) _then;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? imageCoordinate = null,
    Object? builder = null,
    Object? screenPosition = freezed,
  }) {
    return _then(
      ARMarkerRenderable(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageCoordinate: null == imageCoordinate
            ? _self.imageCoordinate
            : imageCoordinate // ignore: cast_nullable_to_non_nullable
                  as Offset,
        builder: null == builder
            ? _self.builder
            : builder // ignore: cast_nullable_to_non_nullable
                  as Widget Function(BuildContext),
        screenPosition: freezed == screenPosition
            ? _self.screenPosition
            : screenPosition // ignore: cast_nullable_to_non_nullable
                  as Offset?,
      ),
    );
  }
}

/// @nodoc

class ARModelRenderable implements ARRenderable {
  const ARModelRenderable({
    required this.id,
    required this.imageCoordinate,
    required this.modelPath,
    this.scale = 1.0,
  });

  @override
  final String id;
  @override
  final Offset imageCoordinate;
  final String modelPath;
  @JsonKey()
  final double scale;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARModelRenderableCopyWith<ARModelRenderable> get copyWith =>
      _$ARModelRenderableCopyWithImpl<ARModelRenderable>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARModelRenderable &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.imageCoordinate, imageCoordinate) ||
                other.imageCoordinate == imageCoordinate) &&
            (identical(other.modelPath, modelPath) ||
                other.modelPath == modelPath) &&
            (identical(other.scale, scale) || other.scale == scale));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, imageCoordinate, modelPath, scale);

  @override
  String toString() {
    return 'ARRenderable.model3D(id: $id, imageCoordinate: $imageCoordinate, modelPath: $modelPath, scale: $scale)';
  }
}

/// @nodoc
abstract mixin class $ARModelRenderableCopyWith<$Res>
    implements $ARRenderableCopyWith<$Res> {
  factory $ARModelRenderableCopyWith(
    ARModelRenderable value,
    $Res Function(ARModelRenderable) _then,
  ) = _$ARModelRenderableCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    Offset imageCoordinate,
    String modelPath,
    double scale,
  });
}

/// @nodoc
class _$ARModelRenderableCopyWithImpl<$Res>
    implements $ARModelRenderableCopyWith<$Res> {
  _$ARModelRenderableCopyWithImpl(this._self, this._then);

  final ARModelRenderable _self;
  final $Res Function(ARModelRenderable) _then;

  /// Create a copy of ARRenderable
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? imageCoordinate = null,
    Object? modelPath = null,
    Object? scale = null,
  }) {
    return _then(
      ARModelRenderable(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageCoordinate: null == imageCoordinate
            ? _self.imageCoordinate
            : imageCoordinate // ignore: cast_nullable_to_non_nullable
                  as Offset,
        modelPath: null == modelPath
            ? _self.modelPath
            : modelPath // ignore: cast_nullable_to_non_nullable
                  as String,
        scale: null == scale
            ? _self.scale
            : scale // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}
