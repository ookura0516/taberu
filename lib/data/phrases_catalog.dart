import '../models/restriction.dart';
import 'restrictions_catalog.dart';

/// 店員に見せる「確認フレーズカード」を生成するための言語パック。
///
/// - [nouns]    : アレルギー食材の名詞（その言語）。導入文と組み合わせて使う。
/// - [sentences]: ヴィーガン／ハラール等は名詞より全文の方が伝わるので全文で持つ。
/// 欠けている語は英語パックにフォールバックする。
class PhraseLang {
  final String code;
  final String name; // 日本語での言語名
  final String flag;
  final String allergyIntro; // 例: "I have food allergies to:"
  final String containsQ; // 例: "Does this dish contain any of them?"
  final String thanks;

  /// 検出した成分名を差し込む質問テンプレート。`{item}` を成分名で置換する。
  /// 例: 'Does this contain "{item}"?'。空なら英語にフォールバックする。
  final String containsItemQ;
  final Map<String, String> sentences; // 制限id -> 全文
  final Map<String, String> nouns; // 制限id -> 名詞

  const PhraseLang({
    required this.code,
    required this.name,
    required this.flag,
    required this.allergyIntro,
    required this.containsQ,
    required this.thanks,
    this.containsItemQ = '',
    this.sentences = const {},
    this.nouns = const {},
  });
}

const PhraseLang _en = PhraseLang(
  code: 'en',
  name: '英語',
  flag: '🇬🇧',
  allergyIntro: 'I have a food allergy. I cannot eat:',
  containsQ: 'Does this dish contain any of these?',
  thanks: 'Thank you very much for your help.',
  containsItemQ: 'Does this contain "{item}"?',
  sentences: {
    'vegan':
        'I am vegan. I cannot eat any animal products: no meat, fish, eggs, dairy, or honey.',
    'vegetarian':
        'I am vegetarian. I cannot eat meat or fish (including broth and fish sauce).',
    'pescatarian': 'I do not eat meat, but I can eat fish and seafood.',
    'halal':
        'I only eat halal food. No pork and no alcohol, please.',
    'kosher':
        'I keep kosher. No pork, no shellfish, and no mixing meat with dairy.',
    'no_beef': 'I do not eat beef.',
    'gluten_free':
        'I cannot eat gluten: no wheat, barley, or rye (bread, pasta, soy sauce, etc.).',
    'no_dairy': 'I cannot eat dairy products (milk, cheese, butter, cream).',
    'no_alcohol': 'I cannot have any alcohol, including in cooking.',
  },
  nouns: {
    'peanut': 'peanuts',
    'walnut': 'walnuts',
    'treenuts': 'tree nuts (almond, cashew, etc.)',
    'wheat': 'wheat',
    'buckwheat': 'buckwheat',
    'egg': 'eggs',
    'milk': 'milk / dairy',
    'shrimp': 'shrimp',
    'crab': 'crab',
    'soy': 'soy',
    'sesame': 'sesame',
    'beef_allergy': 'beef',
    'pork_allergy': 'pork',
    'chicken_allergy': 'chicken',
    'salmon': 'salmon',
    'mackerel': 'mackerel',
    'squid': 'squid',
    'kiwi': 'kiwi',
    'orange': 'orange',
    'peach': 'peach',
    'apple': 'apple',
    'banana': 'banana',
    'gelatin': 'gelatin',
  },
);

