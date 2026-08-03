/// Grid representation for factory layout.
/// 
/// Uses flat arrays for memory efficiency.

library;

import 'types.dart';

/// Machine type definitions.
enum MachineType {
  empty(0),
  extractor(1),
  conveyor(2),
  cutter(3),
  painter(4),
  merger(5),
  delivery(6);

  final int typeId;

  const MachineType(this.typeId);

  static MachineType fromTypeId(int id) => MachineType.values.firstWhere(
        (t) => t.typeId == id,
        orElse: () => throw ArgumentError('Unknown machine type id: $id'),
      );
}

/// Represents a single tile on the grid.
/// Stored as packed integers for efficiency.
class Tile {
  /// Machine type at this position
  MachineType machineType;

  /// Direction the machine is facing
  Direction direction;

  /// Configuration value (e.g., conveyor speed level, color to paint)
  int config;

  /// Current processing progress (in ticks)
  int progress;

  /// Whether machine is currently active
  bool isActive;

  Tile({
    this.machineType = MachineType.empty,
    this.direction = Direction.none,
    this.config = 0,
    this.progress = 0,
    this.isActive = false,
  });

  /// Copy constructor
  Tile copy() => Tile(
        machineType: machineType,
        direction: direction,
        config: config,
        progress: progress,
        isActive: isActive,
      );

  @override
  String toString() {
    return 'Tile(${machineType.name}, dir: ${direction.name}, cfg: $config, prog: $progress)';
  }
}

/// The factory grid containing all machines and their states.
class Grid {
  final int width;
  final int height;
  final List<Tile> tiles;

  Grid(this.width, this.height)
      : tiles = List.generate(width * height, (_) => Tile());

  /// Get tile at position
  Tile getTile(int x, int y) {
    if (x < 0 || x >= width || y < 0 || y >= height) {
      throw RangeError('Position ($x, $y) out of bounds');
    }
    return tiles[y * width + x];
  }

  /// Try to get tile at position (returns null if out of bounds)
  Tile? tryGetTile(int x, int y) {
    if (x < 0 || x >= width || y < 0 || y >= height) {
      return null;
    }
    return tiles[y * width + x];
  }

  /// Set tile at position
  void setTile(int x, int y, Tile tile) {
    if (x < 0 || x >= width || y < 0 || y >= height) {
      throw RangeError('Position ($x, $y) out of bounds');
    }
    tiles[y * width + x] = tile;
  }

  /// Place a machine at position
  void placeMachine(int x, int y, MachineType type,
      {Direction direction = Direction.none, int config = 0}) {
    final tile = Tile(
      machineType: type,
      direction: direction,
      config: config,
    );
    setTile(x, y, tile);
  }

  /// Clear tile at position
  void clearTile(int x, int y) {
    setTile(x, y, Tile());
  }

  /// Check if position is valid
  bool isValidPosition(int x, int y) =>
      x >= 0 && x < width && y >= 0 && y < height;

  /// Get all positions with a specific machine type
  List<(int, int)> findMachines(MachineType type) {
    final positions = <(int, int)>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (getTile(x, y).machineType == type) {
          positions.add((x, y));
        }
      }
    }
    return positions;
  }

  /// Serialize grid to bytes
  List<int> serialize() {
    final buffer = <int>[];
    
    // Width and height (4 bytes each, little endian)
    buffer.addAll(_intToBytes(width));
    buffer.addAll(_intToBytes(height));
    
    // Each tile: machineType(1) + direction(1) + config(2) + progress(2) + isActive(1) = 7 bytes
    for (final tile in tiles) {
      buffer.add(tile.machineType.typeId);
      buffer.add(tile.direction.index);
      buffer.addAll(_shortToBytes(tile.config));
      buffer.addAll(_shortToBytes(tile.progress));
      buffer.add(tile.isActive ? 1 : 0);
    }
    
    return buffer;
  }

  /// Deserialize grid from bytes
  static Grid deserialize(List<int> bytes) {
    if (bytes.length < 8) {
      throw FormatException('Invalid grid data: too short');
    }
    
    var offset = 0;
    final width = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final height = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    
    final expectedLength = 8 + (width * height * 7);
    if (bytes.length != expectedLength) {
      throw FormatException(
          'Invalid grid data: expected $expectedLength bytes, got ${bytes.length}');
    }
    
    final grid = Grid(width, height);
    
    for (var i = 0; i < grid.tiles.length; i++) {
      final machineTypeId = bytes[offset++];
      final directionIndex = bytes[offset++];
      final config = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final progress = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final isActive = bytes[offset++] != 0;
      
      grid.tiles[i] = Tile(
        machineType: MachineType.fromTypeId(machineTypeId),
        direction: Direction.values[directionIndex],
        config: config,
        progress: progress,
        isActive: isActive,
      );
    }
    
    return grid;
  }

  static List<int> _intToBytes(int value) {
    return [
      value & 0xFF,
      (value >> 8) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 24) & 0xFF,
    ];
  }

  static int _bytesToInt(List<int> bytes) {
    return bytes[0] |
        (bytes[1] << 8) |
        (bytes[2] << 16) |
        (bytes[3] << 24);
  }

  static List<int> _shortToBytes(int value) {
    return [
      value & 0xFF,
      (value >> 8) & 0xFF,
    ];
  }

  static int _bytesToShort(List<int> bytes) {
    return bytes[0] | (bytes[1] << 8);
  }

  @override
  String toString() {
    final sb = StringBuffer();
    sb.writeln('Grid(${width}x${height}):');
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final tile = getTile(x, y);
        sb.write('${tile.machineType.name[0].toUpperCase()} ');
      }
      sb.writeln();
    }
    return sb.toString();
  }
}
