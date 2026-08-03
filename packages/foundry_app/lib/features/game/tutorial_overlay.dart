import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tutorial overlay for first-time user experience
class TutorialOverlay extends ConsumerStatefulWidget {
  const TutorialOverlay({super.key});

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> {
  int _currentStep = 0;
  bool _isVisible = true;
  
  final List<TutorialStep> _steps = [
    TutorialStep(
      title: 'Build Your First Extractor',
      description: 'Tap the Build button and select the Extractor machine to start production.',
      icon: Icons.download,
      targetAction: 'build_extractor',
    ),
    TutorialStep(
      title: 'Connect a Conveyor',
      description: 'Place a Conveyor belt next to your Extractor to transport items.',
      icon: Icons.arrow_forward,
      targetAction: 'place_conveyor',
    ),
    TutorialStep(
      title: 'Deliver Your First Product',
      description: 'Complete the production line by adding a Delivery point.',
      icon: Icons.local_shipping,
      targetAction: 'complete_line',
    ),
    TutorialStep(
      title: 'Upgrade Your Factory',
      description: 'Use earned coins to upgrade machines and increase production!',
      icon: Icons.upgrade,
      targetAction: 'upgrade',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (!_isVisible || _currentStep >= _steps.length) {
      return const SizedBox.shrink();
    }
    
    final step = _steps[_currentStep];
    
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Container(
          color: Colors.black.withOpacity(0.7),
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        step.icon,
                        size: 48,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Step indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _steps.length,
                        (index) => Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentStep
                                ? Colors.blue
                                : Colors.grey[300],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Title
                    Text(
                      step.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    
                    // Description
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    
                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () => setState(() => _isVisible = false),
                          child: const Text('Skip'),
                        ),
                        ElevatedButton(
                          onPressed: _nextStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            _currentStep == _steps.length - 1
                                ? 'Start Playing'
                                : 'Next',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    } else {
      setState(() => _isVisible = false);
    }
  }
}

/// Tutorial step data model
class TutorialStep {
  final String title;
  final String description;
  final IconData icon;
  final String targetAction;
  
  const TutorialStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.targetAction,
  });
}
