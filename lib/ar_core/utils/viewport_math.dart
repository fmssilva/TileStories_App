// =============================================================================
// VIEWPORT MATH UTILITIES
// =============================================================================
//
// Pure functions for AR viewport calculations — fully testable without widgets.
//
// Extracted from calibrator_poi_model.dart (Phase 0 cleanup).
//
// Public API:
//   • [FitToViewportResult]            — result of fit-to-viewport computation
//   • [computeFitToViewport()]         — scale + translate to fit image in canvas
//   • [computeMarkerScreenPosition()]  — screen coords for a POI marker
//
// =============================================================================

/// Result of a fit-to-viewport calculation.
class FitToViewportResult {
  final double scale;
  final double tx;
  final double ty;

  const FitToViewportResult({
    required this.scale,
    required this.tx,
    required this.ty,
  });

  @override
  String toString() => 'FitToViewportResult(scale=$scale, tx=$tx, ty=$ty)';
}

/// Computes the scale and translation to fit an image of [imgW]×[imgH] inside
/// a canvas of [canvasW]×[canvasH] with [margin] pixels of padding on each side.
///
/// The resulting matrix (scale then translate) is what should be applied to
/// TransformationController.value.  The math accounts for InteractiveViewer's
/// built-in Center widget which adds a center offset at scale=1.
FitToViewportResult computeFitToViewport({
  required double imgW,
  required double imgH,
  required double canvasW,
  required double canvasH,
  double margin = 16.0,
}) {
  assert(imgW > 0 && imgH > 0, 'Image dimensions must be positive');
  assert(canvasW > 0 && canvasH > 0, 'Canvas dimensions must be positive');

  final scaleX = (canvasW - margin * 2) / imgW;
  final scaleY = (canvasH - margin * 2) / imgH;
  final scale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.05, 8.0);

  final scaledW = imgW * scale;
  final scaledH = imgH * scale;
  // Center offset: where Center widget places the image top-left at scale=1
  final centerX = (canvasW - imgW) / 2.0;
  final centerY = (canvasH - imgH) / 2.0;
  // Translation to center the scaled image in the canvas
  final tx = (canvasW - scaledW) / 2.0 - centerX * scale;
  final ty = (canvasH - scaledH) / 2.0 - centerY * scale;

  return FitToViewportResult(scale: scale, tx: tx, ty: ty);
}

/// Computes where a POI marker appears on screen given:
///   - POI normalised coordinates [normX], [normY] (0..1)
///   - Image natural size [imgW]×[imgH]
///   - Canvas viewport size [canvasW]×[canvasH]
///   - Transformation [scale], [tx], [ty] (from TransformationController)
///
/// Returns the screen position in canvas/viewport pixels.
({double screenX, double screenY}) computeMarkerScreenPosition({
  required double normX,
  required double normY,
  required double imgW,
  required double imgH,
  required double canvasW,
  required double canvasH,
  required double scale,
  required double tx,
  required double ty,
}) {
  // Image-pixel position of the marker
  final imgX = normX * imgW;
  final imgY = normY * imgH;
  // Center offset: where Center widget places the image top-left at scale=1
  final centerOffsetX = (canvasW - imgW) / 2.0;
  final centerOffsetY = (canvasH - imgH) / 2.0;
  // Point in the InteractiveViewer's coordinate space (before transform)
  final ptX = imgX + centerOffsetX;
  final ptY = imgY + centerOffsetY;
  // Apply the transform matrix: screen = scale * pt + translation
  final screenX = scale * ptX + tx;
  final screenY = scale * ptY + ty;
  return (screenX: screenX, screenY: screenY);
}
