import 'package:get/get.dart';

import 'package:shopora/core/network/api_client.dart';
import 'package:shopora/core/storage/local_storage_service.dart';
import 'package:shopora/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:shopora/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:shopora/features/cart/domain/repositories/cart_repository.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:shopora/features/products/data/datasources/product_remote_datasource.dart';
import 'package:shopora/features/products/data/repositories/product_repository_impl.dart';
import 'package:shopora/features/products/domain/repositories/product_repository.dart';
import 'package:shopora/features/products/presentation/controllers/product_list_controller.dart';
import 'package:shopora/features/profile/presentation/controllers/profile_controller.dart';
import 'package:shopora/app/shell/main_shell_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.isRegistered<LocalStorageService>()
        ? Get.find<LocalStorageService>()
        : null;

    if (!Get.isRegistered<ApiClient>()) {
      Get.put<ApiClient>(ApiClient(), permanent: true);
    }

    if (!Get.isRegistered<ProductRemoteDataSource>()) {
      Get.put<ProductRemoteDataSource>(
        ProductRemoteDataSourceImpl(apiClient: Get.find<ApiClient>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ProductRepository>()) {
      Get.put<ProductRepository>(
        ProductRepositoryImpl(
          remoteDataSource: Get.find<ProductRemoteDataSource>(),
        ),
        permanent: true,
      );
    }

    if (!Get.isRegistered<CartLocalDataSource>()) {
      Get.put<CartLocalDataSource>(
        CartLocalDataSourceImpl(storage: storage),
        permanent: true,
      );
    }
    if (!Get.isRegistered<CartRepository>()) {
      Get.put<CartRepository>(
        CartRepositoryImpl(localDataSource: Get.find<CartLocalDataSource>()),
        permanent: true,
      );
    }

    if (!Get.isRegistered<MainShellController>()) {
      Get.put<MainShellController>(MainShellController(), permanent: true);
    }
    if (!Get.isRegistered<ProfileController>()) {
      Get.put<ProfileController>(ProfileController(), permanent: true);
    }
    if (!Get.isRegistered<FavoritesController>()) {
      Get.put<FavoritesController>(
        FavoritesController(storage: storage),
        permanent: true,
      );
    }
    if (!Get.isRegistered<CartController>()) {
      Get.put<CartController>(
        CartController(repository: Get.find<CartRepository>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ProductListController>()) {
      Get.put<ProductListController>(
        ProductListController(repository: Get.find<ProductRepository>()),
        permanent: true,
      );
    }
  }
}
