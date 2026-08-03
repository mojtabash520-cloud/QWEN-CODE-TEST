/// Demo application showing text-based simulation output.

import 'package:foundry_sim/foundry_sim.dart';

void main() {
  print('========================================');
  print('       LOOP FOUNDRY - DEMO MODE        ');
  print('========================================\n');

  // Create a simple factory layout
  final engine = SimulationEngine();
  engine.createNew(8, 6);

  final grid = engine.state.grid;

  // Build factory: Extractor -> Conveyor -> Cutter -> Conveyor -> Delivery
  // Row 0: Extractor at (0,0), Conveyors at (1,0)-(3,0), Cutter at (4,0)
  // Row 1: Conveyors at (5,0)-(6,0), Delivery at (7,0)
  
  // Place extractor facing right
  grid.placeMachine(0, 0, MachineType.extractor, 
      direction: Direction.right, config: 1);
  
  // Place conveyors
  for (var x = 1; x <= 3; x++) {
    grid.placeMachine(x, 0, MachineType.conveyor,
        direction: Direction.right, config: 1);
  }
  
  // Place cutter
  grid.placeMachine(4, 0, MachineType.cutter,
      direction: Direction.right);
  
  // More conveyors
  for (var x = 5; x <= 6; x++) {
    grid.placeMachine(x, 0, MachineType.conveyor,
        direction: Direction.right, config: 1);
  }
  
  // Place delivery
  grid.placeMachine(7, 0, MachineType.delivery);

  // Display initial factory layout
  printFactoryLayout(grid);
  
  print('\nStarting simulation...\n');
  print('----------------------------------------');

  // Run simulation for 200 ticks (10 seconds at 20 TPS)
  int displayInterval = 40; // Display every 2 seconds
  int lastDisplayTick = 0;

  for (var i = 0; i < 200; i++) {
    final tick = engine.tick();
    
    if (tick.tickNumber % displayInterval == 0) {
      final stats = engine.getStatistics();
      print('\n[Tick ${stats['tick']}]');
      print('  Items in system: ${stats['items']}');
      print('  Total produced: ${stats['produced']}');
      print('  Total delivered: ${stats['delivered']}');
      print('  Currency: \$${stats['currency']}');
      print('  Active orders: ${stats['orders']}');
      
      // Show events from last interval
      if (tick.tickNumber - lastDisplayTick > 0) {
        // Calculate approximate rate
        final rate = (stats['produced'] as int) / (tick.tickNumber / 20);
        print('  Production rate: ~${rate.toStringAsFixed(1)} items/sec');
      }
      lastDisplayTick = tick.tickNumber;
    }
  }

  print('\n----------------------------------------');
  print('\nFinal Statistics:');
  final stats = engine.getStatistics();
  for (final entry in stats.entries) {
    print('  ${entry.key}: ${entry.value}');
  }

  // Test save/load
  print('\n----------------------------------------');
  print('\nTesting save/load system...');
  
  final hashBefore = StateHasher.hash(engine.state);
  print('State hash before save: $hashBefore');
  
  final savedBytes = SimulationSerializer.serialize(engine.state);
  print('Saved state size: ${savedBytes.length} bytes');
  
  final loadedState = SimulationSerializer.deserialize(savedBytes);
  final hashAfter = StateHasher.hash(loadedState);
  print('State hash after load: $hashAfter');
  
  if (hashBefore == hashAfter) {
    print('✓ Save/Load verification PASSED');
  } else {
    print('✗ Save/Load verification FAILED');
  }

  // Test blueprint encoding
  print('\n----------------------------------------');
  print('\nTesting blueprint system...');
  
  final blueprint = Blueprint.fromGrid('SimpleFactory', grid,
      description: 'Extractor → Conveyor → Cutter → Delivery');
  
  print('Blueprint: $blueprint');
  print('Machines: ${blueprint.machines.map((m) => m.toString()).join(", ")}');
  
  final encoded = blueprint.encode();
  print('Encoded length: ${encoded.length} chars');
  print('Encoded: $encoded');
  
  final decoded = Blueprint.decode(encoded);
  print('Decoded matches: ${decoded.machines.length == blueprint.machines.length}');

  // Test determinism with longer run
  print('\n----------------------------------------');
  print('\nTesting determinism (1000 ticks)...');
  
  engine.createNew(5, 5);
  engine.state.grid.placeMachine(0, 0, MachineType.extractor,
      direction: Direction.right);
  engine.state.grid.placeMachine(1, 0, MachineType.conveyor,
      direction: Direction.right);
  engine.state.grid.placeMachine(2, 0, MachineType.delivery);
  
  engine.runTicks(1000);
  final hash1 = StateHasher.hash(engine.state);
  
  // Reset and run again
  engine.reset();
  engine.state.grid.placeMachine(0, 0, MachineType.extractor,
      direction: Direction.right);
  engine.state.grid.placeMachine(1, 0, MachineType.conveyor,
      direction: Direction.right);
  engine.state.grid.placeMachine(2, 0, MachineType.delivery);
  
  engine.runTicks(1000);
  final hash2 = StateHasher.hash(engine.state);
  
  print('First run hash:  $hash1');
  print('Second run hash: $hash2');
  
  if (hash1 == hash2) {
    print('✓ Determinism test PASSED');
  } else {
    print('✗ Determinism test FAILED');
  }

  print('\n========================================');
  print('           DEMO COMPLETE                ');
  print('========================================');
}

void printFactoryLayout(Grid grid) {
  print('\nFactory Layout (${grid.width}x${grid.height}):');
  print('');
  
  for (var y = 0; y < grid.height; y++) {
    final row = StringBuffer();
    for (var x = 0; x < grid.width; x++) {
      final tile = grid.getTile(x, y);
      final symbol = getMachineSymbol(tile);
      row.write('$symbol ');
    }
    print(row.toString());
  }
}

String getMachineSymbol(Tile tile) {
  return switch (tile.machineType) {
    MachineType.empty => '.',
    MachineType.extractor => 'E',
    MachineType.conveyor => getConveyorSymbol(tile.direction),
    MachineType.cutter => 'C',
    MachineType.painter => 'P',
    MachineType.merger => 'M',
    MachineType.delivery => 'D',
  };
}

String getConveyorSymbol(Direction dir) {
  return switch (dir) {
    Direction.none => '-',
    Direction.up => '^',
    Direction.down => 'v',
    Direction.left => '<',
    Direction.right => '>',
  };
}
