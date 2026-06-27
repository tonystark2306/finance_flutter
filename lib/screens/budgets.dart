// Port of screens/budgets.tsx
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

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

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
          title: 'Budgets',
          action: AppButton(
            onPressed: () => _showCreateBudget(context),
            child: const BtnContent('New budget', icon: Icons.add),
          ),
        ),
        Loader<List<BudgetWithUsage>>(
          loadKey: 'budgets-$v',
          load: () => app.api.budgetsList(),
          loading: const Skeleton(height: 112),
          builder: (context, budgets) {
            if (budgets.isEmpty) {
              return EmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Chưa có ngân sách',
                subtitle: 'Đặt ngân sách để kiểm soát chi tiêu.',
                action: AppButton(
                  onPressed: () => _showCreateBudget(context),
                  child: const BtnContent('Tạo ngân sách', icon: Icons.add),
                ),
              );
            }
            return Column(
              children: budgets
                  .asMap()
                  .entries
                  .map((e) => AppearAnim(
                        index: e.key,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child:
                              _BudgetCard(budget: e.value, currency: currency),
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

class _BudgetCard extends StatelessWidget {
  final BudgetWithUsage budget;
  final String currency;
  const _BudgetCard({required this.budget, required this.currency});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final p = context.palette;
    final over = budget.percent >= 100;
    final warn = budget.percent >= 80 && budget.percent < 100;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(budget.category?.name ?? 'Overall',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                    Text('(${budget.period})',
                        style:
                            TextStyle(fontSize: 12, color: p.mutedForeground)),
                    if (over)
                      const AppBadge('Over budget',
                          variant: BadgeVariant.danger),
                    if (warn)
                      const AppBadge('Near limit',
                          variant: BadgeVariant.warning),
                  ],
                ),
              ),
              AppButton(
                variant: BtnVariant.ghost,
                size: BtnSize.icon,
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Delete budget',
                    message:
                        'Delete the ${budget.category?.name ?? "Overall"} budget? This cannot be undone.',
                  );
                  if (!ok) return;
                  await app.api.budgetRemove(budget.id);
                  app.bumpData();
                  if (context.mounted) toast(context, 'Budget deleted');
                },
                child: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppProgress(
            percent: budget.percent,
            indicatorColor: over
                ? p.danger
                : warn
                    ? p.warning
                    : null,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                    '${formatMoney(budget.spent, currency)} of ${formatMoney(budget.amount, currency)}',
                    style: TextStyle(fontSize: 14, color: p.mutedForeground)),
              ),
              Text('${budget.percent.round()}%',
                  style: TextStyle(
                      fontWeight: FontWeight.w500, color: p.foreground)),
            ],
          ),
        ],
      ),
    );
  }
}

void _showCreateBudget(BuildContext context) {
  final amountCtrl = TextEditingController();
  int amount = 0;
  String categoryId = 'overall';
  String period = 'monthly';
  final app = context.read<AppState>();

  showDialog(
    context: context,
    builder: (ctx) {
      bool saving = false;
      List<Category> cats = [];
      return StatefulBuilder(builder: (ctx, setState) {
        final p = ctx.palette;
        if (cats.isEmpty) {
          app.api.categoriesList('expense').then((c) {
            if (ctx.mounted) setState(() => cats = c);
          });
        }
        Future<void> submit() async {
          if (amount <= 0) {
            toast(ctx, 'Enter an amount greater than 0', error: true);
            return;
          }
          setState(() => saving = true);
          try {
            await app.api.budgetCreate({
              'categoryId': categoryId == 'overall' ? null : categoryId,
              'amount': amount,
              'period': period,
            });
            app.bumpData();
            if (ctx.mounted) Navigator.pop(ctx);
            if (ctx.mounted) toast(ctx, 'Budget created');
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
                  const Text('New budget',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  const AppLabel('Category'),
                  const SizedBox(height: 8),
                  AppSelect<String>(
                    value: categoryId,
                    onChanged: (val) => setState(() => categoryId = val),
                    options: [
                      const SelectOption('overall', 'Overall (all spending)'),
                      ...cats.map((c) => SelectOption(c.id, c.name)),
                    ],
                  ),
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
                  const SizedBox(height: 16),
                  const AppLabel('Period'),
                  const SizedBox(height: 8),
                  AppSelect<String>(
                    value: period,
                    onChanged: (val) => setState(() => period = val),
                    options: const [
                      SelectOption('monthly', 'Monthly'),
                      SelectOption('weekly', 'Weekly'),
                    ],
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
