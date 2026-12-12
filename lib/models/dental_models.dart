import 'dart:convert';

enum ToothCondition {
  healthy('Sano'),
  caries('Caries'),
  restored('Obturado'),
  endodontics('Endodoncia'),
  crownImplant('Corona / Implante'),
  missing('Ausente');

  const ToothCondition(this.label);
  final String label;
}

class ToothRecord {
  const ToothRecord({
    required this.number,
    this.condition = ToothCondition.healthy,
    this.note = '',
  });

  final int number;
  final ToothCondition condition;
  final String note;

  ToothRecord copyWith({
    int? number,
    ToothCondition? condition,
    String? note,
  }) {
    return ToothRecord(
      number: number ?? this.number,
      condition: condition ?? this.condition,
      note: note ?? this.note,
    );
  }
}

class Patient {
  Patient({
    required this.id,
    required this.fullName,
    required this.age,
    required this.phone,
    required this.email,
    required this.bloodType,
    required this.allergies,
    required this.lastVisit,
    required this.nextControl,
    required this.clinicalNotes,
    required Map<int, ToothRecord> teeth,
  }) : _teeth = Map.unmodifiable(teeth);

  final String id;
  final String fullName;
  final int age;
  final String phone;
  final String email;
  final String bloodType;
  final String allergies;
  final String lastVisit;
  final String nextControl;
  final String clinicalNotes;
  final Map<int, ToothRecord> _teeth;
  Map<int, ToothRecord> get teeth => Map.unmodifiable(_teeth);

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'age': age,
      'phone': phone,
      'email': email,
      'blood_type': bloodType,
      'allergies': allergies,
      'last_visit': lastVisit,
      'next_control': nextControl,
      'clinical_notes': clinicalNotes,
      'teeth_json': jsonEncode({
        for (final entry in teeth.entries)
          entry.key.toString(): {
            'number': entry.value.number,
            'condition': entry.value.condition.name,
            'note': entry.value.note,
          },
      }),
    };
  }

  factory Patient.fromMap(Map<String, Object?> map) {
    final teethData =
        jsonDecode(map['teeth_json']! as String) as Map<String, dynamic>;
    final teeth = teethData.map((key, value) {
      final record = Map<String, dynamic>.from(value as Map);
      return MapEntry(
        int.parse(key),
        ToothRecord(
          number: record['number'] as int,
          condition:
              ToothCondition.values.byName(record['condition'] as String),
          note: record['note'] as String,
        ),
      );
    });

    return Patient(
      id: map['id']! as String,
      fullName: map['full_name']! as String,
      age: map['age']! as int,
      phone: map['phone']! as String,
      email: map['email']! as String,
      bloodType: map['blood_type']! as String,
      allergies: map['allergies']! as String,
      lastVisit: map['last_visit']! as String,
      nextControl: map['next_control']! as String,
      clinicalNotes: map['clinical_notes']! as String,
      teeth: teeth,
    );
  }

  Patient copyWith({
    String? id,
    String? fullName,
    int? age,
    String? phone,
    String? email,
    String? bloodType,
    String? allergies,
    String? lastVisit,
    String? nextControl,
    String? clinicalNotes,
    Map<int, ToothRecord>? teeth,
  }) {
    return Patient(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      lastVisit: lastVisit ?? this.lastVisit,
      nextControl: nextControl ?? this.nextControl,
      clinicalNotes: clinicalNotes ?? this.clinicalNotes,
      teeth: teeth ?? this.teeth,
    );
  }
}

enum AppointmentStatus {
  confirmed('Confirmada'),
  waiting('En espera'),
  inProgress('En atención'),
  completed('Completada'),
  cancelled('Cancelada');

  const AppointmentStatus(this.label);
  final String label;
}

class Appointment {
  const Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.treatmentTitle,
    required this.dateLabel,
    required this.timeLabel,
    required this.durationMinutes,
    required this.status,
    this.notes = '',
  });

  final String id;
  final String patientId;
  final String patientName;
  final String treatmentTitle;
  final String dateLabel;
  final String timeLabel;
  final int durationMinutes;
  final AppointmentStatus status;
  final String notes;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'patient_id': patientId,
      'patient_name': patientName,
      'treatment_title': treatmentTitle,
      'date_label': dateLabel,
      'time_label': timeLabel,
      'duration_minutes': durationMinutes,
      'status': status.name,
      'notes': notes,
    };
  }

  factory Appointment.fromMap(Map<String, Object?> map) {
    return Appointment(
      id: map['id']! as String,
      patientId: map['patient_id']! as String,
      patientName: map['patient_name']! as String,
      treatmentTitle: map['treatment_title']! as String,
      dateLabel: map['date_label']! as String,
      timeLabel: map['time_label']! as String,
      durationMinutes: map['duration_minutes']! as int,
      status: AppointmentStatus.values.byName(map['status']! as String),
      notes: map['notes']! as String,
    );
  }

  Appointment copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? treatmentTitle,
    String? dateLabel,
    String? timeLabel,
    int? durationMinutes,
    AppointmentStatus? status,
    String? notes,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      treatmentTitle: treatmentTitle ?? this.treatmentTitle,
      dateLabel: dateLabel ?? this.dateLabel,
      timeLabel: timeLabel ?? this.timeLabel,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class Treatment {
  const Treatment({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.durationMinutes,
    required this.priceFormatted,
    required this.iconAsset,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final int durationMinutes;
  final String priceFormatted;
  final String iconAsset;
}

class ClinicProfile {
  const ClinicProfile({
    required this.doctorName,
    required this.specialty,
    required this.clinicName,
    required this.licenseNumber,
    required this.phone,
    required this.email,
    required this.workingHours,
    required this.address,
  });

  final String doctorName;
  final String specialty;
  final String clinicName;
  final String licenseNumber;
  final String phone;
  final String email;
  final String workingHours;
  final String address;
}

class DentalAnatomy {
  DentalAnatomy._();

  static const List<int> fdiUpperRight = [18, 17, 16, 15, 14, 13, 12, 11];
  static const List<int> fdiUpperLeft = [21, 22, 23, 24, 25, 26, 27, 28];
  static const List<int> fdiLowerRight = [48, 47, 46, 45, 44, 43, 42, 41];
  static const List<int> fdiLowerLeft = [31, 32, 33, 34, 35, 36, 37, 38];
  static const List<int> allFdiTeeth = [
    ...fdiUpperRight,
    ...fdiUpperLeft,
    ...fdiLowerRight,
    ...fdiLowerLeft,
  ];

  static Map<int, ToothRecord> buildDefaultTeeth([
    Map<int, ToothRecord> overrides = const {},
  ]) {
    return {
      for (final number in allFdiTeeth)
        number: overrides[number] ??
            ToothRecord(number: number, condition: ToothCondition.healthy),
    };
  }
}