const PhraseLang _zh = PhraseLang(
  code: 'zh',
  name: '中国語',
  flag: '🇨🇳',
  allergyIntro: '我有食物过敏，不能吃：',
  containsQ: '请问这道菜里含有这些成分吗？',
  thanks: '非常感谢您的帮助。',
  containsItemQ: '请问这里面有“{item}”吗？',
  sentences: {
    'vegan': '我吃纯素，不能吃任何动物性食品：肉、鱼、蛋、奶和蜂蜜都不行。',
    'vegetarian': '我吃素，不能吃肉和鱼（包括高汤和鱼露）。',
    'pescatarian': '我不吃肉，但可以吃鱼和海鲜。',
    'halal': '我只吃清真食品，请不要有猪肉和酒精。',
    'kosher': '我守洁食，不吃猪肉和贝类海鲜，肉和奶不能混。',
    'no_beef': '我不吃牛肉。',
    'gluten_free': '我不能吃麸质：不能有小麦、大麦、黑麦（面包、面条、酱油等）。',
    'no_dairy': '我不能吃乳制品（牛奶、奶酪、黄油、奶油）。',
    'no_alcohol': '我不能摄入任何酒精，包括用于烹饪的。',
  },
  nouns: {
    'peanut': '花生', 'walnut': '核桃', 'treenuts': '坚果（杏仁、腰果等）',
    'wheat': '小麦', 'buckwheat': '荞麦', 'egg': '鸡蛋', 'milk': '牛奶/乳制品',
    'shrimp': '虾', 'crab': '螃蟹', 'soy': '大豆', 'sesame': '芝麻',
    'beef_allergy': '牛肉', 'pork_allergy': '猪肉', 'chicken_allergy': '鸡肉',
    'salmon': '三文鱼', 'mackerel': '鲭鱼', 'squid': '鱿鱼', 'kiwi': '猕猴桃',
    'orange': '橙子', 'peach': '桃子', 'apple': '苹果', 'banana': '香蕉',
    'gelatin': '明胶',
  },
);

const PhraseLang _ko = PhraseLang(
  code: 'ko',
  name: '韓国語',
  flag: '🇰🇷',
  allergyIntro: '저는 음식 알레르기가 있어요. 다음을 먹을 수 없어요:',
  containsQ: '이 음식에 이 재료가 들어 있나요?',
  thanks: '도와주셔서 정말 감사합니다.',
  containsItemQ: '여기에 "{item}"이(가) 들어 있나요?',
  sentences: {
    'vegan': '저는 비건이에요. 고기, 생선, 계란, 유제품, 꿀 등 동물성 식품은 못 먹어요.',
    'vegetarian': '저는 채식주의자예요. 고기와 생선(육수, 액젓 포함)을 못 먹어요.',
    'pescatarian': '저는 고기는 안 먹지만 생선과 해산물은 먹어요.',
    'halal': '저는 할랄 음식만 먹어요. 돼지고기와 술은 빼 주세요.',
    'kosher': '저는 코셔를 지켜요. 돼지고기와 조개·갑각류는 못 먹어요.',
    'no_beef': '저는 소고기를 안 먹어요.',
    'gluten_free': '저는 글루텐을 못 먹어요. 밀, 보리, 호밀(빵, 면, 간장 등)은 안 돼요.',
    'no_dairy': '저는 유제품(우유, 치즈, 버터, 크림)을 못 먹어요.',
    'no_alcohol': '요리에 들어가는 것도 포함해 술은 못 먹어요.',
  },
  nouns: {
    'peanut': '땅콩', 'walnut': '호두', 'treenuts': '견과류(아몬드, 캐슈넛 등)',
    'wheat': '밀', 'buckwheat': '메밀', 'egg': '계란', 'milk': '우유/유제품',
    'shrimp': '새우', 'crab': '게', 'soy': '콩', 'sesame': '참깨',
    'beef_allergy': '소고기', 'pork_allergy': '돼지고기', 'chicken_allergy': '닭고기',
    'salmon': '연어', 'mackerel': '고등어', 'squid': '오징어', 'kiwi': '키위',
    'orange': '오렌지', 'peach': '복숭아', 'apple': '사과', 'banana': '바나나',
    'gelatin': '젤라틴',
  },
);

