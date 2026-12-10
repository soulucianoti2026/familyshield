import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'notification_capture.dart';

/// One versioned snapshot, awaited before reporting a successful save.
class LocalRepository extends ChangeNotifier {
  LocalRepository(this.preferences, {NotificationCapture? capture})
    : capture = capture ?? NotificationCapture();
  final SharedPreferencesAsync preferences;
  final NotificationCapture capture;
  static const storageKey = 'familyshield.v1';
  String name = '', email = '', phone = '', keyword = '';
  bool onboarded = false;
  bool alertsEnabled = true, automaticHelp = false;
  List<TrustedContact> contacts = [];
  List<MessageAnalysis> analyses = [];
  Map<String, dynamic> questionnaireDraft = {};
  Future<void> _pending = Future.value();

  Future<void> load() async {
    final raw = await preferences.getString(storageKey);
    if (raw == null) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    if (j['version'] != 1) {
      throw const FormatException('Versão dos dados não suportada.');
    }
    name = j['name'] as String;
    email = j['email'] as String;
    phone = j['phone'] as String;
    keyword = j['keyword'] as String? ?? '';
    onboarded = j['onboarded'] == true;
    alertsEnabled = j['alertsEnabled'] as bool? ?? true;
    automaticHelp = j['automaticHelp'] as bool? ?? false;
    contacts = (j['contacts'] as List)
        .map(
          (e) => TrustedContact.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    analyses = (j['analyses'] as List)
        .map(
          (e) => MessageAnalysis.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    questionnaireDraft = Map<String, dynamic>.from(
      j['questionnaireDraft'] as Map? ?? {},
    );
    notifyListeners();
  }

  Future<void> save() {
    final snapshot = jsonEncode({
      'version': 1,
      'name': name,
      'email': email,
      'phone': phone,
      'keyword': keyword,
      'onboarded': onboarded,
      'alertsEnabled': alertsEnabled,
      'automaticHelp': automaticHelp,
      'contacts': contacts.map((e) => e.toJson()).toList(),
      'analyses': analyses.map((e) => e.toJson()).toList(),
      'questionnaireDraft': questionnaireDraft,
    });
    final task = _pending.then(
      (_) => preferences.setString(storageKey, snapshot),
    );
    _pending = task.catchError((Object _) {});
    return task.then((_) => notifyListeners());
  }

  Future<void> putAnalysis(MessageAnalysis analysis) async {
    final previous = analyses;
    analyses = [
      analysis,
      ...analyses.where((e) => e.id != analysis.id),
    ].take(200).toList();
    try {
      await save();
    } catch (_) {
      analyses = previous;
      rethrow;
    }
  }

  Future<void> importCaptured(List<MessageAnalysis> incoming) async {
    final previous = analyses;
    final byId = {
      for (final a in incoming) a.id: a,
      for (final a in analyses) a.id: a,
    };
    analyses = byId.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    analyses = analyses.take(200).toList();
    try {
      await save();
    } catch (_) {
      analyses = previous;
      rethrow;
    }
  }

  @override
  void dispose() {
    capture.dispose();
    super.dispose();
  }
}
