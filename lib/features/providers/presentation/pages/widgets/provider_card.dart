import 'package:flutter/material.dart';
import '../../../domain/entities/provider_entity.dart';
import 'availability_badge.dart';
import 'rating_bar.dart';

/// Card widget that displays a provider summary in a list.
class ProviderCard extends StatelessWidget {
  final ProviderEntity provider;
  final VoidCallback onTap;

  const ProviderCard({
    super.key,
    required this.provider,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 28,
                backgroundImage: provider.avatarUrl != null
                    ? NetworkImage(provider.avatarUrl!)
                    : null,
                child: provider.avatarUrl == null
                    ? const Icon(Icons.person)
                    : null,
              ),
              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    RatingBarWidget(rating: provider.rating),
                    const SizedBox(height: 4),
                    if (provider.distanceKm != null)
                      Text(
                        '${provider.distanceKm!.toStringAsFixed(1)} km away',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),

              // Availability badge
              AvailabilityBadge(isAvailable: provider.isAvailable),
            ],
          ),
        ),
      ),
    );
  }
}
