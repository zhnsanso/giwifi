import 'package:flutter/widgets.dart';

import 'app_controller.dart';

/// 把 [AppController] 注入 widget 树。
///
/// 只需在根组件包一层；后代用 `AppScope.of(context)` 取状态。
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未挂载：请在 bootstrap 中包裹应用');
    return scope!.notifier!;
  }
}
