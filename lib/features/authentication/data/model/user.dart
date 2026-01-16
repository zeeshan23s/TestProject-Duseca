enum PersonalityType { ie, sn, ft, pj }

class AppUser {
  final String id;
  final String username;
  final String email;

  final String? ethnicity;
  final String? gender;
  final String? relationshipStatus;

  final DateTime? birthday;

  final PersonalityType? personalityType;

  final String? highestEducation;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    this.ethnicity,
    this.gender,
    this.relationshipStatus,
    this.birthday,
    this.personalityType,
    this.highestEducation,
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] ?? map['user_id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',

      ethnicity: map['ethnicity'],
      gender: map['gender'],
      relationshipStatus: map['relationship_status'],

      birthday: map['birthday'] != null
          ? DateTime.parse(map['birthday'])
          : null,

      personalityType: map['personality_type'] != null
          ? PersonalityTypeExtension.fromString(map['personality_type'])
          : null,

      highestEducation: map['highest_education_level'],

      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,

      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'ethnicity': ethnicity,
      'gender': gender,
      'relationship_status': relationshipStatus,
      'birthday': birthday?.toIso8601String(),
      'personality_type': personalityType?.value,
      'highest_education_level': highestEducation,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? username,
    String? email,
    String? ethnicity,
    String? gender,
    String? relationshipStatus,
    DateTime? birthday,
    PersonalityType? personalityType,
    String? highestEducation,
  }) {
    return AppUser(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      ethnicity: ethnicity ?? this.ethnicity,
      gender: gender ?? this.gender,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      birthday: birthday ?? this.birthday,
      personalityType: personalityType ?? this.personalityType,
      highestEducation: highestEducation ?? this.highestEducation,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension PersonalityTypeExtension on PersonalityType {
  String get value {
    switch (this) {
      case PersonalityType.ie:
        return 'I/E';
      case PersonalityType.sn:
        return 'S/N';
      case PersonalityType.ft:
        return 'F/T';
      case PersonalityType.pj:
        return 'P/J';
    }
  }

  static PersonalityType fromString(String value) {
    switch (value) {
      case 'I/E':
        return PersonalityType.ie;
      case 'S/N':
        return PersonalityType.sn;
      case 'F/T':
        return PersonalityType.ft;
      case 'P/J':
        return PersonalityType.pj;
      default:
        throw ArgumentError('Invalid personality type: $value');
    }
  }
}
