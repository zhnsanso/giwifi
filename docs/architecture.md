# 架构

本项目是岭南师范学院 GiWiFi 门户的认证客户端。目标形态是**纯 Dart 跨平台应用**：Android、Windows、
Linux、macOS 共用一份 `lib/`，**不含 iOS**，也不维护第二套原生实现。

约束优先于结构：**门户行为以实测为准**、**平台目录只放 Flutter 默认 runner**、**发布物不含构建产物**。
界面与主题对齐 FlClash，视觉规则见 [ui.md](ui.md)。

目标是在不改门户行为的前提下，把现在混在一个 `State` 里的四层拆开：视图、状态、领域/传输、持久化。
本文描述目标态与迁移路线；未完成的阶段在「迁移」一节标明，不要按目标态假设代码已存在。

## 平台

| 平台 | 目录 | 形态 | 状态 |
| --- | --- | --- | --- |
| Android | `android/` | 手机 / 平板，底部导航 | 已有，默认模板 |
| Windows | `windows/` | 桌面，侧栏 + 系统标题栏 | 已有，默认模板 |
| Linux | `linux/` | 桌面，侧栏 | **P4 生成** |
| macOS | `macos/` | 桌面，侧栏 | 已有，默认模板 |
| iOS | `ios/` | — | **P4 删除** |

「纯 Dart」的边界：

- 业务、状态、界面、持久化全部写在 `lib/` 的 Dart 代码里。平台目录只放 Flutter 生成的 runner，
  **不写自定义 C++ / Swift / Kotlin**，不改窗口过程，不注册自绘平台视图。
- **不新增平台插件。** 当前只有 `path_provider`（配置目录）与 `url_launcher`（打开仓库）两个，
  都是平台桥接，统一收敛到 `core/platform/`，测试用内存实现替换。HTTP 只用 `dart:io` 的 `HttpClient`。
- `windows-lite/`（独立的 C# WinForms 客户端）已移除。需要时拆成独立仓库，不要放回本仓库。
- 平台差异只允许出现在两处：`core/platform/`（目录、打开链接）与壳层断点（`views/shell/`）。
  业务代码里不出现 `Platform.isWindows` 之类的分支。
- `tool/` 下的 Python 脚本是开发工具（测试向量、图标、测试字体），不参与构建，不受上述限制。

平台矩阵与 FlClash 相同，壳层与断点的取值可直接采用；实现仍用本仓库自己的组件，
不引入它的依赖（差异表见 `ui.md`）。

## 现状

P2 完成后，`lib/` 有 37 个 Dart 文件、2,753 行；测试 14 个文件、49 个用例全绿。
最大单文件是 `core/portal/portal_client.dart`（402 行）；页面已按区块拆到 `views/home/`，
`core/` 之外没有文件超过 300 行。

| 文件 | 行数 | 现在承担 |
| --- | ---: | --- |
| `lib/main.dart` | 3 | 只调 `bootstrap()` |
| `lib/bootstrap.dart` | 9 | 装配 `AppController`、读一次配置、挂载应用 |
| `lib/app.dart` | 23 | `AppScope` + `MaterialApp`（P3 换成 `AppShell`） |
| `lib/providers/app_controller.dart` | 43 | 根状态，转发三个子控制器的通知 |
| `lib/providers/auth_controller.dart` | 163 | 认证动作、`LoginStage`/`LoginOutcome`、在线状态、写记录 |
| `lib/providers/settings_controller.dart` | 19 | 配置快照与保存 |
| `lib/providers/log_controller.dart` | 27 | 记录列表，先改内存再落盘 |
| `lib/views/home_page.dart` | 294 | 表单草稿、保活定时器、换绑/切换对话框 |
| `lib/views/home/*.dart` | 817 | 页头、设备、账号、自定义 UA、高级设置、操作行、横幅、记录、页脚 |
| `lib/core/auth_service.dart` | 170 | 认证流程：重试、换绑、冷却、已在线切换 |
| `lib/core/portal/portal_client.dart` | 402 | 会话 Cookie、重定向、取消、错误归一化、门户动作与响应解析 |
| `lib/core/portal/login_outcome.dart` | 67 | sealed 五分支结局 |
| `lib/core/portal/login_stage.dart` | 10 | 进度七阶段（`idle`…`done`） |
| `lib/core/settings_repository.dart` | 108 | 原子写、单写队列、损坏回落 |
| `lib/core/platform/config_dir.dart` | 14 | 配置目录，唯一引用 `path_provider` 的地方 |
| `lib/core/platform/open_url.dart` | 12 | 打开外部链接，唯一引用 `url_launcher` 的地方 |
| `lib/common/app_log.dart` | 21 | 环形日志（200 条），测试可替换 sink |
| `lib/common/errors.dart` | 38 | 门户异常族与 `userFacingMessage` |
| `lib/models/*.dart` | 143 | `Settings`、`LogEntry`、`DeviceProfile` |
| `lib/theme.dart` | 74 | 旧的品牌金主题（P3 删除） |

