import '../../features/bill/data/repositories/supabase_bill_repository.dart';
import '../../features/bill/domain/repositories/bill_repository.dart';
import '../../features/menu/application/menu_seed_service.dart';
import '../../features/menu/data/datasources/local_menu_datasource.dart';
import '../../features/menu/data/repositories/supabase_menu_repository.dart';
import '../../features/menu/domain/entities/food_item.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/orders/data/repositories/supabase_order_repository.dart';
import '../../features/orders/domain/repositories/order_repository.dart';
import '../supabase/supabase_service.dart';

class AppDependencies {
  AppDependencies._({
    required this.menuRepository,
    required this.orderRepository,
    required this.billRepository,
    required this.menuSeedService,
    this.supabaseMenuRepository,
    this.supabaseOrderRepository,
    this.supabaseBillRepository,
  });

  final MenuRepository menuRepository;
  final OrderRepository orderRepository;
  final BillRepository billRepository;
  final MenuSeedService menuSeedService;

  final SupabaseMenuRepository? supabaseMenuRepository;
  final SupabaseOrderRepository? supabaseOrderRepository;
  final SupabaseBillRepository? supabaseBillRepository;

  static Future<AppDependencies> create() async {
    final localCatalog = const LocalMenuDatasource().getMenu();
    final localMenu = LocalMenuRepository(List<FoodItem>.from(localCatalog));

    if (!SupabaseService.instance.isInitialized) {
      return AppDependencies._(
        menuRepository: localMenu,
        orderRepository: InMemoryOrderRepository(),
        billRepository: InMemoryBillRepository(),
        menuSeedService: MenuSeedService(localMenu),
      );
    }

    final client = SupabaseService.instance.client!;
    final supabaseMenu = SupabaseMenuRepository(client);
    final supabaseOrders = SupabaseOrderRepository(client);
    final supabaseBills = SupabaseBillRepository(client);

    final menuRepo = FallbackMenuRepository(
      primary: supabaseMenu,
      fallback: localMenu,
    );

    return AppDependencies._(
      menuRepository: menuRepo,
      orderRepository: supabaseOrders,
      billRepository: supabaseBills,
      menuSeedService: MenuSeedService(supabaseMenu),
      supabaseMenuRepository: supabaseMenu,
      supabaseOrderRepository: supabaseOrders,
      supabaseBillRepository: supabaseBills,
    );
  }

  void dispose() {
    supabaseMenuRepository?.dispose();
    supabaseOrderRepository?.dispose();
    supabaseBillRepository?.dispose();
  }
}
