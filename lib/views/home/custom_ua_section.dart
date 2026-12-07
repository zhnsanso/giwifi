import 'package:flutter/material.dart';

import 'section_title.dart';

/// 自定义 User-Agent 面板：仅在设备类型选“自定义”时出现。
class CustomUaSection extends StatelessWidget {
  const CustomUaSection({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              icon: Icons.code_rounded,
              title: '自定义 User-Agent',
              subtitle: '选择“自定义”设备后生效',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '完整 UA 字符串',
                hintText: '粘贴浏览器开发者工具中的完整 UA',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
