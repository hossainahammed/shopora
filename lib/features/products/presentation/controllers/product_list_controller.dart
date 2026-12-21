import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/core/constants/app_constants.dart';
import 'package:shopora/core/error/exceptions.dart';
import 'package:shopora/core/utils/debouncer.dart';
import 'package:shopora/features/products/domain/entities/category.dart';
import 'package:shopora/features/products/domain/entities/product.dart';
import 'package:shopora/features/products/domain/repositories/product_repository.dart';

class ProductListController extends GetxController {
  ProductListController({required ProductRepository repository})
      : _repository = repository;

  final ProductRepository _repository;

  final ScrollController scrollController = ScrollController();
  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  final Debouncer _searchDebouncer = Debouncer(
    duration: const Duration(milliseconds: AppConstants.searchDebounceMs),
  );

  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> featuredProducts = <Product>[].obs;
  final RxList<Product> latestArrivals = <Product>[].obs;
  final RxList<ProductCategory> categories = <ProductCategory>[
    ProductCategory.all,
  ].obs;

  final Rx<ProductCategory> selectedCategory = ProductCategory.all.obs;
  final RxString searchQuery = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool isLoadingCategories = false.obs;
  final RxBool hasMore = true.obs;
  final RxBool isNoInternet = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString loadMoreError = RxnString();

  int _skip = 0;
  int _requestId = 0;

  bool get isSearching => searchQuery.value.trim().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    loadInitialData();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    searchTextController.dispose();
    searchFocusNode.dispose();
    _searchDebouncer.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      loadMoreProducts();
    }
  }

  Future<void> loadInitialData() async {
    await Future.wait([
      fetchCategories(),
      fetchProducts(reset: true),
    ]);
  }

  Future<void> fetchCategories() async {
    isLoadingCategories.value = true;
    try {
      final fetched = await _repository.getCategories();
      categories.assignAll([ProductCategory.all, ...fetched]);
    } catch (_) {
      if (categories.isEmpty) {
        categories.assignAll([ProductCategory.all]);
      }
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchProducts({bool reset = false}) async {
    if (reset) {
      _skip = 0;
      hasMore.value = true;
      errorMessage.value = null;
      isNoInternet.value = false;
      loadMoreError.value = null;
      isLoading.value = true;
    } else {
      if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
      isLoadingMore.value = true;
      loadMoreError.value = null;
    }

    final currentRequest = ++_requestId;

    try {
      final query = searchQuery.value.trim();
      final category = selectedCategory.value;

      final result = query.isNotEmpty
          ? await _repository.searchProducts(
              query: query,
              limit: AppConstants.pageSize,
              skip: _skip,
            )
          : !category.isAll
              ? await _repository.getProductsByCategory(
                  categorySlug: category.slug,
                  limit: AppConstants.pageSize,
                  skip: _skip,
                )
              : await _repository.getProducts(
                  limit: AppConstants.pageSize,
                  skip: _skip,
                );

      if (currentRequest != _requestId) return;

      if (reset) {
        products.assignAll(result.products);
        if (!isSearching && selectedCategory.value.isAll) {
          _updateHomeShowcases(result.products);
        }
      } else {
        products.addAll(result.products);
      }

      _skip += result.products.length;
      hasMore.value = result.hasMore && result.products.isNotEmpty;
    } on NoInternetException catch (e) {
      if (currentRequest != _requestId) return;
      if (reset) {
        products.clear();
        isNoInternet.value = true;
        errorMessage.value = e.message;
      } else {
        loadMoreError.value = e.message;
      }
    } on AppException catch (e) {
      if (currentRequest != _requestId) return;
      if (reset) {
        products.clear();
        isNoInternet.value = false;
        errorMessage.value = e.message;
      } else {
        loadMoreError.value = e.message;
      }
    } catch (_) {
      if (currentRequest != _requestId) return;
      const fallback = 'Unable to load products. Please try again.';
      if (reset) {
        products.clear();
        isNoInternet.value = false;
        errorMessage.value = fallback;
      } else {
        loadMoreError.value = fallback;
      }
    } finally {
      if (currentRequest == _requestId) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadMoreProducts() => fetchProducts(reset: false);

  Future<void> refreshProducts() async {
    if (categories.length <= 1) {
      await fetchCategories();
    }
    await fetchProducts(reset: true);
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    if (value.trim().isNotEmpty && !selectedCategory.value.isAll) {
      selectedCategory.value = ProductCategory.all;
    }
    _searchDebouncer.run(() {
      fetchProducts(reset: true);
    });
  }

  void clearSearch() {
    _searchDebouncer.cancel();
    searchTextController.clear();
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
      fetchProducts(reset: true);
    }
  }

  void selectCategory(ProductCategory category) {
    if (selectedCategory.value == category && searchQuery.value.isEmpty) return;

    _searchDebouncer.cancel();
    if (searchQuery.value.isNotEmpty) {
      searchTextController.clear();
      searchQuery.value = '';
    }

    selectedCategory.value = category;
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    fetchProducts(reset: true);
  }

  void focusSearch() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    searchFocusNode.requestFocus();
  }

  void _updateHomeShowcases(List<Product> source) {
    if (source.isEmpty) {
      featuredProducts.clear();
      latestArrivals.clear();
      return;
    }

    final random = Random();
    final shuffledForBanner = List<Product>.from(source)..shuffle(random);
    featuredProducts.assignAll(shuffledForBanner.take(4));

    final shuffledForLatest = List<Product>.from(source)..shuffle(random);
    latestArrivals.assignAll(shuffledForLatest.take(6));
  }

  void scrollToCatalog() {
    if (!scrollController.hasClients) return;
    scrollController.animateTo(
      430,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void retry() {
    if (categories.length <= 1) {
      fetchCategories();
    }
    fetchProducts(reset: true);
  }
}
