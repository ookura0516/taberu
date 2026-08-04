// Soft-render App Store screenshots for TABERU? without a simulator.
//
// Renders the real app screens (pure-Flutter ones only; camera/OCR screens are
// excluded because ML Kit cannot soft-render) into 1242x2688 PNGs that contain
// NO status bar — fixing App Store rejection 2.3.10 (non-iOS status bar image).
//
// Run: flutter test test/shots/gen_test.dart  -> PNGs land in test/shots/out/
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'package:taberu/models/scan_result.dart';
import 'package:taberu/providers/profile_provider.dart';
import 'package:taberu/screens/phrases_screen.dart';
import 'package:taberu/screens/result_screen.dart';
import 'package:taberu/theme.dart';
import 'package:taberu/widgets/restriction_selector.dart';

// ---- seeded profile (no SharedPreferences; uses public mutators) -----------
ProfileProvider _profile(Set<String> ids, String lang) {
  final p = ProfileProvider();
  for (final id in ids) {
    p.toggle(id);
  }
  p.setLang(lang);
  return p;
}

// ---- seeded scan results (deterministic, no OCR) ---------------------------
final _dangerResult = ScanResult(
  rawText:
      '小麦粉、砂糖、卵、バター、ピーナッツバター、植物油脂、食塩、'
      'ベーキングパウダー、香料、乳化剤（大豆由来）',
  overall: Verdict.danger,
  time: DateTime(2026, 6, 28, 12, 30),
  hits: const [
    RestrictionHit(
      restrictionId: 'peanut',
      verdict: Verdict.danger,
      dangerMatches: ['ピーナッツバター', 'peanut'],
    ),
    RestrictionHit(
      restrictionId: 'wheat',
      verdict: Verdict.danger,
      dangerMatches: ['小麦粉'],
    ),
    RestrictionHit(
      restrictionId: 'soy',
      verdict: Verdict.caution,
      cautionMatches: ['大豆'],
    ),
    RestrictionHit(restrictionId: 'egg', verdict: Verdict.ok),
  ],
);

final _okResult = ScanResult(
  rawText: 'じゃがいも、植物油（ひまわり）、食塩。アレルゲン：本品に該当なし。',
  overall: Verdict.ok,
  time: DateTime(2026, 6, 28, 18, 5),
  hits: const [
    RestrictionHit(restrictionId: 'vegan', verdict: Verdict.ok),
    RestrictionHit(restrictionId: 'gluten_free', verdict: Verdict.ok),
    RestrictionHit(restrictionId: 'milk', verdict: Verdict.ok),
  ],
);

// ---- marketing frame -------------------------------------------------------
class _Shot extends StatelessWidget {
  const _Shot({required this.headline, required this.sub, required this.child});
  final String headline;
  final String sub;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE8542B), Color(0xFF7A2410)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: Column(
              children: [
                Text(headline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        height: 1.3,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(sub,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 22)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: SizedBox(
                    width: 362,
                    height: 640,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Profile-setup screen reused from the real onboarding "select" step.
class _ProfileSetup extends StatelessWidget {
  const _ProfileSetup();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF7F3),
      body: SafeArea(
        child: Column(
          children: const [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('あなたの食事制限を選んでください',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('複数選択できます。あとで設定からいつでも変更できます。',
                      style: TextStyle(fontSize: 13, color: Colors.black54)),
                ],
              ),
            ),
            Expanded(child: RestrictionSelector()),
          ],
        ),
      ),
    );
  }
}

