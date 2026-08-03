/// Developer tools for balancing and debugging
/// 
/// Only available in debug mode.

import 'dart:math' as math;

/// Debug mode controller
class DebugToolsService {
  bool _isDebugMode = false;
  bool _infiniteMoney = false;
  bool _instantProduction = false;
  double _tickSpeedMultiplier = 1.0;
  int _freeMachinePlacements = 0;

  DebugToolsService({bool isDebugMode = false}) {
    _isDebugMode = isDebugMode;
  }

  /// Check if debug mode is enabled
  bool get isDebugMode => _isDebugMode;

  /// Enable/disable debug mode
  set isDebugMode(bool value) => _isDebugMode = value;

  /// Toggle infinite money
  void toggleInfiniteMoney() {
    if (!_isDebugMode) return;
    _infiniteMoney = !_infiniteMoney;
  }

  /// Check if infinite money is enabled
  bool get isInfiniteMoney => _infiniteMoney && _isDebugMode;

  /// Toggle instant production
  void toggleInstantProduction() {
    if (!_isDebugMode) return;
    _instantProduction = !_instantProduction;
  }

  /// Check if instant production is enabled
  bool get isInstantProduction => _instantProduction && _isDebugMode;

  /// Set tick speed multiplier
  void setTickSpeedMultiplier(double multiplier) {
    if (!_isDebugMode) return;
    _tickSpeedMultiplier = multiplier.clamp(0.1, 10.0);
  }

  /// Get current tick speed multiplier
  double get tickSpeedMultiplier => _isDebugMode ? _tickSpeedMultiplier : 1.0;

  /// Add free machine placements
  void addFreePlacements(int count) {
    if (!_isDebugMode) return;
    _freeMachinePlacements += count;
  }

  /// Check if next placement is free
  bool consumeFreePlacement() {
    if (!_isDebugMode || _freeMachinePlacements <= 0) return false;
    _freeMachinePlacements--;
    return true;
  }

  /// Get debug state as map
  Map<String, dynamic> getDebugState() => {
        'isDebugMode': _isDebugMode,
        'infiniteMoney': _infiniteMoney,
        'instantProduction': _instantProduction,
        'tickSpeedMultiplier': _tickSpeedMultiplier,
        'freePlacements': _freeMachinePlacements,
      };
}

/// Economy inspector for balancing
class EconomyInspector {
  final List<EconomySnapshot> _snapshots = [];

  /// Record current economy state
  void recordSnapshot({
    required int tick,
    required int coins,
    required int income,
    required int expenses,
    required int factoryValue,
    required double efficiency,
  }) {
    _snapshots.add(EconomySnapshot(
      tick: tick,
      coins: coins,
      income: income,
      expenses: expenses,
      factoryValue: factoryValue,
      efficiency: efficiency,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));

    // Keep only last 100 snapshots
    if (_snapshots.length > 100) {
      _snapshots.removeAt(0);
    }
  }

  /// Calculate average income per tick
  double getAverageIncomePerTick({int lastNTicks = 50}) {
    if (_snapshots.length < 2) return 0.0;

    final recent = _snapshots.skip(_snapshots.length - lastNTicks).toList();
    if (recent.length < 2) return 0.0;

    final first = recent.first;
    final last = recent.last;

    final tickDiff = last.tick - first.tick;
    if (tickDiff <= 0) return 0.0;

    final coinDiff = last.coins - first.coins + 
        recent.fold<int>(0, (sum, s) => sum + s.expenses);

    return coinDiff / tickDiff;
  }

  /// Calculate time to first upgrade
  int estimateTimeToUpgrade(int upgradeCost) {
    final incomePerTick = getAverageIncomePerTick();
    if (incomePerTick <= 0) return -1;

    final currentCoins = _snapshots.isEmpty ? 0 : _snapshots.last.coins;
    final ticksNeeded = (upgradeCost - currentCoins) / incomePerTick;
    
    return (ticksNeeded / 20).round(); // Convert to seconds (20 ticks/sec)
  }

