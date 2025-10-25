import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/usecases/transaction_usecases.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactionsEvent extends TransactionEvent {
  final int page;
  final int limit;

  const LoadTransactionsEvent({this.page = 1, this.limit = 20});

  @override
  List<Object?> get props => [page, limit];
}

class LoadMoreTransactionsEvent extends TransactionEvent {
  final int page;
  final int limit;

  const LoadMoreTransactionsEvent({required this.page, this.limit = 20});

  @override
  List<Object?> get props => [page, limit];
}

class GetTransactionEvent extends TransactionEvent {
  final String id;

  const GetTransactionEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

class SetTransactionsEvent extends TransactionEvent {
  final List<TransactionEntity> transactions;
  final int total;

  const SetTransactionsEvent({required this.transactions, required this.total});

  @override
  List<Object?> get props => [transactions, total];
}

class TransactionErrorEvent extends TransactionEvent {
  final String message;

  const TransactionErrorEvent(this.message);

  @override
  List<Object?> get props => [message];
}

// States
abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final List<TransactionEntity> transactions;
  final int total;
  final int currentPage;
  final bool hasReachedMax;

  const TransactionsLoaded({
    required this.transactions,
    required this.total,
    required this.currentPage,
    required this.hasReachedMax,
  });

  @override
  List<Object?> get props => [transactions, total, currentPage, hasReachedMax];

  TransactionsLoaded copyWith({
    List<TransactionEntity>? transactions,
    int? total,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return TransactionsLoaded(
      transactions: transactions ?? this.transactions,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }
}

class TransactionLoaded extends TransactionState {
  final TransactionEntity transaction;

  const TransactionLoaded({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError({required this.message});

  @override
  List<Object?> get props => [message];
}

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionUseCases transactionUseCases;
  List<TransactionEntity>? _cachedTransactions;
  int _totalTransactions = 0;
  int _currentPage = 1;
  bool _hasReachedMax = false;

  TransactionBloc({required this.transactionUseCases}) : super(TransactionInitial()) {
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<LoadMoreTransactionsEvent>(_onLoadMoreTransactions);
    on<GetTransactionEvent>(_onGetTransaction);
    on<SetTransactionsEvent>(_onSetTransactions);
    on<TransactionErrorEvent>(_onTransactionError);
  }

  Future<void> _onLoadTransactions(
      LoadTransactionsEvent event,
      Emitter<TransactionState> emit,
      ) async {
    if (_cachedTransactions != null && event.page == 1) {
      emit(TransactionsLoaded(
        transactions: _cachedTransactions!,
        total: _totalTransactions,
        currentPage: _currentPage,
        hasReachedMax: _hasReachedMax,
      ));
      return;
    }

    emit(TransactionLoading());
    try {
      final result = await transactionUseCases.getTransactions(
        page: event.page,
        limit: event.limit,
      );

      _cachedTransactions = result.transactions;
      _totalTransactions = result.total;
      _currentPage = event.page;
      _hasReachedMax = result.transactions.length < event.limit;

      emit(TransactionsLoaded(
        transactions: _cachedTransactions!,
        total: _totalTransactions,
        currentPage: _currentPage,
        hasReachedMax: _hasReachedMax,
      ));
    } catch (e) {
      emit(TransactionError(message: e.toString()));
    }
  }

  Future<void> _onLoadMoreTransactions(
      LoadMoreTransactionsEvent event,
      Emitter<TransactionState> emit,
      ) async {
    final currentState = state;
    if (currentState is TransactionsLoaded && !currentState.hasReachedMax) {
      try {
        final result = await transactionUseCases.getTransactions(
          page: event.page,
          limit: event.limit,
        );

        _cachedTransactions = [...currentState.transactions, ...result.transactions];
        _totalTransactions = result.total;
        _currentPage = event.page;
        _hasReachedMax = result.transactions.length < event.limit;

        emit(TransactionsLoaded(
          transactions: _cachedTransactions!,
          total: _totalTransactions,
          currentPage: _currentPage,
          hasReachedMax: _hasReachedMax,
        ));
      } catch (e) {
        emit(TransactionError(message: e.toString()));
      }
    }
  }

  Future<void> _onGetTransaction(
      GetTransactionEvent event,
      Emitter<TransactionState> emit,
      ) async {
    emit(TransactionLoading());
    try {
      final transaction = await transactionUseCases.getTransactionById(event.id);
      emit(TransactionLoaded(transaction: transaction));
    } catch (e) {
      emit(TransactionError(message: e.toString()));
    }
  }

  void _onSetTransactions(
      SetTransactionsEvent event,
      Emitter<TransactionState> emit,
      ) {
    _cachedTransactions = event.transactions;
    _totalTransactions = event.total;
    _currentPage = 1;
    _hasReachedMax = event.transactions.length < 20;
    emit(TransactionsLoaded(
      transactions: event.transactions,
      total: event.total,
      currentPage: _currentPage,
      hasReachedMax: _hasReachedMax,
    ));
  }

  void _onTransactionError(
      TransactionErrorEvent event,
      Emitter<TransactionState> emit,
      ) {
    emit(TransactionError(message: event.message));
  }
}