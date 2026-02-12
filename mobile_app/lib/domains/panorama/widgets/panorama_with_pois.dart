import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import '../models/poi.dart';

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
  final PhotoViewController _controller = PhotoViewController();

  // Tracking da transformação atual
  Offset _position = Offset.zero;
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _controller.outputStateStream.listen((PhotoViewControllerValue value) {
      setState(() {
        _position = value.position;
        _scale = value.scale ?? 1.0;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        return Stack(
          children: [
            // PhotoView da imagem
            PhotoView(
              imageProvider:
                  const AssetImage('assets/images/panorama_full.jpg'),
              controller: _controller,
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4.0,
              initialScale: PhotoViewComputedScale.contained,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
              loadingBuilder: (context, event) => const Center(
                child: CircularProgressIndicator(),
              ),
              errorBuilder: (context, error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.broken_image,
                        size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Erro ao carregar imagem do panorama'),
                    const SizedBox(height: 8),
                    Text('$error', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 16),
                    const Text(
                      'Por favor, adicione a imagem panorama_full.jpg\nem assets/images/',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            // POI Markers que seguem transformação
            if (widget.showPOIs)
              ...widget.pois.map((poi) {
                // Calcula posição transformada
                final markerX = (poi.x * screenWidth * _scale) + _position.dx;
                final markerY = (poi.y * screenHeight * _scale) + _position.dy;

                return Positioned(
                  left: markerX - 20, // Center marker (40px / 2)
                  top: markerY - 20,
                  child: GestureDetector(
                    onTap: () => widget.onPOITap(poi),
                    child: _buildMarker(poi),
                  ),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildMarker(POI poi) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: poi.survived1755
            ? Colors.green.withOpacity(0.9)
            : Colors.red.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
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
