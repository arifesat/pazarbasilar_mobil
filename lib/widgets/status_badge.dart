import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/app_constants.dart';

/// Status badge widget for displaying batch/production status
class StatusBadge extends StatelessWidget {
  final int status;
  final bool isProduction;
  final bool large;

  const StatusBadge({
    super.key,
    required this.status,
    this.isProduction = false,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isProduction
        ? AppTheme.getProductionStatusColor(status)
        : AppTheme.getBatchStatusColor(status);

    final statusName = isProduction
        ? AppConstants.productionStatusNames[status] ?? 'Bilinmiyor'
        : AppConstants.batchStatusNames[status] ?? 'Bilinmiyor';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 8,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(large ? 8 : 4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        statusName,
        style: TextStyle(
          color: color,
          fontSize: large ? 14 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Chip-style status selector
class StatusChips extends StatelessWidget {
  final int? selectedStatus;
  final ValueChanged<int?> onStatusChanged;
  final bool showAll;
  final bool isProduction;

  const StatusChips({
    super.key,
    this.selectedStatus,
    required this.onStatusChanged,
    this.showAll = true,
    this.isProduction = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusMap = isProduction
        ? AppConstants.productionStatusNames
        : AppConstants.batchStatusNames;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (showAll)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: const Text('Tümü'),
                selected: selectedStatus == null,
                onSelected: (_) => onStatusChanged(null),
              ),
            ),
          ...statusMap.entries.map((entry) {
            final color = isProduction
                ? AppTheme.getProductionStatusColor(entry.key)
                : AppTheme.getBatchStatusColor(entry.key);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(entry.value),
                selected: selectedStatus == entry.key,
                selectedColor: color.withValues(alpha: 0.2),
                checkmarkColor: color,
                onSelected: (_) => onStatusChanged(entry.key),
              ),
            );
          }),
        ],
      ),
    );
  }
}
