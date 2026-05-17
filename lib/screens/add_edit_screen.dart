import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/gift_provider.dart';
import 'package:renqing_app/providers/statistics_provider.dart';
import 'package:renqing_app/providers/occasion_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';
import 'package:renqing_app/constants/app_theme.dart';
import 'package:renqing_app/widgets/gift_form.dart';

class AddEditScreen extends ConsumerWidget {
  final Gift? gift;

  const AddEditScreen({super.key, this.gift});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occasions = ref.watch(occasionConfigProvider);
    final isEditing = gift != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑记录' : '新增记录'),
        actions: isEditing
            ? [
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppTheme.sentColor),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ]
            : null,
      ),
      body: GiftForm(
        initialName: gift?.name,
        initialAmount: gift?.amount.toString(),
        initialDirection: gift?.direction,
        initialOccasion: gift?.occasion,
        initialDate: gift?.date,
        initialNote: gift?.note,
        occasions: occasions,
        onSave: (name, amount, direction, occasion, date, note) async {
          final repo = ref.read(giftRepositoryProvider);

          try {
            if (!isEditing) {
              await repo.insert(Gift(
                name: name,
                amount: amount,
                direction: direction,
                occasion: occasion,
                date: date,
                note: note,
              ));
            } else {
              await repo.update(gift!.copyWith(
                name: name,
                amount: amount,
                direction: direction,
                occasion: occasion,
                date: date,
                note: note,
              ));
            }

            ref.invalidate(giftListProvider);
            ref.invalidate(statisticsProvider);

            if (context.mounted) Navigator.pop(context);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('保存失败: $e')),
              );
            }
          }
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确定要删除与 ${gift!.name} 的这条记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final messenger = ScaffoldMessenger.of(context);
              try {
                final repo = ref.read(giftRepositoryProvider);
                await repo.delete(gift!.id!);
                ref.invalidate(giftListProvider);
                ref.invalidate(statisticsProvider);
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text('删除失败: $e')),
                );
              }
            },
            child: const Text('删除',
                style: TextStyle(color: AppTheme.sentColor)),
          ),
        ],
      ),
    );
  }
}
