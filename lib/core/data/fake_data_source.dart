import 'dart:convert';

import 'package:flutter/services.dart';

abstract class FakeDataSource {
  const FakeDataSource(this.bundle);

  final AssetBundle bundle;

  Future<Map<String, Object?>> readObject(String filename) async {
    final Object? decoded = jsonDecode(
      await bundle.loadString('assets/mock/$filename'),
    );
    if (decoded is! Map<String, Object?>) {
      throw FormatException('Expected a JSON object', filename);
    }
    return decoded;
  }
}
