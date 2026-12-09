import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/price_option.dart';
import '../widgets/add_to_cart_sheet.dart';
import '../widgets/food_availability_overlay.dart';
import '../widgets/kannada_text.dart';
import '../widgets/veg_mark.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.item});

  final FoodItem item;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  PriceOption? _selected;
  int _quantity = 1;

  FoodItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    _selected = item.optionForVariant(null);
  }

  @override
  Widget build(BuildContext context) {
    final canOrder = item.isOrderableNow && (_selected?.isOrderable ?? false);
    return Theme(
      data: CustomerTheme.data,
      child: Scaffold(
        appBar: AppBar(title: const CustomerWordmark()),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          children: [
            Hero(
              tag: 'food_${item.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 1.28,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(item.assetImage, fit: BoxFit.cover),
                      FoodAvailabilityOverlay(item: item),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                if (item.category.dietColor != null) ...[
                  VegMark(category: item.category, size: 19),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                    ),
                  ),
                ),
              ],
            ),
            if (item.kannadaName.isNotEmpty)
              KannadaText(
                item.kannadaName,
                style: const TextStyle(color: CustomerTheme.muted),
              ),
            const SizedBox(height: 8),
            Text(
              _selected?.display ?? item.priceLabel,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: CustomerTheme.orange,
              ),
            ),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.description,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: CustomerTheme.muted,
                ),
              ),
            ],
            if (item.priceOptions.length > 1) ...[
              const Divider(height: 30),
              const Text(
                'Select size',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final option in item.priceOptions)
                    ChoiceChip(
                      label: Text(
                        '${option.label.isEmpty ? 'Regular' : FoodItem.variantLabelFor(option)} · ${option.display}',
                      ),
                      selected: _selected == option,
                      selectedColor: CustomerTheme.sand,
                      onSelected: option.isOrderable
                          ? (_) => setState(() => _selected = option)
                          : null,
                    ),
                ],
              ),
            ],
            if (canOrder) ...[
              const Divider(height: 32),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Quantity',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Decrease quantity',
                    onPressed: _quantity <= 1
                        ? null
                        : () => setState(() => _quantity--),
                    icon: const Icon(Icons.remove_rounded),
                    color: CustomerTheme.orange,
                  ),
                  Text(
                    '$_quantity',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Increase quantity',
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add_rounded),
                    color: CustomerTheme.orange,
                  ),
                ],
              ),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: Builder(
            builder: (context) => FilledButton(
              onPressed: canOrder
                  ? () => showAddToCartSheet(
                      context,
                      item,
                      initialOption: _selected,
                      initialQuantity: _quantity,
                    )
                  : null,
              child: Text(
                canOrder
                    ? 'Add to cart'
                    : item.isOrderableNow
                    ? 'Ask staff for price'
                    : 'Currently unavailable',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
