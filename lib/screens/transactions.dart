// Port of screens/transactions.tsx
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import '../widgets/loader.dart';
import '../widgets/page_header.dart';
import '../widgets/transaction_row.dart';
import '../widgets/transaction_dialog.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _q = '';
  String _type = 'all';
  String _categoryId = 'all';
  int _page = 1;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _q = val;
        _page = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final v = app.dataVersion;
    final currency = app.me?.baseCurrency ?? 'VND';
    final p = context.palette;

    final filters = <String, dynamic>{
      if (_q.isNotEmpty) 'q': _q,
      if (_type != 'all') 'type': _type,
      if (_categoryId != 'all') 'categoryId': _categoryId,
      'page': _page,
      'limit': 20,
    };
    final key = '$v|$_q|$_type|$_categoryId|$_page';

    return RefreshIndicator(
      onRefresh: app.pullRefresh,
      child: ListView(
      children: [
        PageHeader(
          title: 'Transactions',
          action: AppButton(
            onPressed: () => showTransactionDialog(context),
            child: const BtnContent('Add', icon: Icons.add),
          ),
        ),

        // Filters
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppInput(
                controller: _searchCtrl,
                hint: 'Search notes…',
                onChanged: _onSearchChanged,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppSelect<String>(
                      value: _type,
                      onChanged: (val) => setState(() {
                        _type = val;
                        _page = 1;
                      }),
                      options: const [
                        SelectOption('all', 'All types'),
                        SelectOption('income', 'Income'),
                        SelectOption('expense', 'Expense'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Loader<List<Category>>(
                      loadKey: 'cats-$v',
                      load: () => app.api.categoriesList(),
                      loading: const SizedBox(height: 44),
                      builder: (context, cats) => AppSelect<String>(
                        value: cats.any((c) => c.id == _categoryId)
                            ? _categoryId
                            : 'all',
                        onChanged: (val) => setState(() {
                          _categoryId = val;
                          _page = 1;
                        }),
                        options: [
                          const SelectOption('all', 'All categories'),
                          ...cats.map((c) => SelectOption(c.id, c.name)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List
        Loader<Paginated<TransactionWithCategory>>(
          loadKey: key,
          load: () => app.api.transactionsList(filters),
          loading: const AppCard(child: Skeleton(height: 48)),
          builder: (context, data) {
            return Column(
              children: [
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: data.items.isEmpty
                      ? const EmptyState(
                          icon: Icons.search_off,
                          title: 'Không có giao dịch',
                          subtitle: 'Không có giao dịch khớp bộ lọc của bạn.',
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < data.items.length; i++) ...[
                              if (i > 0) Divider(height: 1, color: p.border),
                              AppearAnim(
                                index: i,
                                child: TransactionRow(
                                    tx: data.items[i], currency: currency),
                              ),
                            ]
                          ],
                        ),
                ),
                if (data.page > 1 || data.hasMore) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppButton(
                        variant: BtnVariant.outline,
                        onPressed: _page <= 1
                            ? null
                            : () => setState(() => _page -= 1),
                        child: const Text('Previous'),
                      ),
                      Text('Page ${data.page} · ${data.total} total',
                          style: TextStyle(
                              fontSize: 14, color: p.mutedForeground)),
                      AppButton(
                        variant: BtnVariant.outline,
                        onPressed: !data.hasMore
                            ? null
                            : () => setState(() => _page += 1),
                        child: const Text('Next'),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    ),
    );
  }
}
