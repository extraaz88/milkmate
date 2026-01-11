import 'package:flutter/material.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';

class GuestLoginWidget extends StatefulWidget {
  final JustTheController loginTooltipController;
  final Function()? onTap;
  const GuestLoginWidget({super.key, required this.loginTooltipController, this.onTap});

  @override
  State<GuestLoginWidget> createState() => _GuestLoginWidgetState();
}

class _GuestLoginWidgetState extends State<GuestLoginWidget> {

  @override
  Widget build(BuildContext context) {
    // Guest functionality removed - return empty container
    return const SizedBox.shrink();
  }
}
