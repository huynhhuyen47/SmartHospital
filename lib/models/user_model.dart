class UserModel {
  final String uid;
  final String fullName;
  final String phone;
  final String email;
  final String cccd;
  final String bhxh;
  final String bloodType;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String emergencyContact;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.cccd,
    required this.bhxh,
    required this.bloodType,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.emergencyContact,
  });

  // factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
  //   return UserModel(
  //     uid: documentId,
  //     fullName: map['fullName'] as String?,
  //     dateOfBirth: map['dob'] as String?,
  //     cccd: map['idNumber'] as String?,
  //     phone: map['phoneNumber'] as String?,
  //     email: map['email'] as String?,
  //     // bhxh: map['username'] as String?,
  //     gender: map['gender'] as String?,
  //     bhxh: map['healthInsuranceNumber'] ?? map['bhyt'] as String?,
  //     bloodType: map['bloodType'] as String?,
  //     emergencyContact: map['emergencyContact'] as String?,
  //   );
  // }

  // Chuyển JSON từ Firebase thành Object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      fullName: json['fullName'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      cccd: json['cccd'] ?? '',
      bhxh: json['bhxh'] ?? '',
      bloodType: json['bloodType'] ?? '',
      dateOfBirth: json['dateOfBirth'] ?? '',
      gender: json['gender'] ?? 'Nữ',
      address: json['address'] ?? '',
      emergencyContact: json['emergencyContact'] ?? '',
    );
  }

  // Đóng gói Object thành JSON để lưu lên Firebase
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'cccd': cccd,
      'bhxh': bhxh,
      'bloodType': bloodType,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'address': address,
      'emergencyContact': emergencyContact,
    };
  }
}