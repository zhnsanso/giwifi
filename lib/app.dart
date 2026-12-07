import 'package:flutter/material.dart';

import 'views/home_page.dart';
import 'providers/app_controller.dart';
import 'providers/app_scope.dart';
import 'theme.dart';

class GiWiFiApp extends StatelessWidget {
  const GiWiFiApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'GiWiFi 一键认证',
        debugShowCheckedModeBanner: false,
        theme: buildGiWiFiTheme(),
        darkTheme: buildGiWiFiTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: HomePage(controller: controller),
      ),
    );
  }
}
