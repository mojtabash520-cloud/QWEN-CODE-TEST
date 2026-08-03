/// Prestige system for Loop Foundry
/// 
/// Allows players to reset their factory in exchange for Research Points
/// which provide permanent bonuses and unlock new content.

class PrestigeData {
  final int totalPrestiges;
  final int researchPoints;
  final List<String> unlockedPerks;
  final int blueprintSlots;
  final Map<String, double> permanentBonuses;

  const PrestigeData({
    this.totalPrestiges = 0,
    this.researchPoints = 0,
    this.unlockedPerks = const [],
    this.blueprintSlots = 1,
    this.permanentBonuses = const {},
  });

  PrestigeData copyWith({
    int? totalPrestiges,
    int? researchPoints,
    List<String>? unlockedPerks,
    int? blueprintSlots,
    Map<String, double>? permanentBonuses,
  }) {
    return PrestigeData(
      totalPrestiges: totalPrestiges ?? this.totalPrestiges,
      researchPoints: researchPoints ?? this.researchPoints,
      unlockedPerks: unlockedPerks ?? this.unlockedPerks,
      blueprintSlots: blueprintSlots ?? this.blueprintSlots,
      permanentBonuses: permanentBonuses ?? this.permanentBonuses,
    );
  }

  /// Calculate research points earned from a prestige
  static int calculateResearchPoints({
    required int totalOrdersCompleted,
    required int maxEfficiencyAchieved,
    required int totalCoinsEarned,
    required int factoryValue,
  }) {
    // Base calculation using deterministic integer math
    final basePoints = totalOrdersCompleted ~/ 10;
    final efficiencyBonus = (maxEfficiencyAchieved * 2) ~/ 100;
    final coinsBonus = totalCoinsEarned ~/ 10000;
    final valueBonus = factoryValue ~/ 5000;

    return basePoints + efficiencyBonus + coinsBonus + valueBonus;
  }

  /// Get permanent bonus multiplier for a specific category
  double getBonusMultiplier(String category) {
    return permanentBonuses[category] ?? 1.0;
  }

  /// Check if a perk is unlocked
  bool hasPerk(String perkId) => unlockedPerks.contains(perkId);

  /// Serialize to JSON-like map
  Map<String, dynamic> toJson() => {
        'totalPrestiges': totalPrestiges,
        'researchPoints': researchPoints,
        'unlockedPerks': unlockedPerks,
        'blueprintSlots': blueprintSlots,
        'permanentBonuses': permanentBonuses,
      };

  /// Deserialize from JSON-like map
  factory PrestigeData.fromJson(Map<String, dynamic> json) => PrestigeData(
        totalPrestiges: json['totalPrestiges'] ?? 0,
        researchPoints: json['researchPoints'] ?? 0,
        unlockedPerks: List<String>.from(json['unlockedPerks'] ?? []),
        blueprintSlots: json['blueprintSlots'] ?? 1,
        permanentBonuses: Map<String, double>.from(
          json['permanentBonuses'] ?? {},
        ),
      );
}

/// Available prestige perks
class PrestigePerks {
  static const String speedBoost = 'speed_boost';
  static const String capacityBoost = 'capacity_boost';
  static const String extraBlueprintSlot = 'extra_blueprint';
  static const String starterMoney = 'starter_money';
  static const String efficiencyInsight = 'efficiency_insight';
  static const String autoBalancer = 'auto_balancer';
  static const String quickUpgrade = 'quick_upgrade';
  static const String overflowProtection = 'overflow_protection';

  static const Map<String, PrestigePerkData> allPerks = {
    speedBoost: PrestigePerkData(
      id: speedBoost,
      name: 'Speed Boost',
      description: '+10% machine speed',
      cost: 5,
      bonusType: 'speed',
      bonusValue: 0.1,
    ),
    capacityBoost: PrestigePerkData(
      id: capacityBoost,
      name: 'Capacity Boost',
      description: '+15% machine capacity',
      cost: 5,
      bonusType: 'capacity',
      bonusValue: 0.15,
    ),
    extraBlueprintSlot: PrestigePerkData(
      id: extraBlueprintSlot,
      name: 'Extra Blueprint',
      description: '+1 blueprint slot',
      cost: 3,
      bonusType: 'blueprint',
      bonusValue: 1.0,
    ),
    starterMoney: PrestigePerkData(
      id: starterMoney,
      name: 'Starter Capital',
      description: 'Start with 500 coins after prestige',
      cost: 2,
      bonusType: 'starter_coins',
      bonusValue: 500.0,
    ),
    efficiencyInsight: PrestigePerkData(
      id: efficiencyInsight,
      name: 'Efficiency Insight',
      description: 'Show exact efficiency percentages',
      cost: 4,
      bonusType: 'ui',
      bonusValue: 0.0,
    ),
    autoBalancer: PrestigePerkData(
      id: autoBalancer,
      name: 'Auto Balancer',
      description: 'Conveyors auto-balance flow',
      cost: 8,
      bonusType: 'feature',
      bonusValue: 0.0,
    ),
    quickUpgrade: PrestigePerkData(
      id: quickUpgrade,
      name: 'Quick Upgrade',
      description: '-20% upgrade costs',
      cost: 6,
      bonusType: 'cost_reduction',
      bonusValue: 0.2,
    ),
    overflowProtection: PrestigePerkData(
      id: overflowProtection,
      name: 'Overflow Protection',
      description: 'Prevent item loss from overflow',
      cost: 7,
      bonusType: 'feature',
      bonusValue: 0.0,
    ),
  };
}

