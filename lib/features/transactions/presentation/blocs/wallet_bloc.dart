import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';

// Events
abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object> get props => [];
}

class GetWalletsEvent extends WalletEvent {}

class AddWalletEvent extends WalletEvent {
  final Wallet wallet;
  const AddWalletEvent(this.wallet);
  @override
  List<Object> get props => [wallet];
}

// States
abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final List<Wallet> wallets;
  const WalletLoaded(this.wallets);
  @override
  List<Object> get props => [wallets];
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);
  @override
  List<Object> get props => [message];
}

// Bloc
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final WalletRepository repository;

  WalletBloc({required this.repository}) : super(WalletInitial()) {
    on<GetWalletsEvent>((event, emit) async {
      emit(WalletLoading());
      final result = await repository.getWallets();
      result.fold(
        (failure) => emit(WalletError(failure)),
        (data) => emit(WalletLoaded(data)),
      );
    });

    on<AddWalletEvent>((event, emit) async {
      final result = await repository.addWallet(event.wallet);
      result.fold(
        (failure) => emit(WalletError(failure)),
        (success) => add(GetWalletsEvent()), // Reload wallets
      );
    });
  }
}
