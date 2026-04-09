import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/my_provider_entity.dart';
import '../../domain/usecases/get_my_provider_usecase.dart';

// ── State ──

abstract class MyProviderState extends Equatable {
  const MyProviderState();

  @override
  List<Object?> get props => [];
}

class MyProviderInitial extends MyProviderState {}

class MyProviderLoading extends MyProviderState {}

class MyProviderLoaded extends MyProviderState {
  final MyProviderEntity? provider;

  const MyProviderLoaded({this.provider});

  bool get isProvider => provider != null;

  @override
  List<Object?> get props => [provider];
}

class MyProviderError extends MyProviderState {
  final String message;

  const MyProviderError({required this.message});

  @override
  List<Object?> get props => [message];
}

// ── Cubit ──

class MyProviderCubit extends Cubit<MyProviderState> {
  final GetMyProviderUseCase _getMyProviderUseCase;

  MyProviderCubit({required GetMyProviderUseCase getMyProviderUseCase})
      : _getMyProviderUseCase = getMyProviderUseCase,
        super(MyProviderInitial());

  Future<void> fetch() async {
    emit(MyProviderLoading());
    final result = await _getMyProviderUseCase(const NoParams());
    result.fold(
      (failure) => emit(MyProviderError(message: failure.message)),
      (provider) => emit(MyProviderLoaded(provider: provider)),
    );
  }
}
