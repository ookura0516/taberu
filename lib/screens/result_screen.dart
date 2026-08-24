import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ookura_promo/ookura_promo.dart';
import 'package:ookura_review/ookura_review.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/restrictions_catalog.dart';
import '../models/restriction.dart';
import '../models/scan_result.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';
import '../widgets/ingredient_ask_sheet.dart';
import 'phrases_screen.dart';
import 'safe_list_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});
  final ScanResult result;

  /// Per-category Japanese hashtags appended to shared posts so the same
  /// restriction community can discover one another's scans on SNS.
  static const Map<RCategory, String> _categoryHashtag = {
    RCategory.allergy: '#食物アレルギー',
    RCategory.diet: '#食事制限',
    RCategory.religion: '#食の戒律',
    RCategory.other: '#食事制限',
  };

  /// A few restriction ids map to a well-known, searchable hashtag.
  static const Map<String, String> _restrictionHashtag = {
    'vegan': '#ヴィーガン対応',
    'vegetarian': '#ベジタリアン対応',
    'halal': '#ハラール対応',
    'kosher': '#コーシャ対応',
    'gluten_free': '#グルテンフリー',
    'no_dairy': '#乳製品不使用',
  };

  /// Build the SNS post text: a verdict line + active restriction labels +
  /// auto hashtags. Kept dependency-free so it can be copied to the clipboard.
  String _buildShareText() {
    final style = VerdictStyle.of(result.overall);
    final verdictMark = switch (result.overall) {
      Verdict.danger => '🚫',
      Verdict.caution => '⚠️',
      Verdict.ok => '✅',
    };

    // Collect the restrictions that were active in this scan (in order).
    final restrictions = result.hits
        .map((h) => kRestrictionById[h.restrictionId])
        .whereType<Restriction>()
        .toList();

    final tags = <String>{'#TABERU'};
    for (final r in restrictions) {
      tags.add(_restrictionHashtag[r.id] ?? _categoryHashtag[r.category]!);
    }

    final lines = <String>[
      '$verdictMark TABERU? の判定: ${style.label}（${style.headline}）',
    ];
    if (restrictions.isNotEmpty) {
      final names = restrictions.map((r) => r.label).take(4).join('・');
      lines.add('制限: $names');
    }
    lines.add('');
    lines.add('食事制限スキャナー「TABERU?」で原材料をチェックしました。');
    lines.add(tags.join(' '));
    return lines.join('\n');
  }

  Future<void> _share(BuildContext context) async {
    // Anchor the share sheet to the tapped button so iPad (popover) is happy.
    // 位置は await をまたぐ前に取る（またぐと context が死んでいることがある）。
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    // 共有文にストアリンクが無いと、拡散しても流入に変わらない。
    final text = await withStoreLink(_buildShareText(), campaign: 'share_result');
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: origin),
      );
      // 共有まで進むのは役に立ったとき。
      await ReviewModule.instance.signal();
      await ReviewModule.instance.maybeRequest();
    } catch (_) {
      // Fall back to the clipboard if the native sheet is unavailable.
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('共有用のテキストをコピーしました。SNSアプリに貼り付けて投稿できます。'),
        ),
      );
    }
  }

  /// この結果を「また食べたい」としてセーフリストに保存する。
  /// 先に空の記録を作ってから編集シートを出すので、名前を書かずに閉じても残る。
  Future<void> _saveToSafeList(BuildContext context) async {
    final provider = context.read<ProfileProvider>();
    final saved = provider.addSafe(result);
    final edited = await showSafeItemEditor(context, saved);
    if (edited != null) provider.updateSafe(edited);
    // 「また食べられる」と分かった瞬間＝このアプリが効いた瞬間。
    await ReviewModule.instance.signal();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('食べられたものリストに保存しました'),
        action: SnackBarAction(
          label: '見る',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SafeListScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = VerdictStyle.of(result.overall);
    return Scaffold(
      appBar: AppBar(
        title: const Text('判定結果'),
        actions: [
          IconButton(
            tooltip: 'また食べたい（保存）',
            icon: const Icon(Icons.star_border),
            onPressed: () => _saveToSafeList(context),
          ),
        ],
      ),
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
                  for (final h in result.dangerHits) _hitCard(context, h, kDanger),
                  const SizedBox(height: 8),
                ],
                if (result.cautionHits.isNotEmpty) ...[
                  _sectionTitle('要確認の項目', kCaution),
                  for (final h in result.cautionHits)
                    _hitCard(context, h, kCaution),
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
                const SizedBox(height: 8),
                // Share the verdict with auto hashtags to spread on SNS.
                // Builder gives the button its own context so the iPad share
                // popover anchors to the button rect.
                Builder(
                  builder: (buttonContext) => OutlinedButton.icon(
                    onPressed: () => _share(buttonContext),
                    icon: const Icon(Icons.share),
                    label: const Text('判定結果をSNSで共有'),
                  ),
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

  Widget _hitCard(BuildContext context, RestrictionHit h, Color c) {
    final r = kRestrictionById[h.restrictionId];
    if (r == null) return const SizedBox.shrink();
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
                  if (h.dangerMatches.isNotEmpty)
                    Text(
                      '一致した語: ${h.dangerMatches.take(8).join('、')}',
                      style: TextStyle(fontSize: 12.5, color: c),
                    ),
                  if (h.dishMatches.isNotEmpty)
                    Text(
                      '料理名から推定: ${h.dishMatches.take(4).join('、')}'
                      '（レシピは店によって違います）',
                      style: TextStyle(fontSize: 12.5, color: c),
                    ),
                  // 要確認キーワードは「聞けば済む」ものが多い（だし・ブイヨン・
                  // ゼラチン等）。タップで成分名入りの現地語カードを開き、
                  // その場で店員に確認できるようにする。
                  if (h.cautionMatches.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final kw in h.cautionMatches.take(8))
                          ActionChip(
                            avatar:
                                Icon(Icons.translate, size: 16, color: c),
                            label: Text(kw),
                            labelStyle:
                                TextStyle(fontSize: 12.5, color: c),
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                showIngredientAskSheet(context, kw),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'タップすると「これに◯◯は入っていますか？」の'
                      '現地語カードを店員に見せられます',
                      style:
                          TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ],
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
