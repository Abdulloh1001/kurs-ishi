import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:my_app/features/profile/domain/usecases/update_favorites_usecase.dart';
import 'package:my_app/features/profile/presentation/cubit/profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getProfileUseCase, this._updateFavoritesUseCase)
    : super(const ProfileState());

  final GetProfileUseCase _getProfileUseCase;
  final UpdateFavoritesUseCase _updateFavoritesUseCase;

  Uint8List? _pendingAvatar;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final fetched = await _getProfileUseCase();
      final profile = _pendingAvatar != null
          ? fetched.copyWith(avatarBytes: _pendingAvatar)
          : fetched;
      emit(state.copyWith(status: ProfileStatus.success, profile: profile));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          error: 'Failed to load profile: $e',
        ),
      );
    }
  }

  Future<void> toggleFavoriteTeam(String team) async {
    final profile = state.profile;
    if (profile == null) {
      return;
    }
    final teams = List<String>.from(profile.favoriteTeams);
    if (teams.contains(team)) {
      teams.remove(team);
    } else {
      teams.add(team);
    }
    await _updateFavoritesUseCase(teams);
    await load();
  }

  void updateAvatar(Uint8List bytes) {
    _pendingAvatar = bytes;
    final profile = state.profile;
    if (profile != null) {
      emit(state.copyWith(profile: profile.copyWith(avatarBytes: bytes)));
    }
  }

  void removeAvatar() {
    _pendingAvatar = null;
    final profile = state.profile;
    if (profile != null) {
      emit(
        state.copyWith(profile: profile.copyWith(clearAvatar: true)),
      );
    }
  }
}
