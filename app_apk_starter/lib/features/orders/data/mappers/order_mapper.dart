import '../../../bill/domain/entities/bill_line.dart';
import '../../domain/entities/table_order.dart';

class OrderMapper {
  const OrderMapper._();

  static TableOrder fromRow(Map<String, dynamic> orderRow) {
    final nested = orderRow['order_lines'];
    final lineRows = nested is List
        ? [
            for (final line in nested)
              Map<String, dynamic>.from(line as Map),
          ]
        : <Map<String, dynamic>>[];
    return fromRows(orderRow, lineRows);
  }

  static TableOrder fromRows(
    Map<String, dynamic> orderRow,
    List<Map<String, dynamic>> lineRows,
  ) {
    return TableOrder(
      id: orderRow['id'] as String,
      tableNumber: orderRow['table_number'] as int,
      orderNumber: orderRow['order_number'] as int,
      placedAt: DateTime.parse(orderRow['placed_at'] as String),
      isServed: orderRow['is_served'] as bool? ?? false,
      prepMinutes: orderRow['prep_minutes'] as int?,
      prepStartedAt: orderRow['prep_started_at'] == null
          ? null
          : DateTime.parse(orderRow['prep_started_at'] as String),
      lines: [
        for (final line in lineRows) billLineFromRow(line),
      ],
    );
  }

  static BillLine billLineFromRow(Map<String, dynamic> row) {
    return BillLine(
      id: row['line_key'] as String,
      name: row['name'] as String,
      qty: row['qty'] as int,
      unitPrice: row['unit_price'] as int,
      customization: row['customization'] as String?,
    );
  }

  static Map<String, dynamic> orderToRow({
    required int tableNumber,
    required int orderNumber,
  }) {
    return {
      'table_number': tableNumber,
      'order_number': orderNumber,
      'placed_at': DateTime.now().toUtc().toIso8601String(),
      'is_served': false,
    };
  }

  static Map<String, dynamic> lineToRow(String orderId, BillLine line) {
    return {
      'order_id': orderId,
      'line_key': line.id,
      'name': line.name,
      'qty': line.qty,
      'unit_price': line.unitPrice,
      'customization': line.customization,
    };
  }
}
