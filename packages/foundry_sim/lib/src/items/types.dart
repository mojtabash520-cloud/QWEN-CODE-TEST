/// Item types for the simulation.
/// 
/// These are used to identify different kinds of items in the factory.

library;

/// Enumeration of item types.
enum ItemType {
  /// Raw material from extractor
  raw(typeId: 0),
  
  /// Cut shape from cutter
  cut(typeId: 1),
  
  /// Painted shape from painter
  painted(typeId: 2),
  
  /// Combined item from merger
  combined(typeId: 3),
  
  /// Final product ready for delivery
  product(typeId: 4);

  final int typeId;
  const ItemType({required this.typeId});

  /// Get item type from type ID
  static ItemType fromTypeId(int id) {
    switch (id) {
      case 0: return ItemType.raw;
      case 1: return ItemType.cut;
      case 2: return ItemType.painted;
      case 3: return ItemType.combined;
      case 4: return ItemType.product;
      default: return ItemType.raw;
    }
  }
}

/// Item colors for painted items.
enum ItemColor {
  /// No color (default/raw)
  none(colorId: 0),
  
  /// Red
  red(colorId: 1),
  
  /// Green
  green(colorId: 2),
  
  /// Blue
  blue(colorId: 3),
  
  /// Yellow
  yellow(colorId: 4),
  
  /// Purple
  purple(colorId: 5),
  
  /// Cyan
  cyan(colorId: 6),
  
  /// Orange
  orange(colorId: 7);

  final int colorId;
  const ItemColor({required this.colorId});

  /// Get color from color ID
  static ItemColor fromColorId(int id) {
    switch (id) {
      case 0: return ItemColor.none;
      case 1: return ItemColor.red;
      case 2: return ItemColor.green;
      case 3: return ItemColor.blue;
      case 4: return ItemColor.yellow;
      case 5: return ItemColor.purple;
      case 6: return ItemColor.cyan;
      case 7: return ItemColor.orange;
      default: return ItemColor.none;
    }
  }
}

/// Item shapes for processed items.
enum ItemShape {
  /// Circle shape
  circle(shapeId: 0),
  
  /// Square shape
  square(shapeId: 1),
  
  /// Triangle shape
  triangle(shapeId: 2),
  
  /// Hexagon shape
  hexagon(shapeId: 3),
  
  /// Star shape
  star(shapeId: 4);

  final int shapeId;
  const ItemShape({required this.shapeId});

  /// Get shape from shape ID
  static ItemShape fromShapeId(int id) {
    switch (id) {
      case 0: return ItemShape.circle;
      case 1: return ItemShape.square;
      case 2: return ItemShape.triangle;
      case 3: return ItemShape.hexagon;
      case 4: return ItemShape.star;
      default: return ItemShape.circle;
    }
  }
}
