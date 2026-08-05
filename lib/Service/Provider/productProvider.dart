import 'package:flutter/material.dart';
import 'package:products/Service/productService.dart';
import 'package:products/models/category.dart';
import 'package:products/models/productsModel.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductsModel> _products = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  final int _limit = 10;
  String? _errorMessage;

  List<ProductsModel> _searchResults = [];
  bool _isSearchLoading = false;
  String? _searchErrorMessage;

  List<Category> _categories = [];
  List<ProductsModel> _categoryProducts = [];
  bool _isCategoryLoading = false;
  bool _isCategoryProductsLoading = false;
  String? _selectedCategoryName;
  String? _categoryErrorMessage;
  String? _categoryProductsErrorMessage;

  ProductsModel? _selectedProduct;
  bool _isDetailLoading = false;
  String? _detailErrorMessage;

  List<ProductsModel> get products => _products;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  String? get errorMessage => _errorMessage;

  List<ProductsModel> get searchResults => _searchResults;
  bool get isSearchLoading => _isSearchLoading;
  String? get searchErrorMessage => _searchErrorMessage;

  List<Category> get categories => _categories;
  List<ProductsModel> get categoryProducts => _categoryProducts;
  bool get isCategoryLoading => _isCategoryLoading;
  bool get isCategoryProductsLoading => _isCategoryProductsLoading;
  String? get selectedCategoryName => _selectedCategoryName;
  String? get categoryErrorMessage => _categoryErrorMessage;
  String? get categoryProductsErrorMessage => _categoryProductsErrorMessage;

  ProductsModel? get selectedProduct => _selectedProduct;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailErrorMessage => _detailErrorMessage;

  String _cleanErrorMessage(Object error) {
    String msg = error.toString();
    if (msg.startsWith('Exception: ')) {
      msg = msg.substring('Exception: '.length);
    }
    return msg;
  }

  Future<void> fetchProducts({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMore = true;
    } else {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final data = await ProductService.getProducts(page: 1, limit: _limit);

      _currentPage = 1;
      _products = data;
      _isLoading = false;
      _hasMore = data.length >= _limit;
      _errorMessage = null;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _cleanErrorMessage(e);
    }

    notifyListeners();
  }

  Future<void> getSearch(String keyword) async {
    if (keyword.trim().isEmpty) {
      _searchResults = [];
      _isSearchLoading = false;
      _searchErrorMessage = null;
      notifyListeners();
      return;
    }

    _isSearchLoading = true;
    _searchErrorMessage = null;
    notifyListeners();

    try {
      final results = await ProductService.getSearch(keyword: keyword.trim());
      _searchResults = results;
      _isSearchLoading = false;
      _searchErrorMessage = null;
    } catch (e) {
      _searchResults = [];
      _isSearchLoading = false;
      _searchErrorMessage = _cleanErrorMessage(e);
    }

    notifyListeners();
  }

  void clearSearch() {
    _searchResults = [];
    _isSearchLoading = false;
    _searchErrorMessage = null;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _isCategoryLoading = true;
    _categoryErrorMessage = null;
    notifyListeners();

    try {
      final categoryList = await ProductService.getCategory();
      _categories = categoryList;
      _isCategoryLoading = false;

      if (_categories.isNotEmpty) {
        final firstCategory = _categories[0];
        final firstName = firstCategory.name ?? firstCategory.slug ?? '';
        if (firstName.isNotEmpty) {
          _selectedCategoryName = firstName;
          await fetchCategoryProducts(firstName);
          return;
        }
      }
    } catch (e) {
      _categories = [];
      _isCategoryLoading = false;
      _categoryErrorMessage = _cleanErrorMessage(e);
    }

    notifyListeners();
  }

  Future<void> fetchCategoryProducts(String categoryName) async {
    _selectedCategoryName = categoryName;
    _isCategoryProductsLoading = true;
    _categoryProductsErrorMessage = null;
    notifyListeners();

    try {
      final products = await ProductService.getCategoryByname(
        keyword: categoryName,
      );
      _categoryProducts = products;
      _isCategoryProductsLoading = false;
      _categoryProductsErrorMessage = null;
    } catch (e) {
      _categoryProducts = [];
      _isCategoryProductsLoading = false;
      _categoryProductsErrorMessage = _cleanErrorMessage(e);
    }

    notifyListeners();
  }

  Future<void> loadMoreProducts() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final newData = await ProductService.getProducts(
        page: nextPage,
        limit: _limit,
      );

      _currentPage = nextPage;
      _products.addAll(newData);
      _hasMore = newData.length >= _limit;
    } catch (e) {
      _errorMessage = _cleanErrorMessage(e);
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductById(int id) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;
    _selectedProduct = null;
    notifyListeners();

    try {
      final product = await ProductService.getProductById(id: id);
      _selectedProduct = product;
      _isDetailLoading = false;
    } catch (e) {
      _selectedProduct = null;
      _isDetailLoading = false;
      _detailErrorMessage = _cleanErrorMessage(e);
    }

    notifyListeners();
  }

  void clearSelectedProduct() {
    _selectedProduct = null;
    _isDetailLoading = false;
    _detailErrorMessage = null;
    notifyListeners();
  }
}
