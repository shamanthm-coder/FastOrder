import 'bill_line.dart';

class Bill {
  const Bill({required this.orderNumber, required this.lines});
  final int orderNumber;
  final List<BillLine> lines;

  int get total => lines.fold<int>(0, (sum, l) => sum + l.subTotal);
}

