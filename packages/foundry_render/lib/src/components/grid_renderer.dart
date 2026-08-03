/// Grid renderer that draws the factory grid efficiently.
/// 
/// Uses canvas drawing instead of individual components for performance.

library;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';
import '../styles/industrial_style.dart';

/// Renders the entire factory grid using efficient canvas operations.
class GridRenderer extends PositionComponent {
  final SimulationState state;
  
  /// Cached paint objects to avoid allocations
  late Paint _gridPaint;
  late Paint _highlightPaint;
  late Paint _selectionPaint;
  
  /// Currently selected tile position
  (int, int)? selectedTile;
  
  /// Hovered tile position
  (int, int)? hoveredTile;
  
  GridRenderer(this.state) : super(priority: 0);
  
  @override
  Future<void>? onLoad() async {
    await super.onLoad();
    
    // Initialize paint objects
    _gridPaint = Paint()
      ..color = IndustrialColors.gridLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = IndustrialStyle.gridLineWidth;
    
    _highlightPaint = Paint()
      ..color = IndustrialColors.gridHighlight.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    _selectionPaint = Paint()
      ..color = IndustrialColors.selection.withOpacity(0.5)
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    
    // Set size based on grid
    final tileSize = IndustrialStyle.tileSize;
    width = state.grid.width * tileSize;
    height = state.grid.height * tileSize;
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final tileSize = IndustrialStyle.tileSize;
    final gridWidth = state.grid.width;
    final gridHeight = state.grid.height;
    
    // Draw grid background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = IndustrialColors.background.withOpacity(0.5),
    );
    
    // Draw grid lines
    for (var x = 0; x <= gridWidth; x++) {
      final px = x * tileSize;
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, height),
        _gridPaint,
      );
    }
    
    for (var y = 0; y <= gridHeight; y++) {
      final py = y * tileSize;
      canvas.drawLine(
        Offset(0, py),
        Offset(width, py),
        _gridPaint,
      );
    }
    
    // Draw highlight on hovered tile
    if (hoveredTile != null) {
      final (hx, hy) = hoveredTile!;
      canvas.drawRect(
        Rect.fromLTWH(hx * tileSize, hy * tileSize, tileSize, tileSize),
        _highlightPaint,
      );
    }
    
    // Draw selection border
    if (selectedTile != null) {
      final (sx, sy) = selectedTile!;
      canvas.drawRect(
        Rect.fromLTWH(sx * tileSize, sy * tileSize, tileSize, tileSize),
        _selectionPaint,
      );
    }
  }
  
  /// Convert screen position to grid coordinates
  (int, int)? screenToGrid(Vector2 screenPos) {
    final tileSize = IndustrialStyle.tileSize;
    final x = (screenPos.x / tileSize).floor();
    final y = (screenPos.y / tileSize).floor();
    
    if (x >= 0 && x < state.grid.width && y >= 0 && y < state.grid.height) {
      return (x, y);
    }
    return null;
  }
  
  /// Update selected tile
  void selectTile((int, int)? tile) {
    selectedTile = tile;
  }
  
  /// Update hovered tile
  void hoverTile((int, int)? tile) {
    hoveredTile = tile;
  }
  
  /// Update state reference (called when simulation advances)
  void updateState(SimulationState newState) {
    // Keep the same state reference for rendering
    // The actual state update is handled by the game
  }
}
