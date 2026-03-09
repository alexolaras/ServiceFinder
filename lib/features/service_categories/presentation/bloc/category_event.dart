import 'package:equatable/equatable.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class CategoriesFetchRequested extends CategoryEvent {
  const CategoriesFetchRequested();
}
