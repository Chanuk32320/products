import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/providers/search_provider.dart';
import 'package:products/widgets/productCard.dart';
import 'package:products/widgets/stateMessageWidget.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, this.previousPage});
  final Widget? previousPage;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  void _onTextChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (text.trim().isEmpty) {
        ref.read(searchNotifierProvider.notifier).clearSearch();
      } else {
        ref.read(searchNotifierProvider.notifier).getSearch(text);
      }
    });
  }

  void _onSearchSubmitted(String text) {
    _debounce?.cancel();
    if (text.trim().isNotEmpty) {
      ref.read(searchNotifierProvider.notifier).getSearch(text);
    } else {
      ref.read(searchNotifierProvider.notifier).clearSearch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final searchState = ref.watch(searchNotifierProvider);

    return GestureDetector(
      onTap: () => _focusNode.unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFFFFCF9),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFFFCF9),
          elevation: 0,
          toolbarHeight: 70,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _focusNode,
                    onChanged: _onTextChanged,
                    onSubmitted: _onSearchSubmitted,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'ค้นหาสินค้า...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(Icons.search, color: mainColor),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Colors.grey,
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(searchNotifierProvider.notifier)
                                    .clearSearch();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Builder(
            builder: (context) {
              final query = _searchController.text.trim();

              if (query.isEmpty) {
                return const CustomEmptyWidget(
                  icon: Icons.search_rounded,
                  title: 'ค้นหาสินค้าที่ต้องการ',
                  message:
                      'พิมพ์ชื่อสินค้าหรือคำค้นหาในช่องด้านบนเพื่อค้นหาสินค้า',
                );
              }

              if (searchState.isSearchLoading) {
                return Skeletonizer(
                  enabled: true,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ผลการค้นหา (6 รายการ)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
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
                                  'ค้นหาสินค้าตัวอย่าง Skeleton',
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
                      ],
                    ),
                  ),
                );
              }

              if (searchState.searchErrorMessage != null) {
                return CustomErrorWidget(
                  errorMessage: searchState.searchErrorMessage!,
                  onRetry: () => ref
                      .read(searchNotifierProvider.notifier)
                      .getSearch(query),
                );
              }

              if (searchState.searchResults.isEmpty) {
                return CustomEmptyWidget(
                  icon: Icons.search_off_rounded,
                  title: 'ไม่พบสินค้าที่ค้นหา',
                  message:
                      'ไม่พบสินค้าที่ตรงกับคำค้นหา "$query"\nลองค้นหาด้วยคำค้นอื่น',
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ผลการค้นหา (${searchState.searchResults.length} รายการ)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.start,
                        spacing: 16,
                        runSpacing: 16,
                        children: List.generate(
                          searchState.searchResults.length,
                          (index) {
                            final product = searchState.searchResults[index];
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
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
