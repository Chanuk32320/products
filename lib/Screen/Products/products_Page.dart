import 'package:flutter/material.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/Screen/firstPage.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/widgets/productCard.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:products/Service/Provider/productProvider.dart';
import 'package:products/constants.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchProducts();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final provider = context.read<ProductProvider>();
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !provider.isLoadingMore &&
        !provider.isLoading &&
        provider.hasMore) {
      provider.loadMoreProducts();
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
        onRefresh: () =>
            context.read<ProductProvider>().fetchProducts(isRefresh: true),
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Column(
              children: [
                Consumer<ProductProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return Skeletonizer(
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
                      );
                    }

                    if (provider.errorMessage != null &&
                        provider.products.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Text(
                                'เกิดข้อผิดพลาด: ${provider.errorMessage}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.red,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: () => provider.fetchProducts(),
                                child: const Text('ลองใหม่'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (provider.products.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Text(
                            'ไม่พบสินค้า',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        Center(
                          child: Wrap(
                            alignment: WrapAlignment.start,
                            spacing: 16,
                            runSpacing: 16,
                            children: List.generate(provider.products.length, (
                              index,
                            ) {
                              final product = provider.products[index];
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
                        if (provider.isLoadingMore)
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
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
