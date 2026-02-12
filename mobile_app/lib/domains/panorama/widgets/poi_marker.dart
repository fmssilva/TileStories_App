import 'package:flutter/material.dart';
import '../models/poi.dart';

class POIMarker extends StatelessWidget {
  final POI poi;
  final VoidCallback onTap;

  const POIMarker({
    super.key,
    required this.poi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
