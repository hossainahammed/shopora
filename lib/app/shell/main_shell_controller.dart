import 'package:get/get.dart';

/// Controls active tab index for the floating curved bottom navigation shell.
class MainShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void selectTab(int index) {
    if (index < 0 || index > 3) return;
    currentIndex.value = index;
  }
}
