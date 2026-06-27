// Port of screens/goals.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../api_client.dart';
import '../models.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/loader.dart';
import '../widgets/page_header.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final v = app.dataVersion;
    final currency = app.me?.baseCurrency ?? 'VND';

    return RefreshIndicator(
      onRefresh: app.pullRefresh,
      child: ListView(
      children: [
        PageHeader(
          title: 'Savings goals',
          action: AppButton(
            onPressed: () => _showCreateGoal(context),
            child: const BtnContent('New goal', icon: Icons.add),
          ),
        ),
        Loader<List<Goal>>(
          loadKey: 'goals-$v',
          load: () => app.api.goalsList(),
          loading: const Skeleton(height: 128),
          builder: (context, goals) {
            if (goals.isEmpty) {
              return EmptyState(
                icon: Icons.flag_outlined,
                title: 'Chưa có mục tiêu',
                subtitle: 'Tạo một mục tiêu để bắt đầu tiết kiệm!',
                action: AppButton(
                  onPressed: () => _showCreateGoal(context),
                  child: const BtnContent('Tạo mục tiêu', icon: Icons.add),
                ),
              );
            }
            return Column(
              children: goals
                  .asMap()
                  .entries
                  .map((e) => AppearAnim(
                        index: e.key,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _GoalCard(goal: e.value, currency: currency),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final Goal goal;
  final String currency;
  const _GoalCard({required this.goal, required this.currency});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final p = context.palette;
    final percent =
        (100 * goal.savedAmount / goal.targetAmount).round().clamp(0, 100);
    final completed = goal.status == 'completed';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(goal.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    if (completed) ...[
                      const SizedBox(width: 8),
                      const AppBadge('Completed', variant: BadgeVariant.success),
                    ],
                  ],
                ),
              ),
              AppButton(
                variant: BtnVariant.ghost,
                size: BtnSize.icon,
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Delete goal',
                    message: 'Delete "${goal.name}"? This cannot be undone.',
                  );
                  if (!ok) return;
                  await app.api.goalRemove(goal.id);
                  app.bumpData();
                  if (context.mounted) toast(context, 'Goal deleted');
                },
                child: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppProgress(
            percent: percent,
            indicatorColor: completed ? p.success : null,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                    '${formatMoney(goal.savedAmount, currency)} / ${formatMoney(goal.targetAmount, currency)}',
                    style: TextStyle(fontSize: 14, color: p.mutedForeground)),
              ),
              Text('$percent%',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            variant: BtnVariant.outline,
            fullWidth: true,
            onPressed: completed ? null : () => _showContribute(context, goal),
            child: const Text('Contribute'),
          ),
        ],
      ),
    );
  }
}

void _showCreateGoal(BuildContext context) {
  final nameCtrl = TextEditingController();
  final targetCtrl = TextEditingController();
  int target = 0;
  showDialog(
    context: context,
    builder: (ctx) {
      bool saving = false;
      return StatefulBuilder(builder: (ctx, setState) {
        final p = ctx.palette;
        Future<void> submit() async {
          if (nameCtrl.text.isEmpty || target <= 0) {
            toast(ctx, 'Enter a name and a target greater than 0', error: true);
            return;
          }
          setState(() => saving = true);
          final app = ctx.read<AppState>();
          try {
            await app.api
                .goalCreate({'name': nameCtrl.text, 'targetAmount': target});
            app.bumpData();
            if (ctx.mounted) Navigator.pop(ctx);
            if (ctx.mounted) toast(ctx, 'Goal created');
          } on ApiError catch (e) {
            setState(() => saving = false);
            if (ctx.mounted) toast(ctx, e.message, error: true);
          }
        }

        return Dialog(
          backgroundColor: p.card,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('New savings goal',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  const AppLabel('Name'),
                  const SizedBox(height: 8),
                  AppInput(controller: nameCtrl),
                  const SizedBox(height: 16),
                  const AppLabel('Target amount (₫)'),
                  const SizedBox(height: 8),
                  AppInput(
                    controller: targetCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      target = parseAmount(val);
                      final f = target > 0 ? formatNumber(target) : '';
                      if (f != targetCtrl.text) {
                        targetCtrl.value = TextEditingValue(
                            text: f,
                            selection:
                                TextSelection.collapsed(offset: f.length));
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppButton(
                        onPressed: saving ? null : submit,
                        child: const Text('Create')),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    },
  );
}

void _showContribute(BuildContext context, Goal goal) {
  final amountCtrl = TextEditingController();
  int amount = 0;
  showDialog(
    context: context,
    builder: (ctx) {
      bool saving = false;
      return StatefulBuilder(builder: (ctx, setState) {
        final p = ctx.palette;
        Future<void> submit() async {
          if (amount <= 0) {
            toast(ctx, 'Enter an amount greater than 0', error: true);
            return;
          }
          setState(() => saving = true);
          final app = ctx.read<AppState>();
          try {
            await app.api.goalContribute(goal.id, amount);
            app.bumpData();
            if (ctx.mounted) Navigator.pop(ctx);
            if (ctx.mounted) toast(ctx, 'Contribution added');
          } on ApiError catch (e) {
            setState(() => saving = false);
            if (ctx.mounted) toast(ctx, e.message, error: true);
          }
        }

        return Dialog(
          backgroundColor: p.card,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Contribute to ${goal.name}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  const AppLabel('Amount (₫)'),
                  const SizedBox(height: 8),
                  AppInput(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      amount = parseAmount(val);
                      final f = amount > 0 ? formatNumber(amount) : '';
                      if (f != amountCtrl.text) {
                        amountCtrl.value = TextEditingValue(
                            text: f,
                            selection:
                                TextSelection.collapsed(offset: f.length));
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppButton(
                        onPressed: saving ? null : submit,
                        child: const Text('Add')),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    },
  );
}
