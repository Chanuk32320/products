import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:products/Products/Service/productService.dart';
import 'package:products/components/dialog.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<ProductsModel> shops = [];
  bool loadPage = true;
  bool isLoadingMore = false;
  bool hasMore = true;
  int currentPage = 1;
  final int limit = 10;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    getShopData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoadingMore &&
        !loadPage &&
        hasMore) {
      loadMoreData();
    }
  }

  Future<void> getShopData({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        currentPage = 1;
        hasMore = true;
      } else {
        setState(() {
          loadPage = true;
        });
      }

      final data = await ProductService.getProducts(
        page: 1,
        limit: limit,
      );

      setState(() {
        currentPage = 1;
        shops = data;
        loadPage = false;
        if (data.length < limit) {
          hasMore = false;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadPage = false;
      });
      showDialog(
        context: context,
        builder: (context) => DialogError(
          title: 'เกิดข้อผิดพลาด: $e',
          pressYes: () {
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  Future<void> loadMoreData() async {
    if (isLoadingMore || !hasMore) return;

    setState(() {
      isLoadingMore = true;
    });

    try {
      final nextPage = currentPage + 1;
      final newData = await ProductService.getProducts(
        page: nextPage,
        limit: limit,
      );

      setState(() {
        currentPage = nextPage;
        shops.addAll(newData);
        isLoadingMore = false;
        if (newData.length < limit) {
          hasMore = false;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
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
        title: const Row(
          children: [
            Text(
              'ร้านค้า',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => getShopData(isRefresh: true),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Column(
              children: [
                Image.asset(
                  'assets/images/อาหารสัตว์.jpg',
                  fit: BoxFit.cover,
                  width: size.width,
                  height: size.height * 0.25,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/icons/LogoApp.png',
                    width: size.width,
                    height: size.height * 0.25,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      loadPage
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(
                                  color: Color(0xFF46B5FF),
                                ),
                              ),
                            )
                          : shops.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: Text(
                                  'ไม่พบสินค้า',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            )
                          : Align(
                              alignment: Alignment.topLeft,
                              child: Wrap(
                                alignment: WrapAlignment.start,
                                spacing: 16,
                                runSpacing: 16,
                                children: List.generate(shops.length, (index) {
                                  final shop = shops[index];
                                  final imageUrl = shop.thumbnail ?? '';

                                  return GestureDetector(
                                    onTap: () {},
                                    child: Container(
                                      width: (size.width - 32 - 16) / 2,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                        horizontal: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(8),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.1),
                                            spreadRadius: 1,
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Center(
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(
                                                8,
                                              ),
                                              child: imageUrl.isEmpty
                                                  ? Image.asset(
                                                      'assets/images/fooddog.jpg',
                                                      height: size.height * 0.18,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                    )
                                                  : CachedNetworkImage(
                                                      height: size.height * 0.18,
                                                      width: double.infinity,
                                                      imageUrl: imageUrl,
                                                      fit: BoxFit.cover,
                                                      placeholder:
                                                          (
                                                            context,
                                                            url,
                                                          ) => const Center(
                                                            child:
                                                                CircularProgressIndicator(
                                                                  strokeWidth: 1,
                                                                ),
                                                          ),
                                                      errorWidget:
                                                          (
                                                            context,
                                                            url,
                                                            error,
                                                          ) => Image.asset(
                                                            'assets/images/fooddog.jpg',
                                                            fit: BoxFit.cover,
                                                          ),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            shop.title ?? 'ไม่มีชื่อสินค้า',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (shop.price != null)
                                            Text(
                                              '฿${shop.price}',
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                      if (isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF46B5FF),
                            ),
                          ),
                        ),
                      if (!hasMore && shops.isNotEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(
                            child: Text(
                              'โหลดข้อมูลครบทั้งหมดแล้ว',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
