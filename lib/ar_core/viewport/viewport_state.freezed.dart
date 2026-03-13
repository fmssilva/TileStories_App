// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'viewport_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ViewportState {
  /// 1.0 = full panel visible; >1.0 = zoomed in.
  double get zoomLevel;

  /// Normalised (0,0)–(1,1) center of the currently visible region.
  Offset get centerNormalized;

  /// Normalised rect of the currently visible region.
  Rect get visibleRegionNormalized;

  /// Whether the panorama is being shown via InteractiveViewer or live AR camera.
  ViewportMode get mode;

  /// Create a copy of ViewportState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ViewportStateCopyWith<ViewportState> get copyWith =>
      _$ViewportStateCopyWithImpl<ViewportState>(
        this as ViewportState,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ViewportState &&
            (identical(other.zoomLevel, zoomLevel) ||
                other.zoomLevel == zoomLevel) &&
            (identical(other.centerNormalized, centerNormalized) ||
                other.centerNormalized == centerNormalized) &&
            (identical(
                  other.visibleRegionNormalized,
                  visibleRegionNormalized,
                ) ||
                other.visibleRegionNormalized == visibleRegionNormalized) &&
            (identical(other.mode, mode) || other.mode == mode));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    zoomLevel,
    centerNormalized,
    visibleRegionNormalized,
    mode,
  );

  @override
  String toString() {
    return 'ViewportState(zoomLevel: $zoomLevel, centerNormalized: $centerNormalized, visibleRegionNormalized: $visibleRegionNormalized, mode: $mode)';
  }
}

/// @nodoc
abstract mixin class $ViewportStateCopyWith<$Res> {
  factory $ViewportStateCopyWith(
    ViewportState value,
    $Res Function(ViewportState) _then,
  ) = _$ViewportStateCopyWithImpl;
  @useResult
  $Res call({
    double zoomLevel,
    Offset centerNormalized,
    Rect visibleRegionNormalized,
    ViewportMode mode,
  });
}

/// @nodoc
class _$ViewportStateCopyWithImpl<$Res>
    implements $ViewportStateCopyWith<$Res> {
  _$ViewportStateCopyWithImpl(this._self, this._then);

  final ViewportState _self;
  final $Res Function(ViewportState) _then;

  /// Create a copy of ViewportState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? zoomLevel = null,
    Object? centerNormalized = null,
    Object? visibleRegionNormalized = null,
    Object? mode = null,
  }) {
    return _then(
      _self.copyWith(
        zoomLevel: null == zoomLevel
            ? _self.zoomLevel
            : zoomLevel // ignore: cast_nullable_to_non_nullable
                  as double,
        centerNormalized: null == centerNormalized
            ? _self.centerNormalized
            : centerNormalized // ignore: cast_nullable_to_non_nullable
                  as Offset,
        visibleRegionNormalized: null == visibleRegionNormalized
            ? _self.visibleRegionNormalized
            : visibleRegionNormalized // ignore: cast_nullable_to_non_nullable
                  as Rect,
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as ViewportMode,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ViewportState].
extension ViewportStatePatterns on ViewportState {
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
    TResult Function(_ViewportState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ViewportState() when $default != null:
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
    TResult Function(_ViewportState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ViewportState():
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
    TResult? Function(_ViewportState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ViewportState() when $default != null:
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
      double zoomLevel,
      Offset centerNormalized,
      Rect visibleRegionNormalized,
      ViewportMode mode,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ViewportState() when $default != null:
        return $default(
          _that.zoomLevel,
          _that.centerNormalized,
          _that.visibleRegionNormalized,
          _that.mode,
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
      double zoomLevel,
      Offset centerNormalized,
      Rect visibleRegionNormalized,
      ViewportMode mode,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ViewportState():
        return $default(
          _that.zoomLevel,
          _that.centerNormalized,
          _that.visibleRegionNormalized,
          _that.mode,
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
      double zoomLevel,
      Offset centerNormalized,
      Rect visibleRegionNormalized,
      ViewportMode mode,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ViewportState() when $default != null:
        return $default(
          _that.zoomLevel,
          _that.centerNormalized,
          _that.visibleRegionNormalized,
          _that.mode,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ViewportState extends ViewportState {
  const _ViewportState({
    required this.zoomLevel,
    required this.centerNormalized,
    required this.visibleRegionNormalized,
    required this.mode,
  }) : super._();

  /// 1.0 = full panel visible; >1.0 = zoomed in.
  @override
  final double zoomLevel;

  /// Normalised (0,0)–(1,1) center of the currently visible region.
  @override
  final Offset centerNormalized;

  /// Normalised rect of the currently visible region.
  @override
  final Rect visibleRegionNormalized;

  /// Whether the panorama is being shown via InteractiveViewer or live AR camera.
  @override
  final ViewportMode mode;

  /// Create a copy of ViewportState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ViewportStateCopyWith<_ViewportState> get copyWith =>
      __$ViewportStateCopyWithImpl<_ViewportState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ViewportState &&
            (identical(other.zoomLevel, zoomLevel) ||
                other.zoomLevel == zoomLevel) &&
            (identical(other.centerNormalized, centerNormalized) ||
                other.centerNormalized == centerNormalized) &&
            (identical(
                  other.visibleRegionNormalized,
                  visibleRegionNormalized,
                ) ||
                other.visibleRegionNormalized == visibleRegionNormalized) &&
            (identical(other.mode, mode) || other.mode == mode));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    zoomLevel,
    centerNormalized,
    visibleRegionNormalized,
    mode,
  );

  @override
  String toString() {
    return 'ViewportState(zoomLevel: $zoomLevel, centerNormalized: $centerNormalized, visibleRegionNormalized: $visibleRegionNormalized, mode: $mode)';
  }
}

/// @nodoc
abstract mixin class _$ViewportStateCopyWith<$Res>
    implements $ViewportStateCopyWith<$Res> {
  factory _$ViewportStateCopyWith(
    _ViewportState value,
    $Res Function(_ViewportState) _then,
  ) = __$ViewportStateCopyWithImpl;
  @override
  @useResult
  $Res call({
    double zoomLevel,
    Offset centerNormalized,
    Rect visibleRegionNormalized,
    ViewportMode mode,
  });
}

/// @nodoc
class __$ViewportStateCopyWithImpl<$Res>
    implements _$ViewportStateCopyWith<$Res> {
  __$ViewportStateCopyWithImpl(this._self, this._then);

  final _ViewportState _self;
  final $Res Function(_ViewportState) _then;

  /// Create a copy of ViewportState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? zoomLevel = null,
    Object? centerNormalized = null,
    Object? visibleRegionNormalized = null,
    Object? mode = null,
  }) {
    return _then(
      _ViewportState(
        zoomLevel: null == zoomLevel
            ? _self.zoomLevel
            : zoomLevel // ignore: cast_nullable_to_non_nullable
                  as double,
        centerNormalized: null == centerNormalized
            ? _self.centerNormalized
            : centerNormalized // ignore: cast_nullable_to_non_nullable
                  as Offset,
        visibleRegionNormalized: null == visibleRegionNormalized
            ? _self.visibleRegionNormalized
            : visibleRegionNormalized // ignore: cast_nullable_to_non_nullable
                  as Rect,
        mode: null == mode
            ? _self.mode
            : mode // ignore: cast_nullable_to_non_nullable
                  as ViewportMode,
      ),
    );
  }
}