`assets/fonts/` 里有 23 MB 的 MiSans（P3 换为系统字体 + 274 KB 的 JetBrainsMono）。

### P0 基线（2026-12-07）

| 项 | 实测值 |
| --- | --- |
| Flutter | 3.50.2 stable（framework `7ba05ddf9b`，engine `30b324ad2b91`） |
| Dart | 3.14.2 |
| 测试 | 7 个文件、21 个用例全绿 |
| golden | `home_desktop.png` `8a0cad8f…`；`home_mobile.png` `574b7480…` |
| analyze | 5 条 `deprecated_member_use` info，无 warning/error |

仓库原有 golden 由更早的引擎生成。在 3.50.2 下重跑只有字形抗锯齿差异：桌面 1,027 px（0.0898%，最大通道差 32），手机 656 px（0.1698%，最大通道差 11），无控件位移，因此按 3.50.2 重生成并作为 P1/P2 的逐字节基准。旧哈希为 `5c2e8536…` / `e15043a2…`。

`analysis_options.yaml` 由 Flutter 3.50 的 `analysis_options_migration` 自动加入 `build/**` 与平台目录排除，属工具迁移，保留。

### 结构性缺陷

1. **`home_page.dart` 一个 `State` 承担 6 件事**，15 个可变字段；`AuthService get _auth` 每次取值
   新建实例，登录、状态检测、保活各持有一个 `HttpClient` 连接池。
2. **`LoginResult` 是 8 字段扁平类**（P1 已解决：`LoginOutcome` 五分支 sealed，`switch` 必须穷尽）。
3. **存储细节泄漏到视图**（P1 只修了存储层；`SettingsService.loadLoginInfo()` 仍返回
   `Map<String, Object>`，页面里仍写 `s[SettingsService.kUsername] as String`，P2 改为构造注入）。
4. **视觉系统与业务耦合**：品牌渐变、金色页头、18 圆角卡片散落在 `home_page.dart`，没有令牌层，
   改一处颜色要动多个 `build` 方法。

### 已确认的缺陷（不是风格问题）

- **进度提示被渲染成失败样式**（P2 已修复）：原 `onStatus` 回调同时设 `_resultSuccess = false`，
  现在 `AuthController` 持有 `(stage, outcome)`，横幅按 `ResultTone.progress` 用中性色。
- **保活会在无人值守时弹窗**（P2 已修复）：`login(autoSwitch: true)` 跳过 `onSwitchConfirm`，
  定时器触发的认证不再卡在对话框上。
- **日志写入放大且可互相覆盖**（P1 已修复）：`SettingsRepository.appendLog` 走 `_serialized`，
  一次读盘、一次原子写。

## 分层

```
views ──▶ providers ──▶ core ──▶ common
  │            │          │         │
  └── ui/theme ┴── models ┘─────────┘
```

依赖单向。`models` 被所有层引用，自己不引用任何层；`common` 不依赖 Flutter 的 widget 层。

| 目录 | 职责 | 允许依赖 |
| --- | --- | --- |
| `views/` | 布局与交互，只读状态、只发动作 | providers, ui, models |
| `providers/` | 状态容器与动作编排，不含 `BuildContext` | core, models, common |
| `core/` | 门户协议、HTTP 会话、认证流程、持久化、平台桥接 | models, common |
| `common/` | 纯函数：日志、异常映射、格式化、取消令牌、串行队列 | 仅 `dart:*` + `foundation` |
| `ui/` | 设计令牌、主题、通用组件（见 `ui.md`） | Flutter SDK + enum |
| `models/` | 不可变数据 + `fromJson`/`toJson`/`copyWith` | 仅 `common` |
| `enum/` | 跨层枚举 | 无 |

