import 'dart:async';
import 'dart:io';

/// 用户主动停止了正在进行的认证请求。
class AuthCancelledException implements Exception {
  const AuthCancelledException();

  @override
  String toString() => '认证已停止';
}

/// 门户请求的可识别失败。视图只消费 [userFacingMessage]。
sealed class PortalException implements Exception {
  const PortalException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 连不上认证服务器（未连接校园网、服务器不可达）。
final class PortalUnreachable extends PortalException {
  const PortalUnreachable() : super('无法连接认证服务器，请确认已连接校园网 WiFi');
}

final class PortalTimeout extends PortalException {
  const PortalTimeout() : super('连接认证服务器超时，请稍后重试');
}

/// 页面结构与预期不符：缺 iv/sign、重定向循环等。
final class PortalProtocolChanged extends PortalException {
  const PortalProtocolChanged(String detail) : super('门户页面结构可能已变化：$detail');
}

final class PortalHttpStatus extends PortalException {
  const PortalHttpStatus(this.statusCode) : super('认证服务器返回 HTTP $statusCode');

  final int statusCode;
}

/// 门户明确拒绝了认证请求，并给出错误码。
final class LoginRejected extends PortalException {
  const LoginRejected(this.resultCode, String message) : super(message);

  final String resultCode;
}

/// 把任意异常映射成一句用户能看懂的话。
String userFacingMessage(Object error) {
  if (error is PortalException) return error.message;
  if (error is AuthCancelledException) return '认证已停止';
  if (error is SocketException) return '无法连接认证服务器，请确认已连接校园网 WiFi';
  if (error is TimeoutException) return '连接认证服务器超时，请稍后重试';
  if (error is HttpException) return '认证请求失败：${error.message}';
  return '请求异常：$error';
}