const PhraseLang _fr = PhraseLang(
  code: 'fr',
  name: 'フランス語',
  flag: '🇫🇷',
  allergyIntro: "J'ai une allergie alimentaire. Je ne peux pas manger :",
  containsQ: 'Ce plat contient-il un de ces ingrédients ?',
  thanks: 'Merci beaucoup de votre aide.',
  containsItemQ: 'Est-ce que cela contient « {item} » ?',
  sentences: {
    'vegan':
        "Je suis végane. Je ne mange aucun produit animal : ni viande, ni poisson, ni œufs, ni produits laitiers, ni miel.",
    'vegetarian':
        'Je suis végétarien(ne). Je ne mange ni viande ni poisson (y compris bouillon et sauce de poisson).',
    'pescatarian':
        'Je ne mange pas de viande, mais je mange du poisson et des fruits de mer.',
    'halal': 'Je mange uniquement halal. Sans porc et sans alcool, svp.',
    'kosher':
        'Je mange casher : pas de porc, pas de fruits de mer, et pas de mélange viande-lait.',
    'no_beef': 'Je ne mange pas de bœuf.',
    'gluten_free':
        'Je ne peux pas manger de gluten : ni blé, ni orge, ni seigle (pain, pâtes, sauce soja…).',
    'no_dairy':
        'Je ne peux pas manger de produits laitiers (lait, fromage, beurre, crème).',
    'no_alcohol':
        "Je ne peux pas consommer d'alcool, même en cuisine.",
  },
  nouns: {
    'peanut': 'arachides (cacahuètes)', 'walnut': 'noix',
    'treenuts': 'fruits à coque (amande, noix de cajou…)', 'wheat': 'blé',
    'buckwheat': 'sarrasin', 'egg': 'œufs', 'milk': 'lait / produits laitiers',
    'shrimp': 'crevettes', 'crab': 'crabe', 'soy': 'soja', 'sesame': 'sésame',
    'beef_allergy': 'bœuf', 'pork_allergy': 'porc', 'chicken_allergy': 'poulet',
    'salmon': 'saumon', 'mackerel': 'maquereau', 'squid': 'calamar',
    'kiwi': 'kiwi', 'orange': 'orange', 'peach': 'pêche', 'apple': 'pomme',
    'banana': 'banane', 'gelatin': 'gélatine',
  },
);

const PhraseLang _es = PhraseLang(
  code: 'es',
  name: 'スペイン語',
  flag: '🇪🇸',
  allergyIntro: 'Tengo alergia alimentaria. No puedo comer:',
  containsQ: '¿Este plato contiene alguno de estos ingredientes?',
  thanks: 'Muchas gracias por su ayuda.',
  containsItemQ: '¿Esto contiene "{item}"?',
  sentences: {
    'vegan':
        'Soy vegano/a. No como ningún producto animal: ni carne, ni pescado, ni huevos, ni lácteos, ni miel.',
    'vegetarian':
        'Soy vegetariano/a. No como carne ni pescado (incluidos caldo y salsa de pescado).',
    'pescatarian': 'No como carne, pero sí pescado y marisco.',
    'halal': 'Solo como comida halal. Sin cerdo y sin alcohol, por favor.',
    'kosher':
        'Como kosher: sin cerdo, sin marisco y sin mezclar carne con lácteos.',
    'no_beef': 'No como carne de res (ternera).',
    'gluten_free':
        'No puedo comer gluten: ni trigo, ni cebada, ni centeno (pan, pasta, salsa de soja…).',
    'no_dairy':
        'No puedo comer lácteos (leche, queso, mantequilla, nata).',
    'no_alcohol': 'No puedo tomar alcohol, ni siquiera en la cocina.',
  },
  nouns: {
    'peanut': 'cacahuetes (maní)', 'walnut': 'nueces',
    'treenuts': 'frutos secos (almendra, anacardo…)', 'wheat': 'trigo',
    'buckwheat': 'trigo sarraceno', 'egg': 'huevos',
    'milk': 'leche / lácteos', 'shrimp': 'gambas', 'crab': 'cangrejo',
    'soy': 'soja', 'sesame': 'sésamo', 'beef_allergy': 'ternera',
    'pork_allergy': 'cerdo', 'chicken_allergy': 'pollo', 'salmon': 'salmón',
    'mackerel': 'caballa', 'squid': 'calamar', 'kiwi': 'kiwi',
    'orange': 'naranja', 'peach': 'melocotón', 'apple': 'manzana',
    'banana': 'plátano', 'gelatin': 'gelatina',
  },
);

