import 'package:flutter/material.dart';

class BottomNavItem extends StatefulWidget {
  final IconData iconData;
  final Function? onTap;
  final bool isSelected;
  final String? label;
  
  const BottomNavItem({
    super.key, 
    required this.iconData, 
    this.onTap, 
    this.isSelected = false,
    this.label,
  });

  @override
  State<BottomNavItem> createState() => _BottomNavItemState();
}

class _BottomNavItemState extends State<BottomNavItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _iconScaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    _iconScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isSelected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(BottomNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: widget.onTap as void Function()?,
        splashColor: Theme.of(context).primaryColor.withOpacity(0.2),
        highlightColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Animated background circle
                      if (widget.isSelected)
                        Container(
                          width: 34 * _scaleAnimation.value,
                          height: 34 * _scaleAnimation.value,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                        ),
                      // Animated icon
                      Transform.scale(
                        scale: widget.isSelected ? _iconScaleAnimation.value : 1.0,
                        child: Icon(
                          widget.iconData,
                          color: widget.isSelected 
                            ? Theme.of(context).primaryColor 
                            : Colors.grey,
                          size: 20,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 2),
              // Animated label
              if (widget.label != null)
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: widget.isSelected ? 9 : 8.5,
                      fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: widget.isSelected 
                        ? Theme.of(context).primaryColor 
                        : Colors.grey,
                      height: 1.0,
                    ),
                    child: Text(
                      widget.label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