`core/`、`common/`、`models/` 已在 P1 建立；`providers/`、`views/` 在 P2 建立；
`ui/`、`enum/` 属于 P3，按需建立，不预建空目录。

`Settings` 不引用 `ui/`：主题模式与色彩风格用 `enum/` 的 `AppThemeMode`、`AppColorStyle` 表达，
`ui/theme` 负责映射到 Flutter 的 `ThemeMode` 与 `DynamicSchemeVariant`。

## 核心设计

### LoginOutcome：用 sealed 表达互斥结局

```dart
sealed class LoginOutcome {
  const LoginOutcome();

  /// 兼容 P1 期间的既有调用点与测试；P2 结束后改用 switch。
  bool get success => this is LoginSuccess;
  String get message;
}

final class LoginSuccess extends LoginOutcome {
  const LoginSuccess({this.onlineDuration, this.raw});

  final String? onlineDuration;
  final Map<String, dynamic>? raw;

  @override
  String get message => onlineDuration == null
      ? '认证成功'
      : '认证成功，当前在线时长 $onlineDuration';
}

final class RebindRequired extends LoginOutcome { /* info, url */ }
final class RedirectRequired extends LoginOutcome { /* url */ }
final class AlreadyOnline extends LoginOutcome { /* message */ }
final class LoginFailed extends LoginOutcome { /* message, resultCode, raw */ }
```

片段省略了各分支的字段与构造：落地时每个分支都必须实现 `message`，并持有该结局独有的数据。

不变量：`switch (outcome)` 必须穷尽五个分支，新增结局时全部调用点编译失败。`success`/`message`
原计划 P2 结束后删除，但 `mobile_switch_test`、`rebind_flow_test` 的断言直接读取这两个成员
（属于门户行为资产，不改），因此保留为只读便捷成员，视图侧不再用它判断成败。

### LoginStage：进度与结果分离

```dart
enum LoginStage {
  idle,
  preparing,
  submitting,
  rebinding,
  coolingDown,
  verifying,
  done,
}
```

`AuthController` 持有 `(stage, outcome)`；视图只把 `stage` 映射为进度文案，把 `outcome` 映射为横幅。
`onStatus(String)` 回调已删除——它同时承担进度与结果，是缺陷一的根因。保活认证走
`login(autoSwitch: true)`，跳过 `onSwitchConfirm`，是缺陷二的修法。

枚举放在 `core/portal/login_stage.dart`（与 `online_status.dart` 同层）而不是 `enum/`：它属于
认证流程的一部分，`core/` 按分层只依赖 `models` 与 `common`，不引用 `enum/`。

### AppScope：零依赖的状态入口

```dart
class AppController extends ChangeNotifier {
  AppController({required this.settings, required this.auth, required this.logs});

  final SettingsController settings;
  final AuthController auth;
  final LogController logs;
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required AppController controller, required super.child})
      : super(notifier: controller);

  static AppController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
```

视图用 `ListenableBuilder(listenable: scope.auth, ...)` 只订阅自己关心的子控制器，重建粒度接近
Riverpod 的 `select`。`AppScope` 是唯一替换点：将来若引入 Riverpod，只改 `bootstrap.dart` 与该类。

### Settings 与 SettingsRepository

```dart
class Settings {
  const Settings({
    this.username = '',
    this.password = '',
    this.serverUrl = 'http://100.100.9.2',
    this.wlanAcName = 'GiWiFi_lnsfHG',
    this.profileId = 'pc',
    this.customUa = '',
    this.remember = true,
    this.keepAlive = false,
    this.themeMode = AppThemeMode.system,
    this.seedColor = 0xFF007AFF,
    this.colorStyle = AppColorStyle.vivid,
    this.pureBlack = false,
  });

  Settings copyWith({String? username, /* … */ bool? keepAlive});

  Map<String, Object?> toJson();
  factory Settings.fromJson(Map<String, Object?> json); // 缺字段回落默认值
}
```

仓储规则：

- 写入必须**原子**：先写同目录 `.tmp` 再替换目标文件，进程中断不得留下半个 JSON。
- 读取失败（文件损坏/权限）返回默认值并记一条 warning，不得抛出到 UI。
- 日志追加走**单写队列**：所有写操作串行，`loadLog` 在内存快照上做，不再二次读盘。
- 配置目录由 `core/platform/config_dir.dart` 提供：Windows `%APPDATA%`、macOS
  `~/Library/Application Support`、Linux `$XDG_CONFIG_HOME`、Android 走 `path_provider`。
