import '../models/restriction.dart';

// ───────────────────────────────────────────────────────────────────
// 共通の成分キーワード（複数の制限で再利用）。すべて小文字。
// ラテン文字は判定時に「単語境界」で照合、CJK等は部分一致で照合する
// （matcher.dart 参照）ので、短い語でも比較的安全。
// ───────────────────────────────────────────────────────────────────

const List<String> _peanut = [
  '落花生', 'ピーナッツ', 'ピーナツ', 'らっかせい', 'ピーナッツバター',
  'peanut', 'peanuts', 'groundnut', 'arachis',
  'arachide', 'arachides', 'cacahuète', 'cacahuete', 'cacahuètes',
  'cacahuate', 'maní', 'mani', 'erdnuss', 'erdnüsse', 'amendoim',
  'arachidi', '花生', '땅콩', 'ถั่วลิสง', 'đậu phộng', 'lạc',
];

const List<String> _walnut = [
  'くるみ', 'クルミ', '胡桃',
  'walnut', 'walnuts', 'noix', 'nuez', 'nueces', 'noce', 'noci',
  'walnuss', 'walnüsse', '核桃', '호두', 'วอลนัท',
];

const List<String> _wheat = [
  '小麦', '小麦粉', 'こむぎ', '薄力粉', '強力粉', 'パン粉', '麩', 'グルテン',
  'wheat', 'flour', 'breadcrumb', 'semolina', 'durum', 'spelt', 'gluten',
  'blé', 'ble', 'farine', 'froment', 'chapelure', 'semoule',
  'trigo', 'harina', 'sémola', 'semola',
  'grano', 'frumento', 'farina', 'pangrattato',
  'weizen', 'mehl', 'weizenmehl', 'paniermehl', 'grieß', 'griess',
  '面粉', '麵粉', '밀', '밀가루', 'ข้าวสาลี', 'แป้งสาลี',
];

const List<String> _buckwheat = [
  'そば', '蕎麦', 'ソバ', 'そば粉', '蕎麦粉',
  'buckwheat', 'soba', 'sarrasin', 'trigo sarraceno', 'alforfón',
  'grano saraceno', 'buchweizen', '荞麦', '蕎麦', '메밀', 'บัควีท',
];

const List<String> _egg = [
  '卵', '玉子', 'たまご', 'タマゴ', '鶏卵', '卵白', '卵黄', 'マヨネーズ', 'エッグ',
  'egg', 'eggs', 'mayonnaise', 'mayo', 'albumin', 'omelet', 'omelette',
  'œuf', 'oeuf', 'œufs', 'oeufs', 'huevo', 'huevos', 'mayonesa', 'tortilla',
  'uovo', 'uova', 'maionese', 'frittata', 'albume',
  'ei', 'eier', 'eigelb', 'eiweiß', '蛋', '鸡蛋', '雞蛋', '蛋黄', '蛋白',
  '계란', '달걀', '마요네즈', 'ไข่',
];

const List<String> _milk = [
  '乳', '牛乳', 'ミルク', 'チーズ', 'バター', 'クリーム', 'ヨーグルト', '生クリーム',
  '練乳', '乳糖', 'カゼイン', 'ホエイ', '乳製品', '脱脂粉乳',
  'milk', 'dairy', 'cheese', 'butter', 'cream', 'yogurt', 'yoghurt',
  'lactose', 'casein', 'whey', 'ghee',
  'lait', 'fromage', 'beurre', 'crème', 'creme', 'yaourt', 'lactose', 'caséine',
  'leche', 'queso', 'mantequilla', 'crema', 'nata', 'yogur', 'lactosa', 'suero',
  'latte', 'formaggio', 'burro', 'panna', 'yogurt', 'lattosio', 'caseina',
  'milch', 'käse', 'kase', 'sahne', 'joghurt', 'laktose', 'quark', 'molke',
  '奶', '牛奶', '奶酪', '黄油', '奶油', '酸奶', '乳糖', '芝士',
  '우유', '치즈', '버터', '크림', '요거트', 'นม', 'ชีส', 'เนย',
];

const List<String> _shrimp = [
  'えび', 'エビ', '海老', '蝦',
  'shrimp', 'shrimps', 'prawn', 'prawns',
  'crevette', 'crevettes', 'gambas',
  'gamba', 'gambas', 'camarón', 'camaron', 'camarones', 'langostino',
  'gambero', 'gamberi', 'gamberetti', 'garnele', 'garnelen',
  '虾', '蝦', '虾仁', '새우', 'กุ้ง', 'tôm',
];

