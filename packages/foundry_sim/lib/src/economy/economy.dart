/// Economy system for tracking currency, orders, and production.

library;

import '../core/types.dart';

/// Represents a customer order.
class Order {
  final int id;
  final ItemType itemType;
  final ItemColor? requiredColor;
  final int quantity;
  final int reward;
  
  int completedQuantity = 0;
  bool isComplete = false;

  Order({
    required this.id,
    required this.itemType,
    this.requiredColor,
    required this.quantity,
    required this.reward,
  });

  void addCompleted(int amount) {
    completedQuantity += amount;
    if (completedQuantity >= quantity) {
      completedQuantity = quantity;
      isComplete = true;
    }
  }

  int get remaining => quantity - completedQuantity;
  double get progress => completedQuantity / quantity;
}

/// Economy state tracking.
class Economy {
  /// Current currency balance
  int currency = 100;

  /// Total items produced this session
  int totalProduced = 0;

  /// Total items delivered this session
  int totalDelivered = 0;

  /// Active orders
  final List<Order> activeOrders = [];

  /// Completed orders count
  int completedOrdersCount = 0;

  /// Revenue this session
  int sessionRevenue = 0;

  /// Add currency
  void addCurrency(int amount) {
    currency += amount;
    sessionRevenue += amount;
  }

  /// Remove currency (returns false if insufficient funds)
  bool removeCurrency(int amount) {
    if (currency < amount) return false;
    currency -= amount;
    return true;
  }

  /// Generate a new order based on current production
  Order generateOrder(int orderId, int difficulty) {
    // Simple order generation - deterministic based on difficulty
    final itemType = ItemType.values[difficulty % ItemType.values.length];
    final quantity = 5 + (difficulty * 3);
    final reward = quantity * (10 + difficulty * 2);
    
    ItemColor? color;
    if (itemType == ItemType.paintedShape) {
      color = ItemColor.values[(difficulty % (ItemColor.values.length - 1)) + 1];
    }

    final order = Order(
      id: orderId,
      itemType: itemType,
      requiredColor: color,
      quantity: quantity,
      reward: reward,
    );

    activeOrders.add(order);
    return order;
  }

  /// Try to complete an order with delivered item
  int completeOrderItem(ItemType itemType, ItemColor color) {
    int earnings = 0;
    
    for (final order in activeOrders) {
      if (!order.isComplete && 
          order.itemType == itemType &&
          (order.requiredColor == null || order.requiredColor == color)) {
        order.addCompleted(1);
        earnings = order.reward ~/ order.quantity;
        
        if (order.isComplete) {
          completedOrdersCount++;
        }
        break;
      }
    }

    if (earnings > 0) {
      addCurrency(earnings);
    }

    return earnings;
  }

  /// Remove completed orders
  void cleanupCompletedOrders() {
    activeOrders.removeWhere((o) => o.isComplete);
  }

  /// Serialize economy state
  List<int> serialize() {
    final buffer = <int>[];
    
    // Currency (4 bytes)
    buffer.addAll(_intToBytes(currency));
    buffer.addAll(_intToBytes(totalProduced));
    buffer.addAll(_intToBytes(totalDelivered));
    buffer.addAll(_intToBytes(completedOrdersCount));
    buffer.addAll(_intToBytes(sessionRevenue));
    
    // Active orders count (2 bytes)
    final orderCount = activeOrders.length.clamp(0, 255);
    buffer.add(orderCount);
    
    // Each order: id(4) + type(1) + color(1) + quantity(2) + reward(4) + completed(2) = 14 bytes
    for (var i = 0; i < orderCount; i++) {
      final order = activeOrders[i];
      buffer.addAll(_intToBytes(order.id));
      buffer.add(order.itemType.typeId);
      buffer.add(order.requiredColor?.colorId ?? 0);
      buffer.addAll(_shortToBytes(order.quantity));
      buffer.addAll(_intToBytes(order.reward));
      buffer.addAll(_shortToBytes(order.completedQuantity));
    }
    
    return buffer;
  }

  /// Deserialize economy state
  static Economy deserialize(List<int> bytes) {
    final economy = Economy();
    
    if (bytes.length < 17) {
      return economy;
    }
    
    var offset = 0;
    economy.currency = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    economy.totalProduced = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    economy.totalDelivered = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    economy.completedOrdersCount = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    economy.sessionRevenue = _bytesToInt(bytes.sublist(offset, offset + 4));
    offset += 4;
    
    final orderCount = bytes[offset++];
    
    for (var i = 0; i < orderCount; i++) {
      if (offset + 14 > bytes.length) break;
      
      final orderId = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final typeId = bytes[offset++];
      final colorId = bytes[offset++];
      final quantity = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      final reward = _bytesToInt(bytes.sublist(offset, offset + 4));
      offset += 4;
      final completed = _bytesToShort(bytes.sublist(offset, offset + 2));
      offset += 2;
      
      final order = Order(
        id: orderId,
        itemType: ItemType.fromTypeId(typeId),
        requiredColor: colorId > 0 ? ItemColor.fromColorId(colorId) : null,
        quantity: quantity,
        reward: reward,
      );
      order.completedQuantity = completed;
      if (completed >= quantity) {
        order.isComplete = true;
      }
      
      economy.activeOrders.add(order);
    }
    
    return economy;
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

  static List<int> _shortToBytes(int value) {
    return [
      value & 0xFF,
      (value >> 8) & 0xFF,
    ];
  }

  static int _bytesToShort(List<int> bytes) {
    return bytes[0] | (bytes[1] << 8);
  }

  @override
  String toString() {
    return 'Economy(currency: $currency, produced: $totalProduced, delivered: $totalDelivered, orders: ${activeOrders.length})';
  }
}
