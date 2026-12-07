import 'package:flutter/foundation.dart';

import '../core/settings_repository.dart';
import '../models/settings.dart';

/// 本机配置的读写入口。
///
/// 视图只从这里拿 [Settings] 快照，不再直接触碰仓储或 `settings.json`。
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;
  Settings _settings = const Settings();

  Settings get settings => _settings;

  Future<void> load() async {
    _settings = await _repository.load();
    notifyListeners();
  }

  Future<void> save(Settings settings) async {
    _settings = settings;
    notifyListeners();
    await _repository.save(settings);
  }
}
