import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/Screen/firstPage.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/providers/products_provider.dart';
import 'package:products/widgets/productCard.dart';
import 'package:products/widgets/stateMessageWidget.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productsNotifierProvider.notifier).fetchProducts();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = ref.read(productsNotifierProvider);
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !state.isLoadingMore &&
        !state.isLoading &&
        state.hasMore) {
      ref.read(productsNotifierProvider.notifier).loadMoreProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final state = ref.watch(productsNotifierProvider);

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
              'รายการสินค้า',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        elevation: 0,
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FirstPage(pagenum: 1),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(Icons.search, color: Colors.white, size: 25),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref
            .read(productsNotifierProvider.notifier)
            .fetchProducts(isRefresh: true),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Column(
              children: [
                if (state.isLoading)
                  Skeletonizer(
                    enabled: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Center(
                        child: Wrap(
                          alignment: WrapAlignment.start,
                          spacing: 16,
                          runSpacing: 16,
                          children: List.generate(
                            6,
                            (index) => ProductCard(
                              onTap: () {},
                              size: size,
                              product: ProductsModel(
                                index,
                                'ชื่อสินค้าตัวอย่างสำหรับ Skeleton',
                                null,
                                null,
                                999.0,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                null,
                                '',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else if (state.errorMessage != null && state.products.isEmpty)
                  CustomErrorWidget(
                    errorMessage: state.errorMessage!,
                    onRetry: () => ref
                        .read(productsNotifierProvider.notifier)
                        .fetchProducts(),
                  )
                else if (state.products.isEmpty)
                  CustomEmptyWidget(
                    title: 'ไม่พบรายการสินค้า',
                    message: 'ขณะนี้ยังไม่มีรายการสินค้าให้แสดงผล',
                    onAction: () => ref
                        .read(productsNotifierProvider.notifier)
                        .fetchProducts(isRefresh: true),
                    actionLabel: 'โหลดใหม่',
                  )
                else
                  Column(
                    children: [
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.start,
                          spacing: 16,
                          runSpacing: 16,
                          children: List.generate(state.products.length, (
                            index,
                          ) {
                            final product = state.products[index];
                            return ProductCard(
                              size: size,
                              product: product,
                              onTap: () {
                                if (product.id != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DetailProductPage(
                                        id: product.id!,
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          }),
                        ),
                      ),
                      if (state.isLoadingMore)
                        Skeletonizer(
                          enabled: true,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 16.0,
                              bottom: 20.0,
                            ),
                            child: Center(
                              child: Wrap(
                                alignment: WrapAlignment.start,
                                spacing: 16,
                                runSpacing: 16,
                                children: List.generate(
                                  2,
                                  (index) => ProductCard(
                                    onTap: () {},
                                    size: size,
                                    product: ProductsModel(
                                      index,
                                      'กำลังโหลดสินค้าเพิ่มเติม...',
                                      null,
                                      null,
                                      500.0,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      null,
                                      '',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
