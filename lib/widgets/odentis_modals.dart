// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../theme/odentis_colors.dart';
import 'common_components.dart';

Future<void> showNewAppointmentSheet({
  required BuildContext context,
  required List<Patient> patients,
  required List<Treatment> treatments,
  required Future<void> Function({
    required String patientId,
    required String treatmentTitle,
    required String dateLabel,
    required String timeLabel,
    required int durationMinutes,
    required String notes,
  }) onCreate,
}) async {
  Patient? selectedPatient = patients.firstOrNull;
  Treatment? selectedTreatment = treatments.firstOrNull;
  String selectedDate = 'Hoy';
  String selectedTime = '11:30 AM';
  final notesController = TextEditingController();

  const dateOptions = ['Hoy', 'Mañana', 'Pasado mañana'];
  const timeOptions = [
    '09:00 AM',
    '10:30 AM',
    '11:30 AM',
    '02:30 PM',
    '04:00 PM',
  ];

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OdentisColors.pureWhiteSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final textTheme = Theme.of(context).textTheme;
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Nueva Cita Odontológica',
                      style: textTheme.headlineMedium),
                  const SizedBox(height: 14),
                  Text(
                    'Paciente',
                    style: textTheme.labelLarge?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: patients.map((patient) {
                      return SelectablePill(
                        text: patient.fullName,
                        selected: selectedPatient?.id == patient.id,
                        onTap: () => setState(() => selectedPatient = patient),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Tratamiento',
                    style: textTheme.labelLarge?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: treatments.map((treatment) {
                      return SelectablePill(
                        text: treatment.title,
                        selected: selectedTreatment?.id == treatment.id,
                        onTap: () =>
                            setState(() => selectedTreatment = treatment),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Fecha',
                    style: textTheme.labelLarge?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: dateOptions.map((date) {
                      return SelectablePill(
                        text: date,
                        selected: selectedDate == date,
                        onTap: () => setState(() => selectedDate = date),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Hora',
                    style: textTheme.labelLarge?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: timeOptions.map((time) {
                      return SelectablePill(
                        text: time,
                        selected: selectedTime == time,
                        onTap: () => setState(() => selectedTime = time),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notas clínicas',
                      hintText: 'Motivo o indicaciones previas...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: OdentisColors.tealPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed:
                          selectedPatient == null || selectedTreatment == null
                              ? null
                              : () async {
                                  await onCreate(
                                    patientId: selectedPatient!.id,
                                    treatmentTitle: selectedTreatment!.title,
                                    dateLabel: selectedDate,
                                    timeLabel: selectedTime,
                                    durationMinutes:
                                        selectedTreatment!.durationMinutes,
                                    notes: notesController.text.trim(),
                                  );
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                },
                      child: Text(
                        'Confirmar Cita',
                        style: textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showNewPatientSheet({
  required BuildContext context,
  required Future<void> Function({
    required String fullName,
    required int age,
    required String phone,
    required String email,
    required String allergies,
    required String clinicalNotes,
  }) onCreate,
}) async {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final allergiesController = TextEditingController();
  final notesController = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: OdentisColors.pureWhiteSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Registrar Paciente',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nameController,
                  validator: validatePatientFullName,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 35,
                      child: TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        validator: validatePatientAge,
                        decoration: const InputDecoration(
                          labelText: 'Edad *',
                          counterText: '',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 65,
                      child: TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        validator: validatePatientPhone,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: validatePatientEmail,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: allergiesController,
                  decoration: const InputDecoration(
                    labelText: 'Alergias / Antecedentes',
                    hintText: 'Ej. Penicilina, látex, hipertensión...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Motivo inicial',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: OdentisColors.tealPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await onCreate(
                        fullName: nameController.text.trim(),
                        age: int.parse(ageController.text.trim()),
                        phone: phoneController.text.trim(),
                        email: emailController.text.trim(),
                        allergies: allergiesController.text.trim(),
                        clinicalNotes: notesController.text.trim(),
                      );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(
                      'Guardar Historia Clínica',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

}

String? validatePatientFullName(String? value) {
  if ((value ?? '').trim().length < 2) {
    return 'Ingresa un nombre de al menos 2 caracteres.';
  }
  return null;
}

String? validatePatientAge(String? value) {
  final age = int.tryParse((value ?? '').trim());
  if (age == null) return 'Ingresa una edad entera.';
  if (age < 0 || age > 120) return 'La edad debe estar entre 0 y 120 años.';
  return null;
}

String? validatePatientPhone(String? value) {
  final phone = (value ?? '').trim();
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (phone.isEmpty || !RegExp(r'^[+()\d\s-]+$').hasMatch(phone)) {
    return 'Ingresa un teléfono válido.';
  }
  if (digits.length < 7 || digits.length > 15) {
    return 'El teléfono debe tener entre 7 y 15 dígitos.';
  }
  return null;
}

String? validatePatientEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return null;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Ingresa un correo electrónico válido.';
  }
  return null;
}
