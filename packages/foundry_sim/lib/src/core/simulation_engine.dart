/// Main simulation engine that orchestrates all systems.

library;

import 'dart:convert';
import '../core/types.dart';
import '../core/grid.dart';
import '../items/item_pool.dart';
import '../machines/machine_processor.dart';
import '../economy/economy.dart';

/// Complete simulation state.
class SimulationState {
  final Grid grid;
  final ItemPool itemPool;
  final Economy economy;
  
  /// Current tick count
  int tickCount = 0;
  
  /// Next order ID
  int nextOrderId = 1;
  
  /// Next ID for items (for deterministic spawning)
  int nextItemId = 1;

  SimulationState(this.grid, this.itemPool, this.economy);

  /// Create a new simulation state with given grid size
  factory SimulationState.create(int width, int height) {
    idGenerator.reset();
    return SimulationState(
      Grid(width, height),
      ItemPool(),
      Economy(),
    );
  }

  /// Clone state for comparison
  SimulationState clone() {
    return SimulationState(
      Grid.deserialize(grid.serialize()),
      ItemPool.deserialize(itemPool.serialize()),
      Economy.deserialize(economy.serialize()),
    )..tickCount = tickCount
      ..nextOrderId = nextOrderId
      ..nextItemId = nextItemId;
  }
}

/// Single simulation tick result.
class SimulationTick {
  final int tickNumber;
  final SimulationEvents events;
  
  SimulationTick(this.tickNumber, this.events);
}

/// Main simulation engine.
class SimulationEngine {
  late SimulationState _state;
  late MachineProcessor _processor;
  
  /// Get current state
  SimulationState get state => _state;
  
  /// Check if simulation is running
  bool isRunning = false;

  /// Initialize with existing state
  void initialize(SimulationState state) {
    _state = state;
    _processor = MachineProcessor(_state.grid, _state.itemPool);
    isRunning = true;
  }

  /// Create and initialize new simulation
  void createNew(int width, int height) {
    _state = SimulationState.create(width, height);
    _processor = MachineProcessor(_state.grid, _state.itemPool);
    isRunning = true;
  }

  /// Advance simulation by one tick
  SimulationTick tick() {
    if (!isRunning) {
      throw StateError('Simulation not initialized');
    }

    _state.tickCount++;
    
    // Reset event counters
    final events = _processor.updateAll();
    
    // Update economy tracking
    _state.economy.totalProduced += events.itemsProduced;
    _state.economy.totalDelivered += events.itemsDelivered;
    
    // Process delivered items for orders
    // This is simplified - in full implementation would track what was delivered
    if (events.itemsDelivered > 0 && _state.economy.activeOrders.isNotEmpty) {
      _state.economy.cleanupCompletedOrders();
      if (_state.economy.activeOrders.isEmpty && _state.tickCount % 200 == 0) {
        // Generate new order periodically
        _state.economy.generateOrder(_state.nextOrderId++, _state.tickCount ~/ 200);
      }
    } else if (_state.tickCount % 200 == 0 && _state.economy.activeOrders.isEmpty) {
      // Generate initial order
      _state.economy.generateOrder(_state.nextOrderId++, 1);
    }

    return SimulationTick(_state.tickCount, events);
  }

  /// Run multiple ticks
  List<SimulationTick> runTicks(int count) {
    final ticks = <SimulationTick>[];
    for (var i = 0; i < count; i++) {
      ticks.add(tick());
    }
    return ticks;
  }

  /// Stop simulation
  void stop() {
    isRunning = false;
  }

  /// Reset simulation to initial state
  void reset() {
    _state.tickCount = 0;
    _state.nextOrderId = 1;
    _state.nextItemId = 1;
    _state.itemPool.reset();
    _state.economy.activeOrders.clear();
    _state.economy.currency = 100;
    _state.economy.totalProduced = 0;
    _state.economy.totalDelivered = 0;
    _state.economy.completedOrdersCount = 0;
    _state.economy.sessionRevenue = 0;
    
    // Clear all machine progress
    for (final tile in _state.grid.tiles) {
      tile.progress = 0;
      tile.isActive = false;
    }
  }

  /// Get current statistics
  Map<String, dynamic> getStatistics() {
    return {
      'tick': _state.tickCount,
      'items': _state.itemPool.itemCount,
      'currency': _state.economy.currency,
      'produced': _state.economy.totalProduced,
      'delivered': _state.economy.totalDelivered,
      'orders': _state.economy.activeOrders.length,
      'completedOrders': _state.economy.completedOrdersCount,
    };
  }
}

