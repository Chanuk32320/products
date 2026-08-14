import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Service/productService.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc() : super(const SearchState()) {
    on<SearchProducts>(_onSearchProducts);
    on<ClearSearch>(_onClearSearch);
  }

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<SearchState> emit,
  ) async {
    final keyword = event.keyword.trim();
    if (keyword.isEmpty) {
      emit(const SearchState());
      return;
    }

    emit(state.copyWith(status: SearchStatus.loading, errorMessage: null));

    try {
      final results = await ProductService.getSearch(keyword: keyword);
      emit(state.copyWith(
        status: SearchStatus.loaded,
        searchResults: results,
        errorMessage: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        searchResults: const [],
        errorMessage: _cleanErrorMessage(e),
      ));
    }
  }

  void _onClearSearch(
    ClearSearch event,
    Emitter<SearchState> emit,
  ) {
    emit(const SearchState());
  }
}
