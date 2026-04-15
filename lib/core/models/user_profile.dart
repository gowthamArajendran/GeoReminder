class UserProfile {
  const UserProfile({
    required this.name,
    required this.mobile,
    required this.year,
  });

  final String name;
  final String mobile;
  final int year;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'mobile': mobile,
      'year': year,
    };
  }

  static UserProfile fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] as String,
      mobile: map['mobile'] as String,
      year: map['year'] as int,
    );
  }
}
