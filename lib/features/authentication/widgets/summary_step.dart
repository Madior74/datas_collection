import 'package:datas_collection/features/authentication/model/registration_data.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';

class SummaryStep extends StatelessWidget {
  final RegistrationData state;
  final bool termsAccepted;
  final bool isLoading;
  final ValueChanged<bool?> onTermsChanged;
  final VoidCallback onConfirm;
  final VoidCallback onEditStep1;
  final VoidCallback onEditStep2;
  final VoidCallback onEditStep3;

  const SummaryStep({
    super.key,
    required this.state,
    required this.termsAccepted,
    required this.isLoading,
    required this.onTermsChanged,
    required this.onConfirm,
    required this.onEditStep1,
    required this.onEditStep2,
    required this.onEditStep3,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Text(
            'Vérifiez vos informations',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: textPrimaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Assurez-vous que tout est correct avant de confirmer',
            style: TextStyle(color: textSecondaryColor, fontSize: 14),
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSummaryItem(
                  icon: Icons.person,
                  title: 'Informations personnelles',
                  value: '${state.prenom} ${state.nom}\n${state.email}',
                  onEdit: onEditStep1,
                ),
                const Divider(height: 1),
                _buildSummaryItem(
                  icon: Icons.location_on,
                  title: 'Cluster',
                  value: (state.cluster?.isEmpty ?? true)
                      ? 'Non sélectionné'
                      : state.cluster!,
                  onEdit: onEditStep2,
                ),
                const Divider(height: 1),
                _buildSummaryItem(
                  icon: Icons.work,
                  title: 'Profil',
                  value: (state.profil?.isEmpty ?? true)
                      ? 'Non sélectionné'
                      : state.profil!,
                  onEdit: onEditStep3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Checkbox(
                value: termsAccepted,
                onChanged: onTermsChanged,
                activeColor: primaryColor,
              ),
              Expanded(
                child: Text(
                  'Je confirme que les informations fournies sont correctes ',
                  style: TextStyle(color: textSecondaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading || !termsAccepted ? null : onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: successColor,
                minimumSize: const Size(double.infinity, 56),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Confirmer l\'inscription',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onEdit,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('Modifier')),
        ],
      ),
    );
  }
}
