// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'productsModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductsModel _$ProductsModelFromJson(Map<String, dynamic> json) =>
    ProductsModel(
      (json['id'] as num?)?.toInt(),
      json['title'] as String?,
      (json['price'] as num?)?.toDouble(),
      json['thumbnail'] as String?,
    );

Map<String, dynamic> _$ProductsModelToJson(ProductsModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'price': instance.price,
      'thumbnail': instance.thumbnail,
    };
