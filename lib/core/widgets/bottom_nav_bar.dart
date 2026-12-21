import 'package:flutter/material.dart';

import 'animated_tap_scale.dart';


class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.cartCount,
    required this.onTabSelected,
    required this.onSearchTap,
  });

  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onSearchTap;

  static const LinearGradient _accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF3D68), Color(0xFFFF884B)],
  );

  static const Color _activeLabelColor = Color(0xFFFF555B);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final barSurface = theme.cardTheme.color ?? theme.colorScheme.surface;
    final inactiveColor = theme.colorScheme.onSurfaceVariant;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        bottomInset > 0 ? bottomInset : 10,
      ),
      child: SizedBox(
        height: 92,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Organic curved wave bar background
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 78,
              child: CustomPaint(
                painter: _CurvedWaveNavPainter(
                  color: barSurface,
                  shadowColor: isDark
                      ? Colors.black.withValues(alpha: 0.45)
                      : const Color(0xFF0F172A).withValues(alpha: 0.12),
                  borderColor: isDark
                      ? theme.dividerColor.withValues(alpha: 0.65)
                      : Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),

            // 4 navigation tabs (2 left, 2 right)
            Positioned(
              left: 8,
              right: 8,
              bottom: 10,
              height: 54,
              child: Row(
                children: [
                  Expanded(
                    child: _NavTabItem(
                      label: 'Home',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      isActive: currentIndex == 0,
                      inactiveColor: inactiveColor,
                      onTap: () => onTabSelected(0),
                    ),
                  ),
                  Expanded(
                    child: _NavTabItem(
                      label: 'Cart',
                      icon: Icons.shopping_bag_outlined,
                      activeIcon: Icons.shopping_bag_rounded,
                      isActive: currentIndex == 1,
                      inactiveColor: inactiveColor,
                      badgeCount: cartCount,
                      onTap: () => onTabSelected(1),
                    ),
                  ),
                  const SizedBox(width: 78),
                  Expanded(
                    child: _NavTabItem(
                      label: 'Checkout',
                      icon: Icons.receipt_long_outlined,
                      activeIcon: Icons.receipt_long_rounded,
                      isActive: currentIndex == 2,
                      inactiveColor: inactiveColor,
                      onTap: () => onTabSelected(2),
                    ),
                  ),
                  Expanded(
                    child: _NavTabItem(
                      label: 'Profile',
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      isActive: currentIndex == 3,
                      inactiveColor: inactiveColor,
                      onTap: () => onTabSelected(3),
                    ),
                  ),
                ],
              ),
            ),

            // Elevated central circular gradient Search button
            Positioned(
              top: 2,
              child: AnimatedTapScale(
                pressedScale: 0.92,
                child: Container(
                  width: 64,
                  height: 64,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: barSurface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: isDark
                            ? Colors.black.withValues(alpha: 0.45)
                            : const Color(0xFF0F172A).withValues(alpha: 0.13),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onSearchTap,
                      customBorder: const CircleBorder(),
                      child: Ink(
                        decoration: const BoxDecoration(
                          gradient: _accentGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.search_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.inactiveColor,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final Color inactiveColor;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = isActive
        ? ShaderMask(
            shaderCallback: (bounds) =>
                BottomNavBar._accentGradient.createShader(bounds),
            blendMode: BlendMode.srcIn,
            child: Icon(activeIcon, size: 24, color: Colors.white),
          )
        : Icon(icon, size: 23, color: inactiveColor);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              iconWidget,
              Positioned(
                right: -8,
                top: -5,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutBack,
                    ),
                    child: child,
                  ),
                  child: badgeCount > 0
                      ? Container(
                          key: ValueKey<int>(badgeCount),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.5,
                            vertical: 1,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          decoration: BoxDecoration(
                            color: BottomNavBar._activeLabelColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badgeCount > 99 ? '99+' : '$badgeCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey<int>(0)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? BottomNavBar._activeLabelColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvedWaveNavPainter extends CustomPainter {
  const _CurvedWaveNavPainter({
    required this.color,
    required this.shadowColor,
    required this.borderColor,
  });

  final Color color;
  final Color shadowColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    const cornerRadius = 24.0;
    const sideTopY = 20.0;
    const peakY = 4.0;
    const cradleDepth = 46.0;

    final path = Path()
      ..moveTo(0, sideTopY + cornerRadius)
      // Left upper shoulder curve
      ..quadraticBezierTo(0, sideTopY, cornerRadius, sideTopY - 4)
      // Rise gently toward left wave crest
      ..cubicTo(w * 0.18, sideTopY - 10, w * 0.24, peakY, w * 0.32, peakY)
      // Smooth glide down into the center button cradle
      ..cubicTo(
        w * 0.40,
        peakY,
        centerX - 42,
        cradleDepth,
        centerX,
        cradleDepth,
      )
      // Symmetrical glide up to the right wave crest
      ..cubicTo(centerX + 42, cradleDepth, w * 0.60, peakY, w * 0.68, peakY)
      // Slope smoothly toward right shoulder
      ..cubicTo(
        w * 0.76,
        peakY,
        w * 0.82,
        sideTopY - 10,
        w - cornerRadius,
        sideTopY - 4,
      )
      // Right upper shoulder curve
      ..quadraticBezierTo(w, sideTopY, w, sideTopY + cornerRadius)
      // Right edge and rounded bottom-right corner
      ..lineTo(w, h - cornerRadius)
      ..quadraticBezierTo(w, h, w - cornerRadius, h)
      // Bottom edge and rounded bottom-left corner
      ..lineTo(cornerRadius, h)
      ..quadraticBezierTo(0, h, 0, h - cornerRadius)
      ..close();

    // Soft floating drop shadow
    canvas.drawShadow(path, shadowColor, 14, true);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedWaveNavPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.borderColor != borderColor;
  }
}
