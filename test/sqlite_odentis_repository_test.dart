import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:odentis_flutter/data/sqlite_odentis_repository.dart';
import 'package:odentis_flutter/models/dental_models.dart';
import 'package:odentis_flutter/state/odentis_controller.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory temporaryDirectory;
  late String databasePath;
  late List<SqliteOdentisRepository> repositories;
  late List<OdentisController> controllers;

  setUp(() async {
    temporaryDirectory =
        await Directory.systemTemp.createTemp('odentis_sqlite_test_');
    databasePath = join(temporaryDirectory.path, 'odentis.db');
    repositories = [];
    controllers = [];
  });

  tearDown(() async {
    for (final controller in controllers) {
      controller.dispose();
    }
    for (final repository in repositories) {
      await repository.close();
    }
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('creates schema and seeds demo records in a new database', () async {
    final repository = SqliteOdentisRepository(databasePath: databasePath);
    repositories.add(repository);
    final controller = OdentisController(repository: repository);
    controllers.add(controller);

    await controller.initialize();

    expect(controller.patients, hasLength(4));
    expect(controller.appointments, hasLength(5));
    expect(controller.treatments, hasLength(6));
    expect(controller.patients.first.teeth, hasLength(32));
  });

  test('persists patient, appointment, status, and tooth changes on reopen',
      () async {
    final firstRepository = SqliteOdentisRepository(databasePath: databasePath);
    repositories.add(firstRepository);
    final firstController = OdentisController(repository: firstRepository);
    controllers.add(firstController);
    await firstController.initialize();

    await firstController.addPatient(
      fullName: 'Paciente SQLite',
      age: 38,
      phone: '1234567890',
      email: 'sqlite@example.invalid',
      allergies: '',
      clinicalNotes: 'Registro de prueba persistente.',
    );
    final addedPatient = firstController.patients.first;

    await firstController.addAppointment(
      patientId: 'p_1',
      treatmentTitle: 'Valoración y Diagnóstico',
      dateLabel: 'Mañana',
      timeLabel: '03:30 PM',
      durationMinutes: 30,
      notes: 'Cita SQLite persistente.',
    );
    final addedAppointment = firstController.appointments.first;
    await firstController.updateAppointmentStatus(
      addedAppointment.id,
      AppointmentStatus.completed,
    );
    await firstController.updateToothCondition(
      patientId: 'p_1',
      toothNumber: 41,
      condition: ToothCondition.restored,
      note: 'Actualización SQLite persistente.',
    );
    controllers.remove(firstController);
    firstController.dispose();
    await firstRepository.close();

    final secondRepository =
        SqliteOdentisRepository(databasePath: databasePath);
    repositories.add(secondRepository);
    final secondController = OdentisController(repository: secondRepository);
    controllers.add(secondController);
    await secondController.initialize();

    final persistedPatient = secondController.patients
        .firstWhere((patient) => patient.id == addedPatient.id);
    final persistedAppointment = secondController.appointments
        .firstWhere((appointment) => appointment.id == addedAppointment.id);
    final persistedOriginalPatient =
        secondController.patients.firstWhere((patient) => patient.id == 'p_1');

    expect(persistedPatient.fullName, 'Paciente SQLite');
    expect(persistedAppointment.status, AppointmentStatus.completed);
    expect(
      persistedOriginalPatient.teeth[41]?.condition,
      ToothCondition.restored,
    );
    expect(
      persistedOriginalPatient.teeth[41]?.note,
      'Actualización SQLite persistente.',
    );
  });
}
