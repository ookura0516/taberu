import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/safe_item.dart';
import '../models/scan_result.dart';

/// ユーザーの食事制限プロフィールと履歴を保持するプロバイダー。
/// 保存はすべて端末内（shared_preferences）。サーバー通信は一切しない。
class ProfileProvider extends ChangeNotifier {
  static const _kActive = 'active_restrictions_v1';
  static const _kDisclaimer = 'disclaimer_accepted_v1';
  static const _kLang = 'preferred_lang_v1';
  static const _kHistory = 'scan_history_v1';
  static const _kSafeList = 'safe_list_v1';
  static const _maxHistory = 30;

  SharedPreferences? _prefs;

  final Set<String> _activeIds = {};
  bool _disclaimerAccepted = false;
  String _langCode = 'en';
  final List<ScanResult> _history = [];
  final List<SafeItem> _safeList = [];

  Set<String> get activeIds => _activeIds;
  bool get disclaimerAccepted => _disclaimerAccepted;
  bool get hasProfile => _activeIds.isNotEmpty;
  String get langCode => _langCode;
  List<ScanResult> get history => List.unmodifiable(_history);

  /// 「また食べたい」で保存した記録（新しい順）。履歴の30件上限とは無関係に残す。
  List<SafeItem> get safeList => List.unmodifiable(_safeList);

  bool isActive(String id) => _activeIds.contains(id);

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _activeIds
      ..clear()
      ..addAll(_prefs!.getStringList(_kActive) ?? const []);
    _disclaimerAccepted = _prefs!.getBool(_kDisclaimer) ?? false;
    _langCode = _prefs!.getString(_kLang) ?? 'en';
    _loadHistory();
    _loadSafeList();
    notifyListeners();
  }

  void toggle(String id) {
    if (_activeIds.contains(id)) {
      _activeIds.remove(id);
    } else {
      _activeIds.add(id);
    }
    _prefs?.setStringList(_kActive, _activeIds.toList());
    notifyListeners();
  }

  Future<void> acceptDisclaimer() async {
    _disclaimerAccepted = true;
    await _prefs?.setBool(_kDisclaimer, true);
    notifyListeners();
  }

  void setLang(String code) {
    _langCode = code;
    _prefs?.setString(_kLang, code);
    notifyListeners();
  }

  void addHistory(ScanResult result) {
    _history.insert(0, result);
    while (_history.length > _maxHistory) {
      _history.removeLast();
    }
    _saveHistory();
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _prefs?.remove(_kHistory);
    notifyListeners();
  }

  // ── セーフリスト ──

  /// スキャン結果を「また食べたい」として保存する。
  SafeItem addSafe(ScanResult result, {String? name, String store = '', String note = ''}) {
    final item = SafeItem(
      id: 'safe_${DateTime.now().microsecondsSinceEpoch}',
      name: (name?.trim().isNotEmpty ?? false)
          ? name!.trim()
          : defaultSafeName(result.rawText),
      verdict: result.overall,
      savedAt: DateTime.now(),
      store: store.trim(),
      note: note.trim(),
      restrictionIds: result.hits.map((h) => h.restrictionId).toList(),
    );
    _safeList.insert(0, item);
    _saveSafeList();
    notifyListeners();
    return item;
  }

  void updateSafe(SafeItem item) {
    final i = _safeList.indexWhere((e) => e.id == item.id);
    if (i < 0) return;
    _safeList[i] = item;
    _saveSafeList();
    notifyListeners();
  }

  void removeSafe(String id) {
    _safeList.removeWhere((e) => e.id == id);
    _saveSafeList();
    notifyListeners();
  }

  void _loadSafeList() {
    final raw = _prefs?.getString(_kSafeList);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _safeList
        ..clear()
        ..addAll(list.map((e) => SafeItem.fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // 壊れていたら無視（セーフリストが無いだけでアプリは動く）。
    }
  }

  void _saveSafeList() {
    _prefs?.setString(
        _kSafeList, jsonEncode(_safeList.map((e) => e.toJson()).toList()));
  }

  // ── 履歴の永続化（JSON） ──
  void _loadHistory() {
    final raw = _prefs?.getString(_kHistory);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _history
        ..clear()
        ..addAll(list.map((e) => _resultFromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // 壊れていたら無視
    }
  }

  void _saveHistory() {
    final raw = jsonEncode(_history.map(_resultToJson).toList());
    _prefs?.setString(_kHistory, raw);
  }

  Map<String, dynamic> _resultToJson(ScanResult r) => {
        'text': r.rawText,
        'overall': r.overall.index,
        'time': r.time.millisecondsSinceEpoch,
        'hits': r.hits
            .map((h) => {
                  'id': h.restrictionId,
                  'v': h.verdict.index,
                  'd': h.dangerMatches,
                  'c': h.cautionMatches,
                })
            .toList(),
      };

  ScanResult _resultFromJson(Map<String, dynamic> j) => ScanResult(
        rawText: j['text'] as String? ?? '',
        overall: Verdict.values[j['overall'] as int? ?? 1],
        time: DateTime.fromMillisecondsSinceEpoch(j['time'] as int? ?? 0),
        hits: ((j['hits'] as List<dynamic>?) ?? [])
            .map((e) => RestrictionHit(
                  restrictionId: e['id'] as String,
                  verdict: Verdict.values[e['v'] as int],
                  dangerMatches: List<String>.from(e['d'] as List? ?? const []),
                  cautionMatches:
                      List<String>.from(e['c'] as List? ?? const []),
                ))
            .toList(),
      );
}
