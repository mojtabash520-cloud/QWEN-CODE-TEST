/// Machine renderer that draws all machines on the grid.
/// 
/// Uses efficient canvas drawing with animations.

library;

import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';
import '../styles/industrial_style.dart';

/// Renders all machines on the factory grid.
class MachineRenderer extends PositionComponent {
  final Grid grid;
  
  /// Cached paint objects
  late Paint _machinePaint;
  late Paint _borderPaint;
  late Paint _textPaint;
  late Paint _arrowPaint;
  late Paint _pulsePaint;
  
  /// Animation time accumulator
  double _animTime = 0.0;
  
  MachineRenderer(this.grid) : super(priority: 1);
  
  @override
  Future<void>? onLoad() async {
    await super.onLoad();
    
    _machinePaint = Paint()..style = PaintingStyle.fill;
    
    _borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = IndustrialStyle.machineBorderWidth;
    
    _textPaint = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    
    _arrowPaint = Paint()
      ..color = IndustrialColors.arrowColor
      ..style = PaintingStyle.fill;
    
    _pulsePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    // Set size based on grid
    final tileSize = IndustrialStyle.tileSize;
    width = grid.width * tileSize;
    height = grid.height * tileSize;
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    _animTime += dt;
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final tileSize = IndustrialStyle.tileSize;
    
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final tile = grid.getTile(x, y);
        if (tile.machineType != MachineType.empty) {
          _renderMachine(
            canvas,
            x * tileSize,
            y * tileSize,
            tileSize,
            tile,
          );
        }
      }
    }
  }
  
  void _renderMachine(
    Canvas canvas,
    double x,
    double y,
    double size,
    Tile tile,
  ) {
    final center = Offset(x + size / 2, y + size / 2);
    final machineRect = Rect.fromLTWH(x + 4, y + 4, size - 8, size - 8);
    
    // Base machine color
    final baseColor = IndustrialStyle.getMachineColor(tile.machineType);
    _machinePaint.color = baseColor;
    
    // Draw machine body
    _drawMachineBody(canvas, machineRect, tile);
    
    // Draw direction indicator for conveyors
    if (tile.machineType == MachineType.conveyor && tile.direction != Direction.none) {
      _drawDirectionArrow(canvas, center, size, tile.direction);
    }
    
    // Draw animated pulse for extractor
    if (tile.machineType == MachineType.extractor) {
      _drawExtractorPulse(canvas, center, size, tile.isActive);
    }
    
    // Draw rotating blade for cutter
    if (tile.machineType == MachineType.cutter) {
      _drawCutterBlade(canvas, center, size);
    }
    
    // Draw border
    canvas.drawRect(machineRect, _borderPaint);
  }
  
  void _drawMachineBody(Canvas canvas, Rect rect, Tile tile) {
    final color = IndustrialStyle.getMachineColor(tile.machineType);
    _machinePaint.color = color.withOpacity(tile.isActive ? 1.0 : 0.7);
    
    switch (tile.machineType) {
      case MachineType.extractor:
        // Draw drill shape
        canvas.drawCircle(
          rect.center,
          rect.width * 0.35,
          _machinePaint,
        );
        break;
        
      case MachineType.conveyor:
        // Draw belt pattern
        canvas.drawRect(rect, _machinePaint);
        break;
        
      case MachineType.cutter:
        // Draw square with X
        canvas.drawRect(rect, _machinePaint);
        break;
        
      case MachineType.painter:
        // Draw circle with gradient effect
        canvas.drawOval(rect, _machinePaint);
        break;
        
      case MachineType.merger:
        // Draw diamond shape
        final path = Path()
          ..moveTo(rect.center.dx, rect.top)
          ..lineTo(rect.right, rect.center.dy)
          ..lineTo(rect.center.dx, rect.bottom)
          ..lineTo(rect.left, rect.center.dy)
          ..close();
        canvas.drawPath(path, _machinePaint);
        break;
        
      case MachineType.delivery:
        // Draw box shape
        canvas.drawRect(rect, _machinePaint);
        // Draw inner box
        final innerRect = rect.deflate(rect.width * 0.25);
        canvas.drawRect(innerRect, Paint()..color = Colors.black26);
        break;
        
      default:
        canvas.drawRect(rect, _machinePaint);
    }
  }
  
  void _drawDirectionArrow(Canvas canvas, Offset center, double size, Direction dir) {
    final arrowSize = size * 0.3;
    final offset = switch (dir) {
      Direction.up => Offset(0, -size * 0.2),
      Direction.down => Offset(0, size * 0.2),
      Direction.left => Offset(-size * 0.2, 0),
      Direction.right => Offset(size * 0.2, 0),
      Direction.none => Offset.zero,
    };
    
    final arrowCenter = center + offset;
    
    final path = Path();
    switch (dir) {
      case Direction.up:
        path.moveTo(arrowCenter.dx, arrowCenter.dy - arrowSize);
        path.lineTo(arrowCenter.dx - arrowSize * 0.6, arrowCenter.dy + arrowSize * 0.5);
        path.lineTo(arrowCenter.dx + arrowSize * 0.6, arrowCenter.dy + arrowSize * 0.5);
        break;
      case Direction.down:
        path.moveTo(arrowCenter.dx, arrowCenter.dy + arrowSize);
        path.lineTo(arrowCenter.dx - arrowSize * 0.6, arrowCenter.dy - arrowSize * 0.5);
        path.lineTo(arrowCenter.dx + arrowSize * 0.6, arrowCenter.dy - arrowSize * 0.5);
        break;
      case Direction.left:
        path.moveTo(arrowCenter.dx - arrowSize, arrowCenter.dy);
        path.lineTo(arrowCenter.dx + arrowSize * 0.5, arrowCenter.dy - arrowSize * 0.6);
        path.lineTo(arrowCenter.dx + arrowSize * 0.5, arrowCenter.dy + arrowSize * 0.6);
        break;
      case Direction.right:
        path.moveTo(arrowCenter.dx + arrowSize, arrowCenter.dy);
        path.lineTo(arrowCenter.dx - arrowSize * 0.5, arrowCenter.dy - arrowSize * 0.6);
        path.lineTo(arrowCenter.dx - arrowSize * 0.5, arrowCenter.dy + arrowSize * 0.6);
        break;
      default:
        return;
    }
    path.close();
    
    canvas.drawPath(path, _arrowPaint);
  }
  
  void _drawExtractorPulse(Canvas canvas, Offset center, double size, bool isActive) {
    if (!isActive) return;
    
    final pulseRadius = size * 0.4 + math.sin(_animTime * IndustrialStyle.extractorPulseSpeed) * size * 0.1;
    _pulsePaint.color = IndustrialColors.highlight.withOpacity(0.5);
    
    canvas.drawCircle(center, pulseRadius, _pulsePaint);
  }
  
  void _drawCutterBlade(Canvas canvas, Offset center, double size) {
    final bladeAngle = _animTime * IndustrialStyle.cutterBladeSpeed;
    final bladeLength = size * 0.35;
    final bladeWidth = size * 0.08;
    
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(bladeAngle);
    
    // Draw blade
    final bladeRect = Rect.fromLTWH(-bladeWidth, -bladeLength, bladeWidth * 2, bladeLength * 2);
    canvas.drawRect(bladeRect, Paint()..color = Colors.white70);
    
    // Draw cross blade
    canvas.rotate(math.pi / 2);
    canvas.drawRect(bladeRect, Paint()..color = Colors.white70);
    
    canvas.restore();
  }
}
