import 'scan_result.dart';

/// 「また食べたい」と星を付けた1件（セーフリスト）。
///
/// 履歴は30件で流れていくので、これは別に持って消えないようにする。
/// 食の制限は一生ものでリピートが多く、自分だけの安全データベースが資産になる。
class SafeItem {
  const SafeItem({
    required this.id,
    required this.name,
    required this.verdict,
    required this.savedAt,
    this.store = '',
    this.note = '',
    this.restrictionIds = const [],
  });

  /// 保存時刻ベースの一意ID。
  final String id;

  /// 商品名・料理名（ユーザーが付ける。既定はスキャン文字列の先頭行）。
  final String name;

  /// 保存した時点の判定。あとから制限を足すと変わりうるので参考値。
  final Verdict verdict;

  final DateTime savedAt;

  /// 店名・買った場所。
  final String store;

  /// ひとことメモ（「ソース抜きで頼む」など）。
  final String note;

  /// 保存した時点で有効だった制限。
  final List<String> restrictionIds;

  SafeItem copyWith({String? name, String? store, String? note}) => SafeItem(
        id: id,
        name: name ?? this.name,
        verdict: verdict,
        savedAt: savedAt,
        store: store ?? this.store,
        note: note ?? this.note,
        restrictionIds: restrictionIds,
      );

  /// 検索対象（名前＋店＋メモ）。
  String get haystack => '$name $store $note'.toLowerCase();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'v': verdict.index,
        'at': savedAt.millisecondsSinceEpoch,
        'store': store,
        'note': note,
        'r': restrictionIds,
      };

  factory SafeItem.fromJson(Map<String, dynamic> j) => SafeItem(
        id: j['id'] as String? ?? '',
        name: j['name'] as String? ?? '',
        verdict: Verdict.values[(j['v'] as int? ?? Verdict.ok.index)
            .clamp(0, Verdict.values.length - 1)],
        savedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int? ?? 0),
        store: j['store'] as String? ?? '',
        note: j['note'] as String? ?? '',
        restrictionIds:
            ((j['r'] as List<dynamic>?) ?? const []).map((e) => '$e').toList(),
      );
}

/// スキャン結果から、セーフリストの既定の名前を作る。
///
/// OCR のテキストは改行だらけなので、意味のありそうな最初の行を採る。
String defaultSafeName(String rawText) {
  for (final line in rawText.split('\n')) {
    final t = line.trim();
    // 1文字だけの行や記号だけの行は名前にならない。
    if (t.length >= 2) return t.length > 40 ? t.substring(0, 40) : t;
  }
  return '名前のない記録';
}

/// 検索語でセーフリストを絞る。空なら全件（保存が新しい順）。
List<SafeItem> filterSafeItems(List<SafeItem> items, String query) {
  final q = query.trim().toLowerCase();
  final list = q.isEmpty
      ? List<SafeItem>.from(items)
      : items.where((e) => e.haystack.contains(q)).toList();
  list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
  return list;
}
