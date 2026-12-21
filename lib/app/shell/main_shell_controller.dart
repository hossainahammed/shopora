import 'package:get/get.dart';

class MainShellController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void selectTab(int index) {
    if (index < 0 || index > 3) return;
    currentIndex.value = index;
  }
}