const List<String> _crab = [
  'かに', 'カニ', '蟹',
  'crab', 'crabs', 'crabmeat', 'crabe', 'crabes', 'tourteau',
  'cangrejo', 'cangrejos', 'jaiba', 'granchio', 'granchi',
  'krabbe', 'krabben', '螃蟹', '蟹肉', '게', '꽃게', 'ปู',
];

const List<String> _soy = [
  '大豆', 'だいず', '豆腐', '醤油', 'しょうゆ', '味噌', 'みそ', '枝豆', '湯葉', '油揚げ',
  'soy', 'soya', 'soybean', 'soybeans', 'tofu', 'soja', 'edamame', 'miso',
  'soia', 'sojabohne', '黄豆', '豆腐', '酱油', '醬油', '콩', '두부', '간장', '된장',
  'ถั่วเหลือง', 'เต้าหู้',
];

const List<String> _sesame = [
  'ごま', 'ゴマ', '胡麻', 'すりごま',
  'sesame', 'sésame', 'sesamo', 'ajonjolí', 'sesam', 'tahini', 'tahina',
  '芝麻', '참깨', 'งา',
];

// 肉（陸の動物）
const List<String> _landMeat = [
  '肉', '牛肉', '豚肉', '鶏肉', 'とり肉', '鴨', 'ラム', '羊肉', 'マトン', 'ベーコン',
  'ハム', 'ソーセージ', 'サラミ', 'レバー', 'もつ', 'ホルモン', 'ステーキ',
  'meat', 'beef', 'pork', 'chicken', 'poultry', 'lamb', 'mutton', 'duck',
  'ham', 'bacon', 'sausage', 'salami', 'steak', 'veal', 'liver',
  'viande', 'bœuf', 'boeuf', 'porc', 'poulet', 'agneau', 'jambon', 'saucisse',
  'carne', 'cerdo', 'pollo', 'ternera', 'cordero', 'jamón', 'salchicha',
  'fleisch', 'rindfleisch', 'schwein', 'schweinefleisch', 'hähnchen', 'wurst',
  'manzo', 'maiale', 'pollo', 'prosciutto', 'salsiccia',
  '肉', '牛肉', '猪肉', '豬肉', '鸡肉', '雞肉', '羊肉',
  '고기', '소고기', '쇠고기', '돼지고기', '닭고기',
  'เนื้อ', 'หมู', 'ไก่',
];

// 魚・魚介
const List<String> _fishSeafood = [
  '魚', '鮭', 'さけ', 'しゃけ', 'まぐろ', 'マグロ', 'ツナ', 'さば', 'いわし', 'あじ',
  '貝', 'いか', 'たこ', 'えび', 'かに', '魚介', 'シーフード', 'しらす', 'たら',
  'fish', 'seafood', 'tuna', 'salmon', 'anchovy', 'anchovies', 'sardine',
  'cod', 'mackerel', 'squid', 'octopus', 'clam', 'oyster', 'mussel', 'scallop',
  'shrimp', 'prawn', 'crab', 'lobster',
  'poisson', 'thon', 'saumon', 'anchois', 'fruits de mer',
  'pescado', 'pez', 'atún', 'atun', 'salmón', 'marisco', 'mariscos',
  'pesce', 'tonno', 'salmone', 'frutti di mare',
  'fisch', 'thunfisch', 'lachs', 'meeresfrüchte',
  '鱼', '魚', '海鲜', '海鮮', '金枪鱼', '三文鱼',
  '생선', '물고기', '해산물', '참치', '연어',
  'ปลา', 'อาหารทะเล', 'cá',
];

// 豚（ハラール/コーシャ用）
const List<String> _pork = [
  '豚', '豚肉', 'ぶた肉', 'ポーク', 'ベーコン', 'ハム', 'ラード', 'チャーシュー', 'ソーセージ',
  'pork', 'bacon', 'ham', 'lard', 'porc', 'cerdo', 'maiale', 'schwein',
  'schweinefleisch', 'jamón', 'jambon', 'prosciutto', 'speck', 'lardo', 'salami',
  '猪肉', '豬肉', '돼지고기', '돼지', 'หมู',
];

// アルコール
const List<String> _alcohol = [
  '酒', 'アルコール', 'ワイン', 'ビール', '日本酒', '焼酎', 'みりん', '料理酒',
  'ラム酒', 'リキュール', 'ブランデー', 'ウイスキー', 'ウォッカ', '紹興酒',
  'alcohol', 'alcoholic', 'wine', 'beer', 'sake', 'rum', 'liquor', 'liqueur',
  'brandy', 'whisky', 'whiskey', 'vodka', 'mirin', 'cooking wine', 'cider',
  'vin', 'bière', 'biere', 'cerveza', 'vino', 'birra', 'wein', 'bier',
  '啤酒', '葡萄酒', '料酒', '술', '와인', '맥주', 'เหล้า', 'เบียร์', 'ไวน์',
];

