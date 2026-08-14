import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:products/Screen/Products/detailProductPage.dart';
import 'package:products/constants.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';
import 'package:products/providers/categories_provider.dart';
import 'package:products/widgets/productCard.dart';
import 'package:products/widgets/stateMessageWidget.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  String _formatCategoryName(String name) {
    if (name.isEmpty) return '';
    final words = name.replaceAll('-', ' ').replaceAll('_', ' ').split(' ');
    return words
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
  }

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final asyncCategories = ref.watch(categoriesProvider);
    final selectedCategoryName = ref.watch(selectedCategoryNameProvider);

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
        child: asyncCategories.when(
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Skeletonizer(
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
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              Expanded(child: _buildSkeletonProductList(size)),
            ],
          ),
          error: (err, _) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomErrorWidget(
              errorMessage: _cleanErrorMessage(err),
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
          ),
          data: (categories) {
            if (categories.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: CustomEmptyWidget(
                  icon: Icons.inventory_2_outlined,
                  title: 'ไม่พบข้อมูลหมวดหมู่สินค้า',
                  message: 'ไม่พบข้อมูลหมวดหมู่สินค้าในระบบ',
                  onAction: () => ref.invalidate(categoriesProvider),
                  actionLabel: 'ลองใหม่',
                ),
              );
            }

            final firstCategory = categories.first;
            final defaultCategory =
                firstCategory.name ?? firstCategory.slug ?? '';
            final effectiveSelectedCategory =
                selectedCategoryName ?? defaultCategory;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                _buildCategoryHeader(
                  context,
                  categories,
                  effectiveSelectedCategory,
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                Expanded(
                  child: _buildProductList(
                    context,
                    effectiveSelectedCategory,
                    size,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(
    BuildContext context,
    List<Category> categories,
    String selectedName,
  ) {
    final displayName = _formatCategoryName(selectedName);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () => _showCategorySearchPicker(context, categories, selectedName),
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
    List<Category> categories,
    String selectedName,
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
            final filteredCategories = categories.where((cat) {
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
                              final isSelected = selectedName == rawName;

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
                                    ref
                                        .read(
                                          selectedCategoryNameProvider.notifier,
                                        )
                                        .state = rawName;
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
    String categoryName,
    Size size,
  ) {
    final asyncProducts = ref.watch(categoryProductsProvider(categoryName));

    return asyncProducts.when(
      loading: () => _buildSkeletonProductList(size),
      error: (err, _) => CustomErrorWidget(
        errorMessage: _cleanErrorMessage(err),
        onRetry: () {
          ref.invalidate(categoryProductsProvider(categoryName));
        },
      ),
      data: (products) {
        if (products.isEmpty) {
          final catName = _formatCategoryName(categoryName);
          return CustomEmptyWidget(
            icon: Icons.inventory_2_outlined,
            title: 'ไม่พบรายการสินค้า',
            message: catName.isNotEmpty
                ? 'ขณะนี้ไม่พบรายการสินค้าในหมวดหมู่ "$catName"'
                : 'ขณะนี้ไม่พบรายการสินค้าในหมวดหมู่นี้',
            onAction: () {
              ref.invalidate(categoryProductsProvider(categoryName));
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
                  children: List.generate(products.length, (index) {
                    final product = products[index];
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
      },
    );
  }

  Widget _buildSkeletonProductList(Size size) {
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
}
