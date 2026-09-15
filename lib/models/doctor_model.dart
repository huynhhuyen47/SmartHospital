class DoctorModel {
  final String id;
  final String name;
  final String department;
  final String specialty;
  final String degree; // học vị: BSCK II, Ths.BS
  final String clinicRoom; // Phòng khám
  final int experienceYears;
  final String avatarUrl;
  final double consultationFee;

  DoctorModel({
    required this.id,
    required this.name,
    required this.department,
    required this.specialty,
    required this.degree,
    required this.clinicRoom,
    required this.experienceYears,
    required this.avatarUrl,
    required this.consultationFee,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      department: json['department'] ?? '',
      specialty: json['specialty'] ?? '',
      degree: json['degree'] ?? '',
      clinicRoom: json['clinicRoom'] ?? '',
      experienceYears: json['experienceYears'] ?? 0,
      avatarUrl: json['avatarUrl'] ?? '',
      consultationFee: (json['consultationFee'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'department': department,
      'specialty': specialty,
      'degree': degree,
      'clinicRoom': clinicRoom,
      'experienceYears': experienceYears,
      'avatarUrl': avatarUrl,
      'consultationFee': consultationFee,
    };
  }
}