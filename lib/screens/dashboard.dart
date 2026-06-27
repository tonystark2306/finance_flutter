// Port of screens/dashboard.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../format.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/loader.dart';
import '../widgets/page_header.dart';
import '../widgets/spending_donut.dart';
import '../widgets/transaction_row.dart';
import '../widgets/transaction_dialog.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final v = app.dataVersion;
    final currency = app.me?.baseCurrency ?? 'VND';
    final p = context.palette;

    return ListView(
      children: [
        PageHeader(
          title: 'Dashboard',
          subtitle: 'This month',
          action: AppButton(
            onPressed: () => showTransactionDialog(context),
            child: const BtnContent('Add', icon: Icons.add),
          ),
        ),

        // Net balance card
        AppCard(
          color: p.primary,
          foreground: p.primaryForeground,
          padding: const EdgeInsets.all(20),
          child: Loader<Summary>(
            loadKey: 'summary-$v',
            load: () => app.api.statsSummary('month'),
            loading: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Net balance',
                    style: TextStyle(
                        color: p.primaryForeground.withValues(alpha: 0.8))),
                const SizedBox(height: 8),
                const Skeleton(width: 160, height: 32),
              ],
            ),
            builder: (context, s) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Net balance',
                    style: TextStyle(
                        color: p.primaryForeground.withValues(alpha: 0.8))),
                const SizedBox(height: 4),
                Text(formatMoney(s.balance, currency),
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Income / Expense cards
        Loader<Summary>(
          loadKey: 'summary2-$v',
          load: () => app.api.statsSummary('month'),
          loading: const SizedBox(height: 72),
          builder: (context, s) => Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.south_west,
                  iconColor: p.success,
                  label: 'Income',
                  value: formatMoney(s.income, currency),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _StatCard(
                  icon: Icons.north_east,
                  iconColor: p.danger,
                  label: 'Expense',
                  value: formatMoney(s.expense, currency),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Spending by category
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _CardTitle('Spending by category'),
              const SizedBox(height: 12),
              Loader<ByCategoryResult>(
                loadKey: 'bycat-$v',
                load: () => app.api.statsByCategory('expense'),
                loading: const Skeleton(height: 192),
                builder: (context, r) =>
                    SpendingDonut(slices: r.slices, currency: currency),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recent transactions
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _CardTitle('Recent transactions'),
                  Text('View all',
                      style:
                          TextStyle(fontSize: 14, color: p.mutedForeground)),
                ],
              ),
              const SizedBox(height: 8),
              Loader<Paginated<TransactionWithCategory>>(
                loadKey: 'recent-$v',
                load: () => app.api.transactionsList({'limit': 5, 'page': 1}),
                loading: const Skeleton(height: 48),
                builder: (context, data) {
                  if (data.items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('No transactions yet. Add your first one!',
                            style: TextStyle(
                                fontSize: 14, color: p.mutedForeground)),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < data.items.length; i++) ...[
                        if (i > 0) Divider(height: 1, color: p.border),
                        TransactionRow(
                            tx: data.items[i], currency: currency),
                      ]
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 12, color: p.mutedForeground)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String text;
  const _CardTitle(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600));
}
