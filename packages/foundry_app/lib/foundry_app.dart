/// Main Flutter application for Loop Foundry.

library;

import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:foundry_render/foundry_render.dart';

void main() {
  runApp(const FoundryApp());
}

/// Root widget for Loop Foundry.
class FoundryApp extends StatelessWidget {
  const FoundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loop Foundry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
      ),
      home: const GameScreen(),
    );
  }
}

/// Screen containing the Flame game.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late FoundryGame _game;

  @override
  void initState() {
    super.initState();
    _game = FoundryGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game canvas
          GameWidget(game: _game),
          
          // Top bar with controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Reset button
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        setState(() {
                          _game.resetSimulation();
                        });
                      },
                      tooltip: 'Reset Simulation',
                    ),
                    // Toggle debug overlay
                    IconButton(
                      icon: const Icon(Icons.bug_report),
                      onPressed: () {
                        setState(() {
                          _game.debugOverlay.isVisible = 
                              !_game.debugOverlay.isVisible;
                        });
                      },
                      tooltip: 'Toggle Debug',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _game.onRemove();
    super.dispose();
  }
}

