import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Service/productService.dart';
import 'package:products/models/productsModel.dart';

class SearchState {
  final List<ProductsModel> searchResults;
  final bool isSearchLoading;
  final String? searchErrorMessage;

  const SearchState({
    this.searchResults = const [],
    this.isSearchLoading = false,
    this.searchErrorMessage,
  });

  SearchState copyWith({
    List<ProductsModel>? searchResults,
    bool? isSearchLoading,
    String? searchErrorMessage,
    bool clearError = false,
  }) {
    return SearchState(
      searchResults: searchResults ?? this.searchResults,
      isSearchLoading: isSearchLoading ?? this.isSearchLoading,
      searchErrorMessage:
          clearError ? null : (searchErrorMessage ?? this.searchErrorMessage),
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(const SearchState());

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> getSearch(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) {
      state = const SearchState();
      return;
    }

    state = state.copyWith(isSearchLoading: true, clearError: true);

    try {
      final results = await ProductService.getSearch(keyword: trimmed);
      state = state.copyWith(
        searchResults: results,
        isSearchLoading: false,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        searchResults: [],
        isSearchLoading: false,
        searchErrorMessage: _cleanErrorMessage(e),
      );
    }
  }

  void clearSearch() {
    state = const SearchState();
  }
}

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier();
});
