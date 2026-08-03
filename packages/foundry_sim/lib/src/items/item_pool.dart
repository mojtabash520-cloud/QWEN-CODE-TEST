/// Item representation using data-oriented design.
/// 
/// Items are stored in compact arrays rather than as individual objects
/// to reduce memory allocation and improve cache locality.

library;

import 'dart:typed_data';
import '../core/types.dart';

/// Compact item storage using parallel arrays.
/// 
/// Each item is represented by its index in these arrays.
/// This avoids creating thousands of small objects.
class ItemPool {
  /// Maximum number of items that can be tracked
  static const int maxItems = 16384;

  /// Item type IDs (maps to ItemType)
  final Uint8List typeIds = Uint8List(maxItems);

  /// Item color IDs (maps to ItemColor)
  final Uint8List colorIds = Uint8List(maxItems);

  /// X positions (fixed point Q16.16 for sub-tile positioning)
  final Int32List xPositions = Int32List(maxItems);

  /// Y positions (fixed point Q16.16)
  final Int32List yPositions = Int32List(maxItems);

  /// Target X positions for movement
  final Int32List targetX = Int32List(maxItems);

  /// Target Y positions for movement
  final Int32List targetY = Int32List(maxItems);

  /// Movement progress (0-65536 representing 0.0 to 1.0)
  final Int32List moveProgress = Int32List(maxItems);

  /// Source tile X (where item came from)
  final Int16List sourceX = Int16List(maxItems);

  /// Source tile Y
  final Int16List sourceY = Int16List(maxItems);

  /// Destination tile X (where item is going)
  final Int16List destX = Int16List(maxItems);

  /// Destination tile Y
  final Int16List destY = Int16List(maxItems);

  /// Processing state (0=none, 1=waiting, 2=processing, 3=complete)
  final Uint8List processingState = Uint8List(maxItems);

  /// Processing timer (ticks remaining)
  final Int16List processingTimer = Int16List(maxItems);

  /// Active flags (1=active, 0=free slot)
  final Uint8List activeFlags = Uint8List(maxItems);

  /// Next free index for allocation
  int _nextFree = 0;

  /// Count of active items
  int itemCount = 0;

  /// Fixed point one (Q16.16)
  static const int _fpOne = 65536;

  /// Initialize pool with default values
  ItemPool() {
    reset();
  }

  /// Reset pool to empty state
  void reset() {
    activeFlags.fillRange(0, maxItems, 0);
    itemCount = 0;
    _nextFree = 0;
  }

  /// Allocate a new item at grid position
  int spawnItem(int gridX, int gridY, ItemType type,
      {ItemColor color = ItemColor.none}) {
    if (_nextFree >= maxItems) {
      throw StateError('Item pool exhausted');
    }

    final id = _nextFree;
    
    // Find next free slot
    while (_nextFree < maxItems && activeFlags[_nextFree] != 0) {
      _nextFree++;
    }

    typeIds[id] = type.typeId;
    colorIds[id] = color.colorId;
    xPositions[id] = gridX * _fpOne + (_fpOne >> 1); // Center of tile
    yPositions[id] = gridY * _fpOne + (_fpOne >> 1);
    targetX[id] = gridX * _fpOne;
    targetY[id] = gridY * _fpOne;
    moveProgress[id] = _fpOne; // Already at destination
    sourceX[id] = gridX;
    sourceY[id] = gridY;
    destX[id] = gridX;
    destY[id] = gridY;
    processingState[id] = 0;
    processingTimer[id] = 0;
    activeFlags[id] = 1;
    
    itemCount++;
    
    return id;
  }

  /// Remove an item from the pool
  void removeItem(int id) {
    if (id < 0 || id >= maxItems || activeFlags[id] == 0) {
      return;
    }
    
    activeFlags[id] = 0;
    itemCount--;
    
    // Update nextFree if this slot is now free
    if (id < _nextFree) {
      _nextFree = id;
    }
  }

  /// Check if item is active
  bool isActive(int id) => id >= 0 && id < maxItems && activeFlags[id] != 0;

  /// Get item type
  ItemType getType(int id) => ItemType.fromTypeId(typeIds[id]);

  /// Set item type
  void setType(int id, ItemType type) {
    typeIds[id] = type.typeId;
  }

  /// Get item color
  ItemColor getColor(int id) => ItemColor.fromColorId(colorIds[id]);

  /// Set item color
  void setColor(int id, ItemColor color) {
    colorIds[id] = color.colorId;
  }

  /// Get grid X position (integer tile coordinate)
  int getGridX(int id) => xPositions[id] ~/ _fpOne;

  /// Get grid Y position
  int getGridY(int id) => yPositions[id] ~/ _fpOne;

  /// Set target position for movement
  void setTarget(int id, int gridX, int gridY) {
    targetX[id] = gridX * _fpOne;
    targetY[id] = gridY * _fpOne;
    destX[id] = gridX;
    destY[id] = gridY;
    moveProgress[id] = 0;
  }

