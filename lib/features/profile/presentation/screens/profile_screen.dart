import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/theme/app_colors.dart';
import 'package:shopora/app/theme/theme_controller.dart';
import 'package:shopora/core/utils/app_notifier.dart';
import 'package:shopora/core/utils/currency_formatter.dart';
import 'package:shopora/core/widgets/app_cached_image.dart';
import 'package:shopora/features/cart/presentation/controllers/cart_controller.dart';
import 'package:shopora/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:shopora/features/profile/presentation/controllers/profile_controller.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({
    super.key,
    this.isEmbeddedInShell = false,
  });

  final bool isEmbeddedInShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartController = Get.find<CartController>();
    final favoritesController = Get.find<FavoritesController>();
    final themeController = Get.find<ThemeController>();
    final bottomClearance = isEmbeddedInShell ? 116.0 : 24.0;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isEmbeddedInShell,
        title: const Text('Profile'),
      ),
      body: Obx(() {
        final favCount = favoritesController.favorites.length;

        return ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, bottomClearance),
          children: [
            _ProfileHeaderCard(
              fullName: controller.fullName.value,
              email: controller.email.value,
              avatarUrl: controller.avatarUrl.value,
              initials: controller.initials,
              isLoggedIn: controller.isLoggedIn.value,
              cartCount: cartController.totalItemCount,
              favCount: favCount,
              orderCount: controller.orderHistory.length,
              onEditTap: () => _showEditProfileSheet(context),
              onSignInTap: controller.signInDemo,
            ),
            const SizedBox(height: 20),
            const _SectionLabel(title: 'Account'),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _ProfileMenuTile(
                    icon: Icons.manage_accounts_outlined,
                    title: 'Profile Settings',
                    subtitle: 'Update name, email & delivery details',
                    onTap: () => _showEditProfileSheet(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ProfileMenuTile(
                    icon: Icons.favorite_outline_rounded,
                    iconColor: AppColors.accent,
                    title: 'Saved Favourites',
                    subtitle: favCount == 0
                        ? 'No favourite items saved yet'
                        : '$favCount saved ${favCount == 1 ? 'item' : 'items'}',
                    onTap: () => _showFavoritesSheet(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ProfileMenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order & Transaction History',
                    subtitle: controller.orderHistory.isEmpty
                        ? 'No orders placed yet'
                        : '${controller.orderHistory.length} completed ${controller.orderHistory.length == 1 ? 'order' : 'orders'}',
                    onTap: () => _showOrderHistorySheet(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ProfileMenuTile(
                    icon: Icons.location_on_outlined,
                    title: 'Shipping Address',
                    subtitle: controller.shippingAddress.value,
                    onTap: () => _showEditProfileSheet(context),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ProfileMenuTile(
                    icon: Icons.credit_card_outlined,
                    title: 'Payment Methods',
                    subtitle: 'Cash on Delivery • Flat \$5.00 shipping',
                    onTap: () => _showPaymentInfoDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _SectionLabel(title: 'Preferences'),
            const SizedBox(height: 8),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: _MenuIconBox(
                      icon: themeController.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text(
                      'Dark Mode',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    subtitle: Text(
                      themeController.isDarkMode
                          ? 'Dark theme enabled (saved automatically)'
                          : 'Light theme enabled (saved automatically)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: themeController.isDarkMode,
                    onChanged: themeController.setDarkMode,
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    secondary: _MenuIconBox(
                      icon: Icons.notifications_none_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: const Text(
                      'Order Notifications',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    subtitle: Text(
                      'Updates on orders and exclusive deals',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: controller.notificationsEnabled.value,
                    onChanged: controller.toggleNotifications,
                  ),
                  const Divider(height: 1, indent: 56),
                  _ProfileMenuTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'FAQs and Shopora app info',
                    onTap: () => _showSupportDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              clipBehavior: Clip.antiAlias,
              child: _ProfileMenuTile(
                icon: controller.isLoggedIn.value
                    ? Icons.logout_rounded
                    : Icons.login_rounded,
                iconColor: controller.isLoggedIn.value
                    ? AppColors.error
                    : AppColors.success,
                titleColor: controller.isLoggedIn.value
                    ? AppColors.error
                    : AppColors.success,
                title: controller.isLoggedIn.value ? 'Logout' : 'Sign In',
                subtitle: controller.isLoggedIn.value
                    ? 'Sign out of your Shopora account'
                    : 'Sign back in as Alex Morgan',
                showChevron: false,
                onTap: () {
                  if (controller.isLoggedIn.value) {
                    _showLogoutConfirmation(context);
                  } else {
                    controller.signInDemo();
                    AppNotifier.showTopSnackBar(
                      message: 'Signed in as Alex Morgan',
                      icon: Icons.login_rounded,
                    );
                  }
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  void _showFavoritesSheet(BuildContext context) {
    final theme = Theme.of(context);
    final favoritesController = Get.find<FavoritesController>();

    AppNotifier.showTopSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Obx(() {
            final saved = favoritesController.favorites;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Saved Favourites',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (saved.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 44,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No favourites yet',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the heart icon on any product or cart item to save it here.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: saved.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final product = saved[index];
                        return Card(
                          child: ListTile(
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              Get.toNamed(
                                AppRoutes.productDetail,
                                arguments: product,
                              );
                            },
                            leading: AppCachedImage(
                              imageUrl: product.thumbnail,
                              width: 48,
                              height: 48,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            title: Text(
                              product.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              CurrencyFormatter.format(product.discountedPrice),
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Remove favourite',
                              onPressed: () => favoritesController
                                  .removeFavorite(product.id),
                              icon: const Icon(
                                Icons.favorite_rounded,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          }),
        );
      },
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    final nameController =
        TextEditingController(text: controller.fullName.value);
    final emailController = TextEditingController(text: controller.email.value);
    final addressController =
        TextEditingController(text: controller.shippingAddress.value);

    AppNotifier.showTopSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 14,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profile Settings',
                      style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _LabeledInputField(
                  label: 'Full Name',
                  controller: nameController,
                  hintText: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),
                _LabeledInputField(
                  label: 'Email Address',
                  controller: emailController,
                  hintText: 'Enter your email address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                _LabeledInputField(
                  label: 'Shipping Address',
                  controller: addressController,
                  hintText: 'Enter your shipping address',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateProfile(
                        name: nameController.text,
                        emailAddress: emailController.text,
                        address: addressController.text,
                      );
                      Navigator.of(sheetContext).pop();
                      AppNotifier.showTopSnackBar(
                        message: 'Profile updated successfully',
                      );
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
      addressController.dispose();
    });
  }

  void _showOrderHistorySheet(BuildContext context) {
    final theme = Theme.of(context);

    AppNotifier.showTopSheet<void>(
      context: context,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order & Transaction History',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (controller.orderHistory.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 44,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No orders yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Completed orders from Checkout will appear here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: controller.orderHistory.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final order = controller.orderHistory[index];
                      final dateStr =
                          '${order.placedAt.year}-${order.placedAt.month.toString().padLeft(2, '0')}-${order.placedAt.day.toString().padLeft(2, '0')}';

                      return Card(
                        child: ListTile(
                          leading: _MenuIconBox(
                            icon: Icons.check_circle_outline_rounded,
                            color: AppColors.success,
                          ),
                          title: Text(
                            order.orderId,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} • $dateStr',
                          ),
                          trailing: Text(
                            CurrencyFormatter.format(order.totalAmount),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _showPaymentInfoDialog(BuildContext context) {
    AppNotifier.showTopDialog<void>(
      context: context,
      title: 'Payment Methods',
      content: const Text(
        'Shopora currently supports Cash on Delivery with a flat \$5.00 delivery charge per order.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  void _showSupportDialog(BuildContext context) {
    AppNotifier.showTopDialog<void>(
      context: context,
      title: 'Shopora Support',
      content: const Text(
        'Shopora Mini Shop v1.0.0\nNeed help with an order? Reach us at support@shopora.app.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    AppNotifier.showTopDialog<void>(
      context: context,
      title: 'Logout',
      content: const Text('Are you sure you want to log out of Shopora?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () {
            controller.logout();
            Navigator.of(context).pop();
            AppNotifier.showTopSnackBar(
              message: 'You have been logged out.',
              icon: Icons.logout_rounded,
              iconColor: AppColors.error,
            );
          },
          child: const Text('Logout'),
        ),
      ],
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.fullName,
    required this.email,
    required this.avatarUrl,
    required this.initials,
    required this.isLoggedIn,
    required this.cartCount,
    required this.favCount,
    required this.orderCount,
    required this.onEditTap,
    required this.onSignInTap,
  });

  final String fullName;
  final String email;
  final String avatarUrl;
  final String initials;
  final bool isLoggedIn;
  final int cartCount;
  final int favCount;
  final int orderCount;
  final VoidCallback onEditTap;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: theme.brightness == Brightness.dark
                        ? const LinearGradient(
                            colors: [Color(0xFFF5F5F7), Color(0xFF52525B)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : const LinearGradient(
                            colors: [Color(0xFF3E2C22), Color(0xFFC48B5C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                  ),
                  child: CircleAvatar(
                    backgroundColor: theme.cardTheme.color,
                    child: Icon(
                      Icons.person_rounded,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: isLoggedIn ? 'Edit profile' : 'Sign in',
                  onPressed: isLoggedIn ? onEditTap : onSignInTap,
                  icon: Icon(
                    isLoggedIn ? Icons.edit_outlined : Icons.login_rounded,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: _ProfileStat(
                    label: 'In Cart',
                    value: '$cartCount',
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: theme.dividerColor,
                ),
                Expanded(
                  child: _ProfileStat(
                    label: 'Favourites',
                    value: '$favCount',
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: theme.dividerColor,
                ),
                Expanded(
                  child: _ProfileStat(
                    label: 'Orders',
                    value: '$orderCount',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedIconColor = iconColor ?? theme.colorScheme.primary;

    return ListTile(
      onTap: onTap,
      leading: _MenuIconBox(icon: icon, color: resolvedIconColor),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: titleColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: showChevron
          ? Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
    );
  }
}

class _LabeledInputField extends StatelessWidget {
  const _LabeledInputField({
    required this.label,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(icon),
          ),
        ),
      ],
    );
  }
}

class _MenuIconBox extends StatelessWidget {
  const _MenuIconBox({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
