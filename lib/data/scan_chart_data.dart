// 振り返りグラフ用のデータ整形（純粋関数・テスト対象）。
// ②ookura_charts の値オブジェクトへ ScanResult を写す。永続化には触れない。
import 'package:ookura_charts/ookura_charts.dart';
import 'package:ookura_foundation/ookura_foundation.dart';

import '../models/scan_result.dart';

/// 直近 [months] か月の月別スキャン回数（古い→新しい）。BarChart 用。
List<BarDatum> monthlyScanBars(
    List<ScanResult> scans, DateTime now, int months) {
  final bars = <BarDatum>[];
  for (var i = months - 1; i >= 0; i--) {
    final m = DateTime(now.year, now.month - i, 1);
    final count = scans
        .where((s) => s.time.year == m.year && s.time.month == m.month)
        .length;
    bars.add(BarDatum(label: '${m.month}月', value: count.toDouble()));
  }
  return bars;
}

/// スキャン日 → その日の回数（Heatmap の草。強度は 4 でクランプされる）。
Map<LocalDay, int> scanDayIntensity(List<ScanResult> scans) {
  final map = <LocalDay, int>{};
  for (final s in scans) {
    final d = LocalDay(s.time.year, s.time.month, s.time.day);
    map[d] = (map[d] ?? 0) + 1;
  }
  return map;
}
