import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/storage/tutorial_prefs.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_mesh_background.dart';
import 'table_select_page.dart';

class CustomerTutorialPage extends StatefulWidget {
  const CustomerTutorialPage({
    super.key,
    this.afterComplete,
    this.exitToTableSelect = false,
  });

  final VoidCallback? afterComplete;
  final bool exitToTableSelect;

  static Future<void> openIfNeeded(
    BuildContext context, {
    VoidCallback? afterComplete,
    bool exitToTableSelect = false,
  }) async {
    final shown = await TutorialPrefs.isCustomerTutorialShown();
    if (!context.mounted || shown) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CustomerTutorialPage(
          afterComplete: afterComplete,
          exitToTableSelect: exitToTableSelect,
        ),
      ),
    );
  }

  @override
  State<CustomerTutorialPage> createState() => _CustomerTutorialPageState();
}

class _CustomerTutorialPageState extends State<CustomerTutorialPage> {
  final _controller = PageController();
  int _index = 0;

  final _slides = const <_TutorialSlide>[
    _TutorialSlide(
      icon: Icons.qr_code_scanner_rounded,
      title: 'Start in seconds',
      description:
          'Scan the QR (or select your table) to open your restaurant menu instantly.',
      accent: AppColors.brandOrange,
    ),
    _TutorialSlide(
      icon: Icons.restaurant_menu_rounded,
      title: 'Browse & customize',
      description:
          'Filter categories, search items, and add notes or variations before ordering.',
      accent: Color(0xFF6C5CE7),
    ),
    _TutorialSlide(
      icon: Icons.shopping_bag_rounded,
      title: 'Review your cart',
      description:
          'Adjust quantities, remove items, and double-check everything before you confirm.',
      accent: Color(0xFF00B894),
    ),
    _TutorialSlide(
      icon: Icons.receipt_long_rounded,
      title: 'Track & pay your bill',
      description:
          'See your bill in-app, track order status, and pay when you’re ready.',
      accent: Color(0xFF0984E3),
    ),
    _TutorialSlide(
      icon: Icons.notifications_active_rounded,
      title: 'Stay updated',
      description:
          'Get clear status updates as your order is placed, prepared, and delivered.',
      accent: Color(0xFFE17055),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish({required bool openTableSelect}) async {
    await TutorialPrefs.markCustomerTutorialShown();
    if (!mounted) return;
    widget.afterComplete?.call();

    final shouldOpenTableSelect = widget.exitToTableSelect || openTableSelect;

    if (shouldOpenTableSelect) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const TableSelectPage()),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.brandBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppMeshBackground(),
          Positioned(
            top: -120,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.10),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: () => _finish(openTableSelect: false),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                          textStyle: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Skip tutorial'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Quick guide',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Everything you need to order fast and pay smoothly.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      height: 1.35,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) => _SlideCard(slide: _slides[i]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Row(
                    children: [
                      _Dots(count: _slides.length, index: _index),
                      const Spacer(),
                      FilledButton(
                        onPressed: () async {
                          if (isLast) {
                            await _finish(openTableSelect: true);
                            return;
                          }
                          await _controller.nextPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandOrange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: Text(isLast ? 'Start ordering' : 'Next'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideCard extends StatelessWidget {
  const _SlideCard({required this.slide});

  final _TutorialSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E1C24),
              Color(0xFF15141A),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: slide.accent.withValues(alpha: 0.18),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: slide.accent.withValues(alpha: 0.18),
                ),
                child: Icon(slide.icon, color: slide.accent, size: 38),
              ),
              const SizedBox(height: 18),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                slide.description,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  height: 1.45,
                  color: Colors.white.withValues(alpha: 0.62),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_clock_rounded,
                        size: 18, color: slide.accent.withValues(alpha: 0.95)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Tip: You can always review your cart before placing the order.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          height: 1.35,
                          color: Colors.white.withValues(alpha: 0.62),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.only(right: 7),
            width: i == index ? 18 : 7,
            height: 7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              color: i == index
                  ? AppColors.brandOrange.withValues(alpha: 0.95)
                  : Colors.white.withValues(alpha: 0.20),
            ),
          ),
      ],
    );
  }
}

class _TutorialSlide {
  const _TutorialSlide({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accent;
}

