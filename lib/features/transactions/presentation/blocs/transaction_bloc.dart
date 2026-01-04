import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/use_cases/get_transaction.dart';
import '../../domain/use_cases/add_transaction.dart';
import '../../domain/use_cases/delete_transaction.dart';
import '../../domain/use_cases/update_transaction.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetTransactionUseCase getUseCase;
  final AddTransactionUseCase addUseCase;
  final DeleteTransactionUseCase deleteUseCase;
  final UpdateTransactionUseCase updateUseCase;

  TransactionBloc({
    required this.getUseCase,
    required this.addUseCase,
    required this.deleteUseCase,
    required this.updateUseCase,
  }) : super(TransactionInitial()) {
    on<GetTransactionEvent>((event, emit) async {
      emit(TransactionLoading());
      final result = await getUseCase.call();

      result.fold((error) => emit(TransactionError(error)), (data) {
        int total = 0;
        for (var item in data) {
          if (item.isExpense) {
            total -= item.amount;
          } else {
            total += item.amount;
          }
        }
        emit(TransactionLoaded(data, total));
      });
    });

    on<AddTransactionEvent>((event, emit) async {
      final result = await addUseCase.call(event.transaction);
      result.fold((failure) {
        emit(TransactionError(failure));
        add(GetTransactionEvent()); // Refresh / Recover state
      }, (success) => add(GetTransactionEvent()));
    });

    on<DeleteTransactionEvent>((event, emit) async {
      final result = await deleteUseCase.call(event.id);
      result.fold((failure) {
        emit(TransactionError(failure));
        add(GetTransactionEvent());
      }, (success) => add(GetTransactionEvent()));
    });

    on<UpdateTransactionEvent>((event, emit) async {
      final result = await updateUseCase.call(event.transaction);
      result.fold((failure) {
        emit(TransactionError(failure));
        add(GetTransactionEvent());
      }, (success) => add(GetTransactionEvent()));
    });
  }
}
