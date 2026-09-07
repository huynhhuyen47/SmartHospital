class DoctorModel {
  final String id;
  final String name;
  final String department;
  final String specialty;
  final int experienceYears;
  final String avatarUrl;
  final double consultationFee;

  DoctorModel({
    required this.id,
    required this.name,
    required this.department,
    required this.specialty,
    required this.experienceYears,
    required this.avatarUrl,
    required this.consultationFee,
  });
}