class PrestigePerkData {
  final String id;
  final String name;
  final String description;
  final int cost;
  final String bonusType;
  final double bonusValue;

  const PrestigePerkData({
    required this.id,
    required this.name,
    required this.description,
    required this.cost,
    required this.bonusType,
    required this.bonusValue,
  });
}

/// Service to manage prestige operations
class PrestigeService {
  PrestigeData _data;

  PrestigeService({PrestigeData? initialData})
      : _data = initialData ?? const PrestigeData();

  PrestigeData get data => _data;

  /// Check if player can prestige
  bool canPrestige({
    required int currentFactoryValue,
    required int ordersCompleted,
  }) {
    // Minimum requirements for first prestige
    if (_data.totalPrestiges == 0) {
      return currentFactoryValue >= 5000 && ordersCompleted >= 10;
    }
    return true;
  }

  /// Perform prestige reset
  PrestigeResult doPrestige({
    required int totalOrdersCompleted,
    required int maxEfficiencyAchieved,
    required int totalCoinsEarned,
    required int factoryValue,
  }) {
    if (!canPrestige(
      currentFactoryValue: factoryValue,
      ordersCompleted: totalOrdersCompleted,
    )) {
      return PrestigeResult(
        success: false,
        reason: 'Requirements not met',
        researchPointsEarned: 0,
      );
    }

    final pointsEarned = PrestigeData.calculateResearchPoints(
      totalOrdersCompleted: totalOrdersCompleted,
      maxEfficiencyAchieved: maxEfficiencyAchieved,
      totalCoinsEarned: totalCoinsEarned,
      factoryValue: factoryValue,
    );

    _data = _data.copyWith(
      totalPrestiges: _data.totalPrestiges + 1,
      researchPoints: _data.researchPoints + pointsEarned,
    );

    return PrestigeResult(
      success: true,
      reason: null,
      researchPointsEarned: pointsEarned,
      newTotalPrestiges: _data.totalPrestiges,
      newResearchPoints: _data.researchPoints,
    );
  }

  /// Purchase a prestige perk
  PerkPurchaseResult purchasePerk(String perkId) {
    final perk = PrestigePerks.allPerks[perkId];
    if (perk == null) {
      return PerkPurchaseResult(success: false, reason: 'Unknown perk');
    }

    if (_data.hasPerk(perkId)) {
      return PerkPurchaseResult(success: false, reason: 'Already owned');
    }

    if (_data.researchPoints < perk.cost) {
      return PerkPurchaseResult(
        success: false,
        reason: 'Not enough research points',
      );
    }

    // Apply the perk
    final updatedPerks = [..._data.unlockedPerks, perkId];
    Map<String, double> updatedBonuses = Map.from(_data.permanentBonuses);

    if (perk.bonusType != 'ui' && perk.bonusType != 'feature') {
      final currentBonus = updatedBonuses[perk.bonusType] ?? 1.0;
      if (perk.bonusType == 'cost_reduction') {
        updatedBonuses[perk.bonusType] = currentBonus - perk.bonusValue;
      } else if (perk.bonusType == 'blueprint') {
        // Handled separately
      } else {
        updatedBonuses[perk.bonusType] = currentBonus + perk.bonusValue;
      }
    }

    int blueprintSlots = _data.blueprintSlots;
    if (perk.bonusType == 'blueprint') {
      blueprintSlots += perk.bonusValue.toInt();
    }

    _data = _data.copyWith(
      unlockedPerks: updatedPerks,
      permanentBonuses: updatedBonuses,
      blueprintSlots: blueprintSlots,
      researchPoints: _data.researchPoints - perk.cost,
    );

    return PerkPurchaseResult(
      success: true,
      reason: null,
      perkId: perkId,
      remainingPoints: _data.researchPoints,
    );
  }

  /// Get applied bonuses for simulation
  SimulationBonuses getSimulationBonuses() {
    return SimulationBonuses(
      speedMultiplier: _data.getBonusMultiplier('speed'),
      capacityMultiplier: _data.getBonusMultiplier('capacity'),
      costReduction: _data.getBonusMultiplier('cost_reduction'),
      hasAutoBalancer: _data.hasPerk(PrestigePerks.autoBalancer),
      hasOverflowProtection: _data.hasPerk(PrestigePerks.overflowProtection),
    );
  }
}

class PrestigeResult {
  final bool success;
  final String? reason;
  final int researchPointsEarned;
  final int? newTotalPrestiges;
  final int? newResearchPoints;

  const PrestigeResult({
    required this.success,
    this.reason,
    required this.researchPointsEarned,
    this.newTotalPrestiges,
    this.newResearchPoints,
  });
}

class PerkPurchaseResult {
  final bool success;
  final String? reason;
  final String? perkId;
  final int? remainingPoints;

  const PerkPurchaseResult({
    required this.success,
    this.reason,
    this.perkId,
    this.remainingPoints,
  });
}

class SimulationBonuses {
  final double speedMultiplier;
  final double capacityMultiplier;
  final double costReduction;
  final bool hasAutoBalancer;
  final bool hasOverflowProtection;

  const SimulationBonuses({
    this.speedMultiplier = 1.0,
    this.capacityMultiplier = 1.0,
    this.costReduction = 1.0,
    this.hasAutoBalancer = false,
    this.hasOverflowProtection = false,
  });
}
