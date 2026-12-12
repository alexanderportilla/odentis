// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../state/odentis_controller.dart';
import '../theme/odentis_colors.dart';

class TreatmentsScreen extends StatelessWidget {
  const TreatmentsScreen({
    super.key,
    required this.controller,
    required this.onBookTreatmentTap,
  });

  final OdentisController controller;
  final VoidCallback onBookTreatmentTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        Text('Servicios y Aranceles', style: textTheme.headlineMedium),
        Text(
          'Catálogo clínico de procedimientos odontológicos',
          style: textTheme.bodyMedium?.copyWith(
            color: OdentisColors.mutedSlateText,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: OdentisColors.subtleOutline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/images/dental_care_banner.jpg',
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 14),
        for (final treatment in controller.treatments) ...[
          _TreatmentCard(
            treatment: treatment,
            onBookTap: onBookTreatmentTap,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({
    required this.treatment,
    required this.onBookTap,
  });

  final Treatment treatment;
  final VoidCallback onBookTap;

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
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: OdentisColors.mintContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Image.asset(
                treatment.iconAsset,
                width: 34,
                height: 34,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: OdentisColors.tealContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    treatment.category,
                    style: textTheme.labelSmall?.copyWith(
                      color: OdentisColors.tealPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(treatment.title, style: textTheme.titleMedium),
                Text(
                  treatment.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: OdentisColors.mutedSlateText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${treatment.durationMinutes} min · ${treatment.priceFormatted}',
                      style: textTheme.labelLarge?.copyWith(
                        color: OdentisColors.tealPrimary,
                      ),
                    ),
                    FilledButton(
                      onPressed: onBookTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: OdentisColors.tealPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                      ),
                      child: Text(
                        'Agendar',
                        style: textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
