import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.size,
    required this.product,
    required this.onTap,
  });

  final Size size;
  final ProductsModel product;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.thumbnail ?? '';

    return InkWell(
      onTap: onTap,
      child: Container(
        width: (size.width - 32 - 16) / 2,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              spreadRadius: 1,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageUrl.isEmpty
                  ? Image.asset(
                      'assets/icons/no-image.png',
                      height: size.height * 0.16,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : CachedNetworkImage(
                      height: size.height * 0.16,
                      width: double.infinity,
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(strokeWidth: 1),
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        'assets/icons/no-image.png',
                        fit: BoxFit.cover,
                      ),
                    ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: size.height * 0.04,
              child: Text(
                product.title ?? 'ไม่มีชื่อสินค้า',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (product.price != null)
              Text(
                '฿${product.price}',
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13,
                  color: mainColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
