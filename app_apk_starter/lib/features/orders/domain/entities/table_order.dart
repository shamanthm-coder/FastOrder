import '../../../bill/domain/entities/bill_line.dart';

class TableOrder {
  TableOrder({
    required this.id,
    required this.tableNumber,
    required this.orderNumber,
    required this.lines,
    required this.placedAt,
    this.isServed = false,
    this.prepMinutes,
    this.prepStartedAt,
  });

  final String id;
  final int tableNumber;
  final int orderNumber;
  final List<BillLine> lines;
  final DateTime placedAt;
  bool isServed;
  int? prepMinutes;
  DateTime? prepStartedAt;

  int get total => lines.fold<int>(0, (sum, line) => sum + line.subTotal);

  int get itemCount => lines.fold<int>(0, (sum, line) => sum + line.qty);

  bool get isWaitingForChef => !isServed && prepStartedAt == null;

  bool get isPreparing => !isServed && prepStartedAt != null;

  DateTime? get readyAt {
    if (prepStartedAt == null || prepMinutes == null) return null;
    return prepStartedAt!.add(Duration(minutes: prepMinutes!));
  }

  Duration? get remaining {
    final target = readyAt;
    if (target == null) return null;
    final diff = target.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }
}
