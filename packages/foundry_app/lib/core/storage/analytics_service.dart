/// Analytics service interface for Loop Foundry
/// 
/// This is a placeholder architecture. Connect to external analytics later.
abstract class AnalyticsService {
  void trackEvent(String eventName, [Map<String, dynamic>? properties]);
  
  void trackScreenView(String screenName);
  
  void setUserProperty(String name, String value);
}

/// In-memory implementation for development
class DevAnalyticsService implements AnalyticsService {
  final List<Map<String, dynamic>> _events = [];
  final Map<String, String> _userProperties = {};
  
  bool _enabled = true;
  
  @override
  void trackEvent(String eventName, [Map<String, dynamic>? properties]) {
    if (!_enabled) return;
    
    final event = {
      'name': eventName,
      'properties': properties ?? {},
      'timestamp': DateTime.now().toIso8601String(),
    };
    
    _events.add(event);
    
    // Log for debugging
    print('[Analytics] Event: $eventName, Properties: $properties');
  }
  
  @override
  void trackScreenView(String screenName) {
    trackEvent('screen_view', {'screen_name': screenName});
  }
  
  @override
  void setUserProperty(String name, String value) {
    _userProperties[name] = value;
    print('[Analytics] User Property: $name = $value');
  }
  
  /// Get all tracked events (for testing/debugging)
  List<Map<String, dynamic>> getEvents() => List.unmodifiable(_events);
  
  /// Clear all events (for testing)
  void clearEvents() => _events.clear();
  
  /// Enable/disable tracking
  void setEnabled(bool enabled) => _enabled = enabled;
  
  bool get isEnabled => _enabled;
}

/// Global analytics instance
AnalyticsService analytics = DevAnalyticsService();
