import 'package:flutter/foundation.dart';

import '../data/datasources/local_menu_datasource.dart';
import '../data/repositories/aws_menu_repository.dart';
import '../domain/repositories/menu_repository.dart';

class MenuSeedService {
  const MenuSeedService(this._repository);

  final MenuRepository _repository;

  /// Uploads embedded catalog when remote AWS menu is empty. Safe to call in background.
  Future<void> seedIfEmpty() async {
    final hasItems = await _hasRemoteItems();
    if (hasItems) return;

    final catalog = const LocalMenuDatasource().getMenu();
    debugPrint('[MenuSeed] seeding ${catalog.length} items to AWS…');
    await _repository.seedMenu(catalog);
    debugPrint('[MenuSeed] done');
  }

  Future<bool> _hasRemoteItems() async {
    if (_repository is AwsMenuRepository) {
      return _repository.hasItems();
    }
    return (await _repository.countItems()) > 0;
  }
}
