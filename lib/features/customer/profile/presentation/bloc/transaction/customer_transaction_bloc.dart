import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../../core/error/failures.dart';
import '../../../../../admin/transactions/domain/entities/transaction_entity.dart';
import '../../../../../admin/transactions/domain/usecases/transaction_usecases.dart';
import '../../cubit/user_profile_cubit.dart';
import 'customer_transaction_event.dart';
import 'customer_transaction_state.dart';

class CustomerTransactionBloc extends Bloc<CustomerTransactionEvent, CustomerTransactionState> {
  final TransactionUseCases transactionUseCases;
  final UserProfileCubit userProfileCubit;

  CustomerTransactionBloc({
    required this.transactionUseCases,
    required this.userProfileCubit,
  }) : super(const CustomerTransactionState()) {
    on<LoadUserTransactionsEvent>(_onLoadUserTransactions);
    on<RefreshUserTransactionsEvent>(_onRefreshUserTransactions);
    on<FilterTransactionsByStatusEvent>(_onFilterTransactionsByStatus);
  }

  Future<void> _onLoadUserTransactions(
      LoadUserTransactionsEvent event,
      Emitter<CustomerTransactionState> emit,
      ) async {
    try {
      if (!event.forceRefresh && state.status == CustomerTransactionStatus.loaded) {
        return;
      }

      emit(state.copyWith(status: CustomerTransactionStatus.loading));

      final userId = _getCurrentUserId();
      if (userId == null) {
        emit(state.copyWith(
          status: CustomerTransactionStatus.error,
          errorMessage: 'User not logged in',
        ));
        return;
      }


      final transactions = await transactionUseCases.getTransactionsByUserId(userId);

      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      emit(state.copyWith(
        status: CustomerTransactionStatus.loaded,
        transactions: transactions,
        filteredTransactions: transactions,
        selectedFilter: 'all',
        totalCount: transactions.length,
        errorMessage: '',
      ));
    } catch (e) {

      String errorMessage = 'Failed to load transactions';
      if (e is ServerFailure) {
        errorMessage = e.message;
      }

      emit(state.copyWith(
        status: CustomerTransactionStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  Future<void> _onRefreshUserTransactions(
      RefreshUserTransactionsEvent event,
      Emitter<CustomerTransactionState> emit,
      ) async {
    try {
      emit(state.copyWith(status: CustomerTransactionStatus.refreshing));

      final userId = _getCurrentUserId();
      if (userId == null) {
        emit(state.copyWith(
          status: CustomerTransactionStatus.error,
          errorMessage: 'User not logged in',
        ));
        return;
      }


      final transactions = await transactionUseCases.getTransactionsByUserId(userId);

      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));


      List<TransactionEntity> filtered = transactions;
      String currentFilter = state.selectedFilter;

      if (currentFilter != 'all') {
        filtered = _applyFilter(transactions, currentFilter);
      }

      emit(state.copyWith(
        status: CustomerTransactionStatus.loaded,
        transactions: transactions,
        filteredTransactions: filtered,
        selectedFilter: currentFilter,
        totalCount: transactions.length,
        errorMessage: '',
      ));
    } catch (e) {

      emit(state.copyWith(
        status: CustomerTransactionStatus.error,
        errorMessage: 'Failed to refresh transactions',
      ));
    }
  }

  void _onFilterTransactionsByStatus(
      FilterTransactionsByStatusEvent event,
      Emitter<CustomerTransactionState> emit,
      ) {

    if (event.status == 'all') {
      // Show all transactions
      emit(CustomerTransactionState(
        status: state.status,
        transactions: state.transactions,
        filteredTransactions: state.transactions,
        selectedFilter: 'all',
        errorMessage: state.errorMessage,
        totalCount: state.totalCount,
      ));
    } else {
      // Filter by specific status
      final filtered = _applyFilter(state.transactions, event.status);

      emit(CustomerTransactionState(
        status: state.status,
        transactions: state.transactions,
        filteredTransactions: filtered,
        selectedFilter: event.status,
        errorMessage: state.errorMessage,
        totalCount: state.totalCount,
      ));
    }

  }

  List<TransactionEntity> _applyFilter(
      List<TransactionEntity> transactions,
      String status,
      ) {

    final filtered = transactions.where((t) {
      final transactionStatus = t.status.toLowerCase().trim();
      final filterStatus = status.toLowerCase().trim();
      final matches = transactionStatus == filterStatus;

      if (!matches) {
      }

      return matches;
    }).toList();

    return filtered;
  }

  String? _getCurrentUserId() {
    final profileState = userProfileCubit.state;
    if (profileState.status == UserProfileStatus.loaded &&
        profileState.user != null) {
      return profileState.user!.id;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    return firebaseUser?.uid;
  }
}