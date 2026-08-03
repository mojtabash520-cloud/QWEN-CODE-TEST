import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:foundry_render/foundry_render.dart';
import '../../core/constants/app_constants.dart';
import '../economy/currency/economy_provider.dart';
import 'hud_widget.dart';
import 'build_menu_widget.dart';

/// Main game screen containing the Flame game widget and UI overlays
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  FoundryGame? _game;
  bool _showBuildMenu = false;
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
  }
  
  void _initializeGame() {
    _game = FoundryGame(
      onOrderCompleted: _onOrderCompleted,
      onProduction: _onProduction,
    );
  }
  
  void _onOrderCompleted(int reward) {
    if (!mounted) return;
    ref.read(economyProvider.notifier).addCoins(reward, 'Order completed');
  }
  
  void _onProduction(int amount) {
    // Track production rate for HUD
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game view
          if (_game != null) _game!.widget(),
          
          // Top HUD
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: HudWidget(),
          ),
          
          // Bottom menu
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: BuildMenuWidget(
              onBuildTap: () => setState(() => _showBuildMenu = !_showBuildMenu),
              showBuildMenu: _showBuildMenu,
              onCloseMenu: () => setState(() => _showBuildMenu = false),
            ),
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    _game?.dispose();
    super.dispose();
  }
}