/// Serializes and deserializes simulation state.
class SimulationSerializer {
  /// Serialize entire simulation state to bytes
  static List<int> serialize(SimulationState state) {
    final buffer = <int>[];
    
    // Magic header "LOOP"
    buffer.addAll('LOOP'.codeUnits);
    
    // Version (1 byte)
    buffer.add(1);
    
    // Tick count (4 bytes)
    buffer.addAll(_intToBytes(state.tickCount));
    buffer.addAll(_intToBytes(state.nextOrderId));
    buffer.addAll(_intToBytes(state.nextItemId));
    
    // Grid
    final gridBytes = state.grid.serialize();
    buffer.addAll(_intToBytes(gridBytes.length));
    buffer.addAll(gridBytes);
    
    // Item pool
    final itemBytes = state.itemPool.serialize();
    buffer.addAll(_intToBytes(itemBytes.length));
    buffer.addAll(itemBytes);
    
    // Economy
    final economyBytes = state.economy.serialize();
    buffer.addAll(_intToBytes(economyBytes.length));
    buffer.addAll(economyBytes);
    
    return buffer;
  }

  /// Deserialize simulation state from bytes
  static SimulationState deserialize(List<int> bytes) {
    if (bytes.length < 8) {
      throw FormatException('Invalid save data: too short');
    }
    
    // Verify magic header
    final header = String.fromCharCodes(bytes.sublist(0, 4));
    if (header != 'LOOP') {
      throw FormatException('Invalid save data: bad header');
    }
    
    // Check version
    final version = bytes[4];
    if (version != 1) {
      throw FormatException('Unsupported save version: $version');
    }
    
    var offset = 5;
    
    final tickCount = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final nextOrderId = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final nextItemId = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    
    // Grid
    final gridLength = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final grid = Grid.deserialize(bytes.sublist(offset, offset + gridLength));
    offset += gridLength;
    
    // Item pool
    final itemLength = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final itemPool = ItemPool.deserialize(bytes.sublist(offset, offset + itemLength));
    offset += itemLength;
    
    // Economy
    final economyLength = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    final economy = Economy.deserialize(bytes.sublist(offset, offset + economyLength));
    
    final state = SimulationState(grid, itemPool, economy);
    state.tickCount = tickCount;
    state.nextOrderId = nextOrderId;
    state.nextItemId = nextItemId;
    
    return state;
  }

  /// Serialize to base64 string
  static String toBase64(SimulationState state) {
    final bytes = serialize(state);
    return base64Url.encode(bytes);
  }

  /// Deserialize from base64 string
  static SimulationState fromBase64(String encoded) {
    final bytes = base64Url.decode(encoded);
    return deserialize(bytes);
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
}

/// Computes hash of simulation state for verification.
class StateHasher {
  /// Compute deterministic hash of state
  static int hash(SimulationState state) {
    int h = 17;
    
    // Hash tick count
    h = _combine(h, state.tickCount.hashCode);
    h = _combine(h, state.nextOrderId.hashCode);
    h = _combine(h, state.nextItemId.hashCode);
    
    // Hash grid
    for (final tile in state.grid.tiles) {
      h = _combine(h, tile.machineType.typeId);
      h = _combine(h, tile.direction.index);
      h = _combine(h, tile.config);
      h = _combine(h, tile.progress);
      h = _combine(h, tile.isActive ? 1 : 0);
    }
    
    // Hash item pool (only active items)
    h = _combine(h, state.itemPool.itemCount);
    for (final id in state.itemPool.activeItems) {
      h = _combine(h, state.itemPool.typeIds[id]);
      h = _combine(h, state.itemPool.colorIds[id]);
      h = _combine(h, state.itemPool.xPositions[id]);
      h = _combine(h, state.itemPool.yPositions[id]);
      h = _combine(h, state.itemPool.processingState[id]);
      h = _combine(h, state.itemPool.processingTimer[id]);
    }
    
    // Hash economy
    h = _combine(h, state.economy.currency);
    h = _combine(h, state.economy.totalProduced);
    h = _combine(h, state.economy.totalDelivered);
    h = _combine(h, state.economy.completedOrdersCount);
    
    for (final order in state.economy.activeOrders) {
      h = _combine(h, order.id);
      h = _combine(h, order.itemType.typeId);
      h = _combine(h, order.requiredColor?.colorId ?? 0);
      h = _combine(h, order.quantity);
      h = _combine(h, order.reward);
      h = _combine(h, order.completedQuantity);
    }
    
    return h;
  }

  /// Hash serialized bytes directly
  static int hashBytes(List<int> bytes) {
    int h = 17;
    for (final b in bytes) {
      h = _combine(h, b);
    }
    return h;
  }

  static int _combine(int h, int value) {
    h = 31 * h + value;
    // Keep it positive and bounded
    return h & 0x7FFFFFFF;
  }

  /// Verify two states are identical
  static bool verifyEqual(SimulationState a, SimulationState b) {
    return hash(a) == hash(b);
  }
}
