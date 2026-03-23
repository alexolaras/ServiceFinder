import 'package:equatable/equatable.dart';
import '../../domain/entities/provider_entity.dart';

abstract class ProviderDetailState extends Equatable {
  const ProviderDetailState();

  @override
  List<Object?> get props => [];
}

class ProviderDetailInitial extends ProviderDetailState {}

class ProviderDetailLoading extends ProviderDetailState {}

class ProviderDetailLoaded extends ProviderDetailState {
  final ProviderEntity provider;

  const ProviderDetailLoaded({required this.provider});

  @override
  List<Object?> get props => [provider];
}

class ProviderDetailError extends ProviderDetailState {
  final String message;

  const ProviderDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}
