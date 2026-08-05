import 'package:json_annotation/json_annotation.dart';

part 'productsModel.g.dart';

@JsonSerializable()
class ProductsModel {
  int? id;
  String? title;
  double? price;
  String? thumbnail;

  ProductsModel(this.id, this.title, this.price, [this.thumbnail]);

  factory ProductsModel.fromJson(Map<String, dynamic> json) =>
      _$ProductsModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductsModelToJson(this);
}
