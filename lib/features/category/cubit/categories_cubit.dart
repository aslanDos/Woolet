import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:woolet/features/category/domain/category.dart';
import 'package:woolet/features/category/domain/category_repository.dart';

enum CategoriesStatus { loading, ready, failed }

typedef CategoriesState = ({
  CategoriesStatus status,
  List<Category> categories,
});

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository)
    : super((status: CategoriesStatus.loading, categories: const [])) {
    _subscribe();
  }

  final CategoryRepository _repository;
  StreamSubscription<List<Category>>? _subscription;

  void _subscribe() {
    _subscription = _repository.watchCategories().listen(
      (categories) =>
          emit((status: CategoriesStatus.ready, categories: categories)),
      onError: (Object error, StackTrace stack) {
        addError(error, stack);
        emit((status: CategoriesStatus.failed, categories: state.categories));
      },
    );
  }

  Future<void> retry() async {
    if (state.status != CategoriesStatus.failed) return;
    emit((status: CategoriesStatus.loading, categories: state.categories));
    await _subscription?.cancel();
    if (!isClosed) _subscribe();
  }

  Future<void> add(CategoryType type, CategoryDetails details) =>
      _repository.add(type, details);

  Future<void> update(String id, CategoryDetails details) =>
      _repository.update(id, details);

  Future<void> move(String id, CategoryMove direction) =>
      _repository.move(id, direction);

  @override
  Future<void> close() async {
    final cancellation = _subscription?.cancel();
    final closing = super.close();
    await cancellation;
    await closing;
  }

  Future<void> delete(String id) => _repository.delete(id);
}