- `SettingsService.configDirOverride` 是测试缝，**P2 结束前保留**；之后改为构造注入。

### CancelToken

```dart
class CancelToken {
  bool get isCancelled => _cancelled;

  void throwIfCancelled() {
    if (_cancelled) throw const AuthCancelledException();
  }

  void onCancel(void Function() callback);
  void cancel(); // 幂等，回调只执行一次
}
```

替代 `AuthService._cancelled` + `_activeClient` + `_session` 三处可变字段。`cancel()` 关闭 socket，
这是 Android 上能立即返回的原因，保持不变。

### 错误漏斗

```dart
sealed class PortalException implements Exception { /* message */ }
final class PortalUnreachable extends PortalException {}   // SocketException
final class PortalTimeout extends PortalException {}       // TimeoutException
final class PortalProtocolChanged extends PortalException {} // 缺 iv/sign、页面结构变化
final class PortalHttpStatus extends PortalException { /* statusCode */ }
final class LoginRejected extends PortalException { /* resultCode */ }

String userFacingMessage(Object error);
```

`_friendlyError` 从视图移入 `common/`，新增异常类型只改一处。

## 数据流

1. 用户在状态页点认证 → `AuthController.start()`。
2. 控制器先 `settings.save()`，再 `PortalClient.openSession()`。
3. `AuthService.login()` 拉登录页 → 解析 hidden → 组装表单 → 加密 → POST `loginAction`。
4. 结果判定：`status=1` 仍需复核；`resultCode=124` 走换绑；`40` 跟随跳转；其余按错误返回。
5. 复核以 `logout` 页的 `si` 为唯一在线信号，轮询到上限为止。
6. 控制器发 `stage` 更新，结束写 `outcome`；`LogController` 追加记录；视图只读。

## 门户行为（实测结论，不得"简化"）

- `status=1` **不等于**认证成功，必须再请求 `logout` 页确认 `si` 出现，否则密码错误也会显示成功。
- `logout` 页带 `si` 即在线；带密码框即离线；两者都没有是协议变化（`PortalProtocolChanged`）。
- **PC 端在线时登录页仍渲染表单**，不能凭表单是否存在判断在线状态。
- 移动端 UA 请求首页不含表单，需带 `is_mobile=1&pagetype=login&logintype=1` 重新请求。
- 换绑（124）只能消耗一次，再次返回 124 时等待后重试，不重复提交。
- 门户有自身频率限制（"请5秒后再试"），登录与注销后都要冷却。

## 界面

完整规则在 [ui.md](ui.md)，这里只记与架构相关的约束：

- **三个页面**：状态（默认）、设置、记录。桌面用侧栏切换，移动端用底部导航；断点 600 / 840。
- **状态页是唯一主操作入口**，认证/停止在 Hero 卡片里；设置页只有「保存」；记录页只有「复制/清空」。
- 视觉全部走 `ui/theme/*` 的令牌：`ColorScheme.fromSeed` + 四档表面层级 + 超椭圆圆角 + `AppTextStyle`。
  `views/` 里不写 `Color(0x…)`、`Colors.*`、渐变，也不直接写 `TextStyle(fontSize: …)`。
- 删除品牌渐变页头与金色大色块；品牌金降级为可选 seed，默认 seed 是 FlClash 的 `0xFF007AFF`。
- 进度与结果分离后，Hero 卡片只按 `LoginStage` 换按钮文案与转圈，不再整卡变红。

## 迁移

