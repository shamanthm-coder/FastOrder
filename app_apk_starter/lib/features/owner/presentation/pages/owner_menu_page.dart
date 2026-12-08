import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_mesh_background.dart';
import '../../../menu/domain/entities/food_item.dart';
import '../../../menu/presentation/widgets/category_chips.dart';
import '../../domain/entities/owner_menu_line.dart';
import '../state/owner_menu_controller.dart';
import 'owner_menu_edit_page.dart';

class OwnerMenuPage extends StatefulWidget {
  const OwnerMenuPage({super.key, required this.controller});

  final OwnerMenuController controller;

  @override
  State<OwnerMenuPage> createState() => _OwnerMenuPageState();
}

class _OwnerMenuPageState extends State<OwnerMenuPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openEdit(OwnerMenuLine line) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OwnerMenuEditPage(
          controller: widget.controller,
          itemId: line.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Menu & pricing',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppMeshBackground(),
          SafeArea(
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) {
                return AppAsyncBody(
                  loading: !widget.controller.isHydrated,
                  message: 'Loading menu…',
                  showMesh: false,
                  child: _OwnerMenuBody(
                    controller: widget.controller,
                    searchController: _searchController,
                    onOpenEdit: _openEdit,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerMenuBody extends StatelessWidget {
  const _OwnerMenuBody({
    required this.controller,
    required this.searchController,
    required this.onOpenEdit,
  });

  final OwnerMenuController controller;
  final TextEditingController searchController;
  final void Function(OwnerMenuLine line) onOpenEdit;

  @override
  Widget build(BuildContext context) {
    final lines = controller.filteredLines;
    return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Text(
                        'Tap any item to edit name, price, stock & more.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.55),
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _SearchField(
                        controller: searchController,
                        onChanged: controller.setSearchQuery,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _SummaryStrip(
                        total: controller.totalItems,
                        live: controller.availableCount,
                        avgPrice: controller.averagePrice,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: lines.isEmpty
                          ? _EmptySearch(onClear: () {
                              searchController.clear();
                              controller.setSearchQuery('');
                            })
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                              itemCount: lines.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return _OwnerMenuListTile(
                                  line: lines[index],
                                  onTap: () => onOpenEdit(lines[index]),
                                );
                              },
                            ),
                    ),
                  ],
                );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Search menu items…',
        hintStyle: GoogleFonts.poppins(
          color: Colors.white.withValues(alpha: 0.35),
          fontSize: 14,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: Colors.white.withValues(alpha: 0.45),
        ),
        suffixIcon: widget.controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  widget.controller.clear();
                  widget.onChanged('');
                },
                icon: Icon(
                  Icons.close_rounded,
                  color: Colors.white.withValues(alpha: 0.45),
                  size: 20,
                ),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF1A1822),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.brandOrange, width: 1.2),
        ),
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({
    required this.total,
    required this.live,
    required this.avgPrice,
  });

  final int total;
  final int live;
  final int avgPrice;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryChip(
            icon: Icons.restaurant_menu_rounded,
            label: '$total items',
            color: AppColors.brandOrange,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryChip(
            icon: Icons.check_circle_outline_rounded,
            label: '$live live',
            color: const Color(0xFF2ECC71),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SummaryChip(
            icon: Icons.payments_outlined,
            label: '₹$avgPrice avg',
            color: const Color(0xFF6C5CE7),
          ),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerMenuListTile extends StatelessWidget {
  const _OwnerMenuListTile({
    required this.line,
    required this.onTap,
  });

  final OwnerMenuLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final categoryLabel = CategoryChips.labels[line.category] ?? line.category.name;
    final stockLabel = line.stockRemaining == 0
        ? 'Out of stock'
        : '${line.stockRemaining} in stock';
    final isLive = line.isOrderableNow;
    final scheduledLabel = line.isScheduled ? _scheduledLabel(line.availableAt!) : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isLive ? const Color(0xFF1E1C24) : const Color(0xFF18161C),
                const Color(0xFF15141A),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ColorFiltered(
                        colorFilter: isLive
                            ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                            : ColorFilter.mode(
                                Colors.black.withValues(alpha: 0.45),
                                BlendMode.darken,
                              ),
                        child: Image.asset(
                          line.assetImage,
                          width: 76,
                          height: 76,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    if (!line.isAvailable)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.black.withValues(alpha: 0.35),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Hidden',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      )
                    else if (line.isScheduled)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.black.withValues(alpha: 0.28),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            scheduledLabel ?? 'Scheduled',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandOrange.withValues(alpha: 0.95),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.name,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        line.vendor,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _TagChip(label: categoryLabel),
                          _TagChip(
                            label: stockLabel,
                            accent: line.stockRemaining > 0 && isLive,
                          ),
                          if (scheduledLabel != null)
                            _TagChip(
                              label: scheduledLabel,
                              accent: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${line.price}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandOrange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _scheduledLabel(DateTime availableAt) {
    final remaining = availableAt.difference(DateTime.now());
    if (remaining <= FoodItem.availabilityCountdownThreshold) {
      return FoodItem.formatCountdown(remaining);
    }
    return FoodItem.formatAvailableTime(availableAt);
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: accent
            ? AppColors.brandOrange.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: accent
              ? AppColors.brandOrange.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: accent ? AppColors.brandOrange : Colors.white.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 48,
              color: Colors.white.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 16),
            Text(
              'No items match your search',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onClear,
              child: Text(
                'Clear search',
                style: GoogleFonts.poppins(
                  color: AppColors.brandOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
