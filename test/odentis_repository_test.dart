import 'package:flutter_test/flutter_test.dart';
import 'package:odentis_flutter/data/in_memory_odentis_repository.dart';
import 'package:odentis_flutter/data/odentis_repository.dart';
import 'package:odentis_flutter/models/dental_models.dart';
import 'package:odentis_flutter/state/odentis_controller.dart';
import 'package:odentis_flutter/widgets/odentis_modals.dart';

void main() {
  test('FDI odontogram has 32 teeth', () {
    expect(DentalAnatomy.allFdiTeeth.length, 32);
  });

  test('Patient teeth map cannot be mutated externally', () async {
    final repository = InMemoryOdentisRepository();
    final patient = (await repository.getPatients()).first;

    expect(
      () => patient.teeth.remove(11),
      throwsUnsupportedError,
    );
    expect(
      () => patient.teeth[11] = const ToothRecord(number: 11),
      throwsUnsupportedError,
    );
    expect(patient.teeth, hasLength(32));
  });

  test('Patient form validators reject invalid values', () {
    expect(validatePatientFullName('  '), isNotNull);
    expect(validatePatientFullName('A'), isNotNull);
    expect(validatePatientFullName('Demo Patient'), isNull);

    expect(validatePatientAge(null), isNotNull);
    expect(validatePatientAge(''), isNotNull);
    expect(validatePatientAge('1.5'), isNotNull);
    expect(validatePatientAge('-1'), isNotNull);
    expect(validatePatientAge('121'), isNotNull);
    expect(validatePatientAge('0'), isNull);
    expect(validatePatientAge('120'), isNull);

    expect(validatePatientPhone('abc'), isNotNull);
    expect(validatePatientPhone('123456'), isNotNull);
    expect(validatePatientPhone('123 456 7890'), isNull);
    expect(validatePatientPhone('+1 (234) 567-8901'), isNull);

    expect(validatePatientEmail(''), isNull);
    expect(validatePatientEmail('not-an-email'), isNotNull);
    expect(validatePatientEmail('person@example.com'), isNull);
  });

  test('Controller adds appointment and updates status', () async {
    final repository = InMemoryOdentisRepository();
    final controller = OdentisController(repository: repository);
    await controller.initialize();
    final initialCount = controller.appointments.length;

    await controller.addAppointment(
      patientId: 'p_1',
      treatmentTitle: 'Valoración y Diagnóstico',
      dateLabel: 'Hoy',
      timeLabel: '03:00 PM',
      durationMinutes: 30,
      notes: 'Control de prueba',
    );

    expect(controller.appointments.length, initialCount + 1);
    final created = controller.appointments.first;
    expect(created.status, AppointmentStatus.confirmed);

    await controller.updateAppointmentStatus(
      created.id,
      AppointmentStatus.completed,
    );
    expect(controller.appointments.first.status, AppointmentStatus.completed);
    expect(
      (await repository.getAppointments()).first.status,
      AppointmentStatus.completed,
    );
    controller.dispose();
  });

  test('Controller updates tooth condition in patient odontogram', () async {
    final controller = OdentisController(
      repository: InMemoryOdentisRepository(),
    );
    await controller.initialize();
    await controller.updateToothCondition(
      patientId: 'p_1',
      toothNumber: 11,
      condition: ToothCondition.restored,
      note: 'Resina estética',
    );

    final patient = controller.patients.firstWhere((p) => p.id == 'p_1');
    expect(patient.teeth[11]?.condition, ToothCondition.restored);
    expect(patient.teeth[11]?.note, 'Resina estética');
    controller.dispose();
  });

  test('Controller persists new patients through the repository contract',
      () async {
    final InMemoryOdentisRepository inMemoryRepository =
        InMemoryOdentisRepository();
    final OdentisRepository repository = inMemoryRepository;
    final controller = OdentisController(repository: repository);
    await controller.initialize();

    await controller.addPatient(
      fullName: 'Paciente de prueba',
      age: 30,
      phone: '1234567890',
      email: 'test@example.invalid',
      allergies: '',
      clinicalNotes: '',
    );

    final patientInController = controller.patients.first;
    final patientInRepository = (await inMemoryRepository.getPatients()).first;
    expect(patientInController.id, patientInRepository.id);
    expect(patientInRepository.fullName, 'Paciente de prueba');
    controller.dispose();
  });

  test('Controller persists tooth updates through the repository contract',
      () async {
    final InMemoryOdentisRepository inMemoryRepository =
        InMemoryOdentisRepository();
    final OdentisRepository repository = inMemoryRepository;
    final controller = OdentisController(repository: repository);
    await controller.initialize();

    await controller.updateToothCondition(
      patientId: 'p_1',
      toothNumber: 11,
      condition: ToothCondition.restored,
      note: 'Persistida desde el controlador',
    );

    final patientInController =
        controller.patients.firstWhere((patient) => patient.id == 'p_1');
    final patientInRepository = (await inMemoryRepository.getPatients())
        .firstWhere((patient) => patient.id == 'p_1');
    expect(patientInController.teeth[11]?.condition, ToothCondition.restored);
    expect(
      patientInRepository.teeth[11]?.note,
      'Persistida desde el controlador',
    );
    controller.dispose();
  });
}
