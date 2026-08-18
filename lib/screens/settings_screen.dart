import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/phrases_catalog.dart';
import '../monetize/pro_upgrade_tile.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';
import 'profile_edit_screen.dart';
import 'package:ookura_compat/ookura_compat.dart';
import 'package:ookura_review/ookura_review.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final lang = kPhraseLangByCode[profile.langCode] ?? kPhraseLangs.first;
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
        children: [
          const NoticeBanner(),
          ListTile(
            leading: const Icon(Icons.tune, color: kBrand),
            title: const Text('マイ制限を編集'),
            subtitle: Text('${profile.activeIds.length}件を選択中'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.translate, color: kBrand),
            title: const Text('フレーズカードの言語'),
            subtitle: Text('${lang.flag} ${lang.name}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickLang(context),
          ),
          const Divider(),
          const ProUpgradeTile(accentColor: kBrand),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.star_outline, color: kBrand),
            title: const Text('レビューを書く'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => ReviewModule.instance.openStoreListing(),
          ),
          // バージョンは PackageInfo から出す（固定文字列は必ず古くなる）。
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snap) => AboutListTile(
            icon: const Icon(Icons.info_outline, color: kBrand),
            applicationName: 'TABERU?',
            applicationVersion: snap.hasData
                ? 'v${snap.data!.version} (${snap.data!.buildNumber})'
                : '',
            applicationLegalese: '© 2026 TABERU?\n食事制限スキャナー',
            aboutBoxChildren: const [
              SizedBox(height: 12),
              Text(
                'メニューや食品パッケージを撮影し、アレルギー・ヴィーガン・'
                'ハラール・グルテンフリーなどの制限に照らして判定します。'
                'OCR・判定はすべて端末内で行い、データを外部に送信しません。',
                style: TextStyle(height: 1.5),
              ),
            ],
            child: const Text('このアプリについて'),
            ),
          ),
          const MoreAppsTile(),
          const ListTile(
            leading: Icon(Icons.lock_outline, color: kBrand),
            title: Text('プライバシー'),
            subtitle: Text('すべて端末内で処理。通信・外部送信はありません。'),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Text(
              '⚠️ 本アプリの判定は補助情報です。OCRの誤読、表示外の原材料、'
              '微量混入、調理時の交差接触は検出できません。健康に関わる場合は'
              '必ずお店・製造元にご確認ください。',
              style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.5),
            ),
          ),
        ],
          ),
        ),
      ),
    );
  }

  void _pickLang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final l in kPhraseLangs)
              ListTile(
                leading: Text(l.flag, style: const TextStyle(fontSize: 22)),
                title: Text(l.name),
                onTap: () {
                  context.read<ProfileProvider>().setLang(l.code);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }
}
