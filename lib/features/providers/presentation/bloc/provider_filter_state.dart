import 'package:equatable/equatable.dart';
import '../../domain/entities/provider_filter_entity.dart';

class ProviderFilterState extends Equatable {
  final ProviderFilterEntity filter;

  const ProviderFilterState({required this.filter});

  @override
  List<Object?> get props => [filter];
}
