import 'dart:convert';

import 'package:flutter/services.dart';

class CurrencyLocalDataSource {
  const CurrencyLocalDataSource(this._bundle);
  final AssetBundle _bundle;

  Future<List<dynamic>> load() async =>
      jsonDecode(await _bundle.loadString('assets/currency.json'))
          as List<dynamic>;
}
