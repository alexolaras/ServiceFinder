import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_categories_usecase.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final GetCategoriesUseCase _getCategoriesUseCase;

  CategoryBloc({required GetCategoriesUseCase getCategoriesUseCase})
      : _getCategoriesUseCase = getCategoriesUseCase,
        super(const CategoryInitial()) {
    on<CategoriesFetchRequested>(_onFetch);
  }

  Future<void> _onFetch(
    CategoriesFetchRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _getCategoriesUseCase(const NoParams());
    result.fold(
      (failure) => emit(CategoryError(message: failure.message)),
      (categories) => emit(CategoryLoaded(categories: categories)),
    );
  }
}
