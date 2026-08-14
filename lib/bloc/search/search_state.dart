import 'package:equatable/equatable.dart';
import 'package:products/models/productsModel.dart';

enum SearchStatus { initial, loading, loaded, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final List<ProductsModel> searchResults;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.searchResults = const [],
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<ProductsModel>? searchResults,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      searchResults: searchResults ?? this.searchResults,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, searchResults, errorMessage];
}
