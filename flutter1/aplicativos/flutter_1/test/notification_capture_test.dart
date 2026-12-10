import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:familyshield/core/local_repository.dart';
import 'package:familyshield/core/notification_capture.dart';
import 'app_test.dart' show MemoryPreferences;

class FakeCapture implements CaptureBridge {
  @override
  bool supported = true;
  final events = StreamController<void>.broadcast();
  @override
  Stream<void> get changes => events.stream;
  bool enabled = false, granted = false, connected = false, failAck = false;
  int acknowledgements = 0;
  final pending = <Map<String, Object>>[
    {
      'id': 'wa_test',
      'message': 'Pai, troquei de número, pague o Pix agora',
      'source': 'WhatsApp Business',
      'time': 1700000000000,
    },
  ];
  @override
  Future<Object?> invoke(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    switch (method) {
      case 'status':
        return {
          'enabled': enabled,
          'granted': granted,
          'connected': connected,
          'notificationsAllowed': true,
        };
      case 'pending':
        return pending.toList();
      case 'setEnabled':
        enabled = arguments!['enabled'] as bool;
      case 'acknowledge':
        if (failAck) throw StateError('interrupted');
        acknowledgements++;
        pending.removeWhere(
          (e) => (arguments!['ids'] as List).contains(e['id']),
        );
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'captura só confirma depois de persistir e recupera falha de disco',
    () async {
      final bridge = FakeCapture();
      final capture = NotificationCapture(bridge: bridge);
      final disk = MemoryPreferences()..fail = true;
      final repo = LocalRepository(disk, capture: capture);
      await capture.start(repo);
      expect(bridge.acknowledgements, 0);
      expect(repo.analyses, isEmpty);
      expect(capture.error, isNotNull);
      disk.fail = false;
      await capture.refresh();
      expect(bridge.acknowledgements, 1);
      final reopened = LocalRepository(disk);
      await reopened.load();
      expect(reopened.analyses.single.source, 'WhatsApp Business');
      expect(reopened.analyses.single.score, 92);
      repo.dispose();
      reopened.dispose();
      await bridge.events.close();
    },
  );
  test(
    'repetição após falha no acknowledgement não duplica histórico',
    () async {
      final bridge = FakeCapture()..failAck = true;
      final capture = NotificationCapture(bridge: bridge);
      final repo = LocalRepository(MemoryPreferences(), capture: capture);
      await capture.start(repo);
      expect(repo.analyses.length, 1);
      await repo.putAnalysis(
        repo.analyses.single.verified({'A01': true}, 'Pedido a verificar', 40),
      );
      bridge.failAck = false;
      await capture.refresh();
      expect(repo.analyses.length, 1);
      expect(repo.analyses.single.answers, {'A01': true});
      expect(repo.analyses.single.score, 40);
      expect(bridge.pending, isEmpty);
      repo.dispose();
      await bridge.events.close();
    },
  );
  test('proteção ativa exige habilitação, autorização e conexão', () async {
    final bridge = FakeCapture();
    final capture = NotificationCapture(bridge: bridge);
    final repo = LocalRepository(MemoryPreferences(), capture: capture);
    await capture.start(repo);
    await capture.setEnabled(true);
    expect(capture.active, false);
    bridge.granted = true;
    await capture.refresh();
    expect(capture.active, false);
    bridge.connected = true;
    await capture.refresh();
    expect(capture.active, true);
    await capture.setEnabled(false);
    expect(capture.active, false);
    repo.dispose();
    await bridge.events.close();
  });
}
