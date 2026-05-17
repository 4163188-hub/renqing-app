import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:renqing_app/constants/app_theme.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/providers/gift_provider.dart';
import 'package:renqing_app/providers/statistics_provider.dart';
import 'package:renqing_app/providers/repository_provider.dart';
import 'package:renqing_app/widgets/gift_card.dart';
import 'package:renqing_app/widgets/empty_state.dart';
import 'package:renqing_app/widgets/filter_bar.dart';
import 'package:renqing_app/widgets/search_input.dart';
import 'package:renqing_app/screens/add_edit_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(giftFilterProvider);
    final giftListAsync = ref.watch(giftListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('礼尚往来')),
      body: Column(
        children: [
          FilterBar(
            selected: filter,
            onChanged: (d) =>
                ref.read(giftFilterProvider.notifier).state = d,
          ),
          SearchInput(
            controller: _searchController,
            onChanged: (s) =>
                ref.read(giftSearchProvider.notifier).state = s,
          ),
          Expanded(
            child: giftListAsync.when(
              data: (gifts) {
                if (gifts.isEmpty) {
                  final hasFilter = ref.read(giftFilterProvider) != null;
                  final hasSearch =
                      ref.read(giftSearchProvider).isNotEmpty;

                  if (hasFilter || hasSearch) {
                    return const EmptyState(message: '未找到匹配记录');
                  }
                  return EmptyState(
                    message: '还没有记录',
                    actionLabel: '添加第一条记录',
                    onAction: () => _navigateToAdd(context),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 88),
                  itemCount: gifts.length,
                  itemBuilder: (context, index) {
                    final gift = gifts[index];
                    return GiftCard(
                      gift: gift,
                      onTap: () => _navigateToEdit(context, gift),
                      onLongPress: () => _confirmDelete(gift),
                    );
                  },
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spaceXl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 40, color: AppTheme.textTertiary),
                      const SizedBox(height: AppTheme.spaceMd),
                      Text('加载失败',
                          style: const TextStyle(
                              color: AppTheme.textSecondary)),
                      const SizedBox(height: AppTheme.spaceSm),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(giftListProvider),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAdd(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToAdd(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEditScreen()),
    );
  }

  void _navigateToEdit(BuildContext context, Gift gift) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditScreen(gift: gift)),
    );
  }

  void _confirmDelete(Gift gift) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除记录'),
        content: Text('确定要删除与 ${gift.name} 的这条记录吗？'),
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
                await repo.delete(gift.id!);
                ref.invalidate(giftListProvider);
                ref.invalidate(statisticsProvider);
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
