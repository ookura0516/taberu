import 'package:flutter/material.dart';

import '../data/restrictions_catalog.dart';
import '../models/scan_result.dart';
import '../theme.dart';
import 'phrases_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final style = VerdictStyle.of(result.overall);
    return Scaffold(
      appBar: AppBar(title: const Text('判定結果')),
      body: ListView(
        children: [
          // 全体判定バナー
          Container(
            width: double.infinity,
            color: style.color,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            child: Column(
              children: [
                Icon(style.icon, color: Colors.white, size: 64),
                const SizedBox(height: 10),
                Text(style.label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(style.headline,
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (result.dangerHits.isNotEmpty) ...[
                  _sectionTitle('検出された制限成分', kDanger),
                  for (final h in result.dangerHits) _hitCard(h, kDanger),
                  const SizedBox(height: 8),
                ],
                if (result.cautionHits.isNotEmpty) ...[
                  _sectionTitle('要確認の項目', kCaution),
                  for (final h in result.cautionHits) _hitCard(h, kCaution),
                  const SizedBox(height: 8),
                ],
                if (result.overall == Verdict.ok)
                  Card(
                    color: kOk.withValues(alpha: 0.08),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        '選択中の制限に該当する成分は文中に見つかりませんでした。'
                        'ただし、これは「安全の保証」ではありません。表示にない原材料や'
                        '微量混入の可能性があるため、心配な場合は下のフレーズカードで'
                        'お店に確認してください。',
                        style: TextStyle(height: 1.5),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PhrasesScreen())),
                  icon: const Icon(Icons.translate),
                  label: const Text('現地語で確認フレーズを見せる'),
                ),
                const SizedBox(height: 20),
                _rawText(context),
                const SizedBox(height: 16),
                _disclaimer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t, Color c) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(t,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: c)),
      );

  Widget _hitCard(RestrictionHit h, Color c) {
    final r = kRestrictionById[h.restrictionId];
    if (r == null) return const SizedBox.shrink();
    final matches = [...h.dangerMatches, ...h.cautionMatches];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(r.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.label,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    matches.isEmpty
                        ? ''
                        : '一致した語: ${matches.take(8).join('、')}',
                    style: TextStyle(fontSize: 12.5, color: c),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rawText(BuildContext context) {
    final text = result.rawText.trim();
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 12),
        title: const Text('読み取ったテキスト',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              text.isEmpty ? '（文字を認識できませんでした）' : text,
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _disclaimer() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCaution.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          '⚠️ この判定はOCRとキーワード照合による補助情報です。読み取り誤り、'
          '表示外の原材料、微量混入、調理時の交差接触は検出できません。'
          'アレルギー等で健康に関わる場合は、必ずお店・製造元にご確認ください。',
          style: TextStyle(fontSize: 12, height: 1.5),
        ),
      );
}
