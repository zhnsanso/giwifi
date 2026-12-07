import 'errors.dart';

/// 可打断的认证令牌。
///
/// [cancel] 幂等，回调只执行一次；已取消后再注册的回调会立即执行。
class CancelToken {
  bool _cancelled = false;
  final List<void Function()> _callbacks = <void Function()>[];

  bool get isCancelled => _cancelled;

  void throwIfCancelled() {
    if (_cancelled) throw const AuthCancelledException();
  }

  void onCancel(void Function() callback) {
    if (_cancelled) {
      callback();
    } else {
      _callbacks.add(callback);
    }
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final callback in List<void Function()>.of(_callbacks)) {
      callback();
    }
    _callbacks.clear();
  }
}