| 阶段 | 内容 | 闸门 |
| --- | --- | --- |
| P0 ✅ | 安装 Flutter SDK；在未改动 `lib/` 的前提下跑通全部测试 | 已完成：21 个用例全绿；golden 按 3.50.2 重生成并记录哈希 |
| P1 ✅ | 视图之下：`utils/*` → `core/*`；`LoginResult` → sealed `LoginOutcome`；`Settings` + `SettingsRepository`（原子写 + 单写队列）；`AuthService` 拆 `PortalClient` 与流程层；`CancelToken`；`common/` 错误漏斗。视图只把 `_friendlyError` 换成 `userFacingMessage`，布局未动。 | 已完成：38 个用例全绿（新增仓储、`CancelToken`、错误漏斗、穷尽 switch）；golden 哈希未变 |
| P2 ✅ | 已完成：`providers/`（`AppController` + 三个子控制器 + `AppScope`）；`views/home/*` 九个区块组件；`onStatus` → `LoginStage` + `autoSwitch`；`AppLog`；`SettingsService` 删除 | 已完成：49 个用例全绿；golden 哈希未变（`8a0cad8f…` / `574b7480…`） |
| P3 | 视觉：`ui/` 令牌与组件；`AppShell`（侧栏 / 底部导航）；状态、设置、记录三页；MiSans → 系统字体 + JetBrainsMono | 4 张 golden 重生成并人工比对；断点、主题、组件测试；`widget_test` 文案更新 |
| P4 | 平台与收口：删 `ios/`；生成 `linux/`；`apple.yml` 收窄为 macOS；`ci.yml` 矩阵；lint 规则；`analyze` 收口 | 四平台构建通过；仓库无 iOS 目录；`analyze` 无新增 issue |

阶段纪律：

- P1、P2 只动视图之下的代码与视图的**文件切分**，布局零改动，这是 golden 能作为回归闸门的前提。
- P3 是唯一允许重生成 golden 的阶段；重生成时在提交信息里写明差异。
- 一个阶段一个提交，不夹带下一阶段的改动。P4 内部按「平台目录 / CI / 分析收口」分 3 个提交。
- `SettingsService` 已在 P2 删除；`core/` 只依赖 `models` 与 `common`。

### 文件映射

| 现在 | P1 之后 | P2 之后 | P3 之后 |
| --- | --- | --- | --- |
| `utils/aes_crypto.dart` | `core/aes.dart` | 不变 | 不变 |
| `utils/html_parser.dart` | `core/portal/html.dart` | 不变 | 不变 |
| `utils/form_builder.dart` | `core/portal/form.dart` | 不变 | 不变 |
| `services/auth_service.dart` | `core/portal/portal_client.dart` + `core/auth_service.dart` | 不变 | 不变 |
| `services/settings_service.dart` | `core/settings_repository.dart` + 静态门面 | 静态门面删除 | 不变 |
| `models/device_profile.dart` | 同路径，+ `icon`、`byIdOrNull` | 不变 | 不变 |
| `pages/home_page.dart` | 仅错误文案改走 `userFacingMessage` | `views/home_page.dart` + `views/home/*.dart` | 拆为 `views/status_page.dart`、`views/settings_page.dart`、`views/logs_page.dart` |
| `theme.dart` | 不变 | 不变 | `ui/theme/*.dart`，原文件删除 |
| `main.dart` | 不变 | `bootstrap.dart` + `app.dart` | `views/shell/app_shell.dart`（`app.dart` 保留入口） |

## 测试

| 测试 | 锁定内容 | 迁移影响 |
| --- | --- | --- |
| `aes_crypto_test.dart` | 真实门户密文对拍 | 无 |
| `form_builder_test.dart` | 字段顺序与百分号编码 | 无 |
| `auth_flow_test.dart` | 表单构建 + 加密端到端 | 无 |
| `settings_repository_test.dart` | 原子写、损坏回落、并发追加、日志上限 | 无 |
| `login_outcome_test.dart` | 五分支穷尽 `switch` 与分支数据 | 无 |
| `cancel_token_test.dart` | 幂等取消、迟到回调 | 无 |
| `errors_test.dart` | 异常到用户文案的映射 | 无 |
| `rebind_flow_test.dart` | 124 换绑 → 冷却 → 二次认证 | 依赖 `AuthService` 构造签名 |
| `mobile_switch_test.dart` | 移动端降级、已在线切换、假成功、延迟上线 | 依赖 `login()` 回调与 `LoginOutcome` 便捷成员 |
| `auto_switch_test.dart` | `autoSwitch: true` 不回调确认，直接注销重认证 | 依赖 `login(autoSwitch:)` |
| `app_controller_test.dart` | 三个子控制器、进度/结局分离、`autoSwitch` 透传 | 依赖 `AuthController` 构造注入 |
| `app_log_test.dart` | 环形日志格式与容量 | 无 |
| `widget_test.dart` | 主界面文案与设备预设 | P2 保持；P3 随新界面更新文案断言 |
| `screenshot_test.dart` | 两张 golden | P1、P2 必须逐字节不变；P3 重生成 4 张 |

