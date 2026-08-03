import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Player economy state
class EconomyState {
  final int coins;
  final List<Transaction> transactions;
  final Map<String, int> unlockedMachines;
  
  const EconomyState({
    this.coins = 0,
    this.transactions = const [],
    this.unlockedMachines = const {},
  });
  
  EconomyState copyWith({
    int? coins,
    List<Transaction>? transactions,
    Map<String, int>? unlockedMachines,
  }) {
    return EconomyState(
      coins: coins ?? this.coins,
      transactions: transactions ?? this.transactions,
      unlockedMachines: unlockedMachines ?? this.unlockedMachines,
    );
  }
}

/// Transaction record
class Transaction {
  final int amount;
  final String reason;
  final DateTime timestamp;
  
  const Transaction({
    required this.amount,
    required this.reason,
    required this.timestamp,
  });
  
  @override
  String toString() => '${amount > 0 ? '+' : ''}$amount ($reason)';
}

/// Riverpod provider for economy state
final economyProvider = StateNotifierProvider<EconomyNotifier, EconomyState>(
  (ref) => EconomyNotifier(),
);

/// Economy notifier managing player currency and transactions
class EconomyNotifier extends StateNotifier<EconomyState> {
  EconomyNotifier() : super(const EconomyState());
  
  /// Add coins to player balance
  void addCoins(int amount, String reason) {
    if (amount <= 0) return;
    
    final transaction = Transaction(
      amount: amount,
      reason: reason,
      timestamp: DateTime.now(),
    );
    
    state = state.copyWith(
      coins: state.coins + amount,
      transactions: [...state.transactions, transaction].take(100).toList(),
    );
  }
  
  /// Spend coins from player balance
  bool spendCoins(int amount, String reason) {
    if (amount <= 0 || state.coins < amount) return false;
    
    final transaction = Transaction(
      amount: -amount,
      reason: reason,
      timestamp: DateTime.now(),
    );
    
    state = state.copyWith(
      coins: state.coins - amount,
      transactions: [...state.transactions, transaction].take(100).toList(),
    );
    
    return true;
  }
  
  /// Unlock a machine type
  void unlockMachine(String machineType, {int level = 1}) {
    if (state.unlockedMachines.containsKey(machineType)) return;
    
    state = state.copyWith(
      unlockedMachines: {
        ...state.unlockedMachines,
        machineType: level,
      },
    );
  }
  
  /// Check if machine is unlocked
  bool isMachineUnlocked(String machineType) {
    return state.unlockedMachines.containsKey(machineType);
  }
  
  /// Get machine level
  int getMachineLevel(String machineType) {
    return state.unlockedMachines[machineType] ?? 0;
  }
  
  /// Load state from JSON
  void loadFromJson(Map<String, dynamic> data) {
    final coins = data['coins'] as int? ?? 0;
    final transactionsData = data['transactions'] as List? ?? [];
    final unlockedData = data['unlockedMachines'] as Map? ?? {};
    
    final transactions = transactionsData
        .map((t) => Transaction(
              amount: t['amount'] as int,
              reason: t['reason'] as String,
              timestamp: DateTime.parse(t['timestamp'] as String),
            ))
        .toList();
    
    final unlockedMachines = Map<String, int>.from(unlockedData);
    
    state = EconomyState(
      coins: coins,
      transactions: transactions,
      unlockedMachines: unlockedMachines,
    );
  }
  
  /// Convert state to JSON
  Map<String, dynamic> toJson() {
    return {
      'coins': state.coins,
      'transactions': state.transactions
          .map((t) => {
                'amount': t.amount,
                'reason': t.reason,
                'timestamp': t.timestamp.toIso8601String(),
              })
          .toList(),
      'unlockedMachines': state.unlockedMachines,
    };
  }
}
