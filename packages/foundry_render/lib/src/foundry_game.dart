/// Main Flame game class for Loop Foundry.
/// 
/// Connects the simulation engine with Flame rendering.

library;

import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame/camera.dart';
import 'package:flutter/gestures.dart';
import 'package:foundry_sim/foundry_sim.dart';
import '../styles/industrial_style.dart';
import '../components/grid_renderer.dart';
import '../components/machine_renderer.dart';
import '../components/item_renderer.dart';
import '../components/camera_controller.dart';
import '../components/debug_overlay.dart';

/// Main game class for Loop Foundry.
/// 
/// Responsibilities:
/// - Manage camera
/// - Render world
/// - Connect simulation updates
/// - Handle input
class FoundryGame extends FlameGame with PanDetector, ScaleDetector {
  /// The simulation engine
  late SimulationEngine engine;
  
  /// Current simulation state
  SimulationState get state => engine.state;
  
  /// Grid renderer
  late GridRenderer gridRenderer;
  
  /// Machine renderer
  late MachineRenderer machineRenderer;
  
  /// Item renderer
  late ItemRenderer itemRenderer;
  
  /// Camera controller
  late CameraController cameraController;
  
  /// Debug overlay
  late DebugOverlay debugOverlay;
  
  /// Camera component
  late CameraComponent cameraComponent;
  
  /// World component containing all game elements
  late PositionComponent world;
  
  /// Time accumulator for fixed timestep
  double _timeAccumulator = 0.0;
  
  /// Fixed timestep (1/20 = 0.05 seconds)
  static const double fixedTimestep = 1.0 / SimConstants.ticksPerSecond;
  
  /// Last frame time for FPS calculation
  double _lastFrameTime = 0.0;
  
  /// Current FPS
  double _fps = 0.0;
  
  /// Frame counter
  int _frameCount = 0;
  
  /// FPS update timer
  double _fpsTimer = 0.0;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Create simulation engine
    engine = SimulationEngine();
    
    // Create demo factory layout
    _createDemoFactory();
    
    // Setup camera
    cameraComponent = CameraComponent.withFixedResolution(
      width: 800,
      height: 600,
    );
    add(cameraComponent);
    
    cameraController = CameraController(cameraComponent.camera);
    
    // Create world component
    world = PositionComponent();
    cameraComponent.add(world);
    
    // Add renderers to world
    gridRenderer = GridRenderer(state);
    machineRenderer = MachineRenderer(state.grid);
    itemRenderer = ItemRenderer(state.itemPool);
    
    world.add(gridRenderer);
    world.add(machineRenderer);
    world.add(itemRenderer);
    
    // Add debug overlay
    debugOverlay = DebugOverlay();
    add(debugOverlay);
    
    // Center camera on grid
    _centerCamera();
  }
  
  /// Create a demo factory layout
  void _createDemoFactory() {
    engine.createNew(12, 8);
    
    final grid = state.grid;
    
    // Place extractor at top-left
    grid.placeMachine(2, 1, MachineType.extractor, direction: Direction.down);
    
    // Place conveyor belt going down
    grid.placeMachine(2, 2, MachineType.conveyor, direction: Direction.down);
    grid.placeMachine(2, 3, MachineType.conveyor, direction: Direction.down);
    grid.placeMachine(2, 4, MachineType.conveyor, direction: Direction.down);
    
    // Place cutter
    grid.placeMachine(2, 5, MachineType.cutter, direction: Direction.down);
    
    // Another conveyor after cutter
    grid.placeMachine(2, 6, MachineType.conveyor, direction: Direction.right);
    
    // Place delivery at end
    grid.placeMachine(4, 6, MachineType.delivery, direction: Direction.none);
  }
  
  /// Center camera on the factory grid
  void _centerCamera() {
    final tileSize = IndustrialStyle.tileSize;
    final gridWidth = state.grid.width * tileSize;
    final gridHeight = state.grid.height * tileSize;
    
    // Center camera on grid
    cameraComponent.viewfinder.position = Vector2(
      size.x / 2 - gridWidth / 2,
      size.y / 2 - gridHeight / 2,
    );
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Update camera with inertia
    cameraController.update(dt);
    
    // Accumulate time for fixed timestep
    _timeAccumulator += dt;
    
    // Run simulation at fixed timestep
    while (_timeAccumulator >= fixedTimestep && engine.isRunning) {
      engine.tick();
      _timeAccumulator -= fixedTimestep;
    }
    
    // Update renderers with current state
    // (they read directly from state, so no explicit update needed)
    
    // Update FPS counter
    _updateFps(dt);
    
    // Update debug overlay
    final hash = StateHasher.hash(state);
    debugOverlay.updateInfo(
      fps: _fps,
      tick: state.tickCount,
      machineCount: state.grid.findMachines(MachineType.extractor).length +
          state.grid.findMachines(MachineType.conveyor).length +
          state.grid.findMachines(MachineType.cutter).length +
          state.grid.findMachines(MachineType.painter).length +
          state.grid.findMachines(MachineType.merger).length +
          state.grid.findMachines(MachineType.delivery).length,
      itemCount: state.itemPool.itemCount,
      stateHash: hash,
    );
  }
  
  void _updateFps(double dt) {
    _frameCount++;
    _fpsTimer += dt;
    
    if (_fpsTimer >= 0.5) {
      _fps = _frameCount / _fpsTimer;
      _frameCount = 0;
      _fpsTimer = 0.0;
    }
  }
  
  @override
  Color backgroundColor() => IndustrialColors.background;
  
  // Input handling
  
  @override
  void onPanStart(DragStartInfo info) {
    // Start panning
  }
  
  @override
  void onPanUpdate(DragUpdateInfo info) {
    // Pan camera
    cameraController.onHorizontalDragUpdate(
      DragUpdateDetails(
        delta: info.delta.screen,
        primaryDelta: info.delta.screen.distance,
      ),
    );
  }
  
  @override
  void onPanEnd(DragEndInfo info) {
    // End panning with inertia
  }
  
  @override
  void onScaleStart(ScaleStartDetails details) {
    cameraController.onScaleStart(details);
  }
  
  @override
  void onScaleUpdate(ScaleUpdateDetails details) {
    cameraController.onScaleUpdate(details);
  }
  
  @override
  void onScaleEnd(ScaleEndDetails details) {
    cameraController.onScaleEnd(details);
  }
  
  /// Reset the simulation
  void resetSimulation() {
    engine.reset();
    _timeAccumulator = 0.0;
  }
  
  /// Get current statistics
  Map<String, dynamic> getStatistics() {
    return engine.getStatistics();
  }
}
