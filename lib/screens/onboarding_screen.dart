import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../theme.dart';
import '../widgets/restriction_selector.dart';

/// 初回起動: 1) 紹介＋免責同意 → 2) 制限選択。
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    // 免責同意が済んでいるが制限未選択 → 直接選択ステップへ。
    final step = profile.disclaimerAccepted ? 1 : _step;
    return Scaffold(
      body: SafeArea(
        child: step == 0 ? _intro(context) : _select(context, profile),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          const Text('🍽️', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 12),
          const Text('TABERU?',
              style: TextStyle(
                  fontSize: 34, fontWeight: FontWeight.w900, color: kBrand)),
          const SizedBox(height: 8),
          const Text(
            '食事制限スキャナー',
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 28),
          _bullet(Icons.camera_alt, 'メニューや食品パッケージをカメラで撮影'),
          _bullet(Icons.fact_check, 'あなたの制限に照らして食べられるか即判定'),
          _bullet(Icons.translate, '現地語の確認フレーズカードを自動生成'),
          _bullet(Icons.lock, 'すべて端末内で処理。通信なしで安心'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kCaution.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '⚠️ 重要：本アプリの判定は補助情報です。OCRの読み取り誤りや、'
              '隠れた原材料・微量混入・調理時の交差接触までは検出できません。'
              '命に関わるアレルギーがある方は、必ずお店や製造元に直接ご確認ください。',
              style: TextStyle(fontSize: 12.5, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('同意して進む'),
          ),
        ],
      ),
    );
  }

  Widget _bullet(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: kBrand, size: 24),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14.5))),
        ],
      ),
    );
  }

  Widget _select(BuildContext context, ProfileProvider profile) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('あなたの食事制限を選んでください',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('複数選択できます。あとで設定からいつでも変更できます。',
                  style: TextStyle(fontSize: 13, color: Colors.black54)),
            ],
          ),
        ),
        const Expanded(child: RestrictionSelector()),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: FilledButton(
            onPressed: profile.hasProfile
                ? () => context.read<ProfileProvider>().acceptDisclaimer()
                : null,
            child: Text(profile.hasProfile
                ? '${profile.activeIds.length}件で始める'
                : '1つ以上選んでください'),
          ),
        ),
      ],
    );
  }
}
