import '../../features/bill/data/repositories/aws_bill_repository.dart';
import '../../features/bill/domain/repositories/bill_repository.dart';
import '../../features/menu/application/menu_seed_service.dart';
import '../../features/menu/data/datasources/local_menu_datasource.dart';
import '../../features/menu/data/repositories/aws_menu_repository.dart';
import '../../features/menu/domain/entities/food_item.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/orders/data/repositories/aws_order_repository.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../api/api_service.dart';

class AppDependencies {
  AppDependencies._({
    required this.menuRepository,
    required this.orderRepository,
    required this.billRepository,
    required this.menuSeedService,
    this.awsMenuRepository,
    this.awsOrderRepository,
    this.awsBillRepository,
  });

  final MenuRepository menuRepository;
  final OrderRepository orderRepository;
  final BillRepository billRepository;
  final MenuSeedService menuSeedService;

  final AwsMenuRepository? awsMenuRepository;
  final AwsOrderRepository? awsOrderRepository;
  final AwsBillRepository? awsBillRepository;

  static Future<AppDependencies> create() async {
    final localCatalog = const LocalMenuDatasource().getMenu();
    final localMenu = LocalMenuRepository(List<FoodItem>.from(localCatalog));

    if (!ApiService.instance.isInitialized) {
      return AppDependencies._(
        menuRepository: localMenu,
        orderRepository: InMemoryOrderRepository(),
        billRepository: InMemoryBillRepository(),
        menuSeedService: MenuSeedService(localMenu),
      );
    }

    final client = ApiService.instance.client!;
    final awsMenu = AwsMenuRepository(client);
    final awsOrders = AwsOrderRepository(client);
    final awsBills = AwsBillRepository(client);

    final menuRepo = FallbackMenuRepository(
      primary: awsMenu,
      fallback: localMenu,
    );

    return AppDependencies._(
      menuRepository: menuRepo,
      orderRepository: awsOrders,
      billRepository: awsBills,
      menuSeedService: MenuSeedService(awsMenu),
      awsMenuRepository: awsMenu,
      awsOrderRepository: awsOrders,
      awsBillRepository: awsBills,
    );
  }

  void dispose() {
    awsMenuRepository?.dispose();
    awsOrderRepository?.dispose();
    awsBillRepository?.dispose();
  }
}
