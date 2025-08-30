class Profile {
  final String id;
  final String userId;
  final String fullName;
  final String? bio; // bio và address có thể null
  final String? address;
  final String userEmail;
  final String userPhoneNumber;

  Profile({
    required this.id,
    required this.userId,
    required this.fullName,
    this.bio,
    this.address,
    required this.userEmail,
    required this.userPhoneNumber,
  });

  // Factory constructor để tạo một đối tượng Profile từ JSON
  factory Profile.fromJson(Map<String, dynamic> json) {
    // Trích xuất thông tin user từ object lồng nhau 'userId'
    final userJson = json['userId'] ?? {};

    return Profile(
      id: json['_id'],
      userId: userJson['_id'],
      fullName: json['fullName'],
      bio: json['bio'],
      address: json['address'],
      userEmail: userJson['email'] ?? 'No email',
      userPhoneNumber: userJson['phonenumber'] ?? 'No phone number',
    );
  }
}