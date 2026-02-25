enum AppointmentStatus { waiting, inProgress, completed }

class Appointment {
  final String id;
  final String clinicName;
  final String doctorName;
  final String date;
  final String time;
  final int tokenNumber;
  final AppointmentStatus status;
  final double distanceKm;
  final bool isAvailableForBooking;

  Appointment({
    required this.id,
    required this.clinicName,
    required this.doctorName,
    required this.date,
    required this.time,
    required this.tokenNumber,
    required this.status,
    required this.distanceKm,
    this.isAvailableForBooking = false,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['_id'] ?? json['id'] ?? '',
      clinicName: json['clinicName'] ?? 'Unknown Clinic',
      doctorName: json['doctorName'] ?? 'Unknown Doctor',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      tokenNumber: json['tokenNumber'] ?? 0,
      status: _statusFromString(json['status']),
      distanceKm: (json['distanceKm'] ?? json['distance'] ?? 0.0).toDouble(),
      isAvailableForBooking: json['isAvailableForBooking'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clinicName': clinicName,
      'doctorName': doctorName,
      'date': date,
      'time': time,
      'tokenNumber': tokenNumber,
      'status': status.name,
      'distanceKm': distanceKm,
      'isAvailableForBooking': isAvailableForBooking,
    };
  }

  static AppointmentStatus _statusFromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'inprogress':
      case 'serving':
        return AppointmentStatus.inProgress;
      case 'completed':
        return AppointmentStatus.completed;
      case 'waiting':
      default:
        return AppointmentStatus.waiting;
    }
  }
}
