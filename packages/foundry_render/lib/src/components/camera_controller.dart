/// Camera controller for pan and zoom functionality.
/// 
/// Handles touch gestures for camera movement.

library;

import 'package:flame/game.dart';
import 'package:flame/camera.dart';
import 'package:flutter/gestures.dart';

/// Controller for camera pan and zoom operations.
class CameraController {
  final CameraComponent camera;
  
  /// Minimum zoom level (overview)
  static const double minZoom = 0.25;
  
  /// Maximum zoom level (detail)
  static const double maxZoom = 4.0;
  
  /// Current zoom velocity for smooth zooming
  double _zoomVelocity = 0.0;
  
  /// Current pan velocity for smooth panning
  Vector2 _panVelocity = Vector2.zero();
  
  /// Last tap position for pinch detection
  Offset? _lastPointerPosition;
  
  /// Last scale for pinch zoom
  double? _lastScale;
  
  CameraController(this.camera);
  
  /// Handle scale start (pinch gesture)
  void onScaleStart(ScaleStartDetails details) {
    _lastPointerPosition = details.focalPoint;
    _lastScale = 1.0;
    _zoomVelocity = 0.0;
    _panVelocity = Vector2.zero();
  }
  
  /// Handle scale update (pinch gesture)
  void onScaleUpdate(ScaleUpdateDetails details) {
    // Zoom with pinch
    if (details.scale != 1.0 && _lastScale != null) {
      final zoomDelta = details.scale / _lastScale!;
      final newZoom = (camera.viewfinder.zoom * zoomDelta).clamp(minZoom, maxZoom);
      camera.viewfinder.zoom = newZoom;
      _zoomVelocity = (newZoom - camera.viewfinder.zoom) / 0.016;
      _lastScale = details.scale;
    }
    
    // Pan with drag
    if (_lastPointerPosition != null) {
      final delta = details.focalPoint - _lastPointerPosition!;
      camera.viewfinder.position -= Vector2(delta.dx, delta.dy);
      _panVelocity = Vector2(delta.dx / 0.016, delta.dy / 0.016);
      _lastPointerPosition = details.focalPoint;
    }
  }
  
  /// Handle scale end
  void onScaleEnd(ScaleEndDetails details) {
    _lastPointerPosition = null;
    _lastScale = null;
    // Store velocities for inertia
    _zoomVelocity = details.velocity.pixelsPerSecond.dy * 0.001;
    _panVelocity = Vector2(
      details.velocity.pixelsPerSecond.dx * 0.001,
      details.velocity.pixelsPerSecond.dy * 0.001,
    );
  }
  
  /// Handle horizontal drag (pan)
  void onHorizontalDragUpdate(DragUpdateDetails details) {
    camera.viewfinder.position -= Vector2(details.delta.dx, details.delta.dy);
    _panVelocity = Vector2(details.delta.dx / 0.016, details.delta.dy / 0.016);
  }
  
  /// Zoom to a specific point
  void zoomToPoint(double zoomLevel, Offset point) {
    final clampedZoom = zoomLevel.clamp(minZoom, maxZoom);
    camera.viewfinder.zoom = clampedZoom;
  }
  
  /// Zoom in
  void zoomIn() {
    final newZoom = (camera.viewfinder.zoom * 1.2).clamp(minZoom, maxZoom);
    camera.viewfinder.zoom = newZoom;
  }
  
  /// Zoom out
  void zoomOut() {
    final newZoom = (camera.viewfinder.zoom / 1.2).clamp(minZoom, maxZoom);
    camera.viewfinder.zoom = newZoom;
  }
  
  /// Reset camera to default position and zoom
  void reset() {
    camera.viewfinder.zoom = 1.0;
    camera.viewfinder.position = Vector2.zero();
    _panVelocity = Vector2.zero();
    _zoomVelocity = 0.0;
  }
  
  /// Update camera with inertia (called each frame)
  void update(double dt) {
    // Apply pan inertia
    if (_panVelocity.length2 > 0.01) {
      camera.viewfinder.position += _panVelocity * dt;
      _panVelocity *= 0.95; // Friction
    }
    
    // Apply zoom inertia
    if (_zoomVelocity.abs() > 0.01) {
      final newZoom = (camera.viewfinder.zoom + _zoomVelocity * dt).clamp(minZoom, maxZoom);
      camera.viewfinder.zoom = newZoom;
      _zoomVelocity *= 0.95; // Friction
    }
  }
}
