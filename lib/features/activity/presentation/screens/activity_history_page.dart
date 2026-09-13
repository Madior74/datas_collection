import 'package:datas_collection/features/activity/data/models/activity_type.dart';
import 'package:datas_collection/features/activity/presentation/provider/activity_provider.dart';
import 'package:datas_collection/features/activity/presentation/widgets/activity_filter_chip.dart';
import 'package:datas_collection/features/activity/presentation/widgets/activity_tile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ActivityHistoryPage extends StatefulWidget {
  const ActivityHistoryPage({super.key});

  @override
  State<ActivityHistoryPage> createState() => _ActivityHistoryPageState();
}

class _ActivityHistoryPageState extends State<ActivityHistoryPage> {
  ActivityType? _selectedType;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityProvider>().loadActivities(limit: 100);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique d\'activité'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ActivityProvider>().loadActivities(limit: 100);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres rapides
          _buildQuickFilters(),

          // Liste des activités
          Expanded(
            child: Consumer<ActivityProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.activities.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text('Erreur: ${provider.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            provider.loadActivities(limit: 100);
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.activities.isEmpty) {
                  return const Center(child: Text('Aucune activité trouvée'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: provider.activities.length,
                  itemBuilder: (context, index) {
                    return ActivityTile(
                      activity: provider.activities[index],
                      onTap: () {
                        // Navigation vers le détail si nécessaire
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          ActivityFilterChip(
            label: 'Tout',
            isSelected: _selectedType == null,
            onTap: () {
              setState(() {
                _selectedType = null;
              });
              _applyFilters();
            },
          ),
          const SizedBox(width: 8),
          ...ActivityType.values.map(
            (type) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActivityFilterChip(
                label: type.label,
                icon: type.icon,
                color: type.color,
                isSelected: _selectedType == type,
                onTap: () {
                  setState(() {
                    _selectedType = _selectedType == type ? null : type;
                  });
                  _applyFilters();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    final provider = context.read<ActivityProvider>();
    provider.filterActivities(
      activityTypes: _selectedType != null ? [_selectedType!.name] : null,
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtres avancés'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date de début'),
              subtitle: Text(
                _startDate == null
                    ? 'Non définie'
                    : _startDate!.toLocal().toString().split(' ').first,
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _startDate = date;
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date de fin'),
              subtitle: Text(
                _endDate == null
                    ? 'Non définie'
                    : _endDate!.toLocal().toString().split(' ').first,
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _endDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _endDate = date;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _startDate = null;
                _endDate = null;
              });
              _applyFilters();
              Navigator.pop(context);
            },
            child: const Text('Réinitialiser'),
          ),
          ElevatedButton(
            onPressed: () {
              _applyFilters();
              Navigator.pop(context);
            },
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }
}
