import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../l10n/generated/app_localizations.dart';
import '../../bloc/provider_filter_cubit.dart';
import '../../bloc/provider_filter_state.dart';

/// Bottom sheet for adjusting provider search filters.
class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ProviderFilterCubit, ProviderFilterState>(
      builder: (context, state) {
        final cubit = context.read<ProviderFilterCubit>();
        final maxDistance = state.filter.maxDistanceKm;
        final minRating = state.filter.minRating;
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.provider_filter_title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),

              // Max distance slider
              Text(maxDistance != null
                  ? l10n.provider_filter_max_distance(maxDistance.toStringAsFixed(0))
                  : l10n.provider_filter_max_distance_any),
              Slider(
                value: maxDistance ?? 50,
                min: 1,
                max: 100,
                divisions: 99,
                label:
                    '${maxDistance?.toStringAsFixed(0) ?? '50'} km',
                onChanged: (val) => cubit.updateMaxDistance(val),
              ),
              const SizedBox(height: 12),

              // Min rating slider
              Text(minRating != null
                  ? l10n.provider_filter_min_rating(minRating.toStringAsFixed(1))
                  : l10n.provider_filter_min_rating_any),
              Slider(
                value: minRating ?? 0,
                min: 0,
                max: 5,
                divisions: 10,
                label: minRating?.toStringAsFixed(1) ?? '0',
                onChanged: (val) => cubit.updateMinRating(val),
              ),
              const SizedBox(height: 12),

              // Available only toggle
              SwitchListTile(
                title: Text(l10n.provider_filter_available_only),
                value: state.filter.availableOnly ?? false,
                onChanged: cubit.toggleAvailableOnly,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                      child: Text(l10n.common_reset),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.common_apply),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
