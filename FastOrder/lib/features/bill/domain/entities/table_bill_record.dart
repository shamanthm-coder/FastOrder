import '../../../bill/domain/entities/bill_line.dart';

class TableBillRecord {
  TableBillRecord({
    required this.id,
    required this.tableNumber,
    required this.orderNumber,
    required this.lines,
    required this.createdAt,
    this.isPaid = false,
    this.paidAt,
  });

  final String id;
  final int tableNumber;
  int orderNumber;
  List<BillLine> lines;
  final DateTime createdAt;
  bool isPaid;
  DateTime? paidAt;

  int get total => lines.fold<int>(0, (sum, line) => sum + line.subTotal);

  int get itemCount => lines.fold<int>(0, (sum, line) => sum + line.qty);
}
