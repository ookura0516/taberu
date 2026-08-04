import 'package:flutter_test/flutter_test.dart';
import 'package:taberu/data/dish_catalog.dart';
import 'package:taberu/logic/matcher.dart' as taberu;
import 'package:taberu/models/scan_result.dart';

RestrictionHit _hit(ScanResult r, String id) =>
    r.hits.firstWhere((h) => h.restrictionId == id);

void main() {
  group('料理名辞書', () {
    test('料理IDは一意', () {
      final ids = kDishes.map((d) => d.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('呼び名は空でなく、すべて小文字で書かれている', () {
      for (final d in kDishes) {
        expect(d.names, isNotEmpty);
        for (final n in d.names) {
          expect(n, n.toLowerCase(), reason: '${d.id} の "$n"');
        }
      }
    });

    test('制限の逆引き表が作られる', () {
      expect(kDishesByRestriction['peanut'], isNotEmpty);
    });
  });

  group('料理名からの推定', () {
    test('カルボナーラで卵が要確認になる', () {
      final r = taberu.Matcher.evaluate(
          rawText: 'Spaghetti alla Carbonara', activeIds: {'egg'});
      final h = _hit(r, 'egg');
      expect(h.verdict, Verdict.caution);
      expect(h.dishMatches, contains('carbonara'));
      expect(h.isDishOnly, isTrue);
    });

    test('推定だけでは「危険」にしない（レシピは店ごとに違う）', () {
      final r = taberu.Matcher.evaluate(rawText: 'パッタイ', activeIds: {'peanut'});
      expect(_hit(r, 'peanut').verdict, Verdict.caution);
      expect(r.overall, Verdict.caution);
    });

    test('成分の記載があればそちらが優先されて危険になる', () {
      final r = taberu.Matcher.evaluate(
          rawText: 'パッタイ（落花生を含む）', activeIds: {'peanut'});
      final h = _hit(r, 'peanut');
      expect(h.verdict, Verdict.danger);
      expect(h.dangerMatches, isNotEmpty);
      expect(h.isDishOnly, isFalse);
    });

    test('関係ない制限には影響しない', () {
      final r = taberu.Matcher.evaluate(rawText: 'カルボナーラ', activeIds: {'buckwheat'});
      expect(_hit(r, 'buckwheat').verdict, Verdict.ok);
    });

    test('日本語・英語どちらの表記でも拾える', () {
      for (final text in ['天ぷら', 'Tempura']) {
        final r = taberu.Matcher.evaluate(rawText: text, activeIds: {'wheat'});
        expect(_hit(r, 'wheat').verdict, Verdict.caution, reason: text);
      }
    });

    test('料理名が無ければ推定は出ない', () {
      final r = taberu.Matcher.evaluate(rawText: 'water', activeIds: {'egg'});
      final h = _hit(r, 'egg');
      expect(h.dishMatches, isEmpty);
      expect(h.verdict, Verdict.ok);
    });

    test('ラテン文字の料理名は単語境界で照合する', () {
      // "pho" が "phosphate" などに誤ヒットしない。
      final r = taberu.Matcher.evaluate(rawText: 'sodium phosphate', activeIds: {'soy'});
      expect(_hit(r, 'soy').dishMatches, isEmpty);
    });
  });
}
