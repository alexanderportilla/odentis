import '../models/dental_models.dart';
import 'odentis_repository.dart';

class InMemoryOdentisRepository implements OdentisRepository {
  InMemoryOdentisRepository()
      : _patients = _initialPatients(),
        _appointments = List.of(_initialAppointments());

  final List<Patient> _patients;
  final List<Appointment> _appointments;

  static const ClinicProfile _clinicProfile = ClinicProfile(
    doctorName: 'Dra. Demo Odentis',
    specialty: 'Odontología Estética y Rehabilitación Oral',
    clinicName: 'Clínica Demo Odentis',
    licenseNumber: 'DEMO-00000',
    phone: '+00 000 000 0000',
    email: 'clinica@example.invalid',
    workingHours: 'Lun – Vie: 8:00 AM – 6:00 PM · Sáb: 8:30 AM – 1:00 PM',
    address: 'Dirección ficticia de demostración',
  );

  static const List<Treatment> _treatments = [
    Treatment(
      id: 't_consult',
      title: 'Valoración y Diagnóstico',
      category: 'Diagnóstico',
      description:
          'Examen clínico integral, odontograma digital y plan de tratamiento personalizado.',
      durationMinutes: 30,
      priceFormatted: '\$65.000',
      iconAsset: 'assets/images/icon_consultation.webp',
    ),
    Treatment(
      id: 't_cleaning',
      title: 'Profilaxis y Detartraje',
      category: 'Preventiva',
      description:
          'Limpieza ultrasónica profunda, eliminación de placa y pulido dental con flúor.',
      durationMinutes: 45,
      priceFormatted: '\$120.000',
      iconAsset: 'assets/images/icon_cleaning.webp',
    ),
    Treatment(
      id: 't_braces',
      title: 'Ortodoncia Invisible / Brackets',
      category: 'Ortodoncia',
      description:
          'Control mensual, ajuste de arcos o alineadores transparentes de alta precisión.',
      durationMinutes: 40,
      priceFormatted: '\$180.000',
      iconAsset: 'assets/images/icon_braces.webp',
    ),
    Treatment(
      id: 't_endo',
      title: 'Endodoncia Mecanizada',
      category: 'Endodoncia',
      description:
          'Tratamiento de conductos con localizador apical y sellado termoplástico.',
      durationMinutes: 60,
      priceFormatted: '\$420.000',
      iconAsset: 'assets/images/icon_endodontia.webp',
    ),
    Treatment(
      id: 't_implant',
      title: 'Implantología Dental',
      category: 'Rehabilitación',
      description:
          'Implante de titanio biocompatible con guía quirúrgica y corona estética.',
      durationMinutes: 75,
      priceFormatted: '\$2.400.000',
      iconAsset: 'assets/images/icon_implant.webp',
    ),
    Treatment(
      id: 't_surgery',
      title: 'Cirugía Oral y Cordales',
      category: 'Cirugía',
      description:
          'Exodoncia atraumática de terceros molares con manejo indoloro postoperatorio.',
      durationMinutes: 50,
      priceFormatted: '\$350.000',
      iconAsset: 'assets/images/icon_surgery.webp',
    ),
  ];

  static List<Patient> _initialPatients() => [
        Patient(
          id: 'p_1',
          fullName: 'Paciente Demo 01',
          age: 29,
          phone: '0000000001',
          email: 'paciente01@example.invalid',
          bloodType: 'O+',
          allergies: 'Ninguna conocida',
          lastVisit: '18 Nov 2026',
          nextControl: 'Hoy · 09:30 AM',
          clinicalNotes:
              'DEMO: nota clínica ficticia para pruebas; no usar en atención real.',
          teeth: DentalAnatomy.buildDefaultTeeth({
            16: const ToothRecord(
              number: 16,
              condition: ToothCondition.caries,
              note: 'DEMO: condición ficticia',
            ),
            26: const ToothRecord(
              number: 26,
              condition: ToothCondition.restored,
              note: 'DEMO: condición ficticia',
            ),
            18: const ToothRecord(
              number: 18,
              condition: ToothCondition.missing,
              note: 'DEMO: condición ficticia',
            ),
          }),
        ),
        Patient(
          id: 'p_2',
          fullName: 'Paciente Demo 02',
          age: 42,
          phone: '0000000002',
          email: 'paciente02@example.invalid',
          bloodType: 'A+',
          allergies: 'Penicilina',
          lastVisit: '02 Dic 2026',
          nextControl: 'Hoy · 10:30 AM',
          clinicalNotes:
              'DEMO: nota clínica ficticia para pruebas; no usar en atención real.',
          teeth: DentalAnatomy.buildDefaultTeeth({
            36: const ToothRecord(
              number: 36,
              condition: ToothCondition.endodontics,
              note: 'DEMO: condición ficticia',
            ),
            46: const ToothRecord(
              number: 46,
              condition: ToothCondition.crownImplant,
              note: 'DEMO: condición ficticia',
            ),
            24: const ToothRecord(
              number: 24,
              condition: ToothCondition.restored,
              note: 'DEMO: condición ficticia',
            ),
          }),
        ),
        Patient(
          id: 'p_3',
          fullName: 'Paciente Demo 03',
          age: 24,
          phone: '0000000003',
          email: 'paciente03@example.invalid',
          bloodType: 'B+',
          allergies: 'Látex (usar guantes nitrilo)',
          lastVisit: '20 Oct 2026',
          nextControl: 'Hoy · 02:00 PM',
          clinicalNotes:
              'DEMO: nota clínica ficticia para pruebas; no usar en atención real.',
          teeth: DentalAnatomy.buildDefaultTeeth({
            11: const ToothRecord(
              number: 11,
              condition: ToothCondition.restored,
              note: 'DEMO: condición ficticia',
            ),
          }),
        ),
        Patient(
          id: 'p_4',
          fullName: 'Paciente Demo 04',
          age: 35,
          phone: '0000000004',
          email: 'paciente04@example.invalid',
          bloodType: 'O-',
          allergies: 'Ninguna conocida',
          lastVisit: '09 Dic 2026',
          nextControl: 'Mañana · 09:00 AM',
          clinicalNotes:
              'DEMO: nota clínica ficticia para pruebas; no usar en atención real.',
          teeth: DentalAnatomy.buildDefaultTeeth({
            45: const ToothRecord(
              number: 45,
              condition: ToothCondition.crownImplant,
              note: 'DEMO: condición ficticia',
            ),
            38: const ToothRecord(
              number: 38,
              condition: ToothCondition.missing,
              note: 'DEMO: condición ficticia',
            ),
            48: const ToothRecord(
              number: 48,
              condition: ToothCondition.missing,
              note: 'DEMO: condición ficticia',
            ),
          }),
        ),
      ];

