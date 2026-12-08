import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/food_item.dart';

/// Dims the food image and shows availability status for customer menu cards.
class FoodAvailabilityOverlay extends StatefulWidget {
  const FoodAvailabilityOverlay({
    super.key,
    required this.item,
    this.compact = false,
  });

  final FoodItem item;
  final bool compact;

  @override
  State<FoodAvailabilityOverlay> createState() => _FoodAvailabilityOverlayState();
}

class _FoodAvailabilityOverlayState extends State<FoodAvailabilityOverlay> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimerIfNeeded();
  }

  @override
  void didUpdateWidget(covariant FoodAvailabilityOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.availableAt != widget.item.availableAt ||
        oldWidget.item.isAvailable != widget.item.isAvailable) {
      _timer?.cancel();
      _startTimerIfNeeded();
    }
  }

  void _startTimerIfNeeded() {
    _timer?.cancel();
    if (!widget.item.isScheduled) return;

    final remaining = widget.item.timeUntilAvailable;
    if (remaining == null) return;

    if (widget.item.shouldShowAvailabilityCountdown) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (!widget.item.isScheduled) {
          _timer?.cancel();
        }
        setState(() {});
      });
      return;
    }

    final untilCountdown =
        remaining - FoodItem.availabilityCountdownThreshold;
    _timer = Timer(
      untilCountdown + const Duration(seconds: 1),
      () {
        if (!mounted) return;
        setState(() {});
        _startTimerIfNeeded();
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    if (item.isOrderableNow) return const SizedBox.shrink();

    if (!item.isAvailable) {
      return _DimOverlay(
        compact: widget.compact,
        child: Text(
          'Not available',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: widget.compact ? 12 : 14,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.92),
            letterSpacing: 0.2,
          ),
        ),
      );
    }

    if (item.isScheduled) {
      final at = item.availableAt!;
      if (item.shouldShowAvailabilityCountdown) {
        final remaining = item.timeUntilAvailable;
        if (remaining == null) return const SizedBox.shrink();
        return _DimOverlay(
          compact: widget.compact,
          tint: AppColors.brandOrange.withValues(alpha: 0.12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timer_outlined,
                size: widget.compact ? 18 : 22,
                color: AppColors.brandOrange,
              ),
              SizedBox(height: widget.compact ? 4 : 6),
              Text(
                FoodItem.formatCountdown(remaining),
                style: GoogleFonts.poppins(
                  fontSize: widget.compact ? 16 : 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandOrange,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              SizedBox(height: widget.compact ? 2 : 4),
              Text(
                'Available soon',
                style: GoogleFonts.poppins(
                  fontSize: widget.compact ? 10 : 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        );
      }

      return _DimOverlay(
        compact: widget.compact,
        tint: AppColors.brandOrange.withValues(alpha: 0.08),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: widget.compact ? 18 : 22,
              color: AppColors.brandOrange,
            ),
            SizedBox(height: widget.compact ? 4 : 6),
            Text(
              FoodItem.formatAvailableTime(at),
              style: GoogleFonts.poppins(
                fontSize: widget.compact ? 15 : 18,
                fontWeight: FontWeight.w800,
                color: AppColors.brandOrange,
              ),
            ),
            SizedBox(height: widget.compact ? 2 : 4),
            Text(
              'Available at',
              style: GoogleFonts.poppins(
                fontSize: widget.compact ? 10 : 11,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _DimOverlay extends StatelessWidget {
  const _DimOverlay({
    required this.child,
    this.compact = false,
    this.tint,
  });

  final Widget child;
  final bool compact;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: compact ? 0.52 : 0.58),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (tint != null) ColoredBox(color: tint!),
            Center(child: child),
          ],
        ),
      ),
    );
  }
}