const PhraseLang _it = PhraseLang(
  code: 'it',
  name: 'イタリア語',
  flag: '🇮🇹',
  allergyIntro: 'Ho un\'allergia alimentare. Non posso mangiare:',
  containsQ: 'Questo piatto contiene uno di questi ingredienti?',
  thanks: 'Grazie mille per l\'aiuto.',
  containsItemQ: 'Questo contiene "{item}"?',
  sentences: {
    'vegan':
        'Sono vegano/a. Non mangio prodotti animali: né carne, né pesce, né uova, né latticini, né miele.',
    'vegetarian':
        'Sono vegetariano/a. Non mangio carne né pesce (compresi brodo e salsa di pesce).',
    'pescatarian': 'Non mangio carne, ma mangio pesce e frutti di mare.',
    'halal': 'Mangio solo cibo halal. Senza maiale e senza alcol, per favore.',
    'kosher':
        'Mangio kosher: niente maiale, niente crostacei, e non mescolo carne e latte.',
    'no_beef': 'Non mangio carne di manzo.',
    'gluten_free':
        'Non posso mangiare glutine: né grano, né orzo, né segale (pane, pasta, salsa di soia…).',
    'no_dairy':
        'Non posso mangiare latticini (latte, formaggio, burro, panna).',
    'no_alcohol': 'Non posso assumere alcol, nemmeno in cucina.',
  },
  nouns: {
    'peanut': 'arachidi', 'walnut': 'noci',
    'treenuts': 'frutta a guscio (mandorle, anacardi…)', 'wheat': 'grano',
    'buckwheat': 'grano saraceno', 'egg': 'uova',
    'milk': 'latte / latticini', 'shrimp': 'gamberi', 'crab': 'granchio',
    'soy': 'soia', 'sesame': 'sesamo', 'beef_allergy': 'manzo',
    'pork_allergy': 'maiale', 'chicken_allergy': 'pollo', 'salmon': 'salmone',
    'mackerel': 'sgombro', 'squid': 'calamaro', 'kiwi': 'kiwi',
    'orange': 'arancia', 'peach': 'pesca', 'apple': 'mela', 'banana': 'banana',
    'gelatin': 'gelatina',
  },
);

const PhraseLang _de = PhraseLang(
  code: 'de',
  name: 'ドイツ語',
  flag: '🇩🇪',
  allergyIntro: 'Ich habe eine Lebensmittelallergie. Ich kann nicht essen:',
  containsQ: 'Enthält dieses Gericht eine dieser Zutaten?',
  thanks: 'Vielen Dank für Ihre Hilfe.',
  containsItemQ: 'Ist "{item}" hier enthalten?',
  sentences: {
    'vegan':
        'Ich bin Veganer(in). Ich esse keine tierischen Produkte: kein Fleisch, keinen Fisch, keine Eier, keine Milchprodukte, keinen Honig.',
    'vegetarian':
        'Ich bin Vegetarier(in). Ich esse kein Fleisch und keinen Fisch (auch keine Brühe oder Fischsauce).',
    'pescatarian':
        'Ich esse kein Fleisch, aber Fisch und Meeresfrüchte.',
    'halal':
        'Ich esse nur halal. Bitte kein Schweinefleisch und kein Alkohol.',
    'kosher':
        'Ich esse koscher: kein Schweinefleisch, keine Meeresfrüchte, und Fleisch nicht mit Milch.',
    'no_beef': 'Ich esse kein Rindfleisch.',
    'gluten_free':
        'Ich kann kein Gluten essen: keinen Weizen, keine Gerste, keinen Roggen (Brot, Nudeln, Sojasauce…).',
    'no_dairy':
        'Ich kann keine Milchprodukte essen (Milch, Käse, Butter, Sahne).',
    'no_alcohol':
        'Ich kann keinen Alkohol zu mir nehmen, auch nicht beim Kochen.',
  },
  nouns: {
    'peanut': 'Erdnüsse', 'walnut': 'Walnüsse',
    'treenuts': 'Schalenfrüchte (Mandeln, Cashews…)', 'wheat': 'Weizen',
    'buckwheat': 'Buchweizen', 'egg': 'Eier', 'milk': 'Milch / Milchprodukte',
    'shrimp': 'Garnelen', 'crab': 'Krabbe', 'soy': 'Soja', 'sesame': 'Sesam',
    'beef_allergy': 'Rindfleisch', 'pork_allergy': 'Schweinefleisch',
    'chicken_allergy': 'Hähnchen', 'salmon': 'Lachs', 'mackerel': 'Makrele',
    'squid': 'Tintenfisch', 'kiwi': 'Kiwi', 'orange': 'Orange',
    'peach': 'Pfirsich', 'apple': 'Apfel', 'banana': 'Banane',
    'gelatin': 'Gelatine',
  },
);

