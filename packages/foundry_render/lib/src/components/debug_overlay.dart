/// Debug overlay showing FPS, tick count, and simulation stats.

library;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';

/// Debug overlay component for development.
class DebugOverlay extends PositionComponent with HasGameRef {
  /// Current FPS
  double fps = 0.0;
  
  /// Current simulation tick
  int tick = 0;
  
  /// Machine count
  int machineCount = 0;
  
  /// Item count
  int itemCount = 0;
  
  /// State hash
  int stateHash = 0;
  
  /// Cached paint
  late TextPainter _textPainter;
  late Paint _backgroundPaint;
  
  /// Whether to show debug overlay
  bool isVisible = true;
  
  @override
  Future<void>? onLoad() async {
    await super.onLoad();
    
    _backgroundPaint = Paint()..color = Colors.black54;
    
    _textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
    );
    
    // Position in top-left corner
    anchor = Anchor.topLeft;
    priority = 100;
  }
  
  @override
  void render(Canvas canvas) {
    if (!isVisible) return;
    
    super.render(canvas);
    
    final info = _buildInfoString();
    
    _textPainter.text = TextSpan(
      text: info,
      style: const TextStyle(
        color: Color(0xFF7AA2F7),
        fontSize: 12,
        fontFamily: 'monospace',
        height: 1.4,
      ),
    );
    
    _textPainter.layout();
    
    // Draw background
    final bgRect = Rect.fromLTWH(
      0,
      0,
      _textPainter.width + 16,
      _textPainter.height + 8,
    );
    canvas.drawRect(bgRect, _backgroundPaint);
    
    // Draw text
    _textPainter.paint(canvas, const Offset(8, 4));
  }
  
  String _buildInfoString() {
    return '''FPS: ${fps.toStringAsFixed(0)}
Tick: $tick
Machines: $machineCount
Items: $itemCount
Hash: ${stateHash.toRadixString(16).toUpperCase().padLeft(8, '0')}''';
  }
  
  /// Update debug information
  void updateInfo({
    double? fps,
    int? tick,
    int? machineCount,
    int? itemCount,
    int? stateHash,
  }) {
    if (fps != null) this.fps = fps;
    if (tick != null) this.tick = tick;
    if (machineCount != null) this.machineCount = machineCount;
    if (itemCount != null) this.itemCount = itemCount;
    if (stateHash != null) this.stateHash = stateHash;
  }
}
