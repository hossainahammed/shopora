import 'package:flutter_test/flutter_test.dart';
import 'package:shopora/core/utils/currency_formatter.dart';
import 'package:shopora/core/utils/debouncer.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats valid and edge-case amounts with leading dollar sign', () {
      expect(CurrencyFormatter.format(0), '\$0.00');
      expect(CurrencyFormatter.format(9.9), '\$9.90');
      expect(CurrencyFormatter.format(1299.99), '\$1299.99');
      expect(CurrencyFormatter.format(double.nan), '\$0.00');
    });
  });

  group('Debouncer', () {
    test('executes only the latest action after debounce duration', () async {
      final debouncer = Debouncer(duration: const Duration(milliseconds: 60));
      var calls = 0;
      String? lastValue;

      debouncer.run(() {
        calls++;
        lastValue = 'a';
      });
      debouncer.run(() {
        calls++;
        lastValue = 'ab';
      });
      debouncer.run(() {
        calls++;
        lastValue = 'abc';
      });

      expect(calls, 0);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(calls, 1);
      expect(lastValue, 'abc');
      debouncer.dispose();
    });

    test('cancel prevents pending callback from executing', () async {
      final debouncer = Debouncer(duration: const Duration(milliseconds: 50));
      var executed = false;

      debouncer.run(() => executed = true);
      debouncer.cancel();

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(executed, isFalse);
      debouncer.dispose();
    });
  });
}
