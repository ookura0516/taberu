import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/phrases_catalog.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';

/// 判定結果の「要確認」キーワードから開く、成分名入りの確認カード。
///
/// 「これに◯◯は入っていますか？」を8言語で生成し、そのまま店員に見せる。
/// 言語の選択は確認フレーズカードと同じ設定（ProfileProvider.langCode）を
/// 使い回すので、旅行中はいつも現地の言語が最初に出る。
Future<void> showIngredientAskSheet(BuildContext context, String ingredient) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _IngredientAskSheet(ingredient: ingredient),
  );
}

class _IngredientAskSheet extends StatelessWidget {
  const _IngredientAskSheet({required this.ingredient});
  final String ingredient;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final lang = kPhraseLangByCode[profile.langCode] ?? kPhraseLangs.first;
    final question = buildIngredientQuestion(ingredient, lang);
    final card = '$question\n${lang.thanks}';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '「$ingredient」をお店に確認',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // 言語選択（確認フレーズカードと同じ並び・同じ保存先）
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final l in kPhraseLangs)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: l.code == lang.code,
                        label: Text('${l.flag} ${l.name}'),
                        selectedColor: kBrand,
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          color: l.code == lang.code
                              ? Colors.white
                              : Colors.black87,
                          fontWeight: l.code == lang.code
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        onSelected: (_) =>
                            context.read<ProfileProvider>().setLang(l.code),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(lang.flag, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 8),
                        Text(lang.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black54)),
                        const Spacer(),
                        const Icon(Icons.store, color: kBrand),
                      ],
                    ),
                    const Divider(height: 24),
                    SelectableText(
                      card,
                      style: const TextStyle(
                          fontSize: 24,
                          height: 1.6,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: card));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('コピーしました')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('テキストをコピー'),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kBrand.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '📱 意味:「これに「$ingredient」は入っていますか？」\n'
                'この画面をお店の方に見せてください。メニューに書かれていた語を'
                'そのまま使っているので、原文と見比べてもらえます。',
                style: const TextStyle(fontSize: 12.5, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
