// ───────────────────────────────────────────────────────────────────
// 料理名の辞書。
//
// 原材料表示のない「メニューの品名だけ」の場面（レストラン・屋台）でも
// 目安を出すための辞書。レシピは店ごとに違うので、ここから出す判定は
// **必ず「要確認」止まり**にする（matcher 参照）。断定はしない。
// ───────────────────────────────────────────────────────────────────

class Dish {
  const Dish({
    required this.id,
    required this.names,
    required this.likelyRestrictionIds,
  });

  /// 表示用の代表名（names の先頭）。
  final String id;

  /// 各国語の呼び名（すべて小文字で書く）。
  final List<String> names;

  /// その料理に入っていることが多い制限ID（restrictions_catalog の id）。
  final List<String> likelyRestrictionIds;

  String get label => names.first;
}

const List<Dish> kDishes = [
  Dish(
    id: 'carbonara',
    names: ['carbonara', 'カルボナーラ', 'カルボナーラ', 'spaghetti alla carbonara'],
    likelyRestrictionIds: ['egg', 'milk', 'wheat', 'pork_allergy'],
  ),
  Dish(
    id: 'pad_thai',
    names: ['pad thai', 'phad thai', 'パッタイ', 'ผัดไทย'],
    likelyRestrictionIds: ['peanut', 'egg', 'shrimp', 'soy'],
  ),
  Dish(
    id: 'tempura',
    names: ['tempura', '天ぷら', 'てんぷら', 'テンプラ'],
    likelyRestrictionIds: ['wheat', 'egg', 'shrimp'],
  ),
  Dish(
    id: 'tonkatsu',
    names: ['tonkatsu', 'とんかつ', 'トンカツ', '豚カツ', '豚かつ'],
    likelyRestrictionIds: ['wheat', 'egg', 'pork_allergy'],
  ),
  Dish(
    id: 'okonomiyaki',
    names: ['okonomiyaki', 'お好み焼き', 'お好み焼', 'おこのみやき'],
    likelyRestrictionIds: ['wheat', 'egg', 'squid', 'pork_allergy'],
  ),
  Dish(
    id: 'ramen',
    names: ['ramen', 'ラーメン', '拉麺', '中華そば'],
    likelyRestrictionIds: ['wheat', 'egg', 'soy', 'pork_allergy'],
  ),
  Dish(
    id: 'gyoza',
    names: ['gyoza', 'jiaozi', '餃子', 'ぎょうざ', 'ギョウザ'],
    likelyRestrictionIds: ['wheat', 'soy', 'pork_allergy'],
  ),
  Dish(
    id: 'takoyaki',
    names: ['takoyaki', 'たこ焼き', 'たこ焼', 'タコヤキ'],
    likelyRestrictionIds: ['wheat', 'egg', 'squid'],
  ),
  Dish(
    id: 'tiramisu',
    names: ['tiramisu', 'ティラミス', 'tiramisù'],
    likelyRestrictionIds: ['egg', 'milk', 'wheat'],
  ),
  Dish(
    id: 'quiche',
    names: ['quiche', 'キッシュ', 'quiche lorraine'],
    likelyRestrictionIds: ['egg', 'milk', 'wheat', 'pork_allergy'],
  ),
  Dish(
    id: 'pesto',
    names: ['pesto', 'ペスト', 'ジェノベーゼ', 'pesto genovese'],
    likelyRestrictionIds: ['treenuts', 'milk'],
  ),
  Dish(
    id: 'satay',
    names: ['satay', 'sate', 'サテ', 'サテー'],
    likelyRestrictionIds: ['peanut', 'soy'],
  ),
  Dish(
    id: 'gado_gado',
    names: ['gado-gado', 'gado gado', 'ガドガド'],
    likelyRestrictionIds: ['peanut', 'egg'],
  ),
  Dish(
    id: 'caesar_salad',
    names: ['caesar salad', 'シーザーサラダ', 'ensalada césar'],
    likelyRestrictionIds: ['egg', 'milk', 'wheat'],
  ),
  Dish(
    id: 'paella',
    names: ['paella', 'パエリア', 'パエージャ'],
    likelyRestrictionIds: ['shrimp', 'squid', 'crab'],
  ),
  Dish(
    id: 'bouillabaisse',
    names: ['bouillabaisse', 'ブイヤベース'],
    likelyRestrictionIds: ['shrimp', 'crab', 'squid'],
  ),
  Dish(
    id: 'croissant',
    names: ['croissant', 'クロワッサン'],
    likelyRestrictionIds: ['wheat', 'milk'],
  ),
  Dish(
    id: 'pancake',
    names: ['pancake', 'pancakes', 'パンケーキ', 'ホットケーキ', 'crêpe', 'crepe', 'クレープ'],
    likelyRestrictionIds: ['wheat', 'egg', 'milk'],
  ),
  Dish(
    id: 'schnitzel',
    names: ['schnitzel', 'wiener schnitzel', 'シュニッツェル'],
    likelyRestrictionIds: ['wheat', 'egg'],
  ),
  Dish(
    id: 'bibimbap',
    names: ['bibimbap', 'ビビンバ', '비빔밥'],
    likelyRestrictionIds: ['egg', 'sesame', 'soy'],
  ),
  Dish(
    id: 'tom_yum',
    names: ['tom yum', 'トムヤムクン', 'ต้มยำกุ้ง'],
    likelyRestrictionIds: ['shrimp'],
  ),
  Dish(
    id: 'pho',
    names: ['pho', 'phở', 'フォー'],
    likelyRestrictionIds: ['soy', 'beef_allergy'],
  ),
  Dish(
    id: 'curry_rice',
    names: ['curry rice', 'カレーライス', 'カレー'],
    likelyRestrictionIds: ['wheat', 'milk', 'soy'],
  ),
  Dish(
    id: 'gelato',
    names: ['gelato', 'ice cream', 'アイスクリーム', 'ジェラート', 'glace'],
    likelyRestrictionIds: ['milk', 'egg'],
  ),
  Dish(
    id: 'omelette',
    names: ['omelette', 'omelet', 'オムレツ', 'オムライス', 'tortilla española'],
    likelyRestrictionIds: ['egg', 'milk'],
  ),
];

/// 制限ID -> その制限を含みやすい料理（照合結果の説明に使う）。
final Map<String, List<Dish>> kDishesByRestriction = () {
  final map = <String, List<Dish>>{};
  for (final d in kDishes) {
    for (final id in d.likelyRestrictionIds) {
      (map[id] ??= []).add(d);
    }
  }
  return map;
}();
