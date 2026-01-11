import 'package:flutter/material.dart';
import 'package:stackfood_multivendor/common/widgets/cart_widget.dart';

class AnimatedCartFab extends StatefulWidget {
  final bool isSelected;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color iconColor;

  const AnimatedCartFab({
    super.key,
    required this.isSelected,
    required this.onPressed,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  State<AnimatedCartFab> createState() => _AnimatedCartFabState();
}

class _AnimatedCartFabState extends State<AnimatedCartFab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulse effect
            Container(
              width: 70 * _pulseAnimation.value,
              height: 70 * _pulseAnimation.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.backgroundColor.withOpacity(0.3 * (1 - _controller.value)),
              ),
            ),
            // FAB
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Material(
                elevation: 6,
                shape: const CircleBorder(),
                child: FloatingActionButton(
                  heroTag: 'dashboard_cart_button',
                  backgroundColor: widget.backgroundColor,
                  onPressed: widget.onPressed,
                  child: CartWidget(
                    color: widget.iconColor,
                    size: 30,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

