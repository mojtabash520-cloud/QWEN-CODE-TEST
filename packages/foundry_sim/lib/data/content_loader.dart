/// Content loader for data-driven game content
/// 
/// Loads machines, orders, upgrades, and localization from JSON/YAML files.

import 'dart:convert';

/// Service for loading game content from data files
class ContentLoader {
  final String basePath;

  const ContentLoader({this.basePath = 'assets/data'});

  /// Load machine definitions from JSON
  MachineData loadMachines(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return MachineData.fromJson(json);
  }

  /// Load order templates from JSON
  OrderData loadOrders(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return OrderData.fromJson(json);
  }

  /// Generate procedural orders based on player progress
  List<OrderTemplate> generateProceduralOrders({
    required int playerLevel,
    required List<String> unlockedShapes,
    required List<String> unlockedColors,
    required OrderData orderData,
  }) {
    final generated = <OrderTemplate>[];
    final templates = orderData.proceduralTemplates;

    // Select appropriate template based on level
    final templateIndex = (playerLevel ~/ 10).clamp(0, templates.length - 1);
    final template = templates[templateIndex];

    // Generate multiple orders with variation
    for (int i = 0; i < 5; i++) {
      final shape = _selectFromPool(unlockedShapes, template.shapePool, i);
      final color = _selectFromPool(unlockedColors, template.colorPool, i + 1);
      
      final quantity = (template.quantityBase * 
          _pow(template.quantityGrowth, playerLevel ~/ 5)).round();
      
      final efficiency = (template.efficiencyBase - 
          template.efficiencyDecay * playerLevel).clamp(0.5, 1.0);
      
      final hasTimeLimit = _deterministicChance(i, template.timeLimitChance);
      final timeLimit = hasTimeLimit 
          ? (template.timeLimitBase * (1 + playerLevel * 0.1)).round()
          : null;
      
      final reward = (template.rewardBase * 
          _pow(template.rewardGrowth, playerLevel ~/ 3)).round();

      generated.add(OrderTemplate(
        id: 'proc_${playerLevel}_$i',
        targetShape: shape,
        targetColor: color,
        quantity: quantity,
        efficiencyThreshold: efficiency,
        timeLimitSeconds: timeLimit,
        rewardCoins: reward,
        difficulty: (playerLevel / 5).round() + 1,
        isProcedural: true,
      ));
    }

    return generated;
  }

  /// Deterministically select from pool
  String _selectFromPool(List<String> unlocked, List<String> pool, int seed) {
    final combined = unlocked.where(pool.contains).toList();
    if (combined.isEmpty) return pool.first;
    return combined[seed % combined.length];
  }

  /// Deterministic chance check
  bool _deterministicChance(int seed, double chance) {
    return (seed * 7919) % 10000 < (chance * 10000).round();
  }

  /// Integer power function
  double _pow(double base, int exp) {
    double result = 1.0;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }
}

/// Machine data loaded from JSON
class MachineData {
  final int version;
  final Map<String, MachineDefinition> machines;
  final UnlockTree unlockTree;

  const MachineData({
    required this.version,
    required this.machines,
    required this.unlockTree,
  });

  factory MachineData.fromJson(Map<String, dynamic> json) {
    final machinesJson = json['machines'] as Map<String, dynamic>;
    final machines = <String, MachineDefinition>{};
    
    machinesJson.forEach((key, value) {
      machines[key] = MachineDefinition.fromJson(value as Map<String, dynamic>);
    });

    return MachineData(
      version: json['version'] ?? 1,
      machines: machines,
      unlockTree: UnlockTree.fromJson(json['unlock_tree'] as Map<String, dynamic>),
    );
  }
}

/// Definition of a single machine type
class MachineDefinition {
  final String id;
  final String name;
  final double baseSpeed;
  final int baseCapacity;
  final int baseCost;
  final List<UpgradeLevel> upgradeLevels;
  final int researchPointsRequired;

  const MachineDefinition({
    required this.id,
    required this.name,
    required this.baseSpeed,
    required this.baseCapacity,
    required this.baseCost,
    required this.upgradeLevels,
    required this.researchPointsRequired,
  });

  factory MachineDefinition.fromJson(Map<String, dynamic> json) {
    final upgradesJson = json['upgrade_levels'] as List<dynamic>;
    final upgrades = upgradesJson
        .map((u) => UpgradeLevel.fromJson(u as Map<String, dynamic>))
        .toList();

    return MachineDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      baseSpeed: (json['base_speed'] as num).toDouble(),
      baseCapacity: json['base_capacity'] as int,
      baseCost: json['base_cost'] as int,
      upgradeLevels: upgrades,
      researchPointsRequired: json['research_points_required'] ?? 0,
    );
  }
}

/// Upgrade level for a machine
class UpgradeLevel {
  final int level;
  final double speedMultiplier;
  final int capacity;
  final int cost;
  final String? unlocksFeature;

  const UpgradeLevel({
    required this.level,
    required this.speedMultiplier,
    required this.capacity,
    required this.cost,
    this.unlocksFeature,
  });

