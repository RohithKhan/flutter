class MedicalHistory {
  final String id;
  final String date;
  final String clinicName;
  final String diagnosis;
  final String medicineSummary;

  MedicalHistory({
    required this.id,
    required this.date,
    required this.clinicName,
    required this.diagnosis,
    required this.medicineSummary,
  });

  factory MedicalHistory.fromJson(Map<String, dynamic> json) {
    return MedicalHistory(
      id: json['_id'] ?? json['id'] ?? '',
      date: json['date'] ?? '',
      clinicName: json['clinicName'] ?? 'Unknown Clinic',
      diagnosis: json['diagnosis'] ?? 'Unknown Diagnosis',
      medicineSummary: json['medicineSummary'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'clinicName': clinicName,
      'diagnosis': diagnosis,
      'medicineSummary': medicineSummary,
    };
  }
}
