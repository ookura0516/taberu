import 'package:flutter/material.dart';

import 'models/scan_result.dart';

/// アプリのブランドカラー（食欲をそそるオレンジ）。
const Color kBrand = Color(0xFFE8542B);

const Color kDanger = Color(0xFFD32F2F); // 危険：赤
const Color kCaution = Color(0xFFF59E0B); // 要確認：黄
const Color kOk = Color(0xFF2E9E5B); // OK：緑

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kBrand,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFFBF7F3),
    appBarTheme: const AppBarTheme(
      backgroundColor: kBrand,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBrand,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

/// 判定区分に対応する色・ラベル・アイコン。
class VerdictStyle {
  final Color color;
  final String label;
  final IconData icon;
  final String headline;
  const VerdictStyle(this.color, this.label, this.icon, this.headline);

  static VerdictStyle of(Verdict v) {
    switch (v) {
      case Verdict.danger:
        return const VerdictStyle(
            kDanger, '危険', Icons.dangerous, '食べないでください');
      case Verdict.caution:
        return const VerdictStyle(
            kCaution, '要確認', Icons.help, 'お店に確認してください');
      case Verdict.ok:
        return const VerdictStyle(
            kOk, 'OKそう', Icons.check_circle, '制限成分は見つかりませんでした');
    }
  }
}
