import 'package:equatable/equatable.dart';

class Currency extends Equatable {
  const Currency({
    required this.name,
    required this.code,
    required this.symbol,
  });

  final String name;
  final String code;
  final String symbol;

  @override
  List<Object> get props => [name, code, symbol];
}
