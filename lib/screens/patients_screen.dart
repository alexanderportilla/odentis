// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../state/odentis_controller.dart';
import '../theme/odentis_colors.dart';
import '../widgets/common_components.dart';
import '../widgets/odontogram_card.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({
    super.key,
    required this.controller,
    required this.onNewPatientTap,
  });

  final OdentisController controller;
  final VoidCallback onNewPatientTap;

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.controller.patientSearchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = widget.controller;
    final selectedPatient = controller.selectedPatient;
    final filteredPatients = controller.filteredPatients;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pacientes e Historia', style: textTheme.headlineMedium),
                  Text(
                    '${controller.patients.length} historias clínicas activas',
                    style: textTheme.bodyMedium?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: widget.onNewPatientTap,
              style: FilledButton.styleFrom(
                backgroundColor: OdentisColors.tealPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Nuevo'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: controller.onPatientSearchChange,
          decoration: InputDecoration(
            hintText: 'Buscar por nombre, teléfono o nota...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: OdentisColors.pureWhiteSurface,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: OdentisColors.subtleOutline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: OdentisColors.tealPrimary),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final patient in filteredPatients) ...[
                SelectablePill(
                  text: patient.fullName,
                  selected: selectedPatient?.id == patient.id,
                  onTap: () => controller.onSelectPatient(patient.id),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (selectedPatient != null) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: OdentisColors.pureWhiteSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: OdentisColors.subtleOutline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${selectedPatient.fullName} · ${selectedPatient.age} años',
                        style: textTheme.titleLarge,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: OdentisColors.tealContainer,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        'RH ${selectedPatient.bloodType}',
                        style: textTheme.labelMedium?.copyWith(
                          color: OdentisColors.onTealContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_rounded,
                      size: 16,
                      color: OdentisColors.mutedSlateText,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${selectedPatient.phone} · ${selectedPatient.email}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: OdentisColors.mutedSlateText,
                        ),
                      ),
                    ),
                  ],
                ),
                if (selectedPatient.allergies.toLowerCase() !=
                    'ninguna conocida') ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: OdentisColors.amberSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: OdentisColors.amberWarning,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Alergias: ${selectedPatient.allergies}',
                            style: textTheme.labelLarge?.copyWith(
                              color: OdentisColors.amberWarning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Notas: ${selectedPatient.clinicalNotes}',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Última visita: ${selectedPatient.lastVisit}  ·  Próximo control: ${selectedPatient.nextControl}',
                  style: textTheme.labelMedium?.copyWith(
                    color: OdentisColors.tealPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OdontogramCard(
            teeth: selectedPatient.teeth,
            onUpdateTooth: (toothNumber, condition, note) {
              return controller.updateToothCondition(
                patientId: selectedPatient.id,
                toothNumber: toothNumber,
                condition: condition,
                note: note,
              );
            },
          ),
        ] else
          Text(
            'No se encontraron pacientes con ese criterio.',
            style: textTheme.bodyMedium?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
      ],
    );
  }
}
