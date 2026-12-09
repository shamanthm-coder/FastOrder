import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../../cart/presentation/widgets/qty_button.dart';
import '../../../menu/domain/entities/food_category.dart';
import '../../../menu/domain/entities/food_item.dart';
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
  late bool _scheduleEnabled;
  DateTime? _availableAt;
  bool _pickedCustomTime = false;

  static const _timerPresets = <({String label, Duration duration})>[
    (label: '15 min', duration: Duration(minutes: 15)),
    (label: '30 min', duration: Duration(minutes: 30)),
    (label: '1 hour', duration: Duration(hours: 1)),
    (label: '2 hours', duration: Duration(hours: 2)),
  ];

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
    _availableAt = line.availableAt;
    _scheduleEnabled = line.isScheduled;
    _pickedCustomTime = line.isScheduled && _selectedPresetDuration() == null;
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

  void _setPresetTimer(Duration duration) {
    setState(() {
      _scheduleEnabled = true;
      _pickedCustomTime = false;
      _availableAt = DateTime.now().add(duration);
    });
  }

  Future<void> _pickCustomTime() async {
    final now = DateTime.now();
    final initial = _availableAt ?? now.add(const Duration(minutes: 30));
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: CustomerTheme.orange,
              onPrimary: Colors.white,
              surface: CustomerTheme.paper,
              onSurface: CustomerTheme.ink,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null || !mounted) return;

    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    setState(() {
      _scheduleEnabled = true;
      _pickedCustomTime = true;
      _availableAt = scheduled;
    });
  }

  String _formatTime(DateTime time) => FoodItem.formatAvailableTime(time);

  String _scheduleSummary() {
    final at = _availableAt;
    if (!_scheduleEnabled || at == null) {
      return 'Item can be ordered immediately when visible';
    }
    final remaining = at.difference(DateTime.now());
    if (remaining.isNegative) {
      return 'Timer expired — item is ready to order';
    }
    if (_pickedCustomTime ||
        remaining > FoodItem.availabilityCountdownThreshold) {
      return 'Available at ${_formatTime(at)}';
    }
    return 'Available in ${FoodItem.formatCountdown(remaining)}';
  }

  Duration? _selectedPresetDuration() {
    final at = _availableAt;
    if (!_scheduleEnabled || at == null) return null;
    final remaining = at.difference(DateTime.now());
    if (remaining.isNegative) return null;
    for (final preset in _timerPresets) {
      final delta = (remaining - preset.duration).inSeconds.abs();
      if (delta <= 90) return preset.duration;
    }
    return null;
  }

  Future<void> _save() async {
    final price = _parsePrice();
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Enter a valid price', style: GoogleFonts.poppins()),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await widget.controller.updateLine(
      id: widget.itemId,
      name: _nameController.text,
      vendor: _vendorController.text,
      description: _descriptionController.text,
      category: _category,
      price: price,
      isAvailable: _isAvailable,
      stockRemaining: _stock,
      availableAt: _scheduleEnabled ? _availableAt : null,
      clearAvailableAt: !_scheduleEnabled,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Item updated',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: CustomerTheme.green,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.controller.lineById(widget.itemId);

    return Scaffold(
      backgroundColor: CustomerTheme.ivory,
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
                color: CustomerTheme.orange,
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CustomerTheme.orange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: CustomerTheme.orange.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Text(
                            '₹${line.price}',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w800,
                              color: CustomerTheme.orange,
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
                        color: selected
                            ? CustomerTheme.ink
                            : CustomerTheme.muted,
                      ),
                    ),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = category),
                    selectedColor: CustomerTheme.orange.withValues(alpha: 0.35),
                    backgroundColor: CustomerTheme.paper,
                    checkmarkColor: CustomerTheme.orange,
                    side: BorderSide(
                      color: selected
                          ? CustomerTheme.orange.withValues(alpha: 0.5)
                          : CustomerTheme.sand,
                    ),
                  );
                })
                .toList(),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Pricing & stock'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: CustomerTheme.paper,
              border: Border.all(color: CustomerTheme.border),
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
                              color: CustomerTheme.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: GoogleFonts.poppins(
                              color: CustomerTheme.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 22,
                            ),
                            decoration: InputDecoration(
                              prefixText: '₹ ',
                              prefixStyle: GoogleFonts.poppins(
                                color: CustomerTheme.orange,
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                              filled: true,
                              fillColor: CustomerTheme.ivory,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: CustomerTheme.sand,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: CustomerTheme.sand,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: CustomerTheme.orange,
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
                            color: CustomerTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: CustomerTheme.ivory,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: CustomerTheme.border),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(
                                  '$_stock',
                                  style: GoogleFonts.poppins(
                                    color: CustomerTheme.ink,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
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
                Divider(color: CustomerTheme.border),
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
                              color: CustomerTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isAvailable
                                ? 'Item is live on the menu'
                                : 'Item is hidden from customers',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: CustomerTheme.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      activeThumbColor: CustomerTheme.orange,
                      activeTrackColor: CustomerTheme.orange.withValues(
                        alpha: 0.35,
                      ),
                      onChanged: (v) => setState(() => _isAvailable = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: CustomerTheme.border),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Availability timer',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: CustomerTheme.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _scheduleSummary(),
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: CustomerTheme.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _scheduleEnabled,
                      activeThumbColor: CustomerTheme.orange,
                      activeTrackColor: CustomerTheme.orange.withValues(
                        alpha: 0.35,
                      ),
                      onChanged: (enabled) {
                        setState(() {
                          _scheduleEnabled = enabled;
                          if (enabled && _availableAt == null) {
                            _availableAt = DateTime.now().add(
                              const Duration(minutes: 30),
                            );
                          }
                          if (!enabled) {
                            _availableAt = null;
                          }
                        });
                      },
                    ),
                  ],
                ),
                if (_scheduleEnabled) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final preset in _timerPresets)
                        _TimerChip(
                          label: preset.label,
                          selected:
                              _selectedPresetDuration() == preset.duration,
                          onTap: () => _setPresetTimer(preset.duration),
                        ),
                      _TimerChip(
                        label: 'Pick time',
                        selected:
                            _scheduleEnabled &&
                            _selectedPresetDuration() == null &&
                            _availableAt != null,
                        icon: Icons.schedule_rounded,
                        onTap: _pickCustomTime,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: CustomerTheme.orange,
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

class _TimerChip extends StatelessWidget {
  const _TimerChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected
                ? CustomerTheme.orange.withValues(alpha: 0.22)
                : CustomerTheme.ivory,
            border: Border.all(
              color: selected
                  ? CustomerTheme.orange.withValues(alpha: 0.55)
                  : CustomerTheme.sand,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? CustomerTheme.orange : CustomerTheme.muted,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? CustomerTheme.orange : CustomerTheme.muted,
                ),
              ),
            ],
          ),
        ),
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
        color: CustomerTheme.muted,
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
            color: CustomerTheme.muted,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.poppins(
            color: CustomerTheme.ink,
            fontWeight: FontWeight.w500,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: CustomerTheme.muted,
              fontSize: 14,
            ),
            filled: true,
            fillColor: CustomerTheme.paper,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: CustomerTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: CustomerTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: CustomerTheme.orange,
                width: 1.2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}
