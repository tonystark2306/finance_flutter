// Port of components/transaction-row.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../format.dart';
import '../theme.dart';
import 'ui.dart';
import 'category_icon.dart';
import 'transaction_dialog.dart';

class TransactionRow extends StatelessWidget {
  final TransactionWithCategory tx;
  final String currency;
  const TransactionRow({super.key, required this.tx, required this.currency});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isIncome = tx.isIncome;
    final title = tx.category?.name ??
        tx.note ??
        (isIncome ? 'Income' : 'Expense');
    final sub = formatDate(tx.occurredAt) +
        (tx.note != null && tx.category != null ? ' · ${tx.note}' : '');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CategoryAvatar(
            icon: tx.category?.icon,
            color: tx.category?.color,
            type: tx.type,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: p.mutedForeground)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '−'}${formatMoney(tx.amount, currency)}',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isIncome ? p.success : p.danger),
          ),
          AppButton(
            variant: BtnVariant.ghost,
            size: BtnSize.icon,
            onPressed: () => showTransactionDialog(context, existing: tx),
            child: const Icon(Icons.edit_outlined),
          ),
          AppButton(
            variant: BtnVariant.ghost,
            size: BtnSize.icon,
            onPressed: () async {
              final app = context.read<AppState>();
              final ok = await confirmDialog(
                context,
                title: 'Delete transaction',
                message: 'Delete this transaction? This cannot be undone.',
              );
              if (!ok) return;
              await app.api.transactionRemove(tx.id);
              app.bumpData();
              if (context.mounted) toast(context, 'Transaction deleted');
            },
            child: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
