import 'package:get/get.dart';

/// Lightweight record of a completed order for Order & Transaction History.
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

/// Manages shopper profile info, preferences, and in-session order history.
class ProfileController extends GetxController {
  final RxString fullName = 'Alex Morgan'.obs;
  final RxString email = 'alex.morgan@shopora.app'.obs;
  final RxString shippingAddress = '221B Market Street, San Francisco, CA'.obs;
  final RxBool notificationsEnabled = true.obs;
  final RxBool isLoggedIn = true.obs;

  final RxList<OrderRecord> orderHistory = <OrderRecord>[].obs;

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
    fullName.value = 'Alex Morgan';
    email.value = 'alex.morgan@shopora.app';
  }
}
