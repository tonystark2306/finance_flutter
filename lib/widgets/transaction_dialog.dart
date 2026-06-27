// Port of components/transaction-dialog.tsx
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../api_client.dart';
import '../models.dart';
import '../format.dart';
import '../theme.dart';
import 'ui.dart';

Future<void> showTransactionDialog(BuildContext context,
    {TransactionWithCategory? existing}) {
  return showDialog(
    context: context,
    builder: (_) => _TransactionDialog(existing: existing),
  );
}

class _TransactionDialog extends StatefulWidget {
  final TransactionWithCategory? existing;
  const _TransactionDialog({this.existing});
  @override
  State<_TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<_TransactionDialog> {
  late String _type;
  late int _amount;
  String _categoryId = 'none';
  late TextEditingController _note;
  late DateTime _date;
  final _amountCtrl = TextEditingController();
  List<Category> _categories = [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? 'expense';
    _amount = e?.amount ?? 0;
    _categoryId = e?.categoryId ?? 'none';
    _note = TextEditingController(text: e?.note ?? '');
    _date = DateTime.fromMillisecondsSinceEpoch(
        e?.occurredAt ?? DateTime.now().millisecondsSinceEpoch);
    if (_amount > 0) _amountCtrl.text = formatNumber(_amount);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final api = context.read<AppState>().api;
    final cats = await api.categoriesList(_type);
    if (!mounted) return;
    setState(() {
      _categories = cats;
      // keep selection only if still valid
      if (_categoryId != 'none' && !cats.any((c) => c.id == _categoryId)) {
        _categoryId = 'none';
      }
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_amount <= 0) {
      toast(context, 'Enter an amount greater than 0', error: true);
      return;
    }
    setState(() => _saving = true);
    final app = context.read<AppState>();
    final payload = <String, dynamic>{
      'type': _type,
      'amount': _amount,
      if (_categoryId != 'none') 'categoryId': _categoryId,
      if (_note.text.isNotEmpty) 'note': _note.text,
      'occurredAt': _date.millisecondsSinceEpoch,
    };
    try {
      if (widget.existing != null) {
        await app.api.transactionUpdate(widget.existing!.id, payload);
      } else {
        await app.api.transactionCreate(payload);
      }
      if (!mounted) return;
      app.bumpData();
      Navigator.of(context).pop();
      toast(context,
          widget.existing != null ? 'Transaction updated' : 'Transaction added');
    } on ApiError catch (e) {
      setState(() => _saving = false);
      if (mounted) toast(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Dialog(
      backgroundColor: p.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing != null ? 'Edit transaction' : 'New transaction',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: AppButton(
                    variant: _type == 'expense'
                        ? BtnVariant.destructive
                        : BtnVariant.outline,
                    onPressed: () {
                      setState(() => _type = 'expense');
                      _loadCategories();
                    },
                    child: const Text('Expense'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    variant: _type == 'income'
                        ? BtnVariant.primary
                        : BtnVariant.outline,
                    onPressed: () {
                      setState(() => _type = 'income');
                      _loadCategories();
                    },
                    child: const Text('Income'),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              const AppLabel('Amount (₫)'),
              const SizedBox(height: 8),
              AppInput(
                controller: _amountCtrl,
                hint: '0',
                keyboardType: TextInputType.number,
                onChanged: (v) {
                  final n = parseAmount(v);
                  _amount = n;
                  final formatted = n > 0 ? formatNumber(n) : '';
                  if (formatted != _amountCtrl.text) {
                    _amountCtrl.value = TextEditingValue(
                      text: formatted,
                      selection:
                          TextSelection.collapsed(offset: formatted.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              const AppLabel('Category'),
              const SizedBox(height: 8),
              AppSelect<String>(
                value: _categoryId,
                onChanged: (v) => setState(() => _categoryId = v),
                options: [
                  const SelectOption('none', 'No category'),
                  ..._categories.map((c) => SelectOption(c.id, c.name)),
                ],
              ),
              const SizedBox(height: 16),
              const AppLabel('Date'),
              const SizedBox(height: 8),
              AppInput(
                readOnly: true,
                controller: TextEditingController(
                    text: formatDateInput(_date.millisecondsSinceEpoch)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              const SizedBox(height: 16),
              const AppLabel('Note'),
              const SizedBox(height: 8),
              AppInput(controller: _note),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: AppButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? 'Saving…' : 'Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
