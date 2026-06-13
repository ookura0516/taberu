import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taberu/main.dart';

/// デバイス不要でアプリのUIフロー全体を検証するウィジェット統合テスト。
/// OCR（カメラ）は実機が必要なため、手入力判定の経路で end-to-end を確認する。
void main() {
  testWidgets('オンボーディング→制限選択→手入力判定→結果→フレーズカード', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TaberuApp());
    await tester.pumpAndSettle();

    // 1) オンボーディング: 紹介画面 → 同意
    expect(find.text('TABERU?'), findsOneWidget);
    await tester.tap(find.text('同意して進む'));
    await tester.pumpAndSettle();

    // 2) 制限選択: 「落花生」を選ぶ
    expect(find.text('あなたの食事制限を選んでください'), findsOneWidget);
    await tester.tap(find.textContaining('落花生'));
    await tester.pumpAndSettle();

    // 「1件で始める」ボタンが現れる
    final startBtn = find.textContaining('件で始める');
    expect(startBtn, findsOneWidget);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();

    // 3) ホーム（スキャン画面）に到達
    expect(find.text('判定に使うマイ制限'), findsOneWidget);

    // 4) 手入力で判定（peanut を含む → 危険）
    await tester.tap(find.text('文字で入力して判定'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField), 'Chocolate cookies. Contains peanuts.');
    await tester.tap(find.text('判定する'));
    await tester.pumpAndSettle();

    // 5) 結果画面: 「危険」と表示される
    expect(find.text('危険'), findsWidgets);
    expect(find.text('食べないでください'), findsOneWidget);

    // 6) フレーズカードへ遷移
    await tester.tap(find.text('現地語で確認フレーズを見せる'));
    await tester.pumpAndSettle();
    expect(find.text('確認フレーズカード'), findsOneWidget);
    // 英語フレーズに peanuts が含まれる
    expect(find.textContaining('peanut', findRichText: true), findsWidgets);
  });

  testWidgets('OK判定: 制限に該当しないテキスト', (tester) async {
    SharedPreferences.setMockInitialValues({
      'disclaimer_accepted_v1': true,
      'active_restrictions_v1': <String>['peanut'],
    });
    await tester.pumpWidget(const TaberuApp());
    await tester.pumpAndSettle();

    // 既にプロフィールあり → ホームへ直行
    expect(find.text('判定に使うマイ制限'), findsOneWidget);

    await tester.tap(find.text('文字で入力して判定'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'fresh apple juice, water');
    await tester.tap(find.text('判定する'));
    await tester.pumpAndSettle();

    expect(find.text('OKそう'), findsWidgets);
  });
}
