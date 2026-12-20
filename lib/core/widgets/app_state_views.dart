import 'package:flutter/material.dart';

/// Reusable state views for loading, empty, error (with retry), and no-internet.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor,
  });

  factory AppStateView.empty({
    Key? key,
    String title = 'No products found',
    String message = 'Try adjusting your search or selecting another category.',
    String? actionLabel,
    VoidCallback? onAction,
    IconData icon = Icons.search_off_rounded,
  }) {
    return AppStateView(
      key: key,
      icon: icon,
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  factory AppStateView.error({
    Key? key,
    String title = 'Something went wrong',
    required String message,
    required VoidCallback onRetry,
  }) {
    return AppStateView(
      key: key,
      icon: Icons.error_outline_rounded,
      title: title,
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
      iconColor: Colors.redAccent,
    );
  }

  factory AppStateView.noInternet({
    Key? key,
    String title = 'No internet connection',
    String message =
        'Check your Wi-Fi or mobile data connection and try again.',
    required VoidCallback onRetry,
  }) {
    return AppStateView(
      key: key,
      icon: Icons.wifi_off_rounded,
      title: title,
      message: message,
      actionLabel: 'Retry',
      onAction: onRetry,
      iconColor: Colors.orange,
    );
  }

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIconColor = iconColor ?? theme.colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: effectiveIconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 38,
                color: effectiveIconColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
