import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/provider_filter_entity.dart';
import 'provider_filter_state.dart';

class ProviderFilterCubit extends Cubit<ProviderFilterState> {
  ProviderFilterCubit()
      : super(const ProviderFilterState(filter: ProviderFilterEntity()));

  void updateCategory(String? categoryId) {
    emit(ProviderFilterState(
      filter: state.filter.copyWith(categoryId: categoryId),
    ));
  }

  void updateMaxDistance(double? km) {
    emit(ProviderFilterState(
      filter: state.filter.copyWith(maxDistanceKm: km),
    ));
  }

  void updateMinRating(double? rating) {
    emit(ProviderFilterState(
      filter: state.filter.copyWith(minRating: rating),
    ));
  }

  void toggleAvailableOnly(bool value) {
    emit(ProviderFilterState(
      filter: state.filter.copyWith(availableOnly: value),
    ));
  }

  void updateSearchQuery(String? query) {
    emit(ProviderFilterState(
      filter: state.filter.copyWith(searchQuery: query),
    ));
  }

  void resetFilters() {
    emit(const ProviderFilterState(filter: ProviderFilterEntity()));
  }
}