Future<void> _capture(
  WidgetTester tester,
  Widget screen,
  ProfileProvider profile,
  String name, {
  bool framed = true,
  String headline = '',
  String sub = '',
}) async {
  final key = GlobalKey();
  // Size via --dart-define (default iPhone 6.5" 414x896 x3 -> 1242x2688).
  const sw = int.fromEnvironment('SW', defaultValue: 414);
  const sh = int.fromEnvironment('SH', defaultValue: 896);
  tester.view.physicalSize = Size(sw.toDouble(), sh.toDouble());
  tester.view.devicePixelRatio = 1.0;

  // 'JP' (jp.ttc) covers CJK + Latin; 'Thai' (Sathu) covers Thai script;
  // 'AppleEmoji' covers color emoji / flags. Setting fontFamily on the theme
  // itself (not just textTheme) makes Material button labels fall back too.
  const fallback = ['Thai', 'AppleEmoji'];
  final base = buildTheme();
  // Material button labels resolve an explicit textStyle from the button theme
  // that drops the inherited font family, so we re-apply 'JP' to the button
  // themes; everything else inherits via textTheme.apply.
  const labelStyle = TextStyle(
      fontFamily: 'JP',
      fontFamilyFallback: fallback,
      fontSize: 16,
      fontWeight: FontWeight.bold);
  final themed = base.copyWith(
    textTheme:
        base.textTheme.apply(fontFamily: 'JP', fontFamilyFallback: fallback),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBrand,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: labelStyle,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(textStyle: labelStyle),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: labelStyle),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle: const TextStyle(fontFamily: 'JP', fontFamilyFallback: fallback),
    ),
  );

  final inner = framed
      ? _Shot(headline: headline, sub: sub, child: screen)
      : screen;

  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ChangeNotifierProvider<ProfileProvider>.value(
        value: profile,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themed,
          home: DefaultTextStyle(
            style: const TextStyle(
                fontFamily: 'JP', fontFamilyFallback: fallback),
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: inner,
            ),
          ),
        ),
      ),
    ),
  );
  // Bounded pumps instead of pumpAndSettle: some screens keep a repeating
  // timer (ripple/scroll physics) alive, which makes pumpAndSettle hang.
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 350));

  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  // Rasterizing the Apple Color Emoji glyphs (toImage/toByteData) needs real
  // event-loop turns; running it inside runAsync avoids the fake-async test
  // zone deadlocking on the engine's image work between captures.
  late final Uint8List bytes;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = png!.buffer.asUint8List();
    image.dispose();
  });
  final dir = Directory('test/shots/out')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ja');
    const fonts = {
      'JP': 'test/shots/jp.ttc',
      'MaterialIcons': 'test/shots/micons.otf',
      'Thai': '/System/Library/Fonts/Supplemental/Sathu.ttf',
      'AppleEmoji': '/System/Library/Fonts/Apple Color Emoji.ttc',
    };
    for (final fam in fonts.entries) {
      final f = File(fam.value);
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync();
      await (FontLoader(fam.key)
            ..addFont(Future.value(ByteData.view(bytes.buffer))))
          .load();
    }
  });

  testWidgets('01 result danger', (t) async {
    await _capture(
      t,
      ResultScreen(result: _dangerResult),
      _profile({'peanut', 'wheat', 'soy'}, 'en'),
      '01_result_danger',
      headline: '撮れば、その場で\n食べられるか判定',
      sub: 'アレルギー成分を色で警告',
    );
  });

  testWidgets('02 result ok', (t) async {
    await _capture(
      t,
      ResultScreen(result: _okResult),
      _profile({'vegan', 'gluten_free'}, 'en'),
      '02_result_ok',
      headline: 'ヴィーガンも\nグルテンフリーも',
      sub: '自分の制限に合わせて確認',
    );
  });

  testWidgets('03 phrases', (t) async {
    await _capture(
      t,
      const PhrasesScreen(),
      _profile({'peanut', 'shrimp', 'vegetarian'}, 'th'),
      '03_phrases',
      headline: '8言語の\n確認フレーズカード',
      sub: 'お店にそのまま見せるだけ',
    );
  });

  testWidgets('04 phrases french', (t) async {
    await _capture(
      t,
      const PhrasesScreen(),
      _profile({'gluten_free', 'no_dairy', 'egg'}, 'fr'),
      '04_phrases_fr',
      headline: '現地語で\nしっかり伝わる',
      sub: '英・仏・中・韓・伊・独・西・タイ',
    );
  });

  testWidgets('05 setup', (t) async {
    await _capture(
      t,
      const _ProfileSetup(),
      _profile({'peanut', 'milk', 'vegan', 'halal'}, 'en'),
      '05_setup',
      headline: 'まずは自分の\n制限を選ぶだけ',
      sub: 'アレルギー・宗教・主義に対応',
    );
  });
}
