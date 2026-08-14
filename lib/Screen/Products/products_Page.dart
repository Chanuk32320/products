import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/Screen/firstPage.dart';
import 'package:products/bloc/product/product_bloc.dart';
import 'package:products/bloc/product/product_event.dart';
import 'package:products/bloc/product/product_state.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/widgets/productCard.dart';
import 'package:products/widgets/stateMessageWidget.dart';
import 'package:skeletonizer/skeletonizer.dart';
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
      context.read<ProductBloc>().add(const FetchProducts());
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = context.read<ProductBloc>().state;
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !state.isLoadingMore &&
        state.status != ProductStatus.loading &&
        state.hasMore) {
      context.read<ProductBloc>().add(LoadMoreProducts());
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
        onRefresh: () async {
          context.read<ProductBloc>().add(const FetchProducts(isRefresh: true));
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Column(
              children: [
                BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state.status == ProductStatus.loading) {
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

                    if (state.status == ProductStatus.error &&
                        state.products.isEmpty) {
                      return CustomErrorWidget(
                        errorMessage: state.errorMessage!,
                        onRetry: () => context
                            .read<ProductBloc>()
                            .add(const FetchProducts()),
                      );
                    }

                    if (state.products.isEmpty) {
                      return CustomEmptyWidget(
                        title: 'ไม่พบรายการสินค้า',
                        message: 'ขณะนี้ยังไม่มีรายการสินค้าให้แสดงผล',
                        onAction: () => context
                            .read<ProductBloc>()
                            .add(const FetchProducts(isRefresh: true)),
                        actionLabel: 'โหลดใหม่',
                      );
                    }

                    return Column(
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
