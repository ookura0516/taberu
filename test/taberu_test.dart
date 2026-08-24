import 'package:flutter_test/flutter_test.dart';
import 'package:taberu/data/phrases_catalog.dart';
import 'package:taberu/data/restrictions_catalog.dart';
import 'package:taberu/logic/matcher.dart' as logic;
import 'package:taberu/models/scan_result.dart';

void main() {
  group('カタログ整合性', () {
    test('制限IDは重複しない', () {
      final ids = kRestrictions.map((r) => r.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('各制限に危険キーワードが1つ以上ある', () {
      for (final r in kRestrictions) {
        expect(r.dangerKeywords, isNotEmpty, reason: r.id);
      }
    });

    test('全言語パックに英語と同じ文・名詞キーがフォールバックで揃う', () {
      // 英語は全キーを持つ前提（フォールバック元）。
      expect(kPhraseLangByCode['en'], isNotNull);
      for (final lang in kPhraseLangs) {
        // 各言語の名詞・文が指す制限IDが実在すること
        for (final id in {...lang.nouns.keys, ...lang.sentences.keys}) {
          expect(kRestrictionById.containsKey(id), isTrue, reason: '$id in ${lang.code}');
        }
      }
    });
  });

  group('成分差し込み質問（要確認キーワード → 現地語カード）', () {
    test('全言語に {item} 入りテンプレートがある', () {
      for (final lang in kPhraseLangs) {
        expect(lang.containsItemQ, contains('{item}'), reason: lang.code);
      }
    });

    test('成分名がテンプレートに差し込まれ、{item} が残らない', () {
      for (final lang in kPhraseLangs) {
        final q = buildIngredientQuestion('だし', lang);
        expect(q, contains('だし'), reason: lang.code);
        expect(q, isNot(contains('{item}')), reason: lang.code);
      }
    });

    test('テンプレートが無い言語は英語にフォールバックする', () {
      const bare = PhraseLang(
        code: 'xx',
        name: 'テスト語',
        flag: '🏳️',
        allergyIntro: '',
        containsQ: '',
        thanks: '',
      );
      expect(buildIngredientQuestion('bouillon', bare),
          'Does this contain "bouillon"?');
    });
  });

  group('判定ロジック', () {
    Verdict v(String text, Set<String> ids) =>
        logic.Matcher.evaluate(rawText: text, activeIds: ids).overall;

    test('落花生: peanut を含む英文 → 危険', () {
      expect(v('Cookies. Contains peanuts and milk.', {'peanut'}),
          Verdict.danger);
    });

    test('単語境界: ドイツ語 "Ei"(卵) は危険、"zwei"/"Reis" は誤ヒットしない', () {
      expect(v('Ei und Speck', {'egg'}), Verdict.danger); // 単独語の Ei
      // "zwei"(2), "Reis"(米) は "ei" を含むが単語ではないので誤反応しない
      expect(v('zwei Portionen Reis', {'egg'}), Verdict.ok);
    });

    test('ヴィーガン: chicken を含む → 危険', () {
      expect(v('Grilled chicken salad', {'vegan'}), Verdict.danger);
    });

    test('グルテンフリー: wheat flour → 危険', () {
      expect(v('wheat flour, sugar, salt', {'gluten_free'}), Verdict.danger);
    });

    test('ベジタリアン: vegetable broth → 要確認（だし系の注意語）', () {
      expect(v('vegetable broth, carrot, onion', {'vegetarian'}),
          Verdict.caution);
    });

    test('該当なし → OK', () {
      expect(v('fresh apple juice, water', {'peanut'}), Verdict.ok);
    });

    test('文字が読めない（空） → 要確認', () {
      expect(v('', {'peanut'}), Verdict.caution);
    });

    test('CJK部分一致: 中国語 "花生"(落花生) → 危険', () {
      expect(v('宫保鸡丁 含花生', {'peanut'}), Verdict.danger);
    });

    test('複数制限で危険が優先される', () {
      final r = logic.Matcher.evaluate(
          rawText: 'Bread with butter', activeIds: {'gluten_free', 'peanut'});
      expect(r.overall, Verdict.danger); // bread→gluten
      expect(r.dangerHits.any((h) => h.restrictionId == 'gluten_free'), isTrue);
    });
  });

  group('フレーズカード生成', () {
    test('アレルギー名詞が導入文とともに出力される（英語）', () {
      final card = buildPhraseCard({'peanut', 'egg'}, kPhraseLangByCode['en']!);
      expect(card.toLowerCase(), contains('peanut'));
      expect(card.toLowerCase(), contains('egg'));
    });

    test('ヴィーガンは全文が出力される（日本語名の言語でも）', () {
      final card = buildPhraseCard({'vegan'}, kPhraseLangByCode['fr']!);
      expect(card.toLowerCase(), contains('végane'));
    });

    test('未対応言語の語は英語にフォールバックする', () {
      // タイ語に squid 名詞はあるが、無い語(kiwi)は英語へ。
      final card = buildPhraseCard({'kiwi'}, kPhraseLangByCode['th']!);
      expect(card.toLowerCase(), contains('kiwi'));
    });
  });
}
