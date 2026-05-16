import 'package:flutter/material.dart';
import 'package:renqing_app/models/gift.dart';

class FilterBar extends StatelessWidget {
  final GiftDirection? selected;
  final ValueChanged<GiftDirection?> onChanged;

  const FilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: '全部',
            selected: selected == null,
            onTap: () => onChanged(null),
          ),
          _FilterChip(
            label: '送出',
            selected: selected == GiftDirection.sent,
            onTap: () => onChanged(GiftDirection.sent),
          ),
          _FilterChip(
            label: '收到',
            selected: selected == GiftDirection.received,
            onTap: () => onChanged(GiftDirection.received),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
