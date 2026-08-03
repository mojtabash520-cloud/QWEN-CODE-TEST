/// Industrial sci-fi visual style for Loop Foundry.
/// 
/// All graphics are procedurally generated using geometric shapes.

library;

import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';

/// Color palette for the industrial theme.
class IndustrialColors {
  IndustrialColors._();

  static const Color background = Color(0xFF1A1B26);
  static const Color gridLine = Color(0xFF24283B);
  static const Color gridHighlight = Color(0xFF414868);
  
  // Machine colors
  static const Color extractor = Color(0xFF7AA2F7);
  static const Color conveyor = Color(0xFF565F89);
  static const Color conveyorBelt = Color(0xFF24283B);
  static const Color cutter = Color(0xFFBB9AF7);
  static const Color painter = Color(0xFF7DCFFF);
  static const Color merger = Color(0xFF9ECE6A);
  static const Color delivery = Color(0xFFE0AF68);
  
  // Item colors
  static const Color itemRaw = Color(0xFFA9B1D6);
  static const Color itemCut = Color(0xFFBB9AF7);
  static const Color itemPainted = Color(0xFF7DCFFF);
  static const Color itemCombined = Color(0xFF9ECE6A);
  static const Color itemFinished = Color(0xFFFF9E64);
  
  // UI colors
  static const Color selection = Color(0xFF7AA2F7);
  static const Color highlight = Color(0xFFE0AF68);
  static const Color debugText = Color(0xFF7AA2F7);
  
  // Direction arrows
  static const Color arrowColor = Color(0xFF565F89);
}

/// Visual style configuration.
class IndustrialStyle {
  IndustrialStyle._();
  
  /// Tile size in pixels at base zoom
  static const double tileSize = 64.0;
  
  /// Grid line width
  static const double gridLineWidth = 1.0;
  
  /// Machine border width
  static const double machineBorderWidth = 2.0;
  
  /// Item radius
  static const double itemRadius = 8.0;
  
  /// Animation speed for conveyor belt
  static const double conveyorAnimationSpeed = 2.0;
  
  /// Pulse animation speed for extractor
  static const double extractorPulseSpeed = 1.5;
  
  /// Blade rotation speed for cutter
  static const double cutterBladeSpeed = 8.0;
  
  /// Get color for machine type
  static Color getMachineColor(MachineType type) {
    return switch (type) {
      MachineType.extractor => IndustrialColors.extractor,
      MachineType.conveyor => IndustrialColors.conveyor,
      MachineType.cutter => IndustrialColors.cutter,
      MachineType.painter => IndustrialColors.painter,
      MachineType.merger => IndustrialColors.merger,
      MachineType.delivery => IndustrialColors.delivery,
      _ => IndustrialColors.gridLine,
    };
  }
  
  /// Get color for item based on type and color
  static Color getItemColor(ItemType type, ItemColor color) {
    // Base color from type
    final baseColor = switch (type) {
      ItemType.rawMaterial => IndustrialColors.itemRaw,
      ItemType.cutShape => IndustrialColors.itemCut,
      ItemType.paintedShape => IndustrialColors.itemPainted,
      ItemType.combinedItem => IndustrialColors.itemCombined,
      ItemType.finishedProduct => IndustrialColors.itemFinished,
    };
    
    // If painted, tint with the paint color
    if (type == ItemType.paintedShape || color != ItemColor.none) {
      return _tintColor(baseColor, color);
    }
    
    return baseColor;
  }
  
  static Color _tintColor(Color base, ItemColor color) {
    final tintColor = switch (color) {
      ItemColor.red => const Color(0xFFFF5555),
      ItemColor.green => const Color(0xFF50FA7B),
      ItemColor.blue => const Color(0xFFBD93F9),
      ItemColor.yellow => const Color(0xFFF1FA8C),
      ItemColor.cyan => const Color(0xFF8BE9FD),
      ItemColor.magenta => const Color(0xFFFF79C6),
      ItemColor.white => Colors.white,
      ItemColor.none => base,
    };
    
    // Blend base with tint
    return Color.lerp(base, tintColor, 0.6)!;
  }
  
  /// Get icon character for machine type
  static String getMachineIcon(MachineType type) {
    return switch (type) {
      MachineType.extractor => '⛏',
      MachineType.conveyor => '➤',
      MachineType.cutter => '✂',
      MachineType.painter => '🎨',
      MachineType.merger => '⊕',
      MachineType.delivery => '📦',
      MachineType.empty => '',
    };
  }
}
