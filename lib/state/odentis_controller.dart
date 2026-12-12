import 'package:flutter/foundation.dart';

import '../data/odentis_repository.dart';
import '../models/dental_models.dart';

class OdentisController extends ChangeNotifier {
  OdentisController({required OdentisRepository repository})
      : _repository = repository;

  final OdentisRepository _repository;
  List<Patient> _patients = [];
  List<Appointment> _appointments = [];
  List<Treatment> _treatments = [];
  late ClinicProfile _clinicProfile;
  bool _isInitialized = false;
  String _patientSearchQuery = '';
  AppointmentStatus? _selectedAppointmentFilter;
  String? _selectedPatientId = 'p_1';
  int _idCounter = 100;

  ClinicProfile get clinicProfile => _clinicProfile;
  List<Treatment> get treatments => List.unmodifiable(_treatments);
  List<Patient> get patients => List.unmodifiable(_patients);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  String get patientSearchQuery => _patientSearchQuery;
  AppointmentStatus? get selectedAppointmentFilter =>
      _selectedAppointmentFilter;
  String? get selectedPatientId => _selectedPatientId;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _clinicProfile = await _repository.getClinicProfile();
    _patients = await _repository.getPatients();
    _appointments = await _repository.getAppointments();
    _treatments = await _repository.getTreatments();
    _isInitialized = true;
    notifyListeners();
  }

  List<Appointment> get todayAppointments => _appointments
      .where(
        (a) => a.dateLabel == 'Hoy' && a.status != AppointmentStatus.cancelled,
      )
      .toList();

  List<Appointment> get filteredAppointments {
    if (_selectedAppointmentFilter == null) return appointments;
    return _appointments
        .where((a) => a.status == _selectedAppointmentFilter)
        .toList();
  }

  List<Patient> get filteredPatients {
    final q = _patientSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return patients;
    return _patients.where((p) {
      return p.fullName.toLowerCase().contains(q) ||
          p.phone.contains(q) ||
          p.clinicalNotes.toLowerCase().contains(q);
    }).toList();
  }

  Patient? get selectedPatient {
    if (_patients.isEmpty) return null;
    for (final patient in _patients) {
      if (patient.id == _selectedPatientId) return patient;
    }
    return _patients.first;
  }

  void onPatientSearchChange(String query) {
    _patientSearchQuery = query;
    notifyListeners();
  }

  void onAppointmentFilterChange(AppointmentStatus? status) {
    _selectedAppointmentFilter = status;
    notifyListeners();
  }

  void onSelectPatient(String patientId) {
    _selectedPatientId = patientId;
    notifyListeners();
  }

  Future<void> addAppointment({
    required String patientId,
    required String treatmentTitle,
    required String dateLabel,
    required String timeLabel,
    required int durationMinutes,
    required String notes,
  }) async {
    _ensureInitialized();
    final patientName = _patients
            .where((p) => p.id == patientId)
            .map((p) => p.fullName)
            .firstOrNull ??
        'Paciente';

    _idCounter++;
    final newAppointment = Appointment(
      id: 'a_$_idCounter',
      patientId: patientId,
      patientName: patientName,
      treatmentTitle: treatmentTitle,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      durationMinutes: durationMinutes,
      status: AppointmentStatus.confirmed,
      notes: notes,
    );
    final savedAppointment = await _repository.addAppointment(newAppointment);
    _appointments = [savedAppointment, ..._appointments];
    notifyListeners();
  }

  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    _ensureInitialized();
    final updated =
        await _repository.updateAppointmentStatus(appointmentId, status);
    _appointments = _appointments
        .map((appointment) =>
            appointment.id == updated.id ? updated : appointment)
        .toList();
    notifyListeners();
  }

  Future<void> addPatient({
    required String fullName,
    required int age,
    required String phone,
    required String email,
    required String allergies,
    required String clinicalNotes,
  }) async {
    _ensureInitialized();
    _idCounter++;
    final newPatient = Patient(
      id: 'p_$_idCounter',
      fullName: fullName,
      age: age,
      phone: phone,
      email: email.trim().isEmpty ? 'sin-correo@example.invalid' : email.trim(),
      bloodType: 'O+',
      allergies:
          allergies.trim().isEmpty ? 'Ninguna conocida' : allergies.trim(),
      lastVisit: 'Hoy',
      nextControl: 'Por programar',
      clinicalNotes: clinicalNotes.trim().isEmpty
          ? 'Paciente nuevo ingresado a historia clínica.'
          : clinicalNotes.trim(),
      teeth: DentalAnatomy.buildDefaultTeeth(),
    );
    final savedPatient = await _repository.addPatient(newPatient);
    _patients = [savedPatient, ..._patients];
    _selectedPatientId = savedPatient.id;
    notifyListeners();
  }

  Future<void> updatePatient(Patient patient) async {
    _ensureInitialized();
    final savedPatient = await _repository.updatePatient(patient);
    _patients = _patients
        .map((existing) =>
            existing.id == savedPatient.id ? savedPatient : existing)
        .toList();
    notifyListeners();
  }

  Future<void> updateToothCondition({
    required String patientId,
    required int toothNumber,
    required ToothCondition condition,
    required String note,
  }) async {
    _ensureInitialized();
    final savedPatient = await _repository.updateToothCondition(
      patientId: patientId,
      toothNumber: toothNumber,
      condition: condition,
      note: note,
    );
    _patients = _patients
        .map(
            (patient) => patient.id == savedPatient.id ? savedPatient : patient)
        .toList();
    notifyListeners();
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('OdentisController must be initialized before use.');
    }
  }
}
