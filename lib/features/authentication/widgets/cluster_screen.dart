// ── Constants ─────────────────────────────────────
import 'package:datas_collection/features/authentication/controller/auth_controller.dart';
import 'package:datas_collection/features/authentication/widgets/profile_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// const List<String> kClusters = [
//   'Kaffrine',
//   'Koungheul',
//   'Kédougou',
//   'Saraya',
//   'Tambacounda',
//   'Kolda',
//   'Oussouye',
// ];

// class Step2ClusterScreen extends ConsumerStatefulWidget {
//   const Step2ClusterScreen({super.key});

//   @override
//   ConsumerState<Step2ClusterScreen> createState() => _Step2ClusterScreenState();
// }

// class _Step2ClusterScreenState extends ConsumerState<Step2ClusterScreen> {
//   final _formKey = GlobalKey<FormState>();
//   String? _selectedCluster;

//   void _onNext() {
//     if (!_formKey.currentState!.validate()) return;

//     ref
//         .read(registrationControllerProvider.notifier)
//         .updateCluster(_selectedCluster!);

//     Navigator.of(
//       context,
//     ).push(MaterialPageRoute(builder: (_) => const Step3ProfileScreen()));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Étape 2/3 — Cluster')),
//       body: Form(
//         key: _formKey,
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Text(
//                 'Sélectionnez votre cluster *',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),

//               // ── DROPDOWN ──────────────────────────
//               DropdownButtonFormField<String>(
//                 style: const TextStyle(fontSize: 16),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 4,
//                 ),
//                 initialValue: _selectedCluster,
//                 decoration: InputDecoration(
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   labelText: 'Cluster *',
//                   prefixIcon: Icon(Icons.location_on),
//                   border: OutlineInputBorder(),
//                 ),
//                 hint: const Text('Choisissez un cluster'),
//                 items: kClusters.map((cluster) {
//                   return DropdownMenuItem(value: cluster, child: Text(cluster));
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     print('Cluster sélectionné: $value');
//                     value != null ? _selectedCluster = value : null;
//                     print('Cluster mis à jour: $_selectedCluster');
//                   });
//                 },
//                 validator: (v) =>
//                     v == null ? 'Veuillez choisir un cluster' : null,
//               ),
//               const Spacer(),

//               // ── BOUTONS NAVIGATION ────────────────
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: const Text('← Retour'),
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: _onNext,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.deepPurple,
//                       ),
//                       child: const Text(
//                         'Suivant →',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// ── Widget pour RegisterScreen (PageView + Provider) ─────────────
const List<String> kClusters = [
  'Kaffrine',
  'Koungheul',
  'Kédougou',
  'Saraya',
  'Tambacounda',
  'Kolda',
  'Oussouye',
];

class ClusterScreen extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String selectedCluster;
  final ValueChanged<String> onClusterSelected;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const ClusterScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.selectedCluster,
    required this.onClusterSelected,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<ClusterScreen> createState() => _ClusterScreenState();
}

class _ClusterScreenState extends State<ClusterScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _cluster;

  @override
  void initState() {
    super.initState();
    _cluster = widget.selectedCluster.isEmpty ? null : widget.selectedCluster;
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    widget.onClusterSelected(_cluster!);
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sélection du cluster',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.firstName} ${widget.lastName} · ${widget.email}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: kClusters.contains(_cluster) ? _cluster : null,
              decoration: const InputDecoration(
                labelText: 'Cluster *',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
              hint: const Text('Choisissez un cluster'),
              items: kClusters
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _cluster = v),
              validator: (v) =>
                  v == null ? 'Veuillez choisir un cluster' : null,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onBack,
                    child: const Text('← Retour'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: const Text(
                      'Suivant →',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
