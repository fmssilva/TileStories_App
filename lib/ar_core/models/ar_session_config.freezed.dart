// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ar_session_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ARSessionConfig {
  /// Enable image tracking
  bool get enableImageTracking;

  /// Enable plane detection (for placing 3D objects on surfaces)
  bool get enablePlaneDetection;

  /// Enable light estimation
  bool get enableLightEstimation;

  /// Maximum number of images to track simultaneously
  int get maxTrackedImages;

  /// Auto-focus enabled
  bool get autoFocus;

  /// Create a copy of ARSessionConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ARSessionConfigCopyWith<ARSessionConfig> get copyWith =>
      _$ARSessionConfigCopyWithImpl<ARSessionConfig>(
        this as ARSessionConfig,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ARSessionConfig &&
            (identical(other.enableImageTracking, enableImageTracking) ||
                other.enableImageTracking == enableImageTracking) &&
            (identical(other.enablePlaneDetection, enablePlaneDetection) ||
                other.enablePlaneDetection == enablePlaneDetection) &&
            (identical(other.enableLightEstimation, enableLightEstimation) ||
                other.enableLightEstimation == enableLightEstimation) &&
            (identical(other.maxTrackedImages, maxTrackedImages) ||
                other.maxTrackedImages == maxTrackedImages) &&
            (identical(other.autoFocus, autoFocus) ||
                other.autoFocus == autoFocus));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    enableImageTracking,
    enablePlaneDetection,
    enableLightEstimation,
    maxTrackedImages,
    autoFocus,
  );

  @override
  String toString() {
    return 'ARSessionConfig(enableImageTracking: $enableImageTracking, enablePlaneDetection: $enablePlaneDetection, enableLightEstimation: $enableLightEstimation, maxTrackedImages: $maxTrackedImages, autoFocus: $autoFocus)';
  }
}

/// @nodoc
abstract mixin class $ARSessionConfigCopyWith<$Res> {
  factory $ARSessionConfigCopyWith(
    ARSessionConfig value,
    $Res Function(ARSessionConfig) _then,
  ) = _$ARSessionConfigCopyWithImpl;
  @useResult
  $Res call({
    bool enableImageTracking,
    bool enablePlaneDetection,
    bool enableLightEstimation,
    int maxTrackedImages,
    bool autoFocus,
  });
}

