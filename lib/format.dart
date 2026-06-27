// Currency / number formatting — port of apps/web/src/lib/format.ts.
// Amounts are integer VND đồng (no minor unit).
import 'package:intl/intl.dart';

String formatMoney(int amount, [String currency = 'VND']) {
  if (currency == 'VND') {
    final f = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: '₫',
      decimalDigits: 0,
    );
    return f.format(amount);
  }
  final f = NumberFormat.simpleCurrency(locale: 'en_US', name: currency);
  return f.format(amount);
}

/// Group digits with thousands separators (no currency symbol) — for inputs.
String formatNumber(int value) {
  return NumberFormat.decimalPattern('vi_VN').format(value);
}

/// Parse a user-typed amount string ("1.000.000" or "1000000") to integer.
int parseAmount(String input) {
  final digits = input.replaceAll(RegExp(r'[^\d]'), '');
  return digits.isEmpty ? 0 : int.parse(digits);
}

String formatDate(int epochMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(epochMs);
  return DateFormat('dd/MM/yyyy', 'vi_VN').format(d);
}

/// yyyy-MM-dd (local) for the date picker field.
String formatDateInput(int epochMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(epochMs);
  return DateFormat('yyyy-MM-dd').format(d);
}
