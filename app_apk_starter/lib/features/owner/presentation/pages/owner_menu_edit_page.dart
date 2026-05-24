import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../cart/presentation/widgets/qty_button.dart';
import '../../../menu/domain/entities/food_category.dart';
import '../../../menu/presentation/widgets/category_chips.dart';
import '../state/owner_menu_controller.dart';

class OwnerMenuEditPage extends StatefulWidget {
  const OwnerMenuEditPage({
    super.key,
    required this.controller,
    required this.itemId,
  });

  final OwnerMenuController controller;
  final String itemId;

  @override
  State<OwnerMenuEditPage> createState() => _OwnerMenuEditPageState();
}

class _OwnerMenuEditPageState extends State<OwnerMenuEditPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _vendorController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  late FoodCategory _category;
  late bool _isAvailable;
  late int _stock;

  @override
  void initState() {
    super.initState();
    final line = widget.controller.lineById(widget.itemId);
    _nameController = TextEditingController(text: line.name);
    _vendorController = TextEditingController(text: line.vendor);
    _descriptionController = TextEditingController(text: line.description);
    _priceController = TextEditingController(text: '${line.price}');
    _category = line.category;
    _isAvailable = line.isAvailable;
    _stock = line.stockRemaining;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _vendorController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  int? _parsePrice() {
    return int.tryParse(_priceController.text.trim());
  }

  void _save() {
    final price = _parsePrice();
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter a valid price',
            style: GoogleFonts.poppins(),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    widget.controller.updateLine(
      id: widget.itemId,
      name: _nameController.text,
      vendor: _vendorController.text,
      description: _descriptionController.text,
      category: _category,
      price: price,
      isAvailable: _isAvailable,
      stockRemaining: _stock,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Item updated',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2ECC71),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.controller.lineById(widget.itemId);

    return Scaffold(
      backgroundColor: AppColors.brandBlack,
      appBar: AppBar(
        title: Text(
          'Edit item',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                color: AppColors.brandOrange,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                Image.asset(
                  line.assetImage,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.85),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            line.name,
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.brandOrange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.brandOrange.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            '₹${line.price}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Item details'),
          const SizedBox(height: 10),
          _EditField(
            controller: _nameController,
            label: 'Item name',
            hint: 'e.g. Classic Cheeseburger',
          ),
          const SizedBox(height: 12),
          _EditField(
            controller: _vendorController,
            label: 'Vendor / kitchen',
            hint: 'e.g. Fast Grill',
          ),
          const SizedBox(height: 12),
          _EditField(
            controller: _descriptionController,
            label: 'Description',
            hint: 'Short description for customers',
            maxLines: 3,
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Category'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FoodCategory.values
                .where((c) => c != FoodCategory.all)
                .map((category) {
              final selected = _category == category;
              return FilterChip(
                label: Text(
                  CategoryChips.labels[category] ?? category.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                selected: selected,
                onSelected: (_) => setState(() => _category = category),
                selectedColor: AppColors.brandOrange.withValues(alpha: 0.35),
                backgroundColor: const Color(0xFF1A1822),
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: selected
                      ? AppColors.brandOrange.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Pricing & stock'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: const Color(0xFF1A1822),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Price (₹)',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                            ),
                            decoration: InputDecoration(
                              prefixText: '₹ ',
                              prefixStyle: GoogleFonts.poppins(
                                color: AppColors.brandOrange,
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                              filled: true,
                              fillColor: const Color(0xFF121018),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.brandOrange,
                                  width: 1.2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stock',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF121018),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              QtyButton(
                                icon: Icons.remove_rounded,
                                onTap: () => setState(() {
                                  _stock = (_stock - 1).clamp(0, 99999);
                                }),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  '$_stock',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                              QtyButton(
                                icon: Icons.add_rounded,
                                onTap: () => setState(() {
                                  _stock = (_stock + 1).clamp(0, 99999);
                                }),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: Colors.white.withValues(alpha: 0.08)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Visible to customers',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isAvailable
                                ? 'Item is live on the menu'
                                : 'Item is hidden from customers',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      activeThumbColor: AppColors.brandOrange,
                      activeTrackColor: AppColors.brandOrange.withValues(alpha: 0.35),
                      onChanged: (v) => setState(() => _isAvailable = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.brandOrange,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Save changes',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.white.withValues(alpha: 0.5),
        letterSpacing: 0.3,
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.controller,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.45),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.28),
              fontSize: 14,
            ),
            filled: true,
            fillColor: const Color(0xFF1A1822),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.brandOrange, width: 1.2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
}
