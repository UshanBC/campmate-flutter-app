import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';

class GearMarketplacePage extends StatelessWidget {
  const GearMarketplacePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search gear...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list),
                label: const Text('Filter'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                _CategoryButton(
                  label: 'All',
                  selected: true,
                ),
                _CategoryButton(label: 'Tents'),
                _CategoryButton(label: 'Sleeping'),
                _CategoryButton(label: 'Cooking'),
                _CategoryButton(label: 'Lighting'),
                _CategoryButton(label: 'Chairs'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Icon(
            Icons.backpack_outlined,
            size: 90,
            color: AppColors.campGreen,
          ),

          const SizedBox(height: 18),

          const Text(
            'Gear Marketplace',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Provider gear listings will appear here after Step 3.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  final String label;
  final bool selected;

  const _CategoryButton({
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: selected,
        label: Text(label),
        selectedColor: AppColors.campGreen,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.black87,
        ),
        onSelected: (_) {},
      ),
    );
  }
}
