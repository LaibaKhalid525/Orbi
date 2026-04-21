import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/avatar_options.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Animated avatar widget
//
// Floating + breathing + head-tilt + glow + lip-sync mouth overlay.
// No eyelid overlays — portrait photo is displayed clean.
// ─────────────────────────────────────────────────────────────────────────────

// Mouth landmark fractions (measured from actual avatar.jpg)
const _mCx = 0.500, _mCy = 0.615, _mRx = 0.105, _mRy = 0.028;

class AnimatedAvatarWidget extends StatefulWidget {
  final double size;
  final double mouthOpenValue;
  final bool isSpeaking;

  const AnimatedAvatarWidget({
    super.key,
    this.size = AppConstants.avatarSize,
    this.mouthOpenValue = 0.0,
    this.isSpeaking = false,
  });

  @override
  State<AnimatedAvatarWidget> createState() => _AnimatedAvatarWidgetState();
}

class _AnimatedAvatarWidgetState extends State<AnimatedAvatarWidget>
    with TickerProviderStateMixin {

  late final AnimationController _floatCtrl;
  late final AnimationController _breathCtrl;
  late final AnimationController _headCtrl;
  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 3800))..repeat();
    _breathCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 4200))..repeat();
    _headCtrl   = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 7000))..repeat();
    _glowCtrl   = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 700))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _breathCtrl.dispose();
    _headCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_floatCtrl, _breathCtrl, _headCtrl, _glowCtrl]),
      builder: (_, __) {
        final s = widget.size;

        final floatY    = math.sin(_floatCtrl.value  * 2 * math.pi) * 7.0;
        final breathSc  = 1.0 + math.sin(_breathCtrl.value * 2 * math.pi) * 0.010;
        final headAngle = math.sin(_headCtrl.value   * 2 * math.pi) * 0.020;

        final glowBase = widget.isSpeaking ? 18.0 : 8.0;
        final glowMax  = widget.isSpeaking ? 34.0 : 16.0;
        final glowR    = glowBase + _glowCtrl.value * (glowMax - glowBase);
        final glowOp   = widget.isSpeaking ? 0.60 : 0.28;

        return Transform.translate(
          offset: Offset(0, floatY),
          child: Transform.rotate(
            angle: headAngle,
            child: Transform.scale(
              scale: breathSc,
              child: Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(glowOp),
                      blurRadius: glowR, spreadRadius: glowR / 5,
                    ),
                    BoxShadow(
                      color: const Color(0xFF00D9FF).withOpacity(glowOp * 0.6),
                      blurRadius: glowR * 1.5, spreadRadius: 0,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: SizedBox(
                    width: s,
                    height: s,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Portrait
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/avatar.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),

                        // Mouth lip-sync overlay
                        if (widget.mouthOpenValue > 0.02)
                          _mouthOverlay(s, widget.mouthOpenValue),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _mouthOverlay(double s, double openVal) {
    final cx = _mCx * s;
    final cy = _mCy * s;
    final rx = _mRx * s;
    final ry = _mRy * s;
    final h  = ry * 6.0 * openVal;

    return Positioned(
      left:   cx - rx,
      top:    cy - h * 0.38,
      width:  rx * 2,
      height: h,
      child: ClipOval(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Color(0xFF2A0505),
                Color(0xFF6B1515),
                Color(0xFFAA3030),
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AvatarWidget — backward-compatible wrapper
// ─────────────────────────────────────────────────────────────────────────────
class AvatarWidget extends StatelessWidget {
  final double size;
  final String? avatarId;

  const AvatarWidget({
    super.key,
    this.size = AppConstants.avatarSize,
    this.avatarId,
  });

  @override
  Widget build(BuildContext context) {
    if (avatarId != null && avatarId!.startsWith('av_')) {
      final option = kAvatarOptions.firstWhere(
        (o) => o.id == avatarId,
        orElse: () => kAvatarOptions.first,
      );
      return _AvatarIconWidget(option: option, size: size);
    }
    return AnimatedAvatarWidget(size: size);
  }
}

class _AvatarIconWidget extends StatelessWidget {
  final AvatarOption option;
  final double size;
  const _AvatarIconWidget({required this.option, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: option.colors,
        ),
        boxShadow: [
          BoxShadow(
            color: option.colors[0].withOpacity(0.45),
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(option.icon, color: Colors.white, size: size * 0.48),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AvatarImageWidget — backward-compatible
// ─────────────────────────────────────────────────────────────────────────────
class AvatarImageWidget extends StatelessWidget {
  final String? imageUrl;
  final String? imagePath;
  final double size;
  final IconData fallbackIcon;

  const AvatarImageWidget({
    super.key,
    this.imageUrl,
    this.imagePath,
    this.size = 100,
    this.fallbackIcon = Icons.person,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 10, spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(child: _buildImage(context)),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(imageUrl!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(context));
    } else if (imagePath != null && imagePath!.isNotEmpty) {
      return Image.asset(imagePath!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(context));
    }
    return _fallback(context);
  }

  Widget _fallback(BuildContext context) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [
        Theme.of(context).primaryColor,
        Theme.of(context).primaryColor.withOpacity(0.7),
      ]),
    ),
    child: Center(child: Icon(fallbackIcon, size: size * 0.5, color: Colors.white)),
  );
}
