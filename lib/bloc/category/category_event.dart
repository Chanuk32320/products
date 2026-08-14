import 'package:equatable/equatable.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

/// โหลดรายการหมวดหมู่ทั้งหมด
class FetchCategories extends CategoryEvent {}

/// โหลดสินค้าตามหมวดหมู่ที่เลือก
class FetchCategoryProducts extends CategoryEvent {
  final String categoryName;
  const FetchCategoryProducts({required this.categoryName});

  @override
  List<Object?> get props => [categoryName];
}