const List<String> _beef = [
  '牛肉', 'ビーフ', '牛', '仔牛', 'ステーキ', 'beef', 'bœuf', 'boeuf',
  'carne de res', 'ternera', 'manzo', 'rind', 'rindfleisch', 'veal',
  '牛肉', '소고기', '쇠고기', 'เนื้อวัว',
];

const List<String> _gelatin = [
  'ゼラチン', 'gelatin', 'gelatine', 'gélatine', 'gelatina', '明胶', '젤라틴',
];

const List<String> _honey = [
  '蜂蜜', 'はちみつ', 'ハチミツ', 'honey', 'miel', 'miele', 'honig', '蜂蜜', '꿀',
];

// グルテンを含む穀物
const List<String> _glutenGrains = [
  ..._wheat,
  'パン', '麺', 'ラーメン', 'うどん', 'パスタ', '大麦', 'ライ麦', 'オーツ麦', '麦芽',
  'bread', 'pasta', 'noodle', 'noodles', 'barley', 'rye', 'malt', 'couscous',
  'pain', 'pâtes', 'pates', 'orge', 'seigle',
  'pan', 'cebada', 'centeno', 'brot', 'nudeln', 'gerste', 'roggen',
  'pane', 'orzo', 'segale', '面包', '面条', '麵', '大麦', '黑麦',
  '빵', '면', '보리', 'ขนมปัง',
];

// 木の実（ナッツ類）
const List<String> _treeNuts = [
  'アーモンド', 'カシューナッツ', 'カシュー', 'ヘーゼルナッツ', 'ピスタチオ',
  'マカダミア', 'ピーカン', 'ペカン', 'ブラジルナッツ', '松の実', 'ナッツ', '木の実',
  'almond', 'almonds', 'cashew', 'cashews', 'hazelnut', 'pistachio',
  'macadamia', 'pecan', 'brazil nut', 'pine nut', 'nut', 'nuts',
  'amande', 'noisette', 'pistache', 'noix de cajou',
  'almendra', 'avellana', 'pistacho', 'anacardo',
  'mandel', 'haselnuss', 'mandorla', 'nocciola',
  '杏仁', '腰果', '榛子', '开心果', '坚果',
  '아몬드', '캐슈넛', '헤이즐넛', '피스타치오', '견과',
];

// ───────────────────────────────────────────────────────────────────
// 制限カタログ
// ───────────────────────────────────────────────────────────────────

