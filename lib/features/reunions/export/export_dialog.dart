
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ExportScope { all, cluster, user, group }
enum ExportPeriod { currentMonth, previousMonth, customRange, allTime }

class ReunionExportSelection {
  final List<ReunionModel> reunions;
  final bool includePresence;

  const ReunionExportSelection({
    required this.reunions,
    required this.includePresence,
  });
}

class ReunionExportDialog extends StatefulWidget {
  final List<ReunionModel> allReunions;
  final List<String> availableClusters;
  final List<String> availableUsers;
  final List<String> availableGroups;

  const ReunionExportDialog({
    super.key,
    required this.allReunions,
    required this.availableClusters,
    required this.availableUsers,
    required this.availableGroups,
  });

  @override
  State<ReunionExportDialog> createState() => _ReunionExportDialogState();
}

class _ReunionExportDialogState extends State<ReunionExportDialog> {
  ExportScope _scope = ExportScope.all;
  ExportPeriod _period = ExportPeriod.currentMonth;
  String? _selectedCluster;
  String? _selectedUser;
  String? _selectedGroup;
  DateTime _customStart = DateTime.now().subtract(const Duration(days: 30));
  DateTime _customEnd = DateTime.now();
  bool _includePresence = false;

  List<ReunionModel> get _filteredReunions {
    var list = widget.allReunions;

    // Filtre par scope
    switch (_scope) {
      case ExportScope.cluster:
        if (_selectedCluster != null) {
          list = list.where((r) => r.userCluster == _selectedCluster).toList();
        }
        break;
      case ExportScope.user:
        if (_selectedUser != null) {
          list = list.where((r) => r.userEmail == _selectedUser).toList();
        }
        break;
      case ExportScope.group:
        if (_selectedGroup != null) {
          list = list.where((r) => r.groupeId == _selectedGroup).toList();
        }
        break;
      case ExportScope.all:
        break;
    }

    // Filtre par période
    switch (_period) {
      case ExportPeriod.currentMonth:
        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        list = list.where((r) => !r.date.isBefore(monthStart)).toList();
        break;
      case ExportPeriod.previousMonth:
        final now = DateTime.now();
        final monthStart = DateTime(now.year, now.month, 1);
        final prevMonthStart = DateTime(now.year, now.month - 1, 1);
        list = list.where((r) =>
            r.date.isAfter(prevMonthStart) && r.date.isBefore(monthStart)).toList();
        break;
      case ExportPeriod.customRange:
        final start = DateTime(_customStart.year, _customStart.month, _customStart.day);
        final end = DateTime(_customEnd.year, _customEnd.month, _customEnd.day, 23, 59, 59);
        list = list.where((r) => r.date.isAfter(start) && r.date.isBefore(end)).toList();
        break;
      case ExportPeriod.allTime:
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Exporter les réunions vers Excel'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Portée de l\'exportation', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<ExportScope>(
              value: _scope,
              items: ExportScope.values.map((s) => DropdownMenuItem(
                value: s,
                child: Text(_scopeLabel(s)),
              )).toList(),
              onChanged: (v) => setState(() => _scope = v!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            // Champs conditionnels selon le scope
            if (_scope == ExportScope.cluster) ...[
              DropdownButtonFormField<String>(
                value: _selectedCluster,
                items: widget.availableClusters.map((c) => DropdownMenuItem(
                  value: c, child: Text(c),
                )).toList(),
                onChanged: (v) => setState(() => _selectedCluster = v),
                decoration: const InputDecoration(labelText: 'Cluster', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],
            if (_scope == ExportScope.user) ...[
              DropdownButtonFormField<String>(
                value: _selectedUser,
                items: widget.availableUsers.map((u) => DropdownMenuItem(
                  value: u, child: Text(u),
                )).toList(),
                onChanged: (v) => setState(() => _selectedUser = v),
                decoration: const InputDecoration(labelText: 'Utilisateur (email)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],
            if (_scope == ExportScope.group) ...[
              DropdownButtonFormField<String>(
                value: _selectedGroup,
                items: widget.availableGroups.map((g) => DropdownMenuItem(
                  value: g, child: Text(g),
                )).toList(),
                onChanged: (v) => setState(() => _selectedGroup = v),
                decoration: const InputDecoration(labelText: 'Groupe', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],

            Text('Période', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<ExportPeriod>(
              value: _period,
              items: ExportPeriod.values.map((p) => DropdownMenuItem(
                value: p, child: Text(_periodLabel(p)),
              )).toList(),
              onChanged: (v) => setState(() => _period = v!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            if (_period == ExportPeriod.customRange) ...[
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _customStart,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => _customStart = picked);
                      },
                      child: Text('Du: ${DateFormat('dd/MM/yyyy').format(_customStart)}'),
                    ),
                  ),
                  const Text(' — '),
                  Expanded(
                    child: TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _customEnd,
                          firstDate: _customStart,
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => _customEnd = picked);
                      },
                      child: Text('Au: ${DateFormat('dd/MM/yyyy').format(_customEnd)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],

            CheckboxListTile(
              title: const Text('Inclure les données de présence'),
              value: _includePresence,
              onChanged: (v) => setState(() => _includePresence = v!),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _filteredReunions.isEmpty
              ? null
              : () {
                  Navigator.of(context).pop(
                    ReunionExportSelection(
                      reunions: _filteredReunions,
                      includePresence: _includePresence,
                    ),
                  );
                },
          child: Text('Exporter (${_filteredReunions.length})'),
        ),
      ],
    );
  }

  String _scopeLabel(ExportScope s) {
    switch (s) {
      case ExportScope.all: return 'Toutes les réunions';
      case ExportScope.cluster: return 'Par cluster';
      case ExportScope.user: return 'Par utilisateur';
      case ExportScope.group: return 'Par groupe';
    }
  }

  String _periodLabel(ExportPeriod p) {
    switch (p) {
      case ExportPeriod.currentMonth: return 'Mois en cours';
      case ExportPeriod.previousMonth: return 'Mois précédent';
      case ExportPeriod.customRange: return 'Plage personnalisée';
      case ExportPeriod.allTime: return 'Toutes les dates';
    }
  }
}