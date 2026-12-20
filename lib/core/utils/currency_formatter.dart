/// Formats USD prices consistently with a leading `$` sign.
class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount) {
    final normalized = amount.isNaN || amount.isInfinite ? 0.0 : amount;
    return '\$${normalized.toStringAsFixed(2)}';
  }
}
