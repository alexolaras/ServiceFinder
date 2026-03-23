import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_provider_detail_usecase.dart';
import 'provider_detail_state.dart';

class ProviderDetailCubit extends Cubit<ProviderDetailState> {
  final GetProviderDetailUseCase _getProviderDetailUseCase;

  ProviderDetailCubit({required GetProviderDetailUseCase getProviderDetailUseCase})
      : _getProviderDetailUseCase = getProviderDetailUseCase,
        super(ProviderDetailInitial());

  Future<void> fetchProvider(String id) async {
    emit(ProviderDetailLoading());
    final result = await _getProviderDetailUseCase(id);
    result.fold(
      (failure) => emit(ProviderDetailError(message: failure.message)),
      (provider) => emit(ProviderDetailLoaded(provider: provider)),
    );
  }
}
