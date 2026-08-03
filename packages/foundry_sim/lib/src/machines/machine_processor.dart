/// Machine implementations for the factory simulation.
/// 
/// Each machine type has specific behavior for processing items.

library;

import 'dart:typed_data';
import '../core/types.dart';
import '../core/grid.dart';
import '../items/item_pool.dart';

/// Machine speed configurations.
class MachineSpeed {
  /// Conveyor speeds in fixed point (Q16.16) - tiles per tick
  static const int conveyorSlow = 3276; // 0.05 tiles/tick (20 ticks = 1 tile)
  static const int conveyorNormal = 6553; // 0.1 tiles/tick (10 ticks = 1 tile)
  static const int conveyorFast = 13106; // 0.2 tiles/tick (5 ticks = 1 tile)

  /// Extractor production intervals in ticks
  static const int extractorSlow = 120; // 6 seconds
  static const int extractorNormal = 60; // 3 seconds
  static const int extractorFast = 30; // 1.5 seconds
}

/// Processes items at a position.
/// Returns list of events generated.
class MachineProcessor {
  final Grid grid;
  final ItemPool itemPool;

  MachineProcessor(this.grid, this.itemPool);

  /// Update all machines on the grid
  SimulationEvents updateAll() {
    final events = SimulationEvents();

    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final tile = grid.getTile(x, y);
        
        switch (tile.machineType) {
          case MachineType.extractor:
            _updateExtractor(x, y, tile, events);
            break;
          case MachineType.conveyor:
            _updateConveyor(x, y, tile);
            break;
          case MachineType.cutter:
            _updateCutter(x, y, tile, events);
            break;
          case MachineType.painter:
            _updatePainter(x, y, tile, events);
            break;
          case MachineType.merger:
            _updateMerger(x, y, tile, events);
            break;
          case MachineType.delivery:
            _updateDelivery(x, y, tile, events);
            break;
          case MachineType.empty:
            break;
        }
      }
    }

    return events;
  }

  void _updateExtractor(int x, int y, Tile tile, SimulationEvents events) {
    // Check if output space is available
    final outputX = x + tile.direction.dx;
    final outputY = y + tile.direction.dy;
    
    if (!grid.isValidPosition(outputX, outputY)) {
      return;
    }

    final outputTile = grid.getTile(outputX, outputY);
    
    // Can only output to empty tiles or conveyors
    if (outputTile.machineType != MachineType.empty &&
        outputTile.machineType != MachineType.conveyor) {
      return;
    }

    // Check capacity at output
    final itemsAtOutput = itemPool.getItemsAtPosition(outputX, outputY);
    if (itemsAtOutput.length >= SimConstants.maxItemsPerTile) {
      return;
    }

    // Update extraction progress
    tile.progress++;
    
    final speedConfig = tile.config > 0 ? tile.config : 1;
    final productionInterval = SimConstants.baseExtractionTime ~/ speedConfig;

    if (tile.progress >= productionInterval) {
      tile.progress = 0;
      
      // Spawn raw material
      itemPool.spawnItem(outputX, outputY, ItemType.rawMaterial);
      events.itemsProduced++;
      tile.isActive = true;
    } else {
      tile.isActive = false;
    }
  }

  void _updateConveyor(int x, int y, Tile tile) {
    final items = itemPool.getItemsAtPosition(x, y);
    
    if (items.isEmpty) return;

    // Get conveyor speed from config
    final speed = switch (tile.config) {
      1 => MachineSpeed.conveyorSlow,
      2 => MachineSpeed.conveyorFast,
      _ => MachineSpeed.conveyorNormal,
    };

    // Determine target position based on direction
    int targetX, targetY;
    
    if (tile.direction != Direction.none) {
      targetX = x + tile.direction.dx;
      targetY = y + tile.direction.dy;
    } else {
      // Auto-direction: check for non-empty neighbors
      targetX = x;
      targetY = y;
      
      // Priority: right, down, left, up
      final directions = [Direction.right, Direction.down, Direction.left, Direction.up];
      for (final dir in directions) {
        final nx = x + dir.dx;
        final ny = y + dir.dy;
        if (grid.isValidPosition(nx, ny)) {
          final neighbor = grid.getTile(nx, ny);
          if (neighbor.machineType != MachineType.empty) {
            targetX = nx;
            targetY = ny;
            break;
          }
        }
      }
    }

    // Move each item
    for (final itemId in items) {
      // Check if item has reached its current target
      if (itemPool.isAtTarget(itemId)) {
        // Item is stationary - check if we should move it to next tile
        if (targetX != x || targetY != y) {
          // Check if target has space
          final itemsAtTarget = itemPool.getItemsAtPosition(targetX, targetY);
          if (itemsAtTarget.length < SimConstants.maxItemsPerTile) {
            final targetTile = grid.tryGetTile(targetX, targetY);
            if (targetTile == null || 
                targetTile.machineType == MachineType.empty ||
                targetTile.machineType == MachineType.conveyor ||
                targetTile.machineType == MachineType.delivery) {
              itemPool.setTarget(itemId, targetX, targetY);
              itemPool.updateMovement(itemId, speed);
            }
          }
        }
      } else {
        // Item is still moving
        itemPool.updateMovement(itemId, speed);
      }
    }
  }

  void _updateCutter(int x, int y, Tile tile, SimulationEvents events) {
    final items = itemPool.getItemsAtPosition(x, y);
    
    if (items.isEmpty) return;

    // Find first raw material to process
    for (final itemId in items) {
      final itemType = itemPool.getType(itemId);
      
      if (itemType == ItemType.rawMaterial) {
        if (itemPool.processingState[itemId] == 0) {
          // Start processing
          itemPool.startProcessing(itemId, SimConstants.baseProcessingTime);
          tile.isActive = true;
        } else if (itemPool.processingState[itemId] == 2) {
          // Continue processing
          if (itemPool.updateProcessing(itemId)) {
            // Processing complete - transform to cut shape
            itemPool.setType(itemId, ItemType.cutShape);
            itemPool.processingState[itemId] = 0;
            events.itemsProcessed++;
          }
          tile.isActive = true;
        }
        break; // Process one item per tick
      }
    }
  }

  void _updatePainter(int x, int y, Tile tile, SimulationEvents events) {
    final items = itemPool.getItemsAtPosition(x, y);
    
    if (items.isEmpty) return;

    // Get paint color from config
    final paintColor = ItemColor.values.elementAt(
        (tile.config % ItemColor.values.length).clamp(1, ItemColor.values.length - 1));

    for (final itemId in items) {
      final itemType = itemPool.getType(itemId);
      
      // Only paint cut shapes
      if (itemType == ItemType.cutShape) {
        if (itemPool.processingState[itemId] == 0) {
          itemPool.startProcessing(itemId, SimConstants.basePaintingTime);
          tile.isActive = true;
        } else if (itemPool.processingState[itemId] == 2) {
          if (itemPool.updateProcessing(itemId)) {
            itemPool.setType(itemId, ItemType.paintedShape);
            itemPool.setColor(itemId, paintColor);
            itemPool.processingState[itemId] = 0;
            events.itemsProcessed++;
          }
          tile.isActive = true;
        }
        break;
      }
    }
  }

  void _updateMerger(int x, int y, Tile tile, SimulationEvents events) {
    final items = itemPool.getItemsAtPosition(x, y);
    
    if (items.length < 2) return;

    // Find two painted shapes to merge
    final paintedItems = <int>[];
    for (final itemId in items) {
      if (itemPool.getType(itemId) == ItemType.paintedShape &&
          itemPool.processingState[itemId] == 0) {
        paintedItems.add(itemId);
        if (paintedItems.length >= 2) break;
      }
    }

    if (paintedItems.length >= 2) {
      // Start merging
      final item1 = paintedItems[0];
      final item2 = paintedItems[1];
      
      if (itemPool.processingState[item1] == 0 &&
          itemPool.processingState[item2] == 0) {
        itemPool.startProcessing(item1, SimConstants.baseMergingTime);
        itemPool.startProcessing(item2, SimConstants.baseMergingTime);
        tile.isActive = true;
      } else if (itemPool.processingState[item1] == 2 &&
                 itemPool.processingState[item2] == 2) {
        if (itemPool.updateProcessing(item1)) {
          itemPool.updateProcessing(item2);
          // Remove second item, transform first to combined
          itemPool.setType(item1, ItemType.combinedItem);
          itemPool.processingState[item1] = 0;
          itemPool.removeItem(item2);
          events.itemsProcessed++;
        }
        tile.isActive = true;
      }
    }
  }

  void _updateDelivery(int x, int y, Tile tile, SimulationEvents events) {
    final items = itemPool.getItemsAtPosition(x, y);
    
    for (final itemId in items) {
      final itemType = itemPool.getType(itemId);
      
      // Accept any delivered item (raw materials, processed shapes, etc.)
      // This allows the demo factory to work with just raw materials
      if (itemType == ItemType.finishedProduct ||
          itemType == ItemType.combinedItem ||
          itemType == ItemType.paintedShape ||
          itemType == ItemType.cutShape ||
          itemType == ItemType.rawMaterial) {
        itemPool.removeItem(itemId);
        events.itemsDelivered++;
        tile.isActive = true;
      } else {
        tile.isActive = false;
      }
    }
  }
}

/// Events generated during simulation updates.
class SimulationEvents {
  int itemsProduced = 0;
  int itemsProcessed = 0;
  int itemsDelivered = 0;
  int ordersCompleted = 0;

  void reset() {
    itemsProduced = 0;
    itemsProcessed = 0;
    itemsDelivered = 0;
    ordersCompleted = 0;
  }

  @override
  String toString() {
    return 'Events(produced: $itemsProduced, processed: $itemsProcessed, delivered: $itemsDelivered)';
  }
}