  static List<Appointment> _initialAppointments() => const [
        Appointment(
          id: 'a_1',
          patientId: 'p_1',
          patientName: 'Paciente Demo 01',
          treatmentTitle: 'Ortodoncia Invisible / Brackets',
          dateLabel: 'Hoy',
          timeLabel: '09:30 AM',
          durationMinutes: 40,
          status: AppointmentStatus.confirmed,
          notes: 'DEMO: nota de cita ficticia.',
        ),
        Appointment(
          id: 'a_2',
          patientId: 'p_2',
          patientName: 'Paciente Demo 02',
          treatmentTitle: 'Endodoncia Mecanizada',
          dateLabel: 'Hoy',
          timeLabel: '10:30 AM',
          durationMinutes: 60,
          status: AppointmentStatus.waiting,
          notes: 'DEMO: nota de cita ficticia.',
        ),
        Appointment(
          id: 'a_3',
          patientId: 'p_3',
          patientName: 'Paciente Demo 03',
          treatmentTitle: 'Profilaxis y Detartraje',
          dateLabel: 'Hoy',
          timeLabel: '02:00 PM',
          durationMinutes: 45,
          status: AppointmentStatus.confirmed,
          notes: 'DEMO: nota de cita ficticia.',
        ),
        Appointment(
          id: 'a_4',
          patientId: 'p_4',
          patientName: 'Paciente Demo 04',
          treatmentTitle: 'Implantología Dental',
          dateLabel: 'Mañana',
          timeLabel: '09:00 AM',
          durationMinutes: 45,
          status: AppointmentStatus.confirmed,
          notes: 'DEMO: nota de cita ficticia.',
        ),
        Appointment(
          id: 'a_5',
          patientId: 'p_1',
          patientName: 'Paciente Demo 01',
          treatmentTitle: 'Profilaxis y Detartraje',
          dateLabel: 'Ayer',
          timeLabel: '04:00 PM',
          durationMinutes: 45,
          status: AppointmentStatus.completed,
          notes: 'DEMO: nota de cita ficticia.',
        ),
      ];

  @override
  Future<ClinicProfile> getClinicProfile() async => _clinicProfile;

  @override
  Future<List<Patient>> getPatients() async => List.unmodifiable(_patients);

  @override
  Future<List<Appointment>> getAppointments() async =>
      List.unmodifiable(_appointments);

  @override
  Future<List<Treatment>> getTreatments() async =>
      List.unmodifiable(_treatments);

  @override
  Future<Patient> addPatient(Patient patient) async {
    if (_patients.any((existing) => existing.id == patient.id)) {
      throw StateError('Patient ${patient.id} already exists.');
    }
    _patients.insert(0, patient);
    return patient;
  }

  @override
  Future<Patient> updatePatient(Patient patient) async {
    final index = _patients.indexWhere((existing) => existing.id == patient.id);
    if (index < 0) throw StateError('Patient ${patient.id} was not found.');
    _patients[index] = patient;
    return patient;
  }

  @override
  Future<Appointment> addAppointment(Appointment appointment) async {
    if (_appointments.any((existing) => existing.id == appointment.id)) {
      throw StateError('Appointment ${appointment.id} already exists.');
    }
    _appointments.insert(0, appointment);
    return appointment;
  }

  @override
  Future<Appointment> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    final index = _appointments
        .indexWhere((appointment) => appointment.id == appointmentId);
    if (index < 0) {
      throw StateError('Appointment $appointmentId was not found.');
    }
    final updated = _appointments[index].copyWith(status: status);
    _appointments[index] = updated;
    return updated;
  }

  @override
  Future<Patient> updateToothCondition({
    required String patientId,
    required int toothNumber,
    required ToothCondition condition,
    required String note,
  }) async {
    final index = _patients.indexWhere((patient) => patient.id == patientId);
    if (index < 0) throw StateError('Patient $patientId was not found.');

    final patient = _patients[index];
    final updatedTeeth = Map<int, ToothRecord>.from(patient.teeth)
      ..[toothNumber] = ToothRecord(
        number: toothNumber,
        condition: condition,
        note: note,
      );
    final updatedPatient = patient.copyWith(teeth: updatedTeeth);
    _patients[index] = updatedPatient;
    return updatedPatient;
  }
}
