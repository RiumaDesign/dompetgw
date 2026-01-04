import 'package:equatable/equatable.dart';

class Wallet extends Equatable {
  final int? id;
  final String name;
  final String type; // Cash, Bank, E-Wallet
  final String? icon;

  const Wallet({this.id, required this.name, required this.type, this.icon});

  @override
  List<Object?> get props => [id, name, type, icon];
}
