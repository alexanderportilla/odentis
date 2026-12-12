// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/dental_models.dart';
import '../theme/odentis_colors.dart';
import 'common_components.dart';

class OdontogramCard extends StatelessWidget {
  const OdontogramCard({
    super.key,
    required this.teeth,
    required this.onUpdateTooth,
  });

  final Map<int, ToothRecord> teeth;
  final Future<void> Function(
    int toothNumber,
    ToothCondition condition,
    String note,
  ) onUpdateTooth;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OdentisColors.pureWhiteSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: OdentisColors.subtleOutline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Odontograma Digital (FDI)', style: textTheme.titleMedium),
          Text(
            'Toca cualquier pieza dental para registrar hallazgos o tratamientos',
            style: textTheme.bodyMedium?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'ARCADA SUPERIOR',
            style: textTheme.labelSmall?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
          const SizedBox(height: 6),
          _ArchRow(
            leftNumbers: DentalAnatomy.fdiUpperRight,
            rightNumbers: DentalAnatomy.fdiUpperLeft,
            teeth: teeth,
            onToothTap: (record) => _showEditDialog(context, record),
          ),
          const SizedBox(height: 10),
          const Divider(color: OdentisColors.subtleOutline, height: 1),
          const SizedBox(height: 10),
          Text(
            'ARCADA INFERIOR',
            style: textTheme.labelSmall?.copyWith(
              color: OdentisColors.mutedSlateText,
            ),
          ),
          const SizedBox(height: 6),
          _ArchRow(
            leftNumbers: DentalAnatomy.fdiLowerRight,
            rightNumbers: DentalAnatomy.fdiLowerLeft,
            teeth: teeth,
            onToothTap: (record) => _showEditDialog(context, record),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ToothCondition.values.map((condition) {
              final (bg, fg) = toothConditionColors(condition);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: fg,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      condition.label,
                      style: textTheme.labelSmall?.copyWith(color: fg),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditDialog(BuildContext context, ToothRecord record) async {
    ToothCondition selectedCondition = record.condition;
    final noteController = TextEditingController(text: record.note);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                'Pieza Dental #${record.number}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estado clínico',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: OdentisColors.mutedSlateText,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ToothCondition.values.map((condition) {
                        final isSelected = selectedCondition == condition;
                        final (bg, fg) = toothConditionColors(condition);
                        return InkWell(
                          onTap: () =>
                              setState(() => selectedCondition = condition),
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? fg : bg,
                              borderRadius: BorderRadius.circular(50),
                              border:
                                  Border.all(color: fg.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              condition.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: isSelected ? Colors.white : fg,
                                  ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Nota clínica (opcional)',
                        hintText: 'Ej. Resina oclusal, sensibilidad...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: OdentisColors.tealPrimary,
                  ),
                  onPressed: () async {
                    await onUpdateTooth(
                      record.number,
                      selectedCondition,
                      noteController.text.trim(),
                    );
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _ArchRow extends StatelessWidget {
  const _ArchRow({
    required this.leftNumbers,
    required this.rightNumbers,
    required this.teeth,
    required this.onToothTap,
  });

  final List<int> leftNumbers;
  final List<int> rightNumbers;
  final Map<int, ToothRecord> teeth;
  final ValueChanged<ToothRecord> onToothTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final number in leftNumbers) ...[
            _ToothTile(
              record: teeth[number] ?? ToothRecord(number: number),
              onTap: () =>
                  onToothTap(teeth[number] ?? ToothRecord(number: number)),
            ),
            const SizedBox(width: 6),
          ],
          Container(
            width: 2,
            height: 44,
            color: OdentisColors.tealPrimary.withValues(alpha: 0.25),
          ),
          const SizedBox(width: 6),
          for (final number in rightNumbers) ...[
            _ToothTile(
              record: teeth[number] ?? ToothRecord(number: number),
              onTap: () =>
                  onToothTap(teeth[number] ?? ToothRecord(number: number)),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _ToothTile extends StatelessWidget {
  const _ToothTile({required this.record, required this.onTap});

  final ToothRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toothConditionColors(record.condition);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: fg.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: fg.withValues(
                  alpha:
                      record.condition == ToothCondition.missing ? 0.2 : 0.85,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${record.number}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
