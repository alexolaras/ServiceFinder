import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/provider_filter_cubit.dart';
import '../../bloc/provider_filter_state.dart';

/// Bottom sheet for adjusting provider search filters.
class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProviderFilterCubit, ProviderFilterState>(
      builder: (context, state) {
        final cubit = context.read<ProviderFilterCubit>();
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
                'Filters',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),

              // Max distance slider
              Text('Max distance: '
                  '${state.filter.maxDistanceKm?.toStringAsFixed(0) ?? 'Any'} km'),
              Slider(
                value: state.filter.maxDistanceKm ?? 50,
                min: 1,
                max: 100,
                divisions: 99,
                label:
                    '${state.filter.maxDistanceKm?.toStringAsFixed(0) ?? '50'} km',
                onChanged: (val) => cubit.updateMaxDistance(val),
              ),
              const SizedBox(height: 12),

              // Min rating slider
              Text('Min rating: '
                  '${state.filter.minRating?.toStringAsFixed(1) ?? 'Any'}'),
              Slider(
                value: state.filter.minRating ?? 0,
                min: 0,
                max: 5,
                divisions: 10,
                label: state.filter.minRating?.toStringAsFixed(1) ?? '0',
                onChanged: (val) => cubit.updateMinRating(val),
              ),
              const SizedBox(height: 12),

              // Available only toggle
              SwitchListTile(
                title: const Text('Available now only'),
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
                        cubit.resetFilters();
                        Navigator.pop(context);
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply'),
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
