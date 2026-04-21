import 'package:flutter/material.dart';

class AvatarOption {
  final String id;
  final IconData icon;
  final List<Color> colors;
  const AvatarOption(this.id, this.icon, this.colors);
}

const List<AvatarOption> kAvatarOptions = [
  AvatarOption('av_1',  Icons.person_rounded,                [Color(0xFF6C63FF), Color(0xFF9B59B6)]),
  AvatarOption('av_2',  Icons.face_rounded,                  [Color(0xFF00D9FF), Color(0xFF0097A7)]),
  AvatarOption('av_3',  Icons.smart_toy_rounded,             [Color(0xFFFF6B6B), Color(0xFFEE5A24)]),
  AvatarOption('av_4',  Icons.psychology_rounded,            [Color(0xFF00E676), Color(0xFF26A69A)]),
  AvatarOption('av_5',  Icons.self_improvement_rounded,      [Color(0xFFFFD32A), Color(0xFFFF9F43)]),
  AvatarOption('av_6',  Icons.sports_esports_rounded,        [Color(0xFFFF4081), Color(0xFF7B2FFF)]),
  AvatarOption('av_7',  Icons.rocket_launch_rounded,         [Color(0xFF00B0FF), Color(0xFF6C63FF)]),
  AvatarOption('av_8',  Icons.local_fire_department_rounded, [Color(0xFFFF5722), Color(0xFFFF9800)]),
  AvatarOption('av_9',  Icons.star_rounded,                  [Color(0xFFFFD700), Color(0xFFFFA000)]),
  AvatarOption('av_10', Icons.bolt_rounded,                  [Color(0xFFE040FB), Color(0xFF00BCD4)]),
  AvatarOption('av_11', Icons.forest_rounded,                [Color(0xFF66BB6A), Color(0xFF2E7D32)]),
  AvatarOption('av_12', Icons.music_note_rounded,            [Color(0xFFEC407A), Color(0xFFAD1457)]),
];
