import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/food_category.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/entities/menu_section.dart';
import '../../domain/menu_curations.dart';
import '../widgets/category_chips.dart';
import '../widgets/header.dart';
import '../widgets/kannada_text.dart';
import '../widgets/menu_horizontal_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.allItems,
    required this.filteredItems,
    required this.searchQuery,
    required this.selected,
    required this.onSelect,
    required this.onQuery,
    required this.categoryFilter,
    required this.onCategoryFilter,
    required this.onOpen,
    this.onSwitchRole,
    this.tableNumber,
  });

  final List<FoodItem> allItems;
  final List<FoodItem> filteredItems;
  final String searchQuery;
  final FoodCategory categoryFilter;
  final ValueChanged<FoodCategory> onCategoryFilter;
  final String selected;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onQuery;
  final ValueChanged<FoodItem> onOpen;
  final VoidCallback? onSwitchRole;
  final int? tableNumber;

  bool get _isSearch => searchQuery.trim().isNotEmpty;

  bool get _isSingleSection => selected != MenuSection.all && !_isSearch;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: HomeHeader(
            searchQuery: searchQuery,
            onQuery: onQuery,
            categoryFilter: categoryFilter,
            onCategoryFilter: onCategoryFilter,
            onSwitchRole: onSwitchRole,
            tableNumber: tableNumber,
          ),
        ),
        SliverToBoxAdapter(
          child: CategoryChips(selected: selected, onChanged: onSelect),
        ),
        if (filteredItems.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No dishes match',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try another search or category',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: _isSingleSection || _isSearch
                ? _SingleRowBody(
                    title: _isSearch ? 'Search results' : selected,
                    titleKannada: _isSearch
                        ? 'ಹುಡುಕಾಟ ಫಲಿತಾಂಶ'
                        : MenuSection.kannadaFor(selected),
                    subtitle: _isSearch
                        ? '${filteredItems.length} dishes found'
                        : 'Swipe left for more',
                    items: filteredItems,
                    onOpen: onOpen,
                  )
                : _ExploreBody(
                    allItems: allItems,
                    onOpen: onOpen,
                    onSelectSection: onSelect,
                  ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }
}

class _SingleRowBody extends StatelessWidget {
  const _SingleRowBody({
    required this.title,
    required this.titleKannada,
    required this.subtitle,
    required this.items,
    required this.onOpen,
  });

  final String title;
  final String titleKannada;
  final String subtitle;
  final List<FoodItem> items;
  final ValueChanged<FoodItem> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MenuHorizontalSection(
          title: title,
          titleKannada: titleKannada,
          subtitle: subtitle,
          icon: Icons.restaurant_menu_rounded,
          items: items,
          onOpen: onOpen,
        ),
      ],
    );
  }
}

class _ExploreBody extends StatelessWidget {
  const _ExploreBody({
    required this.allItems,
    required this.onOpen,
    required this.onSelectSection,
  });

  final List<FoodItem> allItems;
  final ValueChanged<FoodItem> onOpen;
  final ValueChanged<String> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final grouped = MenuCurations.groupByMenuSection(allItems);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MenuHorizontalSection(
          title: 'Popular picks',
          titleKannada: 'ಜನಪ್ರಿಯ ಆಯ್ಕೆಗಳು',
          subtitle: 'Guest favourites at Thotada Mane',
          icon: Icons.local_fire_department_rounded,
          items: MenuCurations.popular(allItems),
          onOpen: onOpen,
        ),
        MenuHorizontalSection(
          title: 'Top rated',
          titleKannada: 'ಅತ್ಯುತ್ತಮ ರೇಟಿಂಗ್',
          subtitle: 'Highest rated dishes',
          icon: Icons.star_rounded,
          items: MenuCurations.topRated(allItems),
          onOpen: onOpen,
        ),
        MenuHorizontalSection(
          title: "Chef's special",
          titleKannada: 'ಶೆಫ್ ಸ್ಪೆಷಲ್',
          subtitle: 'House signatures',
          icon: Icons.workspace_premium_rounded,
          items: MenuCurations.chefSpecial(allItems),
          onOpen: onOpen,
        ),
        MenuHorizontalSection(
          title: 'Quick bites',
          titleKannada: 'ತ್ವರಿತ ತಿನಿಸು',
          subtitle: 'Light & fast orders',
          icon: Icons.bolt_rounded,
          items: MenuCurations.quickBites(allItems),
          onOpen: onOpen,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
          child: Text(
            'Full menu',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: KannadaText(
            'ಪೂರ್ಣ ಮೆನು',
            style: TextStyle(fontSize: 14, color: Color(0x8FFFFFFF)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Text(
            'Scroll down for categories · swipe dishes left',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.42),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        for (final entry in grouped.entries)
          MenuHorizontalSection(
            title: entry.key,
            titleKannada: MenuSection.kannadaFor(entry.key),
            subtitle: '${entry.value.length} items',
            icon: Icons.arrow_forward_ios_rounded,
            items: entry.value,
            onOpen: onOpen,
            onSeeAll: () => onSelectSection(entry.key),
          ),
      ],
    );
  }
}
