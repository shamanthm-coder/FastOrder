import '../../../bill/domain/entities/bill_line.dart';
import '../entities/table_order.dart';

abstract class OrderRepository {
  Future<List<TableOrder>> fetchOrders();

  Stream<List<TableOrder>> watchOrders();

  Future<void> placeOrder({
    required int tableNumber,
    required int orderNumber,
    required List<BillLine> lines,
  });

  Future<void> setServed(String orderId, bool served);

  Future<void> setPrepTime(String orderId, int minutes);
}
