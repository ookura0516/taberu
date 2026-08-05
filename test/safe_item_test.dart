import 'package:flutter_test/flutter_test.dart';
import 'package:taberu/models/safe_item.dart';
import 'package:taberu/models/scan_result.dart';

SafeItem _item(String name,
        {String store = '', String note = '', int day = 1}) =>
    SafeItem(
      id: 'id_$name$day',
      name: name,
      verdict: Verdict.ok,
      savedAt: DateTime(2026, 8, day),
      store: store,
      note: note,
    );

void main() {
  group('defaultSafeName', () {
    test('意味のある最初の行を名前にする', () {
      expect(defaultSafeName('\n \nグリーンカレー\n原材料名: ...'), 'グリーンカレー');
    });

    test('1文字の行は飛ばす', () {
      expect(defaultSafeName('A\nPad Thai'), 'Pad Thai');
    });

    test('長すぎる行は40文字で切る', () {
      final long = 'あ' * 60;
      expect(defaultSafeName(long).length, 40);
    });

    test('候補が無ければ既定名', () {
      expect(defaultSafeName(''), '名前のない記録');
      expect(defaultSafeName('\n\n'), '名前のない記録');
    });
  });

  group('filterSafeItems', () {
    final items = [
      _item('グリーンカレー', store: 'タイ食堂', day: 1),
      _item('Pad Thai', note: 'ピーナッツ抜きで注文', day: 3),
      _item('ベジバーガー', store: 'Green Burger', day: 2),
    ];

    test('空の検索語なら全件が新しい順', () {
      final out = filterSafeItems(items, '');
      expect(out.map((e) => e.name), ['Pad Thai', 'ベジバーガー', 'グリーンカレー']);
    });

    test('名前で絞れる', () {
      expect(filterSafeItems(items, 'カレー').single.name, 'グリーンカレー');
    });

    test('店名・メモでも絞れる', () {
      expect(filterSafeItems(items, 'タイ食堂').single.name, 'グリーンカレー');
      expect(filterSafeItems(items, 'ピーナッツ').single.name, 'Pad Thai');
    });

    test('大文字小文字を区別しない', () {
      expect(filterSafeItems(items, 'green').length, 1);
      expect(filterSafeItems(items, 'PAD').single.name, 'Pad Thai');
    });

    test('該当なしなら空', () {
      expect(filterSafeItems(items, 'ラーメン'), isEmpty);
    });

    test('元のリストを書き換えない', () {
      final before = items.map((e) => e.name).toList();
      filterSafeItems(items, '');
      expect(items.map((e) => e.name).toList(), before);
    });
  });

  test('JSON を往復しても中身が変わらない', () {
    final item = _item('Pad Thai', store: '屋台', note: 'なし');
    final back = SafeItem.fromJson(item.toJson());
    expect(back.id, item.id);
    expect(back.name, item.name);
    expect(back.store, item.store);
    expect(back.note, item.note);
    expect(back.verdict, item.verdict);
    expect(back.savedAt, item.savedAt);
  });

  test('壊れた JSON でも落ちずに既定値になる', () {
    final back = SafeItem.fromJson(const {'v': 99});
    expect(back.name, '');
    expect(back.verdict, isNotNull);
  });
}
