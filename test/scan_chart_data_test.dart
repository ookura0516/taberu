import 'package:flutter_test/flutter_test.dart';
import 'package:ookura_foundation/ookura_foundation.dart';
import 'package:taberu/data/scan_chart_data.dart';
import 'package:taberu/models/scan_result.dart';

ScanResult _scan(DateTime at, [Verdict v = Verdict.ok]) => ScanResult(
      rawText: '',
      overall: v,
      hits: const [],
      time: at,
    );

void main() {
  final now = DateTime(2026, 7, 8);

  group('monthlyScanBars', () {
    test('直近6か月・月別回数・古い→新しい', () {
      final scans = [
        _scan(DateTime(2026, 7, 1)),
        _scan(DateTime(2026, 7, 5)),
        _scan(DateTime(2026, 6, 2)),
        _scan(DateTime(2026, 1, 9)), // 6か月外
      ];
      final bars = monthlyScanBars(scans, now, 6);
      expect(bars.length, 6);
      expect(bars.last.label, '7月');
      expect(bars.last.value, 2); // 7月は2回
      expect(bars[bars.length - 2].value, 1); // 6月は1回
      expect(bars.first.label, '2月'); // 6か月前は2月（1月は範囲外）
    });

    test('空履歴は全ゼロ', () {
      final bars = monthlyScanBars([], now, 6);
      expect(bars.length, 6);
      expect(bars.every((b) => b.value == 0), isTrue);
    });
  });

  group('scanDayIntensity', () {
    test('同じ日は回数が積算される', () {
      final scans = [
        _scan(DateTime(2026, 7, 8, 9)),
        _scan(DateTime(2026, 7, 8, 20)), // 同日2回目
        _scan(DateTime(2026, 7, 7, 12)),
      ];
      final m = scanDayIntensity(scans);
      expect(m[const LocalDay(2026, 7, 8)], 2);
      expect(m[const LocalDay(2026, 7, 7)], 1);
      expect(m.length, 2);
    });

    test('空履歴は空マップ', () => expect(scanDayIntensity([]), isEmpty));
  });
}
