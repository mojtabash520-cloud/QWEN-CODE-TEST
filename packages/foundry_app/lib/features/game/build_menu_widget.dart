import 'package:flutter/material.dart';
import 'package:foundry_sim/foundry_sim.dart';

/// Bottom build menu for selecting machines to place
class BuildMenuWidget extends StatelessWidget {
  final VoidCallback onBuildTap;
  final bool showBuildMenu;
  final VoidCallback onCloseMenu;
  
  const BuildMenuWidget({
    super.key,
    required this.onBuildTap,
    required this.showBuildMenu,
    required this.onCloseMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Build menu panel
        if (showBuildMenu)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Machine',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: onCloseMenu,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildMachineOption(
                        context,
                        MachineType.extractor,
                        'Extractor',
                        Icons.download,
                        Colors.orange,
                      ),
                      _buildMachineOption(
                        context,
                        MachineType.conveyor,
                        'Conveyor',
                        Icons.arrow_forward,
                        Colors.grey,
                      ),
                      _buildMachineOption(
                        context,
                        MachineType.cutter,
                        'Cutter',
                        Icons.content_cut,
                        Colors.red,
                      ),
                      _buildMachineOption(
                        context,
                        MachineType.painter,
                        'Painter',
                        Icons.palette,
                        Colors.purple,
                      ),
                      _buildMachineOption(
                        context,
                        MachineType.merger,
                        'Merger',
                        Icons.merge,
                        Colors.blue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        
        // Main action button
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(
                icon: Icons.build,
                label: 'Build',
                onTap: onBuildTap,
                isActive: !showBuildMenu,
              ),
              _buildActionButton(
                icon: Icons.upgrade,
                label: 'Upgrade',
                onTap: () {},
              ),
              _buildActionButton(
                icon: Icons.factory,
                label: 'Factory',
                onTap: () {},
              ),
              _buildActionButton(
                icon: Icons.shopping_bag,
                label: 'Shop',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildMachineOption(
    BuildContext context,
    MachineType type,
    String label,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () {
        // Handle machine selection
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected: $label')),
        );
        onCloseMenu();
      },
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
