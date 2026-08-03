/// Bottleneck detection system for Loop Foundry
/// 
/// Automatically identifies production bottlenecks and provides
/// visual feedback to help players optimize their factories.

import 'dart:math' as math;

/// Types of bottlenecks that can occur
enum BottleneckType {
  slowConveyor,
  blockedMerger,
  idleExtractor,
  outputOverflow,
  inputStarvation,
  capacityLimit,
  speedMismatch,
  backedUpQueue,
}

/// Severity levels for bottlenecks
enum BottleneckSeverity {
  low,
  medium,
  high,
  critical,
}

/// Represents a detected bottleneck
class Bottleneck {
  final BottleneckType type;
  final BottleneckSeverity severity;
  final int machineId;
  final int tileX;
  final int tileY;
  final String description;
  final String suggestion;
  final double efficiencyLoss; // 0.0 to 1.0

  const Bottleneck({
    required this.type,
    required this.severity,
    required this.machineId,
    required this.tileX,
    required this.tileY,
    required this.description,
    required this.suggestion,
    required this.efficiencyLoss,
  });

  /// Get color hint for rendering (as ARGB integer)
  int get colorHint {
    switch (severity) {
      case BottleneckSeverity.low:
        return 0x80FFFF00; // Yellow
      case BottleneckSeverity.medium:
        return 0x80FFA500; // Orange
      case BottleneckSeverity.high:
        return 0x80FF4500; // Red-Orange
      case BottleneckSeverity.critical:
        return 0x80FF0000; // Red
    }
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'severity': severity.name,
        'machineId': machineId,
        'tileX': tileX,
        'tileY': tileY,
        'description': description,
        'suggestion': suggestion,
        'efficiencyLoss': efficiencyLoss,
      };
}

/// Service for detecting and tracking bottlenecks
class BottleneckDetector {
  static const double _lowThreshold = 0.7;
  static const double _mediumThreshold = 0.5;
  static const double _highThreshold = 0.3;

  /// Analyze factory state and detect bottlenecks
  List<Bottleneck> detectBottlenecks({
    required List<MachineSnapshot> machines,
    required List<ItemSnapshot> items,
    required Map<int, int> conveyorQueues,
    required int tickRate,
  }) {
    final bottlenecks = <Bottleneck>[];

    for (final machine in machines) {
      // Check for idle extractor (input starvation or not producing)
      if (machine.type == 'extractor') {
        if (machine.outputRate < machine.maxOutputRate * 0.5) {
          final severity = _calculateSeverity(
            machine.outputRate / machine.maxOutputRate,
          );
          bottlenecks.add(Bottleneck(
            type: BottleneckType.idleExtractor,
            severity: severity,
            machineId: machine.id,
            tileX: machine.tileX,
            tileY: machine.tileY,
            description: 'Extractor operating below capacity',
            suggestion: 'Add more conveyors or upgrade extractor',
            efficiencyLoss: 1.0 - (machine.outputRate / machine.maxOutputRate),
          ));
        }
      }

      // Check for blocked merger (inputs waiting)
      if (machine.type == 'merger') {
        if (machine.inputWaitTime > tickRate * 2) {
          final severity = _calculateSeverity(
            1.0 - (machine.inputWaitTime / (tickRate * 10)).clamp(0, 1),
          );
          bottlenecks.add(Bottleneck(
            type: BottleneckType.blockedMerger,
            severity: severity,
            machineId: machine.id,
            tileX: machine.tileX,
            tileY: machine.tileY,
            description: 'Merger waiting for inputs',
            suggestion: 'Balance input flows or add splitters',
            efficiencyLoss: machine.inputWaitTime / (tickRate * 10),
          ));
        }
      }

      // Check for conveyor speed issues
      if (machine.type == 'conveyor') {
        final queueSize = conveyorQueues[machine.id] ?? 0;
        if (queueSize >= machine.capacity * 0.8) {
          final severity = _calculateSeverity(
            1.0 - (queueSize / machine.capacity),
          );
          bottlenecks.add(Bottleneck(
            type: BottleneckType.backedUpQueue,
            severity: severity,
            machineId: machine.id,
            tileX: machine.tileX,
            tileY: machine.tileY,
            description: 'Conveyor queue backing up (${queueSize}/${machine.capacity})',
            suggestion: 'Upgrade conveyor or add parallel path',
            efficiencyLoss: queueSize / machine.capacity,
          ));
        }

        // Check for speed mismatch with adjacent machines
        if (machine.adjacentMachineSpeed != null &&
            (machine.speed - machine.adjacentMachineSpeed!).abs() >
                machine.speed * 0.5) {
          final isSlowdown = machine.speed < machine.adjacentMachineSpeed!;
          if (isSlowdown) {
            bottlenecks.add(Bottleneck(
              type: BottleneckType.speedMismatch,
              severity: BottleneckSeverity.medium,
              machineId: machine.id,
              tileX: machine.tileX,
              tileY: machine.tileY,
              description: 'Speed mismatch causing backup',
              suggestion: 'Upgrade conveyor to match adjacent machine speed',
              efficiencyLoss: 0.3,
            ));
          }
        }
      }

      // Check for output overflow (items being destroyed)
      if (machine.itemsDestroyed > 0) {
        final severity = machine.itemsDestroyed > 10
            ? BottleneckSeverity.critical
            : machine.itemsDestroyed > 5
                ? BottleneckSeverity.high
                : BottleneckSeverity.medium;
        bottlenecks.add(Bottleneck(
          type: BottleneckType.outputOverflow,
          severity: severity,
          machineId: machine.id,
          tileX: machine.tileX,
          tileY: machine.tileY,
          description: 'Output overflow destroying items',
          suggestion: 'Add storage or increase downstream capacity',
          efficiencyLoss: math.min(1.0, machine.itemsDestroyed / 20),
        ));
      }

      // Check for capacity limits
      if (machine.currentLoad >= machine.capacity * 0.9) {
        bottlenecks.add(Bottleneck(
          type: BottleneckType.capacityLimit,
          severity: machine.currentLoad >= machine.capacity
              ? BottleneckSeverity.critical
              : BottleneckSeverity.high,
          machineId: machine.id,
          tileX: machine.tileX,
          tileY: machine.tileY,
          description: 'Running at capacity limit',
          suggestion: 'Upgrade machine or add parallel processing',
          efficiencyLoss: 0.5,
        ));
      }

      // Check for input starvation (not enough input)
      if (machine.type != 'extractor' &&
          machine.inputRate < machine.maxInputRate * 0.3) {
        bottlenecks.add(Bottleneck(
          type: BottleneckType.inputStarvation,
          severity: BottleneckSeverity.low,
          machineId: machine.id,
          tileX: machine.tileX,
          tileY: machine.tileY,
          description: 'Not receiving enough input',
          suggestion: 'Check upstream production and conveyor paths',
          efficiencyLoss: 0.2,
        ));
      }
    }

    // Sort by severity and efficiency loss
    bottlenecks.sort((a, b) {
      final severityCompare = b.severity.index.compareTo(a.severity.index);
      if (severityCompare != 0) return severityCompare;
      return b.efficiencyLoss.compareTo(a.efficiencyLoss);
    });

    return bottlenecks;
  }

