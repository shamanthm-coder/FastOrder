class BillLine {
  const BillLine({
    required this.id,
    required this.name,
    required this.qty,
    required this.unitPrice,
    this.customization,
  });
  final String id;
  final String name;
  final int qty;
  final int unitPrice;
  final String? customization;

  int get subTotal => qty * unitPrice;
}

