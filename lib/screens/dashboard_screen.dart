// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../state/odentis_controller.dart';
import '../theme/odentis_colors.dart';
import '../widgets/common_components.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNewAppointmentTap,
    required this.onNavigateToAgenda,
    required this.onNavigateToTreatments,
  });

  final OdentisController controller;
  final VoidCallback onNewAppointmentTap;
  final VoidCallback onNavigateToAgenda;
  final VoidCallback onNavigateToTreatments;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = controller.clinicProfile;
    final todayAppointments = controller.todayAppointments;
    final completedCount = controller.appointments
        .where((a) => a.status == AppointmentStatus.completed)
        .length;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/odentis_logo_color.webp',
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Hola, ${profile.doctorName}',
                    style: textTheme.headlineMedium,
                  ),
                  Text(
                    profile.clinicName,
                    style: textTheme.bodyMedium?.copyWith(
                      color: OdentisColors.mutedSlateText,
                    ),
                  ),
                ],
              ),
            ),
            ClipOval(
              child: Image.asset(
                'assets/images/dentist_headshot.webp',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/clinic_hero_banner.jpg',
                  fit: BoxFit.cover,
                ),
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xE6095256),
                        Color(0x990D7377),
                        Color(0x33000000),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          'Agenda Clínica Digital',
                          style: textTheme.labelMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${todayAppointments.length} citas programadas hoy',
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: onNewAppointmentTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: OdentisColors.tealPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text(
                              'Agendar Cita',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: 'Citas hoy',
                value: '${todayAppointments.length}',
                icon: Icons.calendar_today_rounded,
                accentColor: OdentisColors.tealPrimary,
                containerColor: OdentisColors.tealContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                label: 'Pacientes',
                value: '${controller.patients.length}',
                icon: Icons.people_rounded,
                accentColor: OdentisColors.skyInfo,
                containerColor: OdentisColors.skySoft,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                label: 'Atendidas',
                value: '$completedCount',
                icon: Icons.check_circle_rounded,
                accentColor: OdentisColors.emeraldSuccess,
                containerColor: OdentisColors.emeraldSoft,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: 'Próximas citas de hoy',
          actionText: 'Ver agenda',
          onActionTap: onNavigateToAgenda,
        ),
        const SizedBox(height: 12),
        if (todayAppointments.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: OdentisColors.pureWhiteSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: OdentisColors.subtleOutline),
            ),
            child: Text(
              'No tienes citas pendientes para hoy.',
              style: textTheme.bodyMedium?.copyWith(
                color: OdentisColors.mutedSlateText,
              ),
            ),
          )
        else
          for (final appointment in todayAppointments) ...[
            _TodayAppointmentRow(appointment: appointment),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 8),
        SectionHeader(
          title: 'Especialidades',
          actionText: 'Catálogo',
          onActionTap: onNavigateToTreatments,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: controller.treatments.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final treatment = controller.treatments[index];
              return Container(
                width: 156,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: OdentisColors.pureWhiteSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: OdentisColors.subtleOutline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color:
                            OdentisColors.mintContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Image.asset(
                          treatment.iconAsset,
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      treatment.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${treatment.durationMinutes} min · ${treatment.priceFormatted}',
                      style: textTheme.labelMedium?.copyWith(
                        color: OdentisColors.mintSecondary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TodayAppointmentRow extends StatelessWidget {
  const _TodayAppointmentRow({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OdentisColors.pureWhiteSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OdentisColors.subtleOutline),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: OdentisColors.tealContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: OdentisColors.tealPrimary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appointment.patientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                Text(
                  '${appointment.timeLabel} · ${appointment.treatmentTitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: OdentisColors.mutedSlateText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: appointment.status),
        ],
      ),
    );
  }
}
