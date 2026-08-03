/// Item renderer that draws all items efficiently using data arrays.
/// 
/// Does NOT create one component per item - instead renders from arrays.

library;

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';
import '../styles/industrial_style.dart';

/// Renders all items on the factory floor.
/// 
/// Uses batched canvas drawing for performance with thousands of items.
class ItemRenderer extends PositionComponent {
  final ItemPool itemPool;
  
  /// Cached paint objects
  late Paint _itemPaint;
  late Paint _glowPaint;
  
  /// Tile size reference
  double tileSize = IndustrialStyle.tileSize;
  
  ItemRenderer(this.itemPool) : super(priority: 2);
  
  @override
  Future<void>? onLoad() async {
    await super.onLoad();
    
    _itemPaint = Paint()..style = PaintingStyle.fill;
    
    _glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withOpacity(0.4);
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Render all active items from the pool
    for (final id in itemPool.activeItems) {
      _renderItem(canvas, id);
    }
  }
  
  void _renderItem(Canvas canvas, int id) {
    // Get item data from arrays
    final typeId = itemPool.typeIds[id];
    final colorId = itemPool.colorIds[id];
    final xRaw = itemPool.xPositions[id];
    final yRaw = itemPool.yPositions[id];
    
    // Convert fixed point to screen coordinates
    final x = FixedPoint.fromRaw(xRaw).toDouble();
    final y = FixedPoint.fromRaw(yRaw).toDouble();
    
    // Calculate screen position
    final screenX = x * tileSize + tileSize / 2;
    final screenY = y * tileSize + tileSize / 2;
    
    // Get item type and color
    final itemType = ItemType.fromTypeId(typeId);
    final itemColor = ItemColor.fromColorId(colorId);
    
    // Get visual properties
    final color = IndustrialStyle.getItemColor(itemType, itemColor);
    final radius = IndustrialStyle.itemRadius;
    
    // Draw item based on type
    _drawItem(canvas, Offset(screenX, screenY), radius, color, itemType);
  }
  
  void _drawItem(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    ItemType type,
  ) {
    _itemPaint.color = color;
    
    switch (type) {
      case ItemType.rawMaterial:
        // Draw circle for raw material
        canvas.drawCircle(center, radius, _itemPaint);
        break;
        
      case ItemType.cutShape:
        // Draw square for cut shape
        canvas.drawRect(
          Rect.fromCenter(center: center, width: radius * 1.8, height: radius * 1.8),
          _itemPaint,
        );
        break;
        
      case ItemType.paintedShape:
        // Draw hexagon for painted shape
        _drawHexagon(canvas, center, radius, _itemPaint);
        break;
        
      case ItemType.combinedItem:
        // Draw diamond for combined item
        _drawDiamond(canvas, center, radius, _itemPaint);
        break;
        
      case ItemType.finishedProduct:
        // Draw star for finished product
        _drawStar(canvas, center, radius, _itemPaint);
        // Add glow effect
        canvas.drawCircle(center, radius * 1.3, _glowPaint);
        break;
    }
  }
  
  void _drawHexagon(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (i * 60 - 30) * (3.14159 / 180);
      final x = center.dx + radius * 1.1 * math.cos(angle);
      final y = center.dy + radius * 1.1 * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
  
  void _drawDiamond(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius * 1.2)
      ..lineTo(center.dx + radius * 1.2, center.dy)
      ..lineTo(center.dx, center.dy + radius * 1.2)
      ..lineTo(center.dx - radius * 1.2, center.dy)
      ..close();
    canvas.drawPath(path, paint);
  }
  
  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    final outerR = radius * 1.2;
    final innerR = radius * 0.5;
    
    for (var i = 0; i < 10; i++) {
      final r = i % 2 == 0 ? outerR : innerR;
      final angle = (i * 36 - 90) * (3.14159 / 180);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }
}
