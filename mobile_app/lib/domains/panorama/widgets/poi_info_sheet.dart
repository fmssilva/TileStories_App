import 'package:flutter/material.dart';
import '../models/poi.dart';

class POIInfoSheet extends StatelessWidget {
  final POI poi;

  const POIInfoSheet({super.key, required this.poi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Título
          Row(
            children: [
              Text(
                _getCategoryIcon(poi.category),
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      poi.name,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    Text(
                      poi.nameEn,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: poi.survived1755 ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: poi.survived1755 ? Colors.green : Colors.red,
              ),
            ),
            child: Text(
              poi.survived1755
                  ? '✓ Sobreviveu ao Terramoto 1755'
                  : '✕ Destruído no Terramoto 1755',
              style: TextStyle(
                color: poi.survived1755 ? Colors.green[900] : Colors.red[900],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Descrição
          Text(
            poi.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 24),

          // Botões de ação
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.info_outline,
                label: 'Mais Info',
                onTap: () {
                  // TODO: Navegar para página detalhes
                },
              ),
              _ActionButton(
                icon: Icons.map_outlined,
                label: 'Ver no Mapa',
                onTap: () {
                  // TODO: Abrir Google Maps
                },
              ),
              _ActionButton(
                icon: Icons.share_outlined,
                label: 'Partilhar',
                onTap: () {
                  // TODO: Share
                },
              ),
            ],
          ),
        ],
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Theme.of(context).primaryColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
