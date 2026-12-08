import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Scrollable list with visible scrollbar and bottom fade hint when content overflows.
class ScrollableListHint extends StatefulWidget {
  const ScrollableListHint({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.separatorBuilder,
    this.padding,
    this.physics,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder? separatorBuilder;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  @override
  State<ScrollableListHint> createState() => _ScrollableListHintState();
}

class _ScrollableListHintState extends State<ScrollableListHint> {
  final ScrollController _controller = ScrollController();
  bool _showHint = false;
  bool _atBottom = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateHint());
  }

  @override
  void didUpdateWidget(ScrollableListHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateHint());
    }
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final atBottom = _controller.position.pixels >=
        _controller.position.maxScrollExtent - 24;
    if (atBottom != _atBottom) {
      setState(() => _atBottom = atBottom);
    }
  }

  void _updateHint() {
    if (!_controller.hasClients) return;
    final canScroll = _controller.position.maxScrollExtent > 8;
    if (canScroll != _showHint || _atBottom) {
      setState(() {
        _showHint = canScroll;
        _atBottom = _controller.position.pixels >=
            _controller.position.maxScrollExtent - 24;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.separatorBuilder == null
        ? ListView.builder(
            controller: _controller,
            padding: widget.padding,
            physics: widget.physics ?? const BouncingScrollPhysics(),
            itemCount: widget.itemCount,
            itemBuilder: widget.itemBuilder,
          )
        : ListView.separated(
            controller: _controller,
            padding: widget.padding,
            physics: widget.physics ?? const BouncingScrollPhysics(),
            itemCount: widget.itemCount,
            separatorBuilder: widget.separatorBuilder!,
            itemBuilder: widget.itemBuilder,
          );

    return Stack(
      children: [
        Scrollbar(
          controller: _controller,
          thumbVisibility: widget.itemCount > 3,
          radius: const Radius.circular(8),
          child: list,
        ),
        if (_showHint && !_atBottom)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.brandBlack.withValues(alpha: 0),
                          AppColors.brandBlack.withValues(alpha: 0.92),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    color: AppColors.brandBlack.withValues(alpha: 0.92),
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.swipe_vertical_rounded,
                          size: 16,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Scroll for more',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
