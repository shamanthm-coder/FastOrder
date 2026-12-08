class PriceOption {
  const PriceOption({
    required this.label,
    this.amount,
    this.displayText,
  });

  final String label;
  final int? amount;
  final String? displayText;

  bool get isOrderable => amount != null && amount! > 0;

  String get display {
    if (displayText != null) return displayText!;
    if (amount == null) return '—';
    return '₹$amount';
  }
}
