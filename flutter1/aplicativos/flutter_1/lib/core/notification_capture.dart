import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'local_repository.dart';
import 'models.dart';
import 'risk_engine.dart';

abstract class CaptureBridge {
  bool get supported;
  Stream<void> get changes;
  Future<Object?> invoke(String method, [Map<String, Object?>? arguments]);
}

class AndroidCaptureBridge implements CaptureBridge {
  static const channel = MethodChannel('familyshield/capture');
  static const events = EventChannel('familyshield/capture_events');
  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  Stream<void> get changes => events.receiveBroadcastStream().map((_) {});
  @override
  Future<Object?> invoke(String method, [Map<String, Object?>? arguments]) =>
      channel.invokeMethod<Object?>(method, arguments);
}

/// Coordinates native durable inbox -> Dart history; never acknowledges before save.
class NotificationCapture extends ChangeNotifier with WidgetsBindingObserver {
  NotificationCapture({CaptureBridge? bridge})
    : bridge = bridge ?? AndroidCaptureBridge();
  final CaptureBridge bridge;
  LocalRepository? _repository;
  StreamSubscription<void>? _events;
  bool enabled = false,
      granted = false,
      connected = false,
      notificationsAllowed = false,
      storageError = false;
  bool busy = false, _disposed = false, _again = false;
  Future<void>? _refreshing;
  String? error;
  bool overlayEnabled = false, overlayGranted = false;
  String lastAlert = 'Nenhum alerta real avaliado ainda.';
  DateTime? lastAlertAt;
  bool get supported => bridge.supported;
  bool get active => supported && enabled && granted && connected;
  String get description => !supported
      ? 'Disponível no Android'
      : !enabled
      ? 'Captura desativada'
      : !granted
      ? 'Autorize o acesso nas configurações do Android'
      : !connected
      ? 'Aguardando conexão com o Android'
      : 'WhatsApp e WhatsApp Business · captura ativa';
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> start(LocalRepository repository) async {
    if (_repository != null || !supported) return;
    _repository = repository;
    WidgetsBinding.instance.addObserver(this);
    _events = bridge.changes.listen(
      (_) {
        unawaited(refresh());
      },
      onError: (Object _) {
        error =
            'Não foi possível acompanhar a captura. Reabra o app para tentar novamente.';
        _notify();
      },
    );
    try {
      await bridge.invoke('setAlerts', {'enabled': repository.alertsEnabled});
    } catch (_) {
      error = 'Não foi possível sincronizar os alertas.';
    }
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  Future<void> refresh() {
    if (!supported || _disposed) return Future.value();
    if (_refreshing != null) {
      _again = true;
      return _refreshing!;
    }
    final task = _refresh();
    _refreshing = task;
    return task.whenComplete(() {
      _refreshing = null;
    });
  }

  Future<void> _refresh() async {
    do {
      _again = false;
      try {
        final status = Map<String, dynamic>.from(
          await bridge.invoke('status') as Map,
        );
        enabled = status['enabled'] == true;
        granted = status['granted'] == true;
        connected = status['connected'] == true;
        notificationsAllowed = status['notificationsAllowed'] == true;
        storageError = status['storageError'] == true;
        overlayEnabled = status['overlayEnabled'] == true;
        overlayGranted = status['overlayGranted'] == true;
        lastAlert =
            status['lastAlert'] as String? ??
            'Nenhum alerta real avaliado ainda.';
        final timestamp = (status['lastAlertAt'] as num?)?.toInt() ?? 0;
        lastAlertAt = timestamp > 0
            ? DateTime.fromMillisecondsSinceEpoch(timestamp)
            : null;
        final repo = _repository;
        if (repo != null) {
          final raw = await bridge.invoke('pending') as List;
          final incoming = <MessageAnalysis>[];
          for (final entry in raw) {
            final j = Map<String, dynamic>.from(entry as Map);
            final id = j['id'] as String,
                text = j['message'] as String,
                source = j['source'] as String;
            if (!id.startsWith('wa_') ||
                !{'WhatsApp', 'WhatsApp Business'}.contains(source) ||
                text.trim().isEmpty) {
              throw const FormatException('Notificação inválida');
            }
            final analyzed = RiskEngine().analyze(text, source: source);
            incoming.add(
              MessageAnalysis(
                id: id,
                message: analyzed.message,
                category: analyzed.category,
                score: analyzed.score,
                signals: analyzed.signals,
                createdAt: DateTime.fromMillisecondsSinceEpoch(
                  (j['time'] as num).toInt(),
                ),
                source: source,
              ),
            );
          }
          if (incoming.isNotEmpty) {
            await repo.importCaptured(incoming);
            await bridge.invoke('acknowledge', {
              'ids': incoming.map((e) => e.id).toList(),
            });
          }
        }
        error = null;
      } catch (_) {
        error =
            'Não foi possível sincronizar as notificações. Os registros pendentes serão tentados novamente.';
        _again = false;
      }
      _notify();
    } while (_again && !_disposed);
  }

  Future<bool> setEnabled(bool value) async {
    if (!supported || busy) return false;
    busy = true;
    error = null;
    _notify();
    try {
      await bridge.invoke('setEnabled', {'enabled': value});
      await refresh();
      return error == null;
    } catch (_) {
      error = 'Não foi possível alterar a captura. Tente novamente.';
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> openSettings() => _action('openSettings');
  Future<bool> openOverlaySettings() => _action('openOverlaySettings');
  Future<bool> setOverlay(bool value) async {
    if (!supported || busy) return false;
    busy = true;
    _notify();
    try {
      await bridge.invoke('setOverlay', {'enabled': value});
      await refresh();
      return error == null;
    } catch (_) {
      error = 'Não foi possível alterar o aviso na tela.';
      return false;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<bool> openAlertSettings() => _action('openAlertSettings');
  Future<bool> requestAlertsPermission() => _action('requestAlertsPermission');
  Future<bool> _action(String method) async {
    if (!supported) return false;
    try {
      final result = await bridge.invoke(method);
      await refresh();
      return result != false;
    } catch (_) {
      error = 'Não foi possível abrir a permissão no Android.';
      _notify();
      return false;
    }
  }

  Future<void> setAlerts(bool value) async {
    if (supported && _repository != null) {
      await bridge.invoke('setAlerts', {'enabled': value});
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _events?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