const PhraseLang _th = PhraseLang(
  code: 'th',
  name: 'タイ語',
  flag: '🇹🇭',
  allergyIntro: 'ฉันแพ้อาหาร ฉันกินสิ่งเหล่านี้ไม่ได้:',
  containsQ: 'เมนูนี้มีส่วนผสมเหล่านี้ไหมคะ/ครับ?',
  thanks: 'ขอบคุณมากค่ะ/ครับ',
  containsItemQ: 'อันนี้มี "{item}" ไหมคะ/ครับ?',
  sentences: {
    'vegan':
        'ฉันเป็นวีแกน กินผลิตภัณฑ์จากสัตว์ไม่ได้เลย ทั้งเนื้อ ปลา ไข่ นม และน้ำผึ้ง',
    'vegetarian': 'ฉันกินมังสวิรัติ กินเนื้อและปลาไม่ได้ (รวมถึงน้ำซุปและน้ำปลา)',
    'pescatarian': 'ฉันไม่กินเนื้อสัตว์ แต่กินปลาและอาหารทะเลได้',
    'halal': 'ฉันกินอาหารฮาลาลเท่านั้น ไม่เอาหมูและแอลกอฮอล์ค่ะ/ครับ',
    'kosher': 'ฉันกินอาหารโคเชอร์ ไม่กินหมูและอาหารทะเลเปลือกแข็ง',
    'no_beef': 'ฉันไม่กินเนื้อวัว',
    'gluten_free':
        'ฉันกินกลูเตนไม่ได้ ไม่เอาข้าวสาลี ข้าวบาร์เลย์ ข้าวไรย์ (ขนมปัง เส้น ซีอิ๊ว)',
    'no_dairy': 'ฉันกินผลิตภัณฑ์จากนมไม่ได้ (นม ชีส เนย ครีม)',
    'no_alcohol': 'ฉันดื่มแอลกอฮอล์ไม่ได้ รวมถึงที่ใช้ปรุงอาหารด้วย',
  },
  nouns: {
    'peanut': 'ถั่วลิสง', 'walnut': 'วอลนัท', 'treenuts': 'ถั่วเปลือกแข็ง',
    'wheat': 'ข้าวสาลี', 'buckwheat': 'บัควีท', 'egg': 'ไข่', 'milk': 'นม',
    'shrimp': 'กุ้ง', 'crab': 'ปู', 'soy': 'ถั่วเหลือง', 'sesame': 'งา',
    'beef_allergy': 'เนื้อวัว', 'pork_allergy': 'หมู', 'chicken_allergy': 'ไก่',
    'salmon': 'แซลมอน', 'squid': 'ปลาหมึก', 'orange': 'ส้ม', 'apple': 'แอปเปิล',
    'banana': 'กล้วย',
  },
);

/// 対応言語リスト（カードの言語切替に使う）。
const List<PhraseLang> kPhraseLangs = [_en, _zh, _ko, _fr, _es, _it, _de, _th];

final Map<String, PhraseLang> kPhraseLangByCode = {
  for (final l in kPhraseLangs) l.code: l,
};

/// 選んだ制限 [activeIds] を [lang] の確認フレーズカード本文に変換する。
/// 欠けている語・文は英語にフォールバックする。
String buildPhraseCard(Set<String> activeIds, PhraseLang lang) {
  final lines = <String>[];

  // アレルギー名詞（導入文 + 列挙）
  final allergyNouns = <String>[];
  final sentenceLines = <String>[];

  // カタログ順で安定させる
  for (final r in kRestrictions) {
    if (!activeIds.contains(r.id)) continue;
    final hasSentence =
        lang.sentences.containsKey(r.id) || _en.sentences.containsKey(r.id);
    if (hasSentence && r.category != RCategory.allergy) {
      sentenceLines.add(lang.sentences[r.id] ?? _en.sentences[r.id]!);
    } else {
      final noun = lang.nouns[r.id] ?? _en.nouns[r.id] ?? r.label;
      allergyNouns.add(noun);
    }
  }

  if (allergyNouns.isNotEmpty) {
    lines.add('${lang.allergyIntro} ${allergyNouns.join('・')}.');
    lines.add(lang.containsQ);
  }
  lines.addAll(sentenceLines);
  lines.add(lang.thanks);
  return lines.join('\n');
}

/// 検出した成分名 [ingredient] を差し込んだ「これに◯◯は入っていますか？」を
/// [lang] で組み立てる。テンプレートが無い言語は英語にフォールバックする。
///
/// [ingredient] は判定で一致したキーワードそのもの（例: だし・bouillon）。
/// メニューに書かれていた語をそのまま見せるので、店員が原文と突き合わせられる。
String buildIngredientQuestion(String ingredient, PhraseLang lang) {
  final template =
      lang.containsItemQ.isNotEmpty ? lang.containsItemQ : _en.containsItemQ;
  return template.replaceAll('{item}', ingredient);
}
