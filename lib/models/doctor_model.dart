class DoctorModel {
  final String id;
  final String name;
  final String department;
  final String clinicRoom;
  final int experienceYears;
  final String avatarUrl;
  final double consultationFee;

  DoctorModel({
    required this.id,
    required this.name,
    required this.department,
    required this.clinicRoom,
    required this.experienceYears,
    required this.avatarUrl,
    required this.consultationFee,
  });

  factory DoctorModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorModel(
      id: id,
      name: map['name'] ?? '',
      department: map['department'] ?? '',
      clinicRoom: map['clinicRoom'] ?? '',
      experienceYears: (map['experienceYears'] ?? 0) as int,
      avatarUrl: map['avatarUrl'] ?? '',
      consultationFee: (map['consultationFee'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'department': department,
      'clinicRoom': clinicRoom,
      'experienceYears': experienceYears,
      'avatarUrl': avatarUrl,
      'consultationFee': consultationFee,
    };
  }
}