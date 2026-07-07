import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';

/// Displays a Lottie animation for a procedure step, with play/pause/reset
/// controls. Falls back to a simple icon if the asset is missing or fails
/// to load, so the app never crashes on a missing/placeholder animation.
class ProcedureAnimationWidget extends StatefulWidget {
  final String animationAsset;
  final IconData fallbackIcon;

  const ProcedureAnimationWidget({
    super.key,
    required this.animationAsset,
    this.fallbackIcon = Icons.medical_services_rounded,
  });

  @override
  State<ProcedureAnimationWidget> createState() => _ProcedureAnimationWidgetState();
}

class _ProcedureAnimationWidgetState extends State<ProcedureAnimationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _assetFailed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(covariant ProcedureAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationAsset != widget.animationAsset) {
      _assetFailed = false;
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_controller.isAnimating) {
      _controller.stop();
    } else {
      _controller.forward();
    }
    setState(() {});
  }

  void _reset() {
    _controller.reset();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black.withOpacity(0.05)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _assetFailed
                ? _buildFallback()
                : Lottie.asset(
                    widget.animationAsset,
                    controller: _controller,
                    onLoaded: (composition) {
                      _controller.duration = composition.duration;
                    },
                    errorBuilder: (context, error, stackTrace) {
                      // Defer state change to avoid build-phase setState.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _assetFailed = true);
                      });
                      return _buildFallback();
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (!_assetFailed)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: _togglePlayPause,
                icon: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow),
              ),
              const SizedBox(width: 16),
              IconButton.filledTonal(
                onPressed: _reset,
                icon: const Icon(Icons.replay),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildFallback() {
    return Container(
      color: AppTheme.surfaceLight,
      alignment: Alignment.center,
      child: Icon(widget.fallbackIcon, size: 72, color: AppTheme.primaryBlue),
    );
  }
}
