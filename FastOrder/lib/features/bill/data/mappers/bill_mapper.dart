import '../../domain/entities/bill_line.dart';
import '../../domain/entities/table_bill_record.dart';

class BillMapper {
  const BillMapper._();

  static TableBillRecord fromRow(Map<String, dynamic> billRow) {
    final nested = billRow['bill_lines'];
    final lineRows = nested is List
        ? [
            for (final line in nested)
              Map<String, dynamic>.from(line as Map),
          ]
        : <Map<String, dynamic>>[];
    return fromRows(billRow, lineRows);
  }

  static TableBillRecord fromRows(
    Map<String, dynamic> billRow,
    List<Map<String, dynamic>> lineRows,
  ) {
    return TableBillRecord(
      id: billRow['id'] as String,
      tableNumber: billRow['table_number'] as int,
      orderNumber: billRow['order_number'] as int,
      createdAt: DateTime.parse(billRow['created_at'] as String),
      isPaid: billRow['is_paid'] as bool? ?? false,
      paidAt: billRow['paid_at'] == null
          ? null
          : DateTime.parse(billRow['paid_at'] as String),
      lines: [
        for (final line in lineRows) lineFromRow(line),
      ],
    );
  }

  static BillLine lineFromRow(Map<String, dynamic> row) {
    return BillLine(
      id: row['line_key'] as String,
      name: row['name'] as String,
      qty: row['qty'] as int,
      unitPrice: row['unit_price'] as int,
      customization: row['customization'] as String?,
    );
  }

  static Map<String, dynamic> billToRow({
    required int tableNumber,
    required int orderNumber,
    bool isPaid = false,
    DateTime? paidAt,
  }) {
    return {
      'table_number': tableNumber,
      'order_number': orderNumber,
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'is_paid': isPaid,
      'paid_at': paidAt?.toUtc().toIso8601String(),
    };
  }

  static Map<String, dynamic> lineToRow(String billId, BillLine line) {
    return {
      'bill_id': billId,
      'line_key': line.id,
      'name': line.name,
      'qty': line.qty,
      'unit_price': line.unitPrice,
      'customization': line.customization,
    };
  }
}
