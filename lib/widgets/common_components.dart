// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../theme/odentis_colors.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onActionTap,
  });

  final String title;
  final String? actionText;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.titleLarge,
        ),
        if (actionText != null && onActionTap != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(50),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: OdentisColors.tealContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Text(
                actionText!,
                style: textTheme.labelLarge?.copyWith(
                  color: OdentisColors.tealPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.containerColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
        ],
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      AppointmentStatus.confirmed => (
          OdentisColors.emeraldSoft,
          OdentisColors.emeraldSuccess,
        ),
      AppointmentStatus.waiting => (
          OdentisColors.amberSoft,
          OdentisColors.amberWarning,
        ),
      AppointmentStatus.inProgress => (
          OdentisColors.skySoft,
          OdentisColors.skyInfo,
        ),
      AppointmentStatus.completed => (
          OdentisColors.tealContainer,
          OdentisColors.tealPrimary,
        ),
      AppointmentStatus.cancelled => (
          OdentisColors.roseSoft,
          OdentisColors.roseAlert,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
          ),
        ],
      ),
    );
  }
}

class SelectablePill extends StatelessWidget {
  const SelectablePill({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? OdentisColors.tealPrimary
              : OdentisColors.softSurfaceVariant,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: selected
                ? OdentisColors.tealPrimary
                : OdentisColors.subtleOutline,
          ),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected ? Colors.white : OdentisColors.deepSlateText,
              ),
        ),
      ),
    );
  }
}

(Color bg, Color fg) toothConditionColors(ToothCondition condition) {
  return switch (condition) {
    ToothCondition.healthy => (
        OdentisColors.emeraldSoft,
        OdentisColors.emeraldSuccess,
      ),
    ToothCondition.caries => (
        OdentisColors.roseSoft,
        OdentisColors.roseAlert,
      ),
    ToothCondition.restored => (
        OdentisColors.skySoft,
        OdentisColors.skyInfo,
      ),
    ToothCondition.endodontics => (
        OdentisColors.amberSoft,
        OdentisColors.amberWarning,
      ),
    ToothCondition.crownImplant => (
        OdentisColors.indigoSoft,
        OdentisColors.indigoAccent,
      ),
    ToothCondition.missing => (
        OdentisColors.softSurfaceVariant,
        OdentisColors.mutedSlateText,
      ),
  };
}