  /// Update movement progress (returns true if reached target)
  bool updateMovement(int id, int speed) {
    if (moveProgress[id] >= _fpOne) {
      // Already at target
      xPositions[id] = targetX[id];
      yPositions[id] = targetY[id];
      return true;
    }

    moveProgress[id] += speed;
    if (moveProgress[id] >= _fpOne) {
      moveProgress[id] = _fpOne;
      xPositions[id] = targetX[id];
      yPositions[id] = targetY[id];
      return true;
    }

    // Interpolate position
    final progress = moveProgress[id];
    final srcX = sourceX[id] * _fpOne;
    final srcY = sourceY[id] * _fpOne;
    
    xPositions[id] = srcX + ((targetX[id] - srcX) * progress >> 16);
    yPositions[id] = srcY + ((targetY[id] - srcY) * progress >> 16);
    
    return false;
  }

  /// Check if item has reached its target
  bool isAtTarget(int id) => moveProgress[id] >= _fpOne;

  /// Start processing on item
  void startProcessing(int id, int ticks) {
    processingState[id] = 2; // Processing
    processingTimer[id] = ticks;
  }

  /// Update processing timer
  bool updateProcessing(int id) {
    if (processingState[id] != 2) return false;
    
    processingTimer[id]--;
    if (processingTimer[id] <= 0) {
      processingState[id] = 3; // Complete
      return true;
    }
    return false;
  }

  /// Get all active item IDs
  Iterable<int> get activeItems sync* {
    for (var i = 0; i < maxItems; i++) {
      if (activeFlags[i] != 0) {
        yield i;
      }
    }
  }

  /// Get items at a specific grid position
  List<int> getItemsAtPosition(int gridX, int gridY) {
    final result = <int>[];
    for (final id in activeItems) {
      if (getGridX(id) == gridX && getGridY(id) == gridY && isAtTarget(id)) {
        result.add(id);
      }
    }
    return result;
  }

  /// Serialize pool to bytes
  List<int> serialize() {
    final buffer = <int>[];
    
    // Item count
    buffer.addAll(_intToBytes(itemCount));
    buffer.addAll(_intToBytes(_nextFree));
    
    // Serialize only active items
    for (final id in activeItems) {
      buffer.addAll(_intToBytes(typeIds[id]));
      buffer.addAll(_intToBytes(colorIds[id]));
      buffer.addAll(_intToBytes(xPositions[id]));
      buffer.addAll(_intToBytes(yPositions[id]));
      buffer.addAll(_intToBytes(targetX[id]));
      buffer.addAll(_intToBytes(targetY[id]));
      buffer.addAll(_intToBytes(moveProgress[id]));
      buffer.addAll(_shortToBytes(sourceX[id]));
      buffer.addAll(_shortToBytes(sourceY[id]));
      buffer.addAll(_shortToBytes(destX[id]));
      buffer.addAll(_shortToBytes(destY[id]));
      buffer.add(processingState[id]);
      buffer.addAll(_shortToBytes(processingTimer[id]));
    }
    
    return buffer;
  }

  /// Deserialize pool from bytes
  static ItemPool deserialize(List<int> bytes) {
    final pool = ItemPool();
    
    if (bytes.length < 8) {
      return pool;
    }
    
    var offset = 0;
    pool.itemCount = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    pool._nextFree = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    
    // Each item: 2 + 24 + 8 + 2 = 36 bytes (typeId and colorId now 4 bytes each)
    for (var i = 0; i < pool.itemCount; i++) {
      if (offset + 36 > bytes.length) break;
      
      final typeId = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final colorId = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final xPos = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final yPos = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final tX = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final tY = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final mProg = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final sX = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final sY = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final dX = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final dY = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final pState = bytes[offset++];
      final pTimer = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      
      // Find a free slot
      int slot = -1;
      for (var j = 0; j < maxItems; j++) {
        if (pool.activeFlags[j] == 0) {
          slot = j;
          break;
        }
      }
      
      if (slot == -1) continue;
      
      pool.typeIds[slot] = typeId;
      pool.colorIds[slot] = colorId;
      pool.xPositions[slot] = xPos;
      pool.yPositions[slot] = yPos;
      pool.targetX[slot] = tX;
      pool.targetY[slot] = tY;
      pool.moveProgress[slot] = mProg;
      pool.sourceX[slot] = sX;
      pool.sourceY[slot] = sY;
      pool.destX[slot] = dX;
      pool.destY[slot] = dY;
      pool.processingState[slot] = pState;
      pool.processingTimer[slot] = pTimer;
      pool.activeFlags[slot] = 1;
    }
    
    return pool;
  }

  static List<int> _intToBytes(int value) {
    return [
      value & 0xFF,
      (value >> 8) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 24) & 0xFF,
    ];
  }

  static List<int> _shortToBytes(int value) {
    return [
      value & 0xFF,
      (value >> 8) & 0xFF,
    ];
  }

  static int _bytesToInt(List<int> bytes) {
    return bytes[0] |
        (bytes[1] << 8) |
        (bytes[2] << 16) |
        (bytes[3] << 24);
  }

  static int _bytesToShort(List<int> bytes) {
    return bytes[0] | (bytes[1] << 8);
  }
}
