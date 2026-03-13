import 'package:flutter/material.dart';

/// AR coordinate conversion utilities
///
/// Pure functions for converting between normalized image coordinates (0.0–1.0),
/// rendered image pixel positions, and screen positions.
///
/// These functions are domain-agnostic and can be reused by any AR view that
/// displays a reference image with BoxFit.contain inside a bounded container.
///
/// Usage:
///   final layout = computeBoxFitContainLayout(
///     containerSize: constraints.biggest,
///     imageSize: Size(imageWidth.toDouble(), imageHeight.toDouble()),
///   );
///   final screen = poiToScreenPosition(
///     normalizedX: poi.x,
///     normalizedY: poi.y,
///     layout: layout,
///   );

// ---------------------------------------------------------------------------
// Data types
// ---------------------------------------------------------------------------

/// Result of a BoxFit.contain layout calculation.
///
/// Describes the rendered image rectangle inside its container:
/// - [imageWidth] / [imageHeight]: actual rendered pixel dimensions
/// - [offsetX] / [offsetY]: top-left corner of the image inside the container
///   (the letterbox / pillarbox gap)
typedef BoxFitContainLayout = ({
  double imageWidth,
  double imageHeight,
  double offsetX,
  double offsetY,
});

// ---------------------------------------------------------------------------
// Functions
// ---------------------------------------------------------------------------

/// Computes the rendered image dimensions and position for BoxFit.contain.
///
/// Given a [containerSize] and the natural [imageSize] of the source image,
/// returns how the image is laid out inside the container when using
/// BoxFit.contain (i.e. the largest size that fits without cropping).
///
/// This is the same calculation that Flutter's BoxFit.contain performs
/// internally, extracted here so it can be reused and unit-tested independently
/// of any widget tree.
BoxFitContainLayout computeBoxFitContainLayout({
  required Size containerSize,
  required Size imageSize,
}) {
  final containerAspectRatio = containerSize.width / containerSize.height;
  final imageAspectRatio = imageSize.width / imageSize.height;

  final double imageWidth;
  final double imageHeight;
  final double offsetX;
  final double offsetY;

  if (containerAspectRatio > imageAspectRatio) {
    // Container is wider than the image -- letterbox (bars on left/right)
    imageHeight = containerSize.height;
    imageWidth = imageHeight * imageAspectRatio;
    offsetX = (containerSize.width - imageWidth) / 2;
    offsetY = 0;
  } else {
    // Container is taller than the image -- pillarbox (bars top/bottom)
    imageWidth = containerSize.width;
    imageHeight = imageWidth / imageAspectRatio;
    offsetX = 0;
    offsetY = (containerSize.height - imageHeight) / 2;
  }

  return (
    imageWidth: imageWidth,
    imageHeight: imageHeight,
    offsetX: offsetX,
    offsetY: offsetY,
  );
}

/// Converts normalized (0.0–1.0) POI coordinates to screen pixel position.
///
/// [normalizedX] and [normalizedY] are the POI's position on the reference
/// image, where (0, 0) is the top-left and (1, 1) is the bottom-right.
///
/// [layout] is the result of [computeBoxFitContainLayout].
///
/// [markerHalfSize] is subtracted from both axes to centre the marker widget
/// on the exact point (e.g. 8px for a 16px dot).
///
/// Returns the [Offset] to use as the `left` / `top` in a [Positioned] widget.
Offset poiToScreenPosition({
  required double normalizedX,
  required double normalizedY,
  required BoxFitContainLayout layout,
  double markerHalfSize = 8.0,
}) {
  return Offset(
    normalizedX * layout.imageWidth + layout.offsetX - markerHalfSize,
    normalizedY * layout.imageHeight + layout.offsetY - markerHalfSize,
  );
}
