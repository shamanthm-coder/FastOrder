import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import 'app_mesh_background.dart';

/// Centered spinner with optional label (brand colors).
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.message,
    this.size = 36,
    this.onDarkBackground = false,
  });

  final String? message;
  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: onDarkBackground ? AppColors.brandOrange : colors.primary,
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: onDarkBackground
                    ? Colors.white
                    : colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Full-screen loading state with mesh background.
class AppLoadingScreen extends StatelessWidget {
  const AppLoadingScreen({
    super.key,
    this.message = 'Loading…',
    this.showMesh = true,
  });

  final String message;
  final bool showMesh;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (showMesh) const AppMeshBackground(),
        Center(
          child: AppLoader(message: message, onDarkBackground: showMesh),
        ),
      ],
    );
  }
}

/// Shows [child] or a full-area loader while [loading] is true.
class AppAsyncBody extends StatelessWidget {
  const AppAsyncBody({
    super.key,
    required this.loading,
    required this.child,
    this.message = 'Loading…',
    this.showMesh = false,
  });

  final bool loading;
  final Widget child;
  final String message;
  final bool showMesh;

  @override
  Widget build(BuildContext context) {
    if (!loading) return child;
    if (showMesh) {
      return AppLoadingScreen(message: message);
    }
    return Center(child: AppLoader(message: message));
  }
}

/// Semi-transparent overlay for loading on top of existing UI.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({
    super.key,
    required this.visible,
    this.message = 'Loading…',
  });

  final bool visible;
  final String message;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.brandBlack.withValues(alpha: 0.72),
        child: AppLoader(message: message, onDarkBackground: true),
      ),
    );
  }
}
