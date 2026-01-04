import 'package:dartz/dartz.dart';
import '../entities/wallet.dart';

abstract class WalletRepository {
  Future<Either<String, List<Wallet>>> getWallets();
  Future<Either<String, bool>> addWallet(Wallet wallet);
}