const List<Restriction> kRestrictions = [
  // ── 特定原材料（表示義務8品目）アレルギー ──
  Restriction(
    id: 'peanut',
    label: '落花生（ピーナッツ）',
    category: RCategory.allergy,
    emoji: '🥜',
    note: '表示義務8品目',
    dangerKeywords: _peanut,
  ),
  Restriction(
    id: 'walnut',
    label: 'くるみ',
    category: RCategory.allergy,
    emoji: '🌰',
    note: '表示義務8品目',
    dangerKeywords: _walnut,
  ),
  Restriction(
    id: 'wheat',
    label: '小麦',
    category: RCategory.allergy,
    emoji: '🌾',
    note: '表示義務8品目',
    dangerKeywords: _wheat,
    cautionKeywords: ['醤油', 'soy sauce', '麦', 'malt', 'seasoning'],
  ),
  Restriction(
    id: 'buckwheat',
    label: 'そば',
    category: RCategory.allergy,
    emoji: '🍜',
    note: '表示義務8品目',
    dangerKeywords: _buckwheat,
  ),
  Restriction(
    id: 'egg',
    label: '卵',
    category: RCategory.allergy,
    emoji: '🥚',
    note: '表示義務8品目',
    dangerKeywords: _egg,
  ),
  Restriction(
    id: 'milk',
    label: '乳',
    category: RCategory.allergy,
    emoji: '🥛',
    note: '表示義務8品目',
    dangerKeywords: _milk,
  ),
  Restriction(
    id: 'shrimp',
    label: 'えび',
    category: RCategory.allergy,
    emoji: '🦐',
    note: '表示義務8品目',
    dangerKeywords: _shrimp,
  ),
  Restriction(
    id: 'crab',
    label: 'かに',
    category: RCategory.allergy,
    emoji: '🦀',
    note: '表示義務8品目',
    dangerKeywords: _crab,
  ),

  // ── 表示推奨20品目（主要なもの） ──
  Restriction(
    id: 'soy',
    label: '大豆',
    category: RCategory.allergy,
    emoji: '🫘',
    note: '表示推奨',
    dangerKeywords: _soy,
  ),
  Restriction(
    id: 'sesame',
    label: 'ごま',
    category: RCategory.allergy,
    emoji: '🌿',
    note: '表示推奨',
    dangerKeywords: _sesame,
  ),
  Restriction(
    id: 'treenuts',
    label: 'ナッツ類（木の実）',
    category: RCategory.allergy,
    emoji: '🥥',
    note: 'アーモンド・カシュー等',
    dangerKeywords: _treeNuts,
  ),
  Restriction(
    id: 'beef_allergy',
    label: '牛肉',
    category: RCategory.allergy,
    emoji: '🐄',
    note: '表示推奨',
    dangerKeywords: _beef,
  ),
  Restriction(
    id: 'pork_allergy',
    label: '豚肉',
    category: RCategory.allergy,
    emoji: '🐖',
    note: '表示推奨',
    dangerKeywords: _pork,
  ),
  Restriction(
    id: 'chicken_allergy',
    label: '鶏肉',
    category: RCategory.allergy,
    emoji: '🐔',
    note: '表示推奨',
    dangerKeywords: [
      '鶏肉', 'とり肉', 'チキン', '鶏', 'chicken', 'poulet', 'pollo', 'huhn',
      'hähnchen', '鸡肉', '雞肉', '닭고기', 'ไก่',
    ],
  ),
  Restriction(
    id: 'salmon',
    label: 'さけ（鮭）',
    category: RCategory.allergy,
    emoji: '🐟',
    note: '表示推奨',
    dangerKeywords: [
      'さけ', 'サケ', '鮭', 'しゃけ', 'サーモン', 'salmon', 'saumon', 'salmón',
      'salmone', 'lachs', '三文鱼', '연어', 'แซลมอน',
    ],
  ),
  Restriction(
    id: 'mackerel',
    label: 'さば（鯖）',
    category: RCategory.allergy,
    emoji: '🐟',
    note: '表示推奨',
    dangerKeywords: [
      'さば', 'サバ', '鯖', 'mackerel', 'maquereau', 'caballa', 'sgombro',
      'makrele', '鲭鱼', '고등어',
    ],
  ),
  Restriction(
    id: 'squid',
    label: 'いか',
    category: RCategory.allergy,
    emoji: '🦑',
    note: '表示推奨',
    dangerKeywords: [
      'いか', 'イカ', '烏賊', 'squid', 'calamari', 'calamar', 'calmar',
      'tintenfisch', 'totano', '鱿鱼', '墨鱼', '오징어', 'ปลาหมึก',
    ],
  ),
  Restriction(
    id: 'kiwi',
    label: 'キウイ',
    category: RCategory.allergy,
    emoji: '🥝',
    note: '表示推奨',
    dangerKeywords: ['キウイ', 'kiwi', '奇异果', '猕猴桃', '키위'],
  ),
  Restriction(
    id: 'orange',
    label: 'オレンジ',
    category: RCategory.allergy,
    emoji: '🍊',
    note: '表示推奨',
    dangerKeywords: [
      'オレンジ', 'orange', 'naranja', 'arancia', '橙', '橙子', '오렌지',
    ],
  ),
  Restriction(
    id: 'peach',
    label: 'もも（桃）',
    category: RCategory.allergy,
    emoji: '🍑',
    note: '表示推奨',
    dangerKeywords: [
      'もも', 'モモ', '桃', 'peach', 'pêche', 'peche', 'melocotón', 'durazno',
      'pesca', 'pfirsich', '桃子', '복숭아',
    ],
  ),
  Restriction(
    id: 'apple',
    label: 'りんご',
    category: RCategory.allergy,
    emoji: '🍎',
    note: '表示推奨',
    dangerKeywords: [
      'りんご', 'リンゴ', '林檎', 'apple', 'pomme', 'manzana', 'mela', 'apfel',
      '苹果', '蘋果', '사과', 'แอปเปิล',
    ],
  ),
  Restriction(
    id: 'banana',
    label: 'バナナ',
    category: RCategory.allergy,
    emoji: '🍌',
    note: '表示推奨',
    dangerKeywords: [
      'バナナ', 'banana', 'banane', 'plátano', 'platano', '香蕉', '바나나', 'กล้วย',
    ],
  ),
  Restriction(
    id: 'gelatin',
    label: 'ゼラチン',
    category: RCategory.allergy,
    emoji: '🍮',
    note: '表示推奨',
    dangerKeywords: _gelatin,
  ),

  // ── 食事スタイル ──
  Restriction(
    id: 'vegan',
    label: 'ヴィーガン',
    category: RCategory.diet,
    emoji: '🌱',
    note: '動物性食品すべて不可',
    dangerKeywords: [
      ..._landMeat, ..._fishSeafood, ..._egg, ..._milk, ..._honey, ..._gelatin,
      'ラード', 'lard', 'バター',
    ],
    cautionKeywords: [
      'だし', 'ブイヨン', 'dashi', 'broth', 'stock', 'bouillon', 'fond',
      'エキス', 'extract', '魚醤', 'fish sauce', 'ナンプラー', 'オイスター',
      'oyster sauce', '鰹', 'かつお', 'consommé', 'consomme',
    ],
  ),
  Restriction(
    id: 'vegetarian',
    label: 'ベジタリアン',
    category: RCategory.diet,
    emoji: '🥗',
    note: '肉・魚は不可（卵乳は可）',
    dangerKeywords: [
      ..._landMeat, ..._fishSeafood, ..._gelatin, 'ラード', 'lard',
    ],
    cautionKeywords: [
      'だし', 'ブイヨン', 'dashi', 'broth', 'stock', 'bouillon', 'fond',
      '魚醤', 'fish sauce', 'ナンプラー', 'オイスター', 'oyster sauce',
      '鰹', 'かつお', 'consommé', 'consomme', 'rennet', 'レンネット',
    ],
  ),
  Restriction(
    id: 'pescatarian',
    label: 'ペスカタリアン',
    category: RCategory.diet,
    emoji: '🐠',
    note: '肉は不可（魚は可）',
    dangerKeywords: [..._landMeat],
  ),

  // ── 宗教・信条 ──
  Restriction(
    id: 'halal',
    label: 'ハラール',
    category: RCategory.religion,
    emoji: '☪️',
    note: '豚・アルコール不可',
    dangerKeywords: [..._pork, ..._alcohol, ..._gelatin],
    cautionKeywords: [
      'だし', 'ブイヨン', 'broth', 'stock', 'エキス', 'extract', 'みりん',
      'ゼラチン', 'rennet', 'enzyme', '酵素', 'shortening', 'ショートニング',
    ],
  ),
  Restriction(
    id: 'kosher',
    label: 'コーシャ',
    category: RCategory.religion,
    emoji: '✡️',
    note: '豚・甲殻類・貝不可',
    dangerKeywords: [
      ..._pork, ..._shrimp, ..._crab,
      '貝', 'lobster', 'clam', 'oyster', 'mussel', 'scallop', 'octopus',
      'squid', 'いか', 'たこ', 'ロブスター', '蛤', '牡蛎', '굴', '조개',
    ],
  ),
  Restriction(
    id: 'no_beef',
    label: '牛肉不可（ヒンドゥー等）',
    category: RCategory.religion,
    emoji: '🐮',
    note: '牛肉を食べない',
    dangerKeywords: [..._beef],
    cautionKeywords: ['ゼラチン', 'gelatin', 'ブイヨン', 'broth', 'タロー', 'tallow'],
  ),

  // ── その他 ──
  Restriction(
    id: 'gluten_free',
    label: 'グルテンフリー',
    category: RCategory.other,
    emoji: '🚫🌾',
    note: '小麦・大麦・ライ麦不可',
    dangerKeywords: [..._glutenGrains],
    cautionKeywords: [
      '醤油', 'soy sauce', 'しょうゆ', 'malt', '麦芽', 'seasoning', '調味料',
      'sauce', 'ソース', 'oats', 'オーツ',
    ],
  ),
  Restriction(
    id: 'no_dairy',
    label: '乳製品不可（乳糖不耐）',
    category: RCategory.other,
    emoji: '🥛',
    note: '乳製品を避ける',
    dangerKeywords: [..._milk],
  ),
  Restriction(
    id: 'no_alcohol',
    label: 'アルコール不可',
    category: RCategory.other,
    emoji: '🚷',
    note: 'お酒・料理酒を避ける',
    dangerKeywords: [..._alcohol],
    cautionKeywords: ['みりん', 'mirin', 'vanilla extract', 'バニラエッセンス', '粕'],
  ),
];

/// id から制限を引く。
final Map<String, Restriction> kRestrictionById = {
  for (final r in kRestrictions) r.id: r,
};
