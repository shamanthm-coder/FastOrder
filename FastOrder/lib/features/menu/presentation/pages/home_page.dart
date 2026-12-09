import 'package:flutter/material.dart';

import '../../../../core/theme/customer_theme.dart';
import '../../domain/entities/food_category.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/menu_section.dart';
import '../widgets/add_to_cart_sheet.dart';
import '../widgets/filter_button.dart';
import '../widgets/food_availability_overlay.dart';
import '../widgets/kannada_text.dart';
import '../widgets/search_field.dart';
import '../widgets/veg_mark.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.menuHydrated,
    required this.filteredItems,
    required this.searchQuery,
    required this.selected,
    required this.onSelect,
    required this.onQuery,
    required this.categoryFilter,
    required this.onCategoryFilter,
    required this.onOpen,
    this.tableNumber,
  });

  final bool menuHydrated;
  final List<FoodItem> filteredItems;
  final String searchQuery;
  final FoodCategory categoryFilter;
  final ValueChanged<FoodCategory> onCategoryFilter;
  final String selected;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onQuery;
  final ValueChanged<FoodItem> onOpen;
  final int? tableNumber;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Menu',
                        style: TextStyle(
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (tableNumber != null)
                      Chip(
                        avatar: const Icon(
                          Icons.table_restaurant_outlined,
                          size: 18,
                          color: CustomerTheme.orange,
                        ),
                        backgroundColor: CustomerTheme.sand,
                        label: Text(
                          'Table ${tableNumber.toString().padLeft(2, '0')}',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SearchField(
                        value: searchQuery,
                        onChanged: onQuery,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterButton(
                      selected: categoryFilter,
                      onChanged: onCategoryFilter,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Row(
              children: [
                for (final section in MenuSection.ordered)
                  Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      label: Text(section),
                      selected: selected == section,
                      showCheckmark: false,
                      selectedColor: CustomerTheme.orange,
                      labelStyle: TextStyle(
                        color: selected == section
                            ? Colors.white
                            : CustomerTheme.ink,
                      ),
                      onSelected: (_) => onSelect(section),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (!menuHydrated || filteredItems.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: !menuHydrated
                  ? const CircularProgressIndicator()
                  : const Text(
                      'No dishes match. Try another search or category.',
                    ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
            sliver: SliverList.builder(
              itemCount: filteredItems.length,
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _DishCard(item: item, onOpen: () => onOpen(item)),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({required this.item, required this.onOpen});

  final FoodItem item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final canAdd = item.isOrderableNow && item.canOrder;
    return Material(
      color: CustomerTheme.paper,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: CustomerTheme.border),
        borderRadius: BorderRadius.circular(15),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'food_${item.id}',
              child: SizedBox(
                height: 140,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(item.assetImage, fit: BoxFit.cover),
                    FoodAvailabilityOverlay(item: item),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (item.category.dietColor != null) ...[
                        VegMark(category: item.category, size: 15),
                        const SizedBox(width: 7),
                      ],
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.priceLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: CustomerTheme.orange,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (item.kannadaName.isNotEmpty)
                              KannadaText(
                                item.kannadaName,
                                style: const TextStyle(
                                  color: CustomerTheme.muted,
                                  fontSize: 12,
                                ),
                              ),
                            if (item.description.isNotEmpty)
                              Text(
                                item.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: CustomerTheme.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (canAdd)
                        TextButton.icon(
                          onPressed: () => showAddToCartSheet(context, item),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Add'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