  /// Analyze economy balance
  EconomyAnalysis analyzeBalance() {
    if (_snapshots.length < 10) {
      return EconomyAnalysis(
        status: 'Insufficient data',
        issues: [],
        recommendations: [],
      );
    }

    final issues = <String>[];
    final recommendations = <String>[];

    final avgIncome = getAverageIncomePerTick();
    final lastSnapshot = _snapshots.last;

    // Check for income problems
    if (avgIncome < 0.5) {
      issues.add('Very low income');
      recommendations.add('Add more extractors or upgrade existing ones');
    }

    // Check for efficiency problems
    if (lastSnapshot.efficiency < 0.5) {
      issues.add('Low factory efficiency');
      recommendations.add('Check for bottlenecks and optimize flow');
    }

    // Check for expense problems
    final avgExpenses = _snapshots
        .skip(_snapshots.length - 20)
        .fold<int>(0, (sum, s) => sum + s.expenses) ~/ 20;

    if (avgExpenses > avgIncome * 2) {
      issues.add('Expenses exceed income');
      recommendations.add('Reduce unnecessary upgrades or increase production');
    }

    // Estimate progression times
    final timeToFirstUpgrade = estimateTimeToUpgrade(100);
    final timeToMidGame = estimateTimeToUpgrade(1000);

    String status;
    if (issues.isEmpty) {
      status = 'Balanced';
    } else if (issues.length <= 2) {
      status = 'Minor issues';
    } else {
      status = 'Needs rebalancing';
    }

    return EconomyAnalysis(
      status: status,
      issues: issues,
      recommendations: recommendations,
      averageIncomePerTick: avgIncome,
      estimatedTimeToFirstUpgrade: timeToFirstUpgrade,
      estimatedTimeToMidGame: timeToMidGame,
    );
  }

  /// Get recent snapshots
  List<EconomySnapshot> getRecentSnapshots(int count) {
    if (_snapshots.isEmpty) return [];
    return _snapshots.skip(_snapshots.length - count).toList();
  }

  /// Clear history
  void clearHistory() => _snapshots.clear();
}

/// Snapshot of economy state
class EconomySnapshot {
  final int tick;
  final int coins;
  final int income;
  final int expenses;
  final int factoryValue;
  final double efficiency;
  final int timestamp;

  const EconomySnapshot({
    required this.tick,
    required this.coins,
    required this.income,
    required this.expenses,
    required this.factoryValue,
    required this.efficiency,
    required this.timestamp,
  });
}

/// Analysis result
class EconomyAnalysis {
  final String status;
  final List<String> issues;
  final List<String> recommendations;
  final double? averageIncomePerTick;
  final int? estimatedTimeToFirstUpgrade;
  final int? estimatedTimeToMidGame;

  const EconomyAnalysis({
    required this.status,
    required this.issues,
    required this.recommendations,
    this.averageIncomePerTick,
    this.estimatedTimeToFirstUpgrade,
    this.estimatedTimeToMidGame,
  });
}

/// Performance overlay data collector
class PerformanceMonitor {
  int _frameCount = 0;
  int _totalTicks = 0;
  int _itemCount = 0;
  int _machineCount = 0;
  double _lastFps = 0.0;
  double _averageTickTime = 0.0;
  final List<double> _tickTimes = [];

  /// Record frame
  void recordFrame(double deltaTime) {
    _frameCount++;
    _lastFps = 1.0 / deltaTime;
  }

  /// Record tick processing time
  void recordTickTime(double milliseconds) {
    _totalTicks++;
    _tickTimes.add(milliseconds);
    
    // Keep rolling average of last 60 ticks
    if (_tickTimes.length > 60) {
      _tickTimes.removeAt(0);
    }
    
    _averageTickTime = _tickTimes.reduce((a, b) => a + b) / _tickTimes.length;
  }

  /// Update item count
  void updateItemCount(int count) => _itemCount = count;

  /// Update machine count
  void updateMachineCount(int count) => _machineCount = count;

  /// Get performance summary
  PerformanceSummary getSummary() {
    return PerformanceSummary(
      fps: _lastFps,
      averageTickMs: _averageTickTime,
      itemCount: _itemCount,
      machineCount: _machineCount,
      totalTicks: _totalTicks,
      isPerformant: _lastFps >= 55 && _averageTickTime < 16.0,
    );
  }

  /// Reset counters
  void reset() {
    _frameCount = 0;
    _totalTicks = 0;
    _tickTimes.clear();
    _averageTickTime = 0.0;
  }
}

/// Performance summary
class PerformanceSummary {
  final double fps;
  final double averageTickMs;
  final int itemCount;
  final int machineCount;
  final int totalTicks;
  final bool isPerformant;

  const PerformanceSummary({
    required this.fps,
    required this.averageTickMs,
    required this.itemCount,
    required this.machineCount,
    required this.totalTicks,
    required this.isPerformant,
  });

  @override
  String toString() {
    return 'FPS: ${fps.round()} | Tick: ${averageTickMs.toStringAsFixed(2)}ms | '
        'Items: $itemCount | Machines: $machineCount | '
        '${isPerformant ? "✓" : "⚠"}';
  }
}
