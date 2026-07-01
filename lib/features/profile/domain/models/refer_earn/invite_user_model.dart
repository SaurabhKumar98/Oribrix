import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

class InviteUserModel extends Equatable {
  final String initials;
  final String name;
  final String subtitle;
  final String reward;
  final Color avatarColor;

  const InviteUserModel({
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.reward,
    required this.avatarColor,
  });

  @override
  List<Object?> get props => [initials, name, subtitle, reward, avatarColor];
}
