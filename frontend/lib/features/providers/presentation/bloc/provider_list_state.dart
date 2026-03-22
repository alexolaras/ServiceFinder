import 'package:equatable/equatable.dart';
import '../../domain/entities/provider_entity.dart';

sealed class ProviderListState extends Equatable {
  const ProviderListState();

  @override
  List<Object?> get props => [];
}

class ProviderListInitial extends ProviderListState {
  const ProviderListInitial();
}

class ProviderListLoading extends ProviderListState {
  const ProviderListLoading();
}

class ProviderListLoaded extends ProviderListState {
  final List<ProviderEntity> providers;

  const ProviderListLoaded({required this.providers});

  @override
  List<Object?> get props => [providers];
}

class ProviderListError extends ProviderListState {
  final String message;

  const ProviderListError({required this.message});

  @override
  List<Object?> get props => [message];
}