  BottleneckSeverity _calculateSeverity(double efficiencyRatio) {
    if (efficiencyRatio >= _lowThreshold) {
      return BottleneckSeverity.low;
    } else if (efficiencyRatio >= _mediumThreshold) {
      return BottleneckSeverity.medium;
    } else if (efficiencyRatio >= _highThreshold) {
      return BottleneckSeverity.high;
    } else {
      return BottleneckSeverity.critical;
    }
  }

  /// Get the most critical bottleneck
  Bottleneck? getMostCritical(List<Bottleneck> bottlenecks) {
    if (bottlenecks.isEmpty) return null;
    return bottlenecks.first;
  }

  /// Get total estimated efficiency loss from all bottlenecks
  double getTotalEfficiencyLoss(List<Bottleneck> bottlenecks) {
    if (bottlenecks.isEmpty) return 0.0;
    
    // Combine losses (not simply additive, as bottlenecks compound)
    double remaining = 1.0;
    for (final bn in bottlenecks) {
      remaining *= (1.0 - bn.efficiencyLoss * 0.5);
    }
    return 1.0 - remaining;
  }
}

/// Snapshot of machine state for analysis
class MachineSnapshot {
  final int id;
  final String type;
  final int tileX;
  final int tileY;
  final int capacity;
  final int currentLoad;
  final double speed;
  final double maxOutputRate;
  final double outputRate;
  final double maxInputRate;
  final double inputRate;
  final int inputWaitTime;
  final int itemsDestroyed;
  final double? adjacentMachineSpeed;

  const MachineSnapshot({
    required this.id,
    required this.type,
    required this.tileX,
    required this.tileY,
    required this.capacity,
    required this.currentLoad,
    required this.speed,
    required this.maxOutputRate,
    required this.outputRate,
    required this.maxInputRate,
    required this.inputRate,
    required this.inputWaitTime,
    required this.itemsDestroyed,
    this.adjacentMachineSpeed,
  });
}

/// Snapshot of item state for analysis
class ItemSnapshot {
  final int id;
  final String shape;
  final String color;
  final int tileX;
  final int tileY;
  final int waitTime;

  const ItemSnapshot({
    required this.id,
    required this.shape,
    required this.color,
    required this.tileX,
    required this.tileY,
    required this.waitTime,
  });
}
