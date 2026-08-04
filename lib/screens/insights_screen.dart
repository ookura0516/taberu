import 'package:flutter/material.dart';
import 'package:ookura_charts/ookura_charts.dart';
import 'package:provider/provider.dart';

import '../data/scan_chart_data.dart';
import '../models/scan_result.dart';
import '../providers/profile_provider.dart';

/// 振り返りタブ。スキャン履歴から月別ペースと「スキャンした日」を可視化する。
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final scans = profile.history;
    final now = DateTime.now();
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('振り返り')),
      body: scans.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('📈', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 14),
                    Text('振り返りはこれから',
                        style: tt.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('スキャンを重ねると、使ったあとが見えてきます。',
                        textAlign: TextAlign.center,
                        style: tt.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
            )
          : _body(context, scans, now),
    );
  }

  Widget _body(BuildContext context, List<ScanResult> scans, DateTime now) {
    final total = scans.length;
    final thisMonth = scans
        .where((s) => s.time.year == now.year && s.time.month == now.month)
        .length;
    final scanDays = scanDayIntensity(scans);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            _StatBox(
              label: 'スキャン',
              value: '$total',
              unit: '回',
              icon: Icons.document_scanner,
            ),
            const SizedBox(width: 12),
            _StatBox(
              label: '今月',
              value: '$thisMonth',
              unit: '回',
              icon: Icons.calendar_month,
            ),
          ],
        ),
        const SizedBox(height: 24),
        _ChartSection(
          title: '月別のペース',
          caption: 'ここ6か月にスキャンした回数',
          height: 150,
          child: BarChart(bars: monthlyScanBars(scans, now, 6)),
        ),
        const SizedBox(height: 20),
        _ChartSection(
          title: 'スキャンした日',
          caption: '濃いほどたくさんスキャンした日',
          child: Heatmap(
            days: scanDays.keys.toSet(),
            intensity: scanDays,
          ),
        ),
      ],
    );
  }
}

/// グラフ1枚分の見出し＋余白の共通枠（振り返りタブ内で統一）。
class _ChartSection extends StatelessWidget {
  const _ChartSection({
    required this.title,
    required this.caption,
    required this.child,
    this.height,
  });
  final String title;
  final String caption;
  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(caption,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
        const SizedBox(height: 10),
        height != null ? SizedBox(height: height, child: child) : child,
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
  });
  final String label;
  final String value;
  final String unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: cs.primary, size: 22),
              const SizedBox(height: 10),
              Text(label,
                  style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value,
                      style: tt.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 3),
                  Text(unit,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
