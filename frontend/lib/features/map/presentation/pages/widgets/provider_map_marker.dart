import 'package:flutter/material.dart';
import '../../../../providers/domain/entities/provider_entity.dart';

/// Custom map marker info widget for a provider.
class ProviderMapMarker extends StatelessWidget {
  final ProviderEntity provider;

  const ProviderMapMarker({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            provider.name,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 2),
              Text(provider.rating.toStringAsFixed(1)),
            ],
          ),
        ],
      ),
    );
  }
}