  factory UpgradeLevel.fromJson(Map<String, dynamic> json) {
    return UpgradeLevel(
      level: json['level'] as int,
      speedMultiplier: (json['speed_multiplier'] as num).toDouble(),
      capacity: json['capacity'] as int,
      cost: json['cost'] as int,
      unlocksFeature: json['unlocks_feature'] as String?,
    );
  }
}

/// Technology unlock tree
class UnlockTree {
  final String root;
  final Map<String, List<String>> dependencies;

  const UnlockTree({
    required this.root,
    required this.dependencies,
  });

  factory UnlockTree.fromJson(Map<String, dynamic> json) {
    final depsJson = json['dependencies'] as Map<String, dynamic>;
    final dependencies = <String, List<String>>{};
    
    depsJson.forEach((key, value) {
      dependencies[key] = (value as List<dynamic>).cast<String>();
    });

    return UnlockTree(
      root: json['root'] as String,
      dependencies: dependencies,
    );
  }

  /// Check if a machine is unlocked given available machines
  bool isUnlocked(String machineId, Set<String> availableMachines) {
    final deps = dependencies[machineId] ?? [];
    return deps.every(availableMachines.contains);
  }

  /// Get machines that can be unlocked next
  List<String> getAvailableUnlocks(Set<String> availableMachines) {
    final available = <String>[];
    
    for (final entry in dependencies.entries) {
      if (!availableMachines.contains(entry.key) &&
          entry.value.every(availableMachines.contains)) {
        available.add(entry.key);
      }
    }
    
    return available;
  }
}

/// Order data loaded from JSON
class OrderData {
  final int version;
  final List<OrderTemplate> orders;
  final List<ProceduralTemplate> proceduralTemplates;

  const OrderData({
    required this.version,
    required this.orders,
    required this.proceduralTemplates,
  });

  factory OrderData.fromJson(Map<String, dynamic> json) {
    final ordersJson = json['orders'] as List<dynamic>;
    final orders = ordersJson
        .map((o) => OrderTemplate.fromJson(o as Map<String, dynamic>))
        .toList();

    final templatesJson = json['procedural_templates'] as List<dynamic>;
    final templates = templatesJson
        .map((t) => ProceduralTemplate.fromJson(t as Map<String, dynamic>))
        .toList();

    return OrderData(
      version: json['version'] ?? 1,
      orders: orders,
      proceduralTemplates: templates,
    );
  }
}

/// Template for generating orders
class OrderTemplate {
  final String id;
  final String targetShape;
  final String targetColor;
  final int quantity;
  final double efficiencyThreshold;
  final int? timeLimitSeconds;
  final int rewardCoins;
  final int difficulty;
  final List<String> unlocksNext;
  final bool isProcedural;

  const OrderTemplate({
    required this.id,
    required this.targetShape,
    required this.targetColor,
    required this.quantity,
    required this.efficiencyThreshold,
    this.timeLimitSeconds,
    required this.rewardCoins,
    required this.difficulty,
    this.unlocksNext = const [],
    this.isProcedural = false,
  });

  factory OrderTemplate.fromJson(Map<String, dynamic> json) {
    return OrderTemplate(
      id: json['id'] as String,
      targetShape: json['target_shape'] as String,
      targetColor: json['target_color'] as String,
      quantity: json['quantity'] as int,
      efficiencyThreshold: (json['efficiency_threshold'] as num).toDouble(),
      timeLimitSeconds: json['time_limit_seconds'] as int?,
      rewardCoins: json['reward_coins'] as int,
      difficulty: json['difficulty'] as int? ?? 1,
      unlocksNext: (json['unlocks_next'] as List<dynamic>?)?.cast<String>() ?? [],
      isProcedural: json['is_procedural'] as bool? ?? false,
    );
  }
}

/// Template for procedural order generation
class ProceduralTemplate {
  final List<String> shapePool;
  final List<String> colorPool;
  final int quantityBase;
  final double quantityGrowth;
  final double efficiencyBase;
  final double efficiencyDecay;
  final double timeLimitChance;
  final int timeLimitBase;
  final int rewardBase;
  final double rewardGrowth;

  const ProceduralTemplate({
    required this.shapePool,
    required this.colorPool,
    required this.quantityBase,
    required this.quantityGrowth,
    required this.efficiencyBase,
    required this.efficiencyDecay,
    required this.timeLimitChance,
    required this.timeLimitBase,
    required this.rewardBase,
    required this.rewardGrowth,
  });

  factory ProceduralTemplate.fromJson(Map<String, dynamic> json) {
    return ProceduralTemplate(
      shapePool: (json['shape_pool'] as List<dynamic>).cast<String>(),
      colorPool: (json['color_pool'] as List<dynamic>).cast<String>(),
      quantityBase: json['quantity_base'] as int,
      quantityGrowth: (json['quantity_growth'] as num).toDouble(),
      efficiencyBase: (json['efficiency_base'] as num).toDouble(),
      efficiencyDecay: (json['efficiency_decay'] as num).toDouble(),
      timeLimitChance: (json['time_limit_chance'] as num).toDouble(),
      timeLimitBase: json['time_limit_base'] as int,
      rewardBase: json['reward_base'] as int,
      rewardGrowth: (json['reward_growth'] as num).toDouble(),
    );
  }
}
