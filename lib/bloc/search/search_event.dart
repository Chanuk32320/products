import 'package:equatable/equatable.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

/// ค้นหาสินค้าจาก keyword
class SearchProducts extends SearchEvent {
  final String keyword;
  const SearchProducts({required this.keyword});

  @override
  List<Object?> get props => [keyword];
}

/// ล้างผลการค้นหา
class ClearSearch extends SearchEvent {}
