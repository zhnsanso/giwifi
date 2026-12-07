import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:giwifi_ua_switcher/core/auth_service.dart';

String _formPage() => '''
<html><body>
<form id="loginForm">
<input type="hidden" name="sign" value="sig123">
<input type="hidden" name="sta_ip" value="10.0.0.1">
<input type="hidden" name="iv" value="0123456789abcdef">
<input type="hidden" name="login_type" value="1">
<input type="password" name="user_password">
</form>
</body></html>
''';

void main() {
  test('autoSwitch：已在线时不再询问，直接注销并重新认证', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final base = 'http://127.0.0.1:${server.port}';
    var logoutPosts = 0;
    var loginPosts = 0;
    var online = true;
    var confirmCalled = false;

    server.listen((req) async {
      final path = req.uri.path;
      try {
        if (path == '/gportal/web/login' && req.uri.query.isEmpty) {
          req.response.headers.contentType = ContentType.html;
          req.response.write(
            online
                ? '<html><body><a href="/gportal/web/logout">注销</a></body></html>'
                : _formPage(),
          );
        } else if (path == '/gportal/web/login') {
          req.response.headers.contentType = ContentType.html;
          req.response.write(_formPage());
        } else if (path == '/gportal/web/logout') {
          final start = DateTime.now().millisecondsSinceEpoch ~/ 1000;
          req.response.headers.contentType = ContentType.html;
          req.response.write(
            online
                ? '<html><input type="hidden" name="si" value="abc123">'
                    '<div id="online_duration" data-timestamp="$start">'
                    'online_duration</div></html>'
                : _formPage(),
          );
        } else if (path == '/gportal/Web/logoutAction') {
          logoutPosts++;
          online = false;
          req.response.write(jsonEncode(<String, dynamic>{'status': 1}));
        } else if (path == '/gportal/Web/loginAction') {
          loginPosts++;
          online = true;
          req.response.write(jsonEncode(<String, dynamic>{
            'status': 1,
            'info': '认证成功',
            'data': <String, dynamic>{},
          }));
        } else {
          req.response.statusCode = 404;
        }
        await req.response.close();
      } catch (_) {
        await req.response.close();
      }
    });

    final auth = AuthService(
      baseUrl: base,
      portalCooldown: const Duration(milliseconds: 300),
    );
    final result = await auth.login(
      username: 'test2024',
      password: 'TestPass123@',
      userAgent: 'TestUA',
      autoSwitch: true,
      onSwitchConfirm: () async {
        confirmCalled = true;
        return false;
      },
    );
    await server.close(force: true);

    expect(result.success, isTrue);
    expect(confirmCalled, isFalse, reason: 'autoSwitch 不应回调界面确认');
    expect(logoutPosts, 1);
    expect(loginPosts, 1);
  });
}
