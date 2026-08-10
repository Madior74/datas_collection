import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/presence/presentation/pages/ajout_presence_page.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewReunionPage extends StatefulWidget {
  final String groupeId;
  final String nomGroupe;
  final String cycleId;
  final DateTime dateCreationGroupe;

  const NewReunionPage({
    Key? key,
    required this.groupeId,
    required this.cycleId,
    required this.nomGroupe,
    required this.dateCreationGroupe,
  }) : super(key: key);

  @override
  State<NewReunionPage> createState() => _NewReunionPageState();
}

class _NewReunionPageState extends State<NewReunionPage> {
  final List<String> reponses = ['Oui', 'Non'];
  bool? selectedS4t;
  bool? selectedPrm;
  bool? selectedEduFin;
  bool? selectedAGR;
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _lieuController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TypeReunion _selectedType = TypeReunion.epargne;
  bool _isSubmitting = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      if (userProvider.userData == null) {
        userProvider.loadUserData();
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final provider = context.read<ReunionProvider>();
      final reunion = await provider.createReunion(
        reponseS4T: selectedS4t ?? false,
        reponsePRM: selectedPrm ?? false,
        reponseEduFin: selectedEduFin ?? false,
        reponseAGR: selectedAGR ?? false,
        cycleId: widget.cycleId,
        groupeId: widget.groupeId,
        dateCreationGroupe: widget.dateCreationGroupe,
        nomGroupe: widget.nomGroupe,
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        type: _selectedType,
      );

      if (reunion != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réunion créée — enregistrez maintenant la présence'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AjoutPresencePage(groupeId: widget.groupeId, reunion: reunion),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Erreur lors de la création',
            ),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    if (userProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nouvelle Réunion')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Réunion'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isSubmitting)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Planifier une réunion',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Organisez votre prochaine session de travail communautaire',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              SectionCard(
                icon: Icons.category,
                title: 'Type de réunion',
                color: primaryColor,
                children: [
                  DropdownButtonFormField<TypeReunion>(
                    value: _selectedType,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Sélectionner le type *',
                      prefixIcon: const Icon(Icons.category),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF6366F1),
                          width: 1.5,
                        ),
                      ),
                    ),
                    items: TypeReunion.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(
                              type == TypeReunion.epargne
                                  ? Icons.savings
                                  : Icons.credit_card,
                              size: 20,
                              color: type == TypeReunion.epargne
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF6366F1),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              type == TypeReunion.epargne
                                  ? 'Épargne'
                                  : 'Crédit',
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedType = value);
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Veuillez sélectionner un type';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SectionCard(
                icon: Icons.calendar_today,
                title: 'Date de la réunion',
                color: secondaryColor,
                children: [
                  InkWell(
                    onTap: () => _selectDate(context),
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date *',
                        prefixIcon: const Icon(Icons.calendar_today),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF10B981),
                            width: 1.5,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedDate == null
                                ? 'Sélectionnez une date'
                                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                            style: const TextStyle(fontSize: 15),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: Color(0xFF6B7280),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SectionCard(
                icon: Icons.description,
                title: 'Description',
                color: const Color(0xFF8B5CF6),
                children: [
                  MyTextfield(
                    controller: _descriptionController,
                    icon: Icons.description,
                    labelText: 'Description (optionnelle)',
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SectionCard(
                icon: Icons.model_training,
                title: 'Formation du groupe',
                color: const Color(0xFF3B82F6),
                children: [
                  _buildDropdown(
                    'Le groupe est-il formé sur les standards de S4T ?',
                    selectedS4t,
                    (value) => setState(() => selectedS4t = value),
                  ),
                  const SizedBox(height: 15),
                  _buildDropdown(
                    'Le groupe est-il formé sur la PRM ?',
                    selectedPrm,
                    (value) => setState(() => selectedPrm = value),
                  ),
                  const SizedBox(height: 15),
                  _buildDropdown(
                    'Le groupe est-il formé sur l\'éducation Financière ?',
                    selectedEduFin,
                    (value) => setState(() => selectedEduFin = value),
                  ),
                  const SizedBox(height: 15),
                  _buildDropdown(
                    'Le groupe est-il formé sur les AGR ?',
                    selectedAGR,
                    (value) => setState(() => selectedAGR = value),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Créer la réunion',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String labelText,
    bool? currentValue,
    ValueChanged<bool?> onChanged,
  ) {
    return DropdownButtonFormField<bool>(
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: const TextStyle(
          fontSize: 13,
          color: Color.fromARGB(255, 29, 30, 31),
        ),
        prefixIcon: Icon(
          Icons.model_training,
          size: 20,
          color: const Color(0xFF94A3B8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        errorStyle: const TextStyle(fontSize: 11, color: Color(0xFFEF4444)),
      ),
      initialValue: currentValue,
      items: [
        DropdownMenuItem<bool>(value: true, child: Text('Oui')),
        DropdownMenuItem<bool>(value: false, child: Text('Non')),
      ],
      onChanged: onChanged,
      validator: (value) {
        if (value == null) {
          return 'Veuillez sélectionner une Réponse';
        }
        return null;
      },
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _lieuController.dispose();
    super.dispose();
  }
}
