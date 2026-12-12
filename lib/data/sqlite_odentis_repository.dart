import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/dental_models.dart';
import 'in_memory_odentis_repository.dart';
import 'odentis_repository.dart';

class SqliteOdentisRepository implements OdentisRepository {
  SqliteOdentisRepository({String? databasePath})
      : _databasePath = databasePath;

  static const String databaseName = 'odentis.db';

  final String? _databasePath;
  final InMemoryOdentisRepository _demoRepository = InMemoryOdentisRepository();
  Future<Database>? _databaseFuture;

  Future<Database> get _database => _databaseFuture ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final path = _databasePath ?? join(await getDatabasesPath(), databaseName);
    final database = await openDatabase(
      path,
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
    );
    await _seedEmptyTables(database);
    return database;
  }

  Future<void> _createSchema(Database database, int version) async {
    await database.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        age INTEGER NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        blood_type TEXT NOT NULL,
        allergies TEXT NOT NULL,
        last_visit TEXT NOT NULL,
        next_control TEXT NOT NULL,
        clinical_notes TEXT NOT NULL,
        teeth_json TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        treatment_title TEXT NOT NULL,
        date_label TEXT NOT NULL,
        time_label TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        status TEXT NOT NULL,
        notes TEXT NOT NULL,
        FOREIGN KEY (patient_id) REFERENCES patients (id)
      )
    ''');
    await database.execute('''
      CREATE TABLE treatments (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        price_formatted TEXT NOT NULL,
        icon_asset TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedEmptyTables(Database database) async {
    await database.transaction((transaction) async {
      final patients = await transaction.query('patients', columns: ['id']);
      if (patients.isEmpty) {
        final demoPatients = await _demoRepository.getPatients();
        final batch = transaction.batch();
        for (final patient in demoPatients) {
          batch.insert('patients', patient.toMap());
        }
        await batch.commit(noResult: true);
      }

      final treatments = await transaction.query('treatments', columns: ['id']);
      if (treatments.isEmpty) {
        final demoTreatments = await _demoRepository.getTreatments();
        final batch = transaction.batch();
        for (final treatment in demoTreatments) {
          batch.insert('treatments', {
            'id': treatment.id,
            'title': treatment.title,
            'category': treatment.category,
            'description': treatment.description,
            'duration_minutes': treatment.durationMinutes,
            'price_formatted': treatment.priceFormatted,
            'icon_asset': treatment.iconAsset,
          });
        }
        await batch.commit(noResult: true);
      }

      final appointments =
          await transaction.query('appointments', columns: ['id']);
      if (appointments.isEmpty) {
        final patientRows =
            await transaction.query('patients', columns: ['id']);
        final patientIds =
            patientRows.map((row) => row['id']! as String).toSet();
        final demoAppointments = await _demoRepository.getAppointments();
        final batch = transaction.batch();
        for (final appointment in demoAppointments) {
          if (patientIds.contains(appointment.patientId)) {
            batch.insert('appointments', _appointmentToMap(appointment));
          }
        }
        await batch.commit(noResult: true);
      }
    });
  }

  @override
  Future<ClinicProfile> getClinicProfile() =>
      _demoRepository.getClinicProfile();

  @override
  Future<List<Patient>> getPatients() async {
    final rows = await (await _database).query('patients', orderBy: 'rowid');
    return rows.map(Patient.fromMap).toList(growable: false);
  }

  @override
  Future<List<Appointment>> getAppointments() async {
    final rows = await (await _database).rawQuery('''
      SELECT appointments.*, patients.full_name AS patient_name
      FROM appointments
      INNER JOIN patients ON patients.id = appointments.patient_id
      ORDER BY appointments.rowid
    ''');
    return rows.map(Appointment.fromMap).toList(growable: false);
  }

  @override
  Future<List<Treatment>> getTreatments() async {
    final rows = await (await _database).query('treatments', orderBy: 'rowid');
    return rows
        .map(
          (row) => Treatment(
            id: row['id']! as String,
            title: row['title']! as String,
            category: row['category']! as String,
            description: row['description']! as String,
            durationMinutes: row['duration_minutes']! as int,
            priceFormatted: row['price_formatted']! as String,
            iconAsset: row['icon_asset']! as String,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<Patient> addPatient(Patient patient) async {
    await (await _database).insert('patients', patient.toMap());
    return patient;
  }

  @override
  Future<Patient> updatePatient(Patient patient) async {
    final updatedRows = await (await _database).update(
      'patients',
      patient.toMap(),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
    if (updatedRows == 0) {
      throw StateError('Patient ${patient.id} was not found.');
    }
    return patient;
  }

  @override
  Future<Appointment> addAppointment(Appointment appointment) async {
    await (await _database)
        .insert('appointments', _appointmentToMap(appointment));
    return appointment;
  }

  @override
  Future<Appointment> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    final database = await _database;
    final updatedRows = await database.update(
      'appointments',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [appointmentId],
    );
    if (updatedRows == 0) {
      throw StateError('Appointment $appointmentId was not found.');
    }
    final rows = await database.rawQuery(
      '''
      SELECT appointments.*, patients.full_name AS patient_name
      FROM appointments
      INNER JOIN patients ON patients.id = appointments.patient_id
      WHERE appointments.id = ?
      LIMIT 1
      ''',
      [appointmentId],
    );
    return Appointment.fromMap(rows.single);
  }

  @override
  Future<Patient> updateToothCondition({
    required String patientId,
    required int toothNumber,
    required ToothCondition condition,
    required String note,
  }) async {
    final database = await _database;
    return database.transaction((transaction) async {
      final rows = await transaction.query(
        'patients',
        where: 'id = ?',
        whereArgs: [patientId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('Patient $patientId was not found.');

      final patient = Patient.fromMap(rows.single);
      final updatedTeeth = Map<int, ToothRecord>.from(patient.teeth)
        ..[toothNumber] = ToothRecord(
          number: toothNumber,
          condition: condition,
          note: note,
        );
      final updatedPatient = patient.copyWith(teeth: updatedTeeth);
      await transaction.update(
        'patients',
        updatedPatient.toMap(),
        where: 'id = ?',
        whereArgs: [patientId],
      );
      return updatedPatient;
    });
  }

  Future<void> close() async {
    final databaseFuture = _databaseFuture;
    if (databaseFuture == null) return;
    final database = await databaseFuture;
    await database.close();
    _databaseFuture = null;
  }

  Map<String, Object?> _appointmentToMap(Appointment appointment) {
    final map = appointment.toMap();
    map.remove('patient_name');
    return map;
  }
}
