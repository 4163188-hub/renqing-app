import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';
import 'package:renqing_app/providers/occasion_provider.dart';
import 'package:renqing_app/services/export_service.dart';
import 'package:renqing_app/constants/occasions.dart';
import 'package:renqing_app/constants/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occasions = ref.watch(occasionConfigProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const _SectionHeader(title: '事由预设'),
          ...occasions.map(
            (o) => ListTile(
              title: Text(o, style: const TextStyle(fontSize: 16)),
              trailing: defaultOccasions.contains(o)
                  ? const Icon(Icons.lock_outline,
                      size: 18, color: AppTheme.textTertiary)
                  : IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: AppTheme.sentColor, size: 22),
                      onPressed: () {
                        ref.read(occasionConfigProvider.notifier).remove(o);
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd),
            child: OutlinedButton.icon(
              onPressed: () => _showAddOccasionDialog(context, ref),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('添加自定义事由'),
            ),
          ),

          const Divider(height: AppTheme.spaceXl),

          const _SectionHeader(title: '数据管理'),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('导出 CSV'),
            subtitle: const Text('导出为 CSV 文件',
                style: TextStyle(fontSize: 13)),
            onTap: () => _export(context, ref, ExportFormat.csv),
          ),
          ListTile(
            leading: const Icon(Icons.code_outlined),
            title: const Text('导出 JSON'),
            subtitle: const Text('导出为 JSON 文件',
                style: TextStyle(fontSize: 13)),
            onTap: () => _export(context, ref, ExportFormat.json),
          ),

          const Divider(height: AppTheme.spaceXl),

          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('关于'),
            subtitle: const Text('礼尚往来 v1.0.0',
                style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  void _showAddOccasionDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加自定义事由'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '输入事由名称'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                ref.read(occasionConfigProvider.notifier).add(text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    ExportFormat format,
  ) async {
    try {
      final repo = ref.read(giftRepositoryProvider);
      final gifts = await repo.getAll();

      if (gifts.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('没有数据可导出')),
          );
        }
        return;
      }

      final content = format == ExportFormat.csv
          ? ExportService.toCsv(gifts)
          : ExportService.toJson(gifts);

      final ext = format == ExportFormat.csv ? 'csv' : 'json';
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/renqing_export.$ext');
      await file.writeAsString(content);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '礼尚往来数据导出',
        text: '礼尚往来记录',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }
}

enum ExportFormat { csv, json }

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}
