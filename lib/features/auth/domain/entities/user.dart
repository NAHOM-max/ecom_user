class User {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
  });

  String get fullName => '$firstName $lastName';
}