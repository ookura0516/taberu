import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/restrictions_catalog.dart';
import '../logic/matcher.dart';
import '../logic/ocr_service.dart';
import '../monetize/ad_service.dart';
import '../providers/profile_provider.dart';
import '../theme.dart';
import 'profile_edit_screen.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  OcrScript _script = OcrScript.latin;
  bool _busy = false;

  Future<void> _scan(ImageSource source) async {
    final profile = context.read<ProfileProvider>();
    if (profile.activeIds.isEmpty) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 92,
        maxWidth: 2400,
      );
      if (picked == null) return;
      setState(() => _busy = true);
      final text = await OcrService.recognize(picked.path, _script);
      if (!mounted) return;
      final result = Matcher.evaluate(
        rawText: text,
        activeIds: profile.activeIds,
      );
      profile.addHistory(result);
      setState(() => _busy = false);
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
      AdService.instance.maybeShowInterstitial();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('読み取りに失敗しました: $e')));
    }
  }

  Future<void> _manualInput() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('原材料・メニューを入力'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '原材料名やメニューのテキストを貼り付け／入力',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: const Text('判定する')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    final profile = context.read<ProfileProvider>();
    final result =
        Matcher.evaluate(rawText: text, activeIds: profile.activeIds);
    profile.addHistory(result);
    if (!mounted) return;
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final active = profile.activeIds;
    return Scaffold(
      appBar: AppBar(
        title: const Text('TABERU?'),
        actions: [
          IconButton(
            tooltip: 'マイ制限を編集',
            icon: const Icon(Icons.tune),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileEditScreen())),
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _activeCard(context, active),
              const SizedBox(height: 20),
              _scriptSelector(),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: active.isEmpty ? null : () => _scan(ImageSource.camera),
                icon: const Icon(Icons.camera_alt, size: 26),
                label: const Text('カメラで撮って判定'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    active.isEmpty ? null : () => _scan(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text('写真ライブラリから選ぶ'),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50)),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: active.isEmpty ? null : _manualInput,
                icon: const Icon(Icons.keyboard),
                label: const Text('文字で入力して判定'),
              ),
              const SizedBox(height: 24),
              _tip(),
            ],
          ),
          if (_busy)
            Container(
              color: Colors.black45,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text('文字を読み取って判定中…',
                        style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _activeCard(BuildContext context, Set<String> active) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.fact_check, color: kBrand, size: 20),
                const SizedBox(width: 8),
                const Text('判定に使うマイ制限',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${active.length}件',
                    style: const TextStyle(color: Colors.black54)),
              ],
            ),
            const SizedBox(height: 12),
            if (active.isEmpty)
              const Text('制限が選ばれていません。右上のスライダーから設定してください。',
                  style: TextStyle(color: Colors.black54))
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in active)
                    if (kRestrictionById[id] != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                            '${kRestrictionById[id]!.emoji} ${kRestrictionById[id]!.label}',
                            style: const TextStyle(fontSize: 12.5)),
                        backgroundColor: kBrand.withValues(alpha: 0.08),
                        side: BorderSide(color: kBrand.withValues(alpha: 0.3)),
                      ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _scriptSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text('メニューの言語（OCR）',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        SegmentedButton<OcrScript>(
          segments: [
            for (final s in OcrScript.values)
              ButtonSegment(value: s, label: Text(s.label, style: const TextStyle(fontSize: 12))),
          ],
          selected: {_script},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _script = s.first),
        ),
      ],
    );
  }

  Widget _tip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kBrand.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: kBrand, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'コツ：原材料表示やメニューの文字がはっきり写るように、明るい場所で近づけて撮影してください。'
              '言語に合わせて上の「メニューの言語」を切り替えると認識精度が上がります。',
              style: TextStyle(fontSize: 12.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
