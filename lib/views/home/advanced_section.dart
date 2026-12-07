import 'package:flutter/material.dart';

/// 高级设置：认证服务器地址、AC 名称、断线自动重连。
class AdvancedSection extends StatelessWidget {
  const AdvancedSection({
    super.key,
    required this.serverController,
    required this.acNameController,
    required this.keepAlive,
    required this.onKeepAliveChanged,
  });

  final TextEditingController serverController;
  final TextEditingController acNameController;
  final bool keepAlive;
  final ValueChanged<bool> onKeepAliveChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
          iconColor: scheme.onSurfaceVariant,
          collapsedIconColor: scheme.onSurfaceVariant,
          title: Row(
            children: [
              Icon(Icons.tune_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              const Text(
                '高级设置',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          children: [
            TextField(
              controller: serverController,
              decoration: const InputDecoration(
                labelText: '认证服务器地址',
                hintText: 'http://100.100.9.2',
                prefixIcon: Icon(Icons.dns_outlined),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: acNameController,
              decoration: const InputDecoration(
                labelText: '校园 AC 名称（wlanacname）',
                hintText: 'GiWiFi_lnsfHG',
                prefixIcon: Icon(Icons.router_outlined),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Switch(value: keepAlive, onChanged: onKeepAliveChanged),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '断线自动重连',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '每 60 秒检测一次，掉线自动用当前设备类型重新认证',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