/// @nodoc
class _$ARSessionConfigCopyWithImpl<$Res>
    implements $ARSessionConfigCopyWith<$Res> {
  _$ARSessionConfigCopyWithImpl(this._self, this._then);

  final ARSessionConfig _self;
  final $Res Function(ARSessionConfig) _then;

  /// Create a copy of ARSessionConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? enableImageTracking = null,
    Object? enablePlaneDetection = null,
    Object? enableLightEstimation = null,
    Object? maxTrackedImages = null,
    Object? autoFocus = null,
  }) {
    return _then(
      _self.copyWith(
        enableImageTracking: null == enableImageTracking
            ? _self.enableImageTracking
            : enableImageTracking // ignore: cast_nullable_to_non_nullable
                  as bool,
        enablePlaneDetection: null == enablePlaneDetection
            ? _self.enablePlaneDetection
            : enablePlaneDetection // ignore: cast_nullable_to_non_nullable
                  as bool,
        enableLightEstimation: null == enableLightEstimation
            ? _self.enableLightEstimation
            : enableLightEstimation // ignore: cast_nullable_to_non_nullable
                  as bool,
        maxTrackedImages: null == maxTrackedImages
            ? _self.maxTrackedImages
            : maxTrackedImages // ignore: cast_nullable_to_non_nullable
                  as int,
        autoFocus: null == autoFocus
            ? _self.autoFocus
            : autoFocus // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ARSessionConfig].
extension ARSessionConfigPatterns on ARSessionConfig {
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
    TResult Function(_ARSessionConfig value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig() when $default != null:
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
    TResult Function(_ARSessionConfig value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig():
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
    TResult? Function(_ARSessionConfig value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig() when $default != null:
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
      bool enableImageTracking,
      bool enablePlaneDetection,
      bool enableLightEstimation,
      int maxTrackedImages,
      bool autoFocus,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig() when $default != null:
        return $default(
          _that.enableImageTracking,
          _that.enablePlaneDetection,
          _that.enableLightEstimation,
          _that.maxTrackedImages,
          _that.autoFocus,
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
      bool enableImageTracking,
      bool enablePlaneDetection,
      bool enableLightEstimation,
      int maxTrackedImages,
      bool autoFocus,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig():
        return $default(
          _that.enableImageTracking,
          _that.enablePlaneDetection,
          _that.enableLightEstimation,
          _that.maxTrackedImages,
          _that.autoFocus,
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
      bool enableImageTracking,
      bool enablePlaneDetection,
      bool enableLightEstimation,
      int maxTrackedImages,
      bool autoFocus,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ARSessionConfig() when $default != null:
        return $default(
          _that.enableImageTracking,
          _that.enablePlaneDetection,
          _that.enableLightEstimation,
          _that.maxTrackedImages,
          _that.autoFocus,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ARSessionConfig implements ARSessionConfig {
  const _ARSessionConfig({
    this.enableImageTracking = true,
    this.enablePlaneDetection = false,
    this.enableLightEstimation = true,
    this.maxTrackedImages = 1,
    this.autoFocus = true,
  });

  /// Enable image tracking
  @override
  @JsonKey()
  final bool enableImageTracking;

  /// Enable plane detection (for placing 3D objects on surfaces)
  @override
  @JsonKey()
  final bool enablePlaneDetection;

  /// Enable light estimation
  @override
  @JsonKey()
  final bool enableLightEstimation;

  /// Maximum number of images to track simultaneously
  @override
  @JsonKey()
  final int maxTrackedImages;

  /// Auto-focus enabled
  @override
  @JsonKey()
  final bool autoFocus;

  /// Create a copy of ARSessionConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ARSessionConfigCopyWith<_ARSessionConfig> get copyWith =>
      __$ARSessionConfigCopyWithImpl<_ARSessionConfig>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ARSessionConfig &&
            (identical(other.enableImageTracking, enableImageTracking) ||
                other.enableImageTracking == enableImageTracking) &&
            (identical(other.enablePlaneDetection, enablePlaneDetection) ||
                other.enablePlaneDetection == enablePlaneDetection) &&
            (identical(other.enableLightEstimation, enableLightEstimation) ||
                other.enableLightEstimation == enableLightEstimation) &&
            (identical(other.maxTrackedImages, maxTrackedImages) ||
                other.maxTrackedImages == maxTrackedImages) &&
            (identical(other.autoFocus, autoFocus) ||
                other.autoFocus == autoFocus));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    enableImageTracking,
    enablePlaneDetection,
    enableLightEstimation,
    maxTrackedImages,
    autoFocus,
  );

  @override
  String toString() {
    return 'ARSessionConfig(enableImageTracking: $enableImageTracking, enablePlaneDetection: $enablePlaneDetection, enableLightEstimation: $enableLightEstimation, maxTrackedImages: $maxTrackedImages, autoFocus: $autoFocus)';
  }
}

/// @nodoc
abstract mixin class _$ARSessionConfigCopyWith<$Res>
    implements $ARSessionConfigCopyWith<$Res> {
  factory _$ARSessionConfigCopyWith(
    _ARSessionConfig value,
    $Res Function(_ARSessionConfig) _then,
  ) = __$ARSessionConfigCopyWithImpl;
  @override
  @useResult
  $Res call({
    bool enableImageTracking,
    bool enablePlaneDetection,
    bool enableLightEstimation,
    int maxTrackedImages,
    bool autoFocus,
  });
}

/// @nodoc
class __$ARSessionConfigCopyWithImpl<$Res>
    implements _$ARSessionConfigCopyWith<$Res> {
  __$ARSessionConfigCopyWithImpl(this._self, this._then);

  final _ARSessionConfig _self;
  final $Res Function(_ARSessionConfig) _then;

  /// Create a copy of ARSessionConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? enableImageTracking = null,
    Object? enablePlaneDetection = null,
    Object? enableLightEstimation = null,
    Object? maxTrackedImages = null,
    Object? autoFocus = null,
  }) {
    return _then(
      _ARSessionConfig(
        enableImageTracking: null == enableImageTracking
            ? _self.enableImageTracking
            : enableImageTracking // ignore: cast_nullable_to_non_nullable
                  as bool,
        enablePlaneDetection: null == enablePlaneDetection
            ? _self.enablePlaneDetection
            : enablePlaneDetection // ignore: cast_nullable_to_non_nullable
                  as bool,
        enableLightEstimation: null == enableLightEstimation
            ? _self.enableLightEstimation
            : enableLightEstimation // ignore: cast_nullable_to_non_nullable
                  as bool,
        maxTrackedImages: null == maxTrackedImages
            ? _self.maxTrackedImages
            : maxTrackedImages // ignore: cast_nullable_to_non_nullable
                  as int,
        autoFocus: null == autoFocus
            ? _self.autoFocus
            : autoFocus // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
