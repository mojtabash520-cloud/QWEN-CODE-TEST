/// Application-wide constants for Loop Foundry
class AppConstants {
  AppConstants._();

  // Game timing
  static const int ticksPerSecond = 20;
  static const Duration tickDuration = Duration(milliseconds: 50);
  static const Duration autoSaveInterval = Duration(minutes: 2);
  
  // Grid configuration
  static const int defaultGridWidth = 16;
  static const int defaultGridHeight = 12;
  static const int minGridWidth = 8;
  static const int maxGridWidth = 32;
  static const int minGridHeight = 8;
  static const int maxGridHeight = 24;
  
  // Economy
  static const int startingCoins = 500;
  static const int maxOrderSlots = 4;
  
  // Tutorial
  static const int tutorialStepCount = 4;
  
  // Storage keys
  static const String playerDataKey = 'player_data';
  static const String factoryBlueprintKey = 'factory_blueprint';
  static const String settingsKey = 'settings';
  static const String lastSessionTimeKey = 'last_session_time';
  
  // Analytics events
  static const String eventAppOpen = 'app_open';
  static const String eventTutorialStarted = 'tutorial_started';
  static const String eventTutorialCompleted = 'tutorial_completed';
  static const String eventTutorialStepStarted = 'tutorial_step_started';
  static const String eventTutorialStepCompleted = 'tutorial_step_completed';
  static const String eventMachinePlaced = 'machine_placed';
  static const String eventOrderCompleted = 'order_completed';
  static const String eventUpgradePurchased = 'upgrade_purchased';
  static const String eventFactoryValue = 'factory_value';
}
