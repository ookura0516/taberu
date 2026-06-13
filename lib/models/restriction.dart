/// 食事制限の区分。
enum RCategory {
  allergy, // アレルギー
  diet, // 食事様式（ヴィーガン等）
  religion, // 宗教
  other, // その他（グルテンフリー等）
}

extension RCategoryX on RCategory {
  String get label {
    switch (this) {
      case RCategory.allergy:
        return 'アレルギー';
      case RCategory.diet:
        return '食事スタイル';
      case RCategory.religion:
        return '宗教・信条';
      case RCategory.other:
        return 'その他';
    }
  }
}

/// 一つの食事制限の定義。
///
/// [dangerKeywords] / [cautionKeywords] はメニューやパッケージのテキストに
/// 含まれていたら「危険／要確認」と判定するための多言語キーワード集。
/// すべて小文字・前後空白なしで保持し、判定時は部分一致で照合する。
class Restriction {
  final String id;
  final String label; // 日本語表示名
  final RCategory category;
  final String emoji;
  final String note; // 補足説明
  final List<String> dangerKeywords;
  final List<String> cautionKeywords;

  const Restriction({
    required this.id,
    required this.label,
    required this.category,
    required this.emoji,
    this.note = '',
    this.dangerKeywords = const [],
    this.cautionKeywords = const [],
  });
}
