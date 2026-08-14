import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/bloc/category/category_bloc.dart';
import 'package:products/bloc/category/category_event.dart';
import 'package:products/bloc/category/category_state.dart';
import 'package:products/constants.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/widgets/productCard.dart';
import 'package:products/widgets/stateMessageWidget.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryBloc>().add(FetchCategories());
    });
  }

  String _formatCategoryName(String name) {
    if (name.isEmpty) return '';
    final words = name.replaceAll('-', ' ').replaceAll('_', ' ').split(' ');
    return words
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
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
        title: const Text(
          'หมวดหมู่สินค้า',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                _buildCategoryHeader(state),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),

                Expanded(child: _buildProductList(context, state, size)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(CategoryState state) {
    if (state.status == CategoryStatus.loading) {
      return Skeletonizer(
        enabled: true,
        child: Container(
          height: 52,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: const Text('กำลังโหลดหมวดหมู่สินค้า...'),
        ),
      );
    }

    if (state.categoryErrorMessage != null && state.categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.categoryErrorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () =>
                    context.read<CategoryBloc>().add(FetchCategories()),
                child: const Text(
                  'ลองใหม่',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              color: Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'ไม่พบข้อมูลหมวดหมู่สินค้า',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const Spacer(),
            TextButton(
              onPressed: () =>
                  context.read<CategoryBloc>().add(FetchCategories()),
              child: const Text('ลองใหม่'),
            ),
          ],
        ),
      );
    }

    final selectedName = state.selectedCategoryName ?? '';
    final displayName = _formatCategoryName(selectedName);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () => _showCategorySearchPicker(context, state),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: mainColor.withValues(alpha: 0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.category_rounded, color: mainColor, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'หมวดหมู่สินค้าที่เลือก',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName.isEmpty ? 'เลือกหมวดหมู่สินค้า' : displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: mainColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: mainColor,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCategorySearchPicker(
    BuildContext context,
    CategoryState categoryState,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        String searchQuery = '';
        final controller = TextEditingController();

        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredCategories = categoryState.categories.where((cat) {
              final rawName = cat.name ?? cat.slug ?? '';
              final formattedName = _formatCategoryName(rawName);
              return rawName.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  formattedName.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: mainColor),
                        SizedBox(width: 8),
                        Text(
                          'ค้นหาและเลือกหมวดหมู่',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      controller: controller,
                      onChanged: (value) {
                        setModalState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'พิมพ์เพื่อค้นหาหมวดหมู่สินค้า...',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(Icons.search, color: mainColor),
                        suffixIcon: controller.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                                onPressed: () {
                                  controller.clear();
                                  setModalState(() {
                                    searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: mainColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),

                  Expanded(
                    child: filteredCategories.isEmpty
                        ? CustomEmptyWidget(
                            icon: Icons.search_off_rounded,
                            title: 'ไม่พบหมวดหมู่',
                            message:
                                'ไม่พบหมวดหมู่สินค้าที่ตรงกับ "$searchQuery"',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: filteredCategories.length,
                            separatorBuilder: (context, index) => const Divider(
                              height: 1,
                              indent: 20,
                              endIndent: 20,
                            ),
                            itemBuilder: (context, index) {
                              final cat = filteredCategories[index];
                              final rawName = cat.name ?? cat.slug ?? '';
                              final formattedName = _formatCategoryName(
                                rawName,
                              );
                              final isSelected =
                                  categoryState.selectedCategoryName == rawName;

                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 4,
                                ),
                                title: Text(
                                  formattedName,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? mainColor
                                        : Colors.black87,
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(
                                        Icons.check_circle_rounded,
                                        color: mainColor,
                                      )
                                    : null,
                                onTap: () {
                                  Navigator.pop(context);
                                  if (!isSelected) {
                                    this.context.read<CategoryBloc>().add(
                                      FetchCategoryProducts(
                                        categoryName: rawName,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProductList(
    BuildContext context,
    CategoryState state,
    Size size,
  ) {
    if (state.isCategoryProductsLoading) {
      return Skeletonizer(
        enabled: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(
              6,
              (index) => ProductCard(
                onTap: () {},
                size: size,
                product: ProductsModel(
                  index,
                  'สินค้าหมวดหมู่ Skeleton',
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
      );
    }

    if (state.categoryProductsErrorMessage != null &&
        state.categoryProducts.isEmpty) {
      return CustomErrorWidget(
        errorMessage: state.categoryProductsErrorMessage!,
        onRetry: () {
          if (state.selectedCategoryName != null) {
            context.read<CategoryBloc>().add(
              FetchCategoryProducts(
                categoryName: state.selectedCategoryName!,
              ),
            );
          } else {
            context.read<CategoryBloc>().add(FetchCategories());
          }
        },
      );
    }

    if (state.categoryProducts.isEmpty) {
      final catName = _formatCategoryName(state.selectedCategoryName ?? '');
      return CustomEmptyWidget(
        icon: Icons.inventory_2_outlined,
        title: 'ไม่พบรายการสินค้า',
        message: catName.isNotEmpty
            ? 'ขณะนี้ไม่พบรายการสินค้าในหมวดหมู่ "$catName"'
            : 'ขณะนี้ไม่พบรายการสินค้าในหมวดหมู่นี้',
        onAction: () {
          if (state.selectedCategoryName != null) {
            context.read<CategoryBloc>().add(
              FetchCategoryProducts(
                categoryName: state.selectedCategoryName!,
              ),
            );
          }
        },
        actionLabel: 'ลองใหม่',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Wrap(
              alignment: WrapAlignment.start,
              spacing: 16,
              runSpacing: 16,
              children: List.generate(state.categoryProducts.length, (
                index,
              ) {
                final product = state.categoryProducts[index];
                return ProductCard(
                  size: size,
                  product: product,
                  onTap: () {
                    if (product.id != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailProductPage(id: product.id!),
                        ),
                      );
                    }
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
