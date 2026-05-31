import 'package:flutter/material.dart';

class ClusterStep extends StatelessWidget {
  final String? selectedCluster;
  final Function(String) onClusterSelected;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const ClusterStep({
    super.key,
    required this.selectedCluster,
    required this.onClusterSelected,
    required this.onNext,
    required this.onBack,
  });

  final List<Map<String, dynamic>> clusters = const [
    {'name': 'Kaffrine', 'icon': Icons.location_city, 'color': Color(0xFF6366F1)},
    {'name': 'Koungheul', 'icon': Icons.forest, 'color': Color(0xFF10B981)},
    {'name': 'Kedougou', 'icon': Icons.terrain, 'color': Color(0xFFF59E0B)},
    {'name': 'Saraya', 'icon': Icons.water_drop, 'color': Color(0xFF3B82F6)},
    {'name': 'Tambacounda', 'icon': Icons.landscape, 'color': Color(0xFF8B5CF6)},
    {'name': 'Kolda', 'icon': Icons.grass, 'color': Color(0xFFEC4899)},
    {'name': 'Oussouye', 'icon': Icons.beach_access, 'color': Color(0xFF06B6D4)},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Select Your Cluster',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose the region where you\'ll be working',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 32),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: clusters.length,
                  itemBuilder: (context, index) {
                    final cluster = clusters[index];
                    final isSelected = selectedCluster == cluster['name'];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (cluster['color'] as Color).withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? cluster['color'] as Color
                              : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isSelected
                                ? (cluster['color'] as Color).withOpacity(0.3)
                                : Colors.black.withOpacity(0.03),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: InkWell(
                        onTap: () => onClusterSelected(cluster['name']),
                        borderRadius: BorderRadius.circular(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              cluster['icon'] as IconData,
                              size: 40,
                              color: isSelected
                                  ? cluster['color'] as Color
                                  : Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              cluster['name'],
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                fontSize: 16,
                                color: isSelected
                                    ? cluster['color'] as Color
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onBack,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: selectedCluster != null ? onNext : null,
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}