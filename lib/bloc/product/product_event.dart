import 'package:equatable/equatable.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// โหลดสินค้าหน้าแรก หรือ refresh
class FetchProducts extends ProductEvent {
  final bool isRefresh;
  const FetchProducts({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

/// โหลดสินค้าเพิ่มเติม (infinite scroll)
class LoadMoreProducts extends ProductEvent {}
