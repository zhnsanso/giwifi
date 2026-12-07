import 'package:flutter/material.dart';

import '../../core/auth_service.dart' show OnlineStatus;
import '../../theme.dart';

/// 顶部品牌头：标题、在线状态点、仓库入口。
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.status, required this.onOpenRepo});

  final OnlineStatus? status;
  final VoidCallback onOpenRepo;

  @override
  Widget build(BuildContext context) {
    final (String label, Color dotColor) = switch (status) {
      OnlineStatus.online => ('已认证', const Color(0xFF4ADE80)),
      OnlineStatus.offline => ('未认证', const Color(0xFFFBBF24)),
      OnlineStatus.unknown => ('状态未知', const Color(0xFFE2E8F0)),
      null => ('未检测', const Color(0xFFE2E8F0)),
    };
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: kBrandGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 26),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: kBrandInk.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.wifi_rounded, color: kBrandInk, size: 26),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GiWiFi 一键认证',
                  style: TextStyle(
                    color: kBrandInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .2,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  '校园网终端 · 一键切换 · 极速认证',
                  style: TextStyle(color: kBrandInkSoft, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: kBrandInk.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: kBrandInk,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _RepoButton(onTap: onOpenRepo),
        ],
      ),
    );
  }
}

/// 右上角仓库入口：点击用系统浏览器打开 GitHub 仓库。
class _RepoButton extends StatelessWidget {
  const _RepoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '打开 GitHub 仓库',
      child: Material(
        color: kBrandInk.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: const Padding(
            padding: EdgeInsets.all(7),
            child: Icon(Icons.code_rounded, color: kBrandInk, size: 20),
          ),
        ),
      ),
    );
  }
}
