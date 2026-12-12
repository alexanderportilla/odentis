// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:odentis_flutter/data/in_memory_odentis_repository.dart';
import 'package:odentis_flutter/main.dart';
import 'package:odentis_flutter/models/dental_models.dart';
import 'package:odentis_flutter/state/odentis_controller.dart';
import 'package:odentis_flutter/widgets/common_components.dart';

void main() {
  testWidgets('main navigation opens each primary screen', (tester) async {
    await _pumpOdentisApp(tester);

    expect(find.text('Agenda Clínica Digital'), findsOneWidget);

    await _tapNavigationItem(tester, 'Pacientes');
    expect(find.text('Pacientes e Historia'), findsOneWidget);

    await _tapNavigationItem(tester, 'Agenda');
    expect(find.text('Agenda de Citas'), findsOneWidget);

    await _tapNavigationItem(tester, 'Servicios');
    expect(find.text('Servicios y Aranceles'), findsOneWidget);

    await _tapNavigationItem(tester, 'Perfil');
    expect(find.text('Perfil Profesional'), findsOneWidget);

    await _tapNavigationItem(tester, 'Inicio');
    expect(find.text('Agenda Clínica Digital'), findsOneWidget);
  });

  testWidgets('patient form validates fields and registers a valid patient',
      (tester) async {
    final controller = await _pumpOdentisApp(tester);
    await _tapNavigationItem(tester, 'Pacientes');
    await tester.tap(find.text('Nuevo'));
    await tester.pumpAndSettle();

    expect(controller.patients, hasLength(4));
    await tester.ensureVisible(find.text('Guardar Historia Clínica'));
    await tester.tap(find.text('Guardar Historia Clínica'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ingresa un nombre de al menos 2 caracteres.'),
      findsOneWidget,
    );
    expect(find.text('Ingresa una edad entera.'), findsOneWidget);
    expect(find.text('Ingresa un teléfono válido.'), findsOneWidget);
    expect(controller.patients, hasLength(4));

    await _enterField(tester, 'Nombre completo *', 'Paciente de widget');
    await _enterField(tester, 'Edad *', '-5');
    await _enterField(tester, 'Teléfono *', '1234567890');
    await tester.ensureVisible(find.text('Guardar Historia Clínica'));
    await tester.tap(find.text('Guardar Historia Clínica'));
    await tester.pumpAndSettle();
    expect(
      find.text('La edad debe estar entre 0 y 120 años.'),
      findsOneWidget,
    );
    expect(controller.patients, hasLength(4));

    await _enterField(tester, 'Edad *', '150');
    await tester.ensureVisible(find.text('Guardar Historia Clínica'));
    await tester.tap(find.text('Guardar Historia Clínica'));
    await tester.pumpAndSettle();
    expect(
      find.text('La edad debe estar entre 0 y 120 años.'),
      findsOneWidget,
    );
    expect(controller.patients, hasLength(4));

    await _enterField(tester, 'Edad *', '32');
    await _enterField(tester, 'Correo electrónico', 'widget@example.invalid');
    await tester.ensureVisible(find.text('Guardar Historia Clínica'));
    await tester.tap(find.text('Guardar Historia Clínica'));
    await tester.pumpAndSettle();

    expect(controller.patients, hasLength(5));
    expect(controller.patients.first.fullName, 'Paciente de widget');
    expect(find.text('Paciente de widget · 32 años'), findsOneWidget);
  });

  testWidgets('agenda creates an appointment and updates its status',
      (tester) async {
    final controller = await _pumpOdentisApp(tester);
    await _tapNavigationItem(tester, 'Agenda');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await _tapLastText(tester, 'Paciente Demo 02');
    await _tapLastText(tester, 'Profilaxis y Detartraje');
    await _tapLastText(tester, 'Mañana');
    await _tapLastText(tester, '02:30 PM');
    await tester.ensureVisible(find.text('Confirmar Cita'));
    await tester.tap(find.text('Confirmar Cita'));
    await tester.pumpAndSettle();

    final appointment = controller.appointments.first;
    expect(appointment.patientName, 'Paciente Demo 02');
    expect(appointment.treatmentTitle, 'Profilaxis y Detartraje');
    expect(appointment.timeLabel, '02:30 PM');
    expect(find.text('Mañana · 02:30 PM (45 min)'), findsOneWidget);

    await tester.ensureVisible(find.text('Completar').first);
    await tester.tap(find.text('Completar').first);
    await tester.pumpAndSettle();

    expect(controller.appointments.first.status, AppointmentStatus.completed);
    await tester.drag(find.byType(ListView).last, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('Mañana · 02:30 PM (45 min)'), findsOneWidget);
    final visibleStatuses = tester
        .widgetList<StatusBadge>(find.byType(StatusBadge))
        .map((badge) => badge.status)
        .toList();
    expect(
      visibleStatuses,
      contains(AppointmentStatus.completed),
      reason: 'Rendered appointment statuses: $visibleStatuses',
    );
  });

  testWidgets('odontogram updates and renders a selected FDI tooth condition',
      (tester) async {
    final controller = await _pumpOdentisApp(tester);
    await _tapNavigationItem(tester, 'Pacientes');
    await tester.ensureVisible(find.text('Paciente Demo 02'));
    await tester.tap(find.text('Paciente Demo 02').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('36'));
    await tester.tap(find.text('36'));
    await tester.pumpAndSettle();
    expect(find.text('Pieza Dental #36'), findsOneWidget);

    await tester.tap(find.text('Caries').last);
    await tester.tap(find.text('Guardar').last);
    await tester.pumpAndSettle();

    final patient = controller.patients.firstWhere((item) => item.id == 'p_2');
    expect(patient.teeth[36]?.condition, ToothCondition.caries);

    await tester.ensureVisible(find.text('36'));
    final toothTile = find
        .ancestor(of: find.text('36'), matching: find.byType(InkWell))
        .first;
    final tileContainer =
        find.descendant(of: toothTile, matching: find.byType(Container)).first;
    final tileDecoration =
        tester.widget<Container>(tileContainer).decoration! as BoxDecoration;
    final (expectedBackground, _) = toothConditionColors(ToothCondition.caries);
    expect(tileDecoration.color, expectedBackground);
  });
}

Future<OdentisController> _pumpOdentisApp(WidgetTester tester) async {
  final controller = OdentisController(
    repository: InMemoryOdentisRepository(),
  );
  await controller.initialize();
  await tester.pumpWidget(OdentisApp(controller: controller));
  await tester.pumpAndSettle();
  addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));
  return controller;
}

Future<void> _tapNavigationItem(
  WidgetTester tester,
  String label,
) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _tapLastText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
}

Future<void> _enterField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}
