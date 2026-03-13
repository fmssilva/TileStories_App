import 'package:grande_panorama_ar/ar_core/models/ar_reference_image.dart';

/// Asset path for the panorama mosaic image.
///
/// Single source of truth -- used in both the image loader and the Image.asset
/// widget inside PanoramaARView so the path is never duplicated.
const String kPanoramaMosaicAssetPath = 'assets/images/panorama_mosaic.jpg';

/// Panorama reference images configuration
///
/// Contains the reference images for the Grande Panorama de Lisboa
/// that the AR system will recognize and track.
class PanoramaReferenceImages {
  PanoramaReferenceImages._();

  /// Main panorama mosaic reference image
  ///
  /// This is the photo/print of the Grande Panorama de Lisboa
  /// that visitors will point their camera at to activate AR mode.
  ///
  /// Physical dimensions should match the actual printed/displayed size
  /// for accurate scale and distance calculations.
  static final ARReferenceImage lisbon1755 = const ARReferenceImage(
    id: 'panorama_lisbon_1755',
    name: 'Grande Panorama de Lisboa (1755)',
    assetPath: 'assets/images/panorama_mosaic.jpg',
    physicalWidth: 1.12, // 112 cm = 1.12 m (actual physical size of the mosaic)
    description: 'Pre-earthquake panorama of Lisbon',
  );

  /// Get all available panorama reference images
  static List<ARReferenceImage> get all => [lisbon1755];
}
