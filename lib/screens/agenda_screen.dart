// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../state/odentis_controller.dart';
import '../theme/odentis_colors.dart';
import '../widgets/common_components.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({
    super.key,
    required this.controller,
    required this.onNewAppointmentTap,
  });

  final OdentisController controller;
  final VoidCallback onNewAppointmentTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final appointments = controller.filteredAppointments;

    return Scaffold(
      backgroundColor: OdentisColors.porcelainBackground,
      floatingActionButton: FloatingActionButton(
        onPressed: onNewAppointmentTap,
        backgroundColor: OdentisColors.tealPrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
        children: [
          Text('Agenda de Citas', style: textTheme.headlineMedium),
          Text(
            '${appointments.length} citas registradas',
            style: textTheme.bodyMedium?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                SelectablePill(
                  text: 'Todas',
                  selected: controller.selectedAppointmentFilter == null,
                  onTap: () => controller.onAppointmentFilterChange(null),
                ),
                const SizedBox(width: 8),
                for (final status in AppointmentStatus.values) ...[
                  SelectablePill(
                    text: status.label,
                    selected: controller.selectedAppointmentFilter == status,
                    onTap: () => controller.onAppointmentFilterChange(status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final appointment in appointments) ...[
            _AppointmentCard(
              appointment: appointment,
              onStatusChange: (status) =>
                  controller.updateAppointmentStatus(appointment.id, status),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.onStatusChange,
  });

  final Appointment appointment;
  final Future<void> Function(AppointmentStatus status) onStatusChange;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isActive = appointment.status != AppointmentStatus.completed &&
        appointment.status != AppointmentStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OdentisColors.pureWhiteSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: OdentisColors.subtleOutline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${appointment.dateLabel} · ${appointment.timeLabel} (${appointment.durationMinutes} min)',
                  style: textTheme.labelLarge?.copyWith(
                    color: OdentisColors.tealPrimary,
                  ),
                ),
              ),
              StatusBadge(status: appointment.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(appointment.patientName, style: textTheme.titleLarge),
          Text(appointment.treatmentTitle, style: textTheme.bodyLarge),
          if (appointment.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              appointment.notes,
              style: textTheme.bodyMedium?.copyWith(
                color: OdentisColors.mutedSlateText,
              ),
            ),
          ],
          if (isActive) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (appointment.status != AppointmentStatus.inProgress)
                  OutlinedButton.icon(
                    onPressed: () async =>
                        onStatusChange(AppointmentStatus.inProgress),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 16),
                    label: const Text('Atender'),
                  ),
                FilledButton.icon(
                  onPressed: () async =>
                      onStatusChange(AppointmentStatus.completed),
                  style: FilledButton.styleFrom(
                    backgroundColor: OdentisColors.tealPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Completar'),
                ),
                OutlinedButton(
                  onPressed: () async =>
                      onStatusChange(AppointmentStatus.cancelled),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: OdentisColors.roseAlert,
                    side: BorderSide(
                      color: OdentisColors.roseAlert.withValues(alpha: 0.4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Icon(Icons.close_rounded, size: 16),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
