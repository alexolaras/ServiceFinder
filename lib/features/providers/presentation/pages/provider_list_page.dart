import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/routes/route_names.dart';
import '../bloc/provider_filter_cubit.dart';
import '../bloc/provider_filter_state.dart';
import '../bloc/provider_list_bloc.dart';
import '../bloc/provider_list_event.dart';
import '../bloc/provider_list_state.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/provider_card.dart';

class ProviderListPage extends StatefulWidget {
  final String categoryId;

  const ProviderListPage({super.key, required this.categoryId});

  @override
  State<ProviderListPage> createState() => _ProviderListPageState();
}

class _ProviderListPageState extends State<ProviderListPage> {
  @override
  void initState() {
    super.initState();
    _fetchProviders();
  }

  void _fetchProviders() {
    final filter = context.read<ProviderFilterCubit>().state.filter.copyWith(
          categoryId: widget.categoryId,
        );
    context
        .read<ProviderListBloc>()
        .add(ProvidersFetchRequested(filter: filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Providers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Map view',
            onPressed: () => context.goNamed(RouteNames.map),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filters',
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: BlocListener<ProviderFilterCubit, ProviderFilterState>(
        listener: (context, filterState) => _fetchProviders(),
        child: BlocBuilder<ProviderListBloc, ProviderListState>(
          builder: (context, state) {
            if (state is ProviderListLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ProviderListError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _fetchProviders,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            if (state is ProviderListLoaded) {
              if (state.providers.isEmpty) {
                return const Center(
                  child: Text('No providers found. Try adjusting your filters.'),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: state.providers.length,
                itemBuilder: (context, index) {
                  final provider = state.providers[index];
                  return ProviderCard(
                    provider: provider,
                    onTap: () => context.goNamed(
                      RouteNames.providerDetail,
                      pathParameters: {'providerId': provider.id},
                    ),
                  );
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<ProviderFilterCubit>(),
        child: const FilterBottomSheet(),
      ),
    );
  }
}
