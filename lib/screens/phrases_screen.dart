import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/phrases_catalog.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';
import 'profile_edit_screen.dart';

/// 現地語の確認フレーズカード。店員に見せて使う。
class PhrasesScreen extends StatelessWidget {
  const PhrasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final lang = kPhraseLangByCode[profile.langCode] ?? kPhraseLangs.first;
    final hasProfile = profile.hasProfile;
    final card = hasProfile ? buildPhraseCard(profile.activeIds, lang) : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('確認フレーズカード'),
        automaticallyImplyLeading: Navigator.canPop(context),
      ),
      body: Column(
        children: [
          // 言語選択
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final l in kPhraseLangs)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      selected: l.code == lang.code,
                      label: Text('${l.flag} ${l.name}'),
                      selectedColor: kBrand,
                      labelStyle: TextStyle(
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
          Expanded(
            child: !hasProfile
                ? _empty(context)
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(lang.flag,
                                      style: const TextStyle(fontSize: 24)),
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
                                    fontSize: 22,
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
                        child: const Text(
                          '📱 この画面をお店の方に見せてください。'
                          '上のタブで言語を切り替えられます。',
                          style: TextStyle(fontSize: 12.5, height: 1.5),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🍽️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              const Text('先にマイ制限を設定してください',
                  style: TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ProfileEditScreen())),
                child: const Text('マイ制限を設定'),
              ),
            ],
          ),
        ),
      );
}
