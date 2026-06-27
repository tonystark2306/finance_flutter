// Basic smoke test placeholder.
import 'package:flutter_test/flutter_test.dart';
import 'package:finance_flutter/format.dart';

void main() {
  test('parseAmount strips separators', () {
    expect(parseAmount('1.000.000'), 1000000);
    expect(parseAmount('abc'), 0);
  });
}
