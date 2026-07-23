import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/presentation/pages/ajout_credit_page.dart';
import 'package:datas_collection/features/epargne/presentation/pages/ajout_epargne_page.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';

class PresencePage extends StatefulWidget {
  final ReunionModel reunion;
  final List<MembreModel> membres;
  final bool fromCreation;

  const PresencePage({
    super.key,
    required this.reunion,
    required this.membres,
    this.fromCreation = false,
  });

  @override
  State<PresencePage> createState() => _PresencePageState();
}

class _PresencePageState extends State<PresencePage> {
  @override
  void initState() {
    super.initState();
    // Démarre l'écoute en temps réel des présences pour cette réunion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PresenceProvider>().loadPresencesForReunion(
        widget.reunion.id,
      );
    });
  }

  /// Retourne le membre correspondant à un membreId, ou null si introuvable.
  MembreModel? _membreById(String membreId) {
    try {
      return widget.membres.firstWhere((m) => m.id == membreId);
    } catch (_) {
      return null;
    }
  }

  void _finish(BuildContext context) {
    if (!mounted) return;

    if (widget.reunion.type == TypeReunion.epargne) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AjoutEpargnePage(
            membresPresents: context.read<PresenceProvider>().presents,
            groupeId: widget.reunion.groupeId,
            cycleId: widget.reunion.cycleId,
            reunionId: widget.reunion.id,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AjoutCreditPage(
            membresPresents: context.read<PresenceProvider>().presents,
            groupeId: widget.reunion.groupeId,
            cycleId: widget.reunion.cycleId,
            reunionId: widget.reunion.id,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('dd MMM yyyy').format(widget.reunion.date);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.fromCreation ? 'Enregistrer la présence' : 'Présence',
        ),
        backgroundColor: primaryColor,
        centerTitle: true,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: !widget.fromCreation,
        actions: [
          if (widget.fromCreation)
            TextButton(
              onPressed: () => _finish(context),
              child: const Text(
                'Terminer',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Consumer<PresenceProvider>(
        builder: (context, provider, _) {
          // ── Erreur ────────────────────────────────────
          if (provider.errorMessage != null && provider.presences.isEmpty) {
            return _ErrorView(
              message: provider.errorMessage!,
              onRetry: () =>
                  provider.loadPresencesForReunion(widget.reunion.id),
            );
          }

          // ── Chargement initial ───────────────────────
          if (provider.isLoading && provider.presences.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // ── Liste vide ────────────────────────────────
          if (provider.presences.isEmpty) {
            return const _EmptyView();
          }

          // ── Contenu principal ────────────────────────
          return Column(
            children: [
              if (widget.fromCreation)
                _ReunionInfoHeader(
                  type: widget.reunion.type.name,
                  date: dateLabel,
                ),
              _SummaryHeader(
                provider: provider,
                onMarkAllPresent: widget.fromCreation
                    ? () => provider.markAllPresent(
                        groupeId: widget.reunion.groupeId,
                        cycleId: widget.reunion.cycleId,
                        reunionId: widget.reunion.id,
                      )
                    : null,
              ),
              if (provider.errorMessage != null)
                _ErrorBanner(message: provider.errorMessage!),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: provider.presences.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final presence = provider.presences[index];
                    final membre = _membreById(presence.membreId);

                    return _PresenceTile(
                      presence: presence,
                      membre: membre,
                      onChanged: (value) {
                        provider.togglePresence(
                          groupeId: widget.reunion.groupeId,
                          cycleId: widget.reunion.cycleId,
                          reunionId: widget.reunion.id,
                          membreId: presence.membreId,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReunionInfoHeader extends StatelessWidget {
  final String type;
  final String date;

  const _ReunionInfoHeader({required this.type, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: primaryColor.withValues(alpha: 0.08),
      child: Row(
        children: [
          Icon(Icons.event, color: primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Réunion $type',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textPrimaryColor,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(color: textSecondaryColor, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ── En-tête résumé : taux de présence ──────────────────
class _SummaryHeader extends StatelessWidget {
  final PresenceProvider provider;
  final VoidCallback? onMarkAllPresent;

  const _SummaryHeader({required this.provider, this.onMarkAllPresent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taux = provider.tauxPresence;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${provider.presents.length} / ${provider.total} présents',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${taux.toStringAsFixed(0)} %',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: provider.total == 0 ? 0 : taux / 100,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHigh,
            ),
          ),
          if (onMarkAllPresent != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onMarkAllPresent,
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('Marquer tous présents'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ── Ligne d'un membre avec switch présent/absent ───────
class _PresenceTile extends StatelessWidget {
  final PresenceModel presence;
  final MembreModel? membre;
  final ValueChanged<bool> onChanged;

  const _PresenceTile({
    required this.presence,
    required this.membre,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final nomComplet =
        presence.prenomMembre.isNotEmpty && presence.nomMembre.isNotEmpty
        ? '${presence.prenomMembre} ${presence.nomMembre}'
        : membre != null
        ? '${membre!.prenom} ${membre!.nom}'
        : 'Membre inconnu (${presence.membreId})';

    return SwitchListTile(
      title: Text(nomComplet),
      subtitle: Text(presence.present ? 'Présent' : 'Absent'),
      value: presence.present,
      onChanged: onChanged,
      secondary: CircleAvatar(
        backgroundColor: presence.present
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.red.withValues(alpha: 0.15),
        child: Icon(
          presence.present ? Icons.check : Icons.close,
          color: presence.present ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}

/// ── Vue d'erreur plein écran (aucune donnée chargée) ───
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
            const SizedBox(height: 12),
            Text(
              'Une erreur est survenue',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ── Bannière d'erreur non bloquante (données déjà présentes) ──
class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.red.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// ── Vue liste vide ──────────────────────────────────────
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.group_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Aucune présence enregistrée',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Initialisez la liste des présences pour cette réunion.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
