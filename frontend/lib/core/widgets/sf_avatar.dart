import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/theme/app_colors.dart';

/// Circular avatar with optional availability indicator and verified badge.
class SfAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final bool showBorder;
  final Color borderColor;
  final bool showAvailability;
  final bool isAvailable;
  final bool showVerified;
  final bool showPulse;

  const SfAvatar({
    super.key,
    this.imageUrl,
    this.size = 64,
    this.showBorder = false,
    this.borderColor = AppColors.white,
    this.showAvailability = false,
    this.isAvailable = true,
    this.showVerified = false,
    this.showPulse = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + (showBorder ? 6 : 0),
      height: size + (showBorder ? 6 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Avatar
          Container(
            width: size + (showBorder ? 6 : 0),
            height: size + (showBorder ? 6 : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: showBorder
                  ? Border.all(color: borderColor, width: 3)
                  : null,
            ),
            child: ClipOval(
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: AppColors.offWhite,
                        child: Icon(
                          Icons.person,
                          size: size * 0.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: AppColors.offWhite,
                        child: Icon(
                          Icons.person,
                          size: size * 0.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : Container(
                      color: AppColors.offWhite,
                      child: Icon(
                        Icons.person,
                        size: size * 0.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
          ),

          // Availability indicator
          if (showAvailability)
            Positioned(
              bottom: showBorder ? 2 : 0,
              right: showBorder ? 2 : 0,
              child: _AvailabilityDot(
                isAvailable: isAvailable,
                showPulse: showPulse && isAvailable,
                size: size * 0.22,
              ),
            ),

          // Verified badge
          if (showVerified)
            Positioned(
              top: showBorder ? 0 : -2,
              right: showBorder ? 0 : -2,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: const BoxDecoration(
                  color: AppColors.emerald,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  color: AppColors.white,
                  size: size * 0.18,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvailabilityDot extends StatefulWidget {
  final bool isAvailable;
  final bool showPulse;
  final double size;

  const _AvailabilityDot({
    required this.isAvailable,
    required this.showPulse,
    required this.size,
  });

  @override
  State<_AvailabilityDot> createState() => _AvailabilityDotState();
}

class _AvailabilityDotState extends State<_AvailabilityDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _animation = Tween<double>(begin: 1.0, end: 1.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    if (widget.showPulse) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isAvailable ? AppColors.emerald : AppColors.disabled;
    final dotSize = widget.size.clamp(12.0, 20.0);

    return SizedBox(
      width: dotSize * 2,
      height: dotSize * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.showPulse)
            AnimatedBuilder(
              animation: _animation,
              builder: (_, __) => Container(
                width: dotSize * _animation.value,
                height: dotSize * _animation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(
                      alpha: 0.3 * (1 - (_animation.value - 1) / 0.8)),
                ),
              ),
            ),
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: AppColors.white, width: 2),
            ),
          ),
        ],
      ),
    );
  }
}
