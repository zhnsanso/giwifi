import 'package:url_launcher/url_launcher.dart';

/// 用系统默认浏览器打开链接。
///
/// `url_launcher` 只允许在本目录出现；业务与视图代码调用这个函数即可。
Future<bool> openExternalUrl(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
