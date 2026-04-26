import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  const UserProfileEntity({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.favoriteTeams,
    required this.walletBalance,
    this.avatarBytes,
  });

  final String name;
  final String email;
  final String avatarUrl;
  final List<String> favoriteTeams;
  final double walletBalance;
  final Uint8List? avatarBytes;

  UserProfileEntity copyWith({
    String? name,
    String? email,
    String? avatarUrl,
    List<String>? favoriteTeams,
    double? walletBalance,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
  }) {
    return UserProfileEntity(
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      favoriteTeams: favoriteTeams ?? this.favoriteTeams,
      walletBalance: walletBalance ?? this.walletBalance,
      avatarBytes: clearAvatar ? null : (avatarBytes ?? this.avatarBytes),
    );
  }

  @override
  List<Object?> get props => [
    name,
    email,
    avatarUrl,
    favoriteTeams,
    walletBalance,
    avatarBytes,
  ];
}
