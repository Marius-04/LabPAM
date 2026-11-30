import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/store_data.dart';
import 'store_repository.dart';

/// Loads the store data asynchronously from the JSON file bundled in assets.
class AssetStoreRepository implements StoreRepository {
  const AssetStoreRepository({
    this.assetPath = 'assets/data/gemstore.json',
    this.delay = const Duration(milliseconds: 900),
  });

  final String assetPath;

  /// Small artificial delay so the Loading state is visible.
  final Duration delay;

  @override
  Future<StoreData> loadStore() async {
    await Future<void>.delayed(delay);
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return StoreData.fromJson(decoded);
  }
}
