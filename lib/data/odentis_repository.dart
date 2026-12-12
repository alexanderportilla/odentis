import '../models/dental_models.dart';

abstract interface class OdentisRepository {
  Future<ClinicProfile> getClinicProfile();

  Future<List<Patient>> getPatients();

  Future<List<Appointment>> getAppointments();

  Future<List<Treatment>> getTreatments();

  Future<Patient> addPatient(Patient patient);

  Future<Patient> updatePatient(Patient patient);

  Future<Appointment> addAppointment(Appointment appointment);

  Future<Appointment> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  );

  Future<Patient> updateToothCondition({
    required String patientId,
    required int toothNumber,
    required ToothCondition condition,
    required String note,
  });
}
