class UserModel {
  final String? uid;
  final String? fullName;
  final String? dob;
  final String? idNumber; // CCCD/Hộ chiếu
  final String? phoneNumber;
  final String? email;
  final String? username;
  final String? gender;
  final String? healthInsuranceNumber; // Mã số BHXH
  final String? bloodType;
  final String? emergencyContact;

  UserModel({
    this.uid,
    this.fullName,
    this.dob,
    this.idNumber,
    this.phoneNumber,
    this.email,
    this.username,
    this.gender,
    this.healthInsuranceNumber,
    this.bloodType,
    this.emergencyContact,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      fullName: map['fullName'] as String?,
      dob: map['dob'] as String?,
      idNumber: map['idNumber'] as String?,
      phoneNumber: map['phoneNumber'] as String?,
      email: map['email'] as String?,
      username: map['username'] as String?,
      gender: map['gender'] as String?,
      healthInsuranceNumber: map['healthInsuranceNumber'] ?? map['bhyt'] as String?,
      bloodType: map['bloodType'] as String?,
      emergencyContact: map['emergencyContact'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'dob': dob,
      'idNumber': idNumber,
      'phoneNumber': phoneNumber,
      'email': email,
      'username': username,
      'gender': gender,
      'healthInsuranceNumber': healthInsuranceNumber,
      'bloodType': bloodType,
      'emergencyContact': emergencyContact,
    };
  }

  UserModel copyWith({
    String? uid,
    String? fullName,
    String? dob,
    String? idNumber,
    String? phoneNumber,
    String? email,
    String? username,
    String? gender,
    String? healthInsuranceNumber,
    String? bloodType,
    String? emergencyContact,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      dob: dob ?? this.dob,
      idNumber: idNumber ?? this.idNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      username: username ?? this.username,
      gender: gender ?? this.gender,
      healthInsuranceNumber: healthInsuranceNumber ?? this.healthInsuranceNumber,
      bloodType: bloodType ?? this.bloodType,
      emergencyContact: emergencyContact ?? this.emergencyContact,
    );
  }
}
