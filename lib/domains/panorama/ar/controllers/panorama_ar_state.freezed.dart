// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'panorama_ar_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PanoramaARState {
  /// Current AR tracking state
  ARTrackingState get trackingState;

  /// All POIs loaded from repository
  List<POI> get allPOIs;

  /// Current anchor tracking the panorama image
  ARAnchor? get currentAnchor;

  /// Error message if any
  String? get errorMessage;

  /// Whether POI markers are visible
  bool get showMarkers;

  /// Whether AR Live camera mode is active.
  ///
  /// `false` = offline static-image mode (default).
  /// `true`  = live camera mode (Phase C).
  bool get isLiveMode;

  /// Pre-computed render specs from [POIVisibilityService.computeVisible].
  ///
  /// Populated by [PanoramaARController] whenever POIs, viewport state, or
  /// the selected epoch changes.  Empty until POIs are loaded.
  ///
  /// The widget layer reads this list and renders accordingly — it contains
  /// no filtering or visibility logic of its own.
  List<POIRenderSpec> get renderSpecs;

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PanoramaARStateCopyWith<PanoramaARState> get copyWith =>
      _$PanoramaARStateCopyWithImpl<PanoramaARState>(
        this as PanoramaARState,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PanoramaARState &&
            (identical(other.trackingState, trackingState) ||
                other.trackingState == trackingState) &&
            const DeepCollectionEquality().equals(other.allPOIs, allPOIs) &&
            (identical(other.currentAnchor, currentAnchor) ||
                other.currentAnchor == currentAnchor) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.showMarkers, showMarkers) ||
                other.showMarkers == showMarkers) &&
            (identical(other.isLiveMode, isLiveMode) ||
                other.isLiveMode == isLiveMode) &&
            const DeepCollectionEquality().equals(
              other.renderSpecs,
              renderSpecs,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    trackingState,
    const DeepCollectionEquality().hash(allPOIs),
    currentAnchor,
    errorMessage,
    showMarkers,
    isLiveMode,
    const DeepCollectionEquality().hash(renderSpecs),
  );

  @override
  String toString() {
    return 'PanoramaARState(trackingState: $trackingState, allPOIs: $allPOIs, currentAnchor: $currentAnchor, errorMessage: $errorMessage, showMarkers: $showMarkers, isLiveMode: $isLiveMode, renderSpecs: $renderSpecs)';
  }
}

/// @nodoc
abstract mixin class $PanoramaARStateCopyWith<$Res> {
  factory $PanoramaARStateCopyWith(
    PanoramaARState value,
    $Res Function(PanoramaARState) _then,
  ) = _$PanoramaARStateCopyWithImpl;
  @useResult
  $Res call({
    ARTrackingState trackingState,
    List<POI> allPOIs,
    ARAnchor? currentAnchor,
    String? errorMessage,
    bool showMarkers,
    bool isLiveMode,
    List<POIRenderSpec> renderSpecs,
  });

  $ARAnchorCopyWith<$Res>? get currentAnchor;
}

