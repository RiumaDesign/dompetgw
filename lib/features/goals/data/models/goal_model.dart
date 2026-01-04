import '../../domain/entities/goal.dart';

class GoalModel extends Goal {
  const GoalModel({
    super.id,
    required super.title,
    required super.description,
    required super.targetAmount,
    super.savedAmount,
    super.createdAt,
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      targetAmount: json['target_amount'],
      savedAmount: json['saved_amount'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'target_amount': targetAmount,
      'saved_amount': savedAmount,
      // created_at is handled by DB defaults usually, or passing it if needed
    };
  }
}
