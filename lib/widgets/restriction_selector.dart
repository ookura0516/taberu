import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/restrictions_catalog.dart';
import '../models/restriction.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';

/// カテゴリごとにグルーピングした制限の選択リスト（チップ）。
class RestrictionSelector extends StatelessWidget {
  const RestrictionSelector({super.key, this.padding});

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final cats = RCategory.values;
    return ListView(
      padding: padding ?? const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final cat in cats) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
            child: Text(
              cat.label,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold, color: kBrand),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in kRestrictions.where((r) => r.category == cat))
                _Chip(r: r, selected: profile.isActive(r.id)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.r, required this.selected});
  final Restriction r;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      label: Text('${r.emoji} ${r.label}'),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      selectedColor: kBrand,
      backgroundColor: Colors.white,
      side: BorderSide(
          color: selected ? kBrand : Colors.grey.shade300, width: 1.2),
      onSelected: (_) => context.read<ProfileProvider>().toggle(r.id),
    );
  }
}
