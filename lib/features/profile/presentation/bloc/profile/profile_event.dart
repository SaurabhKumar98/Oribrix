import 'dart:io';

import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileInitialLoaded extends ProfileEvent {
  const ProfileInitialLoaded();
}

class UpdateProfileDetails extends ProfileEvent {
  final String name;
  final String email;

  const UpdateProfileDetails({required this.name, required this.email});

  @override
  List<Object?> get props => [name, email];
}

class UpdateProfilePicture extends ProfileEvent {
  final File image;

  const UpdateProfilePicture(this.image);

  @override
  List<Object?> get props => [image];
}
