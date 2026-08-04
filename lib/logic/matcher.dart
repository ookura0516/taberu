import '../data/dish_catalog.dart';
import '../data/restrictions_catalog.dart';
import '../models/scan_result.dart';

/// OCRテキスト（または手入力テキスト）を、ユーザーが選んだ制限条件に照らして
/// 「食べられる／危険／要確認」を判定するエンジン。
///
/// 照合方針:
/// - ラテン文字のキーワードは「単語境界」で照合する（"ei"=卵 が "zwei" などに
///   誤ヒットしないように）。
/// - CJK・タイ語など分かち書きしない言語は部分一致で照合する。
class Matcher {
  static final RegExp _latinOnly =
      RegExp(r"^[a-z0-9 çàâäéèêëïîôöùûüñœæß'.\-]+$");
  static final RegExp _latinLetter =
      RegExp(r"[a-z0-9çàâäéèêëïîôöùûüñœæß]");

  static bool _isLatin(String s) => _latinOnly.hasMatch(s);

  static bool _isLetter(String c) =>
      c.isNotEmpty && _latinLetter.hasMatch(c);

  /// [text]（小文字化済み）に [kw]（小文字）が含まれるか。
  static bool _contains(String text, String kw) {
    if (kw.isEmpty) return false;
    if (_isLatin(kw)) {
      // 単語境界で照合
      int idx = 0;
      while (true) {
        final i = text.indexOf(kw, idx);
        if (i < 0) return false;
        final before = i == 0 ? '' : text[i - 1];
        final afterPos = i + kw.length;
        final after = afterPos >= text.length ? '' : text[afterPos];
        if (!_isLetter(before) && !_isLetter(after)) return true;
        idx = i + 1;
      }
    }
    return text.contains(kw);
  }

  /// アクティブな制限IDの集合に対して判定する。
  static ScanResult evaluate({
    required String rawText,
    required Set<String> activeIds,
    DateTime? now,
  }) {
    final lower = rawText.toLowerCase();
    final hasText = rawText.trim().length >= 2;
    final hits = <RestrictionHit>[];

    // 原材料表示が無く品名だけのメニューでも目安を出すため、
    // 料理名の辞書も照合する。ここからの判定は「要確認」止まり。
    final matchedDishes = <Dish>[];
    for (final d in kDishes) {
      if (d.names.any((n) => _contains(lower, n.toLowerCase()))) {
        matchedDishes.add(d);
      }
    }

    for (final id in activeIds) {
      final r = kRestrictionById[id];
      if (r == null) continue;

      final dangerMatches = <String>[];
      for (final kw in r.dangerKeywords) {
        final k = kw.toLowerCase();
        if (_contains(lower, k) && !dangerMatches.contains(kw)) {
          dangerMatches.add(kw);
        }
      }
      final cautionMatches = <String>[];
      for (final kw in r.cautionKeywords) {
        final k = kw.toLowerCase();
        if (_contains(lower, k) && !cautionMatches.contains(kw)) {
          cautionMatches.add(kw);
        }
      }

      final dishMatches = [
        for (final d in matchedDishes)
          if (d.likelyRestrictionIds.contains(id)) d.label,
      ];

      Verdict v;
      if (dangerMatches.isNotEmpty) {
        v = Verdict.danger;
      } else if (cautionMatches.isNotEmpty || dishMatches.isNotEmpty) {
        v = Verdict.caution;
      } else {
        v = Verdict.ok;
      }
      hits.add(RestrictionHit(
        restrictionId: id,
        verdict: v,
        dangerMatches: dangerMatches,
        cautionMatches: cautionMatches,
        dishMatches: dishMatches,
      ));
    }

    // 全体判定
    Verdict overall;
    if (hits.any((h) => h.verdict == Verdict.danger)) {
      overall = Verdict.danger;
    } else if (!hasText) {
      // 文字がほとんど読めなかった → 判定不能なので要確認
      overall = Verdict.caution;
    } else if (hits.any((h) => h.verdict == Verdict.caution)) {
      overall = Verdict.caution;
    } else {
      overall = Verdict.ok;
    }

    // 表示順: danger → caution → ok
    int rank(Verdict v) => v == Verdict.danger
        ? 0
        : v == Verdict.caution
            ? 1
            : 2;
    hits.sort((a, b) => rank(a.verdict).compareTo(rank(b.verdict)));

    return ScanResult(
      rawText: rawText,
      overall: overall,
      hits: hits,
      time: now ?? DateTime.now(),
    );
  }
}
