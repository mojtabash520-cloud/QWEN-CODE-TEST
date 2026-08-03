/// Versioned save format with migration support
/// 
/// Ensures save compatibility across game updates.

import 'dart:convert';
import 'dart:typed_data';

/// Current save format version
const int currentSaveVersion = 1;

/// Wrapper for versioned save data
class VersionedSaveData {
  final int version;
  final Map<String, dynamic> data;
  final String checksum;

  const VersionedSaveData({
    required this.version,
    required this.data,
    required this.checksum,
  });

  /// Create from game state
  factory VersionedSaveData.fromGameState({
    required int playerCoins,
    required int researchPoints,
    required List<String> unlockedMachines,
    required Map<String, int> machineLevels,
    required String factoryBlueprint,
    required List<Map<String, dynamic>> completedOrders,
    required Map<String, dynamic> settings,
    required Map<String, dynamic> prestigeData,
    required int lastSaveTimestamp,
    required int simulationTick,
    required Uint8List simulationState,
  }) {
    final data = {
      'player': {
        'coins': playerCoins,
        'researchPoints': researchPoints,
        'unlockedMachines': unlockedMachines,
        'machineLevels': machineLevels,
        'completedOrders': completedOrders,
      },
      'factory': {
        'blueprint': factoryBlueprint,
      },
      'settings': settings,
      'prestige': prestigeData,
      'meta': {
        'lastSaveTimestamp': lastSaveTimestamp,
        'simulationTick': simulationTick,
      },
      'simulation': base64Encode(simulationState),
    };

    final checksum = _calculateChecksum(data);

    return VersionedSaveData(
      version: currentSaveVersion,
      data: data,
      checksum: checksum,
    );
  }

  /// Deserialize from JSON
  factory VersionedSaveData.fromJson(Map<String, dynamic> json) {
    return VersionedSaveData(
      version: json['version'] as int,
      data: json['data'] as Map<String, dynamic>,
      checksum: json['checksum'] as String,
    );
  }

  /// Serialize to JSON
  Map<String, dynamic> toJson() => {
        'version': version,
        'data': data,
        'checksum': checksum,
      };

  /// Validate checksum
  bool validateChecksum() {
    return _calculateChecksum(data) == checksum;
  }

  static String _calculateChecksum(Map<String, dynamic> data) {
    final encoded = jsonEncode(data);
    // Simple hash for demonstration (use proper crypto in production)
    int hash = 0;
    for (final code in encoded.codeUnits) {
      hash = ((hash << 5) - hash + code) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).toUpperCase().padLeft(8, '0');
  }
}

/// Save migration system
class SaveMigrationSystem {
  /// Migrate save data from old version to current version
  static Map<String, dynamic> migrate({
    required int fromVersion,
    required Map<String, dynamic> data,
  }) {
    if (fromVersion == currentSaveVersion) {
      return data;
    }

    Map<String, dynamic> migrated = Map.from(data);

    // Migration path: v1 -> v2 -> ... -> current
    for (int v = fromVersion; v < currentSaveVersion; v++) {
      migrated = _migrateStep(fromVersion: v, data: migrated);
    }

    return migrated;
  }

  static Map<String, dynamic> _migrateStep({
    required int fromVersion,
    required Map<String, dynamic> data,
  }) {
    switch (fromVersion) {
      case 0:
        // Initial version had no prestige system
        return {
          ...data,
          'prestige': {
            'totalPrestiges': 0,
            'researchPoints': 0,
            'unlockedPerks': [],
            'blueprintSlots': 1,
            'permanentBonuses': {},
          },
        };
      // Add more migration steps here as versions increase
      default:
        throw UnsupportedError('No migration path from version $fromVersion');
    }
  }
}

/// Service for managing save/load operations
class SaveSystemService {
  /// Serialize complete game state
  String serializeGameState({
    required int playerCoins,
    required int researchPoints,
    required List<String> unlockedMachines,
    required Map<String, int> machineLevels,
    required String factoryBlueprint,
    required List<Map<String, dynamic>> completedOrders,
    required Map<String, dynamic> settings,
    required Map<String, dynamic> prestigeData,
    required int simulationTick,
    required Uint8List simulationState,
  }) {
    final saveData = VersionedSaveData.fromGameState(
      playerCoins: playerCoins,
      researchPoints: researchPoints,
      unlockedMachines: unlockedMachines,
      machineLevels: machineLevels,
      factoryBlueprint: factoryBlueprint,
      completedOrders: completedOrders,
      settings: settings,
      prestigeData: prestigeData,
      lastSaveTimestamp: DateTime.now().millisecondsSinceEpoch,
      simulationTick: simulationTick,
      simulationState: simulationState,
    );

    return jsonEncode(saveData.toJson());
  }

  /// Deserialize and validate save data
  SaveLoadResult deserializeGameState(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final saveData = VersionedSaveData.fromJson(json);

      // Validate checksum
      if (!saveData.validateChecksum()) {
        return SaveLoadResult(
          success: false,
          error: 'Save file corrupted (checksum mismatch)',
        );
      }

      // Migrate if needed
      Map<String, dynamic> data = saveData.data;
      if (saveData.version < currentSaveVersion) {
        data = SaveMigrationSystem.migrate(
          fromVersion: saveData.version,
          data: data,
        );
      }

      // Parse simulation state
      final simulationState = base64Decode(data['simulation'] as String);

      return SaveLoadResult(
        success: true,
        error: null,
        loadedData: LoadedGameData(
          playerCoins: (data['player']['coins'] as num).toInt(),
          researchPoints: (data['player']['researchPoints'] as num).toInt(),
          unlockedMachines: List<String>.from(data['player']['unlockedMachines']),
          machineLevels: Map<String, int>.from(
            (data['player']['machineLevels'] as Map).cast(),
          ),
          factoryBlueprint: data['factory']['blueprint'] as String,
          completedOrders: List<Map<String, dynamic>>.from(
            data['player']['completedOrders'],
          ),
          settings: Map<String, dynamic>.from(data['settings']),
          prestigeData: Map<String, dynamic>.from(data['prestige']),
          simulationTick: (data['meta']['simulationTick'] as num).toInt(),
          lastSaveTimestamp: (data['meta']['lastSaveTimestamp'] as num).toInt(),
          simulationState: Uint8List.fromList(simulationState),
        ),
      );
    } catch (e) {
      return SaveLoadResult(
        success: false,
        error: 'Failed to parse save file: $e',
      );
    }
  }
}

/// Result of a save/load operation
class SaveLoadResult {
  final bool success;
  final String? error;
  final LoadedGameData? loadedData;

  const SaveLoadResult({
    required this.success,
    this.error,
    this.loadedData,
  });
}

/// Loaded game data
class LoadedGameData {
  final int playerCoins;
  final int researchPoints;
  final List<String> unlockedMachines;
  final Map<String, int> machineLevels;
  final String factoryBlueprint;
  final List<Map<String, dynamic>> completedOrders;
  final Map<String, dynamic> settings;
  final Map<String, dynamic> prestigeData;
  final int simulationTick;
  final int lastSaveTimestamp;
  final Uint8List simulationState;

  const LoadedGameData({
    required this.playerCoins,
    required this.researchPoints,
    required this.unlockedMachines,
    required this.machineLevels,
    required this.factoryBlueprint,
    required this.completedOrders,
    required this.settings,
    required this.prestigeData,
    required this.simulationTick,
    required this.lastSaveTimestamp,
    required this.simulationState,
  });
}
