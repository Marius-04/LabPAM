import '../models/store_data.dart';

/// Source of the store data. The UI never talks to the asset file directly.
abstract class StoreRepository {
  Future<StoreData> loadStore();
}
