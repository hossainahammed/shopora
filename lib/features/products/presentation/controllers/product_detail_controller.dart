import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';

/// GetX controller for [ProductDetailScreen].
/// Displays the passed product immediately and fetches fresh details via [ProductRepository.getProductById].
class ProductDetailController extends GetxController {
  ProductDetailController({
    required ProductRepository repository,
    Product? initialProduct,
    int? productId,
  })  : _repository = repository,
        _productId = productId ?? initialProduct?.id {
    if (initialProduct != null) {
      product.value = initialProduct;
    }
  }

  final ProductRepository _repository;
  final int? _productId;

  final PageController pageController = PageController();

  final Rxn<Product> product = Rxn<Product>();
  final RxInt currentImageIndex = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isNoInternet = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    if (_productId != null) {
      fetchProductDetails();
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void onPageChanged(int index) {
    currentImageIndex.value = index;
  }

  Future<void> fetchProductDetails() async {
    final id = _productId;
    if (id == null) return;

    final hasExistingData = product.value != null;
    if (hasExistingData) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;
    isNoInternet.value = false;

    try {
      final fetched = await _repository.getProductById(id);
      product.value = fetched;
      if (currentImageIndex.value >= fetched.galleryImages.length) {
        currentImageIndex.value = 0;
      }
    } on NoInternetException catch (e) {
      if (!hasExistingData) {
        isNoInternet.value = true;
        errorMessage.value = e.message;
      }
    } on AppException catch (e) {
      if (!hasExistingData) {
        errorMessage.value = e.message;
      }
    } catch (_) {
      if (!hasExistingData) {
        errorMessage.value = 'Unable to load product details.';
      }
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }
}
