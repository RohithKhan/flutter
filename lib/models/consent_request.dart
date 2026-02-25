enum ConsentStatus { pending, approved, denied }

class ConsentRequest {
  final String id;
  final String doctorName;
  final String clinicName;
  final String date;
  ConsentStatus status;

  ConsentRequest({
    required this.id,
    required this.doctorName,
    required this.clinicName,
    required this.date,
    this.status = ConsentStatus.pending,
  });

  factory ConsentRequest.fromJson(Map<String, dynamic> json) {
    return ConsentRequest(
      id: json['_id'] ?? json['id'] ?? '',
      doctorName: json['doctorName'] ?? 'Unknown Doctor',
      clinicName: json['clinicName'] ?? 'Unknown Clinic',
      date: json['date'] ?? '',
      status: _statusFromString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorName': doctorName,
      'clinicName': clinicName,
      'date': date,
      'status': status.name,
    };
  }

  static ConsentStatus _statusFromString(String? statusStr) {
    switch (statusStr?.toLowerCase()) {
      case 'approved':
      case 'granted':
        return ConsentStatus.approved;
      case 'denied':
      case 'revoked':
      case 'rejected':
        return ConsentStatus.denied;
      case 'pending':
      default:
        return ConsentStatus.pending;
    }
  }
}
