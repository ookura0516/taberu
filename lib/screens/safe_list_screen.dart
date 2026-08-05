import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/safe_item.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';

/// 「食べられたものリスト」。星を付けた記録を検索して見返す。
class SafeListScreen extends StatefulWidget {
  const SafeListScreen({super.key});

  @override
  State<SafeListScreen> createState() => _SafeListScreenState();
}

class _SafeListScreenState extends State<SafeListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final items = filterSafeItems(profile.safeList, _query);
    final fmt = DateFormat('yyyy/M/d');

    return Scaffold(
      appBar: AppBar(title: const Text('食べられたものリスト')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: '商品名・店名・メモで検索',
                isDense: true,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        profile.safeList.isEmpty
                            ? '判定のあとに星を付けると、\nここに「食べられたもの」が貯まります。'
                            : '見つかりませんでした',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 15, height: 1.6),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final e = items[i];
                      final style = VerdictStyle.of(e.verdict);
                      final sub = [
                        if (e.store.isNotEmpty) e.store,
                        if (e.note.isNotEmpty) e.note,
                      ].join('・');
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                style.color.withValues(alpha: 0.15),
                            child: Icon(style.icon, color: style.color),
                          ),
                          title: Text(e.name,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            sub.isEmpty ? fmt.format(e.savedAt) : sub,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: PopupMenuButton<String>(
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('編集')),
                              PopupMenuItem(value: 'delete', child: Text('削除')),
                            ],
                            onSelected: (v) async {
                              if (v == 'edit') {
                                final edited =
                                    await showSafeItemEditor(context, e);
                                if (edited != null && context.mounted) {
                                  context
                                      .read<ProfileProvider>()
                                      .updateSafe(edited);
                                }
                              } else if (v == 'delete') {
                                context.read<ProfileProvider>().removeSafe(e.id);
                              }
                            },
                          ),
                          onTap: () async {
                            final edited = await showSafeItemEditor(context, e);
                            if (edited != null && context.mounted) {
                              context.read<ProfileProvider>().updateSafe(edited);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// 名前・店・メモを編集するシート。保存されたら更新後の item を返す。
Future<SafeItem?> showSafeItemEditor(BuildContext context, SafeItem item) {
  final nameC = TextEditingController(text: item.name);
  final storeC = TextEditingController(text: item.store);
  final noteC = TextEditingController(text: item.note);
  return showModalBottomSheet<SafeItem>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('食べられたものの記録',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(
            controller: nameC,
            autofocus: true,
            decoration: const InputDecoration(labelText: '商品名・料理名'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: storeC,
            decoration: const InputDecoration(labelText: '店名・買った場所（任意）'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: noteC,
            decoration:
                const InputDecoration(labelText: 'メモ（任意）', hintText: 'ソース抜きで注文'),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(
              item.copyWith(
                name: nameC.text.trim().isEmpty ? item.name : nameC.text,
                store: storeC.text,
                note: noteC.text,
              ),
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    ),
  );
}
