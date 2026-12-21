import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopora/app.dart';

import 'package:shopora/app/theme/theme_controller.dart';
import 'package:shopora/core/storage/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await LocalStorageService.init();
  Get.put<LocalStorageService>(storage, permanent: true);
  Get.put<ThemeController>(ThemeController(storage: storage), permanent: true);

  runApp(const ShoporaApp());
}
