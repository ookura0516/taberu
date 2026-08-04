/// 判定区分。
enum Verdict {
  danger, // 危険（制限に反する成分を検出）
  caution, // 要確認（隠れ成分の可能性／文字が読めない等）
  ok, // 検出されず（ただし保証ではない）
}

/// 制限ごとの判定結果。
class RestrictionHit {
  final String restrictionId;
  final Verdict verdict;
  final List<String> dangerMatches; // 一致した危険キーワード
  final List<String> cautionMatches; // 一致した注意キーワード

  /// 料理名から推定した根拠（例: カルボナーラ）。
  /// レシピは店ごとに違うので、ここが理由の場合は必ず「要確認」止まりにする。
  final List<String> dishMatches;

  const RestrictionHit({
    required this.restrictionId,
    required this.verdict,
    this.dangerMatches = const [],
    this.cautionMatches = const [],
    this.dishMatches = const [],
  });

  /// 成分の記載ではなく、料理名だけから推定した判定か。
  bool get isDishOnly =>
      dishMatches.isNotEmpty && dangerMatches.isEmpty && cautionMatches.isEmpty;
}

/// スキャン全体の判定結果。
class ScanResult {
  final String rawText; // OCRで読み取ったテキスト
  final Verdict overall; // 全体判定
  final List<RestrictionHit> hits; // アクティブな制限ごとの結果
  final DateTime time;

  const ScanResult({
    required this.rawText,
    required this.overall,
    required this.hits,
    required this.time,
  });

  List<RestrictionHit> get dangerHits =>
      hits.where((h) => h.verdict == Verdict.danger).toList();
  List<RestrictionHit> get cautionHits =>
      hits.where((h) => h.verdict == Verdict.caution).toList();
}
