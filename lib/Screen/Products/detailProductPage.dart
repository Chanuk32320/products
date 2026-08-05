import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:products/Service/Provider/productProvider.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

class DetailProductPage extends StatefulWidget {
  const DetailProductPage({super.key, required this.id});
  final int id;

  @override
  State<DetailProductPage> createState() => _DetailProductPageState();
}

class _DetailProductPageState extends State<DetailProductPage> {
  int _selectedImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProductById(widget.id);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF9),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [mainColor, secondColor],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'รายละเอียดสินค้า',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        elevation: 0,
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          if (provider.isDetailLoading) {
            return _buildSkeletonLoading(context);
          }

          if (provider.detailErrorMessage != null) {
            return _buildErrorWidget(context, provider);
          }

          final product = provider.selectedProduct;
          if (product == null) {
            return _buildNotFoundWidget(context);
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Image Gallery Carousel ---
                      _buildImageCarousel(product),

                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // --- Category & Brand Tags ---
                            _buildHeaderTags(product),
                            const SizedBox(height: 8),

                            // --- Product Title ---
                            Text(
                              product.title ?? 'ไม่มีชื่อสินค้า',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // --- Price & Discount Section ---
                            _buildPriceSection(product),
                            const SizedBox(height: 12),

                            // --- Rating & Stock Info ---
                            _buildRatingAndStock(product),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                            const SizedBox(height: 16),

                            // --- Description Section ---
                            _buildDescriptionSection(product),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: Color(0xFFEEEEEE)),
                            const SizedBox(height: 16),

                            // --- Specifications / Product Details ---
                            _buildProductSpecs(product),
                            const SizedBox(height: 16),

                            // --- Customer Reviews Section ---
                            if (product.reviews != null &&
                                product.reviews!.isNotEmpty) ...[
                              const Divider(
                                height: 1,
                                color: Color(0xFFEEEEEE),
                              ),
                              const SizedBox(height: 16),
                              _buildReviewsSection(product),
                            ],
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Bottom Action Bar ---
              _buildBottomActionBar(context, product),
            ],
          );
        },
      ),
    );
  }

  // --- Image Gallery & Carousel ---
  Widget _buildImageCarousel(ProductsModel product) {
    final images = product.images != null && product.images!.isNotEmpty
        ? product.images!
        : (product.thumbnail != null && product.thumbnail!.isNotEmpty
              ? [product.thumbnail!]
              : <String>[]);

    if (images.isEmpty) {
      return Container(
        height: 280,
        width: double.infinity,
        color: Colors.grey[100],
        child: Image.asset('assets/icons/no-image.png', fit: BoxFit.contain),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: 300,
          width: double.infinity,
          color: Colors.white,
          child: PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                _selectedImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return CachedNetworkImage(
                imageUrl: images[index],
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                errorWidget: (context, url, error) => Image.asset(
                  'assets/icons/no-image.png',
                  fit: BoxFit.contain,
                ),
              );
            },
          ),
        ),
        if (images.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _selectedImageIndex == index ? 20 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _selectedImageIndex == index
                        ? mainColor
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- Header Category & Brand Chips ---
  Widget _buildHeaderTags(ProductsModel product) {
    return Row(
      children: [
        if (product.category != null && product.category!.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: mainColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              product.category!.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: mainColor,
              ),
            ),
          ),
        if (product.brand != null && product.brand!.isNotEmpty) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              product.brand!,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPriceSection(ProductsModel product) {
    final price = product.price ?? 0.0;
    final discount = product.discountPercentage ?? 0.0;
    final hasDiscount = discount > 0;
    final originalPrice = hasDiscount ? price / (1 - (discount / 100)) : price;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '฿${price.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: mainColor,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 10),
          Text(
            '฿${originalPrice.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[500],
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Text(
              '-${discount.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRatingAndStock(ProductsModel product) {
    final rating = product.rating ?? 0.0;
    final stock = product.stock ?? 0;
    final isAvailable = product.availabilityStatus == 'In Stock' || stock > 0;

    return Row(
      children: [
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (product.reviews != null) ...[
              const SizedBox(width: 4),
              Text(
                '(${product.reviews!.length} รีวิว)',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isAvailable ? Colors.green[50] : Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isAvailable ? Colors.green[300]! : Colors.red[300]!,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isAvailable
                    ? Icons.check_circle_outline
                    : Icons.cancel_outlined,
                size: 14,
                color: isAvailable ? Colors.green[700] : Colors.red[700],
              ),
              const SizedBox(width: 4),
              Text(
                isAvailable ? 'มีสินค้า ($stock ชิ้น)' : 'สินค้าหมด',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isAvailable ? Colors.green[700] : Colors.red[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(ProductsModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'รายละเอียดสินค้า',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description ?? 'ไม่มีรายละเอียดสินค้า',
          style: TextStyle(fontSize: 14, color: Colors.grey[800], height: 1.5),
        ),
      ],
    );
  }

  Widget _buildProductSpecs(ProductsModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ข้อมูลจำเพาะ',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              if (product.sku != null) _buildSpecRow('SKU', product.sku!),
              if (product.weight != null)
                _buildSpecRow('น้ำหนัก', '${product.weight} กรัม'),
              if (product.warrantyInformation != null)
                _buildSpecRow('การรับประกัน', product.warrantyInformation!),
              if (product.shippingInformation != null)
                _buildSpecRow('การจัดส่ง', product.shippingInformation!),
              if (product.returnPolicy != null)
                _buildSpecRow('นโยบายการคืนเงิน', product.returnPolicy!),
              if (product.minimumOrderQuantity != null)
                _buildSpecRow(
                  'ขั้นต่ำการสั่งซื้อ',
                  '${product.minimumOrderQuantity} ชิ้น',
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              title,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(ProductsModel product) {
    final reviews = product.reviews ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'รีวิวจากผู้ใช้',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              '${reviews.length} รายการ',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reviews.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final review = reviews[index];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: mainColor.withValues(alpha: 0.1),
                        child: Text(
                          (review.reviewerName ?? 'U').isNotEmpty
                              ? review.reviewerName![0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: mainColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          review.reviewerName ?? 'ผู้ใช้ที่ไม่ระบุชื่อ',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(
                          5,
                          (starIndex) => Icon(
                            starIndex < (review.rating ?? 0)
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 14,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    review.comment ?? '',
                    style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                  ),
                  if (review.date != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      review.date.toString().split('T')[0],
                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ProductsModel product) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_shopping_cart, color: mainColor),
                label: const Text(
                  'เพิ่มลงตะกร้า',
                  style: TextStyle(
                    color: mainColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: mainColor, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'ซื้อเลย',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Skeleton Loading View ---
  Widget _buildSkeletonLoading(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 260,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 16),
            Container(height: 20, width: 100, color: Colors.white),
            const SizedBox(height: 10),
            Container(height: 24, width: 250, color: Colors.white),
            const SizedBox(height: 12),
            Container(height: 30, width: 150, color: Colors.white),
            const SizedBox(height: 20),
            Container(height: 100, width: double.infinity, color: Colors.white),
          ],
        ),
      ),
    );
  }

  // --- Error View ---
  Widget _buildErrorWidget(BuildContext context, ProductProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 70,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 16),
            const Text(
              'ไม่สามารถโหลดข้อมูลสินค้าได้',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.detailErrorMessage ?? '',
              style: const TextStyle(fontSize: 13, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                provider.fetchProductById(widget.id);
              },
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                'ลองอีกครั้ง',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: mainColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Not Found View ---
  Widget _buildNotFoundWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'ไม่พบข้อมูลสินค้านี้',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
