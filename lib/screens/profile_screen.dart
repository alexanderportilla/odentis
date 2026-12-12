// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../state/odentis_controller.dart';
import '../theme/odentis_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.controller});

  final OdentisController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = controller.clinicProfile;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        Text('Perfil Profesional', style: textTheme.headlineMedium),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: OdentisColors.pureWhiteSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: OdentisColors.subtleOutline),
          ),
          child: Column(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/dentist_headshot.webp',
                  width: 92,
                  height: 92,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Text(profile.doctorName, style: textTheme.headlineMedium),
              Text(
                profile.specialty,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: OdentisColors.mutedSlateText,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: OdentisColors.tealContainer,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  profile.clinicName,
                  style: textTheme.labelLarge?.copyWith(
                    color: OdentisColors.tealPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: OdentisColors.pureWhiteSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: OdentisColors.subtleOutline),
          ),
          child: Column(
            children: [
              _ProfileInfoRow(
                icon: Icons.badge_rounded,
                label: 'Registro profesional',
                value: profile.licenseNumber,
              ),
              const Divider(color: OdentisColors.subtleOutline, height: 24),
              _ProfileInfoRow(
                icon: Icons.schedule_rounded,
                label: 'Horario de atención',
                value: profile.workingHours,
              ),
              const Divider(color: OdentisColors.subtleOutline, height: 24),
              _ProfileInfoRow(
                icon: Icons.location_on_rounded,
                label: 'Consultorio',
                value: profile.address,
              ),
              const Divider(color: OdentisColors.subtleOutline, height: 24),
              _ProfileInfoRow(
                icon: Icons.phone_rounded,
                label: 'Teléfono',
                value: profile.phone,
              ),
              const Divider(color: OdentisColors.subtleOutline, height: 24),
              _ProfileInfoRow(
                icon: Icons.email_rounded,
                label: 'Correo institucional',
                value: profile.email,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, color: OdentisColors.tealPrimary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: OdentisColors.mutedSlateText,
                ),
              ),
              Text(value, style: textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
