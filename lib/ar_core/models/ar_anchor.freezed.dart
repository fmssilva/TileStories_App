// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ar_anchor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ARAnchor {
  /// Unique identifier for this anchor
  String get id;

  /// The ID of the reference image this anchor is tracking
  String get imageId;

  /// Transform representing the anchor's position and rotation
  ARTransform get transform;

  /// Confidence level of tracking (0.0 - 1.0)
  /// 1.0 = perfect tracking, 0.0 = lost tracking
  double get confidence;

  /// Timestamp of last update
  DateTime get lastUpdate;

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARAnchorCopyWith<ARAnchor> get copyWith =>
      _$ARAnchorCopyWithImpl<ARAnchor>(this as ARAnchor, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARAnchor &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.imageId, imageId) || other.imageId == imageId) &&
            (identical(other.transform, transform) ||
                other.transform == transform) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.lastUpdate, lastUpdate) ||
                other.lastUpdate == lastUpdate));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, imageId, transform, confidence, lastUpdate);

  @override
  String toString() {
    return 'ARAnchor(id: $id, imageId: $imageId, transform: $transform, confidence: $confidence, lastUpdate: $lastUpdate)';
  }
}

/// @nodoc
abstract mixin class $ARAnchorCopyWith<$Res> {
  factory $ARAnchorCopyWith(ARAnchor value, $Res Function(ARAnchor) _then) =
      _$ARAnchorCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String imageId,
    ARTransform transform,
    double confidence,
    DateTime lastUpdate,
  });

  $ARTransformCopyWith<$Res> get transform;
}

/// @nodoc
class _$ARAnchorCopyWithImpl<$Res> implements $ARAnchorCopyWith<$Res> {
  _$ARAnchorCopyWithImpl(this._self, this._then);

  final ARAnchor _self;
  final $Res Function(ARAnchor) _then;

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? imageId = null,
    Object? transform = null,
    Object? confidence = null,
    Object? lastUpdate = null,
  }) {
    return _then(
      _self.copyWith(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageId: null == imageId
            ? _self.imageId
            : imageId // ignore: cast_nullable_to_non_nullable
                  as String,
        transform: null == transform
            ? _self.transform
            : transform // ignore: cast_nullable_to_non_nullable
                  as ARTransform,
        confidence: null == confidence
            ? _self.confidence
            : confidence // ignore: cast_nullable_to_non_nullable
                  as double,
        lastUpdate: null == lastUpdate
            ? _self.lastUpdate
            : lastUpdate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ARTransformCopyWith<$Res> get transform {
    return $ARTransformCopyWith<$Res>(_self.transform, (value) {
      return _then(_self.copyWith(transform: value));
    });
  }
}

/// Adds pattern-matching-related methods to [ARAnchor].
extension ARAnchorPatterns on ARAnchor {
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
    TResult Function(_ARAnchor value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARAnchor() when $default != null:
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
    TResult Function(_ARAnchor value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARAnchor():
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
    TResult? Function(_ARAnchor value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARAnchor() when $default != null:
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
      String imageId,
      ARTransform transform,
      double confidence,
      DateTime lastUpdate,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARAnchor() when $default != null:
        return $default(
          _that.id,
          _that.imageId,
          _that.transform,
          _that.confidence,
          _that.lastUpdate,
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
      String imageId,
      ARTransform transform,
      double confidence,
      DateTime lastUpdate,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARAnchor():
        return $default(
          _that.id,
          _that.imageId,
          _that.transform,
          _that.confidence,
          _that.lastUpdate,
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
      String imageId,
      ARTransform transform,
      double confidence,
      DateTime lastUpdate,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARAnchor() when $default != null:
        return $default(
          _that.id,
          _that.imageId,
          _that.transform,
          _that.confidence,
          _that.lastUpdate,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ARAnchor implements ARAnchor {
  const _ARAnchor({
    required this.id,
    required this.imageId,
    required this.transform,
    this.confidence = 1.0,
    required this.lastUpdate,
  });

  /// Unique identifier for this anchor
  @override
  final String id;

  /// The ID of the reference image this anchor is tracking
  @override
  final String imageId;

  /// Transform representing the anchor's position and rotation
  @override
  final ARTransform transform;

  /// Confidence level of tracking (0.0 - 1.0)
  /// 1.0 = perfect tracking, 0.0 = lost tracking
  @override
  @JsonKey()
  final double confidence;

  /// Timestamp of last update
  @override
  final DateTime lastUpdate;

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ARAnchorCopyWith<_ARAnchor> get copyWith =>
      __$ARAnchorCopyWithImpl<_ARAnchor>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ARAnchor &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.imageId, imageId) || other.imageId == imageId) &&
            (identical(other.transform, transform) ||
                other.transform == transform) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.lastUpdate, lastUpdate) ||
                other.lastUpdate == lastUpdate));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, imageId, transform, confidence, lastUpdate);

  @override
  String toString() {
    return 'ARAnchor(id: $id, imageId: $imageId, transform: $transform, confidence: $confidence, lastUpdate: $lastUpdate)';
  }
}

/// @nodoc
abstract mixin class _$ARAnchorCopyWith<$Res>
    implements $ARAnchorCopyWith<$Res> {
  factory _$ARAnchorCopyWith(_ARAnchor value, $Res Function(_ARAnchor) _then) =
      __$ARAnchorCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String imageId,
    ARTransform transform,
    double confidence,
    DateTime lastUpdate,
  });

  @override
  $ARTransformCopyWith<$Res> get transform;
}

/// @nodoc
class __$ARAnchorCopyWithImpl<$Res> implements _$ARAnchorCopyWith<$Res> {
  __$ARAnchorCopyWithImpl(this._self, this._then);

  final _ARAnchor _self;
  final $Res Function(_ARAnchor) _then;

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? imageId = null,
    Object? transform = null,
    Object? confidence = null,
    Object? lastUpdate = null,
  }) {
    return _then(
      _ARAnchor(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        imageId: null == imageId
            ? _self.imageId
            : imageId // ignore: cast_nullable_to_non_nullable
                  as String,
        transform: null == transform
            ? _self.transform
            : transform // ignore: cast_nullable_to_non_nullable
                  as ARTransform,
        confidence: null == confidence
            ? _self.confidence
            : confidence // ignore: cast_nullable_to_non_nullable
                  as double,
        lastUpdate: null == lastUpdate
            ? _self.lastUpdate
            : lastUpdate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of ARAnchor
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ARTransformCopyWith<$Res> get transform {
    return $ARTransformCopyWith<$Res>(_self.transform, (value) {
      return _then(_self.copyWith(transform: value));
    });
  }
}