`rebind_flow_test` 与 `mobile_switch_test` 用真实 `HttpServer` 模拟门户，是本仓库最有价值的资产：
改动 `AuthService` 必须让它们保持通过，不得为通过测试而放宽断言。

golden 基线（Flutter 3.50.2，2026-12-07）：

```text
home_desktop.png  8a0cad8f80efd54c1d272c0539de3ca4e9e8841e2fd50b9caabdd79d77cdd0ac
home_mobile.png   574b74806ee75f2e2d9c907cee0814fd1bdddb9ca32679f657610962ea6c05fa
```

P3 目标为 4 张：`status_desktop_light.png`、`status_desktop_dark.png`、
`status_mobile_light.png`、`status_mobile_dark.png`。

重生成命令：

```bash
flutter test --update-goldens test/screenshot_test.dart
```

P1、P2 期间禁止执行；P3 重生成时必须在提交信息里说明差异。

P3 新增测试：

- 断点：599 / 600 / 601 / 840 / 841 各断言侧栏或底部导航的存在。
- 主题：`Settings.fromJson` 缺字段与脏数据、`pureBlack` 只影响深色、切换 seed 后 `primary` 与
  表面角色符合 `ui.md` 的层级表。
- 组件：`StatusChip` 三态颜色、`PrimaryAction` 的进度态、`LogRow` 的空/满布局。

## 依赖政策

| 类别 | 规则 |
| --- | --- |
| 平台插件 | **不新增。** 现有 `path_provider`、`url_launcher` 保留，只允许 `core/platform/` 引用 |
| 状态管理 / UI 框架 | **禁止**：Riverpod、provider、bloc、get_it、prism_ui、flutter_svg |
| 纯 Dart 工具包 | 需要时单独评估，登记到本文；不得为了少写 20 行引入 |
| 字体与图标 | 图标用 Material `Icons.*_rounded`；字体只随包分发 JetBrainsMono（OFL） |

`material_ui` 暂不引入，理由见「待决」。

## 明确不做

| 方案 | 不做的理由 | 触发条件 |
| --- | --- | --- |
| iOS | 用户明确排除；Apple 平台只保留 macOS | 用户明确要求恢复 |
| `windows-lite/` C# 客户端 | 与「一份 Dart 代码」冲突，维护两套认证逻辑 | 已移除；如需要，拆为独立仓库 |
| 自定义原生代码 / 新插件 | 破坏纯 Dart 边界，四平台各写一遍 | 无替代的 Dart 方案 |
| HCT 调色、Liquid Glass、浮动 dock | 数千行且需要平台合成；`ui.md` 用内置能力复刻观感 | 观感不达标 |
| `compute` 卸载加密/解析 | 明文几百字节，跨 isolate 复制成本高于计算 | 单次认证主线程耗时 >8 ms（profiling 数据） |
| drift / SQLite | 日志上限 50 条，JSON 文件足够 | 记录 >5,000 条或需要查询 |
| arb 多语言管线 | 纯中文工具 | 出现第二种语言 |
| freezed / build_runner | 4 个模型手写 `copyWith` 更轻，生成器会引入构建步骤与依赖 | 模型 >10 个，或需要 union 序列化 |
| Riverpod | 与依赖政策冲突，`AppScope` 已覆盖主要收益 | 放弃该原则（需先改本文与 `AGENTS.md`） |

## 待决

- **`material_ui` 迁移**：Flutter 3.50 将 `package:flutter/material.dart` 标记弃用。`material_ui`
  1.12.0 是官方包，但要求 Dart `^3.13` / Flutter `>=3.47`，并带入 `intl`、`collection`、
  `vector_math`、`cupertino_ui`。迁移是纯机械替换，但会与新界面重写叠加成一个大 diff。
  当前保持 `material.dart`，接受 5 条 info；若 P4 时弃用升为 warning，或 `material.dart` 被移除，再迁移。
- **SDK 版本固定**：本机是 mise 管理的 Flutter 3.50.2；是否在仓库内 pin（`mise.toml` / `.fvmrc`）
  随 P4 的 `ci.yml` 一起决定。`pubspec.yaml` 的 `sdk: ^3.5.0` 暂不改。
- **移动端回归责任**：本机为 Windows，Android 行为只能靠 CI 或真机验证。
