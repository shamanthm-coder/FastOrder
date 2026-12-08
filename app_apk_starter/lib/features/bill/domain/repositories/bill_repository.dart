import '../entities/bill_line.dart';
import '../entities/table_bill_record.dart';

abstract class BillRepository {
  Future<List<TableBillRecord>> fetchUnpaid();

  Future<List<TableBillRecord>> fetchPaid();

  Stream<({List<TableBillRecord> unpaid, List<TableBillRecord> paid})> watchBills();

  Future<void> addLines({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> newLines,
  });

  Future<TableBillRecord?> markPaid(int tableNumber);

  Future<void> updateUnpaidBill(String billId, List<BillLine> lines);
}
