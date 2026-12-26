import 'dart:convert';

import 'package:flutter/services.dart';

/// Reads JSON configuration files bundled under `assets/data/`.
class LocalJsonDataSource {
  LocalJsonDataSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<Map<String, dynamic>> loadMap(String assetPath) async {
    final String raw = await _bundle.loadString(assetPath);
    final Object? decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    throw FormatException('Expected JSON object at $assetPath');
  }

  Future<List<Map<String, dynamic>>> loadObjectList(
    String assetPath, {
    String? rootKey,
  }) async {
    final String raw = await _bundle.loadString(assetPath);
    final Object? decoded = jsonDecode(raw);

    if (decoded is List<dynamic>) {
      return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    if (decoded is Map<String, dynamic> && rootKey != null) {
      final Object? nested = decoded[rootKey];
      if (nested is List<dynamic>) {
        return nested.whereType<Map<String, dynamic>>().toList(growable: false);
      }
    }
    throw FormatException('Expected JSON array at $assetPath');
  }
}
