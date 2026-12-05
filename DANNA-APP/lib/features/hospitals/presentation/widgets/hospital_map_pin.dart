// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../core/models/hospital.dart';
import '../../../../core/theme/app_colors.dart';

/// Map pin shared by Explore and the full-screen map. Colour is driven by the
/// reported availability: teal for available, gold for limited, grey when the
/// hospital has not reported availability.
class HospitalMapPin extends StatelessWidget {
  const HospitalMapPin({
    super.key,
    required this.hospital,
    this.selected = false,
  });

  final HospitalSummary hospital;
  final bool selected;

  Color get _color {
    if (selected) return AppColors.navy;
    return switch (hospital.availability) {
      HospitalAvailability.available => AppColors.primary,
      HospitalAvailability.limited => AppColors.warning,
      HospitalAvailability.unknown => AppColors.gray500,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: selected ? 42 : 38,
          height: selected ? 42 : 38,
          decoration: BoxDecoration(
            color: _color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            Icons.local_hospital_rounded,
            color: Colors.white,
            size: selected ? 23 : 20,
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -2),
          child: Icon(Icons.arrow_drop_down_rounded, color: _color, size: 18),
        ),
      ],
    );
  }
}

/// Accurate user position dot: a navy core, white ring and a soft cyan halo.
class UserMapDot extends StatelessWidget {
  const UserMapDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.navy,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.32),
              blurRadius: 0,
              spreadRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}
