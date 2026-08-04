import 'package:flutter/material.dart';

import 'iap_service.dart';

/// 設定画面などに置く「Pro（広告非表示）」セクション。
/// 状態管理に依存せず、購入済みなら自動でサンクスメッセージに切り替わる。
///
/// レイアウトは縦積みの Card にして、製品名・説明・価格・購入ボタンが
/// 狭い幅でも重ならず読めるようにしている（trailing ボタンだと
/// タイトルが詰まって説明が読みにくくなるため）。
class ProUpgradeTile extends StatelessWidget {
  const ProUpgradeTile({super.key, this.accentColor});

  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final iap = IapService.instance;
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;
    final textTheme = Theme.of(context).textTheme;
    return ValueListenableBuilder<bool>(
      valueListenable: iap.isPro,
      builder: (context, isPro, _) {
        if (isPro) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Icon(Icons.verified, color: accent),
              title: const Text('Pro をご利用中'),
              subtitle: const Text('広告は表示されません。ありがとうございます！'),
            ),
          );
        }
        final priceLabel = iap.product?.price;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.workspace_premium, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pro にアップグレード',
                        style: textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  '一度の購入で広告を完全に非表示にできる買い切りプランです。'
                  'OCR・判定などの機能はすべて無料のままご利用いただけます。',
                  style: TextStyle(height: 1.5),
                ),
                const SizedBox(height: 12),
                Text(
                  priceLabel != null ? '$priceLabel（買い切り・税込）' : '買い切り',
                  style: textTheme.titleMedium
                      ?.copyWith(color: accent, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.lock_open),
                    label: const Text('広告を消す（Pro を購入）'),
                    onPressed: () async {
                      final ok = await iap.buyPro();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('購入を開始できませんでした')),
                        );
                      }
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => iap.restore(),
                    child: const Text('購入を復元'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
