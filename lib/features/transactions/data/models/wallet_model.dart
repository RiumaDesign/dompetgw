import '../../domain/entities/wallet.dart';

class WalletModel extends Wallet {
  const WalletModel({
    super.id,
    required super.name,
    required super.type,
    super.icon,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      icon: json['icon'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'type': type, 'icon': icon};
  }
}
