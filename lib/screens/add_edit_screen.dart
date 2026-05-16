import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/gift_provider.dart';
import 'package:renqing_app/providers/statistics_provider.dart';
import 'package:renqing_app/providers/occasion_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';
import 'package:renqing_app/widgets/gift_form.dart';

class AddEditScreen extends ConsumerWidget {
  final Gift? gift;

  const AddEditScreen({super.key, this.gift});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occasions = ref.watch(occasionConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(gift == null ? '新增记录' : '编辑记录'),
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
            if (gift == null) {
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
}
