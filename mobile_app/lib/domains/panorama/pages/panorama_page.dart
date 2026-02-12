import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/panorama_providers.dart';
import '../widgets/panorama_with_pois.dart';
import '../widgets/poi_info_sheet.dart';
import '../models/poi.dart';

class PanoramaPage extends ConsumerWidget {
  const PanoramaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final poisAsync = ref.watch(poisProvider);
    final showPOIs = ref.watch(showPOIsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grande Panorama de Lisboa'),
        actions: [
          // Toggle POIs visibility
          IconButton(
            icon: Icon(showPOIs ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              ref.read(showPOIsProvider.notifier).state = !showPOIs;
            },
            tooltip: showPOIs ? 'Ocultar Pontos' : 'Mostrar Pontos',
          ),
          // Info button
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfo(context),
            tooltip: 'Informação',
          ),
        ],
      ),
      body: poisAsync.when(
        data: (pois) => _buildPanoramaView(context, ref, pois, showPOIs),
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('A carregar pontos de interesse...'),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Erro ao carregar: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(poisProvider);
                },
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanoramaView(
    BuildContext context,
    WidgetRef ref,
    List<POI> pois,
    bool showPOIs,
  ) {
    return Stack(
      children: [
        PanoramaWithPOIs(
          pois: pois,
          showPOIs: showPOIs,
          onPOITap: (poi) => _showPOIInfo(context, ref, poi),
        ),
        if (showPOIs) _buildLegend(),
        _buildStats(pois),
      ],
    );
  }

  Widget _buildLegend() {
    return Positioned(
      top: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Legenda',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _LegendItem(
              color: Colors.green,
              label: 'Sobreviveu 1755',
            ),
            _LegendItem(
              color: Colors.red,
              label: 'Destruído 1755',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(List<POI> pois) {
    final survived = pois.where((p) => p.survived1755).length;
    final destroyed = pois.length - survived;

    return Positioned(
      bottom: 16,
      left: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              '${pois.length} POIs • ✓ $survived • ✕ $destroyed',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPOIInfo(BuildContext context, WidgetRef ref, POI poi) {
    // Set selected POI
    ref.read(selectedPOIProvider.notifier).state = poi;

    // Show bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => POIInfoSheet(poi: poi),
    );
  }

  void _showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Grande Panorama de Lisboa'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vista de Lisboa antes do terramoto de 1755',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Pintado por Gabriel del Barco (1700-1755)'),
            SizedBox(height: 16),
            Text(
              'Instruções:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text('• Arraste para explorar o panorama'),
            Text('• Pinça para dar zoom'),
            Text('• Toque nos marcadores para ver informação'),
            Text('• Verde: Sobreviveu ao terramoto'),
            Text('• Vermelho: Destruído em 1755'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
