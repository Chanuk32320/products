import 'package:equatable/equatable.dart';

sealed class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

/// โหลดรายละเอียดสินค้าจาก ID
class FetchProductDetail extends ProductDetailEvent {
  final int id;
  const FetchProductDetail({required this.id});

  @override
  List<Object?> get props => [id];
}

/// ล้างข้อมูลรายละเอียดสินค้า
class ClearProductDetail extends ProductDetailEvent {}
