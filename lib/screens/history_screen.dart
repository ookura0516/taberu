import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/profile_provider.dart';
import '../theme.dart';
import 'result_screen.dart';
import 'safe_list_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final history = profile.history;
    final fmt = DateFormat('M/d HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('スキャン履歴'),
        actions: [
          IconButton(
            tooltip: '食べられたものリスト',
            icon: const Icon(Icons.star_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SafeListScreen()),
            ),
          ),
          if (history.isNotEmpty)
            IconButton(
              tooltip: '履歴を消去',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: history.isEmpty
          ? const Center(
              child: Text('まだ履歴がありません',
                  style: TextStyle(color: Colors.black54, fontSize: 15)),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: history.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final r = history[i];
                final style = VerdictStyle.of(r.overall);
                final snippet = r.rawText
                    .replaceAll('\n', ' ')
                    .trim();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: style.color.withValues(alpha: 0.15),
                      child: Icon(style.icon, color: style.color),
                    ),
                    title: Text(style.label,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: style.color)),
                    subtitle: Text(
                      snippet.isEmpty ? '（テキストなし）' : snippet,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(fmt.format(r.time),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black45)),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ResultScreen(result: r))),
                  ),
                );
              },
            ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('履歴を消去しますか？'),
        content: const Text('すべてのスキャン履歴を削除します。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          FilledButton(
            onPressed: () {
              context.read<ProfileProvider>().clearHistory();
              Navigator.pop(ctx);
            },
            child: const Text('消去'),
          ),
        ],
      ),
    );
  }
}
