/// Blueprint system for saving and sharing factory layouts.

library;

import 'dart:convert';
import '../core/types.dart';
import '../core/grid.dart';

/// Represents a portable factory blueprint.
class Blueprint {
  /// Blueprint name
  final String name;

  /// Grid dimensions
  final int width;
  final int height;

  /// Machine placements: (x, y, type, direction, config)
  final List<BlueprintMachine> machines;

  /// Description
  final String description;

  /// Creation tick (for versioning)
  final int version;

  Blueprint({
    required this.name,
    required this.width,
    required this.height,
    this.machines = const [],
    this.description = '',
    this.version = 1,
  });

  /// Create blueprint from grid
  factory Blueprint.fromGrid(String name, Grid grid, {String description = ''}) {
    final machines = <BlueprintMachine>[];

    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final tile = grid.getTile(x, y);
        if (tile.machineType != MachineType.empty) {
          machines.add(BlueprintMachine(
            x: x,
            y: y,
            type: tile.machineType,
            direction: tile.direction,
            config: tile.config,
          ));
        }
      }
    }

    return Blueprint(
      name: name,
      width: grid.width,
      height: grid.height,
      machines: machines,
      description: description,
    );
  }

  /// Apply blueprint to grid
  void applyToGrid(Grid grid) {
    // Clear grid first
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        grid.clearTile(x, y);
      }
    }

    // Place machines
    for (final machine in machines) {
      if (machine.x < grid.width && machine.y < grid.height) {
        grid.placeMachine(
          machine.x,
          machine.y,
          machine.type,
          direction: machine.direction,
          config: machine.config,
        );
      }
    }
  }

  /// Serialize to JSON string
  String toJson() {
    return jsonEncode({
      'name': name,
      'w': width,
      'h': height,
      'v': version,
      'd': description,
      'm': machines.map((m) => m.toJson()).toList(),
    });
  }

  /// Deserialize from JSON string
  static Blueprint fromJson(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;

    final machines = (data['m'] as List<dynamic>)
        .map((m) => BlueprintMachine.fromJson(m as Map<String, dynamic>))
        .toList();

    return Blueprint(
      name: data['name'] as String,
      width: data['w'] as int,
      height: data['h'] as int,
      version: data['v'] as int? ?? 1,
      description: data['d'] as String? ?? '',
      machines: machines,
    );
  }

  /// Encode to compact base64url string
  String encode() {
    final bytes = _serialize();
    return base64Url.encode(bytes);
  }

  /// Decode from base64url string
  static Blueprint decode(String encoded) {
    final bytes = base64Url.decode(encoded);
    return _deserialize(bytes);
  }

  List<int> _serialize() {
    final buffer = <int>[];

    // Header "BLUP"
    buffer.addAll('BLUP'.codeUnits);

    // Version
    buffer.add(version & 0xFF);

    // Name length + name
    final nameBytes = utf8.encode(name);
    buffer.add(nameBytes.length & 0xFF);
    buffer.addAll(nameBytes);

    // Dimensions
    buffer.add(width & 0xFF);
    buffer.add(height & 0xFF);

    // Description length + description
    final descBytes = utf8.encode(description);
    buffer.add((descBytes.length >> 8) & 0xFF);
    buffer.add(descBytes.length & 0xFF);
    buffer.addAll(descBytes);

    // Machine count
    buffer.add(machines.length & 0xFF);
    buffer.add((machines.length >> 8) & 0xFF);

    // Each machine: x(1) + y(1) + type(1) + dir(1) + config(2) = 6 bytes
    for (final m in machines) {
      buffer.add(m.x & 0xFF);
      buffer.add(m.y & 0xFF);
      buffer.add(m.type.typeId & 0xFF);
      buffer.add(m.direction.index & 0xFF);
      buffer.add(m.config & 0xFF);
      buffer.add((m.config >> 8) & 0xFF);
    }

    return buffer;
  }

  static Blueprint _deserialize(List<int> bytes) {
    if (bytes.length < 4) {
      throw FormatException('Invalid blueprint data');
    }

    // Verify header
    final header = String.fromCharCodes(bytes.sublist(0, 4));
    if (header != 'BLUP') {
      throw FormatException('Invalid blueprint header');
    }

    var offset = 4;

    final version = bytes[offset++];

    // Name
    final nameLength = bytes[offset++];
    final name = utf8.decode(bytes.sublist(offset, offset + nameLength));
    offset += nameLength;

    // Dimensions
    final width = bytes[offset++];
    final height = bytes[offset++];

    // Description
    final descLength = (bytes[offset] << 8) | bytes[offset + 1];
    offset += 2;
    final description = utf8.decode(bytes.sublist(offset, offset + descLength));
    offset += descLength;

    // Machines
    final machineCount = bytes[offset] | (bytes[offset + 1] << 8);
    offset += 2;

    final machines = <BlueprintMachine>[];
    for (var i = 0; i < machineCount; i++) {
      if (offset + 6 > bytes.length) break;

      final x = bytes[offset++];
      final y = bytes[offset++];
      final typeId = bytes[offset++];
      final dirIndex = bytes[offset++];
      final config = bytes[offset] | (bytes[offset + 1] << 8);
      offset += 2;

      machines.add(BlueprintMachine(
        x: x,
        y: y,
        type: MachineType.fromTypeId(typeId),
        direction: Direction.values[dirIndex],
        config: config,
      ));
    }

    return Blueprint(
      name: name,
      width: width,
      height: height,
      version: version,
      description: description,
      machines: machines,
    );
  }

  @override
  String toString() {
    return 'Blueprint($name: ${width}x${height}, ${machines.length} machines)';
  }
}

/// A single machine placement in a blueprint.
class BlueprintMachine {
  final int x;
  final int y;
  final MachineType type;
  final Direction direction;
  final int config;

  BlueprintMachine({
    required this.x,
    required this.y,
    required this.type,
    this.direction = Direction.none,
    this.config = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      't': type.typeId,
      'd': direction.index,
      'c': config,
    };
  }

  static BlueprintMachine fromJson(Map<String, dynamic> json) {
    return BlueprintMachine(
      x: json['x'] as int,
      y: json['y'] as int,
      type: MachineType.fromTypeId(json['t'] as int),
      direction: Direction.values[json['d'] as int],
      config: json['c'] as int? ?? 0,
    );
  }

  @override
  String toString() {
    return '${type.name}@($x,$y)';
  }
}

/// Blueprint library for storing multiple blueprints.
class BlueprintLibrary {
  final Map<String, Blueprint> blueprints = {};

  void add(Blueprint blueprint) {
    blueprints[blueprint.name] = blueprint;
  }

  Blueprint? get(String name) => blueprints[name];

  void remove(String name) {
    blueprints.remove(name);
  }

  List<String> get names => blueprints.keys.toList();

  /// Export all blueprints to JSON
  String exportAll() {
    return jsonEncode({
      'blueprints': blueprints.values.map((b) => b.encode()).toList(),
    });
  }

  /// Import blueprints from JSON
  static BlueprintLibrary importAll(String json) {
    final library = BlueprintLibrary();
    final data = jsonDecode(json) as Map<String, dynamic>;

    for (final encoded in data['blueprints'] as List<dynamic>) {
      try {
        final blueprint = Blueprint.decode(encoded as String);
        library.add(blueprint);
      } catch (e) {
        // Skip invalid blueprints
      }
    }

    return library;
  }
}
