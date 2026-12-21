import 'package:get/get.dart';

class OrderRecord {
  const OrderRecord({
    required this.orderId,
    required this.placedAt,
    required this.itemCount,
    required this.totalAmount,
  });

  final String orderId;
  final DateTime placedAt;
  final int itemCount;
  final double totalAmount;
}

class ProfileController extends GetxController {
  final RxString fullName = 'Hossain'.obs;
  final RxString email = 'hossainahammed627@gmail.com'.obs;
  final RxString shippingAddress = '221B Market Street, San Francisco, CA'.obs;
  final RxString avatarUrl = 'https://dummyjson.com/icon/emilys/128'.obs;
  final RxString tagline = 'Always in style'.obs;
  final RxBool notificationsEnabled = true.obs;
  final RxBool isLoggedIn = true.obs;

  final RxList<OrderRecord> orderHistory = <OrderRecord>[].obs;

  String get firstName {
    final trimmed = fullName.value.trim();
    if (trimmed.isEmpty) return 'Shopper';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = fullName.value
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void updateProfile({
    required String name,
    required String emailAddress,
    required String address,
  }) {
    if (name.trim().isNotEmpty) fullName.value = name.trim();
    if (emailAddress.trim().isNotEmpty) email.value = emailAddress.trim();
    if (address.trim().isNotEmpty) shippingAddress.value = address.trim();
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void recordOrder({
    required int itemCount,
    required double totalAmount,
  }) {
    final sequence = (1001 + orderHistory.length).toString();
    orderHistory.insert(
      0,
      OrderRecord(
        orderId: 'SHP-$sequence',
        placedAt: DateTime.now(),
        itemCount: itemCount,
        totalAmount: totalAmount,
      ),
    );
  }

  void logout() {
    isLoggedIn.value = false;
    fullName.value = 'Guest Shopper';
    email.value = 'Sign in to sync your orders';
  }

  void signInDemo() {
    isLoggedIn.value = true;
    fullName.value = 'Hossain';
    email.value = 'hossainahammed627@gmail.com';
  }
}
