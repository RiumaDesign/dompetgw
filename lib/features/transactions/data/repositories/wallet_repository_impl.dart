import 'package:dartz/dartz.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../data_sources/wallet_remote_data_source.dart';
import '../models/wallet_model.dart'; // Import added

class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;

  WalletRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<Wallet>>> getWallets() async {
    try {
      final result = await remoteDataSource.getWallets();
      return Right(result);
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, bool>> addWallet(Wallet wallet) async {
    try {
      // Convert Entity to Model
      final model = WalletModel(
        name: wallet.name,
        type: wallet.type,
        icon: wallet.icon,
      );
      await remoteDataSource.addWallet(model);
      return const Right(true);
    } catch (e) {
      return Left(e.toString());
    }
  }
}
