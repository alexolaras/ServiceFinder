import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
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
  final Failure failure;

  const ProviderDetailError({required this.failure});

  @override
  List<Object?> get props => [failure];
}
