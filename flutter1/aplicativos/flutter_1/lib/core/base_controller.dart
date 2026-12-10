import 'package:flutter/foundation.dart';

abstract class BaseController extends ChangeNotifier {
  bool busy = false;
  String? error;
  bool _disposed = false;
  Future<bool> execute(
    Future<void> Function() action, {
    String failureMessage = 'Não foi possível salvar. Tente novamente.',
  }) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (_) {
      error = failureMessage;
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
