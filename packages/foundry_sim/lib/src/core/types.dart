/// Core types and constants for the simulation engine.
/// 
/// Uses integer-based arithmetic for deterministic behavior.

library;

/// Fixed point arithmetic using Q16.16 format.
/// 
/// 16 bits for integer part, 16 bits for fractional part.
/// Allows precise calculations without floating point indeterminism.
class FixedPoint {
  static const int _fractionalBits = 16;
  static const int _one = 1 << _fractionalBits; // 65536

  final int value;

  const FixedPoint._(this.value);

  /// Create from integer
  factory FixedPoint.fromInt(int i) => FixedPoint._(i * _one);

  /// Create from double (for initialization only, not in simulation logic)
  factory FixedPoint.fromDouble(double d) =>
      FixedPoint._((d * _one).round());

  /// Create from raw fixed point value
  factory FixedPoint.fromRaw(int raw) => FixedPoint._(raw);

  /// The constant 1.0
  static const one = FixedPoint._(_one);

  /// The constant 0.5
  static const half = FixedPoint._(_one >> 1);

  /// Zero value
  static const zero = FixedPoint._(0);

  FixedPoint operator +(FixedPoint other) =>
      FixedPoint._(value + other.value);

  FixedPoint operator -(FixedPoint other) =>
      FixedPoint._(value - other.value);

  FixedPoint operator *(FixedPoint other) =>
      FixedPoint._((value * other.value) >> _fractionalBits);

  FixedPoint operator /(FixedPoint other) =>
      FixedPoint._((value << _fractionalBits) ~/ other.value);

  FixedPoint operator ~/(FixedPoint other) =>
      FixedPoint._((value << _fractionalBits) ~/ other.value);

  bool operator <(FixedPoint other) => value < other.value;

  bool operator >(FixedPoint other) => value > other.value;

  bool operator <=(FixedPoint other) => value <= other.value;

  bool operator >=(FixedPoint other) => value >= other.value;

  bool operator ==(Object other) =>
      other is FixedPoint && value == other.value;

  @override
  int get hashCode => value.hashCode;

  /// Get integer part
  int toInt() => value >> _fractionalBits;

  /// Get raw value for serialization
  int toRaw() => value;

  @override
  String toString() {
    final integerPart = value >> _fractionalBits;
    final fractionalPart = (value & (_one - 1)) * 1000 >> _fractionalBits;
    return '$integerPart.${fractionalPart.toString().padLeft(3, '0')}';
  }
}

/// Direction enum for conveyor belts and item movement.
enum Direction {
  none(0, 0),
  up(0, -1),
  down(0, 1),
  left(-1, 0),
  right(1, 0);

  final int dx;
  final int dy;

  const Direction(this.dx, this.dy);

  /// Get opposite direction
  Direction get opposite {
    return switch (this) {
      Direction.none => Direction.none,
      Direction.up => Direction.down,
      Direction.down => Direction.up,
      Direction.left => Direction.right,
      Direction.right => Direction.left,
    };
  }
}

/// Unique identifier generator for entities.
/// Uses simple incrementing counter for determinism.
class IdGenerator {
  int _nextId = 1;

  int generate() => _nextId++;

  void reset() => _nextId = 1;

  /// Set next ID (for loading saved state)
  void setNextId(int id) => _nextId = id;

  int get nextId => _nextId;
}

/// Global ID generator instance.
final idGenerator = IdGenerator();

/// Item type definitions.
enum ItemType {
  rawMaterial(0),
  cutShape(1),
  paintedShape(2),
  combinedItem(3),
  finishedProduct(4);

  final int typeId;

  const ItemType(this.typeId);

  static ItemType fromTypeId(int id) => ItemType.values.firstWhere(
        (t) => t.typeId == id,
        orElse: () => throw ArgumentError('Unknown item type id: $id'),
      );
}

/// Color definitions for painted items.
enum ItemColor {
  none(0),
  red(1),
  green(2),
  blue(3),
  yellow(4),
  cyan(5),
  magenta(6),
  white(7);

  final int colorId;

  const ItemColor(this.colorId);

  static ItemColor fromColorId(int id) => ItemColor.values.firstWhere(
        (c) => c.colorId == id,
        orElse: () => throw ArgumentError('Unknown color id: $id'),
      );
}

/// Simulation constants.
class SimConstants {
  /// Ticks per second
  static const int ticksPerSecond = 20;

  /// Maximum items per tile
  static const int maxItemsPerTile = 4;

  /// Maximum conveyor capacity
  static const int maxConveyorCapacity = 8;

  /// Base extraction time in ticks
  static const int baseExtractionTime = 60; // 3 seconds at 20 TPS

  /// Base processing time in ticks
  static const int baseProcessingTime = 40; // 2 seconds at 20 TPS

  /// Base painting time in ticks
  static const int basePaintingTime = 30; // 1.5 seconds at 20 TPS

  /// Base merging time in ticks
  static const int baseMergingTime = 50; // 2.5 seconds at 20 TPS
}