/// @nodoc
class _$PanoramaARStateCopyWithImpl<$Res>
    implements $PanoramaARStateCopyWith<$Res> {
  _$PanoramaARStateCopyWithImpl(this._self, this._then);

  final PanoramaARState _self;
  final $Res Function(PanoramaARState) _then;

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trackingState = null,
    Object? allPOIs = null,
    Object? currentAnchor = freezed,
    Object? errorMessage = freezed,
    Object? showMarkers = null,
    Object? isLiveMode = null,
    Object? renderSpecs = null,
  }) {
    return _then(
      _self.copyWith(
        trackingState: null == trackingState
            ? _self.trackingState
            : trackingState // ignore: cast_nullable_to_non_nullable
                  as ARTrackingState,
        allPOIs: null == allPOIs
            ? _self.allPOIs
            : allPOIs // ignore: cast_nullable_to_non_nullable
                  as List<POI>,
        currentAnchor: freezed == currentAnchor
            ? _self.currentAnchor
            : currentAnchor // ignore: cast_nullable_to_non_nullable
                  as ARAnchor?,
        errorMessage: freezed == errorMessage
            ? _self.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        showMarkers: null == showMarkers
            ? _self.showMarkers
            : showMarkers // ignore: cast_nullable_to_non_nullable
                  as bool,
        isLiveMode: null == isLiveMode
            ? _self.isLiveMode
            : isLiveMode // ignore: cast_nullable_to_non_nullable
                  as bool,
        renderSpecs: null == renderSpecs
            ? _self.renderSpecs
            : renderSpecs // ignore: cast_nullable_to_non_nullable
                  as List<POIRenderSpec>,
      ),
    );
  }

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ARAnchorCopyWith<$Res>? get currentAnchor {
    if (_self.currentAnchor == null) {
      return null;
    }

    return $ARAnchorCopyWith<$Res>(_self.currentAnchor!, (value) {
      return _then(_self.copyWith(currentAnchor: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PanoramaARState].
extension PanoramaARStatePatterns on PanoramaARState {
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
    TResult Function(_PanoramaARState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState() when $default != null:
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
    TResult Function(_PanoramaARState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState():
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
    TResult? Function(_PanoramaARState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState() when $default != null:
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
      ARTrackingState trackingState,
      List<POI> allPOIs,
      ARAnchor? currentAnchor,
      String? errorMessage,
      bool showMarkers,
      bool isLiveMode,
      List<POIRenderSpec> renderSpecs,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState() when $default != null:
        return $default(
          _that.trackingState,
          _that.allPOIs,
          _that.currentAnchor,
          _that.errorMessage,
          _that.showMarkers,
          _that.isLiveMode,
          _that.renderSpecs,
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
      ARTrackingState trackingState,
      List<POI> allPOIs,
      ARAnchor? currentAnchor,
      String? errorMessage,
      bool showMarkers,
      bool isLiveMode,
      List<POIRenderSpec> renderSpecs,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState():
        return $default(
          _that.trackingState,
          _that.allPOIs,
          _that.currentAnchor,
          _that.errorMessage,
          _that.showMarkers,
          _that.isLiveMode,
          _that.renderSpecs,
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
      ARTrackingState trackingState,
      List<POI> allPOIs,
      ARAnchor? currentAnchor,
      String? errorMessage,
      bool showMarkers,
      bool isLiveMode,
      List<POIRenderSpec> renderSpecs,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PanoramaARState() when $default != null:
        return $default(
          _that.trackingState,
          _that.allPOIs,
          _that.currentAnchor,
          _that.errorMessage,
          _that.showMarkers,
          _that.isLiveMode,
          _that.renderSpecs,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PanoramaARState implements PanoramaARState {
  const _PanoramaARState({
    this.trackingState = ARTrackingState.initializing,
    final List<POI> allPOIs = const [],
    this.currentAnchor,
    this.errorMessage,
    this.showMarkers = true,
    this.isLiveMode = false,
    final List<POIRenderSpec> renderSpecs = const [],
  }) : _allPOIs = allPOIs,
       _renderSpecs = renderSpecs;

  /// Current AR tracking state
  @override
  @JsonKey()
  final ARTrackingState trackingState;

  /// All POIs loaded from repository
  final List<POI> _allPOIs;

  /// All POIs loaded from repository
  @override
  @JsonKey()
  List<POI> get allPOIs {
    if (_allPOIs is EqualUnmodifiableListView) return _allPOIs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allPOIs);
  }

  /// Current anchor tracking the panorama image
  @override
  final ARAnchor? currentAnchor;

  /// Error message if any
  @override
  final String? errorMessage;

  /// Whether POI markers are visible
  @override
  @JsonKey()
  final bool showMarkers;

  /// Whether AR Live camera mode is active.
  ///
  /// `false` = offline static-image mode (default).
  /// `true`  = live camera mode (Phase C).
  @override
  @JsonKey()
  final bool isLiveMode;

  /// Pre-computed render specs from [POIVisibilityService.computeVisible].
  ///
  /// Populated by [PanoramaARController] whenever POIs, viewport state, or
  /// the selected epoch changes.  Empty until POIs are loaded.
  ///
  /// The widget layer reads this list and renders accordingly — it contains
  /// no filtering or visibility logic of its own.
  final List<POIRenderSpec> _renderSpecs;

  /// Pre-computed render specs from [POIVisibilityService.computeVisible].
  ///
  /// Populated by [PanoramaARController] whenever POIs, viewport state, or
  /// the selected epoch changes.  Empty until POIs are loaded.
  ///
  /// The widget layer reads this list and renders accordingly — it contains
  /// no filtering or visibility logic of its own.
  @override
  @JsonKey()
  List<POIRenderSpec> get renderSpecs {
    if (_renderSpecs is EqualUnmodifiableListView) return _renderSpecs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_renderSpecs);
  }

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PanoramaARStateCopyWith<_PanoramaARState> get copyWith =>
      __$PanoramaARStateCopyWithImpl<_PanoramaARState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PanoramaARState &&
            (identical(other.trackingState, trackingState) ||
                other.trackingState == trackingState) &&
            const DeepCollectionEquality().equals(other._allPOIs, _allPOIs) &&
            (identical(other.currentAnchor, currentAnchor) ||
                other.currentAnchor == currentAnchor) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.showMarkers, showMarkers) ||
                other.showMarkers == showMarkers) &&
            (identical(other.isLiveMode, isLiveMode) ||
                other.isLiveMode == isLiveMode) &&
            const DeepCollectionEquality().equals(
              other._renderSpecs,
              _renderSpecs,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    trackingState,
    const DeepCollectionEquality().hash(_allPOIs),
    currentAnchor,
    errorMessage,
    showMarkers,
    isLiveMode,
    const DeepCollectionEquality().hash(_renderSpecs),
  );

  @override
  String toString() {
    return 'PanoramaARState(trackingState: $trackingState, allPOIs: $allPOIs, currentAnchor: $currentAnchor, errorMessage: $errorMessage, showMarkers: $showMarkers, isLiveMode: $isLiveMode, renderSpecs: $renderSpecs)';
  }
}

/// @nodoc
abstract mixin class _$PanoramaARStateCopyWith<$Res>
    implements $PanoramaARStateCopyWith<$Res> {
  factory _$PanoramaARStateCopyWith(
    _PanoramaARState value,
    $Res Function(_PanoramaARState) _then,
  ) = __$PanoramaARStateCopyWithImpl;
  @override
  @useResult
  $Res call({
    ARTrackingState trackingState,
    List<POI> allPOIs,
    ARAnchor? currentAnchor,
    String? errorMessage,
    bool showMarkers,
    bool isLiveMode,
    List<POIRenderSpec> renderSpecs,
  });

  @override
  $ARAnchorCopyWith<$Res>? get currentAnchor;
}

/// @nodoc
class __$PanoramaARStateCopyWithImpl<$Res>
    implements _$PanoramaARStateCopyWith<$Res> {
  __$PanoramaARStateCopyWithImpl(this._self, this._then);

  final _PanoramaARState _self;
  final $Res Function(_PanoramaARState) _then;

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? trackingState = null,
    Object? allPOIs = null,
    Object? currentAnchor = freezed,
    Object? errorMessage = freezed,
    Object? showMarkers = null,
    Object? isLiveMode = null,
    Object? renderSpecs = null,
  }) {
    return _then(
      _PanoramaARState(
        trackingState: null == trackingState
            ? _self.trackingState
            : trackingState // ignore: cast_nullable_to_non_nullable
                  as ARTrackingState,
        allPOIs: null == allPOIs
            ? _self._allPOIs
            : allPOIs // ignore: cast_nullable_to_non_nullable
                  as List<POI>,
        currentAnchor: freezed == currentAnchor
            ? _self.currentAnchor
            : currentAnchor // ignore: cast_nullable_to_non_nullable
                  as ARAnchor?,
        errorMessage: freezed == errorMessage
            ? _self.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        showMarkers: null == showMarkers
            ? _self.showMarkers
            : showMarkers // ignore: cast_nullable_to_non_nullable
                  as bool,
        isLiveMode: null == isLiveMode
            ? _self.isLiveMode
            : isLiveMode // ignore: cast_nullable_to_non_nullable
                  as bool,
        renderSpecs: null == renderSpecs
            ? _self._renderSpecs
            : renderSpecs // ignore: cast_nullable_to_non_nullable
                  as List<POIRenderSpec>,
      ),
    );
  }

  /// Create a copy of PanoramaARState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ARAnchorCopyWith<$Res>? get currentAnchor {
    if (_self.currentAnchor == null) {
      return null;
    }

    return $ARAnchorCopyWith<$Res>(_self.currentAnchor!, (value) {
      return _then(_self.copyWith(currentAnchor: value));
    });
  }
}
