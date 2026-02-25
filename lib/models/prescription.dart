class Medicine {
  final String name;
  final String dosage;
  final String instructions;

  Medicine({
    required this.name,
    required this.dosage,
    required this.instructions,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      instructions: json['instructions'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'dosage': dosage, 'instructions': instructions};
  }
}

class Prescription {
  final String id;
  final String date;
  final String clinicName;
  final String doctorName;
  final List<Medicine> medicines;

  Prescription({
    required this.id,
    required this.date,
    required this.clinicName,
    required this.doctorName,
    required this.medicines,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    var list = json['medicines'] as List? ?? [];
    List<Medicine> medicineList = list
        .map((i) => Medicine.fromJson(i))
        .toList();

    return Prescription(
      id: json['_id'] ?? json['id'] ?? '',
      date: json['date'] ?? '',
      clinicName: json['clinicName'] ?? 'Unknown Clinic',
      doctorName: json['doctorName'] ?? 'Unknown Doctor',
      medicines: medicineList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'clinicName': clinicName,
      'doctorName': doctorName,
      'medicines': medicines.map((m) => m.toJson()).toList(),
    };
  }
}
