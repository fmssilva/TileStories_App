import 'package:flutter/material.dart';
import '../models/poi.dart';
import '../../../components/feedback/error_display.dart';
import '../../../design/design_system.dart';

/// @index-widget panorama-viewer
/// @layer domains/panorama
/// @description Main panorama viewer with interactive PhotoView and dynamically positioned POI markers
/// @ui-type StatefulWidget (PhotoView + Stack with Positioned markers)
/// @interactions Pinch-to-zoom, pan gestures (PhotoView), POI tap -> onPOITap callback
/// @transformation-logic Listens to PhotoViewController outputStateStream, updates _position/_scale, recalculates marker positions
/// @visual-logic Markers follow zoom/pan (x/y * screenSize * scale + offset), color-coded (green/red), category emoji
/// @props pois (List\<POI\>), onPOITap (Function(POI)), showPOIs (bool toggle)
/// @depends-on domains/panorama/models/poi, core/i18n/extensions/context_extensions, core/i18n/models/translatable_string, package:photo_view
/// @domain-usage Main viewer widget in PanoramaPage, consumes filteredPOIsProvider
///
/// Interactive panorama viewer with POI markers that follow zoom/pan transformations
/// Uses PhotoView for pinch-to-zoom and pan gestures
class PanoramaWithPOIs extends StatefulWidget {
  final List<POI> pois;
  final Function(POI) onPOITap;
  final bool showPOIs;

  const PanoramaWithPOIs({
    super.key,
    required this.pois,
    required this.onPOITap,
    required this.showPOIs,
  });

  @override
  State<PanoramaWithPOIs> createState() => _PanoramaWithPOIsState();
}

class _PanoramaWithPOIsState extends State<PanoramaWithPOIs> {
  // Track current zoom/pan transformation to position POI markers
  final Offset _position = Offset.zero;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    debugPrint(
      '🖼️ PanoramaWithPOIs: initState - ${widget.pois.length} POIs, showPOIs: ${widget.showPOIs}',
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '🖼️ PanoramaWithPOIs: build - showPOIs: ${widget.showPOIs}, scale: $_scale',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        debugPrint(
          '🖼️ PanoramaWithPOIs: Screen size: ${screenWidth}x$screenHeight',
        );

        // ZoomableImage widget for zoom/pan interaction with panorama image
        return Stack(
          children: [
            // ZoomableImage widget for zoom/pan interaction with panorama image
            ZoomableImage(
              imageProvider: const AssetImage(
                'assets/images/panorama_full.jpg',
              ),
              minScale: 0.8,
              maxScale: 5.0,
              onScaleChanged: (scale) {
                setState(() {
                  _scale = scale;
                });
                debugPrint('🔍 Panorama zoom scale changed: $_scale');
              },
              loadingBuilder: (context, event) {
                debugPrint('🖼️ PanoramaWithPOIs: Loading panorama image...');
                return const Center(child: CircularProgressIndicator());
              },
              errorBuilder: (context, error, stackTrace) {
                debugPrint(
                  '❌ PanoramaWithPOIs: Error loading panorama: $error',
                );
                return ErrorDisplay(
                  message: 'Error loading panorama image',
                  error: error,
                  stackTrace: stackTrace,
                );
              },
            ),

            // POI markers that follow zoom/pan transformations
            if (widget.showPOIs)
              ...widget.pois.map((poi) {
                // Calculate transformed position based on current scale and offset
                final markerX = (poi.x * screenWidth * _scale) + _position.dx;
                final markerY = (poi.y * screenHeight * _scale) + _position.dy;

                return Positioned(
                  left: markerX - 20, // Center marker (40px / 2)
                  top: markerY - 20,
                  child: GestureDetector(
                    onTap: () {
                      debugPrint(
                        '📍 PanoramaWithPOIs: POI tapped - ${poi.id}: ${poi.name.pt}',
                      );
                      widget.onPOITap(poi);
                    },
                    child: _buildMarker(poi),
                  ),
                );
              }),
          ],
        );
      },
    );
  }

  /// Builds circular marker with color based on earthquake survival
  Widget _buildMarker(POI poi) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        // Green if survived 1755 earthquake, red if destroyed
        color: poi.survived1755
            ? Colors.green.withAlpha((255 * 0.9).round())
            : Colors.red.withAlpha((255 * 0.9).round()),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.3).round()),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Text(
          _getCategoryIcon(poi.category),
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  // Returns emoji icon based on building category
  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}
