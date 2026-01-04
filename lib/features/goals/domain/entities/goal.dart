import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final int? id;
  final String title;
  final String description;
  final int targetAmount;
  final int savedAmount;
  final DateTime? createdAt;

  const Goal({
    this.id,
    required this.title,
    required this.description,
    required this.targetAmount,
    this.savedAmount = 0,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    targetAmount,
    savedAmount,
    createdAt,
  ];
}
