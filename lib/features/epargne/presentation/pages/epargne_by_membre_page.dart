import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EpargneByMembrePage extends StatefulWidget {
  final String membreId;
  const EpargneByMembrePage({super.key, required this.membreId});

  @override
  State<EpargneByMembrePage> createState() => _EpargneByMembrePageState();
}

class _EpargneByMembrePageState extends State<EpargneByMembrePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final epargneProvider = context.read<EpargneProvider>();
      await epargneProvider.loadEpargnesByMembre('cycleId', [widget.membreId]);
      if (!mounted) return;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold();
  }
}
